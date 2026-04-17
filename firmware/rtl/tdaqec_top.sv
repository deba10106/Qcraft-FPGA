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

    // CKL individual violation flags
    output logic                         ckl_violation_rising_o,
    output logic                         ckl_violation_slow_o,
    output logic                         ckl_violation_sat_o,

    // RL action output
    output logic [1:0]                   rl_action_o,

    // Interrupt output
    output logic                         irq_o,

    // Experience buffer interface
    input  logic                         exp_rd_req_i,
    input  logic [9:0]                   exp_rd_addr_i,
    output logic                          exp_rd_valid_o,
    output logic [63:0]                   exp_rd_state_o,
    output logic [3:0]                    exp_rd_action_o,
    output logic signed [15:0]            exp_rd_reward_o,
    output logic [63:0]                   exp_rd_next_state_o,
    output logic                          exp_rd_done_o,
    output logic [10:0]                  exp_fill_level_o,
    output logic                          exp_full_o,

    // Telemetry AXI-Stream output (FR-007)
    output logic                         tlm_tvalid_o,
    input  logic                         tlm_tready_i,
    output logic [63:0]                  tlm_tdata_o,
    output logic                         tlm_tlast_o,
    output logic [7:0]                   tlm_tkeep_o,
    output logic [$clog2(256):0]        tlm_fifo_level_o,
    output logic                         tlm_fifo_full_o,
    output logic                         tlm_fifo_empty_o,
    output logic [31:0]                  tlm_sample_count_o,
    output logic [31:0]                  tlm_dropped_count_o,

    // Module handoff coordination signals (G4: Module 1↔2 protocol)
    output logic                         m1_active_o,         // Module 1 (QEC decoder) is active
    output logic                         m2_active_o,         // Module 2 (TDAQEC cooling) is active
    output logic                         handoff_req_o,       // Handoff request signal
    input  logic                         handoff_ack_i,       // Handoff acknowledgement

    // Spectral gap & robustness monitoring outputs
    output logic [15:0]                  spectral_gap_est_o,  // Estimated spectral gap (Q8.8)
    output logic                         spectral_gap_valid_o, // Spectral gap valid
    output logic [15:0]                  leakage_deviation_o,  // Leakage deviation (Q8.8)
    output logic                         robustness_violation_o // Robustness threshold exceeded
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
    logic tlm_enable;
    logic [15:0] tlm_sample_period;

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

    // Liouvillian calibrator signals
    logic [GAMMA_WIDTH-1:0]           gamma_optimal_calib;
    logic [GAMMA_WIDTH-1:0]           gamma_lro_calib;
    logic [THRESH_WIDTH-1:0]          ckl_v_max_calib;
    logic [THRESH_WIDTH-1:0]          ckl_decay_min_calib;
    logic [15:0]                      margin_optimal_calib;
    logic [9:0]                       n_stabilizers_calib;
    logic                             calib_valid;
    logic [15:0]                      spectral_gap_est;
    logic                             spectral_gap_valid;

    // Robustness monitoring signals
    logic [15:0]                      leakage_deviation;
    logic                             robustness_violation;

    // Handoff coordination signals
    logic                             m1_active_int;
    logic                             m2_active_int;
    logic                             handoff_req_int;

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
        .watchdog_timeout_o        (watchdog_timeout),
        // Cloud connectivity outputs
        .module_ctrl_o             (),
        .tlm_sample_period_o       (tlm_sample_period),
        .tlm_enable_o             (tlm_enable),
        .tlm_net_valid_o           (),
        // Spectral gap & robustness control
        .gap_measure_start_o       (gap_measure_start_int),
        .epsilon_o                 (epsilon_int),
        // Spectral gap & robustness status (read-back from monitors)
        .spectral_gap_est_i       (spectral_gap_est),
        .spectral_gap_valid_i     (spectral_gap_valid),
        .leakage_deviation_i      (leakage_deviation),
        .robustness_violation_i   (robustness_violation),
        // Module activity status
        .m1_active_i              (m1_active_int),
        .m2_active_i              (m2_active_int)
    );

    // Internal wires for config_regs -> liouvillian_calibrator
    logic                     gap_measure_start_int;
    logic [15:0]              epsilon_int;
    logic [4:0]               code_distance_cfg;

    // ======================================================================
    // Liouvillian Calibrator — spectral gap estimation (G5)
    // ======================================================================
    liouvillian_calibrator #(
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .MAX_DISTANCE (17),
        .THRESH_WIDTH (THRESH_WIDTH)
    ) u_liouvillian_calibrator (
        .clk                   (clk),
        .rst_n                 (rst_n),
        .code_distance_i       (code_distance_cfg),
        .gamma_phys_base_i     (gamma_phys),
        .target_logical_err_i  (16'd0),
        .recalibrate_i         (1'b0),
        // Calibrated outputs (available but V_max/decay use config_regs directly)
        .gamma_optimal_o       (gamma_optimal_calib),
        .gamma_lro_o           (gamma_lro_calib),
        .ckl_v_max_o           (ckl_v_max_calib),
        .ckl_decay_min_o       (ckl_decay_min_calib),
        .margin_optimal_o      (margin_optimal_calib),
        .n_stabilizers_o       (n_stabilizers_calib),
        .calibration_valid_o   (calib_valid),
        // Spectral gap measurement
        .gap_measure_start_i   (gap_measure_start_int),
        .v_sample_i            (v_total_o),
        .spectral_gap_est_o    (spectral_gap_est),
        .spectral_gap_valid_o  (spectral_gap_valid)
    );

    // Default code distance to d=7 (most common)
    assign code_distance_cfg = 5'd7;

    // ======================================================================
    // Telemetry Streamer (FR-007)
    // Streams runtime metrics to host via AXI-Stream DMA
    // ======================================================================
     telemetry_streamer #(
        .ACC_WIDTH    (ACC_WIDTH),
        .COUNT_WIDTH  (COUNT_WIDTH),
        .ACTION_WIDTH (4),
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .N_STAB       (N_STAB),
        .FIFO_DEPTH   (256),
        .AXIS_WIDTH   (64)
    ) u_telemetry_streamer (
        .clk                   (clk),
        .rst_n                 (rst_n),
        .enable_i              (tlm_enable),
        .sample_period_i       (tlm_sample_period),
        .trigger_i             (1'b0),               // No external trigger
        .clear_i               (clear_ckl_flags_i),   // Clear on CKL flags clear
        .data_valid_i          (gamma_valid_core),
        .v_total_i             (v_total_o),
        .defect_count_i        (defect_count),
        .action_i              ({2'b00, rl_action}),
        .gamma_effective_i     (gamma_phys),          // Use gamma_phys as effective rate proxy
        .ckl_violation_rising_i(ckl_violation_rising),
        .ckl_violation_slow_i  (ckl_violation_slow),
        .ckl_violation_sat_i   (ckl_violation_sat),
        .safe_state_i          (safe_state_int),
        .trend_improving_i     (trend_improving_int),
        .trend_worsening_i     (trend_worsening_int),
        .custom_field0_i       (v_total_o),           // Duplicate v_total for extended monitoring
        .custom_field1_i       ({16'b0, watchdog_timeout}),
        .m_axis_tvalid         (tlm_tvalid_o),
        .m_axis_tready         (tlm_tready_i),
        .m_axis_tdata          (tlm_tdata_o),
        .m_axis_tlast          (tlm_tlast_o),
        .m_axis_tkeep          (tlm_tkeep_o),
        .fifo_level_o          (tlm_fifo_level_o),
        .fifo_full_o           (tlm_fifo_full_o),
        .fifo_empty_o          (tlm_fifo_empty_o),
        .sample_count_o        (tlm_sample_count_o),
        .dropped_count_o       (tlm_dropped_count_o)
    );

    // ======================================================================
    // TDAQEC Core — syndrome → cooling rate computation (FR-001)
    // ======================================================================
    tdaqec_core #(
        .N_STAB       (N_STAB),
        .WEIGHT_WIDTH (WEIGHT_WIDTH),
        .ACC_WIDTH    (ACC_WIDTH),
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .COUNT_WIDTH  (COUNT_WIDTH)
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
        // Outputs
        .gamma_valid_o    (gamma_valid_core),
        .v_total_o        (v_total_o),
        .gamma_cool_vec_o (gamma_cool_core),
        .defect_count_o   (defect_count),
        .rl_action_o      (rl_action),
        .v_per_stab_o     (),
        .v_max_o          (),
        .gamma_effective_o(),
        .cooling_active_o (),
        .v_delta_o        (),
        .v_mean_o         (),
        .v_history_o      (),
        .action_history_o (),
        // Experience buffer
        .exp_rd_req_i     (exp_rd_req_i),
        .exp_rd_addr_i    (exp_rd_addr_i),
        .exp_rd_valid_o   (exp_rd_valid_o),
        .exp_rd_state_o   (exp_rd_state_o),
        .exp_rd_action_o  (exp_rd_action_o),
        .exp_rd_reward_o  (exp_rd_reward_o),
        .exp_rd_next_state_o(exp_rd_next_state_o),
        .exp_rd_done_o    (exp_rd_done_o),
        .exp_fill_level_o (exp_fill_level_o),
        .exp_full_o       (exp_full_o),
        // CKL violation inputs
        .ckl_violation_i  (ckl_violation_rising | ckl_violation_slow | ckl_violation_sat),
        .ckl_saturation_i (ckl_violation_sat)
    );

    // ======================================================================
    // CKL Monitor — Lyapunov trend analysis (FR-006)
    // ======================================================================
    ckl_monitor #(
        .ACC_WIDTH    (ACC_WIDTH),
        .COUNT_WIDTH  (COUNT_WIDTH),
        .HISTORY_LEN  (16),
        .SMOOTH_SHIFT (3)
    ) u_ckl_monitor (
        .clk               (clk),
        .rst_n             (rst_n),
        .valid_i           (gamma_valid_core),
        .v_total_i         (v_total_o),
        .defect_count_i    (defect_count),
        .min_decay_step_i  (ckl_min_decay),
        .v_min_for_check_i (ckl_v_min),
        .v_max_allowed_i   (ckl_v_max),
        .clear_flags_i     (clear_ckl_flags_i),
        .violation_rising_o(ckl_violation_rising),
        .violation_slow_o  (ckl_violation_slow),
        .violation_sat_o   (ckl_violation_sat),
        .dv_dt_raw_o       (dv_dt_raw),
        .dv_dt_smooth_o    (dv_dt_smooth),
        .trend_improving_o (trend_improving_int),
        .trend_worsening_o (trend_worsening_int),
        .v_mean_o          (v_mean_ckl),
        .consecutive_rises_o(consecutive_rises),
        .violation_count_o (ckl_violation_count),
        // Robustness monitoring inputs (G6)
        .epsilon_i          (epsilon_int),
        .gamma_cool_i       (gamma_phys),
        .n_stabilizers_i    (n_stabilizers_calib),
        .leakage_deviation_o(leakage_deviation),
        .robustness_violation_o(robustness_violation)
    );

    // ======================================================================
    // Safety Interlock — gamma clamping, watchdog, kill (FR-002)
    // ======================================================================
    safety_interlock #(
        .N_STAB       (N_STAB),
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .POWER_WIDTH  (POWER_WIDTH),
        .WDT_WIDTH    (16)
    ) u_safety_interlock (
        .clk               (clk),
        .rst_n             (rst_n),
        .valid_i           (gamma_valid_core),
        .gamma_in_i        (gamma_cool_core),
        .gamma_max_i       (DEFAULT_GAMMA_MAX),
        .power_max_i       (DEFAULT_POWER_MAX),
        .slew_rate_max_i   (DEFAULT_SLEW_RATE),
        .watchdog_timeout_i(watchdog_timeout),
        .watchdog_kick_i   (watchdog_kick_i),
        .violation_rising_i(ckl_violation_rising),
        .violation_slow_i  (ckl_violation_slow),
        .violation_sat_i   (ckl_violation_sat),
        .kill_i            (kill_i),
        .valid_o           (),
        .gamma_out_o       (gamma_cool_vec_o),
        .safe_state_o      (safe_state_int),
        .power_exceeded_o  (power_exceeded_int),
        .watchdog_expired_o(watchdog_expired_int),
        .total_power_o     (total_power_int)
    );

    // Wire safety interlock outputs to top-level
    assign safe_state_o        = safe_state_int;
    assign watchdog_expired_o  = watchdog_expired_int;
    assign total_power_o       = total_power_int;
    assign trend_improving_o   = trend_improving_int;
    assign trend_worsening_o   = trend_worsening_int;
    assign ckl_violation_count_o = ckl_violation_count;

    // Wire spectral gap & robustness outputs to top-level
    assign spectral_gap_est_o      = spectral_gap_est;
    assign spectral_gap_valid_o    = spectral_gap_valid;
    assign leakage_deviation_o     = leakage_deviation;
    assign robustness_violation_o  = robustness_violation;

    // ======================================================================
    // Module Handoff Coordination (G4: Module 1↔2 protocol)
    // COOLING_ONLY (m2_active) → HANDOFF_TO_DQEC → DQEC_ACTIVE (m1_active)
    // → HANDOFF_TO_COOLING → COOLING_ONLY
    // ======================================================================
    typedef enum logic [2:0] {
        HANDOFF_COOLING_ONLY,
        HANDOFF_TO_DQEC,
        HANDOFF_DQEC_ACTIVE,
        HANDOFF_TO_COOLING
    } handoff_state_t;

    handoff_state_t handoff_state, handoff_next;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            handoff_state <= HANDOFF_COOLING_ONLY;
        end else begin
            handoff_state <= handoff_next;
        end
    end

    always_comb begin
        handoff_next = handoff_state;
        m1_active_int = 1'b0;
        m2_active_int = 1'b0;
        handoff_req_int = 1'b0;

        case (handoff_state)
            HANDOFF_COOLING_ONLY: begin
                m2_active_int = 1'b1;
                if (handoff_ack_i) begin
                    handoff_next = HANDOFF_TO_DQEC;
                end
            end
            HANDOFF_TO_DQEC: begin
                handoff_req_int = 1'b1;
                if (handoff_ack_i) begin
                    handoff_next = HANDOFF_DQEC_ACTIVE;
                end
            end
            HANDOFF_DQEC_ACTIVE: begin
                m1_active_int = 1'b1;
                if (handoff_ack_i && !handoff_req_o) begin
                    handoff_next = HANDOFF_TO_COOLING;
                end
            end
            HANDOFF_TO_COOLING: begin
                if (!handoff_ack_i) begin
                    handoff_next = HANDOFF_COOLING_ONLY;
                end
            end
            default: handoff_next = HANDOFF_COOLING_ONLY;
        endcase
    end

    assign m1_active_o     = m1_active_int;
    assign m2_active_o     = m2_active_int;
    assign handoff_req_o   = handoff_req_int;

    // CKL Safety Assertions (Plan Section 1.1 — formal properties)
    logic assert_v_exceeded;
    logic assert_gamma_violated;
    logic assert_slew_violated;
    logic assert_consecutive_rises;
    logic assert_safe_invariant;

    ckl_safety_assertions #(
        .N_STAB      (N_STAB),
        .GAMMA_WIDTH (GAMMA_WIDTH),
        .ACC_WIDTH   (ACC_WIDTH),
        .POWER_WIDTH (POWER_WIDTH)
    ) u_ckl_safety_assertions (
        .clk                        (clk),
        .rst_n                      (rst_n),
        .gamma_valid_i              (gamma_valid_core),
        .v_total_i                  (v_total_o),
        .gamma_cool_vec_i           (gamma_cool_core),
        .violation_rising_i         (ckl_violation_rising),
        .violation_slow_i           (ckl_violation_slow),
        .violation_sat_i            (ckl_violation_sat),
        .safe_state_i               (safe_state_int),
        .gamma_max_i                (DEFAULT_GAMMA_MAX),
        .power_max_i                (DEFAULT_POWER_MAX),
        .slew_rate_max_i            (DEFAULT_SLEW_RATE),
        .kill_i                     (kill_i),
        .watchdog_expired_i         (watchdog_expired_int),
        .v_max_assert_i             (ckl_v_max),
        .max_consecutive_rises_i    (8'd4),
        .assert_v_exceeded_o        (assert_v_exceeded),
        .assert_gamma_violated_o    (assert_gamma_violated),
        .assert_slew_violated_o     (assert_slew_violated),
        .assert_consecutive_rises_o (assert_consecutive_rises),
        .assert_safe_invariant_o    (assert_safe_invariant)
    );

endmodule
