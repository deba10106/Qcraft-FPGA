module lut_decoder #(
    parameter int N_STAB      = 64,
    parameter int CORR_WIDTH  = 64,
    parameter int LUT_DEPTH   = 32
) (
    input  logic                   clk_qec,
    input  logic                   rst_n_qec,

    // Decode input
    input  logic [N_STAB-1:0]      syndrome_bits_i,
    input  logic                   syndrome_valid_i,

    // LUT programming interface (one entry per write)
    input  logic                   lut_we_i,
    input  logic [$clog2(LUT_DEPTH)-1:0] lut_addr_i,
    input  logic [N_STAB-1:0]      lut_syndrome_i,
    input  logic [CORR_WIDTH-1:0]  lut_correction_i,
    input  logic [15:0]            lut_confidence_i,

    // Correction output
    output logic [CORR_WIDTH-1:0]  correction_bits_o,
    output logic                   correction_valid_o,

    output logic [15:0]            confidence_o
);

    // Internal LUT storage
    typedef struct packed {
        logic [N_STAB-1:0]     syndrome;
        logic [CORR_WIDTH-1:0] correction;
        logic [15:0]           conf;
        logic                  valid;
    } lut_entry_t;

    lut_entry_t lut_mem[LUT_DEPTH];

    // Program LUT entries when idle or at any time; writes are single-cycle.
    integer k;
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (k = 0; k < LUT_DEPTH; k++) begin
                lut_mem[k].syndrome  <= '0;
                lut_mem[k].correction<= '0;
                lut_mem[k].conf      <= 16'd0;
                lut_mem[k].valid     <= 1'b0;
            end
        end else begin
            if (lut_we_i) begin
                lut_mem[lut_addr_i].syndrome   <= lut_syndrome_i;
                lut_mem[lut_addr_i].correction <= lut_correction_i;
                lut_mem[lut_addr_i].conf       <= lut_confidence_i;
                lut_mem[lut_addr_i].valid      <= 1'b1;
            end
        end
    end

    // Combinational match against programmed entries.
    logic                   match_found;
    logic [CORR_WIDTH-1:0] match_corr;
    logic [15:0]           match_conf;

    always_comb begin
        match_found = 1'b0;
        match_corr  = '0;
        match_conf  = 16'd0;
        for (int i = 0; i < LUT_DEPTH; i++) begin
            if (!match_found && lut_mem[i].valid && (lut_mem[i].syndrome == syndrome_bits_i)) begin
                match_found = 1'b1;
                match_corr  = lut_mem[i].correction;
                match_conf  = lut_mem[i].conf;
            end
        end
    end

    // Sequential outputs with one-cycle valid pulse when a new syndrome arrives.
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            correction_bits_o  <= '0;
            correction_valid_o <= 1'b0;
            confidence_o       <= 16'd0;
        end else begin
            correction_valid_o <= 1'b0;

            if (syndrome_valid_i) begin
                if (match_found) begin
                    correction_bits_o  <= match_corr;
                    correction_valid_o <= 1'b1;
                    confidence_o       <= match_conf;
                end else begin
                    correction_bits_o  <= '0;
                    correction_valid_o <= 1'b0;
                    confidence_o       <= 16'd0;
                end
            end
        end
    end

endmodule
