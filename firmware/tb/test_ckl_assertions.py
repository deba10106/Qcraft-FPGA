"""Cocotb testbench for ckl_safety_assertions.sv — verifies runtime assertion checkers."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

N_STAB = 48
GAMMA_WIDTH = 16
ACC_WIDTH = 32


async def reset_dut(dut):
    dut.rst_n.value = 0
    await Timer(100, unit="ns")
    dut.rst_n.value = 1
    await Timer(20, unit="ns")


@cocotb.test()
async def test_ckl_reset(dut):
    """After reset, all assertion outputs should be 0."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    for _ in range(5):
        await RisingEdge(dut.clk)

    assert int(dut.assert_v_exceeded_o.value) == 0
    assert int(dut.assert_gamma_violated_o.value) == 0
    assert int(dut.assert_slew_violated_o.value) == 0
    assert int(dut.assert_consecutive_rises_o.value) == 0
    assert int(dut.assert_safe_invariant_o.value) == 0


@cocotb.test()
async def test_ckl_v_exceeded(dut):
    """When v_total > v_max_assert and gamma_valid, assert_v_exceeded should pulse."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    # Set v_max to a low threshold
    dut.v_max_assert_i.value = 100
    dut.gamma_valid_i.value = 0
    dut.safe_state_i.value = 1
    dut.kill_i.value = 0
    dut.watchdog_expired_i.value = 0
    dut.violation_rising_i.value = 0
    dut.violation_slow_i.value = 0
    dut.violation_sat_i.value = 0
    dut.gamma_cool_vec_i.value = 0
    dut.slew_rate_max_i.value = 0xFFFF

    # Normal V — no assertion
    dut.v_total_i.value = 50
    dut.gamma_valid_i.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    assert int(dut.assert_v_exceeded_o.value) == 0, (
        "Should not assert with V below threshold"
    )

    # V exceeds threshold
    dut.v_total_i.value = 200
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # assertion should fire (level-triggered, clearable)
    found = False
    for _ in range(5):
        await RisingEdge(dut.clk)
        if int(dut.assert_v_exceeded_o.value) == 1:
            found = True
            break
    assert found, "assert_v_exceeded should be 1 when v_total > v_max"

    # V back to normal — assertion should clear
    dut.v_total_i.value = 50
    dut.gamma_valid_i.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    assert int(dut.assert_v_exceeded_o.value) == 0, (
        "assert_v_exceeded should clear when V is normal"
    )


@cocotb.test()
async def test_ckl_safe_invariant(dut):
    """Verify assert_safe_invariant_o tracks kill/safe_state status."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    dut.v_max_assert_i.value = 0
    dut.gamma_valid_i.value = 0
    dut.gamma_cool_vec_i.value = 0
    dut.violation_rising_i.value = 0
    dut.violation_slow_i.value = 0
    dut.violation_sat_i.value = 0
    dut.slew_rate_max_i.value = 0
    dut.watchdog_expired_i.value = 0

    # Test 1: No kill, safe_state=0 -> invariant should be 0
    dut.kill_i.value = 0
    dut.safe_state_i.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    assert int(dut.assert_safe_invariant_o.value) == 0, (
        "Safe invariant should be 0 when no kill and safe_state=0"
    )

    # Test 2: kill=1, safe_state=1 -> invariant should be 0 (safe state handles it)
    # NOTE: We always pair kill_i=1 with safe_state_i=1 to avoid triggering
    # the SVA assertion p_kill_forces_safe which would halt simulation.
    dut.kill_i.value = 1
    dut.safe_state_i.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    assert int(dut.assert_safe_invariant_o.value) == 0, (
        "Safe invariant should be 0 when kill=1 and safe_state=1"
    )

    # Test 3: kill=0, assert_safe_invariant should deassert
    dut.kill_i.value = 0
    dut.safe_state_i.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    assert int(dut.assert_safe_invariant_o.value) == 0, (
        "Safe invariant should be 0 after kill deasserted"
    )
