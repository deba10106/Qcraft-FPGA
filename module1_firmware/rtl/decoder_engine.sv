module decoder_engine #(
    parameter int N_STAB        = 64,
    parameter int CORR_WIDTH    = 64,
    // Union-find configuration limits (must match uf_decoder instantiation)
    parameter int UF_MAX_EDGES  = 64,
    parameter int UF_MAX_PASSES = 4,
    // Compile-time selection of active backend:
    // 0 = builtin (direct map), 1 = LUT, 2 = ML, 3 = UF
    parameter int DECODER_MODE  = 0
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
    input  logic [7:0]             uf_max_passes_i
);

    // Path encodings
    localparam logic [1:0] PATH_BUILTIN = 2'b11;
    localparam logic [1:0] PATH_LUT     = 2'b00;
    localparam logic [1:0] PATH_ML      = 2'b01;
    localparam logic [1:0] PATH_UF      = 2'b10;

    // Mode encodings (compile-time constant)
    localparam int MODE_BUILTIN = 0;
    localparam int MODE_LUT     = 1;
    localparam int MODE_ML      = 2;
    localparam int MODE_UF      = 3;

    // ------------------------------------------------------------------
    // Builtin direct-mapping decoder (one-cycle latency)
    // ------------------------------------------------------------------
    logic [CORR_WIDTH-1:0] builtin_corr_next;
    logic [CORR_WIDTH-1:0] builtin_corr_reg;
    logic                  builtin_valid_reg;

    // Combinational mapping from syndrome_bits_i to builtin_corr_next.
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
    // LUT and ML decoders (hierarchical instantiation)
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

    logic [CORR_WIDTH-1:0] ml_corr;
    logic                  ml_valid;
    logic [15:0]           ml_conf;

    ml_decoder #(
        .N_STAB    (N_STAB),
        .CORR_WIDTH(CORR_WIDTH)
    ) u_ml_decoder (
        .clk_qec          (clk_qec),
        .rst_n_qec        (rst_n_qec),
        .syndrome_bits_i  (syndrome_bits_i),
        .syndrome_valid_i (syndrome_valid_i),
        .correction_bits_o(ml_corr),
        .correction_valid_o(ml_valid),
        .confidence_o     (ml_conf)
    );

    // ------------------------------------------------------------------
    // Union-Find decoder (edge-RAM based, bounded passes)
    // ------------------------------------------------------------------
    logic [CORR_WIDTH-1:0] uf_corr;
    logic                  uf_valid;
    logic [15:0]           uf_conf;

    // Internal UF config signals derived from the generic control-plane view.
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
    // Backend selection and metadata
    // ------------------------------------------------------------------
    always_comb begin
        // Defaults: no correction
        correction_bits_o        = '0;
        correction_valid_o       = 1'b0;
        decoder_path_o           = PATH_BUILTIN;
        decoder_confidence_o     = 16'd0;
        decoder_latency_cycles_o = 16'd0;

        unique case (DECODER_MODE)
            MODE_BUILTIN: begin
                correction_bits_o        = builtin_corr_reg;
                correction_valid_o       = builtin_valid_reg;
                decoder_path_o           = PATH_BUILTIN;
                decoder_confidence_o     = builtin_valid_reg ? 16'hFFFF : 16'd0;
                decoder_latency_cycles_o = 16'd0;
            end
            MODE_LUT: begin
                correction_bits_o        = lut_corr;
                correction_valid_o       = lut_valid;
                decoder_path_o           = PATH_LUT;
                decoder_confidence_o     = lut_conf;
                decoder_latency_cycles_o = 16'd1;
            end
            MODE_ML: begin
                correction_bits_o        = ml_corr;
                correction_valid_o       = ml_valid;
                decoder_path_o           = PATH_ML;
                decoder_confidence_o     = ml_conf;
                decoder_latency_cycles_o = 16'd1;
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
                decoder_latency_cycles_o = 16'd0;
            end
        endcase
    end

endmodule
