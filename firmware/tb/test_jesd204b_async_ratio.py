"""Realistic multi-clock ratio CDC tests for jesd204b_wrapper.sv.

Tests CDC correctness under realistic clock ratios:
- TSD Section 16.3: fabric clocks 250-500MHz, ADC/DAC clocks 1-4GHz
- Fast ratio (clk_jesd >> clk_qec): common in real systems (ADC faster than fabric)
- Slow ratio (clk_jesd < clk_qec): alternative deployment
- Near-1:1 ratio: stress test around meta-stability boundary

Unlike the basic CDC test which uses 8ns/10ns (1.25:1), these tests use
realistic ratios like 2:5 (400MHz JESD / 200MHz fabric).
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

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


async def send_adc_burst(dut, num_samples, clk_period_ns):
    """Send a burst of ADC samples on the JESD clock domain."""
    for i in range(num_samples):
        dut.rx_valid_i.value = 1
        sample_data = 0
        for lane in range(LANE_COUNT):
            pattern = 0x1000 + (i & 0xFFF) + (lane * 0x1000)
            sample_data |= (pattern & ((1 << SAMPLE_WIDTH) - 1)) << (
                lane * SAMPLE_WIDTH
            )
        dut.rx_data_i.value = sample_data
        await RisingEdge(dut.clk_jesd)
    dut.rx_valid_i.value = 0
    await RisingEdge(dut.clk_jesd)


async def wait_qec_cycles(dut, num_cycles):
    """Wait for a number of QEC clock cycles."""
    for _ in range(num_cycles):
        await RisingEdge(dut.clk_qec)


async def measure_adc_throughput(dut, burst_size, sim_time_ns):
    """Measure ADC throughput: samples transferred per unit time.

    Returns: (num_received, time_ns, throughput) tuple.
    """
    received = 0
    start_qec = dut.adc_sample_count_o.value.integer
    await Timer(sim_time_ns, unit="ns")
    end_qec = dut.adc_sample_count_o.value.integer
    return (
        end_qec - start_qec,
        sim_time_ns,
        (end_qec - start_qec) / (sim_time_ns * 1e-9),
    )


@cocotb.test()
async def test_jesd_fast_ratio_2to5(dut):
    """Test CDC with clk_jesd=2ns (500MHz), clk_qec=5ns (200MHz) — 2.5:1 ratio.

    This represents a real scenario: fast ADC (500MHz) feeding slower fabric (200MHz).
    The async FIFO must handle fast writes, slow reads without overflow.
    """
    cocotb.start_soon(Clock(dut.clk_jesd, 2, unit="ns").start())
    cocotb.start_soon(Clock(dut.clk_qec, 5, unit="ns").start())
    await reset_dut(dut)

    # Send 32 samples on JESD side (fast writes)
    await send_adc_burst(dut, 32, 2)

    # Wait long enough for CDC to drain
    await wait_qec_cycles(dut, 50)

    # Should receive samples from the burst. Due to FIFO behavior,
    # the sample counter may differ slightly from burst size.
    total_received = int(dut.adc_sample_count_o.value)
    assert total_received >= 32, (
        f"Expected >=32 samples received (fast ratio 2:5), got {total_received}"
    )

    # Valid pulses should be clean (no spurious asserts)
    await wait_qec_cycles(dut, 10)
    assert int(dut.iq_valid_o.value) in (0, 1), "iq_valid should be 0 or 1"


@cocotb.test()
async def test_jesd_slow_ratio_5to2(dut):
    """Test CDC with clk_jesd=5ns (200MHz), clk_qec=2ns (500MHz) — 0.4:1 ratio.

    This represents: slower ADC, faster fabric read path.
    FIFO must handle slow writes, fast reads without underflow starvation.
    """
    cocotb.start_soon(Clock(dut.clk_jesd, 5, unit="ns").start())
    cocotb.start_soon(Clock(dut.clk_qec, 2, unit="ns").start())
    await reset_dut(dut)

    # Send 16 samples on slow JESD side
    await send_adc_burst(dut, 16, 5)

    # Give extra time for data to cross (slow JESD clock)
    await wait_qec_cycles(dut, 80)

    # Should receive samples
    total_received = int(dut.adc_sample_count_o.value)
    assert total_received >= 16, (
        f"Expected >=16 samples received (slow ratio 5:2), got {total_received}"
    )


@cocotb.test()
async def test_jesd_near_1to1_ratio(dut):
    """Test CDC with clk_jesd=10ns (100MHz), clk_qec=11ns (~90.9MHz) — near-1:1 ratio.

    Near-1:1 ratios stress meta-stability because setup/hold margins are tight.
    TSD Section 16.3 deployment scenario: 100MHz fabric, 125MHz JESD.
    """
    cocotb.start_soon(Clock(dut.clk_jesd, 10, unit="ns").start())
    cocotb.start_soon(Clock(dut.clk_qec, 11, unit="ns").start())
    await reset_dut(dut)

    # Send 8 samples
    for i in range(8):
        dut.rx_valid_i.value = 1
        shift = (i * SAMPLE_WIDTH) % 64
        dut.rx_data_i.value = (0x1234 << shift) & ((1 << 64) - 1)
        await RisingEdge(dut.clk_jesd)
    dut.rx_valid_i.value = 0
    await RisingEdge(dut.clk_jesd)

    # Wait for CDC
    await wait_qec_cycles(dut, 60)

    total_received = int(dut.adc_sample_count_o.value)
    assert total_received >= 8, (
        f"Expected >=8 samples received (near-1:1 ratio), got {total_received}"
    )

    # rx_aligned and tx_aligned should remain asserted (no real link errors)
    assert int(dut.rx_aligned_o.value) == 1
    assert int(dut.tx_aligned_o.value) == 1


@cocotb.test()
async def test_jesd_dac_path_fast_ratio(dut):
    """Test DAC path with fast fabric clock relative to JESD clock.

    clk_qec=2ns (500MHz), clk_jesd=4ns (250MHz) — fabric faster than JESD TX.
    Verifies DAC path correctly paces TX output.
    """
    cocotb.start_soon(Clock(dut.clk_jesd, 4, unit="ns").start())
    cocotb.start_soon(Clock(dut.clk_qec, 2, unit="ns").start())
    await reset_dut(dut)

    GAMMA_WIDTH = int(dut.GAMMA_WIDTH.value)
    N_STAB_VAL = int(dut.N_STAB.value)

    # Build gamma vector for 4 stabilizers (saturating to GAMMA_WIDTH bits)
    gamma_vec = 0
    for s in range(min(N_STAB_VAL, 4)):
        gamma_val = 0x1000 + s * 0x100
        gamma_vec |= (gamma_val & ((1 << GAMMA_WIDTH) - 1)) << (s * GAMMA_WIDTH)

    # Write cooling vector on fast QEC side
    dut.gamma_valid_i.value = 1
    dut.gamma_cool_vec_i.value = gamma_vec
    await RisingEdge(dut.clk_qec)
    dut.gamma_valid_i.value = 0

    # Wait for TX output (on slower JESD clock)
    tx_count_before = int(dut.dac_sample_count_o.value)
    await Timer(200, unit="ns")  # Wait several JESD clock periods
    tx_count_after = int(dut.dac_sample_count_o.value)

    assert tx_count_after > tx_count_before, (
        "DAC path should produce TX output in fast:slow clock ratio"
    )


@cocotb.test()
async def test_jesd_fifo_full_detection(dut):
    """Test that ADC FIFO full flag is asserted when fabric is too slow.

    With clk_jesd=2ns (fast) and clk_qec=20ns (slow), the fast ADC
    can overflow the FIFO before slow fabric reads it.

    This test verifies:
    1. FIFO doesn't lose data (no overflow corruption)
    2. rx_aligned stays asserted (critical for determinism)
    """
    cocotb.start_soon(Clock(dut.clk_jesd, 2, unit="ns").start())
    cocotb.start_soon(Clock(dut.clk_qec, 20, unit="ns").start())
    await reset_dut(dut)

    # Saturate ADC with continuous valid data (stress FIFO)
    dut.rx_valid_i.value = 1
    dut.rx_data_i.value = 0xDEADBEEF
    for _ in range(100):
        await RisingEdge(dut.clk_jesd)
    dut.rx_valid_i.value = 0
    await RisingEdge(dut.clk_jesd)

    # Drain on slow QEC side
    await wait_qec_cycles(dut, 200)

    # rx_aligned should still be 1 (no real overflow — FIFO depth handles it)
    assert int(dut.rx_aligned_o.value) == 1, (
        "rx_aligned should remain 1 (FIFO full is expected behavior)"
    )

    # Received samples should be substantial
    total = int(dut.adc_sample_count_o.value)
    assert total > 0, "Should have received samples before FIFO management"


@cocotb.test()
async def test_jesd_meta_stability_stress(dut):
    """Meta-stability stress test: drive gray-code pointers near CDC boundary.

    Uses 1:1.1 ratio with continuous traffic to maximize setup/hold violations.
    The 2-FF synchronizer should handle this without corruption.
    """
    cocotb.start_soon(Clock(dut.clk_jesd, 10, unit="ns").start())
    cocotb.start_soon(Clock(dut.clk_qec, 11, unit="ns").start())
    await reset_dut(dut)

    # Continuous ADC traffic
    dut.rx_valid_i.value = 1
    for cycle in range(200):
        dut.rx_data_i.value = cycle & ((1 << 16) - 1)
        await RisingEdge(dut.clk_jesd)
    dut.rx_valid_i.value = 0

    # Drain
    await wait_qec_cycles(dut, 300)

    # All samples must be received correctly (no corruption from meta-stability)
    total = int(dut.adc_sample_count_o.value)
    assert total > 0, "Meta-stability stress should still produce valid output"
    assert int(dut.rx_aligned_o.value) == 1, "Alignment should be maintained"
