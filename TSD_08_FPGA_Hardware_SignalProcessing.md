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

### 26.3 Cloud Connectivity Register Map

The following AXI-Lite accessible registers are implemented in `config_regs.sv` for cloud integration via the on-prem `qcraft-fpga-bridge` agent.

#### Module 2 (TDAQEC) Config Registers — Cloud Connectivity Region (ADDR 200-215)

| Address | Name | R/W | Default | Description |
|---------|------|-----|---------|-------------|
| 200 (0xC8) | ADDR_BOARD_ID | RO | 0x00000216 | Board type ID (ZCU216=0x216) |
| 201 (0xC9) | ADDR_FPGA_PART_ID | RO | 0x00000000 | FPGA part number upper 32 bits |
| 202 (0xCA) | ADDR_FPGA_PART_ID_LO | RO | 0x00000000 | FPGA part number lower 32 bits |
| 203 (0xCB) | ADDR_BUILD_SHA | RO | 0x00000000 | Git SHA upper 32 bits (set at build) |
| 204 (0xCC) | ADDR_BUILD_SHA_LO | RO | 0x00000000 | Git SHA lower 32 bits |
| 205 (0xCD) | ADDR_TLM_CTRL | RW | 0x23280000 | [31:16]=dest_port(9000), [0]=net_enable, [1]=data_valid |
| 206 (0xCE) | ADDR_TLM_DEST_IP_HI | RW | 0xC0A8 | Destination IP upper 16 bits (192.168.x.x) |
| 207 (0xCF) | ADDR_TLM_DEST_IP_LO | RW | 0x0001 | Destination IP lower 16 bits |
| 208 (0xD0) | ADDR_TLM_DEST_PORT | RW | 0x2328 | Destination UDP port (mirrors TLM_CTRL[31:16]) |
| 209 (0xD1) | ADDR_TLM_SAMPLE_PERIOD | RW | 0x0064 | Telemetry sample period in QEC cycles (default=100) |
| 210 (0xD2) | ADDR_MODULE_CTRL | RW | 0x0003 | [0]=M1 enable, [1]=M2 enable (default: both enabled) |
| 211 (0xD3) | ADDR_CAPABILITY_FLAGS | RO | — | [0]=has_m1, [1]=has_m2, [2]=has_jesd204b, [3]=has_ethernet, [8:12]=max_n_stab, [16:20]=max_code_distance |
| 212 (0xD4) | ADDR_LINK_STATUS | RO | — | [0]=jesd204b_link_up, [1]=qec_core_active, [2]=safety_ok, [16]=tlm_net_active |
| 213 (0xD5) | ADDR_HEARTBEAT | RO | — | Free-running 32-bit counter (agent reads twice to verify alive) |
| 214 (0xD6) | ADDR_UPTIME_CYCLES_HI | RO | — | Uptime counter upper 32 bits |
| 215 (0xD7) | ADDR_UPTIME_CYCLES_LO | RO | — | Uptime counter lower 32 bits |

**Telemetry streaming (FR-007)**: The `telemetry_streamer` module is instantiated inside `tdaqec_top` and connected to the M2 datapath. It produces a 128-bit telemetry packet (2×64-bit AXI-Stream words) containing timestamp, v_total, defect_count, action, gamma_effective, CKL flags, and custom fields. The AXI-Stream output is propagated through `tdaqec_fpga_top` → `qcraft_fpga_top` → top-level ports, where it can be connected to a DMA engine for host streaming.

**Runtime module enable/disable**: Writing 0x0001 to ADDR_MODULE_CTRL(210) enables only M1, 0x0002 enables only M2, 0x0003 enables both (default). M1 outputs (`qec_complete_o`, `qec_fault_o`, `m1_corr_cmd_valid_o`, `m1_tlm_tvalid_o`) are gated by `module_ctrl_i[0]`.

#### Module 1 (QEC Decoder) Config Registers — Cloud Connectivity Region (ADDR 0x80+)

