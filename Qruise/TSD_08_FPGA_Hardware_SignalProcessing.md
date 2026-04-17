Here are the remaining three TSD parts.

---

## **TSD_08_FPGA_Hardware_SignalProcessing.md**

```markdown
# PART IV: HARDWARE & INTEGRATION

## 16. FPGA Hardware Architecture

### 16.1 Target Platforms

Qcraft-FPGA is designed to target **mid-to-high end SoC/FPGA boards**, such as:

- Xilinx Zynq Ultrascale+ RFSoC
- Xilinx Kintex/Virtex Ultrascale(+)
- Intel Stratix 10 / Agilex (future)
- QICK-compatible RFSoC platforms (see separate QICK integration part)

**Baseline assumptions:**
- ≥ 200k LUTs
- ≥ 1k DSP slices
- ≥ 20 Mb BRAM / URAM
- Dedicated high-speed transceivers (JESD204B/C)
- Embedded ARM cores (optional, for slow-path control/monitoring)

### 16.2 Top-Level Block Diagram

```mermaid
flowchart TB
    subgraph IO["Analog & High-Speed I/O"]
        ADC_IF[ADC<br/>Interfaces]
        DAC_IF[DAC<br/>Interfaces]
        JESD[Jesd204B/C<br/>Cores]
    end
    
    subgraph FPGA["FPGA Fabric"]
        CLOCKS[Clock & Reset<br/>Network]
        
        subgraph SIG["Signal Processing"]
            DDC[DDC<br/>Engines]
            FILT[Matched Filters]
            DEMOD[Demodulators]
        end
        
        subgraph M1["Module 1: Digital QEC"]
            M1_SYN[Syndrome<br/>Extraction]
            M1_DEC[Decoder<br/>(LUT+ML)]
            M1_FB[Feedback<br/>Controller]
        end
        
        subgraph M2["Module 2: Qcraft-AC"]
            M2_DEF[Defect Monitor]
            M2_LIO[Liouvillian Engine]
            M2_CTRL[Cooling Controller]
            M2_RL[RL Cooling Policy]
        end
        
        subgraph MGMT["Control & Telemetry"]
            CP_IF[Control Plane<br/>Endpoint]
            DP_IF[Telemetry<br/>Endpoint]
            MON[Health &<br/>Diagnostics]
        end
    end
    
    IO --> SIG
    SIG --> M1
    M1 --> M2
    M2 --> SIG
    M1 & M2 --> MGMT
