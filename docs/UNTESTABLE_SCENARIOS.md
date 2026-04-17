# Untestable Scenarios Without Real Hardware

## Overview

The following scenarios, workflows, and test cases **cannot be fully tested** in simulation (Verilator/cocotb) and require real FPGA hardware, cryogenic controllers, or quantum hardware for validation.

---

## 1. High-Speed Serial Interfaces

### 1.1 JESD204B/C Link Training
- **File**: `jesd204b_wrapper.sv`
- **Why untestable**: Link training requires physical transceivers, lane alignment, and real ADC/DAC devices. The current implementation hardcodes `rx_aligned_o = 1'b1` and `tx_aligned_o = 1'b1` as stubs.
- **Real test needed**: Connect to actual JESD204B ADC (e.g., AD9680) and verify lane synchronization, scrambling, and elastic buffer operation at 12.5 Gbps.

### 1.2 Ethernet/UDP Telemetry Streaming
- **File**: `telemetry_streamer.sv` (AXI-Stream output only)
- **Why untestable**: The telemetry streamer produces AXI-Stream output but has no Ethernet MAC/PHY. Network streaming requires a UDP/IP stack and physical Ethernet interface.
- **Real test needed**: Connect AXI-Stream to Ethernet MAC (e.g., Xilinx AXI Ethernet), verify UDP packet delivery to cloud endpoint at 1 MHz sustained rate.

### 1.3 PCIe/AXI DMA to Host
- **File**: `axi_stream_dma_readout.sv`
- **Why untestable**: DMA requires PCIe endpoint, host driver, and actual memory-mapped I/O. Simulation can verify the state machine but not actual data transfer to host memory.
- **Real test needed**: Program bitstream on ZCU216, run host DMA driver, verify experience buffer data transfer at target throughput.

---

## 2. Timing-Critical Paths

### 2.1 End-to-End Latency < 100ns (PA-001)
- **Why untestable**: Verilator simulation doesn't model real clock propagation, wire delays, or setup/hold timing. The 100ns latency target can only be verified on silicon with oscilloscope measurements.
- **Real test needed**: Measure syndrome input to correction output latency on FPGA with logic analyzer.

### 2.2 500 MHz Fabric Clock Closure
- **Why untestable**: Static timing analysis requires Vivado/Quartus synthesis. Verilator lint only checks syntax, not timing.
- **Real test needed**: Run Vivado implementation on ZCU216, verify WNS > 0, TNS = 0 at 500 MHz.

### 2.3 Clock Domain Crossing (CDC) Verification
- **Files**: `jesd204b_wrapper.sv`, `qcraft_fpga_top.sv`
- **Why untestable**: CDC bugs (metastability, data loss) are probabilistic and may not manifest in deterministic simulation. Real silicon testing with asynchronous clock ratios is required.
- **Real test needed**: Run FPGA with independent JESD and QEC clocks at different frequencies, verify no data corruption over 24+ hours.

---

## 3. Quantum Hardware Integration

### 3.1 Real Syndrome Extraction
- **Why untestable**: Syndrome data from actual quantum hardware has noise patterns, timing jitter, and error correlations that cannot be simulated realistically.
- **Real test needed**: Connect to superconducting qubit processor, verify syndrome extraction accuracy and latency.

### 3.2 Cooling Rate Application to QPU
- **File**: `cooling_rate_calculator.sv`, `jesd204b_wrapper.sv` (DAC path)
- **Why untestable**: Cooling rates (γ) are applied to physical qubits via microwave pulses. The effect on qubit state can only be measured on real hardware.
- **Real test needed**: Apply computed cooling rates to qubits, measure state fidelity improvement.

### 3.3 Liouvillian Calibration Accuracy (FR-001)
- **File**: `liouvillian_calibrator.sv`
- **Why untestable**: The calibrator scales γ based on code distance and physical error rate. The "correct" scaling can only be validated by measuring actual qubit error rates.
- **Real test needed**: Run calibration on real QPU at d=3,5,7, verify logical error rate matches predictions.

### 3.4 RL Policy Fidelity ≥ 0.995 (FA-002)
- **Why untestable**: RL policy performance depends on real qubit dynamics, decoherence, and crosstalk that cannot be accurately simulated.
- **Real test needed**: Deploy trained policy on real QPU, measure fidelity over 1000+ QEC cycles.

---

## 4. Environmental & Reliability Testing