| Address | Name | R/W | Default | Description |
|---------|------|-----|---------|-------------|
| 0x0080 | ADDR_M1_FW_VERSION | RO | 0x010000 | Module 1 firmware version v1.0.0 |
| 0x0084 | ADDR_M1_HEARTBEAT | RO | — | Free-running 32-bit counter |
| 0x0088 | ADDR_M1_UPTIME_HI | RO | — | Uptime upper 32 bits |
| 0x008C | ADDR_M1_UPTIME_LO | RO | — | Uptime lower 32 bits |
| 0x0090 | ADDR_M1_CAPABILITY | RO | 0x0040003F | [0]=has_decoder_engine, [1]=has_ml_decoder, [2]=has_lut, [3]=has_uf, [4]=has_telemetry, [5]=has_qubit_mapping, [8:12]=max_n_stab, [16:20]=max_code_distance |
| 0x0094 | ADDR_M1_STATUS | RO | — | [0]=syndrome_enabled, [2:1]=decoder_mode, [4]=module_control_active, [8]=map_enabled |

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

### 26.3 Cloud Connectivity Register Map

The following AXI-Lite accessible registers are implemented in `config_regs.sv` for cloud integration via the on-prem `qcraft-fpga-bridge` agent.

#### Module 2 (TDAQEC) Config Registers — Cloud Connectivity Region (ADDR 200-215)

| Address | Name | R/W | Default | Description |
|---------|------|-----|---------|-------------|
| 200 (0xC8) | ADDR_BOARD_ID | RO | 0x00000216 | Board type ID (ZCU216=0x216) |
| 201 (0xC9) | ADDR_FPGA_PART_ID | RO | 0x00000000 | FPGA part number upper 32 bits |
| 202 (0xCA) | ADDR_FPGA_PART_ID_LO | RO | 0x00000000 | FPGA part number lower 32 bits |
| 203 (0xCB) | ADDR_BUILD_SHA | RO | 0x00000000 | Git SHA upper 32 bits (set at build) |
| 204 (0xCC) | ADDR_BUILD_SHA_LO | RO | 0x00000000 | Git SHA lower 32 bits |
| 205 (0xCD) | ADDR_TLM_CTRL | RW | 0x23280000 | [31:16]=dest_port(9000), [0]=net_enable, [1]=data_valid |
| 206 (0xCE) | ADDR_TLM_DEST_IP_HI | RW | 0xC0A8 | Destination IP upper 16 bits (192.168.x.x) |
| 207 (0xCF) | ADDR_TLM_DEST_IP_LO | RW | 0x0001 | Destination IP lower 16 bits |
| 208 (0xD0) | ADDR_TLM_DEST_PORT | RW | 0x2328 | Destination UDP port (mirrors TLM_CTRL[31:16]) |
| 209 (0xD1) | ADDR_TLM_SAMPLE_PERIOD | RW | 0x0064 | Telemetry sample period in QEC cycles (default=100) |
| 210 (0xD2) | ADDR_MODULE_CTRL | RW | 0x0003 | [0]=M1 enable, [1]=M2 enable (default: both enabled) |
| 211 (0xD3) | ADDR_CAPABILITY_FLAGS | RO | — | [0]=has_m1, [1]=has_m2, [2]=has_jesd204b, [3]=has_ethernet, [8:12]=max_n_stab, [16:20]=max_code_distance |
| 212 (0xD4) | ADDR_LINK_STATUS | RO | — | [0]=jesd204b_link_up, [1]=qec_core_active, [2]=safety_ok, [16]=tlm_net_active |
| 213 (0xD5) | ADDR_HEARTBEAT | RO | — | Free-running 32-bit counter (agent reads twice to verify alive) |
| 214 (0xD6) | ADDR_UPTIME_CYCLES_HI | RO | — | Uptime counter upper 32 bits |
| 215 (0xD7) | ADDR_UPTIME_CYCLES_LO | RO | — | Uptime counter lower 32 bits |

**Telemetry streaming (FR-007)**: The `telemetry_streamer` module is instantiated inside `tdaqec_top` and connected to the M2 datapath. It produces a 128-bit telemetry packet (2×64-bit AXI-Stream words) containing timestamp, v_total, defect_count, action, gamma_effective, CKL flags, and custom fields. The AXI-Stream output is propagated through `tdaqec_fpga_top` → `qcraft_fpga_top` → top-level ports, where it can be connected to a DMA engine for host streaming.