```

### 16.3 Clocking & Timing

- **Fabric Clock**: 250–500 MHz
- **ADC/DAC Sample Clocks**: 1–4 GHz (via PLL/MMCM)
- **JESD204B/C**:
  - Lane rates up to 12.5 Gbps
  - Deterministic latency mode for synchronized readout

**Timing Domains:**
- `clk_sample`: ADC/DAC clock domain
- `clk_fabric`: main digital domain (QEC logic)
- `clk_ctrl`: slow control domain (CP/DP, embedded CPU)

Crossing between domains uses:
- Dual-clock FIFOs
- Synchronous handshakes
- Latency-calibrated pipelines for deterministic QEC timing

### 16.4 Resource Budget (Indicative)

| **Block**               | **LUTs** | **BRAM/URAM** | **DSPs** |
|-------------------------|---------:|--------------:|---------:|
| Signal Processing (DDC, filters) | 30k     | 80           | 200     |
| Module 1 (decoders, LUTs)       | 40k     | 120          | 300     |
| Module 2 (Liouvillian, RL)      | 25k     | 80           | 200     |
| Control & Telemetry             | 15k     | 40           | 50      |
| **Total Estimate**              | **110k**| **320**      | **750** |

Exact allocation will be board- and device-specific.

### 16.5 Global Module Catalog

This section summarizes all major firmware modules in a **layered architecture**, harmonizing the original TDAQEC TSD (LAYER1–LAYER6, M1–M24) with the new Qcraft-FPGA split.

| **Layer** | **ID** | **Module Name**                          | **Role**                                      | **Owner**        |
|----------|--------|-------------------------------------------|-----------------------------------------------|------------------|
| LAYER1   | M1     | ADC Interface Module                      | Interface to high-speed ADCs (JESD204B/C)     | Common (HW)      |
| LAYER1   | M2     | DAC Interface Module                      | Interface to high-speed DACs (JESD204B/C)     | Common (HW)      |
| LAYER1   | M3     | Clock & Reset Module                      | Clock trees, PLLs, resets                     | Common (HW)      |
| LAYER1   | M4     | External I/O Module                       | GPIOs, triggers, sync lines                   | Common (HW)      |
| LAYER2   | M5     | Digital Downconversion (DDC) Module       | Mix to baseband, decimate                     | Common (Signal)  |
| LAYER2   | M6     | Matched Filter Bank Module                | Per-channel FIR filters                        | Common (Signal)  |
| LAYER2   | M7     | Demodulation Module                       | Magnitude/phase extraction                     | Common (Signal)  |
| LAYER2   | M8     | Calibration Module                        | Gain/offset/phase correction                   | Common (Signal)  |
| LAYER3   | M9     | Syndrome Detector Module                  | Thresholding, bit extraction                   | Module 1         |
| LAYER3   | M10    | Syndrome Classifier Module                | Weighting, basic classification                | Module 1         |
| LAYER3   | M11    | Defect Weight Calculator Module           | Defect counts/rates per stabilizer            | M1 + M2          |
| LAYER3   | M12    | Error History Buffer Module               | Stores recent syndrome/defect history          | M1 + M2          |
| LAYER4   | M13    | State Encoder Module                      | Feature encoder for RL/ML policies             | M1 + M2          |
| LAYER4   | M14    | Policy Network Module                     | NN/MLP inference core                          | M1 (decoder), M2 (cooling) |
| LAYER4   | M15    | Action Decoder Module                     | Converts policy outputs to control actions     | M1 + M2          |
| LAYER4   | M16    | Experience Buffer Module                  | Logs (state, action, reward) tuples            | Common (Training) |
| LAYER5   | M17    | Cooling Rate Calculator Module            | Computes effective γ_eff for channels          | Module 2         |
| LAYER5   | M18    | Waveform Generator Module                 | Generates correction/cooling pulses            | M1 (corrections), M2 (cooling) |
| LAYER5   | M19    | Pulse Sequencer Module                    | Schedules gate/readout/cooling pulses          | Common (Control) |
| LAYER5   | M20    | Safety Interlock Module                   | Enforces power, timing, safety limits          | Common (Safety)  |
| LAYER6   | M21    | Lyapunov Function Monitor Module          | Computes Lyapunov/defect proxies               | Module 2         |
| LAYER6   | M22    | Performance Metrics Module                | Aggregates latency, error, throughput metrics  | Common (Metrics) |
| LAYER6   | M23    | Telemetry Module                          | Streams metrics/events to Desktop              | Common (Telemetry) |
| LAYER6   | M24    | Configuration Interface Module            | Applies config/updates from Desktop            | Common (Config)  |

Layers 1–2 correspond to **hardware & signal processing** (ADC/DAC, DDC, filtering).

Layer 3 bridges physical measurements to **logical defects**.

Layer 4 hosts **ML/RL policies** and associated feature encoders.

Layer 5 turns decisions into **physical actions** (corrections, cooling).

Layer 6 handles **monitoring, safety, telemetry, and configuration**.

Each module’s detailed behavior and data structures are specified in the relevant TSD parts:

- M9–M12 in Module 1 and Module 2 syndrome/defect sections.
- M13–M16 in ML decoder and cooling RL sections.
- M17–M20 in feedback/cooling and safety sections.
- M21–M24 in performance, observability, and config sections.

---

## 17. Signal Processing Pipeline

### 17.1 DDC & Filtering (Recap, Hardware View)

Corresponds to the **Syndrome Extraction** section but described at RTL level.

**Blocks:**
- **NCO + Mixer** per channel (complex multiply)
- **FIR filter** (32–128 taps)
- **Decimator** (CIC/FIR combination)

**Implementation Targets:**
- Pipeline depth: 8–16 cycles
- Max throughput: 1 complex sample/cycle @ `clk_fabric`
- Bit widths:
  - Input: 12–14 bits
  - Internal: 18–24 bits
  - Output: 16 bits

### 17.2 Calibration & Configuration Paths

Calibration parameters come from Desktop:

```yaml
signal_chain_calibration:
  channels:
    - id: 0
      gain_correction_db: -1.2
      phase_correction_deg: 3.5
      offset_i: 12
      offset_q: -15
    - id: 1
      ...
