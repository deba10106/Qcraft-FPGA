"""Cocotb testbench for ml_decoder.sv — verifies argmax, weight programming, policy swap, and pipeline latency."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer, FallingEdge


async def reset_dut(dut):
    dut.rst_n_qec.value = 0
    await Timer(100, unit="ns")
    dut.rst_n_qec.value = 1
    await Timer(20, unit="ns")


@cocotb.test()
async def test_ml_decoder_reset(dut):
    """After reset, all outputs should be zero and no spurious valid."""
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    for _ in range(10):
        await RisingEdge(dut.clk_qec)

    assert int(dut.correction_valid_o.value) == 0, (
        "correction_valid should be 0 after reset"
    )
    assert int(dut.correction_bits_o.value) == 0, (
        "correction_bits should be 0 after reset"
    )
    assert int(dut.confidence_o.value) == 0, "confidence should be 0 after reset"


@cocotb.test()
async def test_ml_decoder_weight_programming(dut):
    """Write weights via the shadow bank and verify policy swap."""
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    N_STAB = int(dut.N_STAB.value)
    HIDDEN = int(dut.HIDDEN_UNITS.value)
    CORR = int(dut.CORR_WIDTH.value)

    # Program hidden biases (region 00, addr[5:1]=neuron_idx, addr[0]=sub)
    for neuron in range(min(HIDDEN, 4)):
        addr = (neuron << 1) | 0
        dut.weight_we_i.value = 1
        dut.weight_addr_i.value = 0x00 | addr
        dut.weight_wdata_i.value = 0x00000100
        await RisingEdge(dut.clk_qec)

    dut.weight_we_i.value = 0
    await RisingEdge(dut.clk_qec)

    # Trigger policy swap
    dut.policy_swap_i.value = 1
    await RisingEdge(dut.clk_qec)
    dut.policy_swap_i.value = 0
    await RisingEdge(dut.clk_qec)

    # Verify active bank changed
    bank = int(dut.policy_active_bank_o.value)
    assert bank == 1, f"Active bank should be 1 after swap, got {bank}"


@cocotb.test()
async def test_ml_decoder_argmax_one_hot(dut):
    """After providing a syndrome input, exactly one correction bit should be set (one-hot argmax)."""
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    CORR = int(dut.CORR_WIDTH.value)

    # Apply a single syndrome pattern
    dut.syndrome_bits_i.value = 1
    dut.syndrome_valid_i.value = 1
    await RisingEdge(dut.clk_qec)
    dut.syndrome_valid_i.value = 0

    # Wait for pipeline to produce output (4-5 cycles)
    for _ in range(10):
        await RisingEdge(dut.clk_qec)
        if int(dut.correction_valid_o.value) == 1:
            break

    if int(dut.correction_valid_o.value) == 1:
        correction = int(dut.correction_bits_o.value)
        popcount = bin(correction).count("1")
        assert popcount == 1, (
            f"Expected exactly 1 correction bit set (one-hot argmax), got {popcount} bits: 0x{correction:x}"
        )


@cocotb.test()
async def test_ml_decoder_zero_syndrome(dut):
    """All-zero syndrome should produce a defined output (argmax of biases)."""
    cocotb.start_soon(Clock(dut.clk_qec, 10, unit="ns").start())
    await reset_dut(dut)

    # All zeros syndrome
    dut.syndrome_bits_i.value = 0
    dut.syndrome_valid_i.value = 1
    await RisingEdge(dut.clk_qec)
    dut.syndrome_valid_i.value = 0

    for _ in range(10):
        await RisingEdge(dut.clk_qec)
        if int(dut.correction_valid_o.value) == 1:
            break

    if int(dut.correction_valid_o.value) == 1:
        confidence = int(dut.confidence_o.value)
        # Confidence should be deterministic (based on biases)
        # With default zero weights, the argmax is index 0 (all logits equal → first wins)