**Runtime module enable/disable**: Writing 0x0001 to ADDR_MODULE_CTRL(210) enables only M1, 0x0002 enables only M2, 0x0003 enables both (default). M1 outputs (`qec_complete_o`, `qec_fault_o`, `m1_corr_cmd_valid_o`, `m1_tlm_tvalid_o`) are gated by `module_ctrl_i[0]`.

#### Module 1 (QEC Decoder) Config Registers — Cloud Connectivity Region (ADDR 0x80+)

| Address | Name | R/W | Default | Description |
|---------|------|-----|---------|-------------|
| 0x0080 | ADDR_M1_FW_VERSION | RO | 0x010000 | Module 1 firmware version v1.0.0 |
| 0x0084 | ADDR_M1_HEARTBEAT | RO | — | Free-running 32-bit counter |
| 0x0088 | ADDR_M1_UPTIME_HI | RO | — | Uptime upper 32 bits |
| 0x008C | ADDR_M1_UPTIME_LO | RO | — | Uptime lower 32 bits |
| 0x0090 | ADDR_M1_CAPABILITY | RO | 0x0040003F | [0]=has_decoder_engine, [1]=has_ml_decoder, [2]=has_lut, [3]=has_uf, [4]=has_telemetry, [5]=has_qubit_mapping, [8:12]=max_n_stab, [16:20]=max_code_distance |
| 0x0094 | ADDR_M1_STATUS | RO | — | [0]=syndrome_enabled, [2:1]=decoder_mode, [4]=module_control_active, [8]=map_enabled |

### 26.4 Implementation Status & Bug Fixes (v1.3.0)

#### Critical Bugs Fixed
| Bug ID | File | Description | Status |
|--------|------|-------------|--------|
| B-04/05 | config_regs.sv | Double-driven heartbeat_counter and uptime_cycles (assigned in ff_block AND separate always_ff) | FIXED — removed duplicate increments from ff_block |
| B-06-11 | ml_decoder.sv | All always_ff blocks used blocking assignments (=) instead of non-blocking (<=) | FIXED — all 12 always_ff blocks converted to <= |
| B-03 | qcraft_fpga_top.sv | gate_sync_controller connected to gated outputs (m1_corr_cmd_valid_o) instead of internal signals | FIXED — connected to m1_corr_cmd_valid_int and m1_corr_cmd_int |
| B-01 | weight range | cfg_addr_i >= ADDR_WEIGHT0 caught ALL addresses >= 16, including cloud registers 200-215 | FIXED — bounded to (cfg_addr_i >= ADDR_WEIGHT0) && (cfg_addr_i < ADDR_WEIGHT0 + N_STAB) |

#### High-Priority Bugs Fixed
| Bug ID | File | Description | Status |
|--------|------|-------------|--------|
| B-25 | state_encoder.sv | v_delta always computed zero (subtracted v_history[HISTORY_LEN-1] which was just updated to v_scaled) | FIXED — uses v_history[HISTORY_LEN-2] |
| B-19 | waveform_generator.sv | Phase offset accumulated every cycle, causing NCO frequency drift | FIXED — phase_offset removed from accumulator |
| B-14 | telemetry_streamer.sv | Read FSM off-by-one: RD_WORD0 read from rd_ptr+1 instead of rd_ptr | FIXED — reads from rd_ptr |
| B-12 | jesd204b_wrapper.sv | DAC FIFO memory write used blocking assignment | FIXED — converted to non-blocking |

#### Medium-Priority Bugs Fixed
| Bug ID | File | Description | Status |
|--------|------|-------------|--------|
| B-08 | ckl_monitor.sv | Mean calculation included uninitialized history entries (zeros) | FIXED — added hist_count tracker, only sums valid entries |
| B-09 | axi_stream_dma_readout.sv | Counter wrap when dma_count_i=0 caused infinite DMA | FIXED — added dma_count_i != 0 guard |
| B-13 | m1_ctrl_telemetry.sv | heartbeat_reg/uptime_reg used before declaration | FIXED — moved declarations before read path |
| B-14 | module1_top.sv | decoder_mode_ctrl implicitly declared (missing logic statement) | FIXED — already declared at line 72, removed duplicate |