```

FPGA applies:

```c
I_corr = (I_raw - offset_i) * gain_i;
Q_corr = (Q_raw - offset_q) * gain_q;
```

Phase corrections implemented via 2×2 rotation matrix.

### 17.3 Readout Integration with QPU

Qcraft-FPGA assumes:

- Readout resonators mapped to ADC channels
- Frequency-multiplexed readout for multiple qubits
- Time-multiplexed readout sequences for large systems

Firmware must support:

1. **Readout Sequences** (per QEC round):
   ```yaml
   readout_sequence:
     - time_ns: 0
       action: "start_readout"
       channels: [0,1,2,3]
     - time_ns: 500
       action: "stop_readout"
       channels: [0,1,2,3]
   ```

2. **Measurement Windows**:
   - Time ranges where:
     - ADC samples should be captured
     - Module 2 (cooling) **must be off**

This readout/cooling mutual exclusion is enforced in hardware via a simple **time-window scheduler**.

### 17.4 Latency Budget Through Signal Chain

| **Stage**                  | **Typical Latency** |
|---------------------------|--------------------:|
| ADC + JESD Deserializer   | ~50 ns              |
| DDC Mixer                 | ~10 ns              |
| FIR Matched Filter        | 50–100 ns           |
| Demod + Threshold         | ~20 ns              |
| Syndrome Assembly         | ~20 ns              |
| **Total (Signal Chain)**  | **~150–200 ns**     |

These values feed directly into overall Module 1 latency budgets.

---

## 18. QICK Integration Layer

### 18.1 Design Goal

Qcraft-FPGA must be **compatible** with the QICK (Quantum Instrumentation Control Kit) ecosystem, meaning:

- Qcraft-FPGA firmware can run:
  - As a **standalone controller**, or
  - As a **QICK-controlled peripheral**.
- Control and readout primitives should map cleanly to QICK’s abstractions:
  - `Frequency`, `Phase`, `Amplitude`, `Waveform`, `Program`

### 18.2 Conceptual Mapping

| **Qcraft-FPGA Concept**     | **QICK Concept**        |
|----------------------------|-------------------------|
| ADC/DAC Channel            | QICK RF channel         |
| Readout Sequence           | QICK measurement program|
| Cooling Pulse              | QICK drive program      |
| LUT/ML Decoder             | External classical logic |
| FSM/QEC Program            | QICK experiment program |

Qcraft-FPGA focuses on **ultra-fast QEC logic**, while QICK orchestrates higher-level experiment scheduling, waveform design, and hardware bring-up.

### 18.3 Integration Modes

1. **Embedded Mode (Qcraft-FPGA as primary, QICK as client)**:
   - Qcraft-FPGA directly drives ADC/DAC
   - QICK:
     - Configures experiments via control-plane messages
     - Receives telemetry
   - Use case: error correction co-processor with tight latency constraints.

2. **Wrapper Mode (Qcraft-FPGA logic embedded in QICK bitstream)**:
   - Module 1 (QEC Decoder) and Module 2 (TDAQEC/AC) synthesized as FPGA modules inside a QICK RFSoC design
   - QICK Python API extended with:
     - `enable_qcraft_fpga_qec()`
     - `configure_qcraft_lut(...)`
     - `stream_qcraft_telemetry(...)`

3. **External Mode (Qcraft-FPGA board + QICK board)**:
   - QICK orchestrates experiments, Qcraft-FPGA acts as:
     - A digital companion via Ethernet/PCIe
     - Focus on decoding and cooling control
   - Data exchange over high-speed links.

### 18.4 QICK-Compatible Configuration Schema

Example YAML snippet QICK could generate for Qcraft-FPGA:

```yaml
qcraft_fpga:
  enabled: true
  connection:
    type: "ethernet"
    address: "192.168.1.50"
    port: 5000
  
  qec_config:
    module1_enabled: true
    module2_enabled: true
    code_family: "surface_code"
    code_distance: 5
    bundle_id: "pb_surface_d5_bundle_v3"
  
  waveform_export:
    # QICK-defined waveforms exported for Qcraft-FPGA usage
    pulses:
      - name: "readout_pulse"
        src: "qick_program:readout_ch0"
      - name: "cooling_pulse_s1"
        src: "qick_program:cooling_s1"
```

### 18.5 Timing & Trigger Integration

- Shared triggers:
  - `QEC_CYCLE_START`
  - `READOUT_START`
  - `READOUT_END`
- QICK can:
  - Trigger Qcraft-FPGA at top-of-round
  - Receive back flags such as:
    - `QEC_COMPLETE`
    - `QEC_FAULT`

Timing distribution:
- Use shared reference clock / timing network:
  - E.g. 10 MHz reference + PPS
  - Or White Rabbit / PTP for synchronization

---

## 19. Qubec Compatibility

### 19.1 Conceptual Requirements

For Qubec (or similar commercial control stacks), Qcraft-FPGA must:

- Provide a **minimal, well-documented API**:
  - Control-plane endpoints (REST, gRPC, or binary)
  - Data-plane telemetry formats
- Abstract away FPGA-specific implementation details behind:
  - Code-space IDs
  - Policy bundle IDs
  - High-level error correction modes

### 19.2 API Layer

High-level API endpoints (implementation-agnostic):

- `POST /qec/circuit` – Deploy circuit + QEC configuration
- `POST /qec/policy` – Upload/activate policy bundle
- `POST /qec/control` – Start/stop/pause/resume QEC
- `GET /qec/status` – Module and device health
- `GET /qec/telemetry` – Stream QEC telemetry

Qubec can call these via:
- Python bindings
- C/C++ SDK
- Command-line tools

### 19.3 Firmware Abstraction

Internally, Qcraft-FPGA remains the same; Qubec integration concerns:

- Packaging:
  - Firmware images and bitstreams
  - Configuration profiles per hardware SKU
- Documentation:
  - Supported QEC modes
  - Performance envelopes (latency, throughput)
- Testing:
  - Interoperability tests with Qubec hardware
  - Reference experiments (e.g. distance-3 surface code demo)

---

## 20. Configuration System Overview

Qcraft-FPGA configuration is specified via a **hierarchical YAML/JSON schema** consumed by QCraft-Desktop and translated into control-plane messages.

Top-level structure:

```yaml
qcraft_fpga_config:
  hardware:
    board_type: "rfsoc_ultrascale+"
    adc:
      sampling_rate_gsps: 2.0
      resolution_bits: 14
      num_channels: 32
    dac:
      sampling_rate_gsps: 2.0
      resolution_bits: 14
      num_channels: 32

  module1:   # Syndrome-Decoder-Feedback
    enabled: true
    code_space_id: "cs_surface_d5"
    qec_rounds:
      total_rounds: 10
      round_duration_ns: 10000
    syndrome_layout: { ... }
    lut_policy: { ... }
    ml_policy:  { ... }
    fsm_policy: { ... }

  module2:   # Qcraft-AC / TDAQEC
    enabled: true
    code_space_id: "cs_surface_d5"
    cooling_profiles: { ... }
    liouvillian_calibration: { ... }
    cooling_policy: { ... }

  telemetry:
    level: "detailed"      # "minimal" | "normal" | "detailed"
    stream_endpoint: "tcp://127.0.0.1:5555"

  training:
    enable_experience_logging: true
    experience_sampling_rate: 0.1   # fraction of rounds
    retrain_schedule_cron: "0 3 * * *"  # daily at 3am

  safety:
    max_cooling_power_fraction: 0.7
    max_qec_rate_hz: 1_000_000
    health_thresholds:
      degraded: 0.8
      unhealthy: 0.5
      critical: 0.3
