`timescale 1ns/1ps

module tdaqec_top #(
    parameter int N_STAB        = 48,
    parameter int WEIGHT_WIDTH  = 16,
    parameter int ACC_WIDTH     = 32,
    parameter int GAMMA_WIDTH   = 16,
    parameter int COUNT_WIDTH   = 8,
    parameter int ADDR_WIDTH    = 8,
    parameter int DATA_WIDTH    = 32,
    parameter int POWER_WIDTH   = 32
) (
    input  logic                         clk,
    input  logic                         rst_n,
    input  logic                         kill_i,
    input  logic                         watchdog_kick_i,
    input  logic                         clear_ckl_flags_i,

    input  logic                         cfg_req_i,
    input  logic                         cfg_we_i,
    input  logic [ADDR_WIDTH-1:0]        cfg_addr_i,
    input  logic [DATA_WIDTH-1:0]        cfg_wdata_i,
    output logic [DATA_WIDTH-1:0]        cfg_rdata_o,
    output logic                         cfg_ready_o,

    input  logic                         syndrome_valid_i,
    input  logic [N_STAB*2-1:0]          syndrome_vec_i,

    output logic                         gamma_valid_o,
    output logic [ACC_WIDTH-1:0]         v_total_o,
    output logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_vec_o,

    // Safety status
    output logic                         safe_state_o,
    output logic                         watchdog_expired_o,
    output logic [POWER_WIDTH-1:0]       total_power_o,

    // CKL trend analysis
    output logic                         trend_improving_o,
    output logic                         trend_worsening_o,

    // CKL aggregate violation count (for telemetry)
    output logic [31:0]                  ckl_violation_count_o,

    // Interrupt output
    output logic                         irq_o,

    // Experience buffer interface
    input  logic                         exp_rd_req_i,
    input  logic [9:0]                   exp_rd_addr_i,
    output logic                         exp_rd_valid_o,
    output logic [63:0]                  exp_rd_state_o,
    output logic [3:0]                   exp_rd_action_o,
    output logic signed [15:0]           exp_rd_reward_o,
    output logic [63:0]                  exp_rd_next_state_o,
    output logic                         exp_rd_done_o,
    output logic [10:0]                  exp_fill_level_o,
    output logic                         exp_full_o
);

    logic [GAMMA_WIDTH-1:0]            gamma_phys;
    logic [15:0]                       margin_q1_15;
    logic [N_STAB*WEIGHT_WIDTH-1:0]   weight_vec;

    // RL weights from config_regs
    logic signed [7:0]  rl_h0_wv, rl_h0_wc, rl_h1_wv, rl_h1_wc;
    logic signed [7:0]  rl_h2_wv, rl_h2_wc, rl_h3_wv, rl_h3_wc;
    logic signed [15:0] rl_h0_b, rl_h1_b, rl_h2_b, rl_h3_b;
    logic signed [7:0]  rl_o0_wh0, rl_o0_wh1, rl_o0_wh2, rl_o0_wh3;
    logic signed [7:0]  rl_o1_wh0, rl_o1_wh1, rl_o1_wh2, rl_o1_wh3;
    logic signed [7:0]  rl_o2_wh0, rl_o2_wh1, rl_o2_wh2, rl_o2_wh3;
    logic signed [7:0]  rl_o3_wh0, rl_o3_wh1, rl_o3_wh2, rl_o3_wh3;
    logic signed [15:0] rl_o0_b, rl_o1_b, rl_o2_b, rl_o3_b;

    // CKL thresholds from config_regs
    logic [ACC_WIDTH-1:0] ckl_min_decay;
    logic [ACC_WIDTH-1:0] ckl_v_min;
    logic [ACC_WIDTH-1:0] ckl_v_max;

    // Control from config_regs
    logic rl_enable;
    logic [15:0] watchdog_timeout;

    // dV/dt from ckl_monitor
    logic signed [ACC_WIDTH:0] dv_dt_raw;
    logic signed [ACC_WIDTH:0] dv_dt_smooth;

    // Safety interlock status
    logic safe_state_int;
    logic power_exceeded_int;
    logic watchdog_expired_int;
    logic [POWER_WIDTH-1:0] total_power_int;

    // CKL trend outputs
    logic trend_improving_int;
    logic trend_worsening_int;
    logic [ACC_WIDTH-1:0] v_mean_ckl;
    logic [$clog2(16):0] consecutive_rises;
    logic [31:0]          ckl_violation_count;

    // Default limits for safety interlock
    localparam logic [GAMMA_WIDTH-1:0] DEFAULT_GAMMA_MAX     = 16'hF000;
    localparam logic [POWER_WIDTH-1:0] DEFAULT_POWER_MAX    = 32'h00100000;
    localparam logic [GAMMA_WIDTH-1:0] DEFAULT_SLEW_RATE    = 16'h1000;
    localparam logic [15:0]            DEFAULT_WDT_TIMEOUT  = 16'hFFFF;

    logic [COUNT_WIDTH-1:0]           defect_count;
    logic [N_STAB*GAMMA_WIDTH-1:0]   gamma_cool_core;
    logic                             gamma_valid_core;
    logic [1:0]                       rl_action;

    logic                             ckl_violation_rising;
    logic                             ckl_violation_slow;
    logic                             ckl_violation_sat;

    config_regs #(
        .N_STAB       (N_STAB),
        .WEIGHT_WIDTH (WEIGHT_WIDTH),
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .ACC_WIDTH    (ACC_WIDTH),
        .COUNT_WIDTH  (COUNT_WIDTH),
        .ADDR_WIDTH   (ADDR_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH),
        .POWER_WIDTH  (POWER_WIDTH)
    ) u_config_regs (
        .clk             (clk),
        .rst_n           (rst_n),
        .cfg_req_i       (cfg_req_i),
        .cfg_we_i        (cfg_we_i),
        .cfg_addr_i      (cfg_addr_i),
        .cfg_wdata_i     (cfg_wdata_i),
        .cfg_rdata_o     (cfg_rdata_o),
        .cfg_ready_o     (cfg_ready_o),
        .gamma_phys_o    (gamma_phys),
        .margin_q1_15_o  (margin_q1_15),
        .weight_vec_o    (weight_vec),
        // RL weight outputs
        .rl_h0_wv_o (rl_h0_wv), .rl_h0_wc_o (rl_h0_wc), .rl_h0_b_o (rl_h0_b),
        .rl_h1_wv_o (rl_h1_wv), .rl_h1_wc_o (rl_h1_wc), .rl_h1_b_o (rl_h1_b),
        .rl_h2_wv_o (rl_h2_wv), .rl_h2_wc_o (rl_h2_wc), .rl_h2_b_o (rl_h2_b),
        .rl_h3_wv_o (rl_h3_wv), .rl_h3_wc_o (rl_h3_wc), .rl_h3_b_o (rl_h3_b),
        .rl_o0_wh0_o (rl_o0_wh0), .rl_o0_wh1_o (rl_o0_wh1), .rl_o0_wh2_o (rl_o0_wh2), .rl_o0_wh3_o (rl_o0_wh3), .rl_o0_b_o (rl_o0_b),
        .rl_o1_wh0_o (rl_o1_wh0), .rl_o1_wh1_o (rl_o1_wh1), .rl_o1_wh2_o (rl_o1_wh2), .rl_o1_wh3_o (rl_o1_wh3), .rl_o1_b_o (rl_o1_b),
        .rl_o2_wh0_o (rl_o2_wh0), .rl_o2_wh1_o (rl_o2_wh1), .rl_o2_wh2_o (rl_o2_wh2), .rl_o2_wh3_o (rl_o2_wh3), .rl_o2_b_o (rl_o2_b),
        .rl_o3_wh0_o (rl_o3_wh0), .rl_o3_wh1_o (rl_o3_wh1), .rl_o3_wh2_o (rl_o3_wh2), .rl_o3_wh3_o (rl_o3_wh3), .rl_o3_b_o (rl_o3_b),
        // CKL thresholds
        .ckl_min_decay_o (ckl_min_decay),
        .ckl_v_min_o     (ckl_v_min),
        .ckl_v_max_o     (ckl_v_max),
        // Status inputs
        .status_v_total_i          (v_total_o),
        .status_defect_count_i     (defect_count),
        .status_violation_rising_i (ckl_violation_rising),
        .status_violation_slow_i   (ckl_violation_slow),
        .status_violation_sat_i    (ckl_violation_sat),
        .status_action_i           (rl_action),
        // Extended status inputs
        .status_safe_state_i       (safe_state_int),
        .status_watchdog_expired_i (watchdog_expired_int),
        .status_power_exceeded_i   (power_exceeded_int),
        .status_trend_improving_i  (trend_improving_int),
        .status_trend_worsening_i  (trend_worsening_int),
        .status_total_power_i      (total_power_int),
        // Interrupt output
        .irq_o                     (irq_o),
        // Control outputs
        .rl_enable_o               (rl_enable),
        .watchdog_timeout_o        (watchdog_timeout)
    );

    tdaqec_core #(
        .N_STAB       (N_STAB),
        .WEIGHT_WIDTH (WEIGHT_WIDTH),
        .ACC_WIDTH    (ACC_WIDTH),
        .GAMMA_WIDTH  (GAMMA_WIDTH)
    ) u_tdaqec_core (
        .clk              (clk),
        .rst_n            (rst_n),
        .syndrome_valid_i (syndrome_valid_i),
        .syndrome_vec_i   (syndrome_vec_i),
        .weight_vec_i     (weight_vec),
        .gamma_phys_i     (gamma_phys),
        .margin_q1_15_i   (margin_q1_15),
        .rl_enable_i      (rl_enable),
        // RL weights
        .rl_h0_wv_i (rl_h0_wv), .rl_h0_wc_i (rl_h0_wc), .rl_h0_b_i (rl_h0_b),
        .rl_h1_wv_i (rl_h1_wv), .rl_h1_wc_i (rl_h1_wc), .rl_h1_b_i (rl_h1_b),
        .rl_h2_wv_i (rl_h2_wv), .rl_h2_wc_i (rl_h2_wc), .rl_h2_b_i (rl_h2_b),
        .rl_h3_wv_i (rl_h3_wv), .rl_h3_wc_i (rl_h3_wc), .rl_h3_b_i (rl_h3_b),
        .rl_o0_wh0_i (rl_o0_wh0), .rl_o0_wh1_i (rl_o0_wh1), .rl_o0_wh2_i (rl_o0_wh2), .rl_o0_wh3_i (rl_o0_wh3), .rl_o0_b_i (rl_o0_b),
        .rl_o1_wh0_i (rl_o1_wh0), .rl_o1_wh1_i (rl_o1_wh1), .rl_o1_wh2_i (rl_o1_wh2), .rl_o1_wh3_i (rl_o1_wh3), .rl_o1_b_i (rl_o1_b),
        .rl_o2_wh0_i (rl_o2_wh0), .rl_o2_wh1_i (rl_o2_wh1), .rl_o2_wh2_i (rl_o2_wh2), .rl_o2_wh3_i (rl_o2_wh3), .rl_o2_b_i (rl_o2_b),
        .rl_o3_wh0_i (rl_o3_wh0), .rl_o3_wh1_i (rl_o3_wh1), .rl_o3_wh2_i (rl_o3_wh2), .rl_o3_wh3_i (rl_o3_wh3), .rl_o3_b_i (rl_o3_b),
        .gamma_valid_o    (gamma_valid_core),
        .v_total_o        (v_total_o),
        .gamma_cool_vec_o (gamma_cool_core),
        .defect_count_o   (defect_count),
        .rl_action_o      (rl_action),
        // New outputs (unused at top level, but connected to avoid warnings)
        .v_per_stab_o     (),  // Could expose for telemetry
        .v_max_o          (),  // Could expose for telemetry
        .gamma_effective_o(),  // Could expose for telemetry
        .cooling_active_o (),  // Could expose for telemetry
        .v_delta_o        (),  // State encoder output
        .v_mean_o         (),  // State encoder output
        .v_history_o      (),  // State encoder output
        .action_history_o (),  // State encoder output
        // Experience buffer interface
        .exp_rd_req_i       (exp_rd_req_i),
        .exp_rd_addr_i      (exp_rd_addr_i),
        .exp_rd_valid_o     (exp_rd_valid_o),
        .exp_rd_state_o     (exp_rd_state_o),
        .exp_rd_action_o    (exp_rd_action_o),
        .exp_rd_reward_o    (exp_rd_reward_o),
        .exp_rd_next_state_o(exp_rd_next_state_o),
        .exp_rd_done_o      (exp_rd_done_o),
        .exp_fill_level_o   (exp_fill_level_o),
        .exp_full_o         (exp_full_o),
        // CKL violation inputs for reward shaping
        .ckl_violation_i    (ckl_violation_rising | ckl_violation_slow),
        .ckl_saturation_i   (ckl_violation_sat)
    );

    // Safety interlock around cooling rates
    safety_interlock #(
        .N_STAB      (N_STAB),
        .GAMMA_WIDTH (GAMMA_WIDTH),
        .POWER_WIDTH (POWER_WIDTH),
        .WDT_WIDTH   (16)
    ) u_safety_interlock (
        .clk                (clk),
        .rst_n              (rst_n),
        .valid_i            (gamma_valid_core),
        .gamma_in_i         (gamma_cool_core),
        .gamma_max_i        (DEFAULT_GAMMA_MAX),
        .power_max_i        (DEFAULT_POWER_MAX),
        .slew_rate_max_i    (DEFAULT_SLEW_RATE),
        .watchdog_timeout_i (watchdog_timeout),
        .watchdog_kick_i    (watchdog_kick_i),
        .violation_rising_i (ckl_violation_rising),
        .violation_slow_i   (ckl_violation_slow),
        .violation_sat_i    (ckl_violation_sat),
        .kill_i             (kill_i),
        .valid_o            (gamma_valid_o),
        .gamma_out_o        (gamma_cool_vec_o),
        .safe_state_o       (safe_state_int),
        .power_exceeded_o   (power_exceeded_int),
        .watchdog_expired_o (watchdog_expired_int),
        .total_power_o      (total_power_int)
    );

    assign safe_state_o       = safe_state_int;
    assign watchdog_expired_o = watchdog_expired_int;
    assign total_power_o      = total_power_int;

    // CKL / Lyapunov monitor (Layer 6: Monitoring)
    ckl_monitor #(
        .ACC_WIDTH   (ACC_WIDTH),
        .COUNT_WIDTH (COUNT_WIDTH),
        .HISTORY_LEN (16),
        .SMOOTH_SHIFT (3)
    ) u_ckl_monitor (
        .clk                   (clk),
        .rst_n                 (rst_n),
        .valid_i               (gamma_valid_core),
        .v_total_i             (v_total_o),
        .defect_count_i        (defect_count),
        // Configurable thresholds
        .min_decay_step_i      (ckl_min_decay),
        .v_min_for_check_i     (ckl_v_min),
        .v_max_allowed_i       (ckl_v_max),
        // Clear flags
        .clear_flags_i         (clear_ckl_flags_i),
        // Outputs
        .violation_rising_o    (ckl_violation_rising),
        .violation_slow_o      (ckl_violation_slow),
        .violation_sat_o       (ckl_violation_sat),
        .dv_dt_raw_o           (dv_dt_raw),
        .dv_dt_smooth_o        (dv_dt_smooth),
        .trend_improving_o     (trend_improving_int),
        .trend_worsening_o     (trend_worsening_int),
        .v_mean_o              (v_mean_ckl),
        .consecutive_rises_o   (consecutive_rises),
        .violation_count_o     (ckl_violation_count)
    );

    assign trend_improving_o = trend_improving_int;
    assign trend_worsening_o = trend_worsening_int;

    assign ckl_violation_count_o = ckl_violation_count;

endmodule
