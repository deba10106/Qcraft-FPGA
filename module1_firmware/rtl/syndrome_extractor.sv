module syndrome_extractor #(
    parameter int N_STAB = 64
) (
    input  logic                 clk_qec,
    input  logic                 rst_n_qec,

    // Measurement input
    input  logic [31:0]          meas_data_i,
    input  logic                 meas_valid_i,
    input  logic                 round_start_i,
    input  logic                 round_end_i,

    // Configuration (abstracted)
    input  logic                 cfg_enable_i,

    // Syndrome output
    output logic [N_STAB-1:0]    syndrome_bits_o,
    output logic                 syndrome_valid_o
);
    // Internal accumulator for current round's raw measurement bits.
    // For now, we treat the lower N_STAB bits of meas_data_i as the
    // per-stabilizer measurement outcomes for this cycle.

    logic [N_STAB-1:0] syndrome_accum;
    logic              syndrome_valid_d;

    // Clear accumulator at the start of a round when enabled.
    // As meas_valid_i pulses during the round, we OR in the observed
    // measurement bits. This implements a simple “any error observed”
    // aggregation over the round window.
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            syndrome_accum   <= '0;
            syndrome_bits_o  <= '0;
            syndrome_valid_d <= 1'b0;
        end else begin
            syndrome_valid_d <= 1'b0;

            if (cfg_enable_i) begin
                // Start of round: reset accumulator.
                if (round_start_i) begin
                    syndrome_accum <= '0;
                end

                // Accumulate measurement bits while valid.
                if (meas_valid_i) begin
                    syndrome_accum <= syndrome_accum |
                                     meas_data_i[N_STAB-1:0];
                end

                // End of round: publish stable syndrome.
                if (round_end_i) begin
                    syndrome_bits_o  <= syndrome_accum;
                    syndrome_valid_d <= 1'b1;
                end
            end
        end
    end

    // Registered valid pulse for consumers.
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            syndrome_valid_o <= 1'b0;
        end else begin
            syndrome_valid_o <= syndrome_valid_d;
        end
    end

endmodule
