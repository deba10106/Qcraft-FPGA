# TDAqEC Firmware Core

This directory contains the first production-grade slice of the TDAqEC FPGA firmware, implementing a minimal but complete path from **syndrome vector → Lyapunov defect weight → CKL-compliant cooling rates**, plus a configuration interface.

## Modules

- `rtl/defect_weight_calculator.sv`
  - Computes total defect weight `V(t)` from a packed `N_STAB × 2-bit` syndrome vector and per-stabilizer weights.
- `rtl/cooling_rate_calculator.sv`
  - Computes per-stabilizer cooling rates `γ_cool[j]` that satisfy `γ_cool > γ_phys` with a configurable margin, for all stabilizers with defects.
- `rtl/rl_policy_infer.sv`
  - Implements a simple, fully-defined RL-style policy mapping `V(t)` and defect count to a discrete action index.
- `rtl/ckl_monitor.sv`
  - Monitors `V(t)` over time and raises sticky CKL/Lyapunov violation flags (rising, slow decay, saturation).
- `rtl/safety_interlock.sv`
  - Clamps cooling rates to hardware limits and can force a safe state (all cooling off) on `kill_i` or severe violations.
- `rtl/config_regs.sv`
  - Simple configuration and status register block for `γ_phys`, safety margin, per-stabilizer weights, and telemetry (`V(t)`, defect count, CKL flags).
- `rtl/tdaqec_core.sv`
  - Wires the defect weight calculator, RL policy, and cooling rate calculator into a single core datapath.
- `rtl/tdaqec_top.sv`
  - Syndrome-driven top-level wrapper connecting config/status registers, core, CKL monitor, and safety interlock.
- `rtl/syndrome_detector.sv`
  - Simplified per-stabilizer I/Q magnitude classifier turning I/Q samples into 2-bit syndromes.
- `rtl/tdaqec_fpga_top.sv`
  - FPGA-level top: connects a digital I/Q frontend (`syndrome_detector`) to `tdaqec_top`.

- `sim/tb_tdaqec_core.sv`
  - Testbench for `tdaqec_core` (small `N_STAB` demo) with basic stimulus and textual output.
- `sim/tb_tdaqec_top.sv`
  - Testbench for `tdaqec_top`, exercising the config bus, core, monitor, and safety interlock.
- `sim/tb_tdaqec_fpga_top.sv`
  - Testbench for `tdaqec_fpga_top`, feeding synthetic I/Q samples through the frontend into the full stack.

## Simulation with Verilator

Requirements:

- Verilator >= 5.x
- C++17-compatible compiler (gcc / clang)

### Build & Run

```bash
cd firmware/sim
make                           # runs tb_tdaqec_core (default)
make TOP=tb_tdaqec_top         # runs top-level (config + safety + monitor)
make TOP=tb_tdaqec_fpga_top    # runs FPGA-level top (I/Q frontend + core)
make TOP=tb_experience_buffer  # runs experience buffer unit tests
make TOP=tb_telemetry_streamer # runs telemetry AXI-Stream smoke test
make TOP=tb_ddc_channel        # runs DDC channel smoke test
```

Each command will:

1. Invoke Verilator on the selected testbench (`$TOP.sv`) and the RTL sources.
2. Build a C++ simulation executable.
3. Run the simulation, printing `v_total_o` and per-stabilizer `γ_cool[j]` to stdout (and additional signals depending on the testbench).

### Cleaning

```bash
cd firmware/sim
make clean
```

## Features Implemented

### Core Functionality
- **Syndrome/Defect Processing**: Convert syndrome vectors to Lyapunov defect weights with per-stabilizer weight outputs and confidence scores.
- **RL Policy Inference**: Quantized MLP with runtime-configurable weights (addresses 80-111).
- **CKL-Safe Cooling**: 16-level action space with per-stabilizer weight modulation and power tracking.
- **CKL/Lyapunov Monitoring**: Violation detection with configurable thresholds, flag clearing, smoothed dV/dt estimation, 16-sample history buffer, and trend analysis.
- **Safety Interlock**: Configurable rate limits, slew rate limiting, power budget monitoring, and watchdog timer.
- **I/Q Frontend**: Integrate+decimate DSP with configurable thresholds.
- **Waveform Generator**: NCO-based carrier generation with envelope shaping (rise/hold/fall).
- **Pulse Sequencer**: Instruction-based sequencer with branching, loops, subroutines, and trigger support.

### Configuration Interface (AXI4-Lite)
| Address Range | Register |
|---------------|----------|
| 0 | gamma_phys |
| 1 | margin_q1_15 |
| 16-63 | per-stabilizer weights |
| 64-67 | status (v_total, defect_count, flags, rl_action) |
| 80-111 | RL MLP weights (32 parameters) |
| 120-122 | CKL thresholds (min_decay, v_min, v_max) |
| 128-135 | Liouvillian calibration (code_distance, target_p_logical, recalibrate, status, gamma_optimal, gamma_lro, n_stabilizers, margin_optimal) |
| 136 | WDT_TIMEOUT (Module 2 watchdog timeout, 16-bit) |

`CONTROL` register bits:

- Bit 0: Global enable (reserved for future use)
- Bit 1: Clear all IRQs (write 1 to clear, auto-clears to 0)
- Bit 2: RL enable (new)
  - `1` (default): RL actions drive `cooling_rate_calculator`.
  - `0`: RL is effectively disabled; the action fed to the cooling core is forced to 0 so hardware uses the baseline cooling profile.

