`timescale 1ns/1ps

// DDC Bank
//
// Convenience wrapper that instantiates N parallel ddc_channel instances
// (one per stabilizer / readout channel). This moves the design toward
// the multi-channel DDC bank described in the TSD, while keeping the
// individual ddc_channel module reusable.
//
// For now, all channels share the same NCO configuration (freq_word_i,
// phase_offset_i). Future revisions may add per-channel configuration
// if required by the hardware platform.

module ddc_bank #(
    parameter int N_CH         = 48,
    parameter int ADC_WIDTH    = 14,
    parameter int NCO_WIDTH    = 32,
    parameter int LUT_DEPTH    = 1024,
    parameter int IQ_WIDTH     = 16,
    parameter int CIC_STAGES   = 3,
    parameter int CIC_DECIM    = 16,
    parameter int OUTPUT_WIDTH = 16
) (
    input  logic                          clk,
    input  logic                          rst_n,

    // Shared NCO configuration (can be extended to per-channel later)
    input  logic [NCO_WIDTH-1:0]          freq_word_i,
    input  logic [NCO_WIDTH-1:0]          phase_offset_i,

    // ADC inputs: packed vector of per-channel samples
    input  logic                          adc_valid_i,
    input  logic signed [N_CH*ADC_WIDTH-1:0] adc_data_vec_i,

    // Per-channel I/Q outputs (after decimation)
    output logic                          iq_valid_o,
    output logic signed [N_CH*OUTPUT_WIDTH-1:0] i_data_vec_o,
    output logic signed [N_CH*OUTPUT_WIDTH-1:0] q_data_vec_o
);

    // Internal wires for per-channel valids and phases (if needed)
    logic [N_CH-1:0]             iq_valid_ch;
    logic signed [OUTPUT_WIDTH-1:0] i_data_ch   [N_CH-1:0];
    logic signed [OUTPUT_WIDTH-1:0] q_data_ch   [N_CH-1:0];

    // Use OR-reduction of per-channel iq_valid as a simple aggregate valid.
    // Consumers needing per-channel timing can tap iq_valid_ch directly.
    assign iq_valid_o = |iq_valid_ch;

    genvar k;
    generate
        for (k = 0; k < N_CH; k = k + 1) begin : gen_ddc_channels
            logic signed [ADC_WIDTH-1:0] adc_sample_k;

            assign adc_sample_k = adc_data_vec_i[k*ADC_WIDTH +: ADC_WIDTH];

            ddc_channel #(
                .ADC_WIDTH    (ADC_WIDTH),
                .NCO_WIDTH    (NCO_WIDTH),
                .LUT_DEPTH    (LUT_DEPTH),
                .IQ_WIDTH     (IQ_WIDTH),
                .CIC_STAGES   (CIC_STAGES),
                .CIC_DECIM    (CIC_DECIM),
                .OUTPUT_WIDTH (OUTPUT_WIDTH)
            ) u_ddc_channel (
                .clk           (clk),
                .rst_n         (rst_n),
                .freq_word_i   (freq_word_i),
                .phase_offset_i(phase_offset_i),
                .adc_valid_i   (adc_valid_i),
                .adc_data_i    (adc_sample_k),
                .iq_valid_o    (iq_valid_ch[k]),
                .i_data_o      (i_data_ch[k]),
                .q_data_o      (q_data_ch[k]),
                .phase_o       ()  // phase not used at bank level
            );

            // Pack outputs into vectors
            assign i_data_vec_o[k*OUTPUT_WIDTH +: OUTPUT_WIDTH] = i_data_ch[k];
            assign q_data_vec_o[k*OUTPUT_WIDTH +: OUTPUT_WIDTH] = q_data_ch[k];
        end
    endgenerate

endmodule
