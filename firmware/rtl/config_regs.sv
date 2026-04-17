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
    output logic                     irq_o,

    // Cloud connectivity outputs (read-only telemetry / configuration)
    output logic [15:0]              module_ctrl_o,     // Runtime module enable/disable
    output logic [15:0]             tlm_sample_period_o, // Telemetry sample period
    output logic                     tlm_enable_o,      // Telemetry network enable
    output logic                     tlm_net_valid_o,     // Telemetry data valid strobe

    // Spectral gap & robustness outputs (to liouvillian_calibrator)
    output logic                     gap_measure_start_o,  // Trigger spectral gap measurement
    output logic [15:0]             epsilon_o,             // Noise strength ε (Q8.8)

    // Spectral gap & robustness inputs (read-only status from monitors)
    input  logic [15:0]             spectral_gap_est_i,    // From liouvillian_calibrator
    input  logic                     spectral_gap_valid_i,  // From liouvillian_calibrator
    input  logic [15:0]             leakage_deviation_i,   // From ckl_monitor
    input  logic                     robustness_violation_i, // From ckl_monitor

    // Module activity status (read-only)
    input  logic                     m1_active_i,           // Module 1 active flag
    input  logic                     m2_active_i            // Module 2 active flag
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

    // Spectral gap & robustness monitoring addresses (140-147)
    localparam int ADDR_GAP_MEASURE_START= 8'd140;  // Write 1 to trigger spectral gap measurement
    localparam int ADDR_SPECTRAL_GAP     = 8'd141;  // Read: estimated spectral gap (Q8.8)
    localparam int ADDR_GAP_VALID        = 8'd142;  // Read: bit 0 = spectral gap valid
    localparam int ADDR_EPSILON          = 8'd143;  // RW: measured noise strength ε (Q8.8)
    localparam int ADDR_LEAKAGE_DEVIATION= 8'd144;  // Read: actual-expected leakage deviation (Q8.8)
    localparam int ADDR_ROBUSTNESS_STATUS= 8'd145;  // Read: bit 0 = robustness violation
    localparam int ADDR_HANDOFF_CTRL     = 8'd146;  // RW: handoff control (bit 0: handoff_req, bit 1: ack)
    localparam int ADDR_MODULE_ACTIVE    = 8'd147;  // Read: bit 0: m1_active, bit 1: m2_active

    // Watchdog timeout address (Module 2 safety interlock)
    localparam int ADDR_WDT_TIMEOUT     = 8'd136;  // Read/Write: watchdog timeout cycles

    // Policy hot-swap control (137-138)
    localparam int ADDR_POLICY_SWAP      = 8'd137;  // Write 1 to swap shadow → active bank
    localparam int ADDR_POLICY_STATUS    = 8'd138;  // Read: bit 0 = active bank, bit 1 = swap done

    // ======================================================================
    // Cloud connectivity registers (200-215) — backward compatible extension
    // These let the qcraft-fpga-bridge agent discover hardware identity,
    // configure telemetry routing, and enable runtime module control.
    // ======================================================================

    // Board identity (read-only — set by build system or efuse)
    localparam int ADDR_BOARD_ID         = 8'd200;  // RO: board type ID (e.g., ZCU216=0x216, ZCU208=0x208)
    localparam int ADDR_FPGA_PART_ID      = 8'd201;  // RO: FPGA part number (upper 32 bits)
    localparam int ADDR_FPGA_PART_ID_LO   = 8'd202;  // RO: FPGA part number (lower 32 bits)
    localparam int ADDR_BUILD_SHA         = 8'd203;  // RO: git SHA of firmware build (upper 32 bits)
    localparam int ADDR_BUILD_SHA_LO       = 8'd204;  // RO: git SHA of firmware build (lower 32 bits)

    // Telemetry network configuration
    localparam int ADDR_TLM_CTRL          = 8'd205;  // RW: telemetry network control (32-bit)
    // [0]   = tlm_net_enable: enable UDP telemetry push (1=push to network, 0=local DMA only)
    // [1]   = tlm_net_valid:  strobe 1->0 to arm new telemetry frame (edge-triggered)
    // [31:16] = tlm_net_dest_port: destination UDP port
    localparam int ADDR_TLM_DEST_IP_HI    = 8'd206;  // RW: destination IP upper 16 bits (bits 31:16)
    localparam int ADDR_TLM_DEST_IP_LO    = 8'd207;  // RW: destination IP lower 16 bits (bits 15:0)
    localparam int ADDR_TLM_DEST_PORT     = 8'd208;  // RW: destination UDP port (same as TLM_CTRL[31:16], mirrored)
    localparam int ADDR_TLM_SAMPLE_PERIOD = 8'd209;  // RW: telemetry sample period in QEC cycles

    // Module runtime control
    localparam int ADDR_MODULE_CTRL       = 8'd210;  // RW: module enable/disable
    // [0]   = m1_enable: Module 1 (QEC decoder) enable
    // [1]   = m2_enable: Module 2 (TDAQEC/cooling) enable
    // [7:2] = reserved
    localparam int ADDR_CAPABILITY_FLAGS  = 8'd211;  // RO: capability flags
    // [0]   = has_module1: Module 1 present
    // [1]   = has_module2: Module 2 present
    // [2]   = has_jesd204b: JESD204B/C interface present
    // [3]   = has_ethernet: Ethernet telemetry capable
    // [15:8] = max_code_distance: maximum supported code distance

    // Link status (read-only)
    localparam int ADDR_LINK_STATUS       = 8'd212;  // RO: link and health status
    // [0]   = jesd204b_link_up
    // [1]   = qec_core_active
    // [2]   = safety_interlock_ok
    // [16]  = tlm_net_active: telemetry network push active

    // Heartbeat counter — free-running. Agent reads twice and confirms increment.
    localparam int ADDR_HEARTBEAT         = 8'd213;  // RO: heartbeat counter
    localparam int ADDR_UPTIME_CYCLES_HI = 8'd214;  // RO: uptime cycles upper 32 bits
    localparam int ADDR_UPTIME_CYCLES_LO = 8'd215;  // RO: uptime cycles lower 32 bits

    // Compile-time defaults for cloud-configurable parameters
    localparam logic [15:0] DEFAULT_MODULE_CTRL   = 16'h0003;  // M1 and M2 enabled by default
    localparam logic [31:0] DEFAULT_TLM_CTRL      = 32'h0000_0000;  // Network telemetry disabled by default
    localparam logic [15:0] DEFAULT_TLM_PERIOD      = 16'd100;   // 100 QEC cycles per telemetry sample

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

    // Policy hot-swap: shadow/active bank for RL weight atomic swap
    logic        policy_swap_pulse;
    logic        policy_active_bank;

    // ======================================================================
    // Cloud connectivity registers (backward-compatible extension)
    // ======================================================================
    logic [15:0] module_ctrl_reg;      // ADDR_MODULE_CTRL: module enable/disable
    logic [31:0] tlm_ctrl_reg;         // ADDR_TLM_CTRL: [31:16]=dest_port, [15:0]=net_enable/net_valid
    logic [15:0] tlm_dest_ip_hi_reg;   // ADDR_TLM_DEST_IP_HI
    logic [15:0] tlm_dest_ip_lo_reg;   // ADDR_TLM_DEST_IP_LO
    logic [15:0] tlm_dest_port_reg;   // ADDR_TLM_DEST_PORT (mirrors TLM_CTRL[31:16])
    logic [15:0] tlm_sample_period_reg; // ADDR_TLM_SAMPLE_PERIOD
    logic [31:0] heartbeat_counter;     // ADDR_HEARTBEAT: free-running counter (ticks every cycle)
    logic [63:0] uptime_cycles;         // ADDR_UPTIME_CYCLES_*: uptime in cycles

    // Spectral gap & robustness control registers
    logic        gap_measure_start_reg;
    logic [15:0] epsilon_reg;           // Measured noise strength ε (Q8.8)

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
            // Policy hot-swap initialization
            policy_swap_pulse  <= 1'b0;
            policy_active_bank <= 1'b0;
            // Cloud connectivity registers: defaults
            module_ctrl_reg        <= DEFAULT_MODULE_CTRL;
            tlm_ctrl_reg          <= {16'd9000, 16'h0000};  // [31:16]=port 9000, [15:0]=disabled
            tlm_dest_ip_hi_reg    <= 16'hC0A8;    // Default: 192.168.x.x
            tlm_dest_ip_lo_reg    <= 16'h0001;    // Default: .0.0.1 (loopback)
            tlm_dest_port_reg     <= 16'd9000;     // Default: UDP port 9000
            tlm_sample_period_reg <= DEFAULT_TLM_PERIOD;
            // heartbeat_counter and uptime_cycles reset in their own always_ff blocks
            // IRQ and control registers
            irq_status_reg <= 8'h00;
            irq_enable_reg <= 8'h00;
            // Default: RL enabled (bit 2 = 1), other control bits 0
            control_reg    <= 8'h04;
            // Spectral gap & robustness monitoring defaults
            gap_measure_start_reg <= 1'b0;
            epsilon_reg          <= 16'h0100;  // Default: ε = 1.0 (Q8.8)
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

            // Policy hot-swap: auto-clear swap pulse
            policy_swap_pulse <= 1'b0;

            // Uptime and heartbeat counters are driven by separate always_ff blocks
            // (lines 417-432) to avoid double-driven signal errors

            if (cfg_req_i && cfg_we_i) begin
                if (cfg_addr_i == ADDR_GAMMA) begin
                    gamma_phys_reg <= cfg_wdata_i[GAMMA_WIDTH-1:0];
                end else if (cfg_addr_i == ADDR_MARGIN) begin
                    margin_reg <= cfg_wdata_i[15:0];
                end else if ((cfg_addr_i >= ADDR_WEIGHT0) && (cfg_addr_i < (ADDR_WEIGHT0 + N_STAB))) begin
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
                // Policy hot-swap trigger
                else if (cfg_addr_i == ADDR_POLICY_SWAP) begin
                    policy_swap_pulse  <= 1'b1;
                    policy_active_bank <= ~policy_active_bank;
                end
                // Spectral gap measurement trigger
                else if (cfg_addr_i == ADDR_GAP_MEASURE_START) begin
                    gap_measure_start_reg <= cfg_wdata_i[0];
                end
                // Noise strength ε (Q8.8)
                else if (cfg_addr_i == ADDR_EPSILON) begin
                    epsilon_reg <= cfg_wdata_i[15:0];
                end
                // Handoff control
                else if (cfg_addr_i == ADDR_HANDOFF_CTRL) begin
                    // bit 0: handoff_req pulse (write-1-pulse)
                    // bit 1: ack from other module (write)
                end
                // Cloud connectivity registers
                else if (cfg_addr_i == ADDR_MODULE_CTRL) module_ctrl_reg <= cfg_wdata_i[15:0];
                else if (cfg_addr_i == ADDR_TLM_CTRL) begin
                    tlm_ctrl_reg <= cfg_wdata_i;  // [31:16]=dest_port, [15:0]=net_enable/net_valid
                    tlm_dest_port_reg <= cfg_wdata_i[31:16];  // Keep port register in sync
                end
                else if (cfg_addr_i == ADDR_TLM_DEST_IP_HI) tlm_dest_ip_hi_reg <= cfg_wdata_i[15:0];
                else if (cfg_addr_i == ADDR_TLM_DEST_IP_LO) tlm_dest_ip_lo_reg <= cfg_wdata_i[15:0];
                else if (cfg_addr_i == ADDR_TLM_DEST_PORT) begin
                    tlm_dest_port_reg <= cfg_wdata_i[15:0];
                    tlm_ctrl_reg[31:16] <= cfg_wdata_i[15:0];  // Keep in sync
                end
                else if (cfg_addr_i == ADDR_TLM_SAMPLE_PERIOD) tlm_sample_period_reg <= cfg_wdata_i[15:0];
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

    // Heartbeat counter (free-running, always increments)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            heartbeat_counter <= 32'h0;
        end else begin
            heartbeat_counter <= heartbeat_counter + 1'b1;
        end
    end

    // Uptime counter (free-running, always increments)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            uptime_cycles <= 64'h0;
        end else begin
            uptime_cycles <= uptime_cycles + 1'b1;
        end
    end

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
        // Policy hot-swap status
        else if (cfg_addr_i == ADDR_POLICY_STATUS) cfg_rdata_o[1:0] = {1'b0, policy_active_bank};
        // Spectral gap & robustness monitoring
        else if (cfg_addr_i == ADDR_GAP_MEASURE_START) cfg_rdata_o[0] = gap_measure_start_reg;
        else if (cfg_addr_i == ADDR_SPECTRAL_GAP)     cfg_rdata_o[15:0] = spectral_gap_est_i;
        else if (cfg_addr_i == ADDR_GAP_VALID)        cfg_rdata_o[0] = spectral_gap_valid_i;
        else if (cfg_addr_i == ADDR_EPSILON)          cfg_rdata_o[15:0] = epsilon_reg;
        else if (cfg_addr_i == ADDR_LEAKAGE_DEVIATION) cfg_rdata_o[15:0] = leakage_deviation_i;
        else if (cfg_addr_i == ADDR_ROBUSTNESS_STATUS) cfg_rdata_o[0] = robustness_violation_i;
        else if (cfg_addr_i == ADDR_MODULE_ACTIVE)    cfg_rdata_o[1:0] = {m2_active_i, m1_active_i};
        // Cloud connectivity registers (RO/RW)
        else if (cfg_addr_i == ADDR_BOARD_ID)       cfg_rdata_o[15:0] = 16'h0216;  // ZCU216
        else if (cfg_addr_i == ADDR_FPGA_PART_ID)   cfg_rdata_o = 32'hx;             // Set by build system
        else if (cfg_addr_i == ADDR_FPGA_PART_ID_LO) cfg_rdata_o = 32'hx;            // Set by build system
        else if (cfg_addr_i == ADDR_BUILD_SHA)      cfg_rdata_o = FW_VERSION;        // Uses firmware version param
        else if (cfg_addr_i == ADDR_BUILD_SHA_LO)   cfg_rdata_o = FW_VERSION;        // Lower bits same
        else if (cfg_addr_i == ADDR_MODULE_CTRL)    cfg_rdata_o[15:0] = module_ctrl_reg;
        else if (cfg_addr_i == ADDR_CAPABILITY_FLAGS) cfg_rdata_o = 32'h0000_0003;   // M1+M2 present
        else if (cfg_addr_i == ADDR_TLM_CTRL)       cfg_rdata_o = tlm_ctrl_reg;
        else if (cfg_addr_i == ADDR_TLM_DEST_IP_HI)  cfg_rdata_o[15:0] = tlm_dest_ip_hi_reg;
        else if (cfg_addr_i == ADDR_TLM_DEST_IP_LO)  cfg_rdata_o[15:0] = tlm_dest_ip_lo_reg;
        else if (cfg_addr_i == ADDR_TLM_DEST_PORT)   cfg_rdata_o[15:0] = tlm_dest_port_reg;
        else if (cfg_addr_i == ADDR_TLM_SAMPLE_PERIOD) cfg_rdata_o[15:0] = tlm_sample_period_reg;
        else if (cfg_addr_i == ADDR_LINK_STATUS) begin
            cfg_rdata_o[0] = 1'b1;  // jesd204b_link_up: assumed up if this config_regs is instantiated
            cfg_rdata_o[1] = control_reg[0];  // qec_core_active: global enable
            cfg_rdata_o[2] = ~(|irq_status_reg);  // safety_interlock_ok: no active IRQs
            cfg_rdata_o[16] = tlm_ctrl_reg[0];  // tlm_net_enable (1=network push enabled)
        end
        else if (cfg_addr_i == ADDR_HEARTBEAT) begin
            cfg_rdata_o = heartbeat_counter;  // Agent reads twice to confirm FPGA is alive
        end
        else if (cfg_addr_i == ADDR_UPTIME_CYCLES_HI) cfg_rdata_o = uptime_cycles[63:32];
        else if (cfg_addr_i == ADDR_UPTIME_CYCLES_LO) cfg_rdata_o = uptime_cycles[31:0];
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

    // Cloud connectivity outputs
    assign module_ctrl_o        = module_ctrl_reg;
    assign tlm_sample_period_o  = tlm_sample_period_reg;
    assign tlm_enable_o         = tlm_ctrl_reg[0];    // Network telemetry enable
    assign tlm_net_valid_o      = tlm_ctrl_reg[1];    // Data valid strobe

    // Spectral gap & robustness control outputs
    assign gap_measure_start_o  = gap_measure_start_reg;
    assign epsilon_o             = epsilon_reg;

endmodule