### Syndrome Detector Enhancements
- Configurable magnitude thresholds (`mag_thresh_low_i`, `mag_thresh_high_i`)
- Per-stabilizer confidence scores (`confidence_vec_o`)
- Ambiguous detection count (`ambiguous_count_o`)

### CKL Monitor Enhancements
- Flag clearing via `clear_flags_i`
- Smoothed dV/dt with configurable EMA (`dv_dt_smooth_o`)
- 16-sample V(t) history buffer with mean calculation
- Trend analysis outputs (`trend_improving_o`, `trend_worsening_o`)
- Consecutive rise counter for anomaly detection

### Safety Interlock Enhancements
- Configurable per-channel GAMMA_MAX
- Total power budget monitoring with violation output
- Slew rate limiting to prevent sudden changes
- Watchdog timer with timeout detection

### Cooling Rate Calculator Enhancements
- 16-level action space (1.0x to 2.5x baseline)
- Per-stabilizer weight modulation support
- Status outputs: effective rate, active cooling mask

### State Encoder
- Tracks history of V(t), actions, and defect counts (last 4 samples).
- Computes derived features: `v_delta`, `v_mean`, for extended RL.
- Outputs: `v_history_o`, `action_history_o`, `v_delta_o`, `v_mean_o`.

### New Modules
- **waveform_generator.sv**: NCO + envelope shaper for DAC output
- **pulse_sequencer.sv**: Instruction-based pulse sequence execution
- **experience_buffer.sv**: Ring buffer for RL experience replay (state, action, reward, next_state)
- **telemetry_streamer.sv**: AXI-Stream telemetry output for DMA to host
- **ddc_channel.sv**: Digital down-converter (NCO + mixer + CIC decimation)
- **liouvillian_calibrator.sv**: Auto-calibrates dissipation rates based on code distance
- **gate_sync_controller.sv**: Coordinates cooling with external DQEC, auto-pause during gates

### Liouvillian Calibration (NEW)
Automatically scales dissipation rates (γ) and CKL thresholds based on code distance:

| Distance (d) | Stabilizers | γ Scaling | V_max Scaling |
|--------------|-------------|-----------|---------------|
| 3 | 8 | 1.87× | 0.17× |
| 5 | 24 | 2.12× | 0.50× |
| 7 | 48 | 2.32× | 1.00× |
| 9 | 80 | 2.50× | 1.67× |
| 11-17 | 120-288 | 2.66×-3.06× | 2.5×-6.0× |

**Registers (128-135):**
- `CODE_DISTANCE`: Set d = 3,5,7,...,17
- `RECALIBRATE`: Write 1 to trigger calibration
- `GAMMA_OPTIMAL`, `GAMMA_LRO`: Read calibrated rates
- `N_STABILIZERS`: Calculated stabilizer count

### External DQEC Integration (NEW)
The `gate_sync_controller` provides mutual exclusion between gate operations and cooling:

```
                    gate_active_i
                         │
                         ▼
┌─────────────┐    ┌───────────────┐    ┌─────────────┐
│ External    │───►│ Gate Sync     │───►│ TDAqEC      │
│ DQEC/Decoder│    │ Controller    │    │ Cooling     │
└─────────────┘    └───────────────┘    └─────────────┘
                         │
              cooling_allowed_o = 0 during gates
```

**Key Features:**
- **Auto-pause during gates**: γ_cool = 0 when `gate_active_i` or `measurement_active_i`
- **Post-gate cooldown**: Configurable delay before resuming cooling
- **Stroboscopic sync**: Periodic cooling windows aligned to strobe triggers
- **Decoder interface**: Accepts corrections from external MWPM/Union-Find decoders

### RL Training Workflow
The firmware supports online RL with offline training:

```
FPGA (Real-time)                    Host (Offline)
┌────────────────┐                  ┌────────────────┐
│ 1. Observe V(t)│                  │ 4. Train policy│
│ 2. Run policy  │──experience───►  │    (PyTorch)   │
│ 3. Apply γ     │◄──weights──────  │ 5. Export      │
│ 4. Collect exp │                  └────────────────┘
└────────────────┘
```

**Enhanced Reward Function:**
- V(t) improvement: `reward += V_old - V_new`
- CKL violation penalty: `reward -= 1.0`
- Stability bonus: `reward += 0.25` when V < threshold
- Action cost: `reward -= action/16`

## Cloud Deployment Note

**This firmware cannot be deployed on IBM Quantum Cloud** or similar cloud QPU services.

| Requirement | TDAqEC | Cloud QPU |
|-------------|--------|-----------|
| Latency | ~100-500 ns | 10-100+ ms |
| Hardware | Local FPGA | Remote datacenter |
| Control | Direct DAC/ADC | Pulse API |

**Viable hybrid approaches:**
- Train RL policies in Qiskit Aer / QuTiP simulation
- Export quantized weights to FPGA registers
- Use on-premise FPGA co-located with dilution fridge

See `ANALYSIS.md` for detailed weak areas and improvement roadmap.

## Next Steps (High-Level)

Guided by `tsd.md`/`prd.md`, natural next steps include:

1. **ADC/DAC Interfaces**: JESD204B/C integration for high-speed data paths.
2. **Telemetry Integration**: Connect telemetry_streamer to top-level with DMA.
3. **DDC Bank**: Instantiate N_STAB ddc_channels for parallel readout.
4. **RL Feature Expansion**: Add more inputs to policy network.
5. **Host Tooling**: Python/C++ config loader, telemetry logger, and dashboard.
6. **Synthesis Closure**: Target ZCU216, meet 500 MHz timing, validate resource budget.
7. **RL Training Pipeline**: QuTiP simulation → Stable-Baselines3 → hls4ml export → FPGA.
