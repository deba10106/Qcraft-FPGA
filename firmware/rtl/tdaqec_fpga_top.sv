`timescale 1ns/1ps

// FPGA-level top wrapper: I/Q frontend + TDAQEC core top.
//
// This module connects a simplified digital I/Q frontend (syndrome_detector)
// to the existing tdaqec_top, providing a more realistic integration point
// for hardware where DDC/FIR/demod feed per-stabilizer I/Q samples.

module tdaqec_fpga_top #(
    parameter int N_STAB        = 48,
    parameter int WEIGHT_WIDTH  = 16,
    parameter int ACC_WIDTH     = 32,
    parameter int GAMMA_WIDTH   = 16,
    parameter int COUNT_WIDTH   = 8,
    parameter int IQ_WIDTH      = 12,
    parameter int ADDR_WIDTH    = 8,
    parameter int DATA_WIDTH    = 32,
    parameter int POWER_WIDTH   = 32,
    parameter int CONF_WIDTH    = 8
) (
    input  logic                               clk,
    input  logic                               rst_n,
    input  logic                               kill_i,
    input  logic                               watchdog_kick_i,
    input  logic                               clear_ckl_flags_i,

    // Config bus (same as tdaqec_top)
    input  logic                               cfg_req_i,
    input  logic                               cfg_we_i,
    input  logic [ADDR_WIDTH-1:0]              cfg_addr_i,
    input  logic [DATA_WIDTH-1:0]              cfg_wdata_i,
    output logic [DATA_WIDTH-1:0]              cfg_rdata_o,
    output logic                               cfg_ready_o,

    // I/Q samples for each stabilizer
    input  logic                               iq_valid_i,
    input  logic [N_STAB*2*IQ_WIDTH-1:0]       iq_vec_i,

    // Outputs from the TDAQEC system
    output logic                               gamma_valid_o,
    output logic [ACC_WIDTH-1:0]               v_total_o,
    output logic [N_STAB*GAMMA_WIDTH-1:0]      gamma_cool_vec_o,

    // Safety status
    output logic                               safe_state_o,
    output logic                               watchdog_expired_o,
    output logic [POWER_WIDTH-1:0]             total_power_o,

    // CKL trend
    output logic                               trend_improving_o,
    output logic                               trend_worsening_o,

    // CKL violation flags
    output logic                               ckl_violation_rising_o,
    output logic                               ckl_violation_slow_o,
    output logic                               ckl_violation_sat_o,
    output logic [31:0]                        ckl_violation_count_o,

    // RL action output
    output logic [1:0]                         rl_action_o,

    // Syndrome detector status
    output logic [$clog2(N_STAB):0]            ambiguous_count_o,

    // Interrupt output
    output logic                               irq_o,

    // Experience buffer interface
    input  logic                               exp_rd_req_i,
    input  logic [9:0]                         exp_rd_addr_i,
    output logic                               exp_rd_valid_o,
    output logic [63:0]                        exp_rd_state_o,
    output logic [3:0]                         exp_rd_action_o,
    output logic signed [15:0]                 exp_rd_reward_o,
    output logic [63:0]                        exp_rd_next_state_o,
    output logic                               exp_rd_done_o,
    output logic [10:0]                        exp_fill_level_o,
    output logic                               exp_full_o,

    // Telemetry AXI-Stream output (FR-007)
    output logic                               tlm_tvalid_o,
    input  logic                               tlm_tready_i,
    output logic [63:0]                        tlm_tdata_o,
    output logic                               tlm_tlast_o,
    output logic [7:0]                         tlm_tkeep_o,
    output logic [$clog2(256):0]              tlm_fifo_level_o,
    output logic                               tlm_fifo_full_o,
    output logic                               tlm_fifo_empty_o,
    output logic [31:0]                        tlm_sample_count_o,
    output logic [31:0]                        tlm_dropped_count_o,

    // Module handoff coordination (G4)
    output logic                               m1_active_o,
    output logic                               m2_active_o,
    output logic                               handoff_req_o,
    input  logic                               handoff_ack_i,

    // Spectral gap & robustness monitoring (G5/G6)
    output logic [15:0]                        spectral_gap_est_o,
    output logic                               spectral_gap_valid_o,
    output logic [15:0]                        leakage_deviation_o,
    output logic                               robustness_violation_o
);

    // Integrated/decimated I/Q between ADC-like input and syndrome detector
    logic                               iq_int_valid;
    logic [N_STAB*2*IQ_WIDTH-1:0]       iq_int_vec;

    // Syndrome signals between frontend and TDAQEC top
    logic                               syndrome_valid;
    logic [N_STAB*2-1:0]                syndrome_vec;
    logic [N_STAB*CONF_WIDTH-1:0]       confidence_vec;
    logic [$clog2(N_STAB):0]            ambiguous_count;

    // Default thresholds for syndrome detector
    localparam logic [IQ_WIDTH:0] DEFAULT_MAG_LOW  = 13'd16;
    localparam logic [IQ_WIDTH:0] DEFAULT_MAG_HIGH = 13'd48;

    // Frontend: integrate + decimate I/Q, then map to syndromes
    iq_integrate_decimate #(
        .N_STAB   (N_STAB),
        .IQ_WIDTH (IQ_WIDTH),
        .DECIM    (4)
    ) u_iq_integrate_decimate (
        .clk             (clk),
        .rst_n           (rst_n),
        .sample_valid_i  (iq_valid_i),
        .sample_iq_vec_i (iq_vec_i),
        .out_valid_o     (iq_int_valid),
        .out_iq_vec_o    (iq_int_vec)
    );

    syndrome_detector #(
        .N_STAB     (N_STAB),
        .IQ_WIDTH   (IQ_WIDTH),
        .CONF_WIDTH (CONF_WIDTH)
    ) u_syndrome_detector (
        .clk               (clk),
        .rst_n             (rst_n),
        .valid_i           (iq_int_valid),
        .iq_vec_i          (iq_int_vec),
        .mag_thresh_low_i  (DEFAULT_MAG_LOW),
        .mag_thresh_high_i (DEFAULT_MAG_HIGH),
        .valid_o           (syndrome_valid),
        .syndrome_vec_o    (syndrome_vec),
        .confidence_vec_o  (confidence_vec),
        .ambiguous_count_o (ambiguous_count)
    );

    assign ambiguous_count_o = ambiguous_count;

    // Core TDAQEC top (syndrome-driven)
    tdaqec_top #(
        .N_STAB       (N_STAB),
        .WEIGHT_WIDTH (WEIGHT_WIDTH),
        .ACC_WIDTH    (ACC_WIDTH),
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .COUNT_WIDTH  (COUNT_WIDTH),
        .ADDR_WIDTH   (ADDR_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH),
        .POWER_WIDTH  (POWER_WIDTH)
    ) u_tdaqec_top (
        .clk               (clk),
        .rst_n             (rst_n),
        .kill_i            (kill_i),
        .watchdog_kick_i   (watchdog_kick_i),
        .clear_ckl_flags_i (clear_ckl_flags_i),
        .cfg_req_i         (cfg_req_i),
        .cfg_we_i          (cfg_we_i),
        .cfg_addr_i        (cfg_addr_i),
        .cfg_wdata_i       (cfg_wdata_i),
        .cfg_rdata_o       (cfg_rdata_o),
        .cfg_ready_o       (cfg_ready_o),
        .syndrome_valid_i  (syndrome_valid),
        .syndrome_vec_i    (syndrome_vec),
        .gamma_valid_o     (gamma_valid_o),
        .v_total_o         (v_total_o),
        .gamma_cool_vec_o  (gamma_cool_vec_o),
        .safe_state_o      (safe_state_o),
        .watchdog_expired_o(watchdog_expired_o),
        .total_power_o     (total_power_o),
        .trend_improving_o (trend_improving_o),
        .trend_worsening_o (trend_worsening_o),
        .ckl_violation_count_o  (ckl_violation_count_o),
        .ckl_violation_rising_o (ckl_violation_rising_o),
        .ckl_violation_slow_o   (ckl_violation_slow_o),
        .ckl_violation_sat_o    (ckl_violation_sat_o),
        .rl_action_o            (rl_action_o),
        .irq_o             (irq_o),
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
        // Telemetry AXI-Stream
        .tlm_tvalid_o       (tlm_tvalid_o),
        .tlm_tready_i       (tlm_tready_i),
        .tlm_tdata_o        (tlm_tdata_o),
        .tlm_tlast_o        (tlm_tlast_o),
        .tlm_tkeep_o        (tlm_tkeep_o),
        .tlm_fifo_level_o   (tlm_fifo_level_o),
        .tlm_fifo_full_o    (tlm_fifo_full_o),
        .tlm_fifo_empty_o   (tlm_fifo_empty_o),
        .tlm_sample_count_o (tlm_sample_count_o),
        .tlm_dropped_count_o(tlm_dropped_count_o),
        // Module handoff coordination (G4)
        .m1_active_o          (m1_active_o),
        .m2_active_o          (m2_active_o),
        .handoff_req_o        (handoff_req_o),
        .handoff_ack_i        (handoff_ack_i),
        // Spectral gap & robustness monitoring (G5/G6)
        .spectral_gap_est_o  (spectral_gap_est_o),
        .spectral_gap_valid_o(spectral_gap_valid_o),
        .leakage_deviation_o (leakage_deviation_o),
        .robustness_violation_o(robustness_violation_o)
    );

endmodule
