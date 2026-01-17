`timescale 1ns/1ps

// Simple I/Q integration and decimation frontend.
//
// For each stabilizer channel, accumulates DECIM successive I/Q samples
// and outputs the accumulated (integrated) I/Q once per DECIM cycles.
// This acts as a rectangular-window FIR + decimator, providing a more
// realistic DSP front-end before syndrome detection.

module iq_integrate_decimate #(
    parameter int N_STAB    = 48,
    parameter int IQ_WIDTH  = 12,
    parameter int DECIM     = 4
) (
    input  logic                               clk,
    input  logic                               rst_n,

    input  logic                               sample_valid_i,
    input  logic [N_STAB*2*IQ_WIDTH-1:0]       sample_iq_vec_i,

    output logic                               out_valid_o,
    output logic [N_STAB*2*IQ_WIDTH-1:0]       out_iq_vec_o
);

    localparam int ACC_WIDTH = IQ_WIDTH + $clog2(DECIM);

    logic [$clog2(DECIM)-1:0] decim_cnt;

    // Per-stabilizer accumulators
    logic signed [ACC_WIDTH-1:0] acc_i [N_STAB-1:0];
    logic signed [ACC_WIDTH-1:0] acc_q [N_STAB-1:0];

    integer j;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            decim_cnt   <= '0;
            out_valid_o <= 1'b0;
            out_iq_vec_o <= '0;
            for (j = 0; j < N_STAB; j = j + 1) begin
                acc_i[j] <= '0;
                acc_q[j] <= '0;
            end
        end else begin
            out_valid_o <= 1'b0;

            if (sample_valid_i) begin
                // Accumulate current samples for each stabilizer
                for (j = 0; j < N_STAB; j = j + 1) begin
                    logic signed [IQ_WIDTH-1:0] i_s;
                    logic signed [IQ_WIDTH-1:0] q_s;

                    i_s = sample_iq_vec_i[(j*2*IQ_WIDTH) +: IQ_WIDTH];
                    q_s = sample_iq_vec_i[(j*2*IQ_WIDTH) + IQ_WIDTH +: IQ_WIDTH];

                    if (decim_cnt == '0) begin
                        // Start new accumulation window
                        acc_i[j] <= {{(ACC_WIDTH-IQ_WIDTH){i_s[IQ_WIDTH-1]}}, i_s};
                        acc_q[j] <= {{(ACC_WIDTH-IQ_WIDTH){q_s[IQ_WIDTH-1]}}, q_s};
                    end else begin
                        acc_i[j] <= acc_i[j] + {{(ACC_WIDTH-IQ_WIDTH){i_s[IQ_WIDTH-1]}}, i_s};
                        acc_q[j] <= acc_q[j] + {{(ACC_WIDTH-IQ_WIDTH){q_s[IQ_WIDTH-1]}}, q_s};
                    end
                end

                if (decim_cnt == DECIM-1) begin
                    // Output integrated samples and reset counter
                    decim_cnt   <= '0;
                    out_valid_o <= 1'b1;

                    for (j = 0; j < N_STAB; j = j + 1) begin
                        // Truncate accumulators back to IQ_WIDTH bits.
                        // This effectively keeps the most significant bits
                        // of the integrated value. For simplicity we do not
                        // explicitly divide by DECIM here.
                        out_iq_vec_o[(j*2*IQ_WIDTH) +: IQ_WIDTH] <= acc_i[j][ACC_WIDTH-1 -: IQ_WIDTH];
                        out_iq_vec_o[(j*2*IQ_WIDTH) + IQ_WIDTH +: IQ_WIDTH] <= acc_q[j][ACC_WIDTH-1 -: IQ_WIDTH];
                    end
                end else begin
                    decim_cnt <= decim_cnt + 1'b1;
                end
            end
        end
    end

endmodule