#### Features Implemented This Session
| Feature | File | Description |
|---------|------|-------------|
| Telemetry streaming (FR-007) | tdaqec_top.sv | telemetry_streamer instantiated and connected to M2 datapath |
| Cloud connectivity ports | tdaqec_top, tdaqec_fpga_top, qcraft_fpga_top | AXI-Stream telemetry propagated through full hierarchy |
| M1 cloud registers | m1_ctrl_telemetry.sv | fw_version, heartbeat, uptime, capability_flags, module_status |
| M1 cloud ports | module1_top.sv, qcraft_fpga_top.sv | Cloud connectivity outputs exposed at top level |
| tdaqec_axi_top completion | tdaqec_axi_top.sv | All tdaqec_fpga_top ports connected, telemetry AXI-Stream exposed |

#### Test Coverage
| Test File | Module | Tests | Result |
|-----------|--------|-------|--------|
| test_config_cloud.py | config_regs | 7 | ALL PASS |
| test_telemetry_streamer.py | telemetry_streamer | 6 | ALL PASS |
| test_m1_cloud_regs.py | m1_ctrl_telemetry | 6 | ALL PASS |
| test_cic_droop.py | cic_droop_compensation | 3 | ALL PASS (regression) |
| Verilator lint | All 38 .sv files | 38 | ALL PASS |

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


### 27.A CKL Safety Property Verification Plan

This section specifies the formal verification plan for CKL safety properties implemented in RTL. Verification uses SystemVerilog Assertions (SVA) and targets both simulation coverage and formal model checking.

#### 27.A.1 SVA Properties (5 properties in ckl_safety_assertions.sv)

| Property ID | Assertion | TDAQEC Connection | Description |
|-------------|-----------|-------------------|-------------|
| CKL_ASSERT_1 | gamma_cool >= gamma_threshold | TDAQEC1 Thm 2 | Cooling rate never below latency-aware threshold |
| CKL_ASSERT_2 | gamma_threshold == gamma_phys * (1 + margin) * (1 + tau_fb / tau_ref) | TDAQEC1 Thm 2 | Threshold formula matches theorem exactly |
| CKL_ASSERT_3 | monotone_decrease: V(t+1) <= V(t) + tolerance | TDAQEC2 Lemma 2 | Lyapunov function monotonically decreases (within quantization tolerance) |
| CKL_ASSERT_4 | robustness: |leakage_deviation| <= robustness_threshold | TDAQEC2 Thm 4 | Steady-state leakage within C*e/g bound |
| CKL_ASSERT_5 | safety_interlock: overtemp -> module2_safe_idle within N cycles | Safety | Safety interlock triggers within bounded latency |

#### 27.A.2 Coverage Targets

| Property | Simulation Target | Formal Target | Tool |
|----------|------------------|---------------|------|
| CKL_ASSERT_1 | 100% (assertion must never fire) | PROVEN | JasperGold / VC Formal |
| CKL_ASSERT_2 | 100% (check every write to relevant config regs) | PROVEN | Formal equivalence of Q1.15 arithmetic |
| CKL_ASSERT_3 | >=99.9% (allow quantization tolerance) | PROVEN with tolerance | Bounded model check, tolerance = 1 Q8.8 LSB |
| CKL_ASSERT_4 | >=99.9% (allow transient violations during calibration) | PROVEN (steady-state only) | Model check with reset of calibration phase |
| CKL_ASSERT_5 | 100% (safety-critical) | PROVEN | Bounded model check, N = 100 cycles |

#### 27.A.3 Verification Methodology

1. **Simulation-based**: Run 10M+ QEC rounds with noise injection (depolarizing, biased, correlated). Verify assertions hold under realistic operating conditions.
2. **Formal model checking**: Use JasperGold or VC Formal to prove CKL_ASSERT_1, CKL_ASSERT_2, and CKL_ASSERT_5 unconditionally. CKL_ASSERT_3 and CKL_ASSERT_4 require bounded tolerance assumptions.
3. **Coverage closure**: All assertion cover properties must be hit during simulation. Use constrained-random stimulus for corner cases (concurrent config writes, mid-round policy swaps, extreme noise bursts).
4. **Regression**: Run all 5 assertions as part of CI regression (Verilator lint + Cocotb testbench). Any assertion failure is a blocking issue for release.

