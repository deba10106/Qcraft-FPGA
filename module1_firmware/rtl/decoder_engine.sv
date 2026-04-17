module syndrome_weight_counter #(
    parameter int WIDTH = 64
) (
    input  logic [WIDTH-1:0] syndrome_i,
    output logic [$clog2(WIDTH+1)-1:0] weight_o
);

    logic [$clog2(WIDTH+1)-1:0] popcount;

    always_comb begin
        popcount = '0;
        for (int i = 0; i < WIDTH; i++) begin
            popcount = popcount + syndrome_i[i];
        end
    end

    assign weight_o = popcount;

endmodule

module decoder_engine #(
    parameter int N_STAB        = 64,
    parameter int CORR_WIDTH    = 64,
    // Union-find configuration limits (must match uf_decoder instantiation)
    parameter int UF_MAX_EDGES  = 64,
    parameter int UF_MAX_PASSES  = 4,
    // Compile-time default selection of active backend:
    // 0 = builtin (direct map), 1 = LUT, 2 = ML, 3 = UF
    parameter int DECODER_MODE  = 0,
    // ML decoder parameters
    parameter int ML_HIDDEN_UNITS = 64,
    parameter int ML_WEIGHT_W     = 8,
    parameter int ML_BIAS_W       = 16,
    parameter int ML_ACCUM_W       = 32,
    // Cascade thresholds (TSD_04)
    parameter int LOW_WEIGHT_THRESHOLD      = 3,
    parameter int HIGH_CONFIDENCE_THRESHOLD = 16'hF333
) (
    input  logic                   clk_qec,
    input  logic                   rst_n_qec,

    // Syndrome input
    input  logic [N_STAB-1:0]      syndrome_bits_i,
    input  logic                   syndrome_valid_i,

    // Correction output
    output logic [CORR_WIDTH-1:0]  correction_bits_o,
    output logic                   correction_valid_o,

    // Decoder metadata
    output logic [1:0]             decoder_path_o,
    output logic [15:0]            decoder_confidence_o,
    output logic [15:0]            decoder_latency_cycles_o,

    // Cascade path indicator (valid when active_mode == MODE_LUT)
    output logic [1:0]             cascade_path_o,

    // LUT configuration interface (programmed by control-plane or Desktop)
    input  logic                   lut_cfg_we_i,
    input  logic [15:0]            lut_cfg_addr_i,
    input  logic [N_STAB-1:0]      lut_cfg_syndrome_i,
    input  logic [CORR_WIDTH-1:0]  lut_cfg_correction_i,
    input  logic [15:0]            lut_cfg_confidence_i,

    // Union-find configuration interface (driven from control-plane)
    input  logic                   uf_edge_cfg_we_i,
    input  logic                   uf_edge_cfg_is_edge_i,
    input  logic [15:0]            uf_edge_cfg_addr_i,
    input  logic [31:0]            uf_edge_cfg_wdata_i,
    input  logic [7:0]             uf_max_passes_i,

    // Runtime decoder mode selection (overrides DECODER_MODE parameter)
    input  logic [1:0]             decoder_mode_i,

    // ML decoder weight programming interface
    input  logic                   ml_weight_we_i,
    input  logic [7:0]            ml_weight_addr_i,
    input  logic [31:0]           ml_weight_wdata_i,

    // ML decoder policy hot-swap
    input  logic                   ml_policy_swap_i,
    output logic                   ml_policy_active_bank_o,

    // QEC round boundary (for safe policy swap)
    input  logic                   qec_round_end_i,

    // Policy rollback (restore previous bank)
    input  logic                   policy_rollback_i,

    // Shadow policy evaluation (G11: online A/B testing)
    input  logic                   evaluate_shadow_i,
    output logic [CORR_WIDTH-1:0]  shadow_correction_o,
    output logic [15:0]           shadow_confidence_o
);

    // Path encodings
    localparam logic [1:0] PATH_BUILTIN = 2'b11;
    localparam logic [1:0] PATH_LUT     = 2'b00;
    localparam logic [1:0] PATH_ML      = 2'b01;
    localparam logic [1:0] PATH_UF      = 2'b10;

    // Mode encodings
    localparam int MODE_BUILTIN = 0;
    localparam int MODE_LUT     = 1;
    localparam int MODE_ML      = 2;
    localparam int MODE_UF      = 3;

    // Active decoder mode (runtime-switchable)
    logic [1:0] active_mode;
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            active_mode <= DECODER_MODE[1:0];
        end else begin
            active_mode <= decoder_mode_i;
        end
    end

    // ------------------------------------------------------------------
    // Syndrome weight counter (popcount for cascade logic)
    // ------------------------------------------------------------------
    localparam int WEIGHT_W = $clog2(N_STAB + 1);
    logic [WEIGHT_W-1:0] syndrome_weight;

    syndrome_weight_counter #(
        .WIDTH (N_STAB)
    ) u_syndrome_weight (
        .syndrome_i (syndrome_bits_i),
        .weight_o   (syndrome_weight)
    );

    // ------------------------------------------------------------------
    // Builtin direct-mapping decoder (one-cycle latency)
    // ------------------------------------------------------------------
    logic [CORR_WIDTH-1:0] builtin_corr_next;
    logic [CORR_WIDTH-1:0] builtin_corr_reg;
    logic                  builtin_valid_reg;

    always_comb begin
        builtin_corr_next = '0;
        if (CORR_WIDTH >= N_STAB) begin
            builtin_corr_next[N_STAB-1:0] = syndrome_bits_i;
        end else begin
            builtin_corr_next = syndrome_bits_i[CORR_WIDTH-1:0];
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            builtin_corr_reg  <= '0;
            builtin_valid_reg <= 1'b0;
        end else begin
            builtin_valid_reg <= 1'b0;
            if (syndrome_valid_i) begin
                builtin_corr_reg  <= builtin_corr_next;
                builtin_valid_reg <= 1'b1;
            end
        end
    end

    // ------------------------------------------------------------------
    // LUT decoder
    // ------------------------------------------------------------------
    logic [CORR_WIDTH-1:0] lut_corr;
    logic                  lut_valid;
    logic [15:0]           lut_conf;

    lut_decoder #(
        .N_STAB     (N_STAB),
        .CORR_WIDTH (CORR_WIDTH),
        .LUT_DEPTH  (32)
    ) u_lut_decoder (
        .clk_qec           (clk_qec),
        .rst_n_qec         (rst_n_qec),
        .syndrome_bits_i   (syndrome_bits_i),
        .syndrome_valid_i  (syndrome_valid_i),
        .lut_we_i          (lut_cfg_we_i),
        .lut_addr_i        (lut_cfg_addr_i[$clog2(32)-1:0]),
        .lut_syndrome_i    (lut_cfg_syndrome_i),
        .lut_correction_i  (lut_cfg_correction_i),
        .lut_confidence_i  (lut_cfg_confidence_i),
        .correction_bits_o (lut_corr),
        .correction_valid_o(lut_valid),
        .confidence_o      (lut_conf)
    );

    // ------------------------------------------------------------------
    // ML decoder (quantized 2-layer MLP)
    // ------------------------------------------------------------------
    logic [CORR_WIDTH-1:0] ml_corr;
    logic                  ml_valid;
    logic [15:0]           ml_conf;
    logic [CORR_WIDTH-1:0] ml_shadow_corr;
    logic [15:0]           ml_shadow_conf;

    ml_decoder #(
        .N_STAB      (N_STAB),
        .CORR_WIDTH  (CORR_WIDTH),
        .HIDDEN_UNITS(ML_HIDDEN_UNITS),
        .WEIGHT_W    (ML_WEIGHT_W),
        .BIAS_W      (ML_BIAS_W),
        .ACCUM_W     (ML_ACCUM_W)
    ) u_ml_decoder (
        .clk_qec               (clk_qec),
        .rst_n_qec             (rst_n_qec),
        .syndrome_bits_i       (syndrome_bits_i),
        .syndrome_valid_i      (syndrome_valid_i),
        .correction_bits_o     (ml_corr),
        .correction_valid_o    (ml_valid),
        .confidence_o          (ml_conf),
        .weight_we_i           (ml_weight_we_i),
        .weight_addr_i         (ml_weight_addr_i),
        .weight_wdata_i        (ml_weight_wdata_i),
        .policy_swap_i         (ml_policy_swap_i),
        .qec_round_end_i       (qec_round_end_i),
        .policy_rollback_i     (policy_rollback_i),
        .policy_active_bank_o  (ml_policy_active_bank_o),
        .policy_swap_pending_o (),
        .rollback_available_o  (),
        .evaluate_shadow_i     (evaluate_shadow_i),
        .shadow_correction_o   (ml_shadow_corr),
        .shadow_confidence_o   (ml_shadow_conf)
    );

    // ------------------------------------------------------------------
    // Union-Find decoder (edge-RAM based, bounded passes)
    // ------------------------------------------------------------------
    logic [CORR_WIDTH-1:0] uf_corr;
    logic                  uf_valid;
    logic [15:0]           uf_conf;

    localparam int UF_ADDR_W = (UF_MAX_EDGES <= 1) ? 1 : $clog2(UF_MAX_EDGES);
    localparam int UF_IDX_W  = (N_STAB <= 1)      ? 1 : $clog2(N_STAB);

    logic [UF_ADDR_W-1:0] uf_edge_addr;
    logic [UF_IDX_W-1:0]  uf_edge_src;
    logic [UF_IDX_W-1:0]  uf_edge_dst;

    always_comb begin
        uf_edge_addr = uf_edge_cfg_addr_i[UF_ADDR_W-1:0];
        uf_edge_src  = uf_edge_cfg_wdata_i[UF_IDX_W-1:0];
        uf_edge_dst  = uf_edge_cfg_wdata_i[2*UF_IDX_W-1:UF_IDX_W];
    end

    uf_decoder #(
        .N_STAB     (N_STAB),
        .CORR_WIDTH (CORR_WIDTH),
        .MAX_EDGES  (UF_MAX_EDGES),
        .MAX_PASSES (UF_MAX_PASSES)
    ) u_uf_decoder (
        .clk_qec          (clk_qec),
        .rst_n_qec        (rst_n_qec),
        .syndrome_bits_i  (syndrome_bits_i),
        .syndrome_valid_i (syndrome_valid_i),
        .edge_cfg_we_i    (uf_edge_cfg_we_i & uf_edge_cfg_is_edge_i),
        .edge_cfg_addr_i  (uf_edge_addr),
        .edge_cfg_src_i   (uf_edge_src),
        .edge_cfg_dst_i   (uf_edge_dst),
        .max_passes_i     (uf_max_passes_i),
        .correction_bits_o(uf_corr),
        .correction_valid_o(uf_valid),
        .confidence_o     (uf_conf)
    );

    // ------------------------------------------------------------------
    // Cascade selection logic (TSD_04)
    // ------------------------------------------------------------------
    logic use_lut_in_cascade;

    always_comb begin
        use_lut_in_cascade = 1'b0;
        if (!lut_valid) begin
            use_lut_in_cascade = 1'b0;
        end else if (syndrome_weight <= LOW_WEIGHT_THRESHOLD[WEIGHT_W-1:0]) begin
            use_lut_in_cascade = 1'b1;
        end else if (lut_conf > HIGH_CONFIDENCE_THRESHOLD) begin
            use_lut_in_cascade = 1'b1;
        end else begin
            use_lut_in_cascade = 1'b0;
        end
    end

    // ------------------------------------------------------------------
    // Backend selection and metadata (runtime-switchable)
    // ------------------------------------------------------------------
    always_comb begin
        correction_bits_o        = '0;
        correction_valid_o       = 1'b0;
        decoder_path_o           = PATH_BUILTIN;
        decoder_confidence_o     = 16'd0;
        decoder_latency_cycles_o = 16'd0;
        cascade_path_o           = PATH_LUT;
        shadow_correction_o      = ml_shadow_corr;
        shadow_confidence_o      = ml_shadow_conf;

        unique case (active_mode)
            MODE_BUILTIN: begin
                correction_bits_o        = builtin_corr_reg;
                correction_valid_o       = builtin_valid_reg;
                decoder_path_o           = PATH_BUILTIN;
                decoder_confidence_o     = builtin_valid_reg ? 16'hFFFF : 16'd0;
                decoder_latency_cycles_o = 16'd1;
            end
            MODE_LUT: begin
                if (use_lut_in_cascade) begin
                    correction_bits_o        = lut_corr;
                    correction_valid_o       = lut_valid;
                    decoder_path_o           = PATH_LUT;
                    decoder_confidence_o     = lut_conf;
                    cascade_path_o           = PATH_LUT;
                end else begin
                    correction_bits_o        = ml_corr;
                    correction_valid_o       = ml_valid;
                    decoder_path_o           = PATH_ML;
                    decoder_confidence_o     = ml_conf;
                    cascade_path_o           = PATH_ML;
                end
                decoder_latency_cycles_o = 16'd5;
            end
            MODE_ML: begin
                correction_bits_o        = ml_corr;
                correction_valid_o       = ml_valid;
                decoder_path_o           = PATH_ML;
                decoder_confidence_o     = ml_conf;
                decoder_latency_cycles_o = 16'd5;
            end
            MODE_UF: begin
                correction_bits_o        = uf_corr;
                correction_valid_o       = uf_valid;
                decoder_path_o           = PATH_UF;
                decoder_confidence_o     = uf_conf;
                decoder_latency_cycles_o = UF_MAX_PASSES[15:0];
            end
            default: begin
                correction_bits_o        = builtin_corr_reg;
                correction_valid_o       = builtin_valid_reg;
                decoder_path_o           = PATH_BUILTIN;
                decoder_confidence_o     = builtin_valid_reg ? 16'hFFFF : 16'd0;
                decoder_latency_cycles_o = 16'd1;
            end
        endcase
    end

endmodule
