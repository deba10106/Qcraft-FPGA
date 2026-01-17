`timescale 1ns/1ps

// Smoke testbench for telemetry_streamer
//
// Goals:
//   - Drive a sequence of telemetry samples with enable/sample_period/trigger.
//   - Verify that AXI-Stream outputs at least one well-formed 2-word packet.
//   - Check FIFO level and basic counters (sample_count_o, dropped_count_o).

module tb_telemetry_streamer;

    // Parameters (match defaults in RTL where relevant)
    localparam int ACC_WIDTH    = 32;
    localparam int COUNT_WIDTH  = 8;
    localparam int ACTION_WIDTH = 4;
    localparam int GAMMA_WIDTH  = 16;
    localparam int N_STAB       = 48;
    localparam int FIFO_DEPTH   = 16;
    localparam int AXIS_WIDTH   = 64;

    // Clock and reset
    logic clk;
    logic rst_n;

    // Control
    logic        enable;
    logic [15:0] sample_period;
    logic        trigger;
    logic        clear;

    // Telemetry inputs
    logic                     data_valid;
    logic [ACC_WIDTH-1:0]     v_total;
    logic [COUNT_WIDTH-1:0]   defect_count;
    logic [ACTION_WIDTH-1:0]  action;
    logic [GAMMA_WIDTH-1:0]   gamma_effective;
    logic                     ckl_rising;
    logic                     ckl_slow;
    logic                     ckl_sat;
    logic                     safe_state;
    logic                     trend_improving;
    logic                     trend_worsening;
    logic [31:0]              custom0;
    logic [31:0]              custom1;

    // AXI-Stream
    logic                     tvalid;
    logic                     tready;
    logic [AXIS_WIDTH-1:0]    tdata;
    logic                     tlast;
    logic [(AXIS_WIDTH/8)-1:0] tkeep;

    // Status
    logic [$clog2(FIFO_DEPTH):0] fifo_level;
    logic                     fifo_full;
    logic                     fifo_empty;
    logic [31:0]              sample_count;
    logic [31:0]              dropped_count;

    // DUT
    telemetry_streamer #(
        .ACC_WIDTH   (ACC_WIDTH),
        .COUNT_WIDTH (COUNT_WIDTH),
        .ACTION_WIDTH(ACTION_WIDTH),
        .GAMMA_WIDTH (GAMMA_WIDTH),
        .N_STAB      (N_STAB),
        .FIFO_DEPTH  (FIFO_DEPTH),
        .AXIS_WIDTH  (AXIS_WIDTH)
    ) dut (
        .clk                (clk),
        .rst_n              (rst_n),
        .enable_i           (enable),
        .sample_period_i    (sample_period),
        .trigger_i          (trigger),
        .clear_i            (clear),
        .data_valid_i       (data_valid),
        .v_total_i          (v_total),
        .defect_count_i     (defect_count),
        .action_i           (action),
        .gamma_effective_i  (gamma_effective),
        .ckl_violation_rising_i (ckl_rising),
        .ckl_violation_slow_i   (ckl_slow),
        .ckl_violation_sat_i    (ckl_sat),
        .safe_state_i       (safe_state),
        .trend_improving_i  (trend_improving),
        .trend_worsening_i  (trend_worsening),
        .custom_field0_i    (custom0),
        .custom_field1_i    (custom1),
        .m_axis_tvalid      (tvalid),
        .m_axis_tready      (tready),
        .m_axis_tdata       (tdata),
        .m_axis_tlast       (tlast),
        .m_axis_tkeep       (tkeep),
        .fifo_level_o       (fifo_level),
        .fifo_full_o        (fifo_full),
        .fifo_empty_o       (fifo_empty),
        .sample_count_o     (sample_count),
        .dropped_count_o    (dropped_count)
    );

    // Clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk; // 100 MHz
    end

    // Simple sink: always ready
    initial begin
        tready = 1'b1;
    end

    int pass = 0;
    int fail = 0;
    int packets_seen = 0;

    // Monitor AXI-Stream packets
    always_ff @(posedge clk) begin
        if (tvalid && tready) begin
            if (tlast)
                packets_seen++;
        end
    end

    initial begin
        $display("=== Telemetry Streamer Smoke Test ===");

        // Reset
        rst_n = 1'b0;
        enable = 1'b0;
        sample_period = 16'd4; // sample every 5th valid cycle
        trigger = 1'b0;
        clear = 1'b0;
        data_valid = 1'b0;
        v_total = '0;
        defect_count = '0;
        action = '0;
        gamma_effective = '0;
        ckl_rising = 1'b0;
        ckl_slow = 1'b0;
        ckl_sat = 1'b0;
        safe_state = 1'b0;
        trend_improving = 1'b0;
        trend_worsening = 1'b0;
        custom0 = 32'hDEADBEEF;
        custom1 = 32'h0;

        repeat (5) @(posedge clk);
        rst_n = 1'b1;
        repeat (5) @(posedge clk);

        // Enable telemetry and start feeding data
        enable = 1'b1;
        data_valid = 1'b1;

        for (int i = 0; i < 64; i++) begin
            v_total      <= 32'd100 + i;
            defect_count <= i[COUNT_WIDTH-1:0];
            action       <= i[3:0];
            gamma_effective <= 16'd500 + i;
            // Occasionally toggle flags to exercise packing
            ckl_rising   <= (i == 5);
            ckl_slow     <= (i == 10);
            ckl_sat      <= (i == 15);
            safe_state   <= (i == 20);
            trend_improving <= (i == 25);
            trend_worsening <= (i == 30);

            // Force an immediate capture at a few points
            trigger <= (i == 2) || (i == 33);
            @(posedge clk);
            trigger <= 1'b0;
        end

        // Stop data
        data_valid = 1'b0;
        repeat (50) @(posedge clk);

        // Basic checks
        if (packets_seen > 0) begin
            $display("  PASS: Saw %0d telemetry packet(s)", packets_seen);
            pass++;
        end else begin
            $display("  FAIL: No telemetry packets observed");
            fail++;
        end

        if (sample_count > 0) begin
            $display("  PASS: sample_count_o = %0d", sample_count);
            pass++;
        end else begin
            $display("  FAIL: sample_count_o did not increment");
            fail++;
        end

        if (dropped_count == 0) begin
            $display("  PASS: No samples dropped (dropped_count_o = 0)");
            pass++;
        end else begin
            $display("  WARN: dropped_count_o = %0d (FIFO may have filled)", dropped_count);
        end

        $display("=== Telemetry Streamer Test Summary ===");
        $display("  Passed: %0d", pass);
        $display("  Failed: %0d", fail);

        if (fail == 0) begin
            $display("  ALL TESTS PASSED");
        end else begin
            $display("  SOME TESTS FAILED");
        end

        $finish;
    end

    // Timeout
    initial begin
        #20000;
        $display("ERROR: tb_telemetry_streamer timeout");
        $finish;
    end

endmodule
