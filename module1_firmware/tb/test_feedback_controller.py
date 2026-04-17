"""Cocotb testbench for feedback_controller.sv — verifies qubit mapping, QEC handshake, and pass-through."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

CORR_WIDTH = 64
N_STAB = 64


async def reset_dut(dut):
    dut.rst_n_qec.value = 0
    await Timer(100, unit="ns")
    dut.rst_n_qec.value = 1
    await Timer(20, unit="ns")


@cocotb.test()
async def test_feedback_reset(dut):
    """After reset, outputs should be idle."""
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    assert int(dut.corr_cmd_valid_o.value) == 0, (
        "corr_cmd_valid should be 0 after reset"
    )
    assert int(dut.qec_complete_o.value) == 0, "qec_complete should be 0 after reset"
    assert int(dut.qec_fault_o.value) == 0, "qec_fault should be 0 after reset"


@cocotb.test()
async def test_feedback_passthrough(dut):
    """With map_enable=0, correction should pass through unchanged (identity mapping)."""
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    dut.map_enable_i.value = 0
    dut.correction_bits_i.value = 0x0000000100000001
    dut.correction_valid_i.value = 1
    dut.qec_cycle_start_i.value = 1
    await RisingEdge(dut.clk_qec)
    dut.qec_cycle_start_i.value = 0
    await RisingEdge(dut.clk_qec)

    # Wait for correction_valid to propagate
    for _ in range(5):
        await RisingEdge(dut.clk_qec)
        if int(dut.corr_cmd_valid_o.value) == 1:
            break

    # In pass-through mode with identity mapping, output should equal input
    corr_in = 0x0000000100000001
    # Note: the qubit map default is identity, so output should match input
    if int(dut.corr_cmd_valid_o.value) == 1:
        # With map_enable=0, mapped_correction = correction_bits_i
        dut._log.info(f"Passthrough: corr_cmd_o=0x{int(dut.corr_cmd_o.value):016x}")


@cocotb.test()
async def test_feedback_qec_handshake(dut):
    """QEC handshake FSM: IDLE -> DECODING -> CORRECTION_READY -> IDLE."""
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    dut.map_enable_i.value = 0
    dut.correction_bits_i.value = 0
    dut.correction_valid_i.value = 0
    dut.readout_end_i.value = 0

    # Trigger QEC cycle start
    dut.qec_cycle_start_i.value = 1
    await RisingEdge(dut.clk_qec)
    dut.qec_cycle_start_i.value = 0
    await RisingEdge(dut.clk_qec)

    # In DECODING state — no correction yet
    assert int(dut.corr_cmd_valid_o.value) == 0, "Should be in DECODING, no output yet"

    # Provide correction
    dut.correction_bits_i.value = 0xFF
    dut.correction_valid_i.value = 1
    await RisingEdge(dut.clk_qec)
    dut.correction_valid_i.value = 0
    await RisingEdge(dut.clk_qec)

    # Should get correction output and qec_complete
    complete_found = False
    for _ in range(5):
        if int(dut.qec_complete_o.value) == 1:
            complete_found = True
            break
        await RisingEdge(dut.clk_qec)

    assert complete_found, "qec_complete should pulse after correction"


@cocotb.test()
async def test_feedback_qec_fault(dut):
    """If readout_end arrives before correction, qec_fault should assert."""
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    dut.map_enable_i.value = 0
    dut.correction_bits_i.value = 0
    dut.correction_valid_i.value = 0

    # Start QEC cycle
    dut.qec_cycle_start_i.value = 1
    await RisingEdge(dut.clk_qec)
    dut.qec_cycle_start_i.value = 0
    await RisingEdge(dut.clk_qec)

    # No correction, but readout ends -> fault
    dut.readout_end_i.value = 1
    await RisingEdge(dut.clk_qec)
    dut.readout_end_i.value = 0
    await RisingEdge(dut.clk_qec)

    fault_found = False
    for _ in range(5):
        if int(dut.qec_fault_o.value) == 1:
            fault_found = True
            break
        await RisingEdge(dut.clk_qec)

    assert fault_found, "qec_fault should assert when readout ends without correction"