### 4.1 MTBF ≥ 24 Hours (RA-001)
- **Why untestable**: Mean Time Between Failures requires continuous operation on real hardware under realistic environmental conditions (temperature, vibration, power cycling).
- **Real test needed**: Run FPGA + QPU continuously for 24+ hours, log all failures.

### 4.2 Cryogenic Operation
- **Why untestable**: FPGA must operate at cryogenic temperatures (4K) for direct QPU integration. Simulation cannot model temperature-dependent timing, leakage, or signal integrity.
- **Real test needed**: Place FPGA in cryostat, verify operation at 4K, measure timing degradation.

### 4.3 Power Consumption Validation
- **Why untestable**: Power estimates from synthesis tools are approximations. Actual power consumption depends on switching activity, clock gating efficiency, and physical implementation.
- **Real test needed**: Measure FPGA power with power meter during QEC operation, verify < 80% of budget.

### 4.4 Graceful Recovery from Host Disconnect (RA-002)
- **Why untestable**: Requires real host-FPGA communication link (PCIe/Ethernet) and simulated host disconnect scenarios.
- **Real test needed**: Disconnect host during QEC operation, verify FPGA enters safe state and recovers on reconnect.

---

## 5. Security & Authentication

### 5.1 Firmware Bitstream Authentication
- **Why untestable**: Requires AES-256-GCM decryption in FPGA fabric and secure key storage. Simulation can verify logic but not cryptographic correctness or side-channel resistance.
- **Real test needed**: Load signed bitstream, verify authentication succeeds; load tampered bitstream, verify rejection.

### 5.2 Hardware Attestation Chain
- **Why untestable**: Requires Physical Unclonable Functions (PUFs), secure boot, and remote attestation protocol. These are silicon-level features.
- **Real test needed**: Perform remote attestation from cloud service, verify FPGA identity.

### 5.3 Side-Channel Attack Resistance
- **Why untestable**: Power analysis, timing attacks, and electromagnetic emanation can only be measured on real hardware.
- **Real test needed**: Perform differential power analysis on RL policy inference, verify no key leakage.

---

## 6. Multi-Device & System Integration

### 6.1 Multi-FPGA Synchronization
- **Why untestable**: Requires multiple FPGA boards with sub-nanosecond clock synchronization. Simulation models a single FPGA.
- **Real test needed**: Synchronize 2+ FPGAs via White Rabbit or similar protocol, verify coordinated QEC operation.

### 6.2 QICK Shared Trigger Integration
- **File**: `qcraft_fpga_top.sv` (QICK trigger FSM)
- **Why untestable**: QICK is a real RFSoC firmware framework. Integration requires actual Zynq RFSoC hardware with QICK running.
- **Real test needed**: Deploy on ZCU216 with QICK, verify shared trigger synchronization.

### 6.3 Cloud-to-FPGA Policy Push
- **Why untestable**: Requires the `qcraft-fpga-bridge` on-prem agent, cloud policy service, and real FPGA board. None of these exist yet.
- **Real test needed**: Deploy full stack (cloud → bridge → FPGA), verify policy update in < 10ms.

---

## 7. ASIC Migration

### 7.1 22nm FD-SOI Synthesis
- **Why untestable**: ASIC synthesis requires foundry PDKs, standard cell libraries, and physical design tools not available in open-source simulation.
- **Real test needed**: Synthesize RTL with 22nm FD-SOI PDK, verify 50mW power budget and 1.5GHz clock.

### 7.2 Design-for-Test (DFT)
- **Why untestable**: Scan chains, BIST, and trace buffers require ASIC-specific insertion and test pattern generation.
- **Real test needed**: Run DFT insertion, verify scan chain coverage > 99%.

---

## Summary

| Category | Untestable Items | Real Test Required |
|----------|-----------------|-------------------|
| High-Speed Serial | 3 | ADC/DAC, Ethernet MAC, PCIe DMA |
| Timing-Critical | 3 | Oscilloscope, Vivado STA, logic analyzer |
| Quantum Hardware | 4 | Real QPU, cryogenic controller |
| Environmental | 4 | 24hr burn-in, cryostat, power meter |
| Security | 3 | Hardware security lab, attestation server |
| Multi-Device | 3 | Multiple FPGAs, QICK framework, cloud stack |
| ASIC Migration | 2 | Foundry PDK, DFT tools |
| **Total** | **22** | |

All 22 scenarios require real hardware or infrastructure that is not available in the current simulation environment.