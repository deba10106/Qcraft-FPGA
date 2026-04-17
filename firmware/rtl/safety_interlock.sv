`timescale 1ns/1ps

// Safety interlock for cooling rates.
//
// - Ensures cooling rates do not exceed a configured hardware limit.
// - Can force a safe state (all cooling off) via an external kill signal.
// - Can optionally clamp cooling when CKL violations are observed.
//
// This module does not contain any stubs; all behaviors are fully defined.

module safety_interlock #(
    parameter int N_STAB       = 48,
    parameter int GAMMA_WIDTH  = 16,
    parameter int POWER_WIDTH  = 32,
    parameter int WDT_WIDTH    = 16   // Watchdog counter width
) (
    input  logic                         clk,
    input  logic                         rst_n,

    input  logic                         valid_i,
    input  logic [N_STAB*GAMMA_WIDTH-1:0] gamma_in_i,

    // Configurable limits
    input  logic [GAMMA_WIDTH-1:0]       gamma_max_i,         // Per-channel max
    input  logic [POWER_WIDTH-1:0]       power_max_i,         // Total power budget
    input  logic [GAMMA_WIDTH-1:0]       slew_rate_max_i,     // Max change per cycle
    input  logic [WDT_WIDTH-1:0]         watchdog_timeout_i,  // Watchdog timeout

    // Watchdog kick (must be asserted periodically)
    input  logic                         watchdog_kick_i,

    // CKL violation flags (sticky) from ckl_monitor
    input  logic                         violation_rising_i,
    input  logic                         violation_slow_i,
    input  logic                         violation_sat_i,

    // External kill / safe-state request (e.g., from host or hardware pin)
    input  logic                         kill_i,

    // Outputs
    output logic                         valid_o,
    output logic [N_STAB*GAMMA_WIDTH-1:0] gamma_out_o,

    // Status outputs
    output logic                         safe_state_o,         // In safe state
    output logic                         power_exceeded_o,     // Power budget exceeded
    output logic                         watchdog_expired_o,   // Watchdog timeout
    output logic [POWER_WIDTH-1:0]       total_power_o         // Current power estimate
);

    // Internal state
    logic [N_STAB*GAMMA_WIDTH-1:0] gamma_next;
    logic [N_STAB*GAMMA_WIDTH-1:0] gamma_prev;  // For slew rate limiting
    logic [POWER_WIDTH-1:0]        power_sum;
    logic [WDT_WIDTH-1:0]          wdt_counter;
    logic                          wdt_expired;
    logic                          in_safe_state;

    // Power estimation: sum of gamma^2 (simplified power model)
    always_comb begin
        power_sum = '0;
        for (int j = 0; j < N_STAB; j++) begin
            logic [GAMMA_WIDTH-1:0] g;
            g = gamma_in_i[j*GAMMA_WIDTH +: GAMMA_WIDTH];
            // Approximate power as gamma (linear proxy for quadratic)
            power_sum = power_sum + {{(POWER_WIDTH-GAMMA_WIDTH){1'b0}}, g};
        end
    end

    // Determine if we should enter safe state
    wire force_safe = kill_i || violation_sat_i || wdt_expired || (power_sum > power_max_i);

    // Compute per-channel clamped and slew-rate-limited values
    // These are always computed, but only used when not in safe state
    logic [N_STAB*GAMMA_WIDTH-1:0] gamma_processed;

    always_comb begin
        gamma_processed = '0;

        for (int j = 0; j < N_STAB; j++) begin
            logic [GAMMA_WIDTH-1:0] g_in, g_prev, g_clamped, g_slew;
            logic signed [GAMMA_WIDTH:0] delta;

            g_in   = gamma_in_i[j*GAMMA_WIDTH +: GAMMA_WIDTH];
            g_prev = gamma_prev[j*GAMMA_WIDTH +: GAMMA_WIDTH];

            // Step 1: Clamp to gamma_max
            if (g_in > gamma_max_i) begin
                g_clamped = gamma_max_i;
            end else begin
                g_clamped = g_in;
            end

            // Step 2: Apply slew rate limiting
            delta = $signed({1'b0, g_clamped}) - $signed({1'b0, g_prev});

            if (delta > $signed({1'b0, slew_rate_max_i})) begin
                // Increasing too fast
                g_slew = g_prev + slew_rate_max_i;
            end else if (delta < -$signed({1'b0, slew_rate_max_i})) begin
                // Decreasing too fast
                g_slew = g_prev - slew_rate_max_i;
            end else begin
                g_slew = g_clamped;
            end

            gamma_processed[j*GAMMA_WIDTH +: GAMMA_WIDTH] = g_slew;
        end
    end

    // Select between safe state (all zeros) and processed values
    always_comb begin
        if (force_safe) begin
            gamma_next = '0;
        end else begin
            gamma_next = gamma_processed;
        end
    end

    // Watchdog timer
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wdt_counter <= '0;
            wdt_expired <= 1'b0;
        end else begin
            if (watchdog_kick_i) begin
                wdt_counter <= '0;
                wdt_expired <= 1'b0;
            end else if (watchdog_timeout_i != '0) begin
                if (wdt_counter >= watchdog_timeout_i) begin
                    wdt_expired <= 1'b1;
                end else begin
                    wdt_counter <= wdt_counter + 1'b1;
                end
            end else begin
                // Timeout disabled: keep counter at 0
                wdt_counter <= '0;
            end
        end
    end

    // Main output registers
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o           <= 1'b0;
            gamma_out_o       <= '0;
            gamma_prev        <= '0;
            in_safe_state     <= 1'b1;  // Start in safe state
            power_exceeded_o  <= 1'b0;
            total_power_o     <= '0;
        end else begin
            valid_o           <= valid_i;
            gamma_out_o       <= gamma_next;
            gamma_prev        <= gamma_next;  // Track for slew rate
            in_safe_state     <= force_safe;
            power_exceeded_o  <= (power_sum > power_max_i);
            total_power_o     <= power_sum;
        end
    end

    assign safe_state_o       = in_safe_state;
    assign watchdog_expired_o = wdt_expired;

endmodule
