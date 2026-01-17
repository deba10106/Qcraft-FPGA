module feedback_controller #(
    parameter int CORR_WIDTH = 64
) (
    input  logic                   clk_qec,
    input  logic                   rst_n_qec,

    // Correction input from decoder
    input  logic [CORR_WIDTH-1:0]  correction_bits_i,
    input  logic                   correction_valid_i,

    // Encoded correction command output toward QICK/Qubec or DAC/control fabric
    output logic [CORR_WIDTH-1:0]  corr_cmd_o,
    output logic                   corr_cmd_valid_o
);
    // For now, implement a direct mapping from the decoder's correction
    // bits to the outgoing correction command bus. This preserves timing
    // and semantics while allowing downstream integration with QICK/Qubec
    // or DAC/control fabric.

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            corr_cmd_o       <= '0;
            corr_cmd_valid_o <= 1'b0;
        end else begin
            corr_cmd_valid_o <= 1'b0;

            if (correction_valid_i) begin
                corr_cmd_o       <= correction_bits_i;
                corr_cmd_valid_o <= 1'b1;
            end
        end
    end

endmodule
