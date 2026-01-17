`timescale 1ns/1ps

module tb_tdaqec_top;

    localparam int N_STAB       = 4;
    localparam int WEIGHT_WIDTH = 16;
    localparam int ACC_WIDTH    = 32;
    localparam int GAMMA_WIDTH  = 16;
    localparam int COUNT_WIDTH  = 8;
    localparam int ADDR_WIDTH   = 8;
    localparam int DATA_WIDTH   = 32;

    logic clk;
    logic rst_n;

    // Config bus signals
    logic                     cfg_req_i;
    logic                     cfg_we_i;
    logic [ADDR_WIDTH-1:0]   cfg_addr_i;
    logic [DATA_WIDTH-1:0]   cfg_wdata_i;
    logic [DATA_WIDTH-1:0]   cfg_rdata_o;
    logic                     cfg_ready_o;

    // Syndrome interface
    logic                     syndrome_valid_i;
    logic [N_STAB*2-1:0]     syndrome_vec_i;

    // Outputs
    logic                     gamma_valid_o;
    logic [ACC_WIDTH-1:0]    v_total_o;
    logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_vec_o;

    // Control
    logic                     kill_i;

    // Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100 MHz
    end

    // DUT
    tdaqec_top #(
        .N_STAB       (N_STAB),
        .WEIGHT_WIDTH (WEIGHT_WIDTH),
        .ACC_WIDTH    (ACC_WIDTH),
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .COUNT_WIDTH  (COUNT_WIDTH),
        .ADDR_WIDTH   (ADDR_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH)
    ) dut (
        .clk              (clk),
        .rst_n            (rst_n),
        .kill_i           (kill_i),
        .cfg_req_i        (cfg_req_i),
        .cfg_we_i         (cfg_we_i),
        .cfg_addr_i       (cfg_addr_i),
        .cfg_wdata_i      (cfg_wdata_i),
        .cfg_rdata_o      (cfg_rdata_o),
        .cfg_ready_o      (cfg_ready_o),
        .syndrome_valid_i (syndrome_valid_i),
        .syndrome_vec_i   (syndrome_vec_i),
        .gamma_valid_o    (gamma_valid_o),
        .v_total_o        (v_total_o),
        .gamma_cool_vec_o (gamma_cool_vec_o)
    );

    // Simple config bus write task (single-cycle request)
    task automatic cfg_write(input [ADDR_WIDTH-1:0] addr, input [DATA_WIDTH-1:0] data);
        begin
            @(posedge clk);
            cfg_req_i   <= 1'b1;
            cfg_we_i    <= 1'b1;
            cfg_addr_i  <= addr;
            cfg_wdata_i <= data;
            @(posedge clk);
            cfg_req_i   <= 1'b0;
            cfg_we_i    <= 1'b0;
        end
    endtask

    // Simple config bus read task
    task automatic cfg_read(input [ADDR_WIDTH-1:0] addr, output [DATA_WIDTH-1:0] data);
        begin
            @(posedge clk);
            cfg_req_i   <= 1'b1;
            cfg_we_i    <= 1'b0;
            cfg_addr_i  <= addr;
            @(posedge clk);
            cfg_req_i   <= 1'b0;
            data        <= cfg_rdata_o;
        end
    endtask

    // Stimulus
    initial begin
        rst_n           = 0;
        kill_i          = 0;
        cfg_req_i       = 0;
        cfg_we_i        = 0;
        cfg_addr_i      = '0;
        cfg_wdata_i     = '0;
        syndrome_valid_i = 0;
        syndrome_vec_i   = '0;

        #50;
        rst_n = 1;

        // Configure gamma_phys and margin
        cfg_write(8'd0, 32'd100);    // gamma_phys = 100
        cfg_write(8'd1, 32'h2000);   // margin = 0.25 in Q1.15

        // Configure uniform weights = 1 for N_STAB
        for (int j = 0; j < N_STAB; j++) begin
            cfg_write(8'd16 + j[7:0], 32'd1);
        end

        // Optional: read back one weight
        logic [DATA_WIDTH-1:0] rdata;
        cfg_read(8'd16, rdata);

        // Apply a few syndrome patterns
        repeat (5) begin
            @(posedge clk);
            syndrome_valid_i <= 1'b1;
            // Example: defects on some stabilizers
            syndrome_vec_i <= {
                2'b01, // stab 3 defect
                2'b00, // stab 2 clean
                2'b01, // stab 1 defect
                2'b00  // stab 0 clean
            };
        end

        @(posedge clk);
        syndrome_valid_i <= 1'b0;

        // Run for a while
        repeat (20) @(posedge clk);

        // Assert kill to test safety interlock
        @(posedge clk);
        kill_i <= 1'b1;
        repeat (5) @(posedge clk);
        kill_i <= 1'b0;

        repeat (10) @(posedge clk);

        $display("[TOP] v_total_o = %0d", v_total_o);
        for (int j = 0; j < N_STAB; j++) begin
            $display("[TOP] gamma_cool[%0d] = %0d", j,
                     gamma_cool_vec_o[j*GAMMA_WIDTH +: GAMMA_WIDTH]);
        end

        $finish;
    end

endmodule
