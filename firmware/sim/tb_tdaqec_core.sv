`timescale 1ns/1ps

module tb_tdaqec_core;

    localparam int N_STAB       = 4;
    localparam int WEIGHT_WIDTH = 16;
    localparam int ACC_WIDTH    = 32;
    localparam int GAMMA_WIDTH  = 16;
    localparam int HISTORY_LEN  = 4;
    localparam int FEAT_WIDTH   = 16;

    logic clk;
    logic rst_n;

    logic syndrome_valid_i;
    logic [N_STAB*2-1:0] syndrome_vec_i;
    logic [N_STAB*WEIGHT_WIDTH-1:0] weight_vec_i;

    logic [GAMMA_WIDTH-1:0] gamma_phys_i;
    logic [15:0]            margin_q1_15_i;

    // RL weights (default values matching config_regs defaults)
    logic signed [7:0]  rl_h0_wv_i, rl_h0_wc_i, rl_h1_wv_i, rl_h1_wc_i;
    logic signed [7:0]  rl_h2_wv_i, rl_h2_wc_i, rl_h3_wv_i, rl_h3_wc_i;
    logic signed [15:0] rl_h0_b_i, rl_h1_b_i, rl_h2_b_i, rl_h3_b_i;
    logic signed [7:0]  rl_o0_wh0_i, rl_o0_wh1_i, rl_o0_wh2_i, rl_o0_wh3_i;
    logic signed [7:0]  rl_o1_wh0_i, rl_o1_wh1_i, rl_o1_wh2_i, rl_o1_wh3_i;
    logic signed [7:0]  rl_o2_wh0_i, rl_o2_wh1_i, rl_o2_wh2_i, rl_o2_wh3_i;
    logic signed [7:0]  rl_o3_wh0_i, rl_o3_wh1_i, rl_o3_wh2_i, rl_o3_wh3_i;
    logic signed [15:0] rl_o0_b_i, rl_o1_b_i, rl_o2_b_i, rl_o3_b_i;

    logic [7:0] defect_count_o;
    logic [1:0] rl_action_o;

    // State encoder outputs
    logic signed [FEAT_WIDTH-1:0]      v_delta_o;
    logic [FEAT_WIDTH-1:0]             v_mean_o;
    logic [HISTORY_LEN*FEAT_WIDTH-1:0] v_history_o;
    logic [HISTORY_LEN*2-1:0]          action_history_o;

    logic gamma_valid_o;
    logic [ACC_WIDTH-1:0] v_total_o;
    logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_vec_o;

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100 MHz
    end

    // DUT
    tdaqec_core #(
        .N_STAB       (N_STAB),
        .WEIGHT_WIDTH (WEIGHT_WIDTH),
        .ACC_WIDTH    (ACC_WIDTH),
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .HISTORY_LEN  (HISTORY_LEN),
        .FEAT_WIDTH   (FEAT_WIDTH)
    ) dut (
        .clk              (clk),
        .rst_n            (rst_n),
        .syndrome_valid_i (syndrome_valid_i),
        .syndrome_vec_i   (syndrome_vec_i),
        .weight_vec_i     (weight_vec_i),
        .gamma_phys_i     (gamma_phys_i),
        .margin_q1_15_i   (margin_q1_15_i),
        // RL weights
        .rl_h0_wv_i (rl_h0_wv_i), .rl_h0_wc_i (rl_h0_wc_i), .rl_h0_b_i (rl_h0_b_i),
        .rl_h1_wv_i (rl_h1_wv_i), .rl_h1_wc_i (rl_h1_wc_i), .rl_h1_b_i (rl_h1_b_i),
        .rl_h2_wv_i (rl_h2_wv_i), .rl_h2_wc_i (rl_h2_wc_i), .rl_h2_b_i (rl_h2_b_i),
        .rl_h3_wv_i (rl_h3_wv_i), .rl_h3_wc_i (rl_h3_wc_i), .rl_h3_b_i (rl_h3_b_i),
        .rl_o0_wh0_i (rl_o0_wh0_i), .rl_o0_wh1_i (rl_o0_wh1_i), .rl_o0_wh2_i (rl_o0_wh2_i), .rl_o0_wh3_i (rl_o0_wh3_i), .rl_o0_b_i (rl_o0_b_i),
        .rl_o1_wh0_i (rl_o1_wh0_i), .rl_o1_wh1_i (rl_o1_wh1_i), .rl_o1_wh2_i (rl_o1_wh2_i), .rl_o1_wh3_i (rl_o1_wh3_i), .rl_o1_b_i (rl_o1_b_i),
        .rl_o2_wh0_i (rl_o2_wh0_i), .rl_o2_wh1_i (rl_o2_wh1_i), .rl_o2_wh2_i (rl_o2_wh2_i), .rl_o2_wh3_i (rl_o2_wh3_i), .rl_o2_b_i (rl_o2_b_i),
        .rl_o3_wh0_i (rl_o3_wh0_i), .rl_o3_wh1_i (rl_o3_wh1_i), .rl_o3_wh2_i (rl_o3_wh2_i), .rl_o3_wh3_i (rl_o3_wh3_i), .rl_o3_b_i (rl_o3_b_i),
        .gamma_valid_o    (gamma_valid_o),
        .v_total_o        (v_total_o),
        .gamma_cool_vec_o (gamma_cool_vec_o),
        .defect_count_o   (defect_count_o),
        .rl_action_o      (rl_action_o),
        // State encoder outputs
        .v_delta_o        (v_delta_o),
        .v_mean_o         (v_mean_o),
        .v_history_o      (v_history_o),
        .action_history_o (action_history_o)
    );

    // Stimulus
    initial begin
        rst_n           = 0;
        syndrome_valid_i = 0;
        syndrome_vec_i   = '0;
        weight_vec_i     = '0;
        gamma_phys_i     = 16'd100;   // Arbitrary units
        margin_q1_15_i   = 16'h2000;  // 0.25 in Q1.15

        // RL weights: defaults matching config_regs
        rl_h0_wv_i = 8'sd4;  rl_h0_wc_i = 8'sd8;  rl_h0_b_i = -16'sd200;
        rl_h1_wv_i = 8'sd1;  rl_h1_wc_i = 8'sd12; rl_h1_b_i = -16'sd50;
        rl_h2_wv_i = 8'sd10; rl_h2_wc_i = 8'sd2;  rl_h2_b_i = -16'sd400;
        rl_h3_wv_i = 8'sd6;  rl_h3_wc_i = 8'sd1;  rl_h3_b_i = -16'sd150;
        rl_o0_wh0_i = 8'sd2; rl_o0_wh1_i = 8'sd0; rl_o0_wh2_i = 8'sd0; rl_o0_wh3_i = 8'sd0; rl_o0_b_i = 16'sd0;
        rl_o1_wh0_i = 8'sd1; rl_o1_wh1_i = 8'sd2; rl_o1_wh2_i = 8'sd0; rl_o1_wh3_i = 8'sd0; rl_o1_b_i = 16'sd10;
        rl_o2_wh0_i = 8'sd0; rl_o2_wh1_i = 8'sd1; rl_o2_wh2_i = 8'sd2; rl_o2_wh3_i = 8'sd1; rl_o2_b_i = 16'sd20;
        rl_o3_wh0_i = 8'sd0; rl_o3_wh1_i = 8'sd0; rl_o3_wh2_i = 8'sd3; rl_o3_wh3_i = 8'sd4; rl_o3_b_i = 16'sd30;

        // Initialize uniform weights = 1
        for (int j = 0; j < N_STAB; j++) begin
            weight_vec_i[j*WEIGHT_WIDTH +: WEIGHT_WIDTH] = 16'd1;
        end

        #50;
        rst_n = 1;

        // Apply a few test vectors
        repeat (5) begin
            @(posedge clk);
            syndrome_valid_i = 1'b1;
            // Example: alternate defects on stabilizers
            syndrome_vec_i = {
                2'b01, // stab 3 defect
                2'b00, // stab 2 clean
                2'b01, // stab 1 defect
                2'b00  // stab 0 clean
            };
        end

        @(posedge clk);
        syndrome_valid_i = 1'b0;

        // Run for a while
        repeat (20) @(posedge clk);

        $display("v_total_o = %0d", v_total_o);
        $display("defect_count = %0d", defect_count_o);
        $display("rl_action = %0d", rl_action_o);
        $display("v_delta = %0d", v_delta_o);
        $display("v_mean = %0d", v_mean_o);
        $display("action_history = 0x%h", action_history_o);
        for (int j = 0; j < N_STAB; j++) begin
            $display("gamma_cool[%0d] = %0d", j,
                     gamma_cool_vec_o[j*GAMMA_WIDTH +: GAMMA_WIDTH]);
        end

        $finish;
    end

endmodule
