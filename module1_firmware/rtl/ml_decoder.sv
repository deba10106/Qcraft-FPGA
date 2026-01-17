module ml_decoder #(
    parameter int N_STAB     = 64,
    parameter int CORR_WIDTH = 64
) (
    input  logic                   clk_qec,
    input  logic                   rst_n_qec,

    input  logic [N_STAB-1:0]      syndrome_bits_i,
    input  logic                   syndrome_valid_i,

    output logic [CORR_WIDTH-1:0]  correction_bits_o,
    output logic                   correction_valid_o,

    output logic [15:0]            confidence_o
);
    logic [CORR_WIDTH-1:0] correction_next;

    // Combinational mapping; for now reuse the direct mapping,
    // which can later be replaced by a true ML inference engine.
    always_comb begin
        correction_next = '0;
        if (CORR_WIDTH >= N_STAB) begin
            correction_next[N_STAB-1:0] = syndrome_bits_i;
        end else begin
            correction_next = syndrome_bits_i[CORR_WIDTH-1:0];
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
                correction_bits_o  <= correction_next;
                correction_valid_o <= 1'b1;
                confidence_o       <= 16'h8000;  // distinguishable confidence level
            end
        end
    end

endmodule
