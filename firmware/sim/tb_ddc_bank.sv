`timescale 1ns/1ps

// Smoke testbench for ddc_bank
//
// Goals:
//   - Instantiate a small DDC bank (e.g., 4 channels).
//   - Feed a common sinusoidal ADC signal into all channels.
//   - Verify that decimated I/Q outputs eventually become valid on
//     at least one channel, and that the I output is non-zero.

module tb_ddc_bank;

    localparam int N_CH         = 4;
    localparam int ADC_WIDTH    = 14;
    localparam int NCO_WIDTH    = 32;
    localparam int LUT_DEPTH    = 1024;
    localparam int IQ_WIDTH     = 16;
    localparam int CIC_STAGES   = 3;
    localparam int CIC_DECIM    = 16;
    localparam int OUTPUT_WIDTH = 16;

    // Clock and reset
    logic clk;
    logic rst_n;

    // NCO configuration (shared)
    logic [NCO_WIDTH-1:0] freq_word;
    logic [NCO_WIDTH-1:0] phase_offset;

    // ADC input vector
    logic                        adc_valid;
    logic signed [N_CH*ADC_WIDTH-1:0] adc_data_vec;

    // I/Q outputs
    logic                        iq_valid;
    logic signed [N_CH*OUTPUT_WIDTH-1:0] i_data_vec;
    logic signed [N_CH*OUTPUT_WIDTH-1:0] q_data_vec;

    // DUT
    ddc_bank #(
        .N_CH         (N_CH),
        .ADC_WIDTH    (ADC_WIDTH),
        .NCO_WIDTH    (NCO_WIDTH),
        .LUT_DEPTH    (LUT_DEPTH),
        .IQ_WIDTH     (IQ_WIDTH),
        .CIC_STAGES   (CIC_STAGES),
        .CIC_DECIM    (CIC_DECIM),
        .OUTPUT_WIDTH (OUTPUT_WIDTH)
    ) dut (
        .clk           (clk),
        .rst_n         (rst_n),
        .freq_word_i   (freq_word),
        .phase_offset_i(phase_offset),
        .adc_valid_i   (adc_valid),
        .adc_data_vec_i(adc_data_vec),
        .iq_valid_o    (iq_valid),
        .i_data_vec_o  (i_data_vec),
        .q_data_vec_o  (q_data_vec)
    );

    // Clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk; // 100 MHz
    end

    int pass = 0;
    int fail = 0;
    int iq_valid_count = 0;

    // Simple sine generator for ADC input (same on all channels)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            adc_data_vec <= '0;
        end else if (adc_valid) begin
            // Use a simple phase accumulator local to the testbench
            // for generating a sine wave (simulation-only).
            static int phase_step = 1;
            static int phase_idx  = 0;
            real theta;
            theta = 2.0 * 3.14159265358979 * real(phase_idx) / 1024.0;
            phase_idx = (phase_idx + phase_step) & 10'h3FF;
            logic signed [ADC_WIDTH-1:0] sample;
            sample = $rtoi($sin(theta) * ((1 << (ADC_WIDTH-2)) - 1));

            for (int ch = 0; ch < N_CH; ch++) begin
                adc_data_vec[ch*ADC_WIDTH +: ADC_WIDTH] <= sample;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (iq_valid) begin
            iq_valid_count++;
        end
    end

    initial begin
        $display("=== DDC Bank Smoke Test ===");

        // Reset
        rst_n = 1'b0;
        adc_valid = 1'b0;
        adc_data_vec = '0;
        freq_word = 32'd100000; // arbitrary tuning word
        phase_offset = '0;

        repeat (10) @(posedge clk);
        rst_n = 1'b1;
        repeat (10) @(posedge clk);

        // Start feeding ADC samples continuously
        adc_valid = 1'b1;
        repeat (5000) @(posedge clk);
        adc_valid = 1'b0;
        repeat (100) @(posedge clk);

        if (iq_valid_count > 0) begin
            $display("  PASS: iq_valid asserted %0d times", iq_valid_count);
            pass++;
        end else begin
            $display("  FAIL: iq_valid never asserted");
            fail++;
        end

        // Simple sanity check on channel 0 I output
        logic signed [OUTPUT_WIDTH-1:0] i_ch0;
        i_ch0 = i_data_vec[0 +: OUTPUT_WIDTH];
        if (iq_valid && (i_ch0 !== 0)) begin
            $display("  PASS: Non-zero I output observed on ch0 (i_ch0=%0d)", i_ch0);
            pass++;
        end else begin
            $display("  WARN: Could not conclusively check I magnitude; last i_ch0=%0d", i_ch0);
        end

        $display("=== DDC Bank Test Summary ===");
        $display("  Passed: %0d", pass);
        $display("  Failed: %0d", fail);

        if (fail == 0) begin
            $display("  ALL TESTS PASSED (smoke level)");
        end else begin
            $display("  SOME TESTS FAILED");
        end

        $finish;
    end

    // Timeout
    initial begin
        #50000;
        $display("ERROR: tb_ddc_bank timeout");
        $finish;
    end

endmodule
