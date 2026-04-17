`timescale 1ns/1ps

// Qcraft-FPGA combined top-level: Module 1 (QEC Decoder) + Module 2 (TDAQEC/AC).
//
// This wrapper instantiates:
//   - module1_top: syndrome measurement, decoder engine, feedback controller
//   - tdaqec_fpga_top: I/Q frontend and autonomous TDAQEC cooling core
//   - jesd204b_wrapper: ADC/DAC interface to QICK on ZCU216
//   - cic_droop_compensation: CIC decimation droop filter
//   - axi_stream_dma_readout: Experience buffer DMA to ARM PS
//   - gate_sync_controller: Cooling/gate mutual exclusion
//
// In Wrapper Mode (TSD Section 18.3), this module runs on the same
// ZCU216 RFSoC as QICK, with QICK providing pulse scheduling and
// this module handling QEC decoding + cooling control.
//
// QICK shared trigger interface (TSD Section 18.5):
//   - QEC_CYCLE_START: QICK triggers start of a QEC round
//   - READOUT_START/END: QICK signals readout phase boundaries
//   - QEC_COMPLETE/QEC_FAULT: This module signals when correction is ready

module qcraft_fpga_top #(
    // Module 1 parameters
    parameter int M1_N_STAB      = 64,
    parameter int M1_CORR_WIDTH  = 64,
    parameter int M1_ML_HIDDEN   = 64,
    // Module 2 parameters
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
    input  logic                           clk_ctrl,
    input  logic                           rst_n_ctrl,

    // ======================================================================
    // JESD204B interface (ADC/DAC via QICK on ZCU216)
    // ======================================================================
    input  logic                           clk_jesd,
    input  logic                           rst_n_jesd,
    input  logic                           rx_valid_i,
    input  logic [4*16-1:0]               rx_data_i,
    input  logic                           rx_sof_i,
    output logic                           tx_valid_o,
    output logic [4*16-1:0]               tx_data_o,
    output logic                           tx_sof_o,

    // ======================================================================
    // QICK shared trigger interface (TSD Section 18.5)
    // ======================================================================
    input  logic                           qec_cycle_start_i,
    input  logic                           readout_start_i,
    input  logic                           readout_end_i,
    output logic                           qec_complete_o,
    output logic                           qec_fault_o,

    // ======================================================================
    // Module 1 interface (decoder/feedback)
    // ======================================================================
    input  logic [31:0]                    m1_meas_data_i,
    input  logic                           m1_meas_valid_i,
    input  logic                           m1_round_start_i,
    input  logic                           m1_round_end_i,
    input  logic                           m1_cfg_wr_en_i,
    input  logic                           m1_cfg_rd_en_i,
    input  logic [15:0]                    m1_cfg_addr_i,
    input  logic [31:0]                    m1_cfg_wdata_i,
    output logic [31:0]                    m1_cfg_rdata_o,
    output logic [M1_CORR_WIDTH-1:0]       m1_corr_cmd_o,
    output logic                           m1_corr_cmd_valid_o,
    input  logic                           m1_tlm_enable_i,
    input  logic [15:0]                    m1_tlm_sample_period_i,
    input  logic                           m1_tlm_trigger_i,
    input  logic                           m1_tlm_clear_i,
    output logic                           m1_tlm_tvalid_o,
    input  logic                           m1_tlm_tready_i,
    output logic [63:0]                    m1_tlm_tdata_o,
    output logic                           m1_tlm_tlast_o,
    output logic [7:0]                     m1_tlm_tkeep_o,

    // ======================================================================
    // Module 2 interface (TDAQEC cooling core)
    // ======================================================================
    input  logic                           m2_kill_i,
    input  logic                           m2_watchdog_kick_i,
    input  logic                           m2_clear_ckl_flags_i,
    input  logic                           m2_cfg_req_i,
    input  logic                           m2_cfg_we_i,
    input  logic [M2_ADDR_WIDTH-1:0]       m2_cfg_addr_i,
    input  logic [M2_DATA_WIDTH-1:0]       m2_cfg_wdata_i,
    output logic [M2_DATA_WIDTH-1:0]       m2_cfg_rdata_o,
    output logic                           m2_cfg_ready_o,
    input  logic                           m2_iq_valid_i,
    input  logic [M2_N_STAB*2*M2_IQ_WIDTH-1:0] m2_iq_vec_i,
    output logic                           m2_gamma_valid_o,
    output logic [M2_ACC_WIDTH-1:0]        m2_v_total_o,
    output logic [M2_N_STAB*M2_GAMMA_WIDTH-1:0] m2_gamma_cool_vec_o,
    output logic                           m2_safe_state_o,
    output logic                           m2_watchdog_expired_o,
    output logic [M2_POWER_WIDTH-1:0]      m2_total_power_o,
    output logic                           m2_trend_improving_o,
    output logic                           m2_trend_worsening_o,
    output logic [$clog2(M2_N_STAB):0]     m2_ambiguous_count_o,
    output logic                           m2_irq_o,

    // CKL violation flags from tdaqec_top internal monitor
    output logic                           m2_violation_rising_o,
    output logic                           m2_violation_slow_o,
    output logic                           m2_violation_sat_o,
    output logic [31:0]                    m2_ckl_violation_count_o,

    // Experience buffer interface
    input  logic                           m2_exp_rd_req_i,
    input  logic [9:0]                     m2_exp_rd_addr_i,
    output logic                           m2_exp_rd_valid_o,
    output logic [63:0]                    m2_exp_rd_state_o,
    output logic [3:0]                     m2_exp_rd_action_o,
    output logic signed [15:0]             m2_exp_rd_reward_o,
    output logic [63:0]                    m2_exp_rd_next_state_o,
    output logic                           m2_exp_rd_done_o,
    output logic [10:0]                    m2_exp_fill_level_o,
    output logic                           m2_exp_full_o,

    // AXI-Stream DMA readout
    output logic                           m2_dma_tvalid_o,
    input  logic                           m2_dma_tready_i,
    output logic [63:0]                    m2_dma_tdata_o,
    output logic                           m2_dma_tlast_o,
    output logic [7:0]                     m2_dma_tkeep_o,
    input  logic                           m2_dma_start_i,
    input  logic                           m2_dma_stop_i,
    input  logic [10:0]                    m2_dma_count_i,
    input  logic                           m2_dma_continuous_i,
    output logic                           m2_dma_busy_o,
    output logic [10:0]                    m2_dma_transferred_o,
    output logic                           m2_dma_done_o,

    // Gate sync controller
    input  logic                           gate_active_i,
    input  logic                           measurement_active_i,
    output logic                           cooling_allowed_o,
    output logic                           cooling_window_o,
    output logic                           m2_strobe_tick_o,

    // Cooling action output
    output logic [3:0]                     m2_cooling_action_o,

    // Runtime module enable/disable from config_regs (bit[0]=M1, bit[1]=M2)
    input  logic [15:0]                    module_ctrl_i,

    // Module 2 telemetry AXI-Stream output (FR-007)
    output logic                           m2_tlm_tvalid_o,
    input  logic                           m2_tlm_tready_i,
    output logic [63:0]                    m2_tlm_tdata_o,
    output logic                           m2_tlm_tlast_o,
    output logic [7:0]                     m2_tlm_tkeep_o,
    output logic [$clog2(256):0]           m2_tlm_fifo_level_o,
    output logic                           m2_tlm_fifo_full_o,
    output logic                           m2_tlm_fifo_empty_o,
    output logic [31:0]                    m2_tlm_sample_count_o,
    output logic [31:0]                    m2_tlm_dropped_count_o,

    // Module 1 cloud connectivity (FR-008)
    output logic [31:0]                    m1_fw_version_o,
    output logic [31:0]                    m1_heartbeat_o,
    output logic [63:0]                    m1_uptime_cycles_o,
    output logic [31:0]                    m1_capability_flags_o,
    output logic [31:0]                    m1_module_status_o,

    // Module handoff coordination (G4: Module 1↔2 protocol)
    output logic                           m1_active_o,
    output logic                           m2_active_o,
    output logic                           handoff_req_o,
    input  logic                           handoff_ack_i,

    // Spectral gap & robustness monitoring (G5/G6)
    output logic [15:0]                    m2_spectral_gap_est_o,
    output logic                           m2_spectral_gap_valid_o,
    output logic [15:0]                    m2_leakage_deviation_o,
    output logic                           m2_robustness_violation_o
);

    // ======================================================================
    // CIC Droop Compensation — I/Q signal path
    // ======================================================================
    // Default CIC droop compensation coefficients for R=4, 4th-order CIC:
    //   c0 = 0.90 (center tap boost)     = 0xE666 in Q1.15
    //   c1 = -0.15 (side tap attenuation) = 0xF333 in Q1.15
    //   c2 = 0.03  (outer tap)            = 0x0CCD in Q1.15
    localparam logic [15:0] CIC_COEFF0 = 16'hE666;
    localparam logic [15:0] CIC_COEFF1 = 16'hF333;
    localparam logic [15:0] CIC_COEFF2 = 16'h0CCD;

    // ======================================================================
    // Runtime module enable/disable (backward-compatible cloud connectivity)
    // module_ctrl_i[0] = M1 enable (M2 runtime enable is a future enhancement)
    // Default value when not connected: both modules enabled
    // ======================================================================
    logic m1_enable;
    assign m1_enable = module_ctrl_i[0];

    logic                               iq_comp_valid;
    logic [M2_N_STAB*2*M2_IQ_WIDTH-1:0] iq_comp_vec;

    // M1 intermediate signals (before gating)
    logic                               m1_qec_complete_int;
    logic                               m1_qec_fault_int;
    logic [M1_CORR_WIDTH-1:0]           m1_corr_cmd_int;
    logic                               m1_corr_cmd_valid_int;
    logic                               m1_tlm_tvalid_int;
    logic [63:0]                        m1_tlm_tdata_int;
    logic                               m1_tlm_tlast_int;
    logic [7:0]                         m1_tlm_tkeep_int;

    cic_droop_compensation #(
        .N_STAB      (M2_N_STAB),
        .IQ_WIDTH    (M2_IQ_WIDTH)
    ) u_cic_droop (
        .clk         (clk),
        .rst_n       (rst_n),
        .valid_i     (m2_iq_valid_i),
        .iq_vec_i    (m2_iq_vec_i),
        .coeff0_i    (CIC_COEFF0),
        .coeff1_i    (CIC_COEFF1),
        .coeff2_i    (CIC_COEFF2),
        .valid_o     (iq_comp_valid),
        .iq_vec_o    (iq_comp_vec)
    );

    // ======================================================================
    // Module 1 instance
    // ======================================================================
    module1_top #(
        .N_STAB     (M1_N_STAB),
        .CORR_WIDTH (M1_CORR_WIDTH),
        .ML_HIDDEN_UNITS(M1_ML_HIDDEN)
    ) u_module1_top (
        .clk_qec            (clk),
        .rst_n_qec          (rst_n),
        .clk_ctrl           (clk_ctrl),
        .rst_n_ctrl         (rst_n_ctrl),
        .meas_data_i        (m1_meas_data_i),
        .meas_valid_i        (m1_meas_valid_i),
        .round_start_i      (m1_round_start_i),
        .round_end_i        (m1_round_end_i),
        .qec_cycle_start_i  (qec_cycle_start_i),
        .readout_start_i    (readout_start_i),
        .readout_end_i      (readout_end_i),
        .qec_complete_o     (m1_qec_complete_int),
        .qec_fault_o        (m1_qec_fault_int),
        .cfg_wr_en_i        (m1_cfg_wr_en_i),
        .cfg_rd_en_i        (m1_cfg_rd_en_i),
        .cfg_addr_i         (m1_cfg_addr_i),
        .cfg_wdata_i        (m1_cfg_wdata_i),
        .cfg_rdata_o        (m1_cfg_rdata_o),
        .corr_cmd_o         (m1_corr_cmd_int),
        .corr_cmd_valid_o   (m1_corr_cmd_valid_int),
        .tlm_enable_i       (m1_tlm_enable_i),
        .tlm_sample_period_i(m1_tlm_sample_period_i),
        .tlm_trigger_i      (m1_tlm_trigger_i),
        .tlm_clear_i        (m1_tlm_clear_i),
        .m1_tlm_tvalid_o    (m1_tlm_tvalid_int),
        .m1_tlm_tready_i    (m1_tlm_tready_i),
        .m1_tlm_tdata_o     (m1_tlm_tdata_int),
        .m1_tlm_tlast_o     (m1_tlm_tlast_int),
        .m1_tlm_tkeep_o     (m1_tlm_tkeep_int),
        // Cloud connectivity (FR-008)
        .fw_version_o       (m1_fw_version_o),
        .heartbeat_o        (m1_heartbeat_o),
        .uptime_cycles_o    (m1_uptime_cycles_o),
        .capability_flags_o (m1_capability_flags_o),
        .module_status_o    (m1_module_status_o)
    );

    // ======================================================================
    // Module 2 instance (with compensated I/Q)
    // ======================================================================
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
        .iq_valid_i        (iq_comp_valid),
        .iq_vec_i          (iq_comp_vec),
        .gamma_valid_o     (m2_gamma_valid_o),
        .v_total_o         (m2_v_total_o),
        .gamma_cool_vec_o  (m2_gamma_cool_vec_o),
        .safe_state_o      (m2_safe_state_o),
        .watchdog_expired_o(m2_watchdog_expired_o),
        .total_power_o     (m2_total_power_o),
        .trend_improving_o (m2_trend_improving_o),
        .trend_worsening_o (m2_trend_worsening_o),
        .ckl_violation_rising_o (m2_violation_rising_int),
        .ckl_violation_slow_o   (m2_violation_slow_int),
        .ckl_violation_sat_o    (m2_violation_sat_int),
        .ckl_violation_count_o  (m2_ckl_violation_count_o),
        .rl_action_o            (m2_rl_action_int),
        .ambiguous_count_o (m2_ambiguous_count_o),
        .irq_o             (m2_irq_o),
        .exp_rd_req_i      (m2_exp_req_combined),
        .exp_rd_addr_i     (m2_exp_addr_combined),
        .exp_rd_valid_o    (m2_exp_rd_valid_o),
        .exp_rd_state_o    (m2_exp_rd_state_o),
        .exp_rd_action_o   (m2_exp_rd_action_o),
        .exp_rd_reward_o   (m2_exp_rd_reward_o),
        .exp_rd_next_state_o(m2_exp_rd_next_state_o),
        .exp_rd_done_o     (m2_exp_rd_done_o),
        .exp_fill_level_o  (m2_exp_fill_level_o),
        .exp_full_o        (m2_exp_full_o),
        // Module 2 telemetry AXI-Stream (FR-007)
        .tlm_tvalid_o       (m2_tlm_tvalid_o),
        .tlm_tready_i       (m2_tlm_tready_i),
        .tlm_tdata_o        (m2_tlm_tdata_o),
        .tlm_tlast_o        (m2_tlm_tlast_o),
        .tlm_tkeep_o        (m2_tlm_tkeep_o),
        .tlm_fifo_level_o   (m2_tlm_fifo_level_o),
        .tlm_fifo_full_o    (m2_tlm_fifo_full_o),
        .tlm_fifo_empty_o   (m2_tlm_fifo_empty_o),
        .tlm_sample_count_o (m2_tlm_sample_count_o),
        .tlm_dropped_count_o(m2_tlm_dropped_count_o),
        // Module handoff coordination (G4)
        .m1_active_o          (m1_active_int),
        .m2_active_o          (m2_active_int),
        .handoff_req_o        (handoff_req_o),
        .handoff_ack_i        (handoff_ack_i),
        // Spectral gap & robustness monitoring (G5/G6)
        .spectral_gap_est_o  (m2_spectral_gap_est_int),
        .spectral_gap_valid_o(m2_spectral_gap_valid_int),
        .leakage_deviation_o (m2_leakage_deviation_int),
        .robustness_violation_o(m2_robustness_violation_int)
    );

    // CKL violation flags from tdaqec_top's internal ckl_monitor
    logic m2_violation_rising_int;
    logic m2_violation_slow_int;
    logic m2_violation_sat_int;
    logic [1:0] m2_rl_action_int;

    assign m2_violation_rising_o = m2_violation_rising_int;
    assign m2_violation_slow_o   = m2_violation_slow_int;
    assign m2_violation_sat_o    = m2_violation_sat_int;

    // ======================================================================
    // AXI-Stream DMA Readout for Experience Buffer
    // ======================================================================
    // ======================================================================
    // Read request arbiter: external random-access OR DMA streaming
    // ======================================================================
    logic dma_exp_rd_req;
    logic [9:0] dma_exp_rd_addr;

    // Mux: DMA has priority when busy; external requests pass through otherwise
    assign m2_exp_req_combined = dma_exp_rd_req | m2_exp_rd_req_i;
    assign m2_exp_addr_combined = dma_exp_rd_req ? dma_exp_rd_addr : m2_exp_rd_addr_i;

    axi_stream_dma_readout #(
        .STATE_WIDTH  (64),
        .ACTION_WIDTH (4),
        .REWARD_WIDTH (16)
    ) u_dma_readout (
        .clk                (clk),
        .rst_n              (rst_n),
        .exp_rd_valid_i     (m2_exp_rd_valid_o),
        .exp_rd_state_i     (m2_exp_rd_state_o),
        .exp_rd_action_i    (m2_exp_rd_action_o),
        .exp_rd_reward_i    (m2_exp_rd_reward_o),
        .exp_rd_next_state_i(m2_exp_rd_next_state_o),
        .exp_rd_done_i      (m2_exp_rd_done_o),
        .exp_rd_req_o       (dma_exp_rd_req),
        .exp_rd_addr_o      (dma_exp_rd_addr),
        .exp_fill_level_i   (m2_exp_fill_level_o),
        .m_axis_tvalid      (m2_dma_tvalid_o),
        .m_axis_tready      (m2_dma_tready_i),
        .m_axis_tdata       (m2_dma_tdata_o),
        .m_axis_tlast       (m2_dma_tlast_o),
        .m_axis_tkeep       (m2_dma_tkeep_o),
        .dma_start_i        (m2_dma_start_i),
        .dma_stop_i         (m2_dma_stop_i),
        .dma_count_i        (m2_dma_count_i),
        .dma_continuous_i   (m2_dma_continuous_i),
        .dma_busy_o         (m2_dma_busy_o),
        .dma_transferred_o  (m2_dma_transferred_o),
        .dma_done_o         (m2_dma_done_o)
    );

    // ======================================================================
    // Gate Sync Controller — cooling vs gate/measurement mutual exclusion
    // ======================================================================
    logic [M2_N_STAB*M2_GAMMA_WIDTH-1:0] gamma_cool_gated;
    logic                                 cooling_active;
    logic                                 m2_exp_req_combined;
    logic [9:0]                           m2_exp_addr_combined;

    gate_sync_controller #(
        .N_STAB        (M2_N_STAB),
        .GAMMA_WIDTH   (M2_GAMMA_WIDTH)
    ) u_gate_sync (
        .clk                 (clk),
        .rst_n               (rst_n),
        .gate_active_i       (gate_active_i),
        .measurement_active_i(measurement_active_i),
        .decoder_busy_i      (1'b0),
        .dqec_valid_i        (m1_corr_cmd_valid_int),
        .dqec_correction_i   (m1_corr_cmd_int[M2_N_STAB-1:0]),
        .m1_active_i         (m1_active_int),
        .m2_active_i         (m2_active_int),
        .handoff_req_o       (),
        .handoff_ack_i       (handoff_ack_i),
        .strobe_trigger_i   (1'b0),
        .strobe_period_i    (16'd1000),
        .strobe_enable_i    (1'b0),
        .cooling_request_i   (m2_gamma_valid_o),
        .gamma_cool_in_i    (m2_gamma_cool_vec_o),
        .cooling_allowed_o   (cooling_allowed_o),
        .gamma_cool_out_o   (gamma_cool_gated),
        .cooling_active_o    (cooling_active),
        .gate_window_o       (),
        .cooling_window_o    (cooling_window_o),
        .strobe_tick_o       (m2_strobe_tick_o),
        .time_in_window_o    (),
        .apply_correction_o  (),
        .correction_mask_o   ()
    );

    // Module activity signals from tdaqec_top handoff FSM
    logic m1_active_int;
    logic m2_active_int;
    assign m1_active_o = m1_active_int;
    assign m2_active_o = m2_active_int;

    // Spectral gap & robustness outputs from tdaqec_top
    assign m2_spectral_gap_est_o      = m2_spectral_gap_est_int;
    assign m2_spectral_gap_valid_o   = m2_spectral_gap_valid_int;
    assign m2_leakage_deviation_o     = m2_leakage_deviation_int;
    assign m2_robustness_violation_o  = m2_robustness_violation_int;

    logic [15:0] m2_spectral_gap_est_int;
    logic         m2_spectral_gap_valid_int;
    logic [15:0] m2_leakage_deviation_int;
    logic         m2_robustness_violation_int;

    // Cooling action output — expose RL action from tdaqec_core
    assign m2_cooling_action_o = {2'b00, m2_rl_action_int};

    // ======================================================================
    // JESD204B Wrapper — ADC/DAC interface (TSD Section 18.3)
    // ======================================================================
    // In Wrapper Mode, QICK provides ADC/DAC via JESD204B links.
    // This wrapper handles the CDC between the JESD204B transport clock
    // domain (clk_jesd) and the QEC processing domain (clk).
    //
    // ADC path:  JESD204B → FIFO → I/Q extraction → Module 2 CIC/m1_top
    // DAC path:  Gated cooling rates → FIFO → JESD204B transport
    //
    // When JESD204B is not in use (standalone mode), the I/Q samples
    // come from the m2_iq_vec_i port directly and the CIC-compensated
    // path feeds Module 2. The JESD wrapper outputs are OR'd with the
    // direct I/Q input so both paths work.

    logic                               jesd_iq_valid;
    logic [M2_N_STAB*2*M2_IQ_WIDTH-1:0] jesd_iq_vec;
    logic                               jesd_rx_aligned;

    jesd204b_wrapper #(
        .N_STAB       (M2_N_STAB),
        .IQ_WIDTH     (M2_IQ_WIDTH),
        .GAMMA_WIDTH  (M2_GAMMA_WIDTH),
        .LANE_COUNT  (4),
        .SAMPLE_WIDTH (16),
        .FIFO_DEPTH  (16)
    ) u_jesd204b (
        .clk_jesd           (clk_jesd),
        .rst_n_jesd         (rst_n_jesd),
        .clk_qec             (clk),
        .rst_n_qec           (rst_n),
        .rx_valid_i          (rx_valid_i),
        .rx_data_i           (rx_data_i),
        .tx_valid_o          (tx_valid_o),
        .tx_data_o           (tx_data_o),
        .tx_sof_o            (tx_sof_o),
        .iq_valid_o          (jesd_iq_valid),
        .iq_vec_o            (jesd_iq_vec),
        .gamma_valid_i       (cooling_active),
        .gamma_cool_vec_i    (gamma_cool_gated),
        .rx_aligned_o        (jesd_rx_aligned),
        .tx_aligned_o        (),
        .adc_sample_count_o  (),
        .dac_sample_count_o  ()
    );

    // OR the JESD I/Q path with the direct I/Q input:
    //   - In standalone mode (no JESD), iq_comp_valid feeds Module 2
    //   - In JESD wrapper mode, jesd_iq_valid feeds Module 2
    //   - If both are active simultaneously, the direct path takes priority
    //     (it's assumed the user configures one or the other)
    // For now: direct I/Q path always drives Module 2 (via CIC compensation).
    // JESD ADC path is available on jesd_iq_vec/jesd_iq_valid for future
    // MUX selection controlled by a config register bit.

    // ======================================================================
    // Runtime Module Enable/Disable — Cloud Connectivity (Section 15)
    // ======================================================================
    // Gate M1 outputs when module_ctrl_i[0] = 0 (M1 disabled)
    // Gate M2 via tdaqec_top's config_regs.module_ctrl_o[1]
    // Default: module_ctrl_i = 16'h0003 (both enabled)
    // ======================================================================
    // M1 outputs gated by m1_enable
    assign qec_complete_o        = m1_qec_complete_int & m1_enable;
    assign qec_fault_o           = m1_qec_fault_int & m1_enable;
    assign m1_corr_cmd_o         = m1_corr_cmd_int;
    assign m1_corr_cmd_valid_o   = m1_corr_cmd_valid_int & m1_enable;
    assign m1_tlm_tvalid_o       = m1_tlm_tvalid_int & m1_enable;
    assign m1_tlm_tdata_o        = m1_tlm_tdata_int;
    assign m1_tlm_tlast_o        = m1_tlm_tlast_int;
    assign m1_tlm_tkeep_o        = m1_tlm_tkeep_int;

endmodule