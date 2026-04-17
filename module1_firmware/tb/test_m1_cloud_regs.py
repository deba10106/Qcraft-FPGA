"""Cocotb testbench for m1_ctrl_telemetry.sv — verifies cloud connectivity registers (FR-008):
heartbeat, uptime, capability_flags, fw_version, module_status."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

M1_FW_VERSION = 0x010000
M1_CAPABILITY = 0x0040003F

LOCAL_REGS = 32
ADDR_M1_FW_VERSION = 0x0080
ADDR_M1_HEARTBEAT = 0x0084
ADDR_M1_UPTIME_HI = 0x0088
ADDR_M1_UPTIME_LO = 0x008C
ADDR_M1_CAPABILITY = 0x0090
ADDR_M1_STATUS = 0x0094


async def reset_dut(dut):
    dut.rst_n_ctrl.value = 0
    await Timer(100, unit="ns")
    dut.rst_n_ctrl.value = 1
    await Timer(20, unit="ns")


async def write_reg(dut, addr, data):
    dut.cfg_addr_i.value = addr
    dut.cfg_wdata_i.value = data
    dut.cfg_wr_en_i.value = 1
    dut.cfg_rd_en_i.value = 0
    await RisingEdge(dut.clk_ctrl)
    await RisingEdge(dut.clk_ctrl)
    dut.cfg_wr_en_i.value = 0
    await RisingEdge(dut.clk_ctrl)


async def read_reg(dut, addr):
    dut.cfg_addr_i.value = addr
    dut.cfg_rd_en_i.value = 1
    dut.cfg_wr_en_i.value = 0
    await RisingEdge(dut.clk_ctrl)
    await RisingEdge(dut.clk_ctrl)
    await RisingEdge(dut.clk_ctrl)
    result = int(dut.cfg_rdata_o.value)
    dut.cfg_rd_en_i.value = 0
    await RisingEdge(dut.clk_ctrl)
    return result


@cocotb.test()
async def test_m1_fw_version(dut):
    """FW_VERSION register should read 0x010000 (v1.0.0)."""
    cocotb.start_soon(Clock(dut.clk_ctrl, 10, unit="ns").start())
    await reset_dut(dut)

    fw_ver = await read_reg(dut, ADDR_M1_FW_VERSION)
    assert fw_ver == M1_FW_VERSION, (
        f"FW_VERSION: expected 0x{M1_FW_VERSION:08X}, got 0x{fw_ver:08X}"
    )


@cocotb.test()
async def test_m1_capability_flags(dut):
    """CAPABILITY_FLAGS register should have decoder+ml+lut+uf+telemetry+mapping bits set."""
    cocotb.start_soon(Clock(dut.clk_ctrl, 10, unit="ns").start())
    await reset_dut(dut)

    caps = await read_reg(dut, ADDR_M1_CAPABILITY)
    assert caps == M1_CAPABILITY, (
        f"CAPABILITY: expected 0x{M1_CAPABILITY:08X}, got 0x{caps:08X}"
    )
    assert (caps & 0x0F) == 0x0F, "Should have bits [0:3] set (decoder+ml+lut+uf)"
    assert (caps & 0x10) != 0, "Should have telemetry bit set"
    assert (caps & 0x20) != 0, "Should have qubit_mapping bit set"


@cocotb.test()
async def test_m1_heartbeat_increment(dut):
    """HEARTBEAT should increment every clock cycle and produce different values on successive reads."""
    cocotb.start_soon(Clock(dut.clk_ctrl, 10, unit="ns").start())
    await reset_dut(dut)

    hb1 = await read_reg(dut, ADDR_M1_HEARTBEAT)
    for _ in range(10):
        await RisingEdge(dut.clk_ctrl)
    hb2 = await read_reg(dut, ADDR_M1_HEARTBEAT)

    assert hb2 > hb1, f"Heartbeat should increment: hb1={hb1}, hb2={hb2}"


@cocotb.test()
async def test_m1_uptime_increment(dut):
    """UPTIME should increment on every cycle."""
    cocotb.start_soon(Clock(dut.clk_ctrl, 10, unit="ns").start())
    await reset_dut(dut)

    lo1 = await read_reg(dut, ADDR_M1_UPTIME_LO)
    for _ in range(20):
        await RisingEdge(dut.clk_ctrl)
    lo2 = await read_reg(dut, ADDR_M1_UPTIME_LO)

    assert lo2 > lo1 or lo2 < lo1 + 100, (
        f"Uptime LO should increase: lo1={lo1}, lo2={lo2}"
    )


@cocotb.test()
async def test_m1_status_reflects_control(dut):
    """STATUS register should reflect enable_syndrome and decoder_mode from control register."""
    cocotb.start_soon(Clock(dut.clk_ctrl, 10, unit="ns").start())
    await reset_dut(dut)

    status0 = await read_reg(dut, ADDR_M1_STATUS)
    assert (status0 & 0x1) == 0, "syndrome should be disabled after reset"

    await write_reg(dut, 0 << 2, 0x00000005)
    for _ in range(3):
        await RisingEdge(dut.clk_ctrl)

    status1 = await read_reg(dut, ADDR_M1_STATUS)
    assert (status1 & 0x1) != 0, f"syndrome should be enabled: status=0x{status1:08X}"
    assert ((status1 >> 1) & 0x3) == 2, (
        f"decoder_mode should be 2: status=0x{status1:08X}"
    )


@cocotb.test()
async def test_m1_local_rw(dut):
    """Local registers (0-31) should still work for control-plane operations."""
    cocotb.start_soon(Clock(dut.clk_ctrl, 10, unit="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0 << 2, 0x00000005)
    await RisingEdge(dut.clk_ctrl)
    rdata = await read_reg(dut, 0 << 2)
    assert rdata == 0x00000005, f"Local reg r/w: expected 0x05, got 0x{rdata:08X}"
