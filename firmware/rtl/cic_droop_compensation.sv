`timescale 1ns/1ps

module cic_droop_compensation #(
    parameter int N_STAB      = 48,
    parameter int IQ_WIDTH   = 12,
    parameter int COEFF_WIDTH = 16
) (
    input  logic                           clk,
    input  logic                           rst_n,
    input  logic                           valid_i,
    input  logic [N_STAB*2*IQ_WIDTH-1:0] iq_vec_i,
    input  logic [COEFF_WIDTH-1:0]         coeff0_i,
    input  logic [COEFF_WIDTH-1:0]         coeff1_i,
    input  logic [COEFF_WIDTH-1:0]         coeff2_i,
    output logic                           valid_o,
    output logic [N_STAB*2*IQ_WIDTH-1:0] iq_vec_o
);

    localparam int ACC_WIDTH = IQ_WIDTH + COEFF_WIDTH + 2;

    logic [N_STAB*2*IQ_WIDTH-1:0] delay0, delay1, delay2, delay3, delay4;
    logic [N_STAB*2*IQ_WIDTH-1:0] fir_iq_comb;
    logic valid_d0, valid_d1, valid_d2, valid_d3, valid_d4;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            delay0 <= '0; delay1 <= '0; delay2 <= '0; delay3 <= '0; delay4 <= '0;
            valid_d0 <= 1'b0; valid_d1 <= 1'b0; valid_d2 <= 1'b0;
            valid_d3 <= 1'b0; valid_d4 <= 1'b0;
        end else begin
            delay0 <= iq_vec_i;
            delay1 <= delay0;
            delay2 <= delay1;
            delay3 <= delay2;
            delay4 <= delay3;
            valid_d0 <= valid_i;
            valid_d1 <= valid_d0;
            valid_d2 <= valid_d1;
            valid_d3 <= valid_d2;
            valid_d4 <= valid_d3;
        end
    end

    always_comb begin
        for (int s = 0; s < N_STAB; s++) begin
            logic [IQ_WIDTH-1:0] i0, q0, i1, q1, i2, q2, i3, q3, i4, q4;
            logic [COEFF_WIDTH-1:0] c0, c1, c2;
            logic signed [ACC_WIDTH-1:0] i_acc, q_acc;
            logic signed [ACC_WIDTH-1:0] i_product0, i_product1, i_product2;
            logic signed [ACC_WIDTH-1:0] q_product0, q_product1, q_product2;
            logic [IQ_WIDTH-1:0] i_out, q_out;

            i0 = delay0[s*2*IQ_WIDTH +: IQ_WIDTH];
            q0 = delay0[s*2*IQ_WIDTH + IQ_WIDTH +: IQ_WIDTH];
            i1 = delay1[s*2*IQ_WIDTH +: IQ_WIDTH];
            q1 = delay1[s*2*IQ_WIDTH + IQ_WIDTH +: IQ_WIDTH];
            i2 = delay2[s*2*IQ_WIDTH +: IQ_WIDTH];
            q2 = delay2[s*2*IQ_WIDTH + IQ_WIDTH +: IQ_WIDTH];
            i3 = delay3[s*2*IQ_WIDTH +: IQ_WIDTH];
            q3 = delay3[s*2*IQ_WIDTH + IQ_WIDTH +: IQ_WIDTH];
            i4 = delay4[s*2*IQ_WIDTH +: IQ_WIDTH];
            q4 = delay4[s*2*IQ_WIDTH + IQ_WIDTH +: IQ_WIDTH];

            c0 = coeff0_i;
            c1 = coeff1_i;
            c2 = coeff2_i;

            i_product0 = $signed(c0) * $signed({1'b0, i2});
            i_product1 = $signed(c1) * $signed({1'b0, i1} + {1'b0, i3});
            i_product2 = $signed(c2) * $signed({1'b0, i0} + {1'b0, i4});
            i_acc = i_product0 + i_product1 + i_product2;

            q_product0 = $signed(c0) * $signed({1'b0, q2});
            q_product1 = $signed(c1) * $signed({1'b0, q1} + {1'b0, q3});
            q_product2 = $signed(c2) * $signed({1'b0, q0} + {1'b0, q4});
            q_acc = q_product0 + q_product1 + q_product2;

            i_out = i_acc[ACC_WIDTH-2 -: IQ_WIDTH];
            q_out = q_acc[ACC_WIDTH-2 -: IQ_WIDTH];

            fir_iq_comb[s*2*IQ_WIDTH +: IQ_WIDTH] = i_out;
            fir_iq_comb[s*2*IQ_WIDTH + IQ_WIDTH +: IQ_WIDTH] = q_out;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o  <= 1'b0;
            iq_vec_o <= '0;
        end else begin
            valid_o  <= valid_d4;
            iq_vec_o <= fir_iq_comb;
        end
    end

endmodule