#### 27.A.4 Robustness Threshold Derivation (I-6)

The RTL robustness threshold robustness_threshold_q8_8 = 128 (0x80) corresponds to 0.5 in Q8.8 fixed-point. This should be derived from TDAQEC2 Theorem 4:

C * epsilon / gamma <= robustness_threshold

Current gap: C is not automatically computed from code parameters. Resolution roadmap:
1. Phase 1 (current): Use hardcoded default with epsilon from config register 143
2. Phase 2: Derive C from code distance d (C ~ d^2 / (d^2 - 1) for surface codes)
3. Phase 3: Compute threshold at calibration time and write to register 142

---

### 26.A Complete Register Address Map (Synchronized with config_regs.sv v1.2.0)

#### Core Configuration Registers (ADDR 0-5)

| Address | Name | R/W | Default | Description |
|---------|------|-----|---------|-------------|
| 0 | ADDR_VERSION | RO | 0x010200 | Firmware version v1.2.0 |
| 1 | ADDR_GAMMA | RW | - | Physical cooling rate gamma_phys (Q1.15) |
| 2 | ADDR_MARGIN | RW | 0x2000 | CKL margin m (Q1.15, default 0.25) |
| 3 | ADDR_IRQ_STATUS | RW | - | IRQ status (read) / clear (write) |
| 4 | ADDR_IRQ_ENABLE | RW | - | IRQ enable mask |
| 5 | ADDR_CONTROL | RW | - | [0]=rl_enable, [1]=cooling_enable |

#### Stabilizer Weight Registers (ADDR 16-63)

| Address | Name | R/W | Description |
|---------|------|-----|-------------|
| 16-(16+N_STAB-1) | ADDR_WEIGHT0+ | RW | Per-stabilizer weights (Q1.15, up to 48 entries) |

#### Status Registers (ADDR 64-69)

| Address | Name | R/W | Description |
|---------|------|-----|-------------|
| 64 | ADDR_STATUS_VTOTAL | RO | Current V(t) from CKL monitor |
| 65 | ADDR_STATUS_DEFCOUNT | RO | Current defect count |
| 66 | ADDR_STATUS_FLAGS | RO | CKL violation flags |
| 67 | ADDR_STATUS_ACTION | RO | Current RL action index |
| 68 | ADDR_STATUS_EXT | RO | Extended status (spectral gap valid, robustness status) |
| 69 | ADDR_STATUS_POWER | RO | Total power consumption |

#### RL Policy Weight Registers - Shadow Bank (ADDR 80-111)

| Address | Name | R/W | Format | Description |
|---------|------|-----|--------|-------------|
| 80 | ADDR_RL_H0_WV | RW | int8 | Hidden neuron 0, V weight |
| 81 | ADDR_RL_H0_WC | RW | int8 | Hidden neuron 0, count weight |
| 82 | ADDR_RL_H0_B | RW | int16 | Hidden neuron 0, bias |
| 83 | ADDR_RL_H1_WV | RW | int8 | Hidden neuron 1, V weight |
| 84 | ADDR_RL_H1_WC | RW | int8 | Hidden neuron 1, count weight |
| 85 | ADDR_RL_H1_B | RW | int16 | Hidden neuron 1, bias |
| 86 | ADDR_RL_H2_WV | RW | int8 | Hidden neuron 2, V weight |
| 87 | ADDR_RL_H2_WC | RW | int8 | Hidden neuron 2, count weight |
| 88 | ADDR_RL_H2_B | RW | int16 | Hidden neuron 2, bias |
| 89 | ADDR_RL_H3_WV | RW | int8 | Hidden neuron 3, V weight |
| 90 | ADDR_RL_H3_WC | RW | int8 | Hidden neuron 3, count weight |
| 91 | ADDR_RL_H3_B | RW | int16 | Hidden neuron 3, bias |
| 92-95 | ADDR_RL_O0_WH0-WH3 | RW | int8 | Output logit 0, hidden weights |
| 96 | ADDR_RL_O0_B | RW | int16 | Output logit 0, bias |
| 97-100 | ADDR_RL_O1_WH0-WH3 | RW | int8 | Output logit 1, hidden weights |
| 101 | ADDR_RL_O1_B | RW | int16 | Output logit 1, bias |
| 102-105 | ADDR_RL_O2_WH0-WH3 | RW | int8 | Output logit 2, hidden weights |
| 106 | ADDR_RL_O2_B | RW | int16 | Output logit 2, bias |
| 107-110 | ADDR_RL_O3_WH0-WH3 | RW | int8 | Output logit 3, hidden weights |
| 111 | ADDR_RL_O3_B | RW | int16 | Output logit 3, bias |

