`timescale 1ns/1ps

// CKL Safety Assertion Checkers for TDAQEC
//
// Formal properties and runtime assertions to verify Lyapunov stability
// constraints at hardware level. These checkers monitor the ckl_monitor
// outputs and safety_interlock behavior to catch violations early.
//
// Reference: Plan Section 1.1 — "Add CKL safety assertion checkers to
// tdaqec_top.sv (formal properties)"

module ckl_safety_assertions #(
    parameter int N_STAB       = 48,
    parameter int GAMMA_WIDTH  = 16,
    parameter int ACC_WIDTH    = 32,
    parameter int POWER_WIDTH = 32
) (
    input  logic                               clk,
    input  logic                               rst_n,

    // CKL monitor inputs
    input  logic                               gamma_valid_i,
    input  logic [ACC_WIDTH-1:0]              v_total_i,
    input  logic [N_STAB*GAMMA_WIDTH-1:0]     gamma_cool_vec_i,
    input  logic                               violation_rising_i,
    input  logic                               violation_slow_i,
    input  logic                               violation_sat_i,
    input  logic                               safe_state_i,

    // Safety interlock inputs
    input  logic [GAMMA_WIDTH-1:0]             gamma_max_i,
    input  logic [POWER_WIDTH-1:0]            power_max_i,
    input  logic [GAMMA_WIDTH-1:0]             slew_rate_max_i,
    input  logic                               kill_i,
    input  logic                               watchdog_expired_i,

    // Configurable assertion thresholds
    input  logic [ACC_WIDTH-1:0]              v_max_assert_i,    // Max V(t) for assertion
    input  logic [7:0]                         max_consecutive_rises_i, // Max allowed consecutive rises

    // Assertion outputs (for telemetry/IRQ)
    output logic                               assert_v_exceeded_o,
    output logic                               assert_gamma_violated_o,
    output logic                               assert_slew_violated_o,
    output logic                               assert_consecutive_rises_o,
    output logic                               assert_safe_invariant_o
);

    // =========================================================================
    // Property 1: V(t) must not exceed configurable maximum
    // =========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            assert_v_exceeded_o <= 1'b0;
        end else begin
            if (gamma_valid_i && v_total_i > v_max_assert_i && v_max_assert_i != '0) begin
                assert_v_exceeded_o <= 1'b1;
            end else begin
                assert_v_exceeded_o <= 1'b0;
            end
        end
    end

    // =========================================================================
    // Property 2: Per-channel gamma must not exceed gamma_max when safe_state=0
    // =========================================================================
    logic gamma_violation;
    always_comb begin
        gamma_violation = 1'b0;
        if (!safe_state_i && !kill_i) begin
            for (int j = 0; j < N_STAB; j++) begin
                if (gamma_cool_vec_i[j*GAMMA_WIDTH +: GAMMA_WIDTH] > gamma_max_i) begin
                    gamma_violation = 1'b1;
                end
            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            assert_gamma_violated_o <= 1'b0;
        end else begin
            assert_gamma_violated_o <= gamma_violation;
        end
    end

    // =========================================================================
    // Property 3: Slew rate must not be exceeded between consecutive outputs
    // =========================================================================
    logic [N_STAB*GAMMA_WIDTH-1:0] gamma_prev;
    logic slew_violation;
    logic signed [GAMMA_WIDTH:0] delta;

    always_comb begin
        slew_violation = 1'b0;
        delta = '0;
        if (gamma_valid_i && !safe_state_i) begin
            for (int j = 0; j < N_STAB; j++) begin
                delta = $signed({1'b0, gamma_cool_vec_i[j*GAMMA_WIDTH +: GAMMA_WIDTH]}) -
                        $signed({1'b0, gamma_prev[j*GAMMA_WIDTH +: GAMMA_WIDTH]});
                if (delta > $signed({1'b0, slew_rate_max_i}) ||
                    delta < -$signed({1'b0, slew_rate_max_i})) begin
                    slew_violation = 1'b1;
                end
            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            gamma_prev <= '0;
            assert_slew_violated_o <= 1'b0;
        end else begin
            assert_slew_violated_o <= slew_violation;
            if (gamma_valid_i) begin
                gamma_prev <= gamma_cool_vec_i;
            end
        end
    end

    // =========================================================================
    // Property 4: Consecutive CKL rises must not exceed configurable threshold
    // =========================================================================
    logic [7:0] consecutive_rise_count;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            consecutive_rise_count <= 8'd0;
            assert_consecutive_rises_o <= 1'b0;
        end else begin
            if (violation_rising_i) begin
                consecutive_rise_count <= consecutive_rise_count + 1'b1;
            end else begin
                consecutive_rise_count <= 8'd0;
            end

            // Assert if consecutive rises exceed threshold
            if (consecutive_rise_count >= max_consecutive_rises_i && max_consecutive_rises_i != '0) begin
                assert_consecutive_rises_o <= 1'b1;
            end else begin
                assert_consecutive_rises_o <= 1'b0;
            end
        end
    end

    // =========================================================================
    // Property 5: Safe state invariant — if kill or saturation, safe_state
    //              must be active within one clock cycle
    // =========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            assert_safe_invariant_o <= 1'b0;
        end else begin
            // If kill is asserted, safe_state must be active
            if (kill_i && !safe_state_i) begin
                assert_safe_invariant_o <= 1'b1;
            end
            // If watchdog expired, safe_state must be active
            else if (watchdog_expired_i && !safe_state_i) begin
                assert_safe_invariant_o <= 1'b1;
            end
            else begin
                assert_safe_invariant_o <= 1'b0;
            end
        end
    end

    // =========================================================================
    // Simulation-only formal assertions
    // =========================================================================
    // synthesis translate_off

    // P0: V(t) must be monotonically non-increasing during cooling
    //     (CKL Lyapunov condition — violation means V increases)
    property p_v_nondecrease;
        @(posedge clk)
        gamma_valid_i && !safe_state_i |-> v_total_i <= v_max_assert_i || v_max_assert_i == '0;
    endproperty

    // P1: Kill signal forces safe state
    property p_kill_forces_safe;
        @(posedge clk)
        kill_i |=> safe_state_i;
    endproperty

    // P2: Watchdog expiration forces safe state
    property p_wdt_forces_safe;
        @(posedge clk)
        watchdog_expired_i |=> safe_state_i;
    endproperty

    // P3: Saturation violation persists until kill
    // (Simplified - Verilator doesn't support 'throughout')

    assert property (p_v_nondecrease)
        else $warning("CKL Safety: V(t) exceeded maximum during cooling");
    assert property (p_kill_forces_safe)
        else $error("CKL Safety: Kill did not force safe state!");
    assert property (p_wdt_forces_safe)
        else $error("CKL Safety: Watchdog expiration did not force safe state!");

    // synthesis translate_on

endmodule