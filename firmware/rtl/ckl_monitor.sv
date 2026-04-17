`timescale 1ns/1ps

// CKL / Lyapunov monitor
// Monitors the Lyapunov defect weight V(t) over time and raises sticky
// violation flags if:
//  - V increases (rising)
//  - V does not decay fast enough (slow)
//  - V exceeds a saturation limit (sat)
//
// Thresholds are encoded as localparams and can be tuned as needed.

module ckl_monitor #(
    parameter int ACC_WIDTH    = 32,
    parameter int COUNT_WIDTH  = 8,
    parameter int HISTORY_LEN  = 16,   // Number of V samples to track
    parameter int SMOOTH_SHIFT = 3     // EMA alpha = 1/2^SMOOTH_SHIFT
) (
    input  logic                   clk,
    input  logic                   rst_n,
    input  logic                   valid_i,
    input  logic [ACC_WIDTH-1:0]   v_total_i,
    input  logic [COUNT_WIDTH-1:0] defect_count_i,

    // Runtime-configurable thresholds
    input  logic [ACC_WIDTH-1:0]   min_decay_step_i,  // Minimum expected V drop per sample
    input  logic [ACC_WIDTH-1:0]   v_min_for_check_i, // Ignore noise below this
    input  logic [ACC_WIDTH-1:0]   v_max_allowed_i,   // Saturation limit

    // Clear flags command
    input  logic                   clear_flags_i,

    // Violation flags
    output logic                   violation_rising_o,
    output logic                   violation_slow_o,
    output logic                   violation_sat_o,

    // dV/dt estimation outputs
    output logic signed [ACC_WIDTH:0] dv_dt_raw_o,      // Instantaneous dV/dt
    output logic signed [ACC_WIDTH:0] dv_dt_smooth_o,   // EMA-smoothed dV/dt

    // Trend analysis
    output logic                   trend_improving_o,  // V decreasing on average
    output logic                   trend_worsening_o,  // V increasing on average
    output logic [ACC_WIDTH-1:0]   v_mean_o,           // Mean of history
    output logic [$clog2(HISTORY_LEN):0] consecutive_rises_o,

    // Aggregate violation counter (for telemetry/health monitoring)
    // Increments each time a sample triggers any violation condition.
    output logic [31:0]           violation_count_o,

    // Perturbative robustness monitoring (TDAQEC2 Theorem 4)
    // Compare expected leakage C·ε/γ against actual V/N_stabs
    input  logic [15:0]           epsilon_i,            // Measured noise strength ε (Q8.8)
    input  logic [15:0]           gamma_cool_i,         // Cooling rate γ_cool (Q8.8)
    input  logic [9:0]            n_stabilizers_i,      // Number of stabilizers
    output logic [15:0]           leakage_deviation_o,  // Actual-expected leakage deviation (Q8.8)
    output logic                   robustness_violation_o // Deviation exceeds 2σ threshold
);

    logic [ACC_WIDTH-1:0] v_prev;
    logic                 have_prev;

    logic rising_flag;
    logic slow_flag;
    logic sat_flag;

    // History buffer for trend analysis
    logic [ACC_WIDTH-1:0] v_history [HISTORY_LEN-1:0];
    logic [$clog2(HISTORY_LEN)-1:0] history_idx;
    logic [$clog2(HISTORY_LEN):0] hist_count;
    logic history_full;

    // Signed delta: dv = V_curr - V_prev (this is dV/dt in units of per-sample)
    logic signed [ACC_WIDTH:0] dv;
    logic signed [ACC_WIDTH:0] dv_reg;
    logic signed [ACC_WIDTH+SMOOTH_SHIFT:0] dv_smooth_acc;  // Accumulator for EMA
    logic signed [ACC_WIDTH:0] dv_smooth;
    logic [$clog2(HISTORY_LEN):0] consec_rises;
    logic [31:0]                  violation_count;

    always_comb begin
        dv = $signed({1'b0, v_total_i}) - $signed({1'b0, v_prev});
    end

    // Compute mean of history buffer
    logic [ACC_WIDTH+$clog2(HISTORY_LEN)-1:0] v_sum;
    logic [ACC_WIDTH-1:0] v_mean_calc;
    integer i;
    always_comb begin
        v_sum = '0;
        // Only sum entries that have been written (avoid uninitialized zeros)
        for (i = 0; i < HISTORY_LEN; i = i + 1) begin
            if (history_full || (i < hist_count)) begin
                v_sum = v_sum + v_history[i];
            end
        end
        v_mean_calc = v_sum >> $clog2(HISTORY_LEN);
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            v_prev         <= '0;
            have_prev      <= 1'b0;
            rising_flag    <= 1'b0;
            slow_flag      <= 1'b0;
            sat_flag       <= 1'b0;
            dv_reg         <= '0;
            dv_smooth_acc  <= '0;
            dv_smooth      <= '0;
            history_idx    <= '0;
            hist_count     <= '0;
            history_full   <= 1'b0;
            for (int j = 0; j < HISTORY_LEN; j = j + 1) begin
                v_history[j] <= '0;
            end
        end else begin
            // Handle flag clearing
            if (clear_flags_i) begin
                rising_flag  <= 1'b0;
                slow_flag    <= 1'b0;
                sat_flag     <= 1'b0;
                consec_rises <= '0;
                violation_count <= 32'd0;
            end

            if (valid_i && !clear_flags_i) begin
                if (!have_prev) begin
                    v_prev    <= v_total_i;
                    have_prev <= 1'b1;
                    // Initialize history with first sample
                    v_history[0] <= v_total_i;
                    history_idx  <= 1;
                end else begin
                    // Rising violation: V increased
                    if (dv > 0) begin
                        rising_flag  <= 1'b1;
                        consec_rises <= consec_rises + 1'b1;
                    end else begin
                        consec_rises <= '0;
                    end

                    // Slow decay violation: V did not decrease by at least min_decay_step
                    // when V is above a minimum level.
                    if ((v_prev > v_min_for_check_i) && (dv > -$signed({1'b0, min_decay_step_i}))) begin
                        slow_flag <= 1'b1;
                    end

                    // Saturation violation: V exceeds v_max_allowed
                    if (v_total_i > v_max_allowed_i) begin
                        sat_flag <= 1'b1;
                    end

                    // Aggregate violation counter: increment once per sample if
                    // any of the violation conditions are met.
                    if ((dv > 0) ||
                        ((v_prev > v_min_for_check_i) && (dv > -$signed({1'b0, min_decay_step_i}))) ||
                        (v_total_i > v_max_allowed_i)) begin
                        violation_count <= violation_count + 1'b1;
                    end

                    v_prev <= v_total_i;
                    dv_reg <= dv;

                    // EMA smoothing: smooth = smooth + (raw - smooth) >> SMOOTH_SHIFT
                    // This implements alpha = 1/2^SMOOTH_SHIFT
                    dv_smooth_acc <= dv_smooth_acc + ((dv - dv_smooth) >>> SMOOTH_SHIFT);
                    dv_smooth     <= dv_smooth_acc[ACC_WIDTH:0];

                    // Update history buffer (circular)
                    v_history[history_idx] <= v_total_i;
                    if (history_idx == HISTORY_LEN - 1) begin
                        history_idx  <= '0;
                        history_full <= 1'b1;
                    end else begin
                        history_idx <= history_idx + 1'b1;
                        if (!history_full) hist_count <= hist_count + 1'b1;
                    end
                end
            end
        end
    end

    // Trend analysis
    logic trend_improving, trend_worsening;
    always_comb begin
        // Compare current V with mean - if below mean and falling, improving
        trend_improving = (v_total_i < v_mean_calc) && (dv_smooth < 0);
        trend_worsening = (v_total_i > v_mean_calc) && (dv_smooth > 0);
    end

    assign violation_rising_o    = rising_flag;
    assign violation_slow_o      = slow_flag;
    assign violation_sat_o       = sat_flag;
    assign dv_dt_raw_o           = dv_reg;
    assign dv_dt_smooth_o        = dv_smooth;
    assign trend_improving_o     = trend_improving;
    assign trend_worsening_o     = trend_worsening;
    assign v_mean_o              = v_mean_calc;
    assign consecutive_rises_o   = consec_rises;
    assign violation_count_o     = violation_count;

    // =========================================================================
    // Perturbative Robustness Monitor (TDAQEC2 Theorem 4)
    // =========================================================================
    // Expected leakage: C·ε/γ_cool where C is a constant ≈ 1.0 (Q8.8)
    // Actual leakage: V(t) / N_stabs
    // Deviation = |actual - expected|
    // Violation if deviation > threshold (2σ ≈ 0.5 in Q8.8 = 0x0080)
    //
    // We compute:
    //   expected_q8_8 = (epsilon * 256) / gamma_cool   [Q8.8 division]
    //   actual_q8_8   = (v_total * 256) / n_stabilizers  [Q8.8 division]
    //   deviation     = |actual - expected|
    //   violation    = deviation > ROBUSTNESS_THRESHOLD

    localparam signed [15:0] ROBUSTNESS_THRESHOLD = 16'sd128;

    logic signed [31:0] expected_leakage;
    logic signed [31:0] actual_leakage;
    logic signed [31:0] leakage_dev_calc;
    logic               robustness_violation_flag;

    always_comb begin
        expected_leakage = 32'sd0;
        actual_leakage   = 32'sd0;
        leakage_dev_calc = 32'sd0;
        robustness_violation_flag = 1'b0;

        if (gamma_cool_i != 16'd0 && n_stabilizers_i != 10'd0) begin
            expected_leakage = ($signed({16'd0, epsilon_i}) << 8) / $signed({16'd0, gamma_cool_i});
            actual_leakage   = ($signed({1'b0, v_total_i}) << 8) / $signed({22'd0, n_stabilizers_i});
            leakage_dev_calc = actual_leakage - expected_leakage;
            if (leakage_dev_calc < 32'sd0) begin
                leakage_dev_calc = -leakage_dev_calc;
            end
            if (leakage_dev_calc > $signed({16'd0, ROBUSTNESS_THRESHOLD})) begin
                robustness_violation_flag = 1'b1;
            end
        end
    end

    logic [15:0] leakage_dev_sat;
    always_comb begin
        if (leakage_dev_calc > 32'sd32767) begin
            leakage_dev_sat = 16'h7FFF;
        end else if (leakage_dev_calc < -32'sd32768) begin
            leakage_dev_sat = 16'h8000;
        end else begin
            leakage_dev_sat = leakage_dev_calc[15:0];
        end
    end

    assign leakage_deviation_o     = leakage_dev_sat;
    assign robustness_violation_o  = robustness_violation_flag;

endmodule
