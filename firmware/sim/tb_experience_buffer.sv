`timescale 1ns/1ps

// Testbench for experience_buffer module
// Tests:
//   1. Basic write and read operations
//   2. Buffer wrap-around behavior
//   3. Fill level tracking
//   4. Random access reading

module tb_experience_buffer;

    // Parameters
    localparam int STATE_WIDTH   = 64;
    localparam int ACTION_WIDTH  = 4;
    localparam int REWARD_WIDTH  = 16;
    localparam int BUFFER_DEPTH  = 16;  // Small for testing
    localparam int ADDR_WIDTH    = 4;

    // Clock and reset
    logic clk;
    logic rst_n;

    // Write interface
    logic                     wr_valid;
    logic [STATE_WIDTH-1:0]   wr_state;
    logic [ACTION_WIDTH-1:0]  wr_action;
    logic signed [REWARD_WIDTH-1:0] wr_reward;
    logic [STATE_WIDTH-1:0]   wr_next_state;
    logic                     wr_done;
    logic                     wr_ready;

    // Read interface
    logic                     rd_req;
    logic [ADDR_WIDTH-1:0]    rd_addr;
    logic                     rd_valid;
    logic [STATE_WIDTH-1:0]   rd_state;
    logic [ACTION_WIDTH-1:0]  rd_action;
    logic signed [REWARD_WIDTH-1:0] rd_reward;
    logic [STATE_WIDTH-1:0]   rd_next_state;
    logic                     rd_done;

    // Status
    logic [ADDR_WIDTH:0]      fill_level;
    logic                     full;
    logic                     empty;
    logic [ADDR_WIDTH-1:0]    write_ptr;

    // DUT instantiation
    experience_buffer #(
        .STATE_WIDTH  (STATE_WIDTH),
        .ACTION_WIDTH (ACTION_WIDTH),
        .REWARD_WIDTH (REWARD_WIDTH),
        .BUFFER_DEPTH (BUFFER_DEPTH),
        .ADDR_WIDTH   (ADDR_WIDTH)
    ) dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .wr_valid_i     (wr_valid),
        .wr_state_i     (wr_state),
        .wr_action_i    (wr_action),
        .wr_reward_i    (wr_reward),
        .wr_next_state_i(wr_next_state),
        .wr_done_i      (wr_done),
        .wr_ready_o     (wr_ready),
        .rd_req_i       (rd_req),
        .rd_addr_i      (rd_addr),
        .rd_valid_o     (rd_valid),
        .rd_state_o     (rd_state),
        .rd_action_o    (rd_action),
        .rd_reward_o    (rd_reward),
        .rd_next_state_o(rd_next_state),
        .rd_done_o      (rd_done),
        .fill_level_o   (fill_level),
        .full_o         (full),
        .empty_o        (empty),
        .write_ptr_o    (write_ptr),
        .dma_rd_req_i   (1'b0),
        .dma_rd_addr_i  ('0),
        .dma_rd_valid_o (),
        .dma_rd_data_o  ()
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // 100 MHz
    end

    // Test stimulus
    int test_pass = 0;
    int test_fail = 0;

    task automatic write_experience(
        input [STATE_WIDTH-1:0] state,
        input [ACTION_WIDTH-1:0] action,
        input signed [REWARD_WIDTH-1:0] reward,
        input [STATE_WIDTH-1:0] next_state,
        input done
    );
        @(posedge clk);
        wr_valid <= 1;
        wr_state <= state;
        wr_action <= action;
        wr_reward <= reward;
        wr_next_state <= next_state;
        wr_done <= done;
        @(posedge clk);
        wr_valid <= 0;
    endtask

    task automatic read_experience(input [ADDR_WIDTH-1:0] addr);
        @(posedge clk);
        rd_req <= 1;
        rd_addr <= addr;
        @(posedge clk);
        rd_req <= 0;
        @(posedge clk);  // Wait for result
    endtask

    initial begin
        $display("=== Experience Buffer Testbench ===");
        
        // Initialize
        rst_n = 0;
        wr_valid = 0;
        wr_state = 0;
        wr_action = 0;
        wr_reward = 0;
        wr_next_state = 0;
        wr_done = 0;
        rd_req = 0;
        rd_addr = 0;

        // Reset
        repeat(5) @(posedge clk);
        rst_n = 1;
        repeat(2) @(posedge clk);

        // Test 1: Check empty status
        $display("Test 1: Initial state");
        if (empty && !full && fill_level == 0) begin
            $display("  PASS: Buffer is empty after reset");
            test_pass++;
        end else begin
            $display("  FAIL: Buffer not empty (fill=%0d, empty=%b, full=%b)", 
                     fill_level, empty, full);
            test_fail++;
        end

        // Test 2: Write some experiences
        $display("Test 2: Write 8 experiences");
        for (int i = 0; i < 8; i++) begin
            write_experience(
                .state(64'h1000_0000 + i),
                .action(i[3:0]),
                .reward(16'sd100 + i),
                .next_state(64'h2000_0000 + i),
                .done(i == 7)
            );
        end
        repeat(2) @(posedge clk);
        
        if (fill_level == 8) begin
            $display("  PASS: Fill level is 8");
            test_pass++;
        end else begin
            $display("  FAIL: Fill level is %0d (expected 8)", fill_level);
            test_fail++;
        end

        // Test 3: Read back and verify
        $display("Test 3: Read back experience at addr 3");
        read_experience(3);
        
        if (rd_valid && rd_state == 64'h1000_0003 && rd_action == 3) begin
            $display("  PASS: Read data matches written data");
            test_pass++;
        end else begin
            $display("  FAIL: Read mismatch (state=%h, action=%d, valid=%b)", 
                     rd_state, rd_action, rd_valid);
            test_fail++;
        end

        // Test 4: Fill buffer completely
        $display("Test 4: Fill buffer to capacity");
        for (int i = 8; i < BUFFER_DEPTH; i++) begin
            write_experience(
                .state(64'h3000_0000 + i),
                .action(i[3:0]),
                .reward(-16'sd50),
                .next_state(64'h4000_0000 + i),
                .done(0)
            );
        end
        repeat(2) @(posedge clk);
        
        if (full && fill_level == BUFFER_DEPTH) begin
            $display("  PASS: Buffer is full");
            test_pass++;
        end else begin
            $display("  FAIL: Buffer not full (fill=%0d, full=%b)", fill_level, full);
            test_fail++;
        end

        // Test 5: Write more (wrap around)
        $display("Test 5: Wrap-around write");
        write_experience(
            .state(64'hDEAD_BEEF_CAFE_BABE),
            .action(4'hF),
            .reward(16'sd1000),
            .next_state(64'hFEED_FACE_1234_5678),
            .done(1)
        );
        repeat(2) @(posedge clk);
        
        // Read from address 0 (should have new data)
        read_experience(0);
        
        if (rd_valid && rd_state == 64'hDEAD_BEEF_CAFE_BABE) begin
            $display("  PASS: Wrap-around overwrote oldest entry");
            test_pass++;
        end else begin
            $display("  FAIL: Wrap-around data mismatch (state=%h)", rd_state);
            test_fail++;
        end

        // Summary
        repeat(5) @(posedge clk);
        $display("");
        $display("=== Test Summary ===");
        $display("  Passed: %0d", test_pass);
        $display("  Failed: %0d", test_fail);
        
        if (test_fail == 0) begin
            $display("  ALL TESTS PASSED!");
        end else begin
            $display("  SOME TESTS FAILED!");
        end

        $finish;
    end

    // Timeout
    initial begin
        #10000;
        $display("ERROR: Testbench timeout!");
        $finish;
    end

endmodule
