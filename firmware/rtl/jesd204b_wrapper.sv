`timescale 1ns/1ps

module jesd204b_wrapper #(
    parameter int N_STAB       = 48,
    parameter int IQ_WIDTH    = 12,
    parameter int GAMMA_WIDTH = 16,
    parameter int LANE_COUNT  = 4,
    parameter int SAMPLE_WIDTH = 16,
    parameter int FIFO_DEPTH  = 16
) (
    input  logic                               clk_jesd,
    input  logic                               rst_n_jesd,
    input  logic                               clk_qec,
    input  logic                               rst_n_qec,

    input  logic                               rx_valid_i,
    input  logic [LANE_COUNT*SAMPLE_WIDTH-1:0] rx_data_i,

    output logic                               tx_valid_o,
    output logic [LANE_COUNT*SAMPLE_WIDTH-1:0] tx_data_o,
    output logic                               tx_sof_o,

    output logic                               iq_valid_o,
    output logic [N_STAB*2*IQ_WIDTH-1:0]   iq_vec_o,

    input  logic                               gamma_valid_i,
    input  logic [N_STAB*GAMMA_WIDTH-1:0]  gamma_cool_vec_i,

    output logic                               rx_aligned_o,
    output logic                               tx_aligned_o,
    output logic [15:0]                         adc_sample_count_o,
    output logic [15:0]                         dac_sample_count_o
);

    localparam int PTR_W = $clog2(FIFO_DEPTH);

    logic [LANE_COUNT*SAMPLE_WIDTH-1:0] adc_fifo_mem [FIFO_DEPTH-1:0];
    logic [PTR_W-1:0] adc_wr_ptr;
    logic [PTR_W-1:0] adc_wr_ptr_gray;
    logic [PTR_W-1:0] adc_wr_ptr_gray_meta;

    logic [PTR_W-1:0] adc_rd_ptr;
    logic [PTR_W-1:0] adc_rd_ptr_gray;
    logic [PTR_W-1:0] adc_rd_ptr_gray_q;
    logic [PTR_W-1:0] adc_wr_ptr_gray_sync1;
    logic [PTR_W-1:0] adc_wr_ptr_gray_sync2;
    logic [PTR_W:0] adc_count;
    logic [N_STAB*2*IQ_WIDTH-1:0] iq_vec_raw_comb;
    logic [N_STAB*2*IQ_WIDTH-1:0] iq_vec_raw;
    logic adc_fifo_re;

    function automatic logic [PTR_W-1:0] gray_to_bin(input logic [PTR_W-1:0] gray);
        logic [PTR_W-1:0] bin;
        bin = '0;
        for (int i = 0; i < PTR_W; i++) begin
            bin[i] = (i == 0) ? gray[i] : bin[i-1] ^ gray[i];
        end
        return bin;
    endfunction

    always_ff @(posedge clk_jesd or negedge rst_n_jesd) begin
        if (!rst_n_jesd) begin
            adc_wr_ptr <= '0;
            adc_wr_ptr_gray <= '0;
            adc_wr_ptr_gray_meta <= '0;
        end else begin
            adc_wr_ptr_gray_meta <= adc_wr_ptr_gray;
            if (rx_valid_i) begin
                adc_fifo_mem[adc_wr_ptr] <= rx_data_i;
                adc_wr_ptr <= adc_wr_ptr + 1'b1;
                adc_wr_ptr_gray <= adc_wr_ptr ^ (adc_wr_ptr >> 1);
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            adc_wr_ptr_gray_sync1 <= '0;
            adc_wr_ptr_gray_sync2 <= '0;
            adc_rd_ptr <= '0;
            adc_rd_ptr_gray <= '0;
            adc_rd_ptr_gray_q <= '0;
            adc_count <= '0;
            iq_vec_raw <= '0;
            iq_valid_o <= 1'b0;
            adc_sample_count_o <= '0;
            adc_fifo_re <= 1'b0;
        end else begin
            adc_wr_ptr_gray_sync1 <= adc_wr_ptr_gray_meta;
            adc_wr_ptr_gray_sync2 <= adc_wr_ptr_gray_sync1;
            adc_rd_ptr_gray_q <= adc_rd_ptr_gray;

            adc_count <= {1'b0, gray_to_bin(adc_wr_ptr_gray_sync2)} -
                         {1'b0, gray_to_bin(adc_rd_ptr_gray_q[PTR_W-1:0])};

            adc_fifo_re <= (adc_count > 1) || (adc_count == 1 && !adc_fifo_re);

            if (adc_fifo_re) begin
                iq_vec_raw <= iq_vec_raw_comb;
                iq_valid_o <= 1'b1;
                adc_rd_ptr <= adc_rd_ptr + 1'b1;
                adc_rd_ptr_gray <= adc_rd_ptr ^ (adc_rd_ptr >> 1);
                adc_sample_count_o <= adc_sample_count_o + 1'b1;
            end else begin
                iq_valid_o <= 1'b0;
            end
        end
    end

    always_comb begin
        for (int s = 0; s < N_STAB; s++) begin
            int lane_idx;
            logic [SAMPLE_WIDTH-1:0] sample;
            lane_idx = s / (SAMPLE_WIDTH / IQ_WIDTH);
            if (lane_idx < LANE_COUNT) begin
                sample = adc_fifo_mem[adc_rd_ptr][(lane_idx+1)*SAMPLE_WIDTH-1 -: SAMPLE_WIDTH];
                iq_vec_raw_comb[s*2*IQ_WIDTH +: IQ_WIDTH] = sample[IQ_WIDTH-1:0];
                iq_vec_raw_comb[s*2*IQ_WIDTH + IQ_WIDTH +: IQ_WIDTH] = sample[IQ_WIDTH-1:0];
            end else begin
                iq_vec_raw_comb[s*2*IQ_WIDTH +: 2*IQ_WIDTH] = '0;
            end
        end
    end

    assign iq_vec_o = iq_vec_raw;
    assign rx_aligned_o = 1'b1;

    // =========================================================================
    // DAC path
    // =========================================================================
    logic [LANE_COUNT*SAMPLE_WIDTH-1:0] dac_fifo_mem [FIFO_DEPTH-1:0];
    logic [PTR_W-1:0] dac_wr_ptr;
    logic [PTR_W-1:0] dac_rd_ptr;
    logic [PTR_W:0] dac_count;
    logic dac_fifo_full;
    logic dac_fifo_empty;
    logic dac_fifo_re;
    logic [LANE_COUNT*SAMPLE_WIDTH-1:0] dac_tx_data;
    logic dac_tx_valid;

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            dac_wr_ptr <= '0;
            dac_rd_ptr <= '0;
            dac_count <= '0;
            dac_fifo_full <= 1'b0;
            dac_fifo_empty <= 1'b1;
            dac_fifo_re <= 1'b0;
            dac_tx_data <= '0;
            dac_tx_valid <= 1'b0;
            dac_sample_count_o <= '0;
        end else begin
            dac_fifo_full <= (dac_count >= FIFO_DEPTH[PTR_W:0]);
            dac_fifo_empty <= (dac_count == 0);
            dac_fifo_re <= !dac_fifo_empty;

            if (gamma_valid_i && !dac_fifo_full) begin
                dac_fifo_mem[dac_wr_ptr[PTR_W-1:0]] <= '0;
                for (int s = 0; s < LANE_COUNT && s < N_STAB; s++) begin
                    dac_fifo_mem[dac_wr_ptr[PTR_W-1:0]][(s+1)*SAMPLE_WIDTH-1 -: SAMPLE_WIDTH] <=
                        {{(SAMPLE_WIDTH-GAMMA_WIDTH){1'b0}}, gamma_cool_vec_i[(s+1)*GAMMA_WIDTH-1 -: GAMMA_WIDTH]};
                end
                dac_wr_ptr <= dac_wr_ptr + 1'b1;
                dac_count <= dac_count + 1'b1;
            end

            if (dac_fifo_re) begin
                dac_tx_data <= dac_fifo_mem[dac_rd_ptr[PTR_W-1:0]];
                dac_tx_valid <= 1'b1;
                dac_rd_ptr <= dac_rd_ptr + 1'b1;
                dac_count <= dac_count - 1'b1;
                dac_sample_count_o <= dac_sample_count_o + 1'b1;
            end else begin
                dac_tx_valid <= 1'b0;
            end
        end
    end

    assign tx_data_o   = dac_tx_data;
    assign tx_valid_o = dac_tx_valid;
    assign tx_sof_o    = dac_tx_valid;
    assign tx_aligned_o = 1'b1;

endmodule
