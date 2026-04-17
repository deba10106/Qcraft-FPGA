"""Cocotb testbench for axi_stream_dma_readout.sv — verifies DMA FSM and AXI-Stream interface."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


async def reset_dut(dut):
    dut.rst_n.value = 0
    await Timer(100, unit="ns")
    dut.rst_n.value = 1
    await Timer(20, unit="ns")


@cocotb.test()
async def test_dma_reset(dut):
    """After reset, DMA should be in IDLE state with all outputs quiesced."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    assert int(dut.m_axis_tvalid.value) == 0, "tvalid should be 0 after reset"
    assert int(dut.dma_busy_o.value) == 0, "dma_busy should be 0 after reset"
    assert int(dut.dma_done_o.value) == 0, "dma_done should be 0 after reset"


@cocotb.test()
async def test_dma_single_transfer(dut):
    """Start a 1-entry DMA transfer and verify it completes."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    # Configure for 1-entry transfer
    dut.m_axis_tready.value = 1
    dut.dma_start_i.value = 1
    dut.dma_stop_i.value = 0
    dut.dma_count_i.value = 1
    dut.dma_continuous_i.value = 0
    await RisingEdge(dut.clk)
    dut.dma_start_i.value = 0

    # DMA should go to REQ state then WAIT for data
    # Provide experience buffer data
    dut.exp_rd_valid_i.value = 0
    for _ in range(5):
        await RisingEdge(dut.clk)
        if int(dut.exp_rd_req_o.value) == 1:
            # DMA is requesting data
            dut.exp_rd_state_i.value = 0xDEADBEEF
            dut.exp_rd_action_i.value = 0x2
            dut.exp_rd_reward_i.value = 100
            dut.exp_rd_next_state_i.value = 0xCAFEBABE
            dut.exp_rd_done_i.value = 1
            dut.exp_rd_valid_i.value = 1
            await RisingEdge(dut.clk)
            dut.exp_rd_valid_i.value = 0
            break

    # Wait for all 3 beats to transfer
    tvalid_count = 0
    tlast_count = 0
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.m_axis_tvalid.value) == 1 and int(dut.m_axis_tready.value) == 1:
            tvalid_count += 1
            if int(dut.m_axis_tlast.value) == 1:
                tlast_count += 1
        if int(dut.dma_done_o.value) == 1:
            break

    assert tlast_count >= 1, f"Expected at least 1 TLAST beat, got {tlast_count}"


@cocotb.test()
async def test_dma_busy_flag(dut):
    """DMA busy flag should assert during transfer and deassert when done."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    dut.m_axis_tready.value = 1

    # Start transfer
    dut.dma_start_i.value = 1
    dut.dma_count_i.value = 1
    dut.dma_continuous_i.value = 0
    await RisingEdge(dut.clk)
    dut.dma_start_i.value = 0
    await RisingEdge(dut.clk)

    # Should be busy
    assert int(dut.dma_busy_o.value) == 1, "DMA should be busy after start"

    # Provide data to unblock
    dut.exp_rd_valid_i.value = 1
    dut.exp_rd_state_i.value = 0x1111
    dut.exp_rd_action_i.value = 0x1
    dut.exp_rd_reward_i.value = 50
    dut.exp_rd_next_state_i.value = 0x2222
    dut.exp_rd_done_i.value = 1

    for _ in range(50):
        await RisingEdge(dut.clk)
        if int(dut.dma_done_o.value) == 1:
            break
        dut.exp_rd_valid_i.value = 0

    # After done, busy should deassert
    await RisingEdge(dut.clk)
    assert int(dut.dma_busy_o.value) == 0, "DMA should not be busy after completion"