```

Desktop is responsible for:

- Validating configuration against the schema.
- Translating each section into:
  - `CIRCUIT_DEPLOY`
  - `LUT_UPDATE`, `FSM_UPDATE`, `POLICY_UPDATE`, `CONFIG_UPDATE`
- Managing versioning and rollback of these configurations.

FPGA (via M24: Configuration Interface Module):

- Accepts or rejects configs based on:
  - Checksum validation
  - Compatibility (e.g., code_space match)
- Applies changes at safe boundaries (e.g., between QEC rounds).

---

## 21. Data Formats & Schemas

This section summarizes the most important data structures and message formats used across Qcraft-FPGA. Detailed definitions remain in the respective module sections.

### 21.1 Core Packets and Records

| Name              | Location (Section)                           | Purpose                               |
|-------------------|----------------------------------------------|---------------------------------------|
| `SyndromePacket`  | Module 1 – Syndrome Extraction               | Packs per-round syndrome bits + meta |
| `CorrectionTelemetry` | Module 1 – Feedback Controller          | Logs pre/post-correction syndromes   |
| `DefectRecord`    | Module 2 – Syndrome-Activated Cooling        | Aggregated defect counts/rates       |
| `ExperienceRecord`| RL Training & Policy Lifecycle               | RL (state, action, reward) tuples    |
| `CoolingChannel` / `LiouvillianConfig` | Module 2 – TDAQEC Theory | Encodes cooling jump operators       |

### 21.2 Configuration Messages

| Name                   | Section                            | Notes                            |
|------------------------|-------------------------------------|----------------------------------|
| `MsgHeader`            | Module 1 Protocol (Sec. 8)         | Common control-plane framing     |
| `CIRCUIT_DEPLOY`       | Module 1 Protocol (Sec. 8.3)       | FT circuit + QEC layout          |
| `LUT_UPDATE`           | Module 1 Protocol (Sec. 8.4)       | LUT contents and modes           |
| `FSM_UPDATE`           | Module 1 Protocol (Sec. 8.5)       | QEC FSM definitions              |
| `POLICY_UPDATE`        | Policy Mechanism (Sec. 9)          | LUT/ML/cooling policy bundles    |
| `CONFIG_UPDATE`        | Config System (Sec. 20)            | Low-level hardware/config params |

Schema details for these messages are defined in `configs/schema.yaml`.

### 21.3 Policy and Registry Schemas

- **PolicyBundle**: groups LUT, ML, cooling, and FSM policies under a single bundle ID.
- **PolicyRegistry**: global registry tracking status (active/shadow/deprecated), tags, and retention policy.

These are described in:
- Module 1 Policy Update (Sec. 9)
- RL Training & Policy Lifecycle (Sec. 10)

---

## 22. LUT & FSM Specifications

### 22.1 LUT Specifications

LUT tables for Module 1 follow the `LUT_Decoder` and `LUT_Entry` structures:

- Hash-based lookup with CRC32 syndrome hashes.
- Multi-level design (L1/L2/L3) for latency vs capacity trade-offs.
- Confidence scores and access counters for telemetry-driven pruning.

Key design points:

- `syndrome_bits` and `correction_bits` must match the active code_space.
- `confidence` fields are calibrated using post-correction telemetry.
- LUT update modes (`REPLACE`, `INCREMENTAL`, `DELETE`) determine atomicity and timing guarantees.

### 22.2 FSM Specifications

QEC FSMs are specified in a YAML DSL (Sec. 8.5) with:

- Explicit `states`, `actions`, and `transitions`.
- Mapping from FSM actions to hardware modules (readout, decode, correct, log).

FPGA compiles FSM specs into compact state tables and condition-evaluator logic. The same mechanism can be extended for higher-level experiment FSMs if needed.

---

## 23. Telemetry & Monitoring Schemas

Telemetry messages use lightweight JSON/MsgPack records, including:

- Per-round metrics (Module 1 and 2) with policy bundle IDs and health scores.
- Liouvillian health metrics (Module 2) with defect rates and Lyapunov estimates.
- Event logs using `EventRecord` structures.

These records are designed to be:

- Machine-parseable for automated analysis and MLOps pipelines.
- Human-inspectable for debugging and visualization.

See Sec. 28 (Health, Uncertainty, and Observability) for examples of metric payloads.

---

# PART VI: VALIDATION & DEPLOYMENT

## 24. Performance Requirements

### 24.1 Latency Targets (Summary)

From earlier sections, consolidated:

| **Path**                             | **Target Latency** |
|-------------------------------------|-------------------:|
| ADC → Syndrome (Module 1)           | < 500 ns           |
| Syndrome → LUT correction           | < 200 ns           |
| Syndrome → ML correction            | < 1 μs             |
| Correction → DAC output             | < 350 ns           |
| **Total M1 (syndrome→correction)**  | **< 2 μs**         |
| Cooling update (Module 2)           | < 100 ns (rate update) |
| Policy hot-swap activation          | ≤ 1 QEC round      |

### 24.2 Throughput & Capacity

- QEC cycle frequency: up to **1 MHz** (1 μs cycles) for small codes
- Supported:
  - Up to ~100 logical qubits (Module 1) on high-end FPGAs
  - Up to ~50 logical qubits with combined Module 1 + 2

### 24.3 Reliability & Uptime

- MTBF target: **≥ 24 hours** continuous QEC operation
- Mean time to recover from non-fatal error: **< 10 seconds**
- Error detection coverage:
  - ≥ 99% of internal faults should be detected and reported

---

## 25. Verification & Validation

### 25.1 Verification Strategy

1. **Unit-Level RTL Verification**
   - DDC, filters, demod, syndrome extract
   - LUT and ML decoder cores
   - Pulse sequencer and DAC interface
   - Liouvillian engine and cooling controller

2. **Module-Level Simulation**
   - Module 1:
     - Stimulus: synthetic syndrome sequences, real QEC traces
     - Checks: latency, correction correctness, error statistics
   - Module 2:
     - Stimulus: defect time series + noise models
     - Checks: cooling response, stability metrics

3. **Hardware-in-the-Loop (HIL) with DigitalTwinQPU**
   - Use DigitalTwinQPU to:
     - Generate realistic noisy circuits
     - Measure improvements in logical error rate with Qcraft-FPGA in the loop

4. **End-to-End System Tests**
   - QCraft-Desktop → Qcraft-FPGA → DigitalTwin/Real QPU
   - Scenarios:
     - Distance-3 surface code benchmark
     - Distance-5/7 stress tests
     - Correlated-noise scenarios with and without Module 2

### 25.2 KPIs

Examples (to be refined experimentally):

- Logical error rate improvement vs. baseline:
  - **≥ 10×** improvement for selected TDAQEC + QEC configurations
- Latency compliance:
  - ≥ 99.9% of M1 corrections within 2 μs
- Cooling efficiency:
  - Reduction in average defect rates by ≥ 50% for Module 2 active
- Policy adaptation:
  - Time to recover (improve) after noise drift: < N circuits

### 25.3 Test Matrix

Dimensions:

- Code distance: d=3,5,7
- Hardware backends: ideal sim, DigitalTwinQPU, (real QPU later)
- Noise models: depolarizing, biased, correlated, drifting
- Modes: M1 only, M2 only, Hybrid

---

## 26. Deployment Guidelines

### 26.1 Build & Configuration

- Firmware delivery artifacts:
  - FPGA bitstream(s)
  - Default configuration YAMLs:
    - `qec_default_surface_d3.yaml`
    - `qec_default_surface_d5.yaml`
    - `cooling_profiles_default.yaml`
  - QCraft-Desktop integration config:
    - Connection info, policy bundle registry

### 26.2 Lab Deployment Steps (Example)

1. **Hardware Bring-Up**
   - Power-on FPGA board
   - Program bitstream
   - Verify ADC/DAC link status (JESD lock, clock lock)

2. **QCraft-Desktop Link**
   - Configure connection (PCIe/Ethernet)
   - Run self-test:
     - `STATUS_QUERY`
     - Loopback tests for CP/DP

3. **QEC Smoke Test**
   - Deploy simple repetition code circuit
   - Run short QEC session:
     - Validate basic syndrome extraction and corrections
   - Inspect telemetry in QCraft-Desktop UI

4. **TDAQEC/Module 2 Enablement**
   - Deploy Liouvillian calibration config
   - Enable Module 2 in **low_power** profile
   - Validate cooling metrics and stability

5. **Production Experiment**
   - Switch to target QEC configuration (e.g. surface code d=5)
   - Enable hybrid M1+M2 mode
   - Record long-run telemetry and benchmarks

---

## 27. Safety & Error Handling

### 27.1 Fault Classes

1. **Soft Faults (Recoverable)**
   - Transient ADC overflows
   - Temporary link glitches
   - Decoder timeouts

2. **Hard Faults (Latched)**
   - Persistent desynchronization
   - Invalid configuration (checksum mismatch)
   - Repeated policy activation failures

3. **Critical Faults (Emergency)**
   - Thermal/power budget violations
   - Cooling instability (Lyapunov proxy increasing uncontrollably)
   - QEC logic entering undefined state

### 27.2 Fault Handling Policy

- **Soft Faults:**
  - Log event with context
  - Attempt automatic retry (limited count)
  - Escalate to desktop if repeated

- **Hard Faults:**
  - Transition Module 1/2 to `FAULT` state
  - Halt QEC operations
  - Keep telemetry streaming
  - Require explicit `RESET`/`CLEAR_FAULT` from Desktop

- **Critical Faults:**
  - Immediately:
    - Disable all cooling and correction pulses
    - Leave qubits idling or in safe hold
  - Notify Desktop with highest priority `ERROR_EVENT`
  - Require operator intervention

### 27.3 Safety Interlocks

- **Configuration Interlock:**
  - QEC cannot start unless:
    - Valid policy bundle loaded
    - Calibration checksums match
    - Hardware self-tests pass

- **Power Interlock (Module 2):**
  - Hard upper bound on average cooling power
  - If exceeded:
    - Force Module 2 into `SAFE_IDLE`
    - Notify Desktop

- **Timing Interlock:**
  - Enforce non-overlap between:
    - Readout windows
    - High-amplitude cooling bursts

### 27.4 Audit & Logging

Qcraft-FPGA maintains a rolling event log (exportable via Desktop):

```c
typedef struct {
    uint64_t timestamp_ns;
    uint16_t severity;    // INFO, WARN, ERROR, CRITICAL
    uint16_t module;      // 0=M1, 1=M2, 2=IO, 3=MGMT
    uint32_t code;        // event code
    uint32_t data0;
    uint32_t data1;
} EventRecord;
```

- Desktop can:
  - Pull logs periodically
  - Correlate with experiment metadata
  - Generate human-readable reports

---

## 29. ASIC Implementation Considerations

### 29.1 Scope and Assumptions

These requirements apply when porting Qcraft-FPGA (especially Module 2/TDAQEC) to a dedicated ASIC.

**Technology assumptions (example):**
- 22 nm FD-SOI (or similar), 0.7–0.9 V core
- Target digital core clock: 1–2 GHz
- Operating environment: cryogenic (e.g. 4 K) or near-cryogenic with strict power budgets

### 29.2 Numerical Precision and Fixed-Point Design

Recommended fixed-point formats:

| Signal Class                 | Example Signals            | Suggested Format | Notes                                |
|-----------------------------|---------------------------|------------------|--------------------------------------|
| IQ Samples                  | Readout ADC samples       | Q2.14            | Matches 16-bit ADC, symmetric       |
| Defect Weights \(v_j\)     | Output of defect module   | Q1.15            | \(v_j \in [0,1]\)                  |
| Total Lyapunov \(V\)       | Sum of \(v_j\)           | Q4.12            | Guard bits for up to ~16 stabilizers|
| Cooling Rates \(\gamma_{j,k}\) | CoolingRate module output | Q2.14            | Normalized [0,2] range              |
| RL Inputs                   | Encoded state vector      | Q1.15            | Normalized via running mean/std     |
| RL Weights                  | Policy/value networks     | Q1.7             | 8‑bit weights, symmetric range      |
| RL Activations              | Hidden layer outputs      | Q2.6             | 8‑bit activations with headroom     |

**CKL Preservation Under Quantization**

Quantization error must not break CKL constraints. In particular:

- Effective cooling rates \(\tilde{\gamma}_{\text{cool}}\) must satisfy
  \(|\tilde{\gamma}_{\text{cool}} - \gamma_{\text{cool}}| \le \delta_\gamma\)
  with \(\tilde{\gamma}_{\text{cool}} \ge (1 + m_\gamma/2) \cdot \gamma_{\text{phys}}^{\text{est}}\).
- Fixed-point reward and Lyapunov computations must maintain **monotone decrease** of Lyapunov within tolerance.

### 29.3 Power and Area Targets

Example ASIC resource targets:

```yaml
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

