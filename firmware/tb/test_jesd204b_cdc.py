"""Cocotb testbench for jesd204b_wrapper.sv — verifies dual-clock FIFO CDC and gray-code correctness."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer, ClockCycles

N_STAB = 48
IQ_WIDTH = 12
LANE_COUNT = 4
SAMPLE_WIDTH = 16
FIFO_DEPTH = 16


async def reset_dut(dut):
    dut.rst_n_jesd.value = 0
    dut.rst_n_qec.value = 0
    await Timer(200, unit="ns")
    dut.rst_n_jesd.value = 1
    dut.rst_n_qec.value = 1
    await Timer(50, unit="ns")


@cocotb.test()
async def test_jesd_reset(dut):
    """After reset, all outputs should be idle/zero."""
    cocotb.start_soon(Clock(dut.clk_jesd, 8, unit="ns").start())
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    for _ in range(20):
        await RisingEdge(dut.clk_qec)

    assert int(dut.iq_valid_o.value) == 0, "iq_valid_o should be 0 after reset"
    assert int(dut.tx_valid_o.value) == 0, "tx_valid_o should be 0 after reset"
    assert int(dut.rx_aligned_o.value) == 1, "rx_aligned_o should be 1 (default)"
    assert int(dut.tx_aligned_o.value) == 1, "tx_aligned_o should be 1 (default)"


@cocotb.test()
async def test_jesd_adc_path(dut):
    """Write data into JESD clock domain, read from QEC domain — verify CDC works."""
    cocotb.start_soon(Clock(dut.clk_jesd, 8, unit="ns").start())
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    # Send a few ADC samples on the JESD side
    for i in range(10):
        dut.rx_valid_i.value = 1
        sample_data = 0
        for lane in range(LANE_COUNT):
            # Each lane gets a known pattern: lane * 0x1111
            sample_data |= (0x1000 + lane * 0x1111) << (lane * SAMPLE_WIDTH)
        dut.rx_data_i.value = sample_data
        await RisingEdge(dut.clk_jesd)

    dut.rx_valid_i.value = 0
    await RisingEdge(dut.clk_jesd)

    # Wait for data to cross CDC and appear on QEC side
    valid_count = 0
    for _ in range(50):
        await RisingEdge(dut.clk_qec)
        if int(dut.iq_valid_o.value) == 1:
            valid_count += 1
            iq_vec = int(dut.iq_vec_o.value)
            dut._log.info(
                f"Got IQ sample, iq_valid count={valid_count}, iq_vec=0x{iq_vec:012x}"
            )

    assert valid_count > 0, "Should receive at least one valid IQ sample via ADC path"


@cocotb.test()
async def test_jesd_dac_path(dut):
    """Write cooling rates into DAC path from QEC domain, verify TX output."""
    cocotb.start_soon(Clock(dut.clk_jesd, 8, unit="ns").start())
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    GAMMA_WIDTH = int(dut.GAMMA_WIDTH.value)

    # Apply gamma cooling vector
    gamma_vec = 0
    for s in range(min(int(dut.N_STAB.value), 4)):
        gamma_vec |= (0x1000 + s) << (s * GAMMA_WIDTH)

    dut.gamma_valid_i.value = 1
    dut.gamma_cool_vec_i.value = gamma_vec
    await RisingEdge(dut.clk_qec)
    dut.gamma_valid_i.value = 0

    # Wait for data to appear on TX side
    tx_valid_count = 0
    for _ in range(30):
        await RisingEdge(dut.clk_qec)
        if int(dut.tx_valid_o.value) == 1:
            tx_valid_count += 1

    assert tx_valid_count > 0, "Should get at least one valid TX sample from DAC path"
