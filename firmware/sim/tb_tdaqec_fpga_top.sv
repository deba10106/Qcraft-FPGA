`timescale 1ns/1ps

module tb_tdaqec_fpga_top;

    localparam int N_STAB       = 4;
    localparam int WEIGHT_WIDTH = 16;
    localparam int ACC_WIDTH    = 32;
    localparam int GAMMA_WIDTH  = 16;
    localparam int COUNT_WIDTH  = 8;
    localparam int IQ_WIDTH     = 12;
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

    // I/Q interface
    logic                     iq_valid_i;
    logic [N_STAB*2*IQ_WIDTH-1:0] iq_vec_i;

    // Control
    logic                     kill_i;

    // Outputs
    logic                     gamma_valid_o;
    logic [ACC_WIDTH-1:0]    v_total_o;
    logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_vec_o;

    // Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100 MHz
    end

    // DUT
    tdaqec_fpga_top #(
        .N_STAB       (N_STAB),
        .WEIGHT_WIDTH (WEIGHT_WIDTH),
        .ACC_WIDTH    (ACC_WIDTH),
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .COUNT_WIDTH  (COUNT_WIDTH),
        .IQ_WIDTH     (IQ_WIDTH),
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
        .iq_valid_i       (iq_valid_i),
        .iq_vec_i         (iq_vec_i),
        .gamma_valid_o    (gamma_valid_o),
        .v_total_o        (v_total_o),
        .gamma_cool_vec_o (gamma_cool_vec_o)
    );

    // Simple config bus write task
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

    // Stimulus
    initial begin
        rst_n       = 0;
        kill_i      = 0;
        cfg_req_i   = 0;
        cfg_we_i    = 0;
        cfg_addr_i  = '0;
        cfg_wdata_i = '0;
        iq_valid_i  = 0;
        iq_vec_i    = '0;

        #50;
        rst_n = 1;

        // Configure gamma_phys and margin
        cfg_write(8'd0, 32'd100);    // gamma_phys = 100
        cfg_write(8'd1, 32'h2000);   // margin = 0.25 in Q1.15

        // Configure uniform weights = 1 for N_STAB
        for (int j = 0; j < N_STAB; j++) begin
            cfg_write(8'd16 + j[7:0], 32'd1);
        end

        // Drive a few I/Q patterns
        repeat (5) begin
            @(posedge clk);
            iq_valid_i <= 1'b1;
            // For simplicity, alternate small and large magnitudes across stabilizers
            // Each stabilizer j has {I_j, Q_j}; we use signed values.
            // Here we set:
            //   stab 0: low mag  (no defect)
            //   stab 1: high mag (defect)
            //   stab 2: low mag  (no defect)
            //   stab 3: high mag (defect)
            iq_vec_i <= {
                // stab 3: I=+16, Q=+16
                $signed(12'sd16), $signed(12'sd16),
                // stab 2: I=+1,  Q=+1
                $signed(12'sd1),  $signed(12'sd1),
                // stab 1: I=+16, Q=+16
                $signed(12'sd16), $signed(12'sd16),
                // stab 0: I=+1,  Q=+1
                $signed(12'sd1),  $signed(12'sd1)
            };
        end

        @(posedge clk);
        iq_valid_i <= 1'b0;

        // Let pipeline flush
        repeat (40) @(posedge clk);

        $display("[FPGA_TOP] v_total_o = %0d", v_total_o);
        for (int j = 0; j < N_STAB; j++) begin
            $display("[FPGA_TOP] gamma_cool[%0d] = %0d", j,
                     gamma_cool_vec_o[j*GAMMA_WIDTH +: GAMMA_WIDTH]);
        end

        $finish;
    end

endmodule