#### CKL Threshold Registers (ADDR 120-122)

| Address | Name | R/W | Description |
|---------|------|-----|-------------|
| 120 | ADDR_CKL_MIN_DECAY | RW | Minimum decay rate Gamma_min (Q8.8) |
| 121 | ADDR_CKL_V_MIN | RW | V_min threshold (Q8.8) |
| 122 | ADDR_CKL_V_MAX | RW | V_max threshold (Q8.8) |

#### Code Configuration Registers (ADDR 128-135)

| Address | Name | R/W | Description |
|---------|------|-----|-------------|
| 128 | ADDR_CODE_DISTANCE | RW | Code distance d (3,5,7,9,11,13,15,17) |
| 129 | ADDR_TARGET_P_LOGICAL | RW | Target logical error rate (Q0.16) |
| 130 | ADDR_RECALIBRATE | WO | Write 1 to trigger recalibration |
| 131 | ADDR_CALIB_STATUS | RO | Calibration status (bit 0 = valid) |
| 132 | ADDR_GAMMA_OPTIMAL | RO | Calibrated optimal gamma (Q1.15) |
| 133 | ADDR_GAMMA_LRO | RO | Calibrated LRO rate (Q1.15) |
| 134 | ADDR_N_STABILIZERS | RO | Calculated stabilizer count |
| 135 | ADDR_MARGIN_OPTIMAL | RO | Calibrated optimal margin (Q1.15) |

#### Policy Control and Watchdog Registers (ADDR 136-138)

| Address | Name | R/W | Description |
|---------|------|-----|-------------|
| 136 | ADDR_WDT_TIMEOUT | RW | Watchdog timeout in cycles |
| 137 | ADDR_POLICY_SWAP | WO | Write 1 to swap shadow->active bank |
| 138 | ADDR_POLICY_STATUS | RO | Bit 0 = active bank, bit 1 = swap done |

#### TDAQEC2-Derived Monitor Registers (ADDR 140-147)

| Address | Name | R/W | Description | TDAQEC Connection |
|---------|------|-----|-------------|-------------------|
| 140 | ADDR_GAP_MEASURE_START | WO | Write 1 to trigger spectral gap measurement | Thm 3 |
| 141 | ADDR_SPECTRAL_GAP | RO | Estimated spectral gap (Q8.8) | Thm 3 |
| 142 | ADDR_GAP_VALID | RO | Bit 0 = spectral gap estimate valid | Thm 3 |
| 143 | ADDR_EPSILON | RW | Noise strength epsilon (Q8.8) | Thm 4 |
| 144 | ADDR_LEAKAGE_DEVIATION | RO | Actual-expected leakage deviation (Q8.8) | Thm 4 |
| 145 | ADDR_ROBUSTNESS_STATUS | RO | Bit 0 = robustness violation | Thm 4 |
| 146 | ADDR_HANDOFF_CTRL | RW | Bit 0: handoff_req, bit 1: ack | Module 1<->2 handoff |
| 147 | ADDR_MODULE_ACTIVE | RO | Bit 0: m1_active, bit 1: m2_active | Handoff status |

#### Cloud Connectivity Registers (ADDR 200-215)

(See existing cloud connectivity register map in document body, verified synchronized with RTL.)
