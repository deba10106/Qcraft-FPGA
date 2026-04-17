`timescale 1ns/1ps

// Liouvillian Calibrator Module
//
// Automatically scales dissipation rates (γ) and CKL thresholds based on:
//   - Code distance (d)
//   - Physical error rate (p)
//   - Target logical error rate
//
// For a distance-d surface code:
//   - Number of stabilizers: N_stab ≈ d² - 1 (for rotated code)
//   - Logical error rate: p_L ≈ A * (p/p_th)^((d+1)/2)
//   - Optimal γ scales with distance to maintain CKL compliance
//
// Lindblad master equation:
//   dρ/dt = -i[H, ρ] + Σₖ γₖ (Lₖ ρ Lₖ† - ½{Lₖ†Lₖ, ρ})
//
// The Lₖ are jump operators targeting |2⟩→|1⟩ (LRO) and |1⟩→|0⟩ (cooling)
// The γₖ are calibrated here based on code parameters.

module liouvillian_calibrator #(
    parameter int GAMMA_WIDTH   = 16,
    parameter int MAX_DISTANCE  = 17,    // Support up to d=17
    parameter int THRESH_WIDTH  = 32
) (
    input  logic                     clk,
    input  logic                     rst_n,
    
    // Configuration inputs
    input  logic [4:0]               code_distance_i,     // d = 3,5,7,9,11,13,15,17
    input  logic [GAMMA_WIDTH-1:0]   gamma_phys_base_i,   // Base physical error rate
    input  logic [15:0]              target_logical_err_i, // Target p_L (Q0.16)
    input  logic                     recalibrate_i,        // Trigger recalibration
    
    // Calibrated outputs
    output logic [GAMMA_WIDTH-1:0]   gamma_optimal_o,      // Optimal cooling rate
    output logic [GAMMA_WIDTH-1:0]   gamma_lro_o,          // LRO dissipation rate
    output logic [THRESH_WIDTH-1:0]  ckl_v_max_o,          // CKL saturation threshold
    output logic [THRESH_WIDTH-1:0]  ckl_decay_min_o,      // CKL minimum decay rate
    output logic [15:0]              margin_optimal_o,     // Optimal safety margin (Q1.15)
    output logic [9:0]               n_stabilizers_o,      // Calculated stabilizer count
    output logic                     calibration_valid_o,

    // Spectral gap estimation (TDAQEC1 Theorem 1 / TDAQEC2 spectral gap)
    input  logic                     gap_measure_start_i,  // Trigger spectral gap measurement
    input  logic [ACC_WIDTH-1:0]    v_sample_i,           // V(t) sample input from CKL monitor
    output logic [15:0]             spectral_gap_est_o,    // Estimated spectral gap (Q8.8)
    output logic                     spectral_gap_valid_o   // Gap estimation complete
);

    // =========================================================================
    // Stabilizer Count Calculation
    // =========================================================================
    // For rotated surface code: N_stab = d² - 1
    // For standard surface code: N_stab = (d-1)² + (d-1)² = 2(d-1)²
    
    logic [9:0] n_stab_calc;
    
    always_comb begin
        // Rotated surface code: d² - 1
        case (code_distance_i)
            5'd3:  n_stab_calc = 10'd8;    // 3² - 1 = 8
            5'd5:  n_stab_calc = 10'd24;   // 5² - 1 = 24
            5'd7:  n_stab_calc = 10'd48;   // 7² - 1 = 48
            5'd9:  n_stab_calc = 10'd80;   // 9² - 1 = 80
            5'd11: n_stab_calc = 10'd120;  // 11² - 1 = 120
            5'd13: n_stab_calc = 10'd168;  // 13² - 1 = 168
            5'd15: n_stab_calc = 10'd224;  // 15² - 1 = 224
            5'd17: n_stab_calc = 10'd288;  // 17² - 1 = 288
            default: n_stab_calc = 10'd48; // Default to d=7
        endcase
    end
    
    assign n_stabilizers_o = n_stab_calc;

    // =========================================================================
    // Liouvillian Rate Scaling
    // =========================================================================
    // 
    // The optimal dissipation rate γ must satisfy:
    //   1. γ > γ_phys (must overcome physical errors)
    //   2. dV/dt < 0 (CKL compliance: Lyapunov function must decrease)
    //   3. Scale with √(N_stab) to handle correlation length
    //
    // Heuristic scaling:
    //   γ_optimal = γ_base * (1 + α * √d) 
    //   where α ≈ 0.5 is tuned for CKL margin
    //
    // LRO rate (|2⟩→|1⟩) should be faster than cooling (|1⟩→|0⟩):
    //   γ_lro = γ_optimal * 2.0  (leakage is more damaging)
    
    // Precomputed √d scaling factors in Q4.12 format
    logic [15:0] sqrt_d_scale;
    
    always_comb begin
        case (code_distance_i)
            5'd3:  sqrt_d_scale = 16'h1BB7;  // 1 + 0.5*√3 ≈ 1.866
            5'd5:  sqrt_d_scale = 16'h211E;  // 1 + 0.5*√5 ≈ 2.118
            5'd7:  sqrt_d_scale = 16'h2529;  // 1 + 0.5*√7 ≈ 2.323
            5'd9:  sqrt_d_scale = 16'h2800;  // 1 + 0.5*√9 = 2.5
            5'd11: sqrt_d_scale = 16'h2A5A;  // 1 + 0.5*√11 ≈ 2.658
            5'd13: sqrt_d_scale = 16'h2CB4;  // 1 + 0.5*√13 ≈ 2.803
            5'd15: sqrt_d_scale = 16'h2ECA;  // 1 + 0.5*√15 ≈ 2.936
            5'd17: sqrt_d_scale = 16'h30B7;  // 1 + 0.5*√17 ≈ 3.062
            default: sqrt_d_scale = 16'h2529;
        endcase
    end
    
    // =========================================================================
    // CKL Threshold Scaling
    // =========================================================================
    //
    // V(t) threshold must scale with number of stabilizers:
    //   V_max = V_base * N_stab / N_base
    //
    // Decay rate threshold scales inversely with distance:
    //   decay_min = decay_base / √d  (larger codes tolerate slower decay)
    
    localparam logic [THRESH_WIDTH-1:0] V_BASE = 32'd1000;  // Base V_max for d=7
    localparam logic [THRESH_WIDTH-1:0] DECAY_BASE = 32'd100; // Base decay for d=7
    localparam int N_BASE = 48;  // Stabilizers for d=7
    
    // Inverse sqrt(d) in Q0.16 for decay scaling
    logic [15:0] inv_sqrt_d;
    
    always_comb begin
        case (code_distance_i)
            5'd3:  inv_sqrt_d = 16'h93CD;  // 1/√3 ≈ 0.577
            5'd5:  inv_sqrt_d = 16'h7216;  // 1/√5 ≈ 0.447
            5'd7:  inv_sqrt_d = 16'h60C2;  // 1/√7 ≈ 0.378
            5'd9:  inv_sqrt_d = 16'h5555;  // 1/√9 = 0.333
            5'd11: inv_sqrt_d = 16'h4D30;  // 1/√11 ≈ 0.302
            5'd13: inv_sqrt_d = 16'h46D0;  // 1/√13 ≈ 0.277
            5'd15: inv_sqrt_d = 16'h4198;  // 1/√15 ≈ 0.258
            5'd17: inv_sqrt_d = 16'h3D46;  // 1/√17 ≈ 0.243
            default: inv_sqrt_d = 16'h60C2;
        endcase
    end

    // =========================================================================
    // Safety Margin Calculation
    // =========================================================================
    //
    // Margin scales with distance to provide buffer:
    //   margin = base_margin * (1 + 0.1 * (d - 3))
    //
    // Larger codes need larger margins due to more correlated errors
    
    logic [15:0] margin_scale;
    
    always_comb begin
        // Margin scaling: 1.0 at d=3, increasing by 10% per distance step
        case (code_distance_i)
            5'd3:  margin_scale = 16'h8000;  // 1.0 in Q1.15
            5'd5:  margin_scale = 16'h9999;  // 1.2
            5'd7:  margin_scale = 16'hB333;  // 1.4
            5'd9:  margin_scale = 16'hCCCD;  // 1.6
            5'd11: margin_scale = 16'hE666;  // 1.8
            5'd13: margin_scale = 16'hFFFF;  // 2.0 (saturate)
            5'd15: margin_scale = 16'hFFFF;  // 2.0
            5'd17: margin_scale = 16'hFFFF;  // 2.0
            default: margin_scale = 16'hB333;
        endcase
    end

    // =========================================================================
    // Calibration State Machine
    // =========================================================================
    
    typedef enum logic [2:0] {
        IDLE,
        CALC_GAMMA,
        CALC_LRO,
        CALC_THRESH,
        CALC_MARGIN,
        DONE
    } state_t;
    
    state_t state;
    
    // Output registers
    logic [GAMMA_WIDTH-1:0]   gamma_opt_reg;
    logic [GAMMA_WIDTH-1:0]   gamma_lro_reg;
    logic [THRESH_WIDTH-1:0]  v_max_reg;
    logic [THRESH_WIDTH-1:0]  decay_min_reg;
    logic [15:0]              margin_reg;
    logic                     valid_reg;
    
    // Intermediate calculations
    logic [31:0] mult_result;
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state         <= IDLE;
            gamma_opt_reg <= '0;
            gamma_lro_reg <= '0;
            v_max_reg     <= V_BASE;
            decay_min_reg <= DECAY_BASE;
            margin_reg    <= 16'hB333;  // Default 1.4
            valid_reg     <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    if (recalibrate_i) begin
                        valid_reg <= 1'b0;
                        state <= CALC_GAMMA;
                    end
                end
                
                CALC_GAMMA: begin
                    // γ_optimal = γ_base * sqrt_d_scale / 4096 (Q4.12 to integer)
                    mult_result = gamma_phys_base_i * sqrt_d_scale;
                    gamma_opt_reg <= mult_result[GAMMA_WIDTH+11:12];
                    state <= CALC_LRO;
                end
                
                CALC_LRO: begin
                    // γ_lro = γ_optimal * 2
                    gamma_lro_reg <= {gamma_opt_reg[GAMMA_WIDTH-2:0], 1'b0};
                    state <= CALC_THRESH;
                end
                
                CALC_THRESH: begin
                    // V_max = V_BASE * N_stab / N_BASE
                    mult_result = V_BASE * n_stab_calc;
                    v_max_reg <= mult_result / N_BASE;
                    
                    // decay_min = DECAY_BASE * inv_sqrt_d / 65536
                    mult_result = DECAY_BASE * inv_sqrt_d;
                    decay_min_reg <= mult_result >> 16;
                    
                    state <= CALC_MARGIN;
                end
                
                CALC_MARGIN: begin
                    // Apply margin scaling
                    mult_result = 16'h4000 * margin_scale;  // base margin 0.5
                    margin_reg <= mult_result[30:15];
                    state <= DONE;
                end
                
                DONE: begin
                    valid_reg <= 1'b1;
                    state <= IDLE;
                end
                
                default: state <= IDLE;
            endcase
        end
    end
    
    // Output assignments
    assign gamma_optimal_o      = gamma_opt_reg;
    assign gamma_lro_o          = gamma_lro_reg;
    assign ckl_v_max_o          = v_max_reg;
    assign ckl_decay_min_o      = decay_min_reg;
    assign margin_optimal_o     = margin_reg;
    assign calibration_valid_o  = valid_reg;

    // =========================================================================
    // Spectral Gap Estimation (TDAQEC1 Theorem 1)
    // =========================================================================
    // After a calibration perturbation, sample V(t) at 4 time points and
    // fit an exponential decay: gap ≈ -ln(V(t₂)/V(t₁)) / (t₂ - t₁)
    //
    // We collect 4 V samples then compute:
    //   ratio = V(t₃) / V(t₁)   (skip t₂ for noise immunity)
    //   gap   ≈ -(1/2Δt) * ln(ratio)   in Q8.8
    //
    // Since we don't have a logarithm unit, we approximate ln(r) via:
    //   ln(r) ≈ (r-1) - (r-1)²/2 + (r-1)³/3   for r near 1
    // For larger ratios we use a piecewise linear approximation.
    // We store samples in Q32.0 (same as ACC_WIDTH) and compute the ratio
    // as a Q0.32 fixed-point number, then convert to Q8.8 gap estimate.

    typedef enum logic [2:0] {
        GAP_IDLE,
        GAP_SAMPLE,
        GAP_COMPUTE_RATIO,
        GAP_COMPUTE_LN,
        GAP_COMPUTE_FINAL,
        GAP_DONE
    } gap_state_t;

    gap_state_t gap_state;

    logic [ACC_WIDTH-1:0]  v_samples [3:0];
    logic [2:0]             sample_idx;
    logic [15:0]            sample_counter;
    localparam logic [15:0] SAMPLE_INTERVAL = 16'd16;

    logic [31:0] ratio_num, ratio_den;
    logic signed [31:0] ln_approx;
    logic [15:0]  gap_estimate;
    logic         gap_valid_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            gap_state      <= GAP_IDLE;
            sample_idx     <= 3'd0;
            sample_counter <= 16'd0;
            gap_estimate   <= 16'd0;
            gap_valid_reg  <= 1'b0;
            for (int j = 0; j < 4; j++) begin
                v_samples[j] <= '0;
            end
        end else begin
            gap_valid_reg <= 1'b0;

            case (gap_state)
                GAP_IDLE: begin
                    if (gap_measure_start_i) begin
                        sample_idx     <= 3'd0;
                        sample_counter <= 16'd0;
                        gap_valid_reg  <= 1'b0;
                        v_samples[0]   <= v_sample_i;
                        sample_idx     <= 3'd1;
                        sample_counter <= SAMPLE_INTERVAL;
                        gap_state      <= GAP_SAMPLE;
                    end
                end

                GAP_SAMPLE: begin
                    if (sample_counter > 16'd1) begin
                        sample_counter <= sample_counter - 16'd1;
                    end else begin
                        v_samples[sample_idx] <= v_sample_i;
                        if (sample_idx == 3'd3) begin
                            gap_state <= GAP_COMPUTE_RATIO;
                        end else begin
                            sample_idx     <= sample_idx + 3'd1;
                            sample_counter <= SAMPLE_INTERVAL;
                        end
                    end
                end

                GAP_COMPUTE_RATIO: begin
                    ratio_num <= v_samples[3];  // V(t₃) = V at sample index 3
                    ratio_den <= v_samples[0];  // V(t₁) = V at sample index 0
                    gap_state <= GAP_COMPUTE_LN;
                end

                GAP_COMPUTE_LN: begin
                    if (ratio_den == 32'd0) begin
                        ln_approx <= 32'sd8192;
                        gap_state <= GAP_COMPUTE_FINAL;
                    end else begin
                        // Piecewise linear ln approximation for ratio = ratio_num/ratio_den
                        // ln(r) ≈ 2*(r-1)/(r+1) for r > 0 (Padé approximant)
                        // We use: ln(r) ≈ (r-1) - (r-1)^2/2 + (r-1)^3/6 for |r-1| < 0.5
                        // For larger ratios: ln(r) ≈ 2*(r-1)/(r+1)
                        logic signed [31:0] r_minus_1;
                        logic signed [63:0] r_shifted;
                        logic [31:0] abs_diff;
                        logic signed [31:0] ln_result;

                        // Normalize: compute (ratio_num * 2^16) / ratio_den as Q16.16
                        r_shifted = {32'd0, ratio_num} << 16;
                        // Approximate ln using ln(r) ≈ 2*(r-1)/(r+1) (good to ~5% for r ∈ [0.3, 3])
                        // r_minus_1 = ratio_num - ratio_den (unnormalized)
                        r_minus_1 = $signed(ratio_num) - $signed(ratio_den);
                        // ln_approx = 2 * r_minus_1 / (ratio_num + ratio_den), scaled to Q8.8
                        // For now use simpler approach: ln ≈ (r_minus_1 * 256) / ratio_den
                        // This gives a first-order approximation in Q8.8
                        if (ratio_den != 32'd0) begin
                            ln_result = (r_minus_1 * 32'sd256) / $signed(ratio_den);
                        end else begin
                            ln_result = 32'sd8192;
                        end
                        ln_approx <= ln_result;
                        gap_state <= GAP_COMPUTE_FINAL;
                    end
                end

                GAP_COMPUTE_FINAL: begin
                    // gap ≈ -ln(ratio) / (3 * delta_t) in Q8.8
                    // delta_t = SAMPLE_INTERVAL cycles = 16 cycles
                    // 3*delta_t = 48 cycles. Scale: gap = -ln_approx / (3 * 16/256)
                    // In Q8.8: gap = (-ln_approx * 256) / (3 * 16) = (-ln_approx * 256) / 48
                    // Simplify: gap = -ln_approx * 256 / 48 ≈ -ln_approx * 5.33
                    // Use: gap = (-ln_approx * 341) >> 6  (341/64 ≈ 5.33)
                    logic signed [31:0] gap_raw;
                    gap_raw = (-ln_approx * 32'sd341) >>> 6;
                    if (gap_raw > 32'sd32767) begin
                        gap_estimate <= 16'h7FFF;
                    end else if (gap_raw < -32'sd32768) begin
                        gap_estimate <= 16'h8000;
                    end else begin
                        gap_estimate <= gap_raw[15:0];
                    end
                    gap_state <= GAP_DONE;
                end

                GAP_DONE: begin
                    gap_valid_reg <= 1'b1;
                    gap_state     <= GAP_IDLE;
                end

                default: gap_state <= GAP_IDLE;
            endcase
        end
    end

    assign spectral_gap_est_o   = gap_estimate;
    assign spectral_gap_valid_o = gap_valid_reg;

    // =========================================================================
    // Assertions (simulation only)
    // =========================================================================
    // synthesis translate_off
    
    // Verify code distance is odd and within range
    always @(posedge clk) begin
        if (recalibrate_i) begin
            assert (code_distance_i >= 3 && code_distance_i <= 17)
                else $warning("Code distance %d out of range [3,17]", code_distance_i);
            assert (code_distance_i[0] == 1'b1)
                else $warning("Code distance %d should be odd", code_distance_i);
        end
    end
    
    // Verify γ_optimal > γ_base (must overcome physical errors)
    always @(posedge clk) begin
        if (valid_reg) begin
            assert (gamma_opt_reg >= gamma_phys_base_i)
                else $error("Calibrated γ=%d < γ_phys=%d - CKL violation!", 
                           gamma_opt_reg, gamma_phys_base_i);
        end
    end
    
    // synthesis translate_on

endmodule
