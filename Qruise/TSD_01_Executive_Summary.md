# Technical Specification Document: Qcraft-FPGA Firmware
## Unified Quantum Error Correction Platform: Syndrome-Decoder-Feedback Loop + TDAQEC-Based Autonomous Correction

**Version:** 3.0.0  
**Date:** January 2026  
**Classification:** Technical Specification & Product Requirements  
**Status:** Production-Ready Specification  
**Parent System:** QCraft-Desktop Fault-Tolerant Quantum Computing Platform  
**Companion Document:** `prd.md` (Product Requirements Document)

---

## Table of Contents

### PART I: SYSTEM OVERVIEW
1. Executive Summary
2. System Architecture  
3. QCraft-Desktop Integration

### PART II: MODULE 1 - SYNDROME-DECODER-FEEDBACK LOOP
4. Module 1 Overview
5. Syndrome Extraction Pipeline
6. Real-Time Decoder Engine
7. Feedback Controller
8. Desktop-FPGA Communication Protocol
9. Policy Update Mechanism

### PART III: MODULE 2 - QCRAFT-AC (TDAQEC-BASED)
10. Module 2 Overview - Qcraft-AC
11. TDAQEC Theory Implementation
12. Syndrome-Activated Cooling
13. Inter-Cycle Operation
14. Reinforcement Learning Engine
15. Liouvillian Calibrator

### PART IV: HARDWARE & INTEGRATION
16. FPGA Hardware Architecture
17. Signal Processing Pipeline
18. QICK Integration Layer
19. Qubec Compatibility

### PART V: DATA STRUCTURES & PROTOCOLS
20. Configuration System
21. Data Formats & Schemas
22. LUT & FSM Specifications
23. Telemetry & Monitoring

### PART VI: VALIDATION & DEPLOYMENT
24. Performance Requirements
25. Verification & Validation
26. Deployment Guidelines
27. Safety & Error Handling

---

# PART I: SYSTEM OVERVIEW

## 1. Executive Summary

### 1.1 Purpose & Vision

This document specifies the **Qcraft-FPGA** firmware architecture—a unified, high-performance FPGA implementation that bridges **QCraft-Desktop** fault-tolerant quantum computing with hardware quantum processors. Qcraft-FPGA implements two complementary quantum error correction paradigms in a single integrated platform:

**Module 1: Syndrome-Decoder-Feedback Loop (Traditional Digital QEC)**
- Measurement-based syndrome extraction from quantum hardware
- Real-time ML-driven decoding with sub-microsecond latency
- Hardware error correction via fast feedback control
- Desktop-driven policy updates for adaptive optimization
- Support for surface codes, qLDPC, and arbitrary stabilizer codes

**Module 2: Qcraft-AC (TDAQEC-Based Autonomous Correction)**
- Thermodynamic Dissipative Autonomous Quantum Error Correction
- Syndrome-activated continuous cooling between QEC measurement cycles
- Engineered dissipation for error suppression without measurement overhead
- RL-optimized cooling rate adaptation for correlated noise
- Seamless operation during idle/waiting periods

### 1.2 System Scope

**Core Capabilities:**

1. **Dual-Mode Quantum Error Correction**
   - **Module 1 Active**: During logical gate operations and syndrome measurements
   - **Module 2 Active**: Between QEC cycles, during idle periods, or as primary QEC
   - **Hybrid Mode**: Adaptive switching based on circuit phase and error conditions
   - **Mode Selection**: Configurable per-circuit or dynamic based on telemetry

2. **QCraft-Desktop Integration**
   - **Circuit Deployment**: Receive transformed fault-tolerant circuits from desktop
   - **Policy Updates**: Frequent updates of ML-trained decoder policies and cooling strategies
   - **Bidirectional Telemetry**: Real-time syndrome data, performance metrics, error rates
   - **Online Learning**: Closed-loop optimization with desktop-based training

3. **Data Objects from Desktop**
   - **Lookup Tables (LUTs)**: Fast syndrome-to-correction mappings for common error patterns
   - **Finite State Machines (FSMs)**: Multi-round QEC protocol control logic
   - **ML Policy Networks**: Quantized neural networks for adaptive decoding
   - **Code Space Specifications**: Stabilizer maps, logical operators, qubit layouts
   - **Calibration Data**: Hardware noise models, gate fidelities, coherence times
   - **Cooling Parameters**: TDAQEC Liouvillian calibrations and jump operators

4. **Hardware Platform Support**
   - **QICK Integration**: Native compatibility with Quantum Instrumentation Control Kit
   - **Qubec Compatibility**: Support for Qubec quantum control systems
   - **Platform Agnostic**: Superconducting qubits, trapped ions, neutral atoms
   - **Extensible Architecture**: Plugin-based design for custom hardware backends

### 1.3 Key Innovations

**1.3.1 Unified QEC Architecture**
- **First hybrid platform** combining traditional measurement-feedback QEC with autonomous thermodynamic QEC
- **Adaptive mode selection**: Automatically switch between digital and autonomous QEC based on circuit requirements
- **Inter-cycle optimization**: Module 2 actively suppresses errors during traditionally idle periods
- **Resource efficiency**: Reduce measurement overhead while maintaining fault tolerance

**1.3.2 Desktop-FPGA Co-Design**
- **Computational hierarchy**: Desktop performs heavy ML training, circuit optimization, code selection; FPGA executes low-latency real-time control
- **Frequent policy updates**: Enable online learning without firmware recompilation
- **Telemetry-driven optimization**: Closed-loop feedback from FPGA to desktop
- **Hardware-in-the-loop**: Desktop simulations validated against real FPGA execution

**1.3.3 Theoretical Foundations**

