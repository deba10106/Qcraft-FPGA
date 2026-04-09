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
1. [Executive Summary](#1-executive-summary)
2. [System Architecture](#2-system-architecture)
3. [QCraft-Desktop Integration](#3-qcraft-desktop-integration) *(NEW)*

### PART II: MODULE 1 - SYNDROME-DECODER-FEEDBACK LOOP
4. [Module 1 Overview](#4-module-1-syndrome-decoder-feedback-loop) *(NEW)*
5. [Syndrome Extraction Pipeline](#5-syndrome-extraction-pipeline) *(NEW)*
6. [Real-Time Decoder Engine](#6-real-time-decoder-engine) *(NEW)*
7. [Feedback Controller](#7-feedback-controller) *(NEW)*
8. [Desktop-FPGA Communication Protocol](#8-desktop-fpga-communication-protocol) *(NEW)*
9. [Policy Update Mechanism](#9-policy-update-mechanism) *(NEW)*

### PART III: MODULE 2 - QCRAFT-AC (TDAQEC-BASED)
10. [Module 2 Overview - Qcraft-AC](#10-module-2-qcraft-ac-tdaqec-based) *(UPDATED)*
11. [TDAQEC Theory Implementation](#11-tdaqec-theory-implementation)
12. [Syndrome-Activated Cooling](#12-syndrome-activated-cooling)
13. [Inter-Cycle Operation](#13-inter-cycle-operation) *(NEW)*
14. [Reinforcement Learning Engine](#14-reinforcement-learning-engine)
15. [Liouvillian Calibrator](#15-liouvillian-calibrator)

### PART IV: HARDWARE & INTEGRATION
16. [FPGA Hardware Architecture](#16-fpga-hardware-architecture)
17. [Signal Processing Pipeline](#17-signal-processing-pipeline)
18. [QICK Integration Layer](#18-qick-integration-layer) *(NEW)*
19. [Qubec Compatibility](#19-qubec-compatibility) *(NEW)*

### PART V: DATA STRUCTURES & PROTOCOLS
20. [Data Formats & Schemas](#20-data-formats--schemas) *(NEW)*
21. [LUT & FSM Specifications](#21-lut--fsm-specifications) *(NEW)*
22. [Configuration System](#22-configuration-system)
23. [Telemetry & Monitoring](#23-telemetry--monitoring)

### PART VI: VALIDATION & DEPLOYMENT
24. [Performance Requirements](#24-performance-requirements)
25. [Verification & Validation](#25-verification--validation)
26. [Deployment Guidelines](#26-deployment-guidelines)
27. [Safety & Error Handling](#27-safety--error-handling) *(NEW)*

---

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
- **First hybrid platform** combining traditional measurement-feedback QEC with autonomous thermodynamic QEC in a single firmware
- **Adaptive mode selection**: Automatically switch between digital and autonomous QEC based on circuit requirements
- **Inter-cycle optimization**: Module 2 actively suppresses errors during traditionally idle periods
- **Resource efficiency**: Reduce measurement overhead while maintaining fault tolerance

**1.3.2 Desktop-FPGA Co-Design**
- **Computational hierarchy**: Desktop performs heavy ML training, circuit optimization, and code selection; FPGA executes low-latency real-time control
- **Frequent policy updates**: Enable online learning without firmware recompilation or synthesis
- **Telemetry-driven optimization**: Closed-loop feedback from FPGA to desktop for continuous improvement
- **Hardware-in-the-loop**: Desktop simulations validated against real FPGA execution

**1.3.3 Theoretical Foundations**

**Module 1 - Digital QEC:**
- Standard measurement-based error correction via stabilizer measurements
- ML-optimized decoding (PyMatching, Union-Find, custom neural decoders)
- Supports arbitrary CSS codes, surface codes, qLDPC codes
- Sub-microsecond syndrome-to-correction latency target

**Module 2 - TDAQEC Theory:**
- **Continuous Knill-Laflamme (CKL) Conditions**: Fault-tolerant cooling via engineered dissipation
- **Syndrome-Activated Cooling**: Jump operators $L_{j,k} = \sqrt{\gamma_{j,k}} U_{j,k} P_j^{(-)}$
- **Logical Error Rate Scaling**: $\Gamma_L \propto \gamma_{\text{phys}}^d / \gamma_{\text{cool}}^{2(d-1)}$
- **Perturbative Robustness**: Steady-state leakage $\sim \mathcal{O}(\varepsilon/\gamma)$ for small perturbations
- **Thermodynamic Constraints**: Cooling rates bounded by energy dissipation and hardware bandwidth

### 1.4 Performance Targets

| **Metric** | **Module 1 (Digital QEC)** | **Module 2 (TDAQEC)** |
|------------|---------------------------|----------------------|
| **Syndrome Latency** | < 500 ns (detection to classification) | N/A (continuous) |
| **Decode Latency** | < 1 μs (syndrome to correction decision) | < 100 ns (cooling rate update) |
| **Feedback Latency** | < 2 μs (end-to-end syndrome-to-correction) | < 50 ns (cooling activation) |
| **Policy Update Rate** | 10-100 Hz (from desktop) | 1-10 Hz (from desktop) |
| **Throughput** | 1M syndromes/sec | Continuous operation |
| **Code Distance Support** | d = 3, 5, 7, 9, 11 | d = 3, 5, 7 |
| **Logical Qubit Support** | Up to 100 (limited by FPGA resources) | Up to 50 |
| **MTBF** | > 24 hours | > 24 hours |

### 1.5 Document Organization

This document is organized into six parts:

- **Part I**: System overview, architecture, and QCraft-Desktop integration
- **Part II**: Module 1 (Syndrome-Decoder-Feedback Loop) detailed specifications
- **Part III**: Module 2 (Qcraft-AC/TDAQEC) detailed specifications
- **Part IV**: Hardware architecture, signal processing, and platform integration (QICK, Qubec)
- **Part V**: Data structures, protocols, configuration, and telemetry
- **Part VI**: Performance requirements, validation, deployment, and safety

---

## 2. System Architecture

### 2.1 Qcraft-FPGA System Overview

```mermaid
flowchart TB
    subgraph DESKTOP["QCraft-Desktop"]
        direction TB
        COMPILER[Circuit Compiler<br/>& Optimizer]
        MLTRAINING[ML Policy<br/>Training]
        CODESEL[Code Selection<br/>& Mapping]
        CONFIG[Configuration<br/>Manager]
        TELEMETRY[Telemetry<br/>Analysis]
    end
    
    subgraph FPGASYS["Qcraft-FPGA System"]
        direction TB
        
        subgraph COMMS["Desktop Interface"]
            PCIE[PCIe/Ethernet<br/>Interface]
            LUTMGR[LUT Manager]
            FSMMGR[FSM Manager]
            POLICYMGR[Policy Manager]
        end
        
        subgraph MODULE1["Module 1: Syndrome-Decoder-Feedback"]
            direction TB
            SYNDEXT[Syndrome<br/>Extraction]
            DECODER[Real-Time<br/>Decoder]
            FEEDBACK[Feedback<br/>Controller]
            LUTENG[LUT Engine]
        end
        
        subgraph MODULE2["Module 2: Qcraft-AC (TDAQEC)"]
            direction TB
            SYNDMON[Syndrome<br/>Monitor]
            COOLING[Cooling Rate<br/>Controller]
            LIOUV[Liouvillian<br/>Engine]
            RLPOLICY[RL Policy<br/>Network]
        end
        
        subgraph CONTROL["Mode Control & Arbiter"]
            MODESEL[Mode Selector]
            SCHEDULER[QEC Scheduler]
            ARBITER[Resource Arbiter]
        end
        
        subgraph DSP["Signal Processing"]
            ADC_IF[ADC Interface]
            DDC[Digital Down-<br/>conversion]
            FILT[Matched Filters]
            DAC_IF[DAC Interface]
        end
    end
    
    subgraph QUANTUM["Quantum Hardware"]
        QPU[Quantum<br/>Processor]
        READOUT[Readout<br/>Resonators]
        DRIVES[Control<br/>Drives]
    end
    
    DESKTOP <-->|Circuit/Policy<br/>Updates| COMMS
    COMMS -->|Telemetry| DESKTOP
    COMMS --> MODULE1
    COMMS --> MODULE2
    MODULE1 <--> CONTROL
    MODULE2 <--> CONTROL
    CONTROL <--> DSP
    DSP <--> QUANTUM
```

### 2.2 Dual-Module Architecture

Qcraft-FPGA implements two complementary QEC modules that can operate independently or in coordinated hybrid mode:

**Module 1: Syndrome-Decoder-Feedback Loop**
- **Purpose**: Traditional measurement-based error correction
- **Operation**: Discrete syndrome measurements → decoding → correction feedback
- **Latency**: Sub-microsecond syndrome-to-correction
- **Use Case**: Primary QEC during logical gate operations
- **Desktop Input**: LUTs, FSMs, ML decoder policies, code specifications

**Module 2: Qcraft-AC (TDAQEC-Based)**
- **Purpose**: Autonomous continuous error suppression
- **Operation**: Syndrome-activated engineered dissipation (cooling)
- **Latency**: Sub-100ns cooling rate updates
- **Use Case**: Inter-cycle error suppression, correlated noise mitigation
- **Desktop Input**: Liouvillian parameters, cooling policies, jump operators

**Hybrid Operation Modes:**

1. **Sequential Mode** (Default)
   - Module 1 active during syndrome measurement rounds
   - Module 2 active between measurement cycles
   - Maximizes error suppression across entire circuit

2. **Primary-Backup Mode**
   - One module designated as primary QEC
   - Other module provides secondary error suppression
   - Adaptive switching based on error rates

3. **Independent Mode**
   - Module 1 and Module 2 operate on different code spaces
   - Enables multi-code protection strategies
   - Useful for hierarchical concatenated codes

### 2.3 QCraft-Desktop Integration Architecture

```mermaid
sequenceDiagram
    participant Desktop as QCraft-Desktop
    participant FPGA as Qcraft-FPGA
    participant QPU as Quantum Hardware
    
    Desktop->>FPGA: 1. Deploy FT Circuit
    Desktop->>FPGA: 2. Upload LUTs/FSMs
    Desktop->>FPGA: 3. Update Policies
    FPGA->>FPGA: 4. Initialize Modules
    
    loop QEC Cycles
        FPGA->>QPU: 5. Execute Syndrome Measurement
        QPU->>FPGA: 6. Return Measurement Results
        
        alt Module 1 Active
            FPGA->>FPGA: 7. Decode Syndrome (LUT/ML)
            FPGA->>QPU: 8. Apply Corrections
        end
        
        alt Module 2 Active (Inter-cycle)
            FPGA->>FPGA: 9. Monitor Syndrome Defects
            FPGA->>QPU: 10. Apply Cooling Drives
        end
        
        FPGA->>Desktop: 11. Send Telemetry
    end
    
    Desktop->>Desktop: 12. Analyze Performance
    Desktop->>FPGA: 13. Update Policies (if needed)
```

### 2.4 Data Flow Architecture

```mermaid
flowchart LR
    subgraph INPUT["Desktop Inputs"]
        CIRC[FT Circuit]
        LUT[LUT Tables]
        FSM[FSM Logic]
        POL[ML Policies]
        CAL[Calibration]
    end
    
    subgraph FPGA["Qcraft-FPGA Processing"]
        direction TB
        PARSE[Parser]
        M1[Module 1<br/>Processing]
        M2[Module 2<br/>Processing]
        EXEC[Execution<br/>Engine]
    end
    
    subgraph OUTPUT["Outputs"]
        CORR[Corrections]
        TELEM[Telemetry]
        SYND[Syndromes]
    end
    
    INPUT --> PARSE
    PARSE --> M1
    PARSE --> M2
    M1 --> EXEC
    M2 --> EXEC
    EXEC --> OUTPUT
    OUTPUT -.Feedback.-> INPUT
```

### 2.5 System States

```mermaid
stateDiagram-v2
    [*] --> INIT: Power On
    
    INIT --> CALIBRATION: Config Loaded
    CALIBRATION --> IDLE: Cal Complete
    
    IDLE --> LOADING: Circuit Received
    LOADING --> READY: LUTs/Policies Loaded
    
    READY --> RUNNING: Start Command
    
    state RUNNING {
        [*] --> MODULE1_ACTIVE: Measurement Phase
        MODULE1_ACTIVE --> MODULE2_ACTIVE: Inter-Cycle
        MODULE2_ACTIVE --> MODULE1_ACTIVE: Next Measurement
        
        MODULE1_ACTIVE --> POLICY_UPDATE: New Policy
        MODULE2_ACTIVE --> POLICY_UPDATE: New Policy
        POLICY_UPDATE --> MODULE1_ACTIVE: Update Complete
    }
    
    RUNNING --> READY: Circuit Complete
    RUNNING --> ERROR: Fault Detected
    ERROR --> INIT: Reset
    
    READY --> IDLE: Unload Circuit
```

---

## 3. QCraft-Desktop Integration

### 3.1 Integration Overview

Qcraft-FPGA operates as a hardware accelerator for the QCraft-Desktop platform, offloading real-time quantum error correction to dedicated FPGA hardware while the desktop handles computationally intensive tasks like ML training, circuit optimization, and code selection.

**Division of Responsibilities:**

| **Function** | **QCraft-Desktop** | **Qcraft-FPGA** |
|--------------|-------------------|-----------------|
| **Circuit Compilation** | ✓ Logical → FT transformation | ✗ Receives compiled circuits |
| **Code Selection** | ✓ RL-based QEC family selection | ✗ Executes selected code |
| **Decoder Training** | ✓ ML policy training (PyTorch) | ✗ Receives trained policies |
| **LUT Generation** | ✓ Precompute syndrome→correction | ✓ Fast LUT lookup |
| **FSM Synthesis** | ✓ Multi-round protocol design | ✓ FSM execution |
| **Syndrome Measurement** | ✗ Simulation only | ✓ Real hardware |
| **Real-Time Decoding** | ✗ Too slow (ms latency) | ✓ Sub-μs latency |
| **Correction Feedback** | ✗ Requires hardware control | ✓ Direct QPU interface |
| **Telemetry Analysis** | ✓ Performance optimization | ✓ Data collection |
| **Policy Updates** | ✓ Retrain based on telemetry | ✓ Hot-swap policies |

### 3.2 Communication Protocol

**Transport Layer:**
- **Primary**: PCIe Gen3/4 (high-bandwidth, low-latency for lab setups)
- **Secondary**: 10GbE/40GbE (networked deployments, cloud integration)
- **Fallback**: USB 3.2 (portable/development systems)

**Protocol Stack:**

```
┌────────────────────────────────────┐
│  QCraft-Desktop Application Layer  │
├────────────────────────────────────┤
│  Circuit/Policy Serialization      │ ← MessagePack/Protocol Buffers
├────────────────────────────────────┤
│  Reliable Message Transport        │ ← Custom framing + CRC32
├────────────────────────────────────┤
│  PCIe DMA / Ethernet UDP/TCP       │ ← Hardware transport
└────────────────────────────────────┘
```

**Message Types:**

| **Message Type** | **Direction** | **Frequency** | **Size** | **Priority** |
|------------------|---------------|---------------|----------|--------------|
| `CIRCUIT_DEPLOY` | Desktop → FPGA | Per-circuit | 10-100 KB | High |
| `LUT_UPDATE` | Desktop → FPGA | 10-100 Hz | 1-10 KB | Medium |
| `FSM_UPDATE` | Desktop → FPGA | Per-circuit | 1-10 KB | Medium |
| `POLICY_UPDATE` | Desktop → FPGA | 1-10 Hz | 100 KB - 1 MB | Medium |
| `CONFIG_UPDATE` | Desktop → FPGA | On-demand | < 1 KB | High |
| `TELEMETRY_STREAM` | FPGA → Desktop | 100-1000 Hz | < 1 KB/msg | Low |
| `SYNDROME_DATA` | FPGA → Desktop | Per measurement | 100-1000 bytes | Low |
| `ERROR_EVENT` | FPGA → Desktop | On-error | < 100 bytes | Critical |
| `STATUS_QUERY` | Desktop ↔ FPGA | 1-10 Hz | < 100 bytes | Low |

### 3.3 Data Objects from Desktop

#### 3.3.1 Fault-Tolerant Circuit Package

**Format**: MessagePack-encoded dictionary

```python
{
    "circuit_id": "uuid-v4-string",
    "version": 1,
    "metadata": {
        "created_at": "ISO-8601 timestamp",
        "qcraft_version": "3.0.0",
        "code_family": "surface_code|qldpc|...",
        "code_distance": 5,
        "logical_qubits": 10
    },
    "code_spaces": [
        {
            "code_space_id": "cs_1",
            "qubit_layout": {...},  # Physical qubit mapping
            "stabilizer_map": {...},  # Stabilizer generators
            "logical_operators": {...},  # X/Z logical operators
            "adjacency_matrix": [[...]],  # Qubit connectivity
            "syndrome_schedule": [...]  # Measurement ordering
        }
    ],
    "gate_sequence": [
        {"type": "H", "qubit": 0, "timestamp_ns": 0},
        {"type": "CNOT", "qubits": [0, 1], "timestamp_ns": 100},
        ...
    ],
    "qec_rounds": {
        "total_rounds": 10,
        "round_duration_ns": 10000,
        "module1_enabled": true,
        "module2_enabled": true
    }
}
```

#### 3.3.2 Lookup Table (LUT) Specification

**Purpose**: Fast syndrome-to-correction mapping for common error patterns

**Format**: Binary-packed array with header

```c
struct LUT_Header {
    uint32_t magic;              // 0x4C555400 ("LUT\0")
    uint16_t version;            // 1
    uint16_t code_distance;      // 3, 5, 7, etc.
    uint32_t num_entries;        // Total LUT entries
    uint32_t syndrome_bits;      // Number of syndrome bits
    uint32_t correction_bits;    // Number of correction qubits
    uint64_t checksum;           // CRC64 of data
};

struct LUT_Entry {
    uint8_t syndrome[syndrome_bits / 8];  // Bit-packed syndrome
    uint8_t correction[correction_bits / 8];  // Bit-packed correction
    uint16_t confidence;         // Decoder confidence (0-65535)
    uint16_t reserved;
};
```

**Example**: Distance-3 surface code (9 qubits, 8 stabilizers)
- **Syndrome bits**: 8
- **Correction bits**: 9
- **Max entries**: 256 (2^8 possible syndromes)
- **Memory size**: ~5 KB per LUT

#### 3.3.3 Finite State Machine (FSM) Specification

**Purpose**: Control multi-round QEC protocols and adaptive decoding strategies

**Format**: State transition table + action table

```yaml
fsm_id: "surface_code_d5_standard"
version: 1
num_states: 16
initial_state: 0
error_state: 15

states:
  - state_id: 0
    name: "IDLE"
    actions: ["wait_trigger"]
    
  - state_id: 1
    name: "MEASURE_X_STABILIZERS"
    actions: ["trigger_x_measurements", "start_timer"]
    
  - state_id: 2
    name: "DECODE_X"
    actions: ["run_decoder", "log_syndrome"]
    
  - state_id: 3
    name: "APPLY_X_CORRECTIONS"
    actions: ["apply_corrections", "update_history"]

transitions:
  - from_state: 0
    to_state: 1
    condition: "qec_cycle_trigger"
    
  - from_state: 1
    to_state: 2
    condition: "measurements_complete && timeout_ok"
    
  - from_state: 1
    to_state: 15
    condition: "timeout_exceeded"
    
  - from_state: 2
    to_state: 3
    condition: "decoder_success"
```

#### 3.3.4 ML Policy Network

**Purpose**: Adaptive decoding using trained neural networks

**Format**: Quantized INT8 weights + metadata

```python
{
    "policy_id": "uuid",
    "version": 1,
    "architecture": {
        "type": "MLP",  # or "CNN", "Transformer"
        "layers": [
            {"type": "dense", "in": 256, "out": 128, "activation": "relu"},
            {"type": "dense", "in": 128, "out": 64, "activation": "relu"},
            {"type": "dense", "in": 64, "out": 32, "activation": "softmax"}
        ],
        "quantization": "int8",  # 8-bit quantized for FPGA efficiency
        "input_shape": [256],  # Syndrome + context features
        "output_shape": [32]   # Correction actions
    },
    "weights": {
        "layer_0_weights": <binary blob>,
        "layer_0_biases": <binary blob>,
        ...
    },
    "scaling_factors": {
        "input_scale": 0.01,
        "output_scale": 0.1,
        ...
    }
}
```

### 3.4 Telemetry & Feedback Loop

**Telemetry Stream Format:**

```python
{
    "timestamp_ns": 1234567890,
    "module": "module1|module2",
    "metrics": {
        "syndrome_count": 1000,
        "decoder_latency_ns": 850,
        "correction_count": 42,
        "decoder_confidence": 0.95,
        "lut_hit_rate": 0.87,
        "ml_inference_time_ns": 1200
    },
    "syndromes": [
        {"syndrome_bits": [0,1,0,1,0,0,1,0], "weight": 3},
        ...
    ],
    "errors": []
}
```

**Update Trigger Conditions:**

Desktop triggers policy update when:
1. **Performance degradation**: Logical error rate > threshold
2. **LUT miss rate high**: > 20% syndromes not in LUT
3. **Drift detected**: Hardware noise characteristics changed
4. **Scheduled update**: Periodic retraining (every N circuits)
5. **User request**: Manual policy update from GUI

### 3.5 Synchronization & Consistency

**Clock Synchronization:**
- FPGA maintains local high-precision clock (GPS/PTP synchronized)
- Desktop timestamps use NTP
- Cross-reference via handshake protocol

**Policy Hot-Swap Protocol:**

```mermaid
sequenceDiagram
    participant D as Desktop
    participant F as FPGA
    
    D->>F: POLICY_UPDATE_PREPARE (new_policy_id)
    F->>D: ACK (ready, buffer_available)
    D->>F: POLICY_DATA (chunked transfer)
    F->>D: ACK (chunk received, checksum_ok)
    D->>F: POLICY_ACTIVATE (switch to new policy)
    F->>F: Atomic swap at round boundary
    F->>D: ACK (policy_active, old_policy_archived)
```

**Consistency Guarantees:**
- Policy updates occur at QEC round boundaries (never mid-round)
- Old policy retained for 10 seconds (rollback capability)
- All telemetry tagged with active policy version

---

# PART II: MODULE 1 - SYNDROME-DECODER-FEEDBACK LOOP

## 4. Module 1 Overview

### 4.1 Purpose & Scope

Module 1 implements **traditional measurement-based quantum error correction** with real-time syndrome extraction, ML-driven decoding, and fast feedback control.

**Key Responsibilities:**
- Extract syndrome measurements from quantum hardware via ADC signal processing
- Classify syndromes using LUT-based or ML-based decoders
- Compute optimal error corrections in sub-microsecond timescales
- Apply corrections via DAC-driven feedback pulses
- Maintain syndrome history for multi-round QEC protocols
- Report telemetry to QCraft-Desktop for policy optimization

**Supported QEC Codes:**
- Surface Codes (d=3,5,7,9,11)
- qLDPC Codes (d=3,5,7)
- Repetition Codes
- Color Codes
- Custom CSS Codes

### 4.2 Performance Requirements

| **Metric** | **Target** |
|------------|-----------|
| Syndrome Extraction Latency | < 500 ns |
| LUT Decode Latency | < 200 ns |
| ML Decode Latency | < 1 μs |
| Total Feedback Latency | < 2 μs |
| Throughput | 1M syndromes/sec |
| LUT Hit Rate | > 80% |
| Memory Footprint | < 100 MB |

---

## 5. Syndrome Extraction Pipeline

### 5.1 ADC Interface

**Specifications:**
- Sampling Rate: 1-4 GSPS
- Resolution: 12-14 bits per sample
- Channels: 8-64 parallel (multi-qubit readout)
- Interface: JESD204B/C
- Data Format: Interleaved IQ samples

### 5.2 Digital Downconversion (DDC)

**Purpose**: Convert IF signals to baseband

**Implementation:**
- NCO (Numerically Controlled Oscillator)
- Complex mixer with ADC samples
- Decimation filter (e.g., 4 GSPS → 100 MSPS)
- Latency: < 50 ns per channel

**Configuration from Desktop:**
```yaml
ddc_config:
  channels:
    - channel_id: 0
      nco_frequency_mhz: 5234.567
      decimation_factor: 40
```

### 5.3 Matched Filtering

**Purpose**: Maximize SNR for syndrome measurements

- Type: FIR matched filter per channel
- Length: 32-128 taps (configurable)
- Coefficients: Loaded from Desktop
- Latency: 50-100 ns

### 5.4 Syndrome Classification

**Threshold Detection:**
- Compare filtered IQ magnitude vs threshold
- Output binary syndrome bit (0/1)
- Support soft-decision outputs

**Syndrome Assembly:**
- Collect syndrome bits across stabilizers
- Pack into syndrome word
- Tag with timestamp and round index

**Output Format:**
```c
struct SyndromePacket {
    uint64_t timestamp_ns;
    uint32_t round_index;
    uint16_t code_space_id;
    uint8_t syndrome_bits[32];
    uint8_t confidence[32];
};
```

---

## 6. Real-Time Decoder Engine

### 6.1 Dual-Path Decoder Architecture

**Path 1: LUT Decoder (Fast)**
- Precomputed syndrome → correction
- < 200 ns latency
- 80-90% hit rate

**Path 2: ML Decoder (Adaptive)**
- Quantized neural network
- < 1 μs latency
- Complex error patterns

### 6.2 LUT Decoder Specification

**Data Structure:**
```c
struct LUT_Entry {
    uint32_t syndrome_hash;
    uint8_t correction[16];
    uint16_t confidence;
};
```

**Lookup Algorithm:**
1. Compute CRC32 hash of syndrome
2. Hash table lookup (O(1))
3. On hit: Return correction
4. On miss: Forward to ML decoder

### 6.3 ML Decoder

**Architecture**: Quantized MLP
- Input: syndrome_bits + context (256)
- Hidden: 128 → 64 neurons
- Output: correction_bits (32)
- Quantization: INT8 weights/activations

---

## 7. Feedback Controller

### 7.1 Correction Application

**Process:**
1. Receive correction from decoder
2. Map to physical qubit gates
3. Generate correction pulse sequence
4. Apply via DAC to quantum hardware

**Latency Budget:**
- Decoder → Correction mapping: < 100 ns
- Pulse generation: < 200 ns
- DAC output: < 50 ns
- **Total**: < 350 ns

### 7.2 Pulse Sequencer

**Capabilities:**
- Multi-qubit parallel corrections
- Arbitrary waveform generation
- Phase/amplitude control
- Timing synchronization

---

## 8. Desktop-FPGA Communication Protocol

### 8.1 Message Types

| Message | Direction | Frequency | Size |
|---------|-----------|-----------|------|
| `CIRCUIT_DEPLOY` | Desktop → FPGA | Per-circuit | 10-100 KB |
| `LUT_UPDATE` | Desktop → FPGA | 10-100 Hz | 1-10 KB |
| `POLICY_UPDATE` | Desktop → FPGA | 1-10 Hz | 100KB-1MB |
| `TELEMETRY_STREAM` | FPGA → Desktop | 100-1000 Hz | <1 KB |

### 8.2 LUT Update Protocol

```python
message LUT_Update {
    uint32 lut_id;
    repeated LUT_Entry entries;
    enum UpdateMode {
        REPLACE = 0;
        INCREMENTAL = 1;
    }
}
```

---

## 9. Policy Update Mechanism

### 9.1 Hot-Swap Protocol

**Steps:**
1. Desktop sends `POLICY_UPDATE_PREPARE`
2. FPGA acknowledges buffer availability
3. Desktop streams policy data (chunked)
4. FPGA validates checksums
5. Desktop sends `POLICY_ACTIVATE`
6. FPGA atomically swaps at round boundary

### 9.2 Update Triggers

Desktop updates policy when:
- Logical error rate > threshold
- LUT miss rate > 20%
- Hardware drift detected
- Scheduled retraining
- User manual request

### 9.3 Consistency Guarantees

- Updates only at QEC round boundaries
- Old policy retained 10s (rollback)
- All telemetry tagged with policy version

---

# PART III: MODULE 2 - QCRAFT-AC (TDAQEC-BASED)

## 10. Module 2 Overview - Qcraft-AC

### 10.1 Purpose & Scope

Module 2 implements **Thermodynamic Dissipative Autonomous Quantum Error Correction (TDAQEC)** for continuous error suppression between traditional QEC cycles.

**Key Features:**
- Syndrome-activated continuous cooling
- Engineered dissipation for autonomous correction
- RL-optimized cooling rate adaptation
- Inter-cycle operation (active between Module 1 rounds)
- No measurement overhead during operation

**Theoretical Foundation:**
- Continuous Knill-Laflamme (CKL) conditions
- Jump operators: $L_{j,k} = \sqrt{\gamma_{j,k}} U_{j,k} P_j^{(-)}$
- Logical error scaling: $\Gamma_L \propto \gamma_{\text{phys}}^d / \gamma_{\text{cool}}^{2(d-1)}$

### 10.2 Module: Syndrome Detector (M9)

#### Technical Specification

| Parameter | Specification |
|-----------|---------------|
| **Module ID** | `SYND_DET_001` |
| **Latency** | ≤ 4 clock cycles |
| **Throughput** | 1 syndrome per clock |
| **Input Width** | 32-bit IQ pairs × N_stabilizers |
| **Output Width** | N_stabilizers × 2-bit syndrome |
| **Resource Est.** | ~2000 LUTs, 50 DSP slices |

#### 4.1.2 Functional Description

The Syndrome Detector module implements real-time stabilizer measurement by processing demodulated IQ signals from readout resonators. It computes the projection onto stabilizer eigenspaces:

$$P_j^{(\pm)} = \frac{I \pm S_j}{2}$$

For each stabilizer $S_j$, the module outputs a 2-bit syndrome indicating:
- `00`: $+1$ eigenspace (no defect)
- `01`: $-1$ eigenspace (defect present)
- `10`: Ambiguous (retry measurement)
- `11`: Error (invalid measurement)

#### 4.1.3 Architecture Diagram

```mermaid
flowchart TB
    subgraph INPUTS["Inputs"]
        IQ[IQ Data Stream]
        THRESH[Threshold Registers]
        EN[Enable Signal]
    end
    
    subgraph CORE["Core Logic"]
        direction TB
        MAG[Magnitude Calculator<br/>√(I² + Q²)]
        PHASE[Phase Calculator<br/>atan2(Q, I)]
        COMP[Threshold Comparators]
        CLASS[Eigenspace Classifier]
        VALID[Validity Checker]
    end
    
    subgraph OUTPUTS["Outputs"]
        SYND[Syndrome Vector]
        CONF[Confidence Scores]
        FLAG[Status Flags]
    end
    
    IQ --> MAG --> COMP
    IQ --> PHASE --> CLASS
    THRESH --> COMP
    COMP --> CLASS --> VALID
    EN --> VALID
    VALID --> SYND
    CLASS --> CONF
    VALID --> FLAG
```

#### 4.1.4 Configuration Parameters

```yaml
syndrome_detector:
  module_id: "SYND_DET_001"
  enabled: true
  
  input:
    num_stabilizers: 48  # For d=5 surface code
    iq_bit_width: 16
    sample_rate_hz: 1.0e9
    
  thresholds:
    magnitude_min: 0.1
    magnitude_max: 1.0
    phase_tolerance_rad: 0.1
    confidence_threshold: 0.95
    
  timing:
    integration_window_ns: 500
    dead_time_ns: 50
    max_latency_cycles: 4
    
  error_handling:
    retry_on_ambiguous: true
    max_retries: 3
    fallback_action: "use_previous"
```

#### 4.1.5 Product Requirements

| Requirement ID | Description | Priority |
|----------------|-------------|----------|
| SYND-REQ-001 | Shall detect all single-qubit X and Z errors | Critical |
| SYND-REQ-002 | Shall achieve ≥99.9% classification accuracy | Critical |
| SYND-REQ-003 | Shall complete processing within 4 clock cycles | Critical |
| SYND-REQ-004 | Shall support configurable threshold values | High |
| SYND-REQ-005 | Shall provide confidence scores for each syndrome | Medium |
| SYND-REQ-006 | Shall flag ambiguous measurements | High |

---

### 4.2 Module: Defect Weight Calculator (M11)

#### 4.2.1 Technical Specification

| Parameter | Specification |
|-----------|---------------|
| **Module ID** | `DEFECT_CALC_001` |
| **Latency** | ≤ 2 clock cycles |
| **Input** | Syndrome vector (N×2-bit) |
| **Output** | Defect weights, total weight |
| **Function** | Computes $v_j = \text{Tr}[P_j^{(-)} \rho]$ |

#### 4.2.2 Lyapunov Function Implementation

The module computes the total defect weight Lyapunov function:

$$V(t) = \sum_{j \in J} v_j(t)$$

Where each $v_j(t) = \text{Tr}[P_j^{(-)} \rho_t]$ represents the defect population for stabilizer $j$.

The decay rate is governed by:
$$\frac{dV}{dt} \leq -\Gamma_{\min} V(t)$$

Where $\Gamma_{\min} = \min_j \sum_k \gamma_{j,k}$.

#### 4.2.3 Architecture Diagram

```mermaid
flowchart TB
    subgraph INPUT["Syndrome Input"]
        SYND[Syndrome Vector<br/>N × 2-bit]
        WEIGHTS[Weight Coefficients<br/>from Config]
    end
    
    subgraph COMPUTE["Computation"]
        direction LR
        DECODE[Syndrome Decoder]
        MULT[Weight Multipliers<br/>Parallel N-way]
        TREE[Adder Tree]
        NORM[Normalizer]
    end
    
    subgraph OUTPUT["Output"]
        VJ[Per-Stabilizer Weights<br/>v_j array]
        VTOT[Total Weight V]
        DVDT[Rate Estimate dV/dt]
    end
    
    SYND --> DECODE --> MULT
    WEIGHTS --> MULT
    MULT --> TREE --> NORM
    DECODE --> VJ
    NORM --> VTOT
    VTOT --> DVDT
```

#### 4.2.4 Configuration Parameters

```yaml
defect_weight_calculator:
  module_id: "DEFECT_CALC_001"
  enabled: true
  
  parameters:
    num_stabilizers: 48
    weight_bit_width: 16
    accumulator_width: 32
    
  coefficients:
    # Per-stabilizer weight factors
    default_weight: 1.0
    custom_weights: null  # Optional: array of per-stabilizer weights
    
  lyapunov:
    enable_rate_estimation: true
    history_depth: 16
    smoothing_alpha: 0.1
    
  normalization:
    enable: true
    scale_factor: 1.0
```

---

### 4.3 Module: RL Policy Network (M14)

#### 4.3.1 Technical Specification

| Parameter | Specification |
|-----------|---------------|
| **Module ID** | `RL_POLICY_001` |
| **Network Architecture** | Quantized MLP or Decision Tree |
| **Input Dimension** | State vector (configurable) |
| **Output Dimension** | Action space (configurable) |
| **Inference Latency** | ≤ 10 clock cycles |
| **Precision** | INT8 quantized weights |

#### 4.3.2 RL Framework Integration

```mermaid
flowchart TB
    subgraph TRAINING["Training Phase (Host)"]
        ENV[Simulation Environment]
        AGENT[RL Agent<br/>PPO/SAC/DQN]
        BUFFER[Replay Buffer]
        OPT[Policy Optimizer]
    end
    
    subgraph DEPLOYMENT["Deployment Phase (FPGA)"]
        QUANT[Quantized Policy]
        INFER[Inference Engine]
        ACT[Action Selection]
    end
    
    subgraph ONLINE["Online Learning (Optional)"]
        EXP[Experience Collector]
        UPDATE[Policy Update]
    end
    
    ENV <--> AGENT
    AGENT --> BUFFER --> OPT
    OPT --> QUANT --> INFER --> ACT
    
    ACT -.-> EXP -.-> UPDATE -.-> QUANT
```

#### 4.3.3 Network Architecture (Configurable)

```mermaid
flowchart LR
    subgraph INPUT["Input Layer"]
        I1[Syndrome Vector]
        I2[Defect Weights]
        I3[History Features]
        I4[Time Features]
    end
    
    subgraph HIDDEN["Hidden Layers"]
        H1[Dense 64<br/>ReLU]
        H2[Dense 32<br/>ReLU]
        H3[Dense 16<br/>ReLU]
    end
    
    subgraph OUTPUT["Output Layer"]
        O1[Cooling Rates<br/>γ_j,k]
        O2[Action Logits]
        O3[Value Estimate]
    end
    
    I1 & I2 & I3 & I4 --> H1 --> H2 --> H3 --> O1 & O2 & O3
```

#### 4.3.4 Configuration Parameters

```yaml
rl_policy_network:
  module_id: "RL_POLICY_001"
  enabled: true
  
  architecture:
    type: "mlp"  # Options: mlp, decision_tree, lookup_table
    
    mlp_config:
      input_dim: 64
      hidden_layers: [64, 32, 16]
      output_dim: 16
      activation: "relu"
      output_activation: "softmax"
      
    quantization:
      weight_bits: 8
      activation_bits: 8
      use_batch_norm: false
      
  inference:
    max_latency_cycles: 10
    pipeline_stages: 3
    
  state_encoding:
    include_syndrome: true
    include_defect_weights: true
    include_history: true
    history_length: 4
    include_time_features: true
    
  action_space:
    type: "discrete"  # Options: discrete, continuous
    num_actions: 16
    action_mapping:
      0: { cooling_level: 0.0 }
      1: { cooling_level: 0.1 }
      # ... more mappings
      15: { cooling_level: 1.0 }
```

---

### 4.4 Module: Cooling Rate Calculator (M17)

#### 4.4.1 Technical Specification

| Parameter | Specification |
|-----------|---------------|
| **Module ID** | `COOL_RATE_001` |
| **Latency** | ≤ 2 clock cycles |
| **Input** | RL action, syndrome, constraints |
| **Output** | Per-stabilizer cooling rates $\gamma_{j,k}$ |
| **Range** | 0 to $\gamma_{\max}$ (configurable) |

#### 4.4.2 Rate Computation Logic

The module computes cooling rates satisfying the Balance condition:

$$\gamma_{\text{cool}} > \gamma_{\text{phys}}$$

And the Latency-Aware Threshold (Theorem 2):

$$\Delta S_{L,\text{cool}} \geq \sup_n \sum_{j=0}^{k_\ell - 1} \max\{\Delta S_{L,\text{err}}[n+j], 0\}$$

#### 4.4.3 Architecture Diagram

```mermaid
flowchart TB
    subgraph INPUTS["Inputs"]
        ACTION[RL Action<br/>Selected Level]
        SYND[Active Syndromes]
        PHYS[γ_phys Estimate]
        LIMITS[Hardware Limits]
    end
    
    subgraph COMPUTE["Rate Computation"]
        BASE[Base Rate Calculator]
        SCALE[Syndrome-Aware Scaling]
        MARGIN[Safety Margin Adder]
        CLAMP[Rate Limiter]
    end
    
    subgraph OUTPUT["Outputs"]
        RATES[γ_j,k Array<br/>Per-stabilizer Rates]
        POWER[Power Estimate]
        VALID[Validity Flag]
    end
    
    ACTION --> BASE
    SYND --> SCALE
    PHYS --> MARGIN
    LIMITS --> CLAMP
    
    BASE --> SCALE --> MARGIN --> CLAMP --> RATES
    CLAMP --> POWER
    CLAMP --> VALID
```

#### 4.4.4 Configuration Parameters

```yaml
cooling_rate_calculator:
  module_id: "COOL_RATE_001"
  enabled: true
  
  parameters:
    num_cooling_channels: 48
    rate_resolution_bits: 16
    
  constraints:
    gamma_min_hz: 1.0e3
    gamma_max_hz: 100.0e6
    gamma_phys_estimate_hz: 1.0e3
    safety_margin_factor: 1.5
    
  power_budget:
    max_total_power_watts: 1.0e-6
    per_channel_max_watts: 1.0e-7
    
  scaling:
    syndrome_weight_scaling: true
    defect_count_scaling: true
    adaptive_margin: true
    
  thermal:
    reservoir_temp_kelvin: 0.010
    landauer_efficiency: 0.8
```

---

### 4.5 Module: Waveform Generator (M18)

#### 4.5.1 Technical Specification

| Parameter | Specification |
|-----------|---------------|
| **Module ID** | `WAVE_GEN_001` |
| **Latency** | ≤ 4 clock cycles |
| **Channels** | Up to 64 independent channels |
| **Sample Rate** | 1 GSPS per channel |
| **Modulation** | AM, FM, PM, IQ modulation |

#### 4.5.2 Waveform Structure

```mermaid
flowchart LR
    subgraph PARAMS["Waveform Parameters"]
        FREQ[Frequency ω]
        AMP[Amplitude A]
        PHASE[Phase φ]
        ENV[Envelope E(t)]
    end
    
    subgraph GEN["Generation"]
        NCO[Numerically Controlled<br/>Oscillator]
        MULT[Amplitude Modulator]
        SHAPE[Envelope Shaper]
        MIX[IQ Mixer]
    end
    
    subgraph OUT["Output"]
        I_OUT[I Channel]
        Q_OUT[Q Channel]
    end
    
    FREQ --> NCO
    PHASE --> NCO
    NCO --> MIX
    AMP --> MULT --> MIX
    ENV --> SHAPE --> MIX
    MIX --> I_OUT & Q_OUT
```

#### 4.5.3 Configuration Parameters

```yaml
waveform_generator:
  module_id: "WAVE_GEN_001"
  enabled: true
  
  channels:
    num_channels: 48
    bits_per_sample: 16
    sample_rate_hz: 1.0e9
    
  nco:
    frequency_resolution_hz: 1.0
    phase_resolution_bits: 16
    dither_enable: true
    
  envelope:
    types: ["gaussian", "flat_top", "cosine", "custom"]
    default_type: "gaussian"
    rise_time_ns: 10
    fall_time_ns: 10
    
  pulse_library:
    enable_precomputed: true
    num_precomputed: 256
    memory_depth: 4096
    
  modulation:
    am_enable: true
    fm_enable: true
    pm_enable: true
    sideband_mode: "single"  # Options: single, double
```

---

### 4.6 Module: Lyapunov Function Monitor (M21)

#### 4.6.1 Technical Specification

| Parameter | Specification |
|-----------|---------------|
| **Module ID** | `LYAP_MON_001` |
| **Function** | Real-time Lyapunov function monitoring |
| **Update Rate** | Every syndrome measurement cycle |
| **Alarm Latency** | ≤ 1 clock cycle |

#### 4.6.2 Mathematical Foundation

The module monitors the Lyapunov function based on Lemma from the research:

$$V(\rho) = \sum_{j \in J} v_j(\rho) = \sum_{j \in J} \text{Tr}[P_j^{(-)} \rho]$$

With the expected decay:
$$\frac{dv_j}{dt} \leq -\Gamma_j v_j, \quad \Gamma_j = \sum_{k \in K_j} \gamma_{j,k}$$

And exponential bound:
$$V(t) \leq e^{-\Gamma_{\min} t} V(0)$$

#### 4.6.3 Monitoring Architecture

```mermaid
flowchart TB
    subgraph INPUTS["Inputs"]
        V_CURR[Current V(t)]
        V_HIST[Historical V buffer]
        GAMMA[Applied γ rates]
        TIME[Timestamp]
    end
    
    subgraph ANALYSIS["Analysis"]
        DECAY[Decay Rate Estimator<br/>dV/dt]
        EXPECT[Expected Decay<br/>-Γ_min × V]
        COMPARE[Comparator]
        TREND[Trend Analyzer]
    end
    
    subgraph ALERTS["Alert System"]
        THRESH[Threshold Checker]
        ANOMALY[Anomaly Detector]
        ALARM[Alarm Generator]
    end
    
    subgraph OUTPUT["Outputs"]
        METRICS[Performance Metrics]
        STATUS[System Status]
        ALERTS_OUT[Alert Signals]
    end
    
    V_CURR --> DECAY
    V_HIST --> DECAY --> COMPARE
    GAMMA --> EXPECT --> COMPARE
    V_CURR --> TREND
    TIME --> TREND
    
    COMPARE --> THRESH --> ANOMALY --> ALARM
    TREND --> ANOMALY
    
    DECAY --> METRICS
    THRESH --> STATUS
    ALARM --> ALERTS_OUT
```

#### 4.6.4 Configuration Parameters

```yaml
lyapunov_monitor:
  module_id: "LYAP_MON_001"
  enabled: true
  
  tracking:
    history_depth: 1024
    update_interval_ns: 1000
    smoothing_window: 16
    
  thresholds:
    v_max_warning: 0.1
    v_max_critical: 0.5
    decay_rate_min: 0.0  # Must be negative for stability
    decay_deviation_max: 0.2
    
  alarms:
    enable_v_threshold_alarm: true
    enable_decay_anomaly_alarm: true
    enable_trend_alarm: true
    alarm_hysteresis: 10
    
  diagnostics:
    log_all_measurements: false
    log_anomalies: true
    compute_confidence_intervals: true
```

---

### 4.7 Module: Liouvillian Calibrator (NEW)

#### 4.7.1 Technical Specification

| Parameter | Specification |
|-----------|---------------|
| **Module ID** | `LIOUV_CAL_001` |
| **Latency** | 5 clock cycles (calibration) |
| **Input** | Code distance d, base γ_phys |
| **Output** | Calibrated γ, thresholds, margins |
| **Function** | Auto-scale Lindblad rates for code distance |

#### 4.7.2 Lindblad Master Equation

The module calibrates dissipation rates for the Lindblad master equation:

$$\frac{d\rho}{dt} = -i[H, \rho] + \sum_k \gamma_k \left( L_k \rho L_k^\dagger - \frac{1}{2}\{L_k^\dagger L_k, \rho\} \right)$$

Where:
- $L_k$ are jump operators (LRO: $|2\rangle \to |1\rangle$, Cooling: $|1\rangle \to |0\rangle$)
- $\gamma_k$ are calibrated based on code distance $d$

#### 4.7.3 Scaling Laws

| Distance (d) | Stabilizers | γ Scaling | V_max Scaling |
|--------------|-------------|-----------|---------------|
| 3 | $d^2 - 1 = 8$ | $1 + 0.5\sqrt{3} \approx 1.87$ | $8/48 = 0.17$ |
| 5 | 24 | $\approx 2.12$ | $24/48 = 0.50$ |
| 7 | 48 | $\approx 2.32$ | $48/48 = 1.00$ |
| 9 | 80 | $2.50$ | $80/48 = 1.67$ |
| 11-17 | 120-288 | $2.66-3.06$ | $2.5-6.0$ |

#### 4.7.4 Configuration Parameters

```yaml
liouvillian_calibrator:
  module_id: "LIOUV_CAL_001"
  enabled: true
  
  code_parameters:
    distance: 7              # Supported: 3, 5, 7, 9, 11, 13, 15, 17
    stabilizer_type: "rotated_surface"
    
  scaling:
    gamma_base_multiplier: 1.0
    lro_to_cooling_ratio: 2.0   # γ_lro = 2 × γ_cool
    v_max_base: 1000
    decay_min_base: 100
    
  calibration:
    auto_recalibrate_on_distance_change: true
    recalibration_interval_ms: 0  # 0 = manual only
```

#### 4.7.5 Product Requirements

| Requirement ID | Description | Priority |
|----------------|-------------|----------|
| LIOUV-REQ-001 | Shall support code distances 3 to 17 | Critical |
| LIOUV-REQ-002 | Shall automatically scale γ to ensure CKL compliance | Critical |
| LIOUV-REQ-003 | Shall complete calibration within 5 clock cycles | High |
| LIOUV-REQ-004 | Calibrated γ_optimal > γ_phys always | Critical |

---

### 4.8 Module: Gate Synchronization Controller (NEW)

#### 4.8.1 Technical Specification

| Parameter | Specification |
|-----------|---------------|
| **Module ID** | `GATE_SYNC_001` |
| **Latency** | 1 clock cycle (decision) |
| **Function** | Mutual exclusion: gates vs cooling |
| **Interfaces** | External DQEC, strobe sync, cooling enable |

#### 4.8.2 Mutual Exclusion Principle

**Critical Constraint**: Dissipative cooling operations MUST NOT occur during:
- Gate operations (Clifford gates, T gates)
- Syndrome measurements
- Decoder processing

The module implements a state machine ensuring:
$$\gamma_{cool}(t) = 0 \quad \text{when} \quad \text{gate\_active} \lor \text{measurement\_active}$$

#### 4.8.3 State Diagram

```
       ┌──────────┐
       │   IDLE   │◄──────────────────┐
       └────┬─────┘                   │
            │                         │
   gate_active_i              !cooling_req
            │                         │
            ▼                         │
    ┌───────────────┐         ┌───────────────┐
    │ GATE_ACTIVE   │         │COOLING_WINDOW │ ◀── γ > 0 HERE ONLY
    │ (γ = 0)       │         │ (γ = γ_opt)   │
    └───────┬───────┘         └───────────────┘
            │
     !gate_active
            │
            ▼
    ┌───────────────┐
    │ GATE_COOLDOWN │ ◀── Post-gate delay (10 cycles default)
    └───────────────┘
```

#### 4.8.4 External DQEC Interface

```systemverilog
// Inputs from external DQEC/decoder
input  logic gate_active_i;        // Gate operation in progress
input  logic measurement_active_i;  // Syndrome measurement in progress
input  logic decoder_busy_i;        // External decoder (MWPM/UF) processing
input  logic dqec_valid_i;          // Decoder has correction ready
input  logic [N_STAB-1:0] dqec_correction_i;  // Correction bit mask

// Outputs
output logic cooling_allowed_o;     // Safe to apply cooling
output logic apply_correction_o;    // Apply DQEC correction now
```

#### 4.8.5 Configuration Parameters

```yaml
gate_sync_controller:
  module_id: "GATE_SYNC_001"
  enabled: true
  
  timing:
    post_gate_cooldown_cycles: 10
    measurement_dead_time_ns: 50
    
  stroboscopic:
    enable: true
    period_cycles: 1000
    external_sync: false
    
  dqec_integration:
    enable: true
    wait_for_decoder: true
    correction_timeout_cycles: 100
    
  safety:
    force_cooling_off_during_gates: true  # Non-negotiable
    assert_mutual_exclusion: true
```

#### 4.8.6 Product Requirements

| Requirement ID | Description | Priority |
|----------------|-------------|----------|
| GATE-REQ-001 | Shall guarantee γ=0 during all gate operations | Critical |
| GATE-REQ-002 | Shall support external DQEC decoder interface | High |
| GATE-REQ-003 | Shall provide stroboscopic sync capability | High |
| GATE-REQ-004 | Shall assert if mutual exclusion violated | Critical |
| GATE-REQ-005 | Configurable post-gate cooldown delay | Medium |

---

## 5. Reinforcement Learning Engine

### 5.1 RL System Architecture

```mermaid
flowchart TB
    subgraph ENVIRONMENT["TDAqEC Environment"]
        direction TB
        
        subgraph STATE_SPACE["State Space S"]
            S1[Syndrome Vector s ∈ {0,1}^N]
            S2[Defect Weights v ∈ R^N]
            S3[Lyapunov Value V ∈ R]
            S4[History Features h ∈ R^k]
            S5[Time Features τ ∈ R^m]
        end
        
        subgraph ACTION_SPACE["Action Space A"]
            A1[Cooling Rates γ ∈ R^N]
            A2[Discrete Actions a ∈ {1,...,K}]
        end
        
        subgraph DYNAMICS["Environment Dynamics"]
            D1[Lindblad Evolution<br/>dρ/dt = L(ρ)]
            D2[Noise Injection<br/>ε × N(ρ)]
            D3[Cooling Application<br/>γ × L_cool(ρ)]
        end
    end
    
    subgraph AGENT["RL Agent"]
        direction TB
        
        subgraph POLICY["Policy π(a|s)"]
            P1[Actor Network]
            P2[Critic Network]
        end
        
        subgraph LEARNING["Learning Algorithm"]
            L1[PPO / SAC / TD3]
            L2[Experience Replay]
            L3[Gradient Updates]
        end
    end
    
    STATE_SPACE --> AGENT
    AGENT --> ACTION_SPACE
    ACTION_SPACE --> DYNAMICS
    DYNAMICS --> STATE_SPACE
    DYNAMICS --> REWARD[Reward r(s,a)]
    REWARD --> LEARNING
```

### 5.2 State Representation

The RL agent observes a state vector $\mathbf{s}_t$ composed of:

```mermaid
flowchart LR
    subgraph RAW["Raw Observations"]
        R1[Syndrome bits<br/>N × 1]
        R2[IQ amplitudes<br/>N × 2]
        R3[Timestamps<br/>1 × 1]
    end
    
    subgraph DERIVED["Derived Features"]
        D1[Defect weights v_j<br/>N × 1]
        D2[Total weight V<br/>1 × 1]
        D3[Weight rate dV/dt<br/>1 × 1]
        D4[Syndrome history<br/>N × H]
        D5[Action history<br/>K × H]
    end
    
    subgraph ENCODED["Encoded State"]
        E1[Flattened state vector<br/>dim(S)]
    end
    
    R1 & R2 & R3 --> DERIVED
    D1 & D2 & D3 & D4 & D5 --> E1
```

### 5.3 Action Space Design

```yaml
action_space:
  # Discrete action space (default)
  discrete:
    enabled: true
    num_levels: 16
    
    levels:
      - id: 0
        cooling_multiplier: 0.0
        description: "No cooling"
      - id: 1
        cooling_multiplier: 0.1
        description: "Minimal cooling"
      # ... intermediate levels ...
      - id: 15
        cooling_multiplier: 1.5
        description: "Maximum cooling"
        
    per_stabilizer: false  # If true, action per stabilizer
    
  # Continuous action space (alternative)
  continuous:
    enabled: false
    dim: 48  # One per stabilizer
    bounds:
      low: 0.0
      high: 1.5
    
  # Hybrid action space
  hybrid:
    enabled: false
    discrete_actions: ["cooling_mode"]
    continuous_actions: ["cooling_strength"]
```

---

## 6. Reward Function Specification

### 6.1 Reward Function Overview

The reward function is designed to optimize for:
1. **Primary Objective**: Maximize logical state fidelity
2. **Secondary Objectives**: Minimize energy consumption, maintain stability
3. **Constraints**: Operate within hardware limits, ensure safety

### 6.2 Composite Reward Function

The total reward at time $t$ is:

$$R_t = w_F \cdot R_{\text{fidelity}} + w_V \cdot R_{\text{lyapunov}} + w_P \cdot R_{\text{power}} + w_S \cdot R_{\text{stability}} + R_{\text{bonus}} + R_{\text{penalty}}$$

#### 6.2.1 Fidelity Reward Component

$$R_{\text{fidelity}} = \text{Tr}[P_{\text{code}} \rho_t] = 1 - \sum_j v_j(t)$$

This directly measures the code-space probability, with higher values indicating better error correction.

#### 6.2.2 Lyapunov Reward Component

Based on the Lyapunov function decay:

$$R_{\text{lyapunov}} = \begin{cases}
+\alpha \cdot |\Delta V| & \text{if } \Delta V < 0 \text{ (decreasing)} \\
-\beta \cdot |\Delta V| & \text{if } \Delta V > 0 \text{ (increasing)} \\
+\epsilon & \text{if } \Delta V = 0 \text{ (stable)}
\end{cases}$$

Where $\Delta V = V(t) - V(t-1)$.

#### 6.2.3 Power Efficiency Reward

$$R_{\text{power}} = -\lambda_P \cdot \frac{P_t}{P_{\max}} = -\lambda_P \cdot \sum_{j,k} \gamma_{j,k}^2 \cdot c_{j,k}$$

Where $c_{j,k}$ are power coefficients for each cooling channel.

#### 6.2.4 Stability Reward

$$R_{\text{stability}} = \begin{cases}
+\sigma_1 & \text{if } \frac{dV}{dt} \leq -\Gamma_{\min} V \\
-\sigma_2 \cdot \left| \frac{dV}{dt} + \Gamma_{\min} V \right| & \text{otherwise}
\end{cases}$$

This rewards adherence to the expected Lyapunov decay rate.

### 6.3 Reward Architecture Diagram

```mermaid
flowchart TB
    subgraph INPUTS["Observation Inputs"]
        RHO[Density Matrix ρ<br/>or proxy]
        SYND[Syndrome Vector]
        GAMMA[Applied Cooling Rates]
        V_CURR[Current V(t)]
        V_PREV[Previous V(t-1)]
    end
    
    subgraph COMPONENTS["Reward Components"]
        direction TB
        
        subgraph FIDELITY["Fidelity Reward"]
            F1[Code Probability<br/>Tr(P_code ρ)]
            F2[Fidelity Score<br/>R_fid]
        end
        
        subgraph LYAPUNOV["Lyapunov Reward"]
            L1[ΔV Calculation]
            L2[Decay Direction]
            L3[Lyapunov Score<br/>R_lyap]
        end
        
        subgraph POWER["Power Reward"]
            P1[Power Calculation<br/>Σ γ²·c]
            P2[Normalized Power]
            P3[Power Penalty<br/>R_power]
        end
        
        subgraph STABILITY["Stability Reward"]
            ST1[Rate Estimation<br/>dV/dt]
            ST2[Expected Rate<br/>-Γ_min V]
            ST3[Deviation Score<br/>R_stab]
        end
    end
    
    subgraph MODIFIERS["Bonus/Penalty Modifiers"]
        B1[Perfect Syndrome Bonus<br/>+b if all v_j = 0]
        B2[Rapid Recovery Bonus<br/>+b if V → 0 fast]
        P4[Violation Penalty<br/>-p if constraints violated]
        P5[Oscillation Penalty<br/>-p if unstable]
    end
    
    subgraph OUTPUT["Total Reward"]
        WEIGHT[Weighted Sum<br/>w · R]
        CLIP[Reward Clipping]
        R_OUT[Final Reward R_t]
    end
    
    RHO --> F1 --> F2
    SYND --> F1
    V_CURR & V_PREV --> L1 --> L2 --> L3
    GAMMA --> P1 --> P2 --> P3
    V_CURR --> ST1
    L1 --> ST1 --> ST2 --> ST3
    
    F2 & L3 & P3 & ST3 --> WEIGHT
    B1 & B2 --> WEIGHT
    P4 & P5 --> WEIGHT
    WEIGHT --> CLIP --> R_OUT
```

### 6.4 Reward Normalization Framework

Proper reward normalization is **critical** for stable RL training. We implement a multi-stage normalization pipeline.

#### 6.4.1 Component-Level Normalization

Each reward component is normalized to $[-1, 1]$ before weighting:

$$\tilde{R}_i = \frac{R_i - \mu_i}{\sigma_i + \epsilon}$$

Where $\mu_i$ and $\sigma_i$ are running statistics computed via Welford's online algorithm.

#### 6.4.2 Normalization Architecture

```mermaid
flowchart TB
    subgraph RAW["Raw Reward Components"]
        R_FID[R_fidelity<br/>∈ [0, 1]]
        R_LYAP[R_lyapunov<br/>∈ (-∞, +∞)]
        R_PWR[R_power<br/>∈ [-P_max, 0]]
        R_STAB[R_stability<br/>∈ [-σ₂, σ₁]]
    end
    
    subgraph NORMALIZE["Per-Component Normalization"]
        N1[Min-Max Scale<br/>→ [0, 1]]
        N2[Running Z-Score<br/>→ μ=0, σ=1]
        N3[Bounded Scale<br/>→ [-1, 0]]
        N4[Tanh Squash<br/>→ [-1, 1]]
    end
    
    subgraph COMBINE["Weighted Combination"]
        WEIGHT[Weighted Sum<br/>Σ wᵢ R̃ᵢ]
        TOTAL_NORM[Total Normalization<br/>Running Z-Score]
    end
    
    subgraph OUTPUT["Final Output"]
        CLIP[Symmetric Clip<br/>[-R_max, R_max]]
        R_FINAL[Normalized Reward<br/>R̂_t]
    end
    
    R_FID --> N1 --> WEIGHT
    R_LYAP --> N2 --> WEIGHT
    R_PWR --> N3 --> WEIGHT
    R_STAB --> N4 --> WEIGHT
    WEIGHT --> TOTAL_NORM --> CLIP --> R_FINAL
```

#### 6.4.3 Mathematical Specification

**Fidelity Normalization** (already bounded):
$$\tilde{R}_{\text{fidelity}} = R_{\text{fidelity}} = \text{Tr}[P_{\text{code}} \rho_t] \in [0, 1]$$

**Lyapunov Normalization** (running statistics):
$$\tilde{R}_{\text{lyapunov}} = \text{tanh}\left(\frac{R_{\text{lyapunov}} - \mu_V}{\sigma_V + \epsilon}\right) \in [-1, 1]$$

**Power Normalization** (physical bounds):
$$\tilde{R}_{\text{power}} = \frac{R_{\text{power}}}{P_{\max}} = -\frac{\sum_{j,k} \gamma_{j,k}^2 \cdot c_{j,k}}{P_{\max}} \in [-1, 0]$$

**Stability Normalization** (soft boundaries):
$$\tilde{R}_{\text{stability}} = \text{tanh}\left(\frac{R_{\text{stability}}}{\sigma_{\text{scale}}}\right) \in [-1, 1]$$

**Total Reward Normalization**:
$$R_t^{\text{raw}} = \sum_i w_i \tilde{R}_i$$
$$\hat{R}_t = \text{clip}\left(\frac{R_t^{\text{raw}} - \mu_R(t)}{\sigma_R(t) + \epsilon}, -R_{\max}, R_{\max}\right)$$

### 6.5 Complete Reward Function Configuration

```yaml
reward_function:
  version: "3.0"
  description: "TDAqEC Normalized Composite Reward Function"
  
  # ============================================
  # NORMALIZATION CONFIGURATION (NEW)
  # ============================================
  normalization:
    enabled: true
    
    # Per-component normalization
    per_component:
      fidelity:
        method: "identity"  # Already in [0,1]
        bounds: [0.0, 1.0]
        
      lyapunov:
        method: "running_zscore_tanh"
        warmup_steps: 1000
        update_rate: 0.001  # EMA decay
        epsilon: 1.0e-8
        
      power:
        method: "physical_bounds"
        p_max_reference: 1.0  # Normalized to max power
        
      stability:
        method: "tanh_squash"
        scale: 1.0
        
    # Running statistics for total reward
    total_reward:
      method: "running_zscore"
      warmup_steps: 5000
      update_rate: 0.0001
      epsilon: 1.0e-8
      
      # Welford's algorithm for numerical stability
      algorithm: "welford"
      
    # Final clipping
    clipping:
      enabled: true
      symmetric: true
      r_max: 5.0  # Clip to [-5, 5]
      
    # Reward scaling for different algorithms
    algorithm_scaling:
      PPO:
        scale: 1.0
        advantage_normalization: true
      SAC:
        scale: 0.1  # SAC prefers smaller rewards
        entropy_scale: "auto"
      DQN:
        scale: 1.0
        
  # ============================================
  # COMPONENT WEIGHTS (normalized weights sum to 1)
  # ============================================
  weights:
    fidelity: 0.50      # 50% weight
    lyapunov: 0.25      # 25% weight
    power: 0.10         # 10% weight
    stability: 0.15     # 15% weight
    # Total: 1.0
    
    # Dynamic weight adjustment
    adaptive_weights:
      enabled: true
      method: "performance_based"
      
      # Increase fidelity weight if fidelity drops
      adjustment_rules:
        - condition: "fidelity < 0.99"
          adjust:
            fidelity: 0.70
            lyapunov: 0.15
            power: 0.05
            stability: 0.10
            
        - condition: "power > 0.8 * P_max"
          adjust:
            fidelity: 0.40
            lyapunov: 0.20
            power: 0.30
            stability: 0.10
            
  # ============================================
  # COMPONENT DEFINITIONS
  # ============================================
  components:
    fidelity:
      type: "code_probability"
      formula: "Tr(P_code * rho)"
      
      # Intrinsic reward shaping
      shaping:
        enabled: true
        type: "exponential_bonus"
        # R_shaped = R + bonus * exp(-k * (1 - fidelity))
        bonus: 0.5
        k: 10.0
        
    lyapunov:
      type: "delta_v_reward"
      
      parameters:
        alpha_decrease: 2.0    # Reward multiplier for V decrease
        beta_increase: 3.0     # Penalty multiplier for V increase
        epsilon_stable: 0.1    # Reward for V ≈ 0
        
      # Asymmetric treatment (penalize increase more)
      asymmetric_scaling:
        decrease_scale: 1.0
        increase_scale: 1.5  # 50% harsher penalty
        
    power:
      type: "quadratic_cost"
      formula: "-lambda * sum(gamma^2 * c) / P_max"
      
      parameters:
        lambda_coefficient: 1.0  # Before normalization
        power_coefficients: null  # Per-channel, null = uniform
        
      # Soft constraint penalty
      soft_constraint:
        enabled: true
        threshold: 0.8  # 80% of P_max
        penalty_type: "exponential"
        penalty_scale: 2.0
        
    stability:
      type: "lyapunov_rate_adherence"
      formula: "reward if dV/dt <= -Gamma_min * V else penalty"
      
      parameters:
        sigma_on_target: 0.5
        sigma_off_target: 1.0
        rate_tolerance: 0.1  # Fractional tolerance
        
  # ============================================
  # BONUS REWARDS (normalized to [0, 1] each)
  # ============================================
  bonuses:
    perfect_code_state:
      enabled: true
      normalized_value: 0.2  # Adds 0.2 to normalized reward
      threshold: 1.0e-6
      
    rapid_recovery:
      enabled: true
      normalized_value: 0.1
      time_window_steps: 10
      recovery_threshold: 0.9
      
    sustained_stability:
      enabled: true
      normalized_value: 0.05
      required_steps: 100
      
  # ============================================
  # PENALTY TERMS (normalized to [-1, 0] each)
  # ============================================
  penalties:
    power_violation:
      enabled: true
      normalized_value: -0.5  # Severe but bounded
      threshold: 1.0
      
    rate_violation:
      enabled: true
      normalized_value: -0.3
      max_rate: 1.5
      
    oscillation:
      enabled: true
      normalized_value: -0.2
      detection_window: 10
      oscillation_threshold: 3
      
    timeout:
      enabled: true
      normalized_value: -1.0  # Maximum penalty
      max_steps_to_recovery: 1000
      
  # ============================================
  # REWARD SHAPING (preserves optimal policy)
  # ============================================
  shaping:
    enable_potential_shaping: true
    
    # Potential function: Φ(s) = -V(s)
    # Shaped reward: R' = R + γΦ(s') - Φ(s)
    potential_function:
      type: "negative_lyapunov"
      formula: "-V(rho)"
      scale: 1.0
      
    gamma_discount: 0.99
    
  # ============================================
  # INTRINSIC MOTIVATION (exploration bonus)
  # ============================================
  intrinsic_motivation:
    enabled: true
    
    methods:
      - type: "state_entropy"
        weight: 0.01
        decay: 0.9999  # Anneal over time
        
      - type: "prediction_error"
        weight: 0.005
        normalize: true
        
  # ============================================
  # SPARSE/DENSE MODE
  # ============================================
  reward_mode: "dense"
  sparse_threshold: 0.01
  
  # ============================================
  # DEBUGGING & MONITORING
  # ============================================
  monitoring:
    log_components: true
    log_normalization_stats: true
    log_frequency: 100
    
    alerts:
      - condition: "abs(raw_reward) > 100"
        action: "warn"
        message: "Unnormalized reward spike detected"
        
      - condition: "sigma_R < 0.01"
        action: "warn"
        message: "Reward variance collapse"
```

### 6.6 Normalization Statistics Tracker

```yaml
normalization_tracker:
  # Per-component statistics
  components:
    fidelity:
      count: 0
      mean: 0.0
      variance: 0.0
      min_observed: 1.0
      max_observed: 0.0
      
    lyapunov:
      count: 0
      mean: 0.0
      M2: 0.0  # For Welford's algorithm
      
    power:
      # Fixed bounds, no tracking needed
      
    stability:
      count: 0
      mean: 0.0
      M2: 0.0
      
  # Total reward statistics
  total:
    count: 0
    mean: 0.0
    M2: 0.0
    
  # Update function (Welford's online algorithm)
  update_algorithm: |
    def update_stats(stats, new_value):
        stats.count += 1
        delta = new_value - stats.mean
        stats.mean += delta / stats.count
        delta2 = new_value - stats.mean
        stats.M2 += delta * delta2
        stats.variance = stats.M2 / stats.count if stats.count > 1 else 0
```

### 6.7 Advanced Reward Features

#### 6.7.1 Curriculum Learning Schedule

```yaml
curriculum:
  enabled: true
  
  stages:
    - name: "basic_cooling"
      steps: 100000
      noise_level: 0.001
      reward_weights:
        fidelity: 1.0
        power: 0.0
        
    - name: "power_aware"
      steps: 200000
      noise_level: 0.005
      reward_weights:
        fidelity: 1.0
        power: 0.05
        
    - name: "full_complexity"
      steps: 500000
      noise_level: 0.01
      reward_weights:
        fidelity: 1.0
        lyapunov: 0.5
        power: 0.1
        stability: 0.3
        
    - name: "robustness"
      steps: 1000000
      noise_level: "variable"
      noise_range: [0.001, 0.05]
      reward_weights:
        fidelity: 1.0
        lyapunov: 0.5
        power: 0.1
        stability: 0.3
```

#### 6.7.2 Multi-Objective Reward

```yaml
multi_objective:
  enabled: false
  
  objectives:
    - name: "fidelity"
      maximize: true
      
    - name: "power"
      maximize: false
      
    - name: "latency"
      maximize: false
      
  scalarization:
    method: "weighted_sum"  # Options: weighted_sum, chebyshev, epsilon_constraint
    weights: [0.7, 0.2, 0.1]
```

---

## 7. Configuration System

### 7.1 Configuration Hierarchy

```mermaid
flowchart TB
    subgraph CONFIG_SYSTEM["Configuration System"]
        direction TB
        
        subgraph GLOBAL["Global Configuration"]
            G1[system_config.yaml]
            G2[Default parameters]
            G3[Version info]
        end
        
        subgraph HARDWARE["Hardware Configuration"]
            H1[fpga_config.yaml]
            H2[Clock domains]
            H3[Pin assignments]
            H4[Resource constraints]
        end
        
        subgraph MODULES["Module Configurations"]
            M1[syndrome_config.yaml]
            M2[cooling_config.yaml]
            M3[rl_config.yaml]
            M4[monitoring_config.yaml]
        end
        
        subgraph QEC["QEC Code Configuration"]
            Q1[code_config.yaml]
            Q2[Stabilizer definitions]
            Q3[Logical operators]
        end
        
        subgraph RUNTIME["Runtime Configuration"]
            R1[runtime_config.yaml]
            R2[Operating modes]
            R3[Safety limits]
        end
    end
    
    GLOBAL --> HARDWARE --> MODULES --> QEC --> RUNTIME
    
    subgraph LOADER["Configuration Loader"]
        L1[YAML Parser]
        L2[Schema Validator]
        L3[Default Merger]
        L4[Config Distributor]
    end
    
    CONFIG_SYSTEM --> LOADER
```

### 7.2 Master Configuration File

```yaml
# master_config.yaml
# TDAqEC FPGA Firmware Master Configuration
# Version: 1.0.0

meta:
  version: "1.0.0"
  description: "TDAqEC FPGA Configuration"
  author: "TDAqEC Team"
  created: "2024-12-01"
  modified: "2024-12-04"

# Include other configuration files
includes:
  - path: "configs/system_config.yaml"
  - path: "configs/fpga_config.yaml"
  - path: "configs/code_config.yaml"
  - path: "configs/syndrome_config.yaml"
  - path: "configs/cooling_config.yaml"
  - path: "configs/rl_config.yaml"
  - path: "configs/monitoring_config.yaml"
  - path: "configs/runtime_config.yaml"

# Override specific parameters
overrides:
  system:
    debug_mode: false
    simulation_mode: false
```

### 7.3 System Configuration

```yaml
# configs/system_config.yaml
system:
  name: "TDAqEC_FPGA_v1"
  description: "Thermodynamic Dissipative Autonomous QEC Firmware"
  
  # Operating modes
  modes:
    available: ["standalone", "hosted", "hybrid", "simulation"]
    default: "hosted"
    
  # Clock configuration
  clocks:
    main_clock_hz: 500.0e6
    dsp_clock_hz: 500.0e6
    adc_clock_hz: 1.0e9
    dac_clock_hz: 1.0e9
    slow_clock_hz: 100.0e6
    
  # Memory configuration
  memory:
    config_memory_kb: 64
    waveform_memory_kb: 256
    experience_buffer_kb: 128
    telemetry_buffer_kb: 32
    
  # Communication
  communication:
    host_interface: "pcie_gen3_x4"
    control_interface: "axi4_lite"
    data_interface: "axi4_stream"
    
  # Timing
  timing:
    max_latency_ns: 100
    target_latency_ns: 50
    jitter_tolerance_ns: 1
    
  # Logging
  logging:
    level: "info"  # Options: debug, info, warning, error
    destinations: ["uart", "host", "buffer"]
    buffer_size_entries: 4096
```

### 7.4 QEC Code Configuration

```yaml
# configs/code_config.yaml
qec_code:
  # Code type selection
  type: "surface_code"  # Options: surface_code, repetition_code, steane_code, custom
  
  # Surface code parameters
  surface_code:
    distance: 5
    layout: "rotated"  # Options: rotated, standard
    boundary: "planar"  # Options: planar, toric
    
    # Derived parameters (auto-calculated)
    num_data_qubits: null      # d² for rotated
    num_ancilla_qubits: null   # d²-1 for rotated
    num_x_stabilizers: null
    num_z_stabilizers: null
    
  # Stabilizer definitions
  stabilizers:
    auto_generate: true
    custom_definitions: null  # Array of custom stabilizer defs
    
    # Generator format (if auto_generate: false)
    format: "pauli_string"  # Options: pauli_string, qubit_list, matrix
    
  # Logical operators
  logical_operators:
    X_L: null  # Auto-generated or custom
    Z_L: null
    
  # Error model for simulation/training
  error_model:
    type: "depolarizing"  # Options: depolarizing, biased, custom
    
    depolarizing:
      p_error: 0.001
      
    biased:
      p_x: 0.001
      p_y: 0.0001
      p_z: 0.001
      
    thermal:
      T1_us: 100
      T2_us: 80
      T_reservoir_mK: 10
```

### 7.5 RL Configuration

```yaml
# configs/rl_config.yaml
reinforcement_learning:
  enabled: true
  
  # Algorithm selection
  algorithm:
    name: "PPO"  # Options: PPO, SAC, TD3, DQN, A2C
    
    ppo:
      learning_rate: 3.0e-4
      clip_ratio: 0.2
      value_loss_coef: 0.5
      entropy_coef: 0.01
      max_grad_norm: 0.5
      gae_lambda: 0.95
      num_epochs: 10
      batch_size: 64
      
    sac:
      learning_rate: 3.0e-4
      tau: 0.005
      gamma: 0.99
      alpha: 0.2
      automatic_entropy_tuning: true
      
  # Network architecture
  network:
    policy:
      type: "mlp"
      hidden_sizes: [256, 128, 64]
      activation: "relu"
      output_activation: "tanh"
      
    value:
      type: "mlp"
      hidden_sizes: [256, 128, 64]
      activation: "relu"
      
    shared_backbone: false
    
  # Training configuration
  training:
    total_timesteps: 1000000
    eval_frequency: 10000
    save_frequency: 50000
    log_frequency: 1000
    
    # Environment settings
    num_envs: 8
    max_episode_steps: 1000
    
    # Normalization
    normalize_observations: true
    normalize_rewards: true
    
  # FPGA deployment
  deployment:
    quantization:
      enabled: true
      weight_bits: 8
      activation_bits: 8
      
    optimization:
      prune_weights: true
      prune_threshold: 0.01
      fuse_layers: true
      
    verification:
      compare_with_float: true
      max_error_tolerance: 0.01
      
  # State encoding
  state:
    include:
      - syndrome_vector
      - defect_weights
      - total_defect_weight
      - defect_weight_history
      - action_history
      - time_since_last_error
      
    history_length: 8
    normalization: "running_mean_std"
    
  # Action space
  action:
    type: "discrete"
    num_actions: 16
    
  # Reward (reference to reward config)
  reward:
    config_file: "configs/reward_config.yaml"
```

### 7.6 Runtime Configuration

```yaml
# configs/runtime_config.yaml
runtime:
  # Operating mode
  mode: "active"  # Options: idle, calibration, active, gate_mode, diagnostic
  
  # Safety limits
  safety:
    enabled: true
    
    power:
      max_total_mw: 1.0
      max_per_channel_uw: 100.0
      
    thermal:
      max_temp_mk: 20
      warning_temp_mk: 15
      
    timing:
      max_latency_ns: 200
      watchdog_timeout_us: 100
      
    error_handling:
      max_consecutive_errors: 100
      action_on_error: "reduce_cooling"  # Options: stop, reduce_cooling, reset
      
  # Performance targets
  targets:
    fidelity_threshold: 0.999
    max_defect_weight: 0.01
    decay_rate_target: -1.0e6
    
  # Calibration
  calibration:
    auto_calibrate: true
    calibration_interval_s: 3600
    calibration_mode: "background"  # Options: background, foreground
    
  # Telemetry
  telemetry:
    enabled: true
    sample_rate_hz: 1000
    
    metrics:
      - name: "code_fidelity"
        enabled: true
        
      - name: "defect_weight"
        enabled: true
        
      - name: "cooling_power"
        enabled: true
        
      - name: "latency"
        enabled: true
        
  # Experiment control
  experiment:
    enable_external_trigger: true
    trigger_input: "gpio_0"
    enable_timestamping: true
    time_source: "internal"  # Options: internal, external, ptp
```

---

## 8. Interface Specifications

### 8.1 Host-FPGA Communication Interface

```mermaid
sequenceDiagram
    participant Host
    participant PCIe
    participant FPGA
    participant Config
    participant RL
    participant Telemetry
    
    Host->>PCIe: Initialize Connection
    PCIe->>FPGA: Establish DMA Channels
    FPGA-->>Host: ACK + Capabilities
    
    Host->>Config: Load Configuration
    Config->>FPGA: Apply Settings
    FPGA-->>Host: Config ACK
    
    Host->>RL: Upload Policy Weights
    RL->>FPGA: Program Network
    FPGA-->>Host: Policy ACK
    
    loop Real-time Operation
        FPGA->>Telemetry: Collect Metrics
        Telemetry->>Host: Stream Data (DMA)
        Host->>RL: Policy Update (optional)
        RL->>FPGA: Hot-swap Weights
    end
```

### 8.2 Register Map

```yaml
register_map:
  base_address: 0x00000000
  
  control_registers:
    - name: "CTRL_STATUS"
      offset: 0x0000
      width: 32
      access: "RW"
      fields:
        - name: "enable"
          bits: [0]
        - name: "mode"
          bits: [3, 1]
        - name: "reset"
          bits: [4]
        - name: "calibrate"
          bits: [5]
          
    - name: "SYNDROME_STATUS"
      offset: 0x0004
      width: 32
      access: "RO"
      fields:
        - name: "syndrome_valid"
          bits: [0]
        - name: "defect_count"
          bits: [15, 8]
        - name: "last_syndrome"
          bits: [31, 16]
          
    - name: "RL_STATUS"
      offset: 0x0008
      width: 32
      access: "RO"
      fields:
        - name: "policy_loaded"
          bits: [0]
        - name: "inference_active"
          bits: [1]
        - name: "last_action"
          bits: [15, 8]
          
  parameter_registers:
    - name: "GAMMA_COOL_0"
      offset: 0x0100
      width: 32
      access: "RW"
      description: "Cooling rate for stabilizer 0"
      # ... more gamma registers
      
  telemetry_registers:
    - name: "FIDELITY"
      offset: 0x0200
      width: 32
      access: "RO"
      format: "fixed_point_16_16"
      
    - name: "DEFECT_WEIGHT"
      offset: 0x0204
      width: 32
      access: "RO"
      format: "fixed_point_16_16"
```

---

## 9. Performance Requirements

### 9.1 Latency Requirements

| Path | Target | Maximum | Measured |
|------|--------|---------|----------|
| ADC → Syndrome Detection | 20 ns | 30 ns | TBD |
| Syndrome → RL Inference | 20 ns | 30 ns | TBD |
| RL Inference → Action | 20 ns | 30 ns | TBD |
| Action → DAC Output | 10 ns | 20 ns | TBD |
| **Total Loop Latency** | **50 ns** | **100 ns** | TBD |

### 9.2 Throughput Requirements

| Metric | Requirement |
|--------|-------------|
| Syndrome Processing Rate | ≥ 1 MHz |
| RL Inference Rate | ≥ 1 MHz |
| Cooling Updates | ≥ 1 MHz |
| Telemetry Streaming | ≥ 100 kHz |

### 9.3 Resource Utilization Targets

```yaml
resource_targets:
  fpga_model: "Xilinx Ultrascale+ VU9P"
  
  utilization:
    luts:
      target: 60%
      maximum: 80%
      
    registers:
      target: 40%
      maximum: 60%
      
    bram:
      target: 50%
      maximum: 70%
      
    dsp:
      target: 40%
      maximum: 60%
      
    io:
      target: 30%
      maximum: 50%
```

---

## 10. Verification & Validation

### 10.1 Test Architecture

```mermaid
flowchart TB
    subgraph UNIT["Unit Tests"]
        U1[Syndrome Detector Tests]
        U2[RL Network Tests]
        U3[Waveform Generator Tests]
        U4[Configuration Parser Tests]
    end
    
    subgraph INTEGRATION["Integration Tests"]
        I1[DSP Pipeline Tests]
        I2[RL-Cooling Loop Tests]
        I3[Host Communication Tests]
    end
    
    subgraph SYSTEM["System Tests"]
        S1[Full Loop Latency Tests]
        S2[Fidelity Benchmark Tests]
        S3[Power Consumption Tests]
        S4[Stress Tests]
    end
    
    subgraph HIL["Hardware-in-Loop"]
        H1[FPGA-Simulator Loop]
        H2[Full Hardware Tests]
    end
    
    UNIT --> INTEGRATION --> SYSTEM --> HIL
```

### 10.2 Validation Metrics

Based on the theoretical predictions from the research papers:

| Metric | Expected Behavior | Validation Method |
|--------|-------------------|-------------------|
| Defect Decay | $V(t) \leq e^{-\Gamma_{\min} t} V(0)$ | Time-series analysis |
| Spectral Gap Scaling | $\Delta \propto \gamma$ | Eigenvalue extraction |
| Steady-State Leakage | $\mathcal{O}(\varepsilon/\gamma)$ | Sweep noise vs cooling |
| Logical Error Rate | $\Gamma_L \propto \gamma_{\text{phys}}^d / \gamma_{\text{cool}}^{2(d-1)}$ | Long-time simulation |

### 10.3 CKL Compliance and Theory-to-Firmware Mapping

This subsection makes the link between the CKL / syndrome-activated cooling theorems and concrete firmware signals, registers, and configuration parameters.

#### 10.3.1 Parameter Mapping

| Theoretical Quantity | Meaning | Firmware Representation |
|----------------------|---------|-------------------------|
| $\gamma_{\text{phys}}$ | Physical error rate per qubit | Estimated from calibration experiments, stored in `physics_model.gamma_phys_hat` in `code_config.yaml` and exposed via telemetry register `GAMMA_PHYS_EST` |
| $\gamma_{\text{cool}}$ | Net cooling rate per stabilizer | Derived from waveform amplitude/duration, stored in `cooling_config.yaml` as `cooling.channels[j].gamma_nominal`, with effective rate estimate in `GAMMA_COOL_EST_j` telemetry registers |
| $\varepsilon$ | Perturbative noise strength | Configured in `sim2real.domain_randomization.parameters.gamma_phys` and monitored as deviation between predicted and measured V(t) in Lyapunov monitor |
| $\Delta$ | Liouvillian spectral gap | Estimated from V(t) relaxation experiments; value stored in `monitoring_config.yaml` as `spectral_gap_target` and reported via `SPECTRAL_GAP_EST` |
| $d$ | Code distance | Defined in `code_config.yaml` (`code.distance`) and used to set RL curriculum stages and reward scaling |

#### 10.3.2 CKL Conditions as Firmware Invariants

We interpret the three CKL conditions as the following **run-time invariants**:

- **Symmetry (QND-in-Code)**  
  - *Theory*: Jump operators $L_{j,k}$ must not take states out of the code when no defect is present.  
  - *Firmware*: For any code-space state (all syndromes `0`), the induced action from RL and cooling must satisfy:
    - `cooling_rates[j] = 0` for all j such that `syndrome[j] = 0` (no spurious cooling).  
    - Pulse templates `U_{j,k}` must commute with encoded logical operators (verified offline via simulation).

- **Balance (Gapped Return)**  
  - *Theory*: Net cooling must dominate physical noise: $\gamma_{\text{cool}} > \gamma_{\text{phys}} + \delta$.  
  - *Firmware invariant*:
    - For each stabilizer j, the configuration must satisfy:
      $\sum_k \gamma_{j,k}^{\text{nominal}} \ge (1 + m_\gamma) \cdot \gamma_{\text{phys}}^{\text{est}}$
      where `m_gamma` is a configurable safety margin.
    - Enforced by a **CKL balance checker** in the configuration loader: configurations violating this are rejected.

- **Survival (Logical Error Suppression)**  
  - *Theory*: Logical error rate scales as $\Gamma_L \propto \gamma_{\text{phys}}^d / \gamma_{\text{cool}}^{2(d-1)}$.  
  - *Firmware target*:
    - During long-running experiments, estimate an effective logical error rate $\Gamma_L^{\text{meas}}$ from repeated logical state tomography and ensure
      $\Gamma_L^{\text{meas}} \le (1 + \epsilon_L) \cdot C \cdot \frac{(\gamma_{\text{phys}}^{\text{est}})^d}{(\gamma_{\text{cool}}^{\text{eff}})^{2(d-1)}}$
      where C is a code-dependent constant and $\epsilon_L$ is a tolerance.

#### 10.3.3 CKL Compliance Configuration

```yaml
# configs/ckl_compliance.yaml
ckl_compliance:
  enabled: true

  # Safety margins
  margins:
    balance_margin_m_gamma: 0.2   # Require γ_cool ≥ (1+0.2) * γ_phys
    leakage_tolerance_epsL: 0.1   # 10% tolerance on logical rate bound

  # Symmetry checks
  symmetry:
    forbid_cooling_in_code_space: true
    # If all syndromes zero, clamp γ_j,k to 0 unless in diagnostic mode
    allow_diagnostic_mode: true

  # Balance checks
  balance:
    enforce_at_load_time: true
    enforce_at_runtime: true

    # Load-time: verify nominal config
    load_time:
      require_gamma_cool_gt_gamma_phys: true

    # Runtime: use estimates from telemetry
    runtime:
      gamma_phys_source: "telemetry.GAMMA_PHYS_EST"
      gamma_cool_source: "telemetry.GAMMA_COOL_EST"
      check_interval_s: 60
      violation_action: "reduce_cooling"  # Options: alert_only, reduce_cooling, switch_to_fallback

  # Survival / Lyapunov checks
  survival:
    monitor_v_decay: true
    min_decay_rate_gamma_min: 1.0e6
    tolerance_fraction: 0.1  # Allow 10% slower than theoretical

    # Use Lyapunov monitor to estimate Γ_min and empirical decay
    lyapunov_monitor_signals:
      v_current: "telemetry.defect_weight"
      dv_dt: "telemetry.decay_rate"

    # Actions on violation
    actions_on_violation:
      - alert_operator: true
      - enable_more_aggressive_cooling: true
      - log_event: true

  # Integration with RL
  rl_integration:
    # Penalize policies that frequently drive system into CKL-violating region
    add_reward_penalty_on_violation: true
    penalty_weight: 1.0

    # Disallow promotion of any policy that violates CKL checks during canary
    block_policy_promotion_if_violations: true
```

---

## 11. Module-Specific Technical Specifications and Product Requirements

### 11.1 ADC Interface Module (M1)

#### Technical Specification

| Parameter | Value |
|-----------|-------|
| **Module ID** | `ADC_IF_001` |
| **ADC Resolution** | 12-16 bits |
| **Sample Rate** | 1-4 GSPS |
| **Channels** | 2-8 (IQ pairs) |
| **Interface** | JESD204B/C |
| **Latency** | ≤ 2 clock cycles |

#### Architecture

```mermaid
flowchart LR
    subgraph PHYSICAL["Physical Layer"]
        JESD[JESD204B/C<br/>Deserializer]
        ALIGN[Lane Alignment]
    end
    
    subgraph PROCESS["Processing"]
        DEFRAME[Deframer]
        REORDER[Sample Reorder]
        SYNC[Clock Domain<br/>Crossing]
    end
    
    subgraph OUTPUT["Output"]
        FIFO[Output FIFO]
        STREAM[AXI-Stream Out]
    end
    
    JESD --> ALIGN --> DEFRAME --> REORDER --> SYNC --> FIFO --> STREAM
```

#### Configuration

```yaml
adc_interface:
  module_id: "ADC_IF_001"
  
  physical:
    protocol: "jesd204c"
    lanes: 8
    line_rate_gbps: 16.0
    
  sampling:
    resolution_bits: 14
    sample_rate_gsps: 2.0
    
  synchronization:
    sync_mode: "subclass_1"
    sysref_mode: "continuous"
    
  calibration:
    enable_offset_correction: true
    enable_gain_correction: true
    calibration_interval_ms: 1000
```

#### Product Requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| ADC-REQ-001 | Shall support JESD204B/C interface | Critical |
| ADC-REQ-002 | Shall achieve ≤ 2 cycle latency | Critical |
| ADC-REQ-003 | Shall support dynamic reconfiguration | Medium |
| ADC-REQ-004 | Shall provide error detection/reporting | High |

---

### 11.2 Digital Signal Processing Module (M5-M7)

#### Technical Specification

| Parameter | Value |
|-----------|-------|
| **Module ID** | `DSP_CORE_001` |
| **DDC Channels** | Up to 64 |
| **Filter Taps** | 32-128 per channel |
| **Arithmetic** | 18-bit fixed point |
| **Pipeline Depth** | 14 cycles total |

#### Architecture

```mermaid
flowchart TB
    subgraph DDC["Digital Downconversion"]
        NCO[NCO<br/>Per-channel]
        MIXER[Complex Mixer]
        CIC[CIC Decimator]
    end
    
    subgraph FILTER["Matched Filtering"]
        FIR[Polyphase FIR<br/>Bank]
        COMP[Compensation<br/>Filter]
    end
    
    subgraph DEMOD["Demodulation"]
        MAG[Magnitude]
        PHASE[Phase]
        DISC[Discriminator]
    end
    
    NCO --> MIXER --> CIC --> FIR --> COMP --> MAG & PHASE --> DISC
```

#### Configuration

```yaml
dsp_core:
  module_id: "DSP_CORE_001"
  
  ddc:
    num_channels: 48
    nco_resolution_bits: 32
    decimation_factor: 10
    
  filter:
    type: "polyphase_fir"
    num_taps: 64
    coefficient_width: 18
    enable_adaptive: false
    
  demodulation:
    mode: "magnitude_phase"
    averaging_length: 16
    
  resource_sharing:
    dsp_multiplexing: 4
    memory_sharing: true
```

#### Product Requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| DSP-REQ-001 | Shall process all channels in parallel | Critical |
| DSP-REQ-002 | Shall support runtime filter coefficient updates | High |
| DSP-REQ-003 | Shall maintain phase coherence across channels | Critical |
| DSP-REQ-004 | Shall provide SNR ≥ 60 dB | High |

---

### 11.3 Pulse Sequencer Module (M19)

#### Technical Specification

| Parameter | Value |
|-----------|-------|
| **Module ID** | `PULSE_SEQ_001` |
| **Sequence Depth** | 4096 instructions |
| **Timing Resolution** | 1 ns |
| **Conditional Branching** | Yes |
| **Real-time Triggers** | 8 inputs |

#### Architecture

```mermaid
flowchart TB
    subgraph CONTROL["Sequence Control"]
        PC[Program Counter]
        FETCH[Instruction Fetch]
        DECODE[Instruction Decode]
        BRANCH[Branch Logic]
    end
    
    subgraph TIMING["Timing Engine"]
        TIMER[Master Timer]
        COMPARE[Compare Units]
        TRIGGER[Trigger Handler]
    end
    
    subgraph EXEC["Execution"]
        WAVE_SEL[Waveform Select]
        PARAM[Parameter Update]
        OUTPUT[Output Control]
    end
    
    PC --> FETCH --> DECODE --> BRANCH
    BRANCH --> PC
    DECODE --> EXEC
    TIMER --> COMPARE --> TRIGGER --> BRANCH
    DECODE --> WAVE_SEL & PARAM --> OUTPUT
```

#### Instruction Set

```yaml
instruction_set:
  opcodes:
    - name: "PLAY"
      description: "Play waveform on channel"
      fields: [channel, waveform_id, duration]
      
    - name: "WAIT"
      description: "Wait for specified time"
      fields: [duration_ns]
      
    - name: "WAIT_TRIG"
      description: "Wait for trigger"
      fields: [trigger_mask, timeout]
      
    - name: "SET_FREQ"
      description: "Set channel frequency"
      fields: [channel, frequency]
      
    - name: "SET_AMP"
      description: "Set channel amplitude"
      fields: [channel, amplitude]
      
    - name: "BRANCH"
      description: "Conditional branch"
      fields: [condition, target_addr]
      
    - name: "LOOP"
      description: "Loop with counter"
      fields: [count, target_addr]
      
    - name: "CALL"
      description: "Call subroutine"
      fields: [target_addr]
      
    - name: "RET"
      description: "Return from subroutine"
      fields: []
```

#### Configuration

```yaml
pulse_sequencer:
  module_id: "PULSE_SEQ_001"
  
  memory:
    instruction_depth: 4096
    waveform_slots: 256
    
  timing:
    resolution_ns: 1
    max_duration_us: 1000000
    
  triggers:
    num_inputs: 8
    debounce_ns: 10
    
  branching:
    max_nesting_depth: 8
    max_loop_iterations: 65536
```

#### Product Requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| SEQ-REQ-001 | Shall execute instructions with 1 ns resolution | Critical |
| SEQ-REQ-002 | Shall support real-time conditional branching | Critical |
| SEQ-REQ-003 | Shall allow runtime sequence updates | High |
| SEQ-REQ-004 | Shall provide deterministic timing | Critical |

---

### 11.4 Safety Interlock Module (M20)

#### Technical Specification

| Parameter | Value |
|-----------|-------|
| **Module ID** | `SAFETY_001` |
| **Response Time** | ≤ 10 ns |
| **Monitored Parameters** | 16 |
| **Action Outputs** | 8 |
| **Watchdog Timeout** | Configurable |

#### Architecture

```mermaid
flowchart TB
    subgraph MONITORS["Parameter Monitors"]
        PWR[Power Monitor]
        TEMP[Temperature Monitor]
        RATE[Rate Monitor]
        TIMING[Timing Monitor]
    end
    
    subgraph LOGIC["Safety Logic"]
        THRESH[Threshold<br/>Comparators]
        COMB[Combinatorial<br/>Logic]
        FSM[Safety FSM]
    end
    
    subgraph ACTIONS["Safety Actions"]
        DISABLE[Output Disable]
        REDUCE[Power Reduction]
        ALERT[Alert Generation]
        LOG[Event Logging]
    end
    
    subgraph WATCHDOG["Watchdog System"]
        WDT[Watchdog Timer]
        KICK[Kick Logic]
        RESET[Reset Generator]
    end
    
    PWR & TEMP & RATE & TIMING --> THRESH --> COMB --> FSM
    FSM --> DISABLE & REDUCE & ALERT & LOG
    WDT --> RESET
    KICK --> WDT
```

#### Configuration

```yaml
safety_interlock:
  module_id: "SAFETY_001"
  
  monitors:
    power:
      enabled: true
      warning_threshold_uw: 80
      critical_threshold_uw: 100
      
    temperature:
      enabled: true
      warning_threshold_mk: 15
      critical_threshold_mk: 20
      
    cooling_rate:
      enabled: true
      max_rate_hz: 100.0e6
      
    latency:
      enabled: true
      max_latency_ns: 200
      
  actions:
    on_warning:
      - reduce_cooling_by: 0.2
      - send_alert: true
      
    on_critical:
      - disable_outputs: true
      - log_event: true
      - notify_host: true
      
  watchdog:
    enabled: true
    timeout_us: 100
    action_on_timeout: "safe_state"
```

#### Product Requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| SAFE-REQ-001 | Shall respond to violations within 10 ns | Critical |
| SAFE-REQ-002 | Shall be fail-safe (default to safe state) | Critical |
| SAFE-REQ-003 | Shall log all safety events | High |
| SAFE-REQ-004 | Shall support runtime threshold updates | Medium |

---

### 11.5 Telemetry Module (M23)

#### Technical Specification

| Parameter | Value |
|-----------|-------|
| **Module ID** | `TELEM_001` |
| **Metrics Tracked** | 64 |
| **Sample Rate** | Up to 1 MHz |
| **Buffer Depth** | 64K samples |
| **Streaming Interface** | DMA to host |

#### Metric Categories

```mermaid
flowchart LR
    subgraph PERF["Performance Metrics"]
        P1[Code Fidelity]
        P2[Defect Weight V]
        P3[Decay Rate dV/dt]
        P4[Spectral Gap Δ]
    end
    
    subgraph COOLING["Cooling Metrics"]
        C1[Applied Rates γ]
        C2[Total Power]
        C3[Energy per Correction]
    end
    
    subgraph TIMING["Timing Metrics"]
        T1[Loop Latency]
        T2[Jitter]
        T3[Throughput]
    end
    
    subgraph RL_METRICS["RL Metrics"]
        R1[Reward History]
        R2[Action Distribution]
        R3[Value Estimates]
    end
    
    PERF & COOLING & TIMING & RL_METRICS --> AGG[Aggregator] --> STREAM[DMA Stream]
```

#### Configuration

```yaml
telemetry:
  module_id: "TELEM_001"
  
  metrics:
    performance:
      - name: "code_fidelity"
        type: "float32"
        rate_hz: 1000
        
      - name: "defect_weight"
        type: "float32"
        rate_hz: 1000
        
      - name: "decay_rate"
        type: "float32"
        rate_hz: 100
        
    cooling:
      - name: "cooling_rates"
        type: "float32[48]"
        rate_hz: 1000
        
      - name: "total_power"
        type: "float32"
        rate_hz: 100
        
    timing:
      - name: "loop_latency"
        type: "uint32"
        rate_hz: 10000
        
    rl:
      - name: "reward"
        type: "float32"
        rate_hz: 1000
        
      - name: "action"
        type: "uint8"
        rate_hz: 1000
        
  streaming:
    mode: "continuous"  # Options: continuous, triggered, on_demand
    buffer_size_kb: 256
    overflow_policy: "drop_oldest"
    
  statistics:
    compute_running_stats: true
    histogram_bins: 64
    percentiles: [50, 90, 95, 99]
```

---

## 12. Deployment and Operations

### 12.1 Deployment Pipeline

```mermaid
flowchart LR
    subgraph DEV["Development"]
        CODE[HDL Code]
        SIM[Simulation]
        SYNTH[Synthesis]
    end
    
    subgraph BUILD["Build"]
        IMPL[Implementation]
        TIME[Timing Closure]
        BIT[Bitstream Gen]
    end
    
    subgraph DEPLOY["Deployment"]
        VALID[Validation]
        LOAD[FPGA Load]
        CONFIG[Configuration]
    end
    
    subgraph OPS["Operations"]
        MONITOR[Monitoring]
        UPDATE[Policy Updates]
        MAINT[Maintenance]
    end
    
    CODE --> SIM --> SYNTH --> IMPL --> TIME --> BIT
    BIT --> VALID --> LOAD --> CONFIG
    CONFIG --> MONITOR --> UPDATE
    MONITOR --> MAINT
```

### 12.2 Version Control and Updates

```yaml
version_control:
  firmware:
    major: 1
    minor: 0
    patch: 0
    build: "20241204"
    
  compatibility:
    min_host_version: "1.0.0"
    config_schema_version: "1.0"
    
  update:
    hot_swap_policy: true
    hot_swap_config: true
    requires_reboot_for_firmware: true
    
  rollback:
    keep_previous_versions: 3
    auto_rollback_on_failure: true
```

---

## 13. Continuous Learning System

### 13.1 Overview

The continuous learning system enables the RL agent to adapt to changing hardware conditions, drift in physical parameters, and novel error patterns **without stopping the cooling process**.

### 13.2 Continuous Learning Architecture

```mermaid
flowchart TB
    subgraph FPGA["FPGA (Real-time)"]
        direction TB
        ACTIVE[Active Policy π_active]
        EXP_COL[Experience Collector]
        BUFFER_FPGA[On-Chip Ring Buffer<br/>4K experiences]
        INFERENCE[Policy Inference<br/>< 10 cycles]
    end
    
    subgraph HOST["Host System (Background)"]
        direction TB
        BUFFER_HOST[Experience Replay Buffer<br/>1M experiences]
        TRAINER[Incremental Trainer]
        VALIDATOR[Policy Validator]
        SHADOW[Shadow Policy π_shadow]
    end
    
    subgraph MONITOR["Monitoring Layer"]
        DRIFT[Drift Detector]
        PERF[Performance Monitor]
        HEALTH[Policy Health Scorer]
    end
    
    subgraph LIFECYCLE["Policy Lifecycle"]
        REGISTRY[Model Registry]
        CANARY[Canary Evaluator]
        SWAP[Hot-Swap Controller]
    end
    
    ACTIVE --> EXP_COL --> BUFFER_FPGA
    BUFFER_FPGA -->|DMA Stream| BUFFER_HOST
    BUFFER_HOST --> TRAINER --> SHADOW
    SHADOW --> VALIDATOR --> CANARY
    CANARY -->|Promote| SWAP -->|Atomic Swap| ACTIVE
    
    EXP_COL --> DRIFT --> HEALTH
    ACTIVE --> PERF --> HEALTH
    HEALTH --> TRAINER
    SHADOW --> REGISTRY
```

### 13.3 Online Learning Loop

```mermaid
sequenceDiagram
    participant FPGA
    participant Buffer as Experience Buffer
    participant Trainer as Online Trainer
    participant Validator
    participant Registry as Model Registry
    
    loop Every Control Cycle (1 MHz)
        FPGA->>FPGA: Execute π_active(s) → a
        FPGA->>FPGA: Observe (s, a, r, s')
        FPGA->>Buffer: Store experience
    end
    
    loop Every Update Interval (60s)
        Buffer->>Trainer: Sample batch (prioritized)
        Trainer->>Trainer: Compute gradients
        Trainer->>Trainer: Apply EWC regularization
        Trainer->>Validator: Submit π_candidate
        
        alt Validation Passes
            Validator->>Registry: Register π_candidate
            Registry->>FPGA: Hot-swap to π_candidate
        else Validation Fails
            Validator->>Trainer: Reject, log reason
        end
    end
```

### 13.4 Configuration

```yaml
# configs/continuous_learning.yaml
continuous_learning:
  enabled: true
  
  # ============================================
  # EXPERIENCE COLLECTION
  # ============================================
  experience_collection:
    # On-FPGA buffer
    fpga_buffer:
      enabled: true
      capacity: 4096
      fields:
        state_dim: 64
        action_dim: 16
        reward_bits: 16
        timestamp_bits: 32
        
      overflow_policy: "circular"
      priority_bits: 8  # For prioritized replay
      
    # Host buffer
    host_buffer:
      capacity: 1000000
      type: "prioritized_replay"
      
      priority:
        alpha: 0.6  # Priority exponent
        beta_start: 0.4
        beta_end: 1.0
        beta_annealing_steps: 1000000
        
      # Importance sampling
      importance_sampling:
        enabled: true
        max_weight: 10.0
        
    # DMA streaming
    dma:
      batch_size: 256
      flush_interval_ms: 100
      
  # ============================================
  # INCREMENTAL LEARNING
  # ============================================
  incremental_learning:
    enabled: true
    
    # Update schedule
    schedule:
      trigger: "hybrid"  # time_based, experience_based, performance_based, hybrid
      
      time_based:
        interval_seconds: 60
        
      experience_based:
        min_new_experiences: 10000
        
      performance_based:
        degradation_threshold: 0.05
        
    # Learning parameters (conservative for online)
    optimizer:
      type: "adam"
      learning_rate: 1.0e-5  # Lower than offline
      lr_schedule:
        type: "cosine_annealing"
        T_max: 10000
        eta_min: 1.0e-7
        
      gradient_clipping:
        max_norm: 0.5
        
    # Batch configuration
    batch:
      size: 256
      updates_per_interval: 10
      
    # Old experience mixing
    experience_mixing:
      enabled: true
      old_ratio: 0.3  # 30% old, 70% new
      
  # ============================================
  # CATASTROPHIC FORGETTING PREVENTION
  # ============================================
  forgetting_prevention:
    method: "ewc_plus_replay"
    
    # Elastic Weight Consolidation
    ewc:
      enabled: true
      lambda: 5000  # Regularization strength
      
      fisher_estimation:
        method: "empirical"
        sample_size: 1000
        
      # Online EWC (for continuous updates)
      online:
        enabled: true
        gamma: 0.99  # Decay for old Fisher info
        
    # Synaptic Intelligence (alternative)
    synaptic_intelligence:
      enabled: false
      c: 0.1
      
    # Experience replay from past
    replay_buffer:
      enabled: true
      capacity: 100000
      sample_strategy: "uniform_over_time"
      
  # ============================================
  # DISTRIBUTION SHIFT DETECTION
  # ============================================
  drift_detection:
    enabled: true
    
    detectors:
      # State distribution drift
      - name: "state_drift"
        method: "mmd"  # Maximum Mean Discrepancy
        kernel: "rbf"
        reference_window: 50000
        detection_window: 5000
        threshold: 0.05
        
      # Reward distribution drift
      - name: "reward_drift"
        method: "ks_test"  # Kolmogorov-Smirnov
        reference_window: 10000
        detection_window: 1000
        p_value_threshold: 0.01
        
      # Policy behavior drift (action distribution)
      - name: "action_drift"
        method: "kl_divergence"
        reference_window: 10000
        detection_window: 1000
        threshold: 0.1
        
      # Physics parameter drift (γ_phys estimate)
      - name: "physics_drift"
        method: "cusum"  # Cumulative sum
        sensitivity: 0.5
        threshold: 5.0
        
    # Aggregate drift score
    aggregate:
      method: "weighted_max"
      weights:
        state_drift: 0.3
        reward_drift: 0.3
        action_drift: 0.2
        physics_drift: 0.2
        
    # Actions on drift detection
    actions:
      - drift_level: "low"
        threshold: 0.3
        actions:
          - log_warning: true
          - increase_learning_rate: 1.5
          
      - drift_level: "medium"
        threshold: 0.5
        actions:
          - log_warning: true
          - increase_exploration: true
          - trigger_system_id: true
          
      - drift_level: "high"
        threshold: 0.8
        actions:
          - alert_operator: true
          - activate_fallback: true
          - request_recalibration: true
          
  # ============================================
  # WARM START & TRANSFER
  # ============================================
  warm_start:
    enabled: true
    
    # Load pretrained policy
    pretrained:
      source: "simulation"
      checkpoint: "latest"
      
    # Fine-tuning strategy
    fine_tuning:
      freeze_layers: []  # Empty = all trainable
      learning_rate_multiplier:
        early_layers: 0.1
        late_layers: 1.0
        
    # Domain adaptation
    domain_adaptation:
      enabled: true
      method: "dann"  # Domain-Adversarial Neural Network
      adversarial_weight: 0.1
```

### 13.5 Experience Buffer Module (Enhanced M16)

```mermaid
flowchart TB
    subgraph FPGA_BUFFER["On-FPGA Experience Buffer"]
        direction TB
        
        subgraph WRITE["Write Path"]
            W_STATE[State Input<br/>64 bits]
            W_ACTION[Action Input<br/>8 bits]
            W_REWARD[Reward Input<br/>16 bits]
            W_NEXT[Next State<br/>64 bits]
            W_PACK[Experience Packer]
        end
        
        subgraph STORAGE["Ring Buffer Storage"]
            BRAM[Dual-Port BRAM<br/>4096 × 160 bits]
            WR_PTR[Write Pointer]
            RD_PTR[Read Pointer]
            COUNT[Experience Count]
        end
        
        subgraph READ["DMA Read Path"]
            RD_ARB[Read Arbiter]
            FIFO[TX FIFO]
            DMA[DMA Engine]
        end
        
        subgraph PRIORITY["Priority Computation"]
            TD_ERR[TD Error Estimator]
            PRIO_CALC[Priority Calculator<br/>|δ|^α]
            PRIO_MEM[Priority Memory]
        end
    end
    
    W_STATE & W_ACTION & W_REWARD & W_NEXT --> W_PACK
    W_PACK --> BRAM
    W_PACK --> TD_ERR --> PRIO_CALC --> PRIO_MEM
    
    BRAM --> RD_ARB --> FIFO --> DMA
    PRIO_MEM --> RD_ARB
    
    WR_PTR --> BRAM
    RD_PTR --> RD_ARB
```

### 13.6 Configuration

```yaml
experience_buffer:
  module_id: "EXP_BUF_001"
  
  # On-FPGA storage
  fpga:
    bram_depth: 4096
    experience_width: 160  # bits
    
    fields:
      state: 64
      action: 8
      reward: 16
      next_state: 64
      done: 1
      priority: 8
      
    # Write logic
    write:
      clock_domain: "main_clk"
      write_enable: "experience_valid"
      
    # Read logic (DMA)
    read:
      batch_size: 256
      trigger: "threshold"  # threshold, periodic, on_demand
      threshold_percent: 75
      
  # Priority calculation (on-FPGA)
  priority:
    enabled: true
    
    # Approximate TD error for priority
    td_error:
      method: "reward_prediction"
      # Use |R - R_predicted| as proxy for TD error
      
    # Priority formula: priority = |td_error|^alpha + epsilon
    alpha: 0.6
    epsilon: 0.01
```

---

## 14. Safe Reinforcement Learning

### 14.1 Overview

Safe RL ensures the agent operates within physical constraints and has graceful fallback behavior when the learned policy fails or behaves unexpectedly.

### 14.2 Safety Architecture

```mermaid
flowchart TB
    subgraph OBSERVATION["Observation"]
        STATE[State s_t]
        V_CURR[V(t)]
        GAMMA[Applied γ]
    end
    
    subgraph SAFETY_CHECK["Pre-Action Safety Check"]
        CONSTRAINT[Constraint Checker]
        UNCERTAIN[Uncertainty Estimator]
        ANOMALY[Anomaly Detector]
    end
    
    subgraph POLICY["Policy Execution"]
        RL_POLICY[RL Policy π(s)]
        ACTION_RAW[Raw Action a]
        ACTION_PROJ[Projected Action ã]
    end
    
    subgraph OVERRIDE["Safety Override Layer"]
        FALLBACK[Fallback Policy π_safe]
        SELECTOR[Policy Selector]
        BLEND[Action Blending]
    end
    
    subgraph POST_CHECK["Post-Action Verification"]
        EFFECT[Effect Predictor]
        VETO[Veto Logic]
        FINAL[Final Action a*]
    end
    
    STATE --> RL_POLICY --> ACTION_RAW
    STATE --> CONSTRAINT
    STATE --> UNCERTAIN
    STATE --> ANOMALY
    
    ACTION_RAW --> CONSTRAINT
    CONSTRAINT --> ACTION_PROJ
    
    UNCERTAIN --> SELECTOR
    ANOMALY --> SELECTOR
    ACTION_PROJ --> SELECTOR
    FALLBACK --> SELECTOR
    SELECTOR --> BLEND --> EFFECT
    
    V_CURR --> EFFECT --> VETO --> FINAL
```

### 14.3 Constrained Action Space

```mermaid
flowchart LR
    subgraph UNCONSTRAINED["Unconstrained Action"]
        A_RAW[a ∈ ℝ^n]
    end
    
    subgraph CONSTRAINTS["Constraint Set C"]
        C1[γ_j,k ≤ γ_max]
        C2[Σ P_j ≤ P_max]
        C3[Δγ ≤ Δγ_max]
        C4[V'(t) ≤ 0]
    end
    
    subgraph PROJECTION["Projection onto C"]
        PROJ[Projected Gradient<br/>ã = Proj_C(a)]
    end
    
    subgraph SAFE_ACTION["Safe Action"]
        A_SAFE[ã ∈ C]
    end
    
    A_RAW --> CONSTRAINTS --> PROJ --> A_SAFE
```

### 14.4 Configuration

```yaml
# configs/safe_learning.yaml
safe_learning:
  enabled: true
  
  # ============================================
  # ACTION CONSTRAINTS
  # ============================================
  constraints:
    # Hard constraints (always enforced, cannot be violated)
    hard:
      # Per-channel cooling rate limits
      gamma:
        min: 0.0
        max: 1.2  # 20% below hardware max for margin
        
      # Total power budget
      power:
        max_watts: 0.8e-6  # 80% of thermal budget
        
      # Slew rate (prevent sudden changes)
      slew_rate:
        max_delta_per_step: 0.1
        
    # Soft constraints (penalized, can be temporarily violated)
    soft:
      # Preferred operating region
      gamma_preferred:
        min: 0.2
        max: 0.8
        penalty_weight: 0.1
        
      # Smooth action preference
      action_smoothness:
        max_variance: 0.05
        penalty_weight: 0.05
        
    # Lyapunov constraint (physics-based safety)
    lyapunov:
      enabled: true
      
      # Only allow actions that decrease V (or at most small increase)
      max_v_increase: 0.01
      
      # Barrier function for constraint
      barrier:
        type: "log"
        scale: 10.0
        
  # ============================================
  # SAFE EXPLORATION
  # ============================================
  exploration:
    method: "constrained_gaussian"
    
    # Base exploration noise
    noise:
      type: "ornstein_uhlenbeck"
      sigma: 0.1
      theta: 0.15
      
    # Safety-aware exploration
    safety_aware:
      enabled: true
      
      # Reduce exploration when V is high
      adaptive_sigma:
        enabled: true
        formula: "sigma * exp(-k * V)"
        k: 5.0
        
      # Never explore beyond safety margin
      clamp_to_safe_region: true
      
    # Conservative Q-learning style
    pessimism:
      enabled: true
      coefficient: 0.1
      
  # ============================================
  # UNCERTAINTY ESTIMATION
  # ============================================
  uncertainty:
    enabled: true
    
    method: "ensemble"  # Options: ensemble, mc_dropout, evidential
    
    ensemble:
      num_models: 5
      aggregation: "mean"
      uncertainty_metric: "std"
      
    mc_dropout:
      num_samples: 10
      dropout_rate: 0.1
      
    # High uncertainty triggers
    thresholds:
      warning: 0.5
      critical: 0.8
      
    actions:
      on_high_uncertainty:
        - reduce_action_magnitude: 0.5
        - increase_fallback_weight: true
        
  # ============================================
  # FALLBACK POLICY
  # ============================================
  fallback:
    enabled: true
    
    # Fallback policy type
    policy:
      type: "proportional_v"
      
      # γ = k * V + γ_baseline
      proportional:
        gain_k: 2.0
        baseline: 0.3
        
      # Clamp to safe range
      clamp:
        min: 0.2
        max: 0.8
        
    # Alternative: lookup table
    lookup_table:
      enabled: false
      # Precomputed safe actions for each V range
      table:
        - v_range: [0.0, 0.1]
          action: 0.3
        - v_range: [0.1, 0.3]
          action: 0.5
        - v_range: [0.3, 0.5]
          action: 0.7
        - v_range: [0.5, 1.0]
          action: 1.0
          
    # Trigger conditions
    triggers:
      - name: "v_critical"
        condition: "V > v_critical_threshold"
        v_critical_threshold: 0.5
        
      - name: "policy_uncertainty"
        condition: "uncertainty > uncertainty_threshold"
        uncertainty_threshold: 0.8
        
      - name: "consecutive_failures"
        condition: "failures > max_consecutive"
        max_consecutive: 5
        
      - name: "reward_collapse"
        condition: "reward < reward_threshold for N steps"
        reward_threshold: -0.5
        n_steps: 50
        
    # Blending with RL policy
    blending:
      enabled: true
      method: "uncertainty_weighted"
      
      # α = sigmoid(k * (uncertainty - threshold))
      # final_action = α * fallback + (1-α) * rl_action
      sigmoid_k: 10.0
      threshold: 0.5
      
    # Recovery from fallback
    recovery:
      # Return to RL policy when conditions improve
      conditions:
        v_threshold: 0.1
        stable_steps: 100
        
      # Gradual transition
      transition:
        method: "linear_blend"
        steps: 50
        
  # ============================================
  # ANOMALY DETECTION
  # ============================================
  anomaly_detection:
    enabled: true
    
    detectors:
      # Out-of-distribution state detection
      - name: "ood_state"
        method: "autoencoder_reconstruction"
        threshold: 0.1
        
      # Unexpected reward pattern
      - name: "reward_anomaly"
        method: "isolation_forest"
        contamination: 0.01
        
      # Action-effect mismatch
      - name: "dynamics_anomaly"
        method: "prediction_error"
        model: "learned_dynamics"
        threshold: 0.2
        
    # Aggregate anomaly score
    aggregate:
      method: "max"
      
    actions:
      on_anomaly:
        - log_event: true
        - reduce_learning_rate: 0.5
        - increase_exploration: false  # Don't explore in anomalous state
        
  # ============================================
  # SHADOW POLICY EVALUATION
  # ============================================
  shadow_evaluation:
    enabled: true
    
    # Run candidate policy in shadow (no real effect)
    duration_steps: 50000
    
    # Compare shadow vs active
    metrics:
      - name: "mean_reward"
        weight: 0.4
        
      - name: "fidelity_improvement"
        weight: 0.3
        
      - name: "power_efficiency"
        weight: 0.2
        
      - name: "stability"
        weight: 0.1
        
    # Promotion criteria
    promotion:
      min_improvement: 0.02  # 2% better than active
      max_degradation: 0.005  # No metric worse by >0.5%
      confidence_level: 0.95
```

### 14.5 Safety Interlock Integration

```yaml
# Enhanced safety_interlock for RL
safety_interlock_rl:
  # Hardware safety (always active, bypasses RL)
  hardware_layer:
    priority: "highest"
    
    overrides:
      - condition: "V > 0.8"
        action: "max_cooling"
        source: "rl_bypass"
        
      - condition: "P > P_max"
        action: "reduce_to_limit"
        source: "rl_bypass"
        
      - condition: "dV/dt > 0.1"
        action: "increase_cooling"
        source: "rl_bypass"
        
  # RL safety layer
  rl_layer:
    priority: "high"
    
    # Veto RL actions that violate constraints
    veto:
      enabled: true
      replace_with: "fallback_action"
```

---

## 15. MLOps & Policy Lifecycle Management

### 15.1 Overview

Production RL requires robust MLOps infrastructure for policy versioning, deployment, monitoring, and rollback.

### 15.2 Policy Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Training: New Model
    
    Training --> Validation: Training Complete
    Validation --> Rejected: Validation Failed
    Validation --> Registered: Validation Passed
    
    Rejected --> Training: Retrain
    
    Registered --> Staging: Deploy to Staging
    Staging --> Canary: Canary Deploy
    
    Canary --> Production: Canary Success
    Canary --> Rollback: Canary Failed
    
    Production --> Monitoring: Active
    Monitoring --> Production: Healthy
    Monitoring --> Rollback: Degraded
    
    Rollback --> Production: Restore Previous
    Rollback --> Training: Major Failure
    
    Production --> Retired: Replaced
    Retired --> [*]
```

### 15.3 Model Registry

```mermaid
flowchart TB
    subgraph REGISTRY["Model Registry"]
        direction TB
        
        subgraph VERSIONS["Policy Versions"]
            V1[π_v1.0.0<br/>Initial]
            V2[π_v1.1.0<br/>Improved]
            V3[π_v1.2.0<br/>Latest]
        end
        
        subgraph METADATA["Metadata Store"]
            META[Training Config<br/>Metrics<br/>Artifacts]
        end
        
        subgraph ARTIFACTS["Model Artifacts"]
            WEIGHTS[Weights<br/>(float32)]
            QUANT[Quantized<br/>(int8)]
            FPGA[FPGA Bitstream<br/>(if needed)]
        end
        
        subgraph LINEAGE["Lineage Tracking"]
            DATA[Training Data Hash]
            PARENT[Parent Model]
            CHANGES[Change Log]
        end
    end
    
    V1 --> V2 --> V3
    V3 --> META
    V3 --> ARTIFACTS
    V3 --> LINEAGE
```

### 15.4 Configuration

```yaml
# configs/policy_lifecycle.yaml
policy_lifecycle:
  # ============================================
  # MODEL REGISTRY
  # ============================================
  registry:
    backend: "mlflow"  # Options: mlflow, wandb, custom
    tracking_uri: "http://mlflow-server:5000"
    artifact_store: "s3://tdaqec-models"
    
    # Naming convention
    naming:
      format: "tdaqec-policy-{version}-{timestamp}"
      version_scheme: "semantic"  # major.minor.patch
      
    # Metadata to track
    metadata:
      required:
        - training_config
        - final_metrics
        - validation_results
        - quantization_error
        
      optional:
        - training_curves
        - gradient_norms
        - weight_distributions
        
    # Artifact storage
    artifacts:
      - name: "weights_float32"
        format: "pytorch"
        
      - name: "weights_int8"
        format: "onnx_quantized"
        
      - name: "fpga_config"
        format: "yaml"
        
  # ============================================
  # VALIDATION GATES
  # ============================================
  validation:
    # Pre-deployment validation
    gates:
      - name: "simulation_benchmark"
        type: "performance"
        environment: "simulation"
        duration_steps: 100000
        
        criteria:
          mean_fidelity:
            min: 0.995
          mean_reward:
            min: 0.0
          power_efficiency:
            min: 0.5
            
      - name: "quantization_accuracy"
        type: "accuracy"
        
        criteria:
          max_action_error:
            max: 0.05
          max_value_error:
            max: 0.1
            
      - name: "latency_check"
        type: "performance"
        
        criteria:
          inference_latency_ns:
            max: 20
          throughput_mhz:
            min: 1.0
            
      - name: "safety_check"
        type: "safety"
        
        criteria:
          constraint_violations:
            max: 0
          fallback_activations:
            max: 100  # Per 10k steps
            
  # ============================================
  # DEPLOYMENT STRATEGIES
  # ============================================
  deployment:
    strategy: "canary"
    
    # Direct deployment (risky)
    direct:
      enabled: false
      
    # Canary deployment
    canary:
      enabled: true
      
      stages:
        - name: "initial"
          traffic_percent: 5
          duration_minutes: 30
          success_criteria:
            fidelity_min: 0.99
            
        - name: "expanded"
          traffic_percent: 25
          duration_minutes: 60
          success_criteria:
            fidelity_min: 0.995
            
        - name: "majority"
          traffic_percent: 50
          duration_minutes: 120
          success_criteria:
            fidelity_min: 0.998
            
        - name: "full"
          traffic_percent: 100
          duration_minutes: null  # Permanent
          
      # Automatic rollback
      rollback:
        enabled: true
        triggers:
          - metric: "fidelity"
            condition: "below"
            threshold: 0.98
            duration_seconds: 60
            
          - metric: "v_max"
            condition: "above"
            threshold: 0.5
            duration_seconds: 10
            
    # Blue-green deployment
    blue_green:
      enabled: false
      switch_duration_ms: 100
      
    # Shadow deployment
    shadow:
      enabled: true
      duration_hours: 24
      
  # ============================================
  # A/B TESTING
  # ============================================
  ab_testing:
    enabled: true
    
    # Experiment configuration
    experiments:
      framework: "internal"
      
      # Traffic splitting
      traffic_split:
        method: "hash_based"  # Deterministic based on experiment ID
        
      # Statistical analysis
      statistics:
        method: "bayesian"
        prior: "uninformative"
        credible_interval: 0.95
        min_samples: 50000
        
      # Decision criteria
      decision:
        min_effect_size: 0.01  # 1% improvement
        max_p_value: 0.05
        
  # ============================================
  # POLICY HEALTH MONITORING
  # ============================================
  health_monitoring:
    enabled: true
    
    # Health metrics
    metrics:
      - name: "inference_latency"
        type: "gauge"
        unit: "ns"
        thresholds:
          warning: 15
          critical: 20
          
      - name: "action_entropy"
        type: "gauge"
        unit: "nats"
        thresholds:
          warning_low: 0.1
          warning_high: 2.0
          
      - name: "value_prediction_error"
        type: "gauge"
        unit: "normalized"
        thresholds:
          warning: 0.3
          critical: 0.5
          
      - name: "policy_gradient_norm"
        type: "gauge"
        unit: "normalized"
        thresholds:
          warning: 50
          critical: 100
          
      - name: "fallback_rate"
        type: "counter"
        unit: "per_minute"
        thresholds:
          warning: 10
          critical: 100
          
    # Health score computation
    health_score:
      formula: "weighted_harmonic_mean"
      weights:
        inference_latency: 0.2
        action_entropy: 0.2
        value_prediction_error: 0.3
        fallback_rate: 0.3
        
      # Score thresholds
      thresholds:
        healthy: 0.8
        degraded: 0.5
        unhealthy: 0.3
        
    # Alerting
    alerts:
      destinations:
        - type: "webhook"
          url: "${ALERT_WEBHOOK_URL}"
          
        - type: "email"
          recipients: ["tdaqec-ops@example.com"]
          
        - type: "pagerduty"
          routing_key: "${PAGERDUTY_KEY}"
          severity_mapping:
            warning: "warning"
            critical: "critical"
            
  # ============================================
  # HOT-SWAP MECHANISM
  # ============================================
  hot_swap:
    enabled: true
    
    # Dual-buffer architecture
    dual_buffer:
      buffer_a: "active"
      buffer_b: "standby"
      
    # Swap procedure
    procedure:
      - step: "upload_to_standby"
        timeout_ms: 1000
        
      - step: "verify_checksum"
        timeout_ms: 100
        
      - step: "atomic_swap"
        timeout_ms: 1  # Single clock cycle
        
      - step: "verify_active"
        timeout_ms: 100
        
    # Rollback on failure
    rollback:
      automatic: true
      max_latency_ms: 10
```

### 15.5 Dual-Buffer Policy Architecture

```mermaid
flowchart TB
    subgraph FPGA["FPGA Policy Module"]
        direction TB
        
        subgraph BUFFERS["Dual Weight Buffers"]
            BUF_A[Buffer A<br/>Currently Active]
            BUF_B[Buffer B<br/>Standby/Loading]
        end
        
        subgraph CONTROL["Swap Control"]
            SEL[Buffer Select<br/>Register]
            LOAD[DMA Load<br/>Controller]
            VERIFY[Checksum<br/>Verifier]
        end
        
        subgraph INFERENCE["Inference Engine"]
            MUX[Weight MUX]
            COMPUTE[Neural Network<br/>Compute]
            OUTPUT[Action Output]
        end
    end
    
    subgraph HOST["Host"]
        NEW_POLICY[New Policy<br/>Weights]
        COMMAND[Swap Command]
    end
    
    NEW_POLICY -->|DMA| LOAD --> BUF_B
    BUF_B --> VERIFY
    VERIFY --> COMMAND --> SEL
    
    SEL --> MUX
    BUF_A --> MUX
    BUF_B --> MUX
    MUX --> COMPUTE --> OUTPUT
    
    style BUF_A fill:#90EE90
    style BUF_B fill:#FFE4B5
```

---

## 16. Simulation-to-Real (Sim2Real) Pipeline

### 16.1 Overview

Training in simulation and deploying on real hardware requires careful handling of the reality gap.

### 16.2 Sim2Real Architecture

```mermaid
flowchart TB
    subgraph SIM["Simulation Environment"]
        direction TB
        LINDBLAD[Lindblad Simulator<br/>QuTiP]
        NOISE_SIM[Noise Models]
        DOMAIN_RAND[Domain Randomization]
    end
    
    subgraph TRAINING["Training Pipeline"]
        RL_TRAIN[RL Training<br/>PPO/SAC]
        POLICY_SIM[Policy π_sim]
    end
    
    subgraph ADAPTATION["Domain Adaptation"]
        SYS_ID[System Identification]
        FINE_TUNE[Fine-Tuning]
        DOMAIN_ADAPT[Domain Adversarial<br/>Training]
    end
    
    subgraph REAL["Real Hardware"]
        FPGA[FPGA Controller]
        QUANTUM[Quantum Processor]
        POLICY_REAL[Policy π_real]
    end
    
    subgraph MONITORING["Reality Gap Monitor"]
        MISMATCH[Dynamics Mismatch<br/>Detector]
        RETRAIN[Retrain Trigger]
    end
    
    LINDBLAD --> RL_TRAIN
    NOISE_SIM --> LINDBLAD
    DOMAIN_RAND --> LINDBLAD
    RL_TRAIN --> POLICY_SIM
    
    POLICY_SIM --> SYS_ID
    SYS_ID --> FINE_TUNE
    FINE_TUNE --> DOMAIN_ADAPT
    DOMAIN_ADAPT --> POLICY_REAL
    
    POLICY_REAL --> FPGA --> QUANTUM
    QUANTUM --> MISMATCH --> RETRAIN --> RL_TRAIN
```

### 16.3 Configuration

```yaml
# configs/sim2real.yaml
sim2real:
  # ============================================
  # DOMAIN RANDOMIZATION
  # ============================================
  domain_randomization:
    enabled: true
    
    # Physical parameters to randomize
    parameters:
      # Error rates
      gamma_phys:
        distribution: "log_uniform"
        range: [0.5, 2.0]  # Multiplier on nominal
        
      # Coherence times
      T1:
        distribution: "uniform"
        range: [0.8, 1.2]  # Multiplier
        
      T2:
        distribution: "uniform"
        range: [0.7, 1.0]  # Multiplier (T2 ≤ 2*T1)
        
      # Measurement errors
      readout_fidelity:
        distribution: "uniform"
        range: [0.95, 1.0]
        
      # Timing
      latency:
        distribution: "uniform"
        range: [0.8, 1.5]  # Multiplier on nominal
        
      # Thermal
      thermal_population:
        distribution: "uniform"
        range: [0.0, 0.05]
        
    # Correlated randomization
    correlations:
      - parameters: ["T1", "T2"]
        constraint: "T2 <= 2 * T1"
        
    # Randomization schedule
    schedule:
      method: "curriculum"
      stages:
        - name: "no_randomization"
          steps: 100000
          ranges: null  # Use nominal
          
        - name: "light_randomization"
          steps: 200000
          range_scale: 0.5
          
        - name: "full_randomization"
          steps: null  # Remainder
          range_scale: 1.0
          
  # ============================================
  # SYSTEM IDENTIFICATION
  # ============================================
  system_identification:
    enabled: true
    
    # Parameters to identify
    parameters:
      - name: "gamma_phys"
        method: "online_estimation"
        
      - name: "T1"
        method: "decay_fitting"
        
      - name: "T2"
        method: "ramsey_fitting"
        
      - name: "readout_fidelity"
        method: "calibration_sequence"
        
    # Estimation schedule
    schedule:
      initial: true
      periodic:
        enabled: true
        interval_hours: 24
        
      triggered:
        enabled: true
        trigger: "performance_degradation"
        threshold: 0.05
        
    # Update simulation with identified params
    update_simulation:
      enabled: true
      blend_factor: 0.5  # Blend old and new estimates
      
  # ============================================
  # FINE-TUNING ON REAL HARDWARE
  # ============================================
  fine_tuning:
    enabled: true
    
    # Conservative learning for real hardware
    learning_rate: 1.0e-6
    max_steps: 10000
    
    # Safety constraints during fine-tuning
    constraints:
      max_exploration: 0.05
      fallback_threshold: 0.3
      
    # Early stopping
    early_stopping:
      patience: 1000
      min_improvement: 0.001
      
  # ============================================
  # REALITY GAP MONITORING
  # ============================================
  reality_gap:
    enabled: true
    
    # Dynamics prediction
    dynamics_model:
      type: "learned"
      architecture: "mlp"
      hidden_sizes: [128, 64]
      
    # Gap metrics
    metrics:
      - name: "state_prediction_error"
        formula: "||s_real - s_predicted||"
        threshold: 0.1
        
      - name: "reward_mismatch"
        formula: "|r_real - r_sim|"
        threshold: 0.2
        
      - name: "action_effect_mismatch"
        formula: "||effect_real - effect_sim||"
        threshold: 0.1
        
    # Actions on gap detection
    actions:
      - gap_level: "small"
        threshold: 0.3
        actions:
          - log_warning: true
          
      - gap_level: "medium"
        threshold: 0.5
        actions:
          - trigger_system_id: true
          - increase_domain_rand: true
          
      - gap_level: "large"
        threshold: 0.8
        actions:
          - alert_operator: true
          - switch_to_fallback: true
          - request_recalibration: true
```

---

## 17. ASIC Implementation Considerations

### 17.1 Scope and Assumptions

This section outlines additional requirements and constraints when porting the TDAqEC firmware to an ASIC implementation.

#### Technology Assumptions

- Nominal process: e.g. 22 nm FD-SOI (or similar), 0.7–0.9 V core
- Target clock frequency: 1–2 GHz for digital core
- Operating environment: cryogenic (e.g. 4 K) or near-cryogenic, with strict power budgets

### 17.2 Numerical Precision and Fixed-Point Design

#### 17.2.1 Signal Classes

| Signal Class | Example Signals | Suggested Format | Notes |
|-------------|-----------------|------------------|-------|
| IQ Samples | Readout ADC samples | Q2.14 | Matches 16-bit ADC, symmetric around 0 |
| Defect Weights $v_j$ | Output of M11 | Q1.15 | $v_j \in [0,1]$; 16-bit fixed point |
| Total Lyapunov $V$ | Sum of $v_j$ | Q4.12 | Supports up to 16 stabilizers with guard bits |
| Cooling Rates $\gamma_{j,k}$ | Output of M17 | Q2.14 | Normalized to [0,2] range |
| RL Inputs | Encoded state vector | Q1.15 | Normalized via running mean/std |
| RL Weights | Policy/value networks | Q1.7 | 8-bit weights with symmetric range |
| RL Activations | Hidden layer outputs | Q2.6 | 8-bit activations with headroom |

#### 17.2.2 Precision Requirements

- **CKL Preservation Under Quantization**  
  Quantization error must not cause violation of Balance/Survival conditions:
  $|\tilde{\gamma}_{\text{cool}} - \gamma_{\text{cool}}| \le \delta_\gamma$
  with $\delta_\gamma$ chosen so that
  $\tilde{\gamma}_{\text{cool}} \ge (1 + m_\gamma/2) \cdot \gamma_{\text{phys}}^{\text{est}}.$

- **Reward and Lyapunov Stability**  
  - Fixed-point reward computation must maintain monotonic Lyapunov decay within tolerance.
  - Normalization parameters (means/variances) stored in higher precision (e.g. Q4.12 or Q8.24 in a small SRAM or register file).

### 17.3 Power and Area Targets

```yaml
# asic/resource_targets.yaml
asic_targets:
  process: "22nm_fdsoi"

  power:
    total_budget_mw: 50.0   # At cryogenic stage
    rl_core_budget_mw: 10.0
    dsp_budget_mw: 20.0
    control_budget_mw: 10.0
    telemetry_budget_mw: 5.0

  area:
    total_budget_mm2: 50.0
    rl_core_mm2: 5.0
    dsp_mm2: 15.0
    memories_mm2: 20.0
    control_mm2: 5.0

  clocking:
    main_clock_ghz: 1.5
    use_multiple_voltage_domains: true
    enable_clock_gating: true
```

### 17.4 Memory Architecture

- **On-chip SRAM macros** for:
  - RL weights (quantized)
  - Experience buffer metadata (if any on-chip collection is retained)
  - Configuration registers and CKL compliance parameters
- **Retention strategy**:
  - Define which memories must be retained across resets vs which are reloaded from NVM/host.

### 17.5 DFT and Bring-Up Hooks

```yaml
asic_dft:
  scan:
    enabled: true
    # Separate scan chains for RL core, DSP, and control logic
    chains:
      - name: "rl_core_scan"
        includes: ["policy_network", "value_network", "experience_buffer_ctrl"]
      - name: "dsp_scan"
        includes: ["ddc", "fir", "demod"]
      - name: "control_scan"
        includes: ["pulse_sequencer", "safety_interlock"]

  bist:
    enabled: true
    modules:
      - name: "dsp_bist"
        patterns: "march_c"
      - name: "sram_bist"
        patterns: "checkerboard"

  observability:
    # Debug taps for analog/digital co-verification
    trace_buffers:
      enabled: true
      depth: 1024
      signals:
        - "syndrome_vector"
        - "defect_weight_V"
        - "gamma_cool_applied"
        - "rl_action_index"

  bringup_modes:
    - name: "scan_only"
      description: "All functional clocks off, scan-only mode"
    - name: "dsp_loopback"
      description: "Inject synthetic IQ data, bypass RL/cooling"
    - name: "rl_shadow"
      description: "RL policy runs in shadow; actions not applied to hardware"
```

### 17.6 ASIC-Specific Safety

- Define **hardware kill-switches** for RL:
  - Dedicated control register bit `RL_ENABLE` that can fully disable RL inference.
  - Hard-wired maximum cooling rates independent of RL outputs.
- Ensure **fail-safe defaults**:
  - On reset, ASIC defaults to safe cooling configuration or RL-disabled mode.

---

## Appendix A: Complete Configuration Schema

See separate file: `configs/schema.yaml`

## Appendix B: Module Interface Definitions

See separate file: `docs/interfaces.md`

## Appendix C: FPGA Resource Estimates

See separate file: `docs/resource_estimates.md`

## Appendix D: Glossary

| Term | Definition |
|------|------------|
| **TDAqEC** | Thermodynamic Dissipative Autonomous Quantum Error Correction |
| **CKL** | Continuous Knill-Laflamme conditions for fault-tolerant cooling |
| **Lyapunov Function** | $V(\rho) = \sum_j \text{Tr}[P_j^{(-)} \rho]$ - measures distance from code space |
| **Syndrome** | Measurement outcome indicating error presence |
| **Stabilizer** | Operator $S_j$ with eigenvalue ±1 used to detect errors |
| **Cooling Rate** | $\gamma_{j,k}$ - rate of dissipative error correction |
| **Spectral Gap** | $\Delta$ - rate of convergence to steady state |
| **Code Distance** | $d$ - minimum weight of undetectable error |

## Appendix E: References

1. Mondal & Sazim, "Cooling for Correction: A Continuous Knill-Laflamme Framework for Thermodynamic Fault Tolerance" (TDAQEC1)
2. Mondal & Sazim, "Syndrome-Activated Cooling for Autonomous Quantum Error Correction" (TDAQEC2)
3. Zeng et al., "Approximate Autonomous Quantum Error Correction with Reinforcement Learning", PRL 131, 050601 (2023)
4. Fowler et al., "Surface codes: Towards practical large-scale quantum computation", PRA 86, 032324 (2012)

---

*End of Technical Specification Document*

**Document Control:**
- **Version:** 2.0.0
- **Status:** Production-Ready Draft
- **Author:** TDAqEC Development Team
- **Approved By:** [Pending]
- **Next Review:** [TBD]

---

## Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0.0 | 2024-12-04 | TDAqEC Team | Initial specification |
| 2.0.0 | 2024-12-04 | TDAqEC Team | Added: Normalized reward function, Continuous learning (Sec 13), Safe RL (Sec 14), MLOps (Sec 15), Sim2Real (Sec 16) |
