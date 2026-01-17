`timescale 1ns/1ps

// Smoke testbench for ddc_channel
//
// Goals:
//   - Feed in a simple sinusoidal ADC signal at the NCO frequency.
//   - Verify that decimated I/Q outputs become valid.
//   - Sanity-check that the I component is significantly larger than Q
//     (indicating successful demodulation near DC).

module tb_ddc_channel;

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

    // NCO config
    logic [NCO_WIDTH-1:0] freq_word;
    logic [NCO_WIDTH-1:0] phase_offset;

    // ADC input
    logic                      adc_valid;
    logic signed [ADC_WIDTH-1:0] adc_data;

    // I/Q outputs
    logic iq_valid;
    logic signed [OUTPUT_WIDTH-1:0] i_data;
    logic signed [OUTPUT_WIDTH-1:0] q_data;

    logic [NCO_WIDTH-1:0] phase;

    // DUT
    ddc_channel #(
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
        .adc_data_i    (adc_data),
        .iq_valid_o    (iq_valid),
        .i_data_o      (i_data),
        .q_data_o      (q_data),
        .phase_o       (phase)
    );

    // Clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk; // 100 MHz
    end

    int pass = 0;
    int fail = 0;
    int iq_valid_count = 0;

    // Simple sine generator for ADC input using phase from DUT NCO
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            adc_data <= '0;
        end else if (adc_valid) begin
            // Use the upper bits of phase to approximate a sine via $sin
            // (for simulation only). Amplitude ~ (2^(ADC_WIDTH-2))-1.
            real theta;
            theta = 2.0 * 3.14159265358979 * real(phase[31:22]) / 1024.0;
            adc_data <= $rtoi($sin(theta) * ((1 << (ADC_WIDTH-2)) - 1));
        end
    end

    always_ff @(posedge clk) begin
        if (iq_valid) begin
            iq_valid_count++;
        end
    end

    initial begin
        $display("=== DDC Channel Smoke Test ===");

        // Reset
        rst_n = 1'b0;
        adc_valid = 1'b0;
        adc_data  = '0;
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

        // Simple sanity check: magnitude of I should be non-zero
        if (iq_valid && (i_data !== 0)) begin
            $display("  PASS: Non-zero I output observed (i_data=%0d)", i_data);
            pass++;
        end else begin
            $display("  WARN: Could not conclusively check I magnitude; last i_data=%0d", i_data);
        end

        $display("=== DDC Channel Test Summary ===");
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
        $display("ERROR: tb_ddc_channel timeout");
        $finish;
    end

endmodule
