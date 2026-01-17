`timescale 1ns/1ps

module tdaqec_core #(
    parameter int N_STAB        = 48,
    parameter int WEIGHT_WIDTH  = 16,
    parameter int ACC_WIDTH     = 32,
    parameter int GAMMA_WIDTH   = 16,
    parameter int COUNT_WIDTH   = 8,
    parameter int HISTORY_LEN   = 4,
    parameter int FEAT_WIDTH    = 16
) (
    input  logic                          clk,
    input  logic                          rst_n,

    // Syndrome and weights
    input  logic                          syndrome_valid_i,
    input  logic [N_STAB*2-1:0]           syndrome_vec_i,
    input  logic [N_STAB*WEIGHT_WIDTH-1:0] weight_vec_i,

    // Physical error rate estimate (global) and safety margin
    input  logic [GAMMA_WIDTH-1:0]        gamma_phys_i,
    input  logic [15:0]                   margin_q1_15_i,

    // RL enable control (from config_regs)
    input  logic                          rl_enable_i,

    // RL weights (runtime-configurable)
    input  logic signed [7:0]  rl_h0_wv_i, rl_h0_wc_i,
    input  logic signed [7:0]  rl_h1_wv_i, rl_h1_wc_i,
    input  logic signed [7:0]  rl_h2_wv_i, rl_h2_wc_i,
    input  logic signed [7:0]  rl_h3_wv_i, rl_h3_wc_i,
    input  logic signed [15:0] rl_h0_b_i, rl_h1_b_i, rl_h2_b_i, rl_h3_b_i,
    input  logic signed [7:0]  rl_o0_wh0_i, rl_o0_wh1_i, rl_o0_wh2_i, rl_o0_wh3_i,
    input  logic signed [7:0]  rl_o1_wh0_i, rl_o1_wh1_i, rl_o1_wh2_i, rl_o1_wh3_i,
    input  logic signed [7:0]  rl_o2_wh0_i, rl_o2_wh1_i, rl_o2_wh2_i, rl_o2_wh3_i,
    input  logic signed [7:0]  rl_o3_wh0_i, rl_o3_wh1_i, rl_o3_wh2_i, rl_o3_wh3_i,
    input  logic signed [15:0] rl_o0_b_i, rl_o1_b_i, rl_o2_b_i, rl_o3_b_i,

    // Outputs
    output logic                          gamma_valid_o,
    output logic [ACC_WIDTH-1:0]          v_total_o,
    output logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_vec_o,
    output logic [COUNT_WIDTH-1:0]        defect_count_o,
    output logic [1:0]                    rl_action_o,

    // Per-stabilizer defect weights (from defect_weight_calculator)
    output logic [N_STAB*WEIGHT_WIDTH-1:0] v_per_stab_o,
    output logic [WEIGHT_WIDTH-1:0]       v_max_o,

    // Cooling status outputs
    output logic [GAMMA_WIDTH-1:0]        gamma_effective_o,
    output logic [N_STAB-1:0]             cooling_active_o,

    // State encoder outputs (for telemetry / extended RL)
    output logic signed [FEAT_WIDTH-1:0]        v_delta_o,
    output logic [FEAT_WIDTH-1:0]               v_mean_o,
    output logic [HISTORY_LEN*FEAT_WIDTH-1:0]   v_history_o,
    output logic [HISTORY_LEN*2-1:0]            action_history_o,

    // Experience buffer interface
    input  logic                          exp_rd_req_i,
    input  logic [9:0]                    exp_rd_addr_i,
    output logic                          exp_rd_valid_o,
    output logic [63:0]                   exp_rd_state_o,
    output logic [3:0]                    exp_rd_action_o,
    output logic signed [15:0]            exp_rd_reward_o,
    output logic [63:0]                   exp_rd_next_state_o,
    output logic                          exp_rd_done_o,
    output logic [10:0]                   exp_fill_level_o,
    output logic                          exp_full_o,

    // CKL violation inputs for reward shaping
    input  logic                          ckl_violation_i,     // Any CKL violation
    input  logic                          ckl_saturation_i     // V(t) saturated (episode end)
);

    // Pipeline registers for syndrome and defect count
    logic [N_STAB*2-1:0]      syndrome_reg;
    logic [COUNT_WIDTH-1:0]   defect_count_reg;

    logic [COUNT_WIDTH-1:0] defect_count_next;
    always_comb begin
        defect_count_next = '0;
        for (int j = 0; j < N_STAB; j++) begin
            logic [1:0] synd_local;
            synd_local = syndrome_vec_i[j*2 +: 2];
            if (synd_local == 2'b01) begin
                defect_count_next = defect_count_next + 1'b1;
            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            syndrome_reg      <= '0;
            defect_count_reg  <= '0;
        end else if (syndrome_valid_i) begin
            syndrome_reg      <= syndrome_vec_i;
            defect_count_reg  <= defect_count_next;
        end
    end

    assign defect_count_o = defect_count_reg;

    // Defect weight calculator
    logic defect_valid;
    logic [ACC_WIDTH-1:0] v_total_int;
    logic [N_STAB*WEIGHT_WIDTH-1:0] v_per_stab_int;
    logic [COUNT_WIDTH-1:0] defect_count_from_calc;
    logic [WEIGHT_WIDTH-1:0] v_max_int;

    defect_weight_calculator #(
        .N_STAB       (N_STAB),
        .WEIGHT_WIDTH (WEIGHT_WIDTH),
        .ACC_WIDTH    (ACC_WIDTH),
        .COUNT_WIDTH  (COUNT_WIDTH)
    ) u_defect_weight_calculator (
        .clk            (clk),
        .rst_n          (rst_n),
        .valid_i        (syndrome_valid_i),
        .syndrome_vec_i (syndrome_vec_i),
        .weight_vec_i   (weight_vec_i),
        .valid_o        (defect_valid),
        .v_total_o      (v_total_int),
        .v_per_stab_o   (v_per_stab_int),
        .defect_count_o (defect_count_from_calc),
        .v_max_o        (v_max_int)
    );

    assign v_per_stab_o = v_per_stab_int;
    assign v_max_o      = v_max_int;

    // RL policy inference (simple threshold-based policy)
    logic rl_valid;
    logic [1:0] rl_action;

    rl_policy_infer #(
        .ACC_WIDTH   (ACC_WIDTH),
        .COUNT_WIDTH (COUNT_WIDTH),
        .ACT_WIDTH   (2)
    ) u_rl_policy_infer (
        .clk            (clk),
        .rst_n          (rst_n),
        .valid_i        (defect_valid),
        .v_total_i      (v_total_int),
        .defect_count_i (defect_count_reg),
        // RL weights (hidden layer)
        .h0_wv_i (rl_h0_wv_i), .h0_wc_i (rl_h0_wc_i), .h0_b_i (rl_h0_b_i),
        .h1_wv_i (rl_h1_wv_i), .h1_wc_i (rl_h1_wc_i), .h1_b_i (rl_h1_b_i),
        .h2_wv_i (rl_h2_wv_i), .h2_wc_i (rl_h2_wc_i), .h2_b_i (rl_h2_b_i),
        .h3_wv_i (rl_h3_wv_i), .h3_wc_i (rl_h3_wc_i), .h3_b_i (rl_h3_b_i),
        // RL weights (output layer)
        .o0_wh0_i (rl_o0_wh0_i), .o0_wh1_i (rl_o0_wh1_i), .o0_wh2_i (rl_o0_wh2_i), .o0_wh3_i (rl_o0_wh3_i), .o0_b_i (rl_o0_b_i),
        .o1_wh0_i (rl_o1_wh0_i), .o1_wh1_i (rl_o1_wh1_i), .o1_wh2_i (rl_o1_wh2_i), .o1_wh3_i (rl_o1_wh3_i), .o1_b_i (rl_o1_b_i),
        .o2_wh0_i (rl_o2_wh0_i), .o2_wh1_i (rl_o2_wh1_i), .o2_wh2_i (rl_o2_wh2_i), .o2_wh3_i (rl_o2_wh3_i), .o2_b_i (rl_o2_b_i),
        .o3_wh0_i (rl_o3_wh0_i), .o3_wh1_i (rl_o3_wh1_i), .o3_wh2_i (rl_o3_wh2_i), .o3_wh3_i (rl_o3_wh3_i), .o3_b_i (rl_o3_b_i),
        .valid_o        (rl_valid),
        .action_o       (rl_action)
    );

    // Default per-stabilizer weights (all 1.0 in Q0.8 = 255)
    localparam logic [N_STAB*8-1:0] DEFAULT_STAB_WEIGHTS = {N_STAB{8'hFF}};

    // Cooling rate calculator with RL-modulated action
    // Extend 2-bit RL action to 4-bit for 16-level action space.
    // When RL is disabled via rl_enable_i, force action=0 so cooling
    // falls back to the baseline profile defined in cooling_rate_calculator.
    logic [1:0] rl_action_eff;
    logic [3:0] rl_action_extended;

    assign rl_action_eff     = rl_enable_i ? rl_action : 2'b00;
    assign rl_action_extended = {2'b00, rl_action_eff};

    logic [GAMMA_WIDTH-1:0] gamma_eff_int;
    logic [N_STAB-1:0]      cooling_active_int;

    cooling_rate_calculator #(
        .N_STAB      (N_STAB),
        .GAMMA_WIDTH (GAMMA_WIDTH),
        .ACT_WIDTH   (4)
    ) u_cooling_rate_calculator (
        .clk              (clk),
        .rst_n            (rst_n),
        .valid_i          (rl_valid),
        .syndrome_vec_i   (syndrome_reg),
        .gamma_phys_i     (gamma_phys_i),
        .margin_q1_15_i   (margin_q1_15_i),
        .action_i         (rl_action_extended),
        .stab_weight_vec_i(DEFAULT_STAB_WEIGHTS),
        .valid_o          (gamma_valid_o),
        .gamma_cool_vec_o (gamma_cool_vec_o),
        .gamma_effective_o(gamma_eff_int),
        .cooling_active_o (cooling_active_int)
    );

    assign gamma_effective_o = gamma_eff_int;
    assign cooling_active_o  = cooling_active_int;

    assign v_total_o  = v_total_int;
    assign rl_action_o = rl_action;

    // State encoder for history tracking
    logic                               se_valid;
    logic [FEAT_WIDTH-1:0]              se_v_current;
    logic [FEAT_WIDTH-1:0]              se_defect_current;
    logic [FEAT_WIDTH-1:0]              se_action_current;
    logic [HISTORY_LEN*FEAT_WIDTH-1:0]  se_v_history;
    logic [HISTORY_LEN*FEAT_WIDTH-1:0]  se_defect_history;
    logic [HISTORY_LEN*2-1:0]           se_action_history;
    logic signed [FEAT_WIDTH-1:0]       se_v_delta;
    logic [FEAT_WIDTH-1:0]              se_v_mean;
    logic [COUNT_WIDTH-1:0]             se_defect_sum;

    state_encoder #(
        .ACC_WIDTH   (ACC_WIDTH),
        .COUNT_WIDTH (COUNT_WIDTH),
        .ACT_WIDTH   (2),
        .HISTORY_LEN (HISTORY_LEN),
        .FEAT_WIDTH  (FEAT_WIDTH)
    ) u_state_encoder (
        .clk                  (clk),
        .rst_n                (rst_n),
        .valid_i              (rl_valid),
        .v_total_i            (v_total_int),
        .defect_count_i       (defect_count_reg),
        .action_i             (rl_action),
        .valid_o              (se_valid),
        .v_current_o          (se_v_current),
        .defect_count_current_o (se_defect_current),
        .action_current_o     (se_action_current),
        .v_history_o          (se_v_history),
        .defect_history_o     (se_defect_history),
        .action_history_o     (se_action_history),
        .v_delta_o            (se_v_delta),
        .v_mean_o             (se_v_mean),
        .defect_sum_o         (se_defect_sum)
    );

    // Expose state encoder outputs
    assign v_delta_o        = se_v_delta;
    assign v_mean_o         = se_v_mean;
    assign v_history_o      = se_v_history;
    assign action_history_o = se_action_history;

    // =========================================================================
    // Experience Buffer for Online RL Training
    // =========================================================================
    
    // State encoding: [63:32] = v_total, [31:8] = reserved, [7:0] = defect_count
    localparam int EXP_STATE_WIDTH  = 64;
    localparam int EXP_ACTION_WIDTH = 4;
    localparam int EXP_REWARD_WIDTH = 16;
    
    // State packing
    logic [EXP_STATE_WIDTH-1:0] current_state, prev_state;
    assign current_state = {v_total_int, 24'b0, defect_count_reg};
    
    // Delayed state and action for experience tuple
    logic [EXP_STATE_WIDTH-1:0] exp_state_d;
    logic [EXP_ACTION_WIDTH-1:0] exp_action_d;
    logic exp_valid_d;
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            exp_state_d  <= '0;
            exp_action_d <= '0;
            exp_valid_d  <= 1'b0;
            prev_state   <= '0;
        end else begin
            exp_valid_d <= rl_valid;
            if (rl_valid) begin
                exp_state_d  <= current_state;
                exp_action_d <= rl_action_extended;
                prev_state   <= current_state;
            end
        end
    end
    
    // Enhanced Reward Computation
    // Components:
    //   1. V(t) improvement: V_old - V_new (positive when V decreases)
    //   2. CKL violation penalty: -256 (Q8.8 = -1.0)
    //   3. Stability bonus: +64 when V(t) < 100 (Q8.8 = +0.25)
    //   4. Action cost: -action/16 (small penalty for large actions)
    //
    // All values in Q8.8 fixed-point format
    
    logic signed [EXP_REWARD_WIDTH-1:0] reward_computed;
    logic signed [17:0] reward_raw;  // Extra bits for accumulation
    logic signed [ACC_WIDTH:0] v_diff;
    
    // Reward shaping parameters (could be made configurable)
    localparam logic signed [15:0] CKL_PENALTY    = -16'sd256;  // -1.0 in Q8.8
    localparam logic signed [15:0] STABILITY_BONUS = 16'sd64;   // +0.25 in Q8.8
    localparam logic [ACC_WIDTH-1:0] STABILITY_THRESH = 32'd100;
    
    always_comb begin
        // Base reward: V improvement
        v_diff = $signed({1'b0, prev_state[63:32]}) - $signed({1'b0, v_total_int});
        
        // Start with V improvement (clamped to 16-bit range first)
        if (v_diff > 16'sd32767) begin
            reward_raw = 18'sd32767;
        end else if (v_diff < -16'sd32768) begin
            reward_raw = -18'sd32768;
        end else begin
            reward_raw = {{2{v_diff[15]}}, v_diff[15:0]};
        end
        
        // Add CKL violation penalty
        if (ckl_violation_i) begin
            reward_raw = reward_raw + {{2{CKL_PENALTY[15]}}, CKL_PENALTY};
        end
        
        // Add stability bonus when V is low
        if (v_total_int < STABILITY_THRESH) begin
            reward_raw = reward_raw + {{2{STABILITY_BONUS[15]}}, STABILITY_BONUS};
        end
        
        // Subtract small action cost (action/16 in Q8.8 ≈ action * 16)
        reward_raw = reward_raw - {{14{1'b0}}, exp_action_d};
        
        // Final saturation to Q8.8
        if (reward_raw > 18'sd32767) begin
            reward_computed = 16'h7FFF;
        end else if (reward_raw < -18'sd32768) begin
            reward_computed = 16'h8000;
        end else begin
            reward_computed = reward_raw[15:0];
        end
    end
    
    // Done signal: episode ends on CKL saturation violation
    logic exp_done;
    assign exp_done = ckl_saturation_i;
    
    // Experience buffer instance
    experience_buffer #(
        .STATE_WIDTH  (EXP_STATE_WIDTH),
        .ACTION_WIDTH (EXP_ACTION_WIDTH),
        .REWARD_WIDTH (EXP_REWARD_WIDTH),
        .BUFFER_DEPTH (1024),
        .ADDR_WIDTH   (10)
    ) u_experience_buffer (
        .clk            (clk),
        .rst_n          (rst_n),
        
        // Write new experience (on each valid cycle after first)
        .wr_valid_i     (exp_valid_d && rl_valid),
        .wr_state_i     (exp_state_d),
        .wr_action_i    (exp_action_d),
        .wr_reward_i    (reward_computed),
        .wr_next_state_i(current_state),
        .wr_done_i      (exp_done),
        .wr_ready_o     (),  // Always ready
        
        // Random read interface
        .rd_req_i       (exp_rd_req_i),
        .rd_addr_i      (exp_rd_addr_i),
        .rd_valid_o     (exp_rd_valid_o),
        .rd_state_o     (exp_rd_state_o),
        .rd_action_o    (exp_rd_action_o),
        .rd_reward_o    (exp_rd_reward_o),
        .rd_next_state_o(exp_rd_next_state_o),
        .rd_done_o      (exp_rd_done_o),
        
        // Status
        .fill_level_o   (exp_fill_level_o),
        .full_o         (exp_full_o),
        .empty_o        (),
        .write_ptr_o    (),
        
        // DMA interface (directly connected for external use)
        .dma_rd_req_i   (1'b0),
        .dma_rd_addr_i  (10'b0),
        .dma_rd_valid_o (),
        .dma_rd_data_o  ()
    );

endmodule
