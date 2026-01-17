`timescale 1ns/1ps

// Qcraft-FPGA combined top-level: Module 1 (decoder/feedback) + Module 2 (TDAQEC).
//
// This wrapper instantiates:
//   - module1_top: syndrome measurement, decoder engine, feedback controller
//   - tdaqec_fpga_top: I/Q frontend and autonomous TDAQEC cooling core
//
// It exposes separate control/telemetry interfaces for each module so that
// Desktop or a higher-level orchestrator can configure and monitor them
// independently.

module qcraft_fpga_top #(
    // Module 1 parameters
    parameter int M1_N_STAB      = 64,
    parameter int M1_CORR_WIDTH  = 64,
    // Module 2 parameters (match tdaqec_fpga_top defaults)
    parameter int M2_N_STAB      = 48,
    parameter int M2_WEIGHT_WIDTH= 16,
    parameter int M2_ACC_WIDTH   = 32,
    parameter int M2_GAMMA_WIDTH = 16,
    parameter int M2_COUNT_WIDTH = 8,
    parameter int M2_IQ_WIDTH    = 12,
    parameter int M2_ADDR_WIDTH  = 8,
    parameter int M2_DATA_WIDTH  = 32,
    parameter int M2_POWER_WIDTH = 32,
    parameter int M2_CONF_WIDTH  = 8
) (
    input  logic                           clk,
    input  logic                           rst_n,

    // ------------------------------------------------------------------
    // Module 1 interface (decoder/feedback)
    // ------------------------------------------------------------------
    // Measurement interface
    input  logic [31:0]                    m1_meas_data_i,
    input  logic                           m1_meas_valid_i,
    input  logic                           m1_round_start_i,
    input  logic                           m1_round_end_i,

    // Control-plane interface for Module 1
    input  logic                           m1_cfg_wr_en_i,
    input  logic                           m1_cfg_rd_en_i,
    input  logic [15:0]                    m1_cfg_addr_i,
    input  logic [31:0]                    m1_cfg_wdata_i,
    output logic [31:0]                    m1_cfg_rdata_o,

    // Correction command output toward QICK/Qubec or DAC/control fabric
    output logic [M1_CORR_WIDTH-1:0]       m1_corr_cmd_o,
    output logic                           m1_corr_cmd_valid_o,

    // Module 1 telemetry control
    input  logic                           m1_tlm_enable_i,
    input  logic [15:0]                    m1_tlm_sample_period_i,
    input  logic                           m1_tlm_trigger_i,
    input  logic                           m1_tlm_clear_i,

    // Module 1 telemetry AXI-Stream output
    output logic                           m1_tlm_tvalid_o,
    input  logic                           m1_tlm_tready_i,
    output logic [63:0]                    m1_tlm_tdata_o,
    output logic                           m1_tlm_tlast_o,
    output logic [7:0]                     m1_tlm_tkeep_o,

    // ------------------------------------------------------------------
    // Module 2 interface (TDAQEC cooling core)
    // ------------------------------------------------------------------
    input  logic                           m2_kill_i,
    input  logic                           m2_watchdog_kick_i,
    input  logic                           m2_clear_ckl_flags_i,

    // Config bus (Module 2)
    input  logic                           m2_cfg_req_i,
    input  logic                           m2_cfg_we_i,
    input  logic [M2_ADDR_WIDTH-1:0]       m2_cfg_addr_i,
    input  logic [M2_DATA_WIDTH-1:0]       m2_cfg_wdata_i,
    output logic [M2_DATA_WIDTH-1:0]       m2_cfg_rdata_o,
    output logic                           m2_cfg_ready_o,

    // I/Q samples for each stabilizer (Module 2)
    input  logic                           m2_iq_valid_i,
    input  logic [M2_N_STAB*2*M2_IQ_WIDTH-1:0] m2_iq_vec_i,

    // Outputs from the TDAQEC system
    output logic                           m2_gamma_valid_o,
    output logic [M2_ACC_WIDTH-1:0]        m2_v_total_o,
    output logic [M2_N_STAB*M2_GAMMA_WIDTH-1:0] m2_gamma_cool_vec_o,

    // Safety status
    output logic                           m2_safe_state_o,
    output logic                           m2_watchdog_expired_o,
    output logic [M2_POWER_WIDTH-1:0]      m2_total_power_o,

    // CKL trend
    output logic                           m2_trend_improving_o,
    output logic                           m2_trend_worsening_o,

    // Syndrome detector status
    output logic [$clog2(M2_N_STAB):0]     m2_ambiguous_count_o,

    // Interrupt output
    output logic                           m2_irq_o,

    // Experience buffer interface (Module 2)
    input  logic                           m2_exp_rd_req_i,
    input  logic [9:0]                     m2_exp_rd_addr_i,
    output logic                           m2_exp_rd_valid_o,
    output logic [63:0]                    m2_exp_rd_state_o,
    output logic [3:0]                     m2_exp_rd_action_o,
    output logic signed [15:0]             m2_exp_rd_reward_o,
    output logic [63:0]                    m2_exp_rd_next_state_o,
    output logic                           m2_exp_rd_done_o,
    output logic [10:0]                    m2_exp_fill_level_o,
    output logic                           m2_exp_full_o
);

    // ------------------------------------------------------------------
    // Module 1 instance
    // ------------------------------------------------------------------
    module1_top #(
        .N_STAB     (M1_N_STAB),
        .CORR_WIDTH (M1_CORR_WIDTH)
    ) u_module1_top (
        .clk_qec            (clk),
        .rst_n_qec          (rst_n),
        .meas_data_i        (m1_meas_data_i),
        .meas_valid_i       (m1_meas_valid_i),
        .round_start_i      (m1_round_start_i),
        .round_end_i        (m1_round_end_i),
        .cfg_wr_en_i        (m1_cfg_wr_en_i),
        .cfg_rd_en_i        (m1_cfg_rd_en_i),
        .cfg_addr_i         (m1_cfg_addr_i),
        .cfg_wdata_i        (m1_cfg_wdata_i),
        .cfg_rdata_o        (m1_cfg_rdata_o),
        .corr_cmd_o         (m1_corr_cmd_o),
        .corr_cmd_valid_o   (m1_corr_cmd_valid_o),
        .tlm_enable_i       (m1_tlm_enable_i),
        .tlm_sample_period_i(m1_tlm_sample_period_i),
        .tlm_trigger_i      (m1_tlm_trigger_i),
        .tlm_clear_i        (m1_tlm_clear_i),
        .m1_tlm_tvalid_o    (m1_tlm_tvalid_o),
        .m1_tlm_tready_i    (m1_tlm_tready_i),
        .m1_tlm_tdata_o     (m1_tlm_tdata_o),
        .m1_tlm_tlast_o     (m1_tlm_tlast_o),
        .m1_tlm_tkeep_o     (m1_tlm_tkeep_o)
    );

    // ------------------------------------------------------------------
    // Module 2 instance (existing TDAQEC FPGA top)
    // ------------------------------------------------------------------
    tdaqec_fpga_top #(
        .N_STAB       (M2_N_STAB),
        .WEIGHT_WIDTH (M2_WEIGHT_WIDTH),
        .ACC_WIDTH    (M2_ACC_WIDTH),
        .GAMMA_WIDTH  (M2_GAMMA_WIDTH),
        .COUNT_WIDTH  (M2_COUNT_WIDTH),
        .IQ_WIDTH     (M2_IQ_WIDTH),
        .ADDR_WIDTH   (M2_ADDR_WIDTH),
        .DATA_WIDTH   (M2_DATA_WIDTH),
        .POWER_WIDTH  (M2_POWER_WIDTH),
        .CONF_WIDTH   (M2_CONF_WIDTH)
    ) u_tdaqec_fpga_top (
        .clk               (clk),
        .rst_n             (rst_n),
        .kill_i            (m2_kill_i),
        .watchdog_kick_i   (m2_watchdog_kick_i),
        .clear_ckl_flags_i (m2_clear_ckl_flags_i),
        .cfg_req_i         (m2_cfg_req_i),
        .cfg_we_i          (m2_cfg_we_i),
        .cfg_addr_i        (m2_cfg_addr_i),
        .cfg_wdata_i       (m2_cfg_wdata_i),
        .cfg_rdata_o       (m2_cfg_rdata_o),
        .cfg_ready_o       (m2_cfg_ready_o),
        .iq_valid_i        (m2_iq_valid_i),
        .iq_vec_i          (m2_iq_vec_i),
        .gamma_valid_o     (m2_gamma_valid_o),
        .v_total_o         (m2_v_total_o),
        .gamma_cool_vec_o  (m2_gamma_cool_vec_o),
        .safe_state_o      (m2_safe_state_o),
        .watchdog_expired_o(m2_watchdog_expired_o),
        .total_power_o     (m2_total_power_o),
        .trend_improving_o (m2_trend_improving_o),
        .trend_worsening_o (m2_trend_worsening_o),
        .ambiguous_count_o (m2_ambiguous_count_o),
        .irq_o             (m2_irq_o),
        .exp_rd_req_i      (m2_exp_rd_req_i),
        .exp_rd_addr_i     (m2_exp_rd_addr_i),
        .exp_rd_valid_o    (m2_exp_rd_valid_o),
        .exp_rd_state_o    (m2_exp_rd_state_o),
        .exp_rd_action_o   (m2_exp_rd_action_o),
        .exp_rd_reward_o   (m2_exp_rd_reward_o),
        .exp_rd_next_state_o(m2_exp_rd_next_state_o),
        .exp_rd_done_o     (m2_exp_rd_done_o),
        .exp_fill_level_o  (m2_exp_fill_level_o),
        .exp_full_o        (m2_exp_full_o)
    );

endmodule
