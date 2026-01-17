module module1_top #(
    parameter int N_STAB      = 64,
    parameter int CORR_WIDTH  = 64
) (
    input  logic                   clk_qec,
    input  logic                   rst_n_qec,

    // Readout / measurement interface (from QICK/Qubec or ADC wrapper)
    input  logic [31:0]            meas_data_i,
    input  logic                   meas_valid_i,
    input  logic                   round_start_i,
    input  logic                   round_end_i,

    // Control-plane register/bus interface (abstracted for now)
    input  logic                   cfg_wr_en_i,
    input  logic                   cfg_rd_en_i,
    input  logic [15:0]            cfg_addr_i,
    input  logic [31:0]            cfg_wdata_i,
    output logic [31:0]            cfg_rdata_o,

    // Correction command output toward QICK/Qubec or DAC/control fabric
    output logic [CORR_WIDTH-1:0]  corr_cmd_o,
    output logic                   corr_cmd_valid_o,

    // Module 1 telemetry control
    input  logic                   tlm_enable_i,
    input  logic [15:0]            tlm_sample_period_i,
    input  logic                   tlm_trigger_i,
    input  logic                   tlm_clear_i,

    // Module 1 telemetry AXI-Stream output
    output logic                   m1_tlm_tvalid_o,
    input  logic                   m1_tlm_tready_i,
    output logic [63:0]            m1_tlm_tdata_o,
    output logic                   m1_tlm_tlast_o,
    output logic [7:0]             m1_tlm_tkeep_o
);

    // Control and configuration
    logic         enable_syndrome;
    // LUT configuration signals
    logic         lut_cfg_we;
    logic [15:0]  lut_cfg_addr;
    logic [63:0]  lut_cfg_syndrome;
    logic [63:0]  lut_cfg_correction;
    logic [15:0]  lut_cfg_confidence;
    // UF configuration signals
    logic         uf_edge_cfg_we;
    logic         uf_edge_cfg_is_edge;
    logic [15:0]  uf_edge_cfg_addr;
    logic [31:0]  uf_edge_cfg_wdata;
    logic [7:0]   uf_max_passes;
    // MODULE_CONTROL command pulses
    logic         module_start;
    logic         module_stop;
    logic         module_pause;
    logic         module_resume;
    // QEC FSM enable
    logic         qec_enable;

    m1_ctrl_telemetry u_ctrl (
        .clk_ctrl             (clk_qec),
        .rst_n_ctrl           (rst_n_qec),
        .cfg_wr_en_i          (cfg_wr_en_i),
        .cfg_rd_en_i          (cfg_rd_en_i),
        .cfg_addr_i           (cfg_addr_i),
        .cfg_wdata_i          (cfg_wdata_i),
        .cfg_rdata_o          (cfg_rdata_o),
        .enable_syndrome_o    (enable_syndrome),
        .decoder_mode_o       (),
        .lut_policy_meta_o    (),
        .ml_policy_meta_o     (),
        .uf_policy_meta_o     (),
        .lut_cfg_we_o         (lut_cfg_we),
        .lut_cfg_addr_o       (lut_cfg_addr),
        .lut_cfg_syndrome_o   (lut_cfg_syndrome),
        .lut_cfg_correction_o (lut_cfg_correction),
        .lut_cfg_confidence_o (lut_cfg_confidence),
        .uf_edge_cfg_we_o     (uf_edge_cfg_we),
        .uf_edge_cfg_is_edge_o(uf_edge_cfg_is_edge),
        .uf_edge_cfg_addr_o   (uf_edge_cfg_addr),
        .uf_edge_cfg_wdata_o  (uf_edge_cfg_wdata),
        .uf_max_passes_o      (uf_max_passes),
        .module_start_o       (module_start),
        .module_stop_o        (module_stop),
        .module_pause_o       (module_pause),
        .module_resume_o      (module_resume)
    );

    // Syndrome extraction
    logic [N_STAB-1:0] syndrome_bits;
    logic              syndrome_valid;

    module1_qec_fsm u_qec_fsm (
        .clk_qec      (clk_qec),
        .rst_n_qec    (rst_n_qec),
        .start_cmd_i  (module_start),
        .stop_cmd_i   (module_stop),
        .pause_cmd_i  (module_pause),
        .resume_cmd_i (module_resume),
        .round_start_i(round_start_i),
        .round_end_i  (round_end_i),
        .qec_enable_o (qec_enable)
    );

    syndrome_extractor #(
        .N_STAB(N_STAB)
    ) u_syndrome_extractor (
        .clk_qec         (clk_qec),
        .rst_n_qec       (rst_n_qec),
        .meas_data_i     (meas_data_i),
        .meas_valid_i    (meas_valid_i),
        .round_start_i   (round_start_i),
        .round_end_i     (round_end_i),
        .cfg_enable_i    (enable_syndrome & qec_enable),
        .syndrome_bits_o (syndrome_bits),
        .syndrome_valid_o(syndrome_valid)
    );

    // Decoder engine
    logic [CORR_WIDTH-1:0] correction_bits;
    logic                  correction_valid;
    logic [1:0]            decoder_path;
    logic [15:0]           decoder_confidence;
    logic [15:0]           decoder_latency_cycles;

    decoder_engine #(
        .N_STAB        (N_STAB),
        .CORR_WIDTH    (CORR_WIDTH),
        .UF_MAX_EDGES  (64),
        .UF_MAX_PASSES (4),
        .DECODER_MODE  (3)
    ) u_decoder_engine (
        .clk_qec                  (clk_qec),
        .rst_n_qec                (rst_n_qec),
        .syndrome_bits_i          (syndrome_bits),
        .syndrome_valid_i         (syndrome_valid),
        .correction_bits_o        (correction_bits),
        .correction_valid_o       (correction_valid),
        .decoder_path_o           (decoder_path),
        .decoder_confidence_o     (decoder_confidence),
        .decoder_latency_cycles_o (decoder_latency_cycles),
        // LUT configuration from control-plane bridge
        .lut_cfg_we_i             (lut_cfg_we),
        .lut_cfg_addr_i           (lut_cfg_addr),
        .lut_cfg_syndrome_i       (lut_cfg_syndrome),
        .lut_cfg_correction_i     (lut_cfg_correction),
        .lut_cfg_confidence_i     (lut_cfg_confidence),
        // UF configuration from control-plane bridge
        .uf_edge_cfg_we_i         (uf_edge_cfg_we),
        .uf_edge_cfg_is_edge_i    (uf_edge_cfg_is_edge),
        .uf_edge_cfg_addr_i       (uf_edge_cfg_addr),
        .uf_edge_cfg_wdata_i      (uf_edge_cfg_wdata),
        .uf_max_passes_i          (uf_max_passes)
    );

    // Feedback controller
    feedback_controller #(
        .CORR_WIDTH(CORR_WIDTH)
    ) u_feedback_controller (
        .clk_qec          (clk_qec),
        .rst_n_qec        (rst_n_qec),
        .correction_bits_i(correction_bits),
        .correction_valid_i(correction_valid & qec_enable),
        .corr_cmd_o       (corr_cmd_o),
        .corr_cmd_valid_o (corr_cmd_valid_o)
    );

    // ------------------------------------------------------------------
    // Module 1 telemetry streamer (reuses generic telemetry_streamer)
    // ------------------------------------------------------------------
    logic [$clog2(256):0] m1_tlm_fifo_level;
    logic                 m1_tlm_fifo_full;
    logic                 m1_tlm_fifo_empty;
    logic [31:0]          m1_tlm_sample_count;
    logic [31:0]          m1_tlm_dropped_count;

    telemetry_streamer #(
        .ACC_WIDTH    (32),
        .COUNT_WIDTH  (8),
        .ACTION_WIDTH (4),
        .GAMMA_WIDTH  (16),
        .N_STAB       (N_STAB),
        .FIFO_DEPTH   (256),
        .AXIS_WIDTH   (64)
    ) u_module1_telemetry (
        .clk                   (clk_qec),
        .rst_n                 (rst_n_qec),
        .enable_i              (tlm_enable_i),
        .sample_period_i       (tlm_sample_period_i),
        .trigger_i             (tlm_trigger_i),
        .clear_i               (tlm_clear_i),
        .data_valid_i          (correction_valid & qec_enable),
        .v_total_i             ({16'd0, decoder_confidence}),
        .defect_count_i        (8'd0),
        .action_i              ({2'b00, decoder_path}),
        .gamma_effective_i     (16'd0),
        .ckl_violation_rising_i(1'b0),
        .ckl_violation_slow_i  (1'b0),
        .ckl_violation_sat_i   (1'b0),
        .safe_state_i          (1'b1),
        .trend_improving_i     (1'b0),
        .trend_worsening_i     (1'b0),
        .custom_field0_i       (32'd0),
        .custom_field1_i       (32'd0),
        .m_axis_tvalid         (m1_tlm_tvalid_o),
        .m_axis_tready         (m1_tlm_tready_i),
        .m_axis_tdata          (m1_tlm_tdata_o),
        .m_axis_tlast          (m1_tlm_tlast_o),
        .m_axis_tkeep          (m1_tlm_tkeep_o),
        .fifo_level_o          (m1_tlm_fifo_level),
        .fifo_full_o           (m1_tlm_fifo_full),
        .fifo_empty_o          (m1_tlm_fifo_empty),
        .sample_count_o        (m1_tlm_sample_count),
        .dropped_count_o       (m1_tlm_dropped_count)
    );

endmodule