**Module 1 - Digital QEC:**
- Standard measurement-based error correction via stabilizer measurements
- ML-optimized decoding (PyMatching, Union-Find, custom neural decoders)
- Supports arbitrary CSS codes, surface codes, qLDPC codes
- Sub-microsecond syndrome-to-correction latency

**Module 2 - TDAQEC Theory:**
- **Continuous Knill-Laflamme (CKL) Conditions**: Fault-tolerant cooling via engineered dissipation
- **Syndrome-Activated Cooling**: Jump operators $L_{j,k} = \sqrt{\gamma_{j,k}} U_{j,k} P_j^{(-)}$
- **Logical Error Rate Scaling**: $\Gamma_L \propto \gamma_{\text{phys}}^d / \gamma_{\text{cool}}^{2(d-1)}$
- **Perturbative Robustness**: Steady-state leakage $\sim \mathcal{O}(\varepsilon/\gamma)$
- **Thermodynamic Constraints**: Cooling rates bounded by energy dissipation

### 1.3.4 Non-Goals & Scope Limits

This document deliberately **does not** require or assume the following within this repository:

- Qcraft-FPGA is **not** a full quantum control stack.
  - Waveform design, experiment orchestration, calibration workflows, and UI are owned by QCraft-Desktop, QICK, or Qubec.
- This repo **does not** contain the full Module 1 (digital QEC) implementation.
  - High-throughput stabilizer extraction, LUT/ML decoders, and feedback controllers are specified but implemented in separate Qcraft repositories.
- The firmware here is **not** intended as a general-purpose RF/DAQ platform.
  - DSP and pulse-sequencing blocks are designed around QEC/TDAQEC use cases.
- Long-term data archiving and analytics are **out of scope**.
  - This firmware streams structured telemetry; storage, dashboards, and analysis live on the host side.

These limits are intentional to keep this repository focused on the **TDAQEC cooling core and shared building blocks** required for future Qcraft-FPGA integrations.

### 1.4 Performance Targets

| **Metric** | **Module 1 (Digital QEC)** | **Module 2 (TDAQEC)** |
|------------|---------------------------|----------------------|
| **Syndrome Latency** | < 500 ns | N/A (continuous) |
| **Decode Latency** | < 1 μs | < 100 ns |
| **Feedback Latency** | < 2 μs | < 50 ns |
| **Policy Update Rate** | 10-100 Hz | 1-10 Hz |
| **Throughput** | 1M syndromes/sec | Continuous operation |
| **Code Distance** | d = 3,5,7,9,11 | d = 3,5,7 |
| **Logical Qubits** | Up to 100 | Up to 50 |
| **MTBF** | > 24 hours | > 24 hours |

### 1.5 Document Organization

- **Part I**: System overview, architecture, QCraft-Desktop integration
- **Part II**: Module 1 (Syndrome-Decoder-Feedback Loop) detailed specifications
- **Part III**: Module 2 (Qcraft-AC/TDAQEC) detailed specifications
- **Part IV**: Hardware architecture, signal processing, platform integration (QICK, Qubec)
- **Part V**: Data structures, protocols, configuration, telemetry
- **Part VI**: Performance requirements, validation, deployment, safety

### 1.6 Implementation Status (This Repository)

This TSD describes the **target Qcraft-FPGA platform**. The current `TDAQEC` repository implements a well-defined subset:

- **Implemented / Present in Codebase**
  - **Module 2 core cooling logic (TDAQEC):**
    - `firmware/rtl/tdaqec_core.sv`, `tdaqec_top.sv`, `tdaqec_fpga_top.sv` implement the Lyapunov-based cooling core, monitor, and safety interlock.
    - `defect_weight_calculator.sv`, `cooling_rate_calculator.sv`, `ckl_monitor.sv`, `safety_interlock.sv` implement CKL-safe cooling and Lyapunov monitoring.
    - `liouvillian_calibrator.sv`, `gate_sync_controller.sv` implement Liouvillian calibration and cooling/gate mutual exclusion.
  - **Signal-processing & waveform path:**
    - `ddc_channel.sv`, `iq_integrate_decimate.sv`, `syndrome_detector.sv` provide a minimal I/Q frontend and syndrome classification.
    - `waveform_generator.sv`, `pulse_sequencer.sv` implement the instruction-driven waveform engine described in Part IV.
  - **RL & telemetry infrastructure:**
    - `rl_policy_infer.sv`, `state_encoder.sv`, `experience_buffer.sv`, `telemetry_streamer.sv` implement the on-FPGA policy inference, feature encoding, experience logging, and telemetry streaming building blocks.
  - **Software & simulation:**
    - `software/tdaqec_isa.py` implements the FPGA instruction set and program builder.
    - `software/mock_qpu.py`, `TDAQEC2/sims/*` implement DigitalTwin-style simulation of TDAQEC theory.
    - `software/ibm_pulse_bridge.py` provides an IBM Pulse bridge for cloud experiments and RL data collection.

- **Planned / Not Yet Implemented in This Repo**
  - **Full Module 1 (digital QEC) stack:**
    - High-throughput syndrome extraction for large stabilizer codes, real-time LUT/ML decoders, and feedback controllers as specified in Parts II and V.
  - **Qcraft-FPGA integration with QCraft-Desktop and QICK/Qubec:**
    - Control/data-plane endpoints, configuration schemas, and adapters are specified here but are primarily implemented in the QCraft desktop codebase and in future firmware layers.
  - **Complete machine-readable configuration schemas and interface docs:**
    - Files such as `configs/schema.yaml`, `docs/interfaces.md`, and `docs/resource_estimates.md` are referenced as target artifacts and may not yet exist or may be maintained in higher-level integration repositories.

This section should be read as a **status snapshot** for this repository only; higher-level QCraft integration code and additional firmware slices may live in other repos.
