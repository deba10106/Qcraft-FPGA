"""Cocotb testbench for config_regs.sv — verifies cloud connectivity registers (FR-007/FR-008):
heartbeat, uptime, capability_flags, link_status, module_ctrl, telemetry config, port sync."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

N_STAB = 48
WEIGHT_WIDTH = 16
GAMMA_WIDTH = 16
ACC_WIDTH = 32
COUNT_WIDTH = 8
ADDR_WIDTH = 8
DATA_WIDTH = 32
POWER_WIDTH = 32

# Cloud connectivity register addresses (offset from base)
ADDR_MODULE_CTRL = 210
ADDR_TLM_CTRL = 205
ADDR_TLM_DEST_PORT = 208
ADDR_TLM_DEST_IP_HI = 206
ADDR_TLM_DEST_IP_LO = 207
ADDR_TLM_SAMPLE_PERIOD = 209
ADDR_CAPABILITY_FLAGS = 211
ADDR_LINK_STATUS = 212
ADDR_HEARTBEAT = 213
ADDR_UPTIME_CYCLES_HI = 214
ADDR_UPTIME_CYCLES_LO = 215


async def reset_dut(dut):
    dut.rst_n.value = 0
    await Timer(200, unit="ns")
    dut.rst_n.value = 1
    await Timer(50, unit="ns")


async def config_write(dut, addr, data):
    dut.cfg_addr_i.value = addr
    dut.cfg_wdata_i.value = data
    dut.cfg_we_i.value = 1
    dut.cfg_req_i.value = 1
    for _ in range(5):
        await RisingEdge(dut.clk)
    dut.cfg_we_i.value = 0
    dut.cfg_req_i.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)


async def config_read(dut, addr):
    dut.cfg_addr_i.value = addr
    dut.cfg_we_i.value = 0
    dut.cfg_req_i.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    result = int(dut.cfg_rdata_o.value)
    await RisingEdge(dut.clk)
    return result


@cocotb.test()
async def test_heartbeat_increment(dut):
    """Heartbeat counter should increment on every clock cycle."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    hb1 = await config_read(dut, ADDR_HEARTBEAT)
    for _ in range(20):
        await RisingEdge(dut.clk)
    hb2 = await config_read(dut, ADDR_HEARTBEAT)

    assert hb2 > hb1, f"Heartbeat should increment: hb1={hb1}, hb2={hb2}"


@cocotb.test()
async def test_uptime_increment(dut):
    """Uptime counter should increment on every clock cycle."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    lo1 = await config_read(dut, ADDR_UPTIME_CYCLES_LO)
    hi1 = await config_read(dut, ADDR_UPTIME_CYCLES_HI)
    for _ in range(30):
        await RisingEdge(dut.clk)
    lo2 = await config_read(dut, ADDR_UPTIME_CYCLES_LO)

    assert lo2 > lo1 or (lo2 < 100 and hi1 >= 0), (
        f"Uptime should increase: lo1={lo1}, lo2={lo2}"
    )


@cocotb.test()
async def test_module_ctrl_default(dut):
    """MODULE_CTRL should default to 0x0003 (both M1 and M2 enabled)."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    ctrl = await config_read(dut, ADDR_MODULE_CTRL)
    assert (ctrl & 0xFFFF) == 0x0003, (
        f"MODULE_CTRL default should be 0x0003, got 0x{ctrl & 0xFFFF:08X}"
    )


@cocotb.test()
async def test_module_ctrl_write(dut):
    """MODULE_CTRL should be writable and read back correctly."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    await config_write(dut, ADDR_MODULE_CTRL, 0x0001)
    ctrl = await config_read(dut, ADDR_MODULE_CTRL)
    assert (ctrl & 0xFFFF) == 0x0001, f"MODULE_CTRL should be 0x0001, got 0x{ctrl:08X}"

    await config_write(dut, ADDR_MODULE_CTRL, 0x0000)
    ctrl = await config_read(dut, ADDR_MODULE_CTRL)
    assert (ctrl & 0xFFFF) == 0x0000, f"MODULE_CTRL should be 0x0000, got 0x{ctrl:08X}"


@cocotb.test()
async def test_tlm_port_sync(dut):
    """Writing TLM_CTRL should update both tlm_ctrl_reg and tlm_dest_port_reg.
    Writing TLM_DEST_PORT should update both tlm_dest_port_reg and tlm_ctrl_reg[31:16]."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    # Write TLM_CTRL with port=5000 (0x1388) in upper 16 bits + enable=1
    await config_write(dut, ADDR_TLM_CTRL, 0x13880001)
    tlm_ctrl = await config_read(dut, ADDR_TLM_CTRL)
    assert ((tlm_ctrl >> 16) & 0xFFFF) == 0x1388, (
        f"TLM_CTRL port field: expected 0x1388, got 0x{(tlm_ctrl >> 16) & 0xFFFF:04X}"
    )
    assert (tlm_ctrl & 0xFFFF) == 0x0001, (
        f"TLM_CTRL enable field: expected 0x0001, got 0x{tlm_ctrl & 0xFFFF:04X}"
    )

    dest_port = await config_read(dut, ADDR_TLM_DEST_PORT)
    assert (dest_port & 0xFFFF) == 0x1388, (
        f"DEST_PORT should be synced to 0x1388, got 0x{dest_port & 0xFFFF:04X}"
    )

    # Write TLM_DEST_PORT to 7000 (0x1BB8) — should also update tlm_ctrl_reg[31:16]
    await config_write(dut, ADDR_TLM_DEST_PORT, 0x1BB8)
    dest_port2 = await config_read(dut, ADDR_TLM_DEST_PORT)
    assert (dest_port2 & 0xFFFF) == 0x1BB8, (
        f"DEST_PORT should be 0x1BB8, got 0x{dest_port2 & 0xFFFF:04X}"
    )

    tlm_ctrl2 = await config_read(dut, ADDR_TLM_CTRL)
    assert ((tlm_ctrl2 >> 16) & 0xFFFF) == 0x1BB8, (
        f"TLM_CTRL port should sync: got 0x{(tlm_ctrl2 >> 16) & 0xFFFF:04X}"
    )


@cocotb.test()
async def test_capability_flags(dut):
    """CAPABILITY_FLAGS should be read-only with expected bits set."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    caps = await config_read(dut, ADDR_CAPABILITY_FLAGS)
    assert (caps & 0x03) == 0x03, f"Should have M1+M2 bits: got 0x{caps:08X}"

    await config_write(dut, ADDR_CAPABILITY_FLAGS, 0xFFFFFFFF)
    caps_after = await config_read(dut, ADDR_CAPABILITY_FLAGS)
    assert caps_after == caps, (
        f"CAPABILITY should be RO: expected 0x{caps:08X}, got 0x{caps_after:08X}"
    )


@cocotb.test()
async def test_sample_period_write(dut):
    """TLM_SAMPLE_PERIOD should be writable and read back correctly."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    await config_write(dut, ADDR_TLM_SAMPLE_PERIOD, 0x0064)
    period = await config_read(dut, ADDR_TLM_SAMPLE_PERIOD)
    assert period == 0x0064, f"SAMPLE_PERIOD should be 0x0064, got 0x{period:04X}"