### 29.4 Memory Architecture and DFT

- **On-chip SRAM macros** for:
  - RL weights (quantized)
  - Experience buffer metadata (if any on-chip logging is kept)
  - Configuration registers and CKL parameters
- **Retention strategy**:
  - Define which memories must be retained across resets vs reloaded from host.

DFT/bring-up hooks:

```yaml
asic_dft:
  scan:
    enabled: true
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

### 29.5 ASIC-Specific Safety

- Provide **hardware kill-switch** bits for RL and cooling (e.g. `RL_ENABLE`, `COOLING_ENABLE`).
- Ensure fail-safe defaults:
  - After reset, default to RL disabled and conservative cooling profile.
- Keep CKL and thermal budget invariants enforceable even if RL firmware misbehaves.

---

## 30. External Specifications, Glossary, and References

### 30.1 External Specification Files

The following companion documents provide machine-readable and detailed specifications:

- `configs/schema.yaml` – Complete configuration schema for Qcraft-FPGA.
- `docs/interfaces.md` – Detailed module interface definitions (ports, buses, timing).
- `docs/resource_estimates.md` – FPGA/ASIC resource estimates per module and per target device.

### 30.2 Glossary

| Term               | Definition |
|--------------------|------------|
| **TDAQEC**         | Thermodynamic Dissipative Autonomous Quantum Error Correction |
| **CKL**            | Continuous Knill-Laflamme conditions for fault-tolerant cooling |
| **Lyapunov Function** | \(V(\rho) = \sum_j \text{Tr}[P_j^{(-)} \rho]\); measures distance from code space |
| **Syndrome**       | Measurement outcome indicating presence/location of errors |
| **Stabilizer**     | Operator \(S_j\) with eigenvalues ±1 used to detect errors |
| **Cooling Rate**   | \(\gamma_{j,k}\); rate of dissipative error-correction jumps |
| **Spectral Gap**   | \(\Delta\); rate of convergence to steady state under Liouvillian |
| **Code Distance**  | \(d\); minimum weight of undetectable logical error |

### 30.3 References

1. Mondal & Sazim, "Cooling for Correction: A Continuous Knill-Laflamme Framework for Thermodynamic Fault Tolerance" (TDAQEC1).
2. Mondal & Sazim, "Syndrome-Activated Cooling for Autonomous Quantum Error Correction" (TDAQEC2).
3. Zeng et al., "Approximate Autonomous Quantum Error Correction with Reinforcement Learning", PRL 131, 050601 (2023).
4. Fowler et al., "Surface codes: Towards practical large-scale quantum computation", PRA 86, 032324 (2012).

---

## 28. Health, Uncertainty, and Observability

### 28.1 Health Score Definition

Qcraft-FPGA exposes a **scalar health score** (H ∈ [0,1]) per module and per code space:

- H = 1.0: fully healthy
- H ≈ 0.5: degraded but usable
- H ≈ 0.0: unhealthy / unsafe

Example aggregation (Desktop-side, using telemetry):

H = w1 (1 - L_hat) + w2 (1 - V_norm) + w3 (1 - P_norm) + w4 (1 - U_norm)

Where:

- L_hat: normalized logical error rate estimate
- V_norm: normalized Lyapunov / defect proxy
- P_norm: normalized power usage fraction
- U_norm: normalized uncertainty (model confidence)
- w_i: weights, sum w_i = 1

### 28.2 Health Classes

| **H Range**         | **Class**    | **Interpretation**                            | **Actions**                                  |
|---------------------|--------------|-----------------------------------------------|----------------------------------------------|
| H ≥ 0.8             | Healthy      | Within design envelope                        | Normal operation                             |
| 0.5 ≤ H < 0.8       | Degraded     | Acceptable but trending worse                 | Increase monitoring, consider retraining     |
| 0.3 ≤ H < 0.5       | Unhealthy    | Outside nominal envelope                      | Suggest policy change / reduced operation    |
| H < 0.3             | Critical     | Unsafe or unstable                            | Enter FAULT/SAFE mode, require intervention  |

### 28.3 Uncertainty Estimation

For ML/RL policies, Qcraft-FPGA derives **uncertainty estimates** from:

- Decoder confidence distributions (Module 1):
  - Track empirical distribution of `decoder_confidence` vs actual post-correction syndrome weight.
- Cooling policy variability (Module 2):
  - Track variance in outcomes (defect rates) under similar states.

Desktop may augment this with ensemble models or MC-dropout. The resulting U_norm ∈ [0,1] feeds into the health score.

### 28.4 Health-Driven Actions

When health degrades:

- Healthy → Degraded:
  - Increase telemetry frequency.
  - Schedule retraining jobs.
  - Optionally enable shadow policies for experimentation.

- Degraded → Unhealthy:
  - Reduce experiment aggressiveness (e.g., fewer logical qubits).
  - Increase Module 1 QEC frequency.
  - Reduce Module 2 cooling aggressiveness if suspected instability.

- Unhealthy → Critical:
  - Automatically:
    - Disable Module 2 drives (or reduce to low_power profile).
    - Optionally halt Module 1 QEC and freeze experiment.
  - Require explicit operator confirmation to resume.

### 28.5 Observability & Visualization

Qcraft-FPGA exposes:

1. **Metrics Stream** (high-rate):
   - Per-round/per-window statistics (syndrome weights, latencies, cooling power, health scores).
2. **Event Log** (low-rate):
   - Faults, warnings, policy changes, mode switches.

Example metric message:

```json
{
  "timestamp_ns": 1234567890,
  "module": "module1",
  "code_space_id": "cs_surface_d5",
  "round_index": 42,
  "health_score": 0.91,
  "metrics": {
    "syndrome_weight_mean": 2.3,
    "decoder_latency_ns_p95": 1700,
    "lut_hit_rate": 0.86,
    "logical_error_rate_est": 2.0e-4
  }
}
```

QCraft-Desktop and external stacks (QICK, Qubec, lab tooling) can subscribe to these streams and feed time-series databases and dashboards (e.g., Prometheus, Grafana) for live monitoring.

# PART VI: VALIDATION & DEPLOYMENT

## 24. Performance Requirements

### 24.1 Latency Targets (Summary)

From earlier sections, consolidated:

| **Path**                             | **Target Latency** |
|-------------------------------------|-------------------:|
| ADC → Syndrome (Module 1)           | < 500 ns           |
| Syndrome → LUT correction           | < 200 ns           |
| Syndrome → ML correction            | < 1 μs             |
| Correction → DAC output             | < 350 ns           |
| **Total M1 (syndrome→correction)**  | **< 2 μs**         |
| Cooling update (Module 2)           | < 100 ns (rate update) |
| Policy hot-swap activation          | ≤ 1 QEC round      |

### 24.2 Throughput & Capacity

- QEC cycle frequency: up to **1 MHz** (1 μs cycles) for small codes
- Supported:
  - Up to ~100 logical qubits (Module 1) on high-end FPGAs
  - Up to ~50 logical qubits with combined Module 1 + 2

### 24.3 Reliability & Uptime

- MTBF target: **≥ 24 hours** continuous QEC operation
- Mean time to recover from non-fatal error: **< 10 seconds**
- Error detection coverage:
  - ≥ 99% of internal faults should be detected and reported

---

## 25. Verification & Validation

### 25.1 Verification Strategy

1. **Unit-Level RTL Verification**
   - DDC, filters, demod, syndrome extract
   - LUT and ML decoder cores
   - Pulse sequencer and DAC interface
   - Liouvillian engine and cooling controller

2. **Module-Level Simulation**
   - Module 1:
     - Stimulus: synthetic syndrome sequences, real QEC traces
     - Checks: latency, correction correctness, error statistics
   - Module 2:
     - Stimulus: defect time series + noise models
     - Checks: cooling response, stability metrics

3. **Hardware-in-the-Loop (HIL) with DigitalTwinQPU**
   - Use DigitalTwinQPU to:
     - Generate realistic noisy circuits
     - Measure improvements in logical error rate with Qcraft-FPGA in the loop

4. **End-to-End System Tests**
   - QCraft-Desktop → Qcraft-FPGA → DigitalTwin/Real QPU
   - Scenarios:
     - Distance-3 surface code benchmark
     - Distance-5/7 stress tests
     - Correlated-noise scenarios with and without Module 2

### 25.2 KPIs

Examples (to be refined experimentally):

- Logical error rate improvement vs. baseline:
  - **≥ 10×** improvement for selected TDAQEC + QEC configurations
- Latency compliance:
  - ≥ 99.9% of M1 corrections within 2 μs
- Cooling efficiency:
  - Reduction in average defect rates by ≥ 50% for Module 2 active
- Policy adaptation:
  - Time to recover (improve) after noise drift: < N circuits

### 25.3 Test Matrix

Dimensions:

- Code distance: d=3,5,7
- Hardware backends: ideal sim, DigitalTwinQPU, (real QPU later)
- Noise models: depolarizing, biased, correlated, drifting
- Modes: M1 only, M2 only, Hybrid

---

## 26. Deployment Guidelines

### 26.1 Build & Configuration

- Firmware delivery artifacts:
  - FPGA bitstream(s)
  - Default configuration YAMLs:
    - `qec_default_surface_d3.yaml`
    - `qec_default_surface_d5.yaml`
    - `cooling_profiles_default.yaml`
  - QCraft-Desktop integration config:
    - Connection info, policy bundle registry

### 26.2 Lab Deployment Steps (Example)

1. **Hardware Bring-Up**
   - Power-on FPGA board
   - Program bitstream
   - Verify ADC/DAC link status (JESD lock, clock lock)

2. **QCraft-Desktop Link**
   - Configure connection (PCIe/Ethernet)
   - Run self-test:
     - `STATUS_QUERY`
     - Loopback tests for CP/DP

3. **QEC Smoke Test**
   - Deploy simple repetition code circuit
   - Run short QEC session:
     - Validate basic syndrome extraction and corrections
   - Inspect telemetry in QCraft-Desktop UI

4. **TDAQEC/Module 2 Enablement**
   - Deploy Liouvillian calibration config
   - Enable Module 2 in **low_power** profile
   - Validate cooling metrics and stability

5. **Production Experiment**
   - Switch to target QEC configuration (e.g. surface code d=5)
   - Enable hybrid M1+M2 mode
   - Record long-run telemetry and benchmarks

---

## 27. Safety & Error Handling

### 27.1 Fault Classes

1. **Soft Faults (Recoverable)**
   - Transient ADC overflows
   - Temporary link glitches
   - Decoder timeouts

2. **Hard Faults (Latched)**
   - Persistent desynchronization
   - Invalid configuration (checksum mismatch)
   - Repeated policy activation failures

3. **Critical Faults (Emergency)**
   - Thermal/power budget violations
   - Cooling instability (Lyapunov proxy increasing uncontrollably)
   - QEC logic entering undefined state

### 27.2 Fault Handling Policy

- **Soft Faults:**
  - Log event with context
  - Attempt automatic retry (limited count)
  - Escalate to desktop if repeated

- **Hard Faults:**
  - Transition Module 1/2 to `FAULT` state
  - Halt QEC operations
  - Keep telemetry streaming
  - Require explicit `RESET`/`CLEAR_FAULT` from Desktop

- **Critical Faults:**
  - Immediately:
    - Disable all cooling and correction pulses
    - Leave qubits idling or in safe hold
  - Notify Desktop with highest priority `ERROR_EVENT`
  - Require operator intervention

### 27.3 Safety Interlocks

- **Configuration Interlock:**
  - QEC cannot start unless:
    - Valid policy bundle loaded
    - Calibration checksums match
    - Hardware self-tests pass

- **Power Interlock (Module 2):**
  - Hard upper bound on average cooling power
  - If exceeded:
    - Force Module 2 into `SAFE_IDLE`
    - Notify Desktop

- **Timing Interlock:**
  - Enforce non-overlap between:
    - Readout windows
    - High-amplitude cooling bursts

### 27.4 Audit & Logging

Qcraft-FPGA maintains a rolling event log (exportable via Desktop):

```c
typedef struct {
    uint64_t timestamp_ns;
    uint16_t severity;    // INFO, WARN, ERROR, CRITICAL
    uint16_t module;      // 0=M1, 1=M2, 2=IO, 3=MGMT
    uint32_t code;        // event code
    uint32_t data0;
    uint32_t data1;
} EventRecord;
```

- Desktop can:
  - Pull logs periodically
  - Correlate with experiment metadata
  - Generate human-readable reports

---
