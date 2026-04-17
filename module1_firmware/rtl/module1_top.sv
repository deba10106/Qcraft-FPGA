module module1_top #(
    parameter int N_STAB      = 64,
    parameter int CORR_WIDTH  = 64,
    parameter int ML_HIDDEN_UNITS = 64
) (
    input  logic                   clk_qec,
    input  logic                   rst_n_qec,

    // Separate control-plane clock domain (for AXI-Lite / config bus)
    input  logic                   clk_ctrl,
    input  logic                   rst_n_ctrl,

    // Readout / measurement interface (from QICK/Qubec or ADC wrapper)
    input  logic [31:0]            meas_data_i,
    input  logic                   meas_valid_i,
    input  logic                   round_start_i,
    input  logic                   round_end_i,

    // QICK/Qubec shared trigger interface (TSD Section 18.5)
    input  logic                   qec_cycle_start_i,
    input  logic                   readout_start_i,
    input  logic                   readout_end_i,
    output logic                   qec_complete_o,
    output logic                   qec_fault_o,

    // Control-plane register/bus interface (async, crossed to clk_qec domain)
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
    output logic [7:0]             m1_tlm_tkeep_o,

    // Cloud connectivity read-only outputs (FR-008)
    output logic [31:0]            fw_version_o,
    output logic [31:0]            heartbeat_o,
    output logic [63:0]            uptime_cycles_o,
    output logic [31:0]            capability_flags_o,
    output logic [31:0]            module_status_o,

    // QEC round boundary signals (for safe ML policy swap)
    input  logic                   qec_round_end_i,
    input  logic                   policy_rollback_i,

    // Shadow policy evaluation (G11)
    input  logic                   evaluate_shadow_i,
    output logic [CORR_WIDTH-1:0]  shadow_correction_o,
    output logic [15:0]           shadow_confidence_o
);

    // =========================================================================
    // Clock domain crossing: control-plane → data-plane
    // =========================================================================
    // Synchronize single-bit control signals from clk_ctrl to clk_qec domain
    logic enable_syndrome_qec;
    logic module_start_qec;
    logic module_stop_qec;
    logic module_pause_qec;
    logic module_resume_qec;
    logic map_enable_qec;
    logic ml_policy_swap_qec;
    logic [1:0] decoder_mode_qec;

    // CDC change-detect handshake for decoder_mode (2-bit vector)
    logic [1:0] decoder_mode_ctrl;
    logic [1:0] decoder_mode_ctrl_reg;
    logic decoder_mode_changed;
    logic decoder_mode_valid_ctrl;
    logic decoder_mode_valid_qec;

    always_ff @(posedge clk_ctrl or negedge rst_n_ctrl) begin
        if (!rst_n_ctrl) begin
            decoder_mode_ctrl_reg <= 2'd0;
            decoder_mode_valid_ctrl <= 1'b0;
            decoder_mode_changed <= 1'b0;
        end else begin
            decoder_mode_changed <= (decoder_mode_ctrl != decoder_mode_ctrl_reg);
            decoder_mode_ctrl_reg <= decoder_mode_ctrl;
            decoder_mode_valid_ctrl <= decoder_mode_changed;
        end
    end

    logic [2:0] decoder_mode_valid_sync;
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            decoder_mode_valid_sync <= 3'b000;
        end else begin
            decoder_mode_valid_sync <= {decoder_mode_valid_sync[1:0], decoder_mode_valid_ctrl};
        end
    end
    assign decoder_mode_valid_qec = decoder_mode_valid_sync[1] & ~decoder_mode_valid_sync[2];

    // Per-bit 2-FF synchronizer for 2-bit decoder_mode vector
    logic [1:0] decoder_mode_sync_lo;
    logic [1:0] decoder_mode_sync_hi;
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            decoder_mode_sync_lo <= 2'b00;
            decoder_mode_sync_hi <= 2'b00;
            decoder_mode_qec <= 2'd0;
        end else begin
            decoder_mode_sync_lo <= decoder_mode_ctrl;
            decoder_mode_sync_hi <= decoder_mode_sync_lo;
            if (decoder_mode_valid_qec) begin
                decoder_mode_qec <= decoder_mode_sync_hi;
            end
        end
    end

    // =========================================================================
    // CDC: single-bit ctrl→qec synchronizers (2-FF + edge detect for pulses)
    // =========================================================================
    logic [1:0] enable_syndrome_sync;
    logic [1:0] module_start_sync;
    logic [1:0] module_stop_sync;
    logic [1:0] module_pause_sync;
    logic [1:0] module_resume_sync;
    logic [1:0] map_enable_sync;
    logic [1:0] ml_policy_swap_sync;

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            enable_syndrome_sync <= 2'b00;
            module_start_sync   <= 2'b00;
            module_stop_sync    <= 2'b00;
            module_pause_sync   <= 2'b00;
            module_resume_sync  <= 2'b00;
            map_enable_sync     <= 2'b00;
            ml_policy_swap_sync <= 2'b00;
        end else begin
            enable_syndrome_sync <= {enable_syndrome_sync[0], enable_syndrome_ctrl};
            module_start_sync   <= {module_start_sync[0], module_start_ctrl};
            module_stop_sync    <= {module_stop_sync[0], module_stop_ctrl};
            module_pause_sync   <= {module_pause_sync[0], module_pause_ctrl};
            module_resume_sync  <= {module_resume_sync[0], module_resume_ctrl};
            map_enable_sync     <= {map_enable_sync[0], map_enable_ctrl};
            ml_policy_swap_sync <= {ml_policy_swap_sync[0], ml_policy_swap_ctrl};
        end
    end

    assign enable_syndrome_qec = enable_syndrome_sync[1];
    assign module_start_qec   = module_start_sync[1] & ~module_start_sync[0];
    assign module_stop_qec    = module_stop_sync[1]  & ~module_stop_sync[0];
    assign module_pause_qec   = module_pause_sync[1] & ~module_pause_sync[0];
    assign module_resume_qec  = module_resume_sync[1] & ~module_resume_sync[0];
    assign map_enable_qec     = map_enable_sync[1];
    assign ml_policy_swap_qec = ml_policy_swap_sync[1] & ~ml_policy_swap_sync[0];

    // Control-plane domain signals
    logic [31:0]  lut_policy_meta_ctrl;
    logic [31:0]  ml_policy_meta_ctrl;
    logic [31:0]  uf_policy_meta_ctrl;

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
    logic         module_start_ctrl;
    logic         module_stop_ctrl;
    logic         module_pause_ctrl;
    logic         module_resume_ctrl;
    // QEC FSM enable
    logic         qec_enable_ctrl;
    logic         enable_syndrome_ctrl;

    // ML decoder configuration signals
    logic         ml_weight_we;
    logic [7:0]   ml_weight_addr;
    logic [31:0]  ml_weight_wdata;
    logic         ml_policy_swap_ctrl;

    // Feedback controller mapping
    logic         map_we;
    logic [5:0]   map_addr;
    logic [5:0]   map_phys;
    logic         map_enable_ctrl;

    m1_ctrl_telemetry u_ctrl (
        .clk_ctrl             (clk_ctrl),
        .rst_n_ctrl           (rst_n_ctrl),
        .cfg_wr_en_i          (cfg_wr_en_i),
        .cfg_rd_en_i          (cfg_rd_en_i),
        .cfg_addr_i           (cfg_addr_i),
        .cfg_wdata_i          (cfg_wdata_i),
        .cfg_rdata_o          (cfg_rdata_o),
        .enable_syndrome_o    (enable_syndrome_ctrl),
        .decoder_mode_o        (decoder_mode_ctrl),
        .lut_policy_meta_o    (lut_policy_meta_ctrl),
        .ml_policy_meta_o     (ml_policy_meta_ctrl),
        .uf_policy_meta_o     (uf_policy_meta_ctrl),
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
        .module_start_o       (module_start_ctrl),
        .module_stop_o        (module_stop_ctrl),
        .module_pause_o       (module_pause_ctrl),
        .module_resume_o       (module_resume_ctrl),
        // ML decoder weight programming
        .ml_weight_we_o       (ml_weight_we),
        .ml_weight_addr_o     (ml_weight_addr),
        .ml_weight_wdata_o   (ml_weight_wdata),
        .ml_policy_swap_o    (ml_policy_swap_ctrl),
        // Qubit mapping
        .map_we_o            (map_we),
        .map_addr_o          (map_addr),
        .map_phys_o          (map_phys),
        .map_enable_o        (map_enable_ctrl),
        // Cloud connectivity read-only outputs
        .fw_version_o       (fw_version_o),
        .heartbeat_o        (heartbeat_o),
        .uptime_cycles_o    (uptime_cycles_o),
        .capability_flags_o (capability_flags_o),
        .module_status_o    (module_status_o)
    );

    // Syndrome extraction
    logic [N_STAB-1:0] syndrome_bits;
    logic              syndrome_valid;

    module1_qec_fsm u_qec_fsm (
        .clk_qec      (clk_qec),
        .rst_n_qec    (rst_n_qec),
        .start_cmd_i  (module_start_qec),
        .stop_cmd_i   (module_stop_qec),
        .pause_cmd_i  (module_pause_qec),
        .resume_cmd_i (module_resume_qec),
        .round_start_i(round_start_i),
        .round_end_i  (round_end_i),
        .qec_enable_o (qec_enable_ctrl)
    );

    // CDC: qec_enable_ctrl is already in clk_qec domain (output of module1_qec_fsm)
    // No synchronizer needed — use directly

    syndrome_extractor #(
        .N_STAB(N_STAB)
    ) u_syndrome_extractor (
        .clk_qec         (clk_qec),
        .rst_n_qec       (rst_n_qec),
        .meas_data_i     (meas_data_i),
        .meas_valid_i     (meas_valid_i),
        .round_start_i    (round_start_i),
        .round_end_i      (round_end_i),
        .cfg_enable_i     (enable_syndrome_qec & qec_enable_ctrl),
        .syndrome_bits_o  (syndrome_bits),
        .syndrome_valid_o (syndrome_valid)
    );

    // Decoder engine (runtime-switchable mode)
    logic [CORR_WIDTH-1:0] correction_bits;
    logic                  correction_valid;
    logic [1:0]            decoder_path;
    logic [15:0]           decoder_confidence;
    logic [15:0]           decoder_latency_cycles;
    logic                  ml_policy_active_bank;
    logic [CORR_WIDTH-1:0] shadow_correction_bits;
    logic [15:0]           shadow_confidence;

    decoder_engine #(
        .N_STAB        (N_STAB),
        .CORR_WIDTH    (CORR_WIDTH),
        .UF_MAX_EDGES  (64),
        .UF_MAX_PASSES (4),
        .DECODER_MODE  (3),
        .ML_HIDDEN_UNITS(ML_HIDDEN_UNITS)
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
        .lut_cfg_syndrome_i       (lut_cfg_syndrome[N_STAB-1:0]),
        .lut_cfg_correction_i     (lut_cfg_correction),
        .lut_cfg_confidence_i     (lut_cfg_confidence),
        // UF configuration from control-plane bridge
        .uf_edge_cfg_we_i         (uf_edge_cfg_we),
        .uf_edge_cfg_is_edge_i    (uf_edge_cfg_is_edge),
        .uf_edge_cfg_addr_i       (uf_edge_cfg_addr),
        .uf_edge_cfg_wdata_i      (uf_edge_cfg_wdata),
        .uf_max_passes_i          (uf_max_passes),
        // Runtime decoder mode selection
        .decoder_mode_i            (decoder_mode_qec),
        // ML decoder weight programming
        .ml_weight_we_i          (ml_weight_we),
        .ml_weight_addr_i        (ml_weight_addr),
        .ml_weight_wdata_i      (ml_weight_wdata),
        // ML decoder policy hot-swap
        .ml_policy_swap_i        (ml_policy_swap_qec),
        .ml_policy_active_bank_o (ml_policy_active_bank),
        // QEC round boundary and rollback
        .qec_round_end_i         (qec_round_end_i),
        .policy_rollback_i       (policy_rollback_i),
        // Shadow policy evaluation (G11)
        .evaluate_shadow_i       (evaluate_shadow_i),
        .shadow_correction_o     (shadow_correction_bits),
        .shadow_confidence_o     (shadow_confidence)
    );

    // Feedback controller with qubit mapping and QICK handshake
    feedback_controller #(
        .CORR_WIDTH(CORR_WIDTH),
        .N_STAB(N_STAB)
    ) u_feedback_controller (
        .clk_qec            (clk_qec),
        .rst_n_qec          (rst_n_qec),
        .correction_bits_i  (correction_bits),
        .correction_valid_i  (correction_valid & qec_enable_ctrl),
        .map_we_i           (map_we),
        .map_addr_i         (map_addr[5:0]),
        .map_phys_i         (map_phys[5:0]),
        .map_enable_i       (map_enable_qec),
        .corr_cmd_o         (corr_cmd_o),
        .corr_cmd_valid_o   (corr_cmd_valid_o),
        .qec_cycle_start_i  (qec_cycle_start_i),
        .readout_end_i      (readout_end_i),
        .qec_complete_o     (qec_complete_o),
        .qec_fault_o        (qec_fault_o)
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
        .data_valid_i          (correction_valid & qec_enable_ctrl),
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

    // Wire shadow correction outputs to top-level (G11)
    assign shadow_correction_o  = shadow_correction_bits;
    assign shadow_confidence_o  = shadow_confidence;

endmodule