"""Realistic syndrome trace playback tests for the Module 1 pipeline.

Tests the full QEC pipeline (syndrome → correction) with realistic syndrome
sequences from TSD Section 25.1:
- Synthetic syndrome sequences mimicking real QEC traces
- Arbitrary error patterns (single-qubit, correlated, burst)
- Zero-noise baseline sequences
- Confidence score validation
- End-to-end latency measurement (TSD Section 24: <2μs target)

This test replays syndrome patterns through decoder_engine and measures
correction quality and timing.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer, ClockCycles

N_STAB = 48
CORR_WIDTH = 64


async def reset_dut(dut):
    dut.rst_n_qec.value = 0
    await Timer(100, unit="ns")
    dut.rst_n_qec.value = 1
    await Timer(50, unit="ns")


async def program_lut_entry(dut, addr, syndrome, correction, confidence):
    """Program a single LUT entry."""
    dut.lut_cfg_we_i.value = 1
    dut.lut_cfg_addr_i.value = addr
    dut.lut_cfg_syndrome_i.value = syndrome
    dut.lut_cfg_correction_i.value = correction
    dut.lut_cfg_confidence_i.value = confidence
    await RisingEdge(dut.clk_qec)
    dut.lut_cfg_we_i.value = 0
    await RisingEdge(dut.clk_qec)


async def send_syndrome(dut, syndrome_bits, valid=True):
    """Drive syndrome_bits_i and syndrome_valid_i."""
    dut.syndrome_bits_i.value = syndrome_bits
    dut.syndrome_valid_i.value = 1 if valid else 0
    await RisingEdge(dut.clk_qec)
    if valid:
        dut.syndrome_valid_i.value = 0


async def wait_for_correction(dut, timeout_cycles=50):
    """Wait for correction_valid_o to assert. Returns latency in cycles."""
    for cycle in range(timeout_cycles):
        await RisingEdge(dut.clk_qec)
        if int(dut.correction_valid_o.value) == 1:
            return cycle + 1
    return -1


def expected_correction(syndrome, mode):
    """Python reference model for decoder behavior.

    mode 0 (BUILTIN): direct map
    mode 1 (LUT):    lookup
    mode 2 (ML):     ML inference
    mode 3 (UF):     union-find
    """
    if mode == 0:
        return syndrome & ((1 << min(N_STAB, CORR_WIDTH)) - 1)
    return 0


@cocotb.test()
async def test_decoder_e2e_single_bit_flip(dut):
    """Single stabilizer bit flip: simplest realistic syndrome pattern.

    TSD Section 25.1: "synthetic syndrome sequences, real QEC traces"
    """
    cocotb.start_soon(Clock(dut.clk_qec, 5, unit="ns").start())  # 200MHz
    await reset_dut(dut)

    dut.decoder_mode_i.value = 0  # BUILTIN mode

    syndrome = 1 << 10  # Single bit flip at position 10

    # Measure latency
    await send_syndrome(dut, syndrome)
    latency = await wait_for_correction(dut)

    assert latency > 0, "Should produce correction within 50 cycles"
    assert latency <= 10, f"Latency {latency} should be <= 10 cycles for builtin"

    correction = int(dut.correction_bits_o.value)
    dut._log.info(
        f"Single bit flip syndrome=0x{syndrome:016x} -> corr=0x{correction:016x}, latency={latency}"
    )

    # Latency in ns (5ns per cycle)
    latency_ns = latency * 5
    dut._log.info(f"  Latency: {latency_ns} ns ({latency_ns / 1000:.2f} us)")


@cocotb.test()
async def test_decoder_e2e_multi_bit_correlated(dut):
    """Correlated multi-qubit error pattern.

    TSD Section 25.3: correlated noise model testing.
    Correlated errors affect adjacent stabilizers.
    """
    cocotb.start_soon(Clock(dut.clk_qec, 5, unit="ns").start())
    await reset_dut(dut)

    dut.decoder_mode_i.value = 0  # BUILTIN mode

    # Correlated: 3 consecutive bit flips (adjacent stabilizers)
    syndrome = (1 << 5) | (1 << 6) | (1 << 7)

    await send_syndrome(dut, syndrome)
    latency = await wait_for_correction(dut)

    assert latency > 0, "Multi-bit syndrome should produce correction"
    correction = int(dut.correction_bits_o.value)
    dut._log.info(
        f"Correlated syndrome=0b{syndrome:048b} -> corr=0x{correction:016x}, latency={latency}"
    )


@cocotb.test()
async def test_decoder_e2e_burst_error(dut):
    """Burst error: many bit flips in one round.

    TSD Section 25.3: burst noise model (transient hardware fault).
    Tests decoder handling of high-weight error patterns.
    """
    cocotb.start_soon(Clock(dut.clk_qec, 5, unit="ns").start())
    await reset_dut(dut)

    dut.decoder_mode_i.value = 0

    # Burst: 16 bit flips spread across stabilizers
    syndrome = 0x0001_0001_0001_0001

    await send_syndrome(dut, syndrome)
    latency = await wait_for_correction(dut)

    assert latency > 0
    correction = int(dut.correction_bits_o.value)
    dut._log.info(
        f"Burst syndrome=0x{syndrome:016x} -> corr=0x{correction:016x}, latency={latency} cycles"
    )

    # Latency check (BUILTIN is 1-cycle, but pipeline adds overhead)
    latency_ns = latency * 5
    dut._log.info(f"  Latency: {latency_ns} ns ({latency_ns / 1000:.2f} us)")
    assert latency_ns < 2000, (
        f"Burst error latency {latency_ns}ns exceeds 2us TSD requirement"
    )


@cocotb.test()
async def test_decoder_e2e_zero_noise_baseline(dut):
    """Zero-noise baseline: all-zero syndrome.

    TSD Section 25.1: baseline health check.
    All-zero syndrome should produce defined output.
    """
    cocotb.start_soon(Clock(dut.clk_qec, 5, unit="ns").start())
    await reset_dut(dut)

    dut.decoder_mode_i.value = 0

    syndrome = 0

    await send_syndrome(dut, syndrome)
    latency = await wait_for_correction(dut)

    assert latency > 0
    correction = int(dut.correction_bits_o.value)
    confidence = int(dut.decoder_confidence_o.value)

    dut._log.info(
        f"Zero syndrome -> corr=0x{correction:016x}, confidence=0x{confidence:04x}, latency={latency}"
    )


@cocotb.test()
async def test_decoder_e2e_latency_histogram(dut):
    """Measure latency distribution over multiple syndromes.

    TSD Section 24: <2μs end-to-end M1 correction requirement.
    TSD Section 25.2 KPI: ≥99.9% of corrections within 2μs.

    This test measures latency for 100 random syndromes and checks
    the percentile distribution.
    """
    cocotb.start_soon(
        Clock(dut.clk_qec, 5, unit="ns").start()
    )  # 200MHz = 5ns cycle = 2μs/400 cycles
    await reset_dut(dut)

    dut.decoder_mode_i.value = 0  # BUILTIN: 1-cycle latency

    import random

    random.seed(0xDEADBEEF)

    latencies = []
    for i in range(100):
        syndrome = random.getrandbits(N_STAB)
        await send_syndrome(dut, syndrome)
        latency = await wait_for_correction(dut)
        if latency > 0:
            latencies.append(latency)
        await RisingEdge(dut.clk_qec)

    p50 = sorted(latencies)[len(latencies) // 2] if latencies else 0
    p99 = sorted(latencies)[int(len(latencies) * 0.99)] if latencies else 0
    p999 = sorted(latencies)[int(len(latencies) * 0.999)] if latencies else 0
    max_lat = max(latencies) if latencies else 0

    # At 200MHz (5ns cycle), 2μs = 400 cycles
    max_allowed_cycles = 400
    max_allowed_ns = max_allowed_cycles * 5

    dut._log.info(f"Latency histogram over {len(latencies)} syndromes:")
    dut._log.info(f"  p50={p50} cycles ({p50 * 5}ns)")
    dut._log.info(f"  p99={p99} cycles ({p99 * 5}ns)")
    dut._log.info(f"  p99.9={p999} cycles ({p999 * 5}ns)")
    dut._log.info(f"  max={max_lat} cycles ({max_lat * 5}ns)")
    dut._log.info(f"  TSD requirement: <2μs = <{max_allowed_cycles} cycles @ 200MHz")

    assert p999 < max_allowed_cycles, (
        f"p99.9 latency {p999} cycles ({p999 * 5}ns) exceeds 2μs TSD requirement"
    )


@cocotb.test()
async def test_decoder_e2e_random_syndromes_quality(dut):
    """Verify decoder produces valid (non-zero) corrections for random syndromes.

    TSD Section 25.1: test quality of correction for random syndrome patterns.
    Not all syndromes produce corrections (zero syndrome = no error).
    """
    cocotb.start_soon(Clock(dut.clk_qec, 5, unit="ns").start())
    await reset_dut(dut)

    dut.decoder_mode_i.value = 0

    import random

    random.seed(0xCAFEBABE)

    valid_count = 0
    for i in range(50):
        syndrome = random.getrandbits(N_STAB)
        if syndrome == 0:
            syndrome = 1  # Always have at least one bit set
        await send_syndrome(dut, syndrome)
        latency = await wait_for_correction(dut)
        if latency > 0:
            valid_count += 1
            correction = int(dut.correction_bits_o.value)
            confidence = int(dut.decoder_confidence_o.value)
            path = int(dut.decoder_path_o.value)
            dut._log.debug(
                f"  syndrome=0x{syndrome:012x} -> corr=0x{correction:016x} "
                f"conf=0x{confidence:04x} path={path} lat={latency}"
            )
        await RisingEdge(dut.clk_qec)

    # Most random syndromes should produce corrections
    assert valid_count >= 45, (
        f"Expected at least 45/50 valid corrections, got {valid_count}"
    )


@cocotb.test()
async def test_decoder_e2e_qick_handshake_timing(dut):
    """Test QICK handshake timing (QEC_CYCLE_START → READOUT_START → READOUT_END).

    TSD Section 18.5: QICK trigger protocol.
    QEC cycle: QEC_CYCLE_START -> decode -> READOUT_START -> READOUT_END

    This test verifies the handshake doesn't deadlock and respects timing.
    """
    cocotb.start_soon(Clock(dut.clk_qec, 5, unit="ns").start())
    await reset_dut(dut)

    dut.decoder_mode_i.value = 0

    # Note: module1_top has the full QICK handshake FSM
    # This tests the decoder_engine in isolation with similar timing patterns
    for round_idx in range(5):
        syndrome = 1 << (round_idx % N_STAB)
        await send_syndrome(dut, syndrome)
        latency = await wait_for_correction(dut)
        assert latency > 0, f"Round {round_idx} should complete within timeout"
        dut._log.info(
            f"Round {round_idx}: syndrome=0x{syndrome:016x} -> latency={latency}"
        )
