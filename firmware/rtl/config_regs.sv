`timescale 1ns/1ps

module config_regs #(
    parameter int N_STAB       = 48,
    parameter int WEIGHT_WIDTH = 16,
    parameter int GAMMA_WIDTH  = 16,
    parameter int ACC_WIDTH    = 32,
    parameter int COUNT_WIDTH  = 8,
    parameter int ADDR_WIDTH   = 8,
    parameter int DATA_WIDTH   = 32,
    parameter int POWER_WIDTH  = 32,
    // Firmware version (major.minor.patch encoded as hex)
    parameter logic [31:0] FW_VERSION = 32'h01_02_00  // v1.2.0
) (
    input  logic                     clk,
    input  logic                     rst_n,

    input  logic                     cfg_req_i,
    input  logic                     cfg_we_i,
    input  logic [ADDR_WIDTH-1:0]    cfg_addr_i,
    input  logic [DATA_WIDTH-1:0]    cfg_wdata_i,
    output logic [DATA_WIDTH-1:0]    cfg_rdata_o,
    output logic                     cfg_ready_o,

    output logic [GAMMA_WIDTH-1:0]   gamma_phys_o,
    output logic [15:0]              margin_q1_15_o,
    output logic [N_STAB*WEIGHT_WIDTH-1:0] weight_vec_o,

    // RL weight outputs (32 parameters)
    output logic signed [7:0]  rl_h0_wv_o, rl_h0_wc_o,
    output logic signed [7:0]  rl_h1_wv_o, rl_h1_wc_o,
    output logic signed [7:0]  rl_h2_wv_o, rl_h2_wc_o,
    output logic signed [7:0]  rl_h3_wv_o, rl_h3_wc_o,
    output logic signed [15:0] rl_h0_b_o, rl_h1_b_o, rl_h2_b_o, rl_h3_b_o,
    output logic signed [7:0]  rl_o0_wh0_o, rl_o0_wh1_o, rl_o0_wh2_o, rl_o0_wh3_o,
    output logic signed [7:0]  rl_o1_wh0_o, rl_o1_wh1_o, rl_o1_wh2_o, rl_o1_wh3_o,
    output logic signed [7:0]  rl_o2_wh0_o, rl_o2_wh1_o, rl_o2_wh2_o, rl_o2_wh3_o,
    output logic signed [7:0]  rl_o3_wh0_o, rl_o3_wh1_o, rl_o3_wh2_o, rl_o3_wh3_o,
    output logic signed [15:0] rl_o0_b_o, rl_o1_b_o, rl_o2_b_o, rl_o3_b_o,

    // CKL threshold outputs
    output logic [ACC_WIDTH-1:0] ckl_min_decay_o,
    output logic [ACC_WIDTH-1:0] ckl_v_min_o,
    output logic [ACC_WIDTH-1:0] ckl_v_max_o,

    // Control outputs
    output logic                     rl_enable_o,
    output logic [15:0]              watchdog_timeout_o,

    // Status inputs (read-only via config bus)
    input  logic [ACC_WIDTH-1:0]     status_v_total_i,
    input  logic [COUNT_WIDTH-1:0]   status_defect_count_i,
    input  logic                     status_violation_rising_i,
    input  logic                     status_violation_slow_i,
    input  logic                     status_violation_sat_i,
    input  logic [1:0]               status_action_i,

    // Extended status inputs
    input  logic                     status_safe_state_i,
    input  logic                     status_watchdog_expired_i,
    input  logic                     status_power_exceeded_i,
    input  logic                     status_trend_improving_i,
    input  logic                     status_trend_worsening_i,
    input  logic [POWER_WIDTH-1:0]   status_total_power_i,

    // Interrupt output
    output logic                     irq_o
);

    // Address map
    localparam int ADDR_VERSION         = 8'd0;   // Read-only: firmware version
    localparam int ADDR_GAMMA           = 8'd1;
    localparam int ADDR_MARGIN          = 8'd2;
    localparam int ADDR_IRQ_STATUS      = 8'd3;   // Read: IRQ status, Write: clear bits
    localparam int ADDR_IRQ_ENABLE      = 8'd4;   // Read/Write: IRQ enable mask
    localparam int ADDR_CONTROL         = 8'd5;   // Control register
    localparam int ADDR_WEIGHT0         = 8'd16;
    localparam int ADDR_STATUS_VTOTAL   = 8'd64;
    localparam int ADDR_STATUS_DEFCOUNT = 8'd65;
    localparam int ADDR_STATUS_FLAGS    = 8'd66;
    localparam int ADDR_STATUS_ACTION   = 8'd67;
    localparam int ADDR_STATUS_EXT      = 8'd68;  // Extended status
    localparam int ADDR_STATUS_POWER    = 8'd69;  // Total power

    // RL weight addresses (80-111)
    localparam int ADDR_RL_H0_WV = 8'd80;
    localparam int ADDR_RL_H0_WC = 8'd81;
    localparam int ADDR_RL_H0_B  = 8'd82;
    localparam int ADDR_RL_H1_WV = 8'd83;
    localparam int ADDR_RL_H1_WC = 8'd84;
    localparam int ADDR_RL_H1_B  = 8'd85;
    localparam int ADDR_RL_H2_WV = 8'd86;
    localparam int ADDR_RL_H2_WC = 8'd87;
    localparam int ADDR_RL_H2_B  = 8'd88;
    localparam int ADDR_RL_H3_WV = 8'd89;
    localparam int ADDR_RL_H3_WC = 8'd90;
    localparam int ADDR_RL_H3_B  = 8'd91;
    localparam int ADDR_RL_O0_WH0 = 8'd92;
    localparam int ADDR_RL_O0_WH1 = 8'd93;
    localparam int ADDR_RL_O0_WH2 = 8'd94;
    localparam int ADDR_RL_O0_WH3 = 8'd95;
    localparam int ADDR_RL_O0_B   = 8'd96;
    localparam int ADDR_RL_O1_WH0 = 8'd97;
    localparam int ADDR_RL_O1_WH1 = 8'd98;
    localparam int ADDR_RL_O1_WH2 = 8'd99;
    localparam int ADDR_RL_O1_WH3 = 8'd100;
    localparam int ADDR_RL_O1_B   = 8'd101;
    localparam int ADDR_RL_O2_WH0 = 8'd102;
    localparam int ADDR_RL_O2_WH1 = 8'd103;
    localparam int ADDR_RL_O2_WH2 = 8'd104;
    localparam int ADDR_RL_O2_WH3 = 8'd105;
    localparam int ADDR_RL_O2_B   = 8'd106;
    localparam int ADDR_RL_O3_WH0 = 8'd107;
    localparam int ADDR_RL_O3_WH1 = 8'd108;
    localparam int ADDR_RL_O3_WH2 = 8'd109;
    localparam int ADDR_RL_O3_WH3 = 8'd110;
    localparam int ADDR_RL_O3_B   = 8'd111;

    // CKL threshold addresses (120-122)
    localparam int ADDR_CKL_MIN_DECAY   = 8'd120;
    localparam int ADDR_CKL_V_MIN       = 8'd121;
    localparam int ADDR_CKL_V_MAX       = 8'd122;

    // Liouvillian calibration addresses (128-135)
    localparam int ADDR_CODE_DISTANCE   = 8'd128;  // Code distance d (3,5,7,9,11,13,15,17)
    localparam int ADDR_TARGET_P_LOGICAL= 8'd129;  // Target logical error rate (Q0.16)
    localparam int ADDR_RECALIBRATE     = 8'd130;  // Write 1 to trigger recalibration
    localparam int ADDR_CALIB_STATUS    = 8'd131;  // Calibration status (bit 0 = valid)
    localparam int ADDR_GAMMA_OPTIMAL   = 8'd132;  // Read: calibrated optimal γ
    localparam int ADDR_GAMMA_LRO       = 8'd133;  // Read: calibrated LRO rate
    localparam int ADDR_N_STABILIZERS   = 8'd134;  // Read: calculated stabilizer count
    localparam int ADDR_MARGIN_OPTIMAL  = 8'd135;  // Read: calibrated margin

    // Watchdog timeout address (Module 2 safety interlock)
    localparam int ADDR_WDT_TIMEOUT     = 8'd136;  // Read/Write: watchdog timeout cycles

    logic [GAMMA_WIDTH-1:0] gamma_phys_reg;
    logic [15:0]            margin_reg;
    logic [WEIGHT_WIDTH-1:0] weight_reg [N_STAB-1:0];

    // RL weight registers with default values matching original localparams
    logic signed [7:0]  rl_h0_wv_reg, rl_h0_wc_reg;
    logic signed [7:0]  rl_h1_wv_reg, rl_h1_wc_reg;
    logic signed [7:0]  rl_h2_wv_reg, rl_h2_wc_reg;
    logic signed [7:0]  rl_h3_wv_reg, rl_h3_wc_reg;
    logic signed [15:0] rl_h0_b_reg, rl_h1_b_reg, rl_h2_b_reg, rl_h3_b_reg;
    logic signed [7:0]  rl_o0_wh0_reg, rl_o0_wh1_reg, rl_o0_wh2_reg, rl_o0_wh3_reg;
    logic signed [7:0]  rl_o1_wh0_reg, rl_o1_wh1_reg, rl_o1_wh2_reg, rl_o1_wh3_reg;
    logic signed [7:0]  rl_o2_wh0_reg, rl_o2_wh1_reg, rl_o2_wh2_reg, rl_o2_wh3_reg;
    logic signed [7:0]  rl_o3_wh0_reg, rl_o3_wh1_reg, rl_o3_wh2_reg, rl_o3_wh3_reg;
    logic signed [15:0] rl_o0_b_reg, rl_o1_b_reg, rl_o2_b_reg, rl_o3_b_reg;

    // CKL threshold registers
    logic [ACC_WIDTH-1:0] ckl_min_decay_reg;
    logic [ACC_WIDTH-1:0] ckl_v_min_reg;
    logic [ACC_WIDTH-1:0] ckl_v_max_reg;

    // Watchdog timeout register (drives safety_interlock)
    logic [15:0] watchdog_timeout_reg;

    // Interrupt registers
    logic [7:0] irq_status_reg;   // Sticky IRQ status
    logic [7:0] irq_enable_reg;   // IRQ enable mask

    // IRQ bit definitions:
    // [0] = CKL violation rising
    // [1] = CKL violation slow decay
    // [2] = CKL violation saturation
    // [3] = Safe state entered
    // [4] = Watchdog expired
    // [5] = Power exceeded
    // [6] = Trend worsening
    // [7] = Reserved

    // Control register
    logic [7:0] control_reg;
    // [0] = Global enable
    // [1] = Clear all IRQs
    // [2] = RL enable (when 0, hardware may ignore RL actions)
    // [7:3] = Reserved

    // Loop/index variables for synthesis-friendly Verilog
    // Variables moved to block-local scope


    always_ff @(posedge clk or negedge rst_n) begin : ff_block
        integer jj, ii;
        if (!rst_n) begin
            gamma_phys_reg <= '0;
            margin_reg     <= '0;
            for (jj = 0; jj < N_STAB; jj = jj + 1) begin
                weight_reg[jj] <= '0;
            end
            // RL weights: reset to original hard-coded defaults
            rl_h0_wv_reg <= 8'sd4;  rl_h0_wc_reg <= 8'sd8;  rl_h0_b_reg <= -16'sd200;
            rl_h1_wv_reg <= 8'sd1;  rl_h1_wc_reg <= 8'sd12; rl_h1_b_reg <= -16'sd50;
            rl_h2_wv_reg <= 8'sd10; rl_h2_wc_reg <= 8'sd2;  rl_h2_b_reg <= -16'sd400;
            rl_h3_wv_reg <= 8'sd6;  rl_h3_wc_reg <= 8'sd1;  rl_h3_b_reg <= -16'sd150;
            rl_o0_wh0_reg <= 8'sd2; rl_o0_wh1_reg <= 8'sd0; rl_o0_wh2_reg <= 8'sd0; rl_o0_wh3_reg <= 8'sd0; rl_o0_b_reg <= 16'sd0;
            rl_o1_wh0_reg <= 8'sd1; rl_o1_wh1_reg <= 8'sd2; rl_o1_wh2_reg <= 8'sd0; rl_o1_wh3_reg <= 8'sd0; rl_o1_b_reg <= 16'sd10;
            rl_o2_wh0_reg <= 8'sd0; rl_o2_wh1_reg <= 8'sd1; rl_o2_wh2_reg <= 8'sd2; rl_o2_wh3_reg <= 8'sd1; rl_o2_b_reg <= 16'sd20;
            rl_o3_wh0_reg <= 8'sd0; rl_o3_wh1_reg <= 8'sd0; rl_o3_wh2_reg <= 8'sd3; rl_o3_wh3_reg <= 8'sd4; rl_o3_b_reg <= 16'sd30;
            // CKL thresholds: defaults matching original ckl_monitor localparams
            ckl_min_decay_reg <= 32'd1;    // MIN_DECAY_STEP
            ckl_v_min_reg     <= 32'd5;    // V_MIN_FOR_CHECK
            ckl_v_max_reg     <= 32'd1000; // MAX_V_ALLOWED
            // Watchdog timeout: default matches previous fixed timeout
            watchdog_timeout_reg <= 16'hFFFF;
            // IRQ and control registers
            irq_status_reg <= 8'h00;
            irq_enable_reg <= 8'h00;
            // Default: RL enabled (bit 2 = 1), other control bits 0
            control_reg    <= 8'h04;
            cfg_ready_o <= 1'b0;
        end else begin
            cfg_ready_o <= cfg_req_i;

            // Update sticky IRQ status bits from inputs
            if (status_violation_rising_i)  irq_status_reg[0] <= 1'b1;
            if (status_violation_slow_i)    irq_status_reg[1] <= 1'b1;
            if (status_violation_sat_i)     irq_status_reg[2] <= 1'b1;
            if (status_safe_state_i)        irq_status_reg[3] <= 1'b1;
            if (status_watchdog_expired_i)  irq_status_reg[4] <= 1'b1;
            if (status_power_exceeded_i)    irq_status_reg[5] <= 1'b1;
            if (status_trend_worsening_i)   irq_status_reg[6] <= 1'b1;

            // Clear all IRQs if control bit set
            if (control_reg[1]) begin
                irq_status_reg <= 8'h00;
                control_reg[1] <= 1'b0;  // Auto-clear the clear bit
            end

            if (cfg_req_i && cfg_we_i) begin
                if (cfg_addr_i == ADDR_GAMMA) begin
                    gamma_phys_reg <= cfg_wdata_i[GAMMA_WIDTH-1:0];
                end else if (cfg_addr_i == ADDR_MARGIN) begin
                    margin_reg <= cfg_wdata_i[15:0];
                end else if (cfg_addr_i >= ADDR_WEIGHT0) begin
                    ii = cfg_addr_i - ADDR_WEIGHT0;
                    if (ii >= 0 && ii < N_STAB) begin
                        weight_reg[ii] <= cfg_wdata_i[WEIGHT_WIDTH-1:0];
                    end
                end
                // RL hidden layer weights
                else if (cfg_addr_i == ADDR_RL_H0_WV) rl_h0_wv_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_H0_WC) rl_h0_wc_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_H0_B)  rl_h0_b_reg  <= cfg_wdata_i[15:0];
                else if (cfg_addr_i == ADDR_RL_H1_WV) rl_h1_wv_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_H1_WC) rl_h1_wc_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_H1_B)  rl_h1_b_reg  <= cfg_wdata_i[15:0];
                else if (cfg_addr_i == ADDR_RL_H2_WV) rl_h2_wv_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_H2_WC) rl_h2_wc_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_H2_B)  rl_h2_b_reg  <= cfg_wdata_i[15:0];
                else if (cfg_addr_i == ADDR_RL_H3_WV) rl_h3_wv_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_H3_WC) rl_h3_wc_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_H3_B)  rl_h3_b_reg  <= cfg_wdata_i[15:0];
                // RL output layer weights
                else if (cfg_addr_i == ADDR_RL_O0_WH0) rl_o0_wh0_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O0_WH1) rl_o0_wh1_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O0_WH2) rl_o0_wh2_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O0_WH3) rl_o0_wh3_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O0_B)   rl_o0_b_reg   <= cfg_wdata_i[15:0];
                else if (cfg_addr_i == ADDR_RL_O1_WH0) rl_o1_wh0_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O1_WH1) rl_o1_wh1_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O1_WH2) rl_o1_wh2_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O1_WH3) rl_o1_wh3_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O1_B)   rl_o1_b_reg   <= cfg_wdata_i[15:0];
                else if (cfg_addr_i == ADDR_RL_O2_WH0) rl_o2_wh0_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O2_WH1) rl_o2_wh1_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O2_WH2) rl_o2_wh2_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O2_WH3) rl_o2_wh3_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O2_B)   rl_o2_b_reg   <= cfg_wdata_i[15:0];
                else if (cfg_addr_i == ADDR_RL_O3_WH0) rl_o3_wh0_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O3_WH1) rl_o3_wh1_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O3_WH2) rl_o3_wh2_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O3_WH3) rl_o3_wh3_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_RL_O3_B)   rl_o3_b_reg   <= cfg_wdata_i[15:0];
                // CKL thresholds
                else if (cfg_addr_i == ADDR_CKL_MIN_DECAY) ckl_min_decay_reg <= cfg_wdata_i;
                else if (cfg_addr_i == ADDR_CKL_V_MIN)     ckl_v_min_reg     <= cfg_wdata_i;
                else if (cfg_addr_i == ADDR_CKL_V_MAX)     ckl_v_max_reg     <= cfg_wdata_i;
                // Watchdog timeout
                else if (cfg_addr_i == ADDR_WDT_TIMEOUT)   watchdog_timeout_reg <= cfg_wdata_i[15:0];
                // IRQ and control registers
                else if (cfg_addr_i == ADDR_IRQ_STATUS) begin
                    // Write-1-to-clear: clear bits that are written as 1
                    irq_status_reg <= irq_status_reg & ~cfg_wdata_i[7:0];
                end
                else if (cfg_addr_i == ADDR_IRQ_ENABLE) irq_enable_reg <= cfg_wdata_i[7:0];
                else if (cfg_addr_i == ADDR_CONTROL)    control_reg    <= cfg_wdata_i[7:0];
            end
        end
    end

    // IRQ output: OR of all enabled and active interrupts
    assign irq_o = |(irq_status_reg & irq_enable_reg);

    always_comb begin : read_block
        integer idx;
        cfg_rdata_o = '0;
        idx = 0;  // Initialize to avoid latch inference

        if (cfg_addr_i == ADDR_VERSION) begin
            cfg_rdata_o = FW_VERSION;
        end else if (cfg_addr_i == ADDR_GAMMA) begin
            cfg_rdata_o[GAMMA_WIDTH-1:0] = gamma_phys_reg;
        end else if (cfg_addr_i == ADDR_MARGIN) begin
            cfg_rdata_o[15:0] = margin_reg;
        end else if (cfg_addr_i == ADDR_IRQ_STATUS) begin
            cfg_rdata_o[7:0] = irq_status_reg;
        end else if (cfg_addr_i == ADDR_IRQ_ENABLE) begin
            cfg_rdata_o[7:0] = irq_enable_reg;
        end else if (cfg_addr_i == ADDR_CONTROL) begin
            cfg_rdata_o[7:0] = control_reg;
        end else if ((cfg_addr_i >= ADDR_WEIGHT0) && (cfg_addr_i < (ADDR_WEIGHT0 + N_STAB))) begin
            idx = cfg_addr_i - ADDR_WEIGHT0;
            if (idx >= 0 && idx < N_STAB) begin
                cfg_rdata_o[WEIGHT_WIDTH-1:0] = weight_reg[idx];
            end
        end else if (cfg_addr_i == ADDR_STATUS_VTOTAL) begin
            cfg_rdata_o[ACC_WIDTH-1:0] = status_v_total_i;
        end else if (cfg_addr_i == ADDR_STATUS_DEFCOUNT) begin
            cfg_rdata_o[COUNT_WIDTH-1:0] = status_defect_count_i;
        end else if (cfg_addr_i == ADDR_STATUS_FLAGS) begin
            cfg_rdata_o[0] = status_violation_rising_i;
            cfg_rdata_o[1] = status_violation_slow_i;
            cfg_rdata_o[2] = status_violation_sat_i;
        end else if (cfg_addr_i == ADDR_STATUS_ACTION) begin
            cfg_rdata_o[1:0] = status_action_i;
        // RL weights readback
        end else if (cfg_addr_i == ADDR_RL_H0_WV) cfg_rdata_o[7:0] = rl_h0_wv_reg;
        else if (cfg_addr_i == ADDR_RL_H0_WC) cfg_rdata_o[7:0] = rl_h0_wc_reg;
        else if (cfg_addr_i == ADDR_RL_H0_B)  cfg_rdata_o[15:0] = rl_h0_b_reg;
        else if (cfg_addr_i == ADDR_RL_H1_WV) cfg_rdata_o[7:0] = rl_h1_wv_reg;
        else if (cfg_addr_i == ADDR_RL_H1_WC) cfg_rdata_o[7:0] = rl_h1_wc_reg;
        else if (cfg_addr_i == ADDR_RL_H1_B)  cfg_rdata_o[15:0] = rl_h1_b_reg;
        else if (cfg_addr_i == ADDR_RL_H2_WV) cfg_rdata_o[7:0] = rl_h2_wv_reg;
        else if (cfg_addr_i == ADDR_RL_H2_WC) cfg_rdata_o[7:0] = rl_h2_wc_reg;
        else if (cfg_addr_i == ADDR_RL_H2_B)  cfg_rdata_o[15:0] = rl_h2_b_reg;
        else if (cfg_addr_i == ADDR_RL_H3_WV) cfg_rdata_o[7:0] = rl_h3_wv_reg;
        else if (cfg_addr_i == ADDR_RL_H3_WC) cfg_rdata_o[7:0] = rl_h3_wc_reg;
        else if (cfg_addr_i == ADDR_RL_H3_B)  cfg_rdata_o[15:0] = rl_h3_b_reg;
        else if (cfg_addr_i == ADDR_RL_O0_WH0) cfg_rdata_o[7:0] = rl_o0_wh0_reg;
        else if (cfg_addr_i == ADDR_RL_O0_WH1) cfg_rdata_o[7:0] = rl_o0_wh1_reg;
        else if (cfg_addr_i == ADDR_RL_O0_WH2) cfg_rdata_o[7:0] = rl_o0_wh2_reg;
        else if (cfg_addr_i == ADDR_RL_O0_WH3) cfg_rdata_o[7:0] = rl_o0_wh3_reg;
        else if (cfg_addr_i == ADDR_RL_O0_B)   cfg_rdata_o[15:0] = rl_o0_b_reg;
        else if (cfg_addr_i == ADDR_RL_O1_WH0) cfg_rdata_o[7:0] = rl_o1_wh0_reg;
        else if (cfg_addr_i == ADDR_RL_O1_WH1) cfg_rdata_o[7:0] = rl_o1_wh1_reg;
        else if (cfg_addr_i == ADDR_RL_O1_WH2) cfg_rdata_o[7:0] = rl_o1_wh2_reg;
        else if (cfg_addr_i == ADDR_RL_O1_WH3) cfg_rdata_o[7:0] = rl_o1_wh3_reg;
        else if (cfg_addr_i == ADDR_RL_O1_B)   cfg_rdata_o[15:0] = rl_o1_b_reg;
        else if (cfg_addr_i == ADDR_RL_O2_WH0) cfg_rdata_o[7:0] = rl_o2_wh0_reg;
        else if (cfg_addr_i == ADDR_RL_O2_WH1) cfg_rdata_o[7:0] = rl_o2_wh1_reg;
        else if (cfg_addr_i == ADDR_RL_O2_WH2) cfg_rdata_o[7:0] = rl_o2_wh2_reg;
        else if (cfg_addr_i == ADDR_RL_O2_WH3) cfg_rdata_o[7:0] = rl_o2_wh3_reg;
        else if (cfg_addr_i == ADDR_RL_O2_B)   cfg_rdata_o[15:0] = rl_o2_b_reg;
        else if (cfg_addr_i == ADDR_RL_O3_WH0) cfg_rdata_o[7:0] = rl_o3_wh0_reg;
        else if (cfg_addr_i == ADDR_RL_O3_WH1) cfg_rdata_o[7:0] = rl_o3_wh1_reg;
        else if (cfg_addr_i == ADDR_RL_O3_WH2) cfg_rdata_o[7:0] = rl_o3_wh2_reg;
        else if (cfg_addr_i == ADDR_RL_O3_WH3) cfg_rdata_o[7:0] = rl_o3_wh3_reg;
        else if (cfg_addr_i == ADDR_RL_O3_B)   cfg_rdata_o[15:0] = rl_o3_b_reg;
        // CKL thresholds readback
        else if (cfg_addr_i == ADDR_CKL_MIN_DECAY) cfg_rdata_o = ckl_min_decay_reg;
        else if (cfg_addr_i == ADDR_CKL_V_MIN)     cfg_rdata_o = ckl_v_min_reg;
        else if (cfg_addr_i == ADDR_CKL_V_MAX)     cfg_rdata_o = ckl_v_max_reg;
        else if (cfg_addr_i == ADDR_WDT_TIMEOUT)   cfg_rdata_o[15:0] = watchdog_timeout_reg;
    end

    always_comb begin : output_block
        integer jj;
        gamma_phys_o   = gamma_phys_reg;
        margin_q1_15_o = margin_reg;
        for (jj = 0; jj < N_STAB; jj = jj + 1) begin
            weight_vec_o[jj*WEIGHT_WIDTH +: WEIGHT_WIDTH] = weight_reg[jj];
        end
    end

    // RL weight outputs
    assign rl_h0_wv_o = rl_h0_wv_reg; assign rl_h0_wc_o = rl_h0_wc_reg; assign rl_h0_b_o = rl_h0_b_reg;
    assign rl_h1_wv_o = rl_h1_wv_reg; assign rl_h1_wc_o = rl_h1_wc_reg; assign rl_h1_b_o = rl_h1_b_reg;
    assign rl_h2_wv_o = rl_h2_wv_reg; assign rl_h2_wc_o = rl_h2_wc_reg; assign rl_h2_b_o = rl_h2_b_reg;
    assign rl_h3_wv_o = rl_h3_wv_reg; assign rl_h3_wc_o = rl_h3_wc_reg; assign rl_h3_b_o = rl_h3_b_reg;
    assign rl_o0_wh0_o = rl_o0_wh0_reg; assign rl_o0_wh1_o = rl_o0_wh1_reg;
    assign rl_o0_wh2_o = rl_o0_wh2_reg; assign rl_o0_wh3_o = rl_o0_wh3_reg; assign rl_o0_b_o = rl_o0_b_reg;
    assign rl_o1_wh0_o = rl_o1_wh0_reg; assign rl_o1_wh1_o = rl_o1_wh1_reg;
    assign rl_o1_wh2_o = rl_o1_wh2_reg; assign rl_o1_wh3_o = rl_o1_wh3_reg; assign rl_o1_b_o = rl_o1_b_reg;
    assign rl_o2_wh0_o = rl_o2_wh0_reg; assign rl_o2_wh1_o = rl_o2_wh1_reg;
    assign rl_o2_wh2_o = rl_o2_wh2_reg; assign rl_o2_wh3_o = rl_o2_wh3_reg; assign rl_o2_b_o = rl_o2_b_reg;
    assign rl_o3_wh0_o = rl_o3_wh0_reg; assign rl_o3_wh1_o = rl_o3_wh1_reg;
    assign rl_o3_wh2_o = rl_o3_wh2_reg; assign rl_o3_wh3_o = rl_o3_wh3_reg; assign rl_o3_b_o = rl_o3_b_reg;

    // CKL threshold outputs
    assign ckl_min_decay_o = ckl_min_decay_reg;
    assign ckl_v_min_o     = ckl_v_min_reg;
    assign ckl_v_max_o     = ckl_v_max_reg;

    // Control outputs
    assign rl_enable_o       = control_reg[2];
    assign watchdog_timeout_o = watchdog_timeout_reg;

endmodule
