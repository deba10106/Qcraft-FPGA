

Perfect! I'll provide you the complete content for each part. Here's **TSD Part 3** covering Module 1 Overview and Syndrome Extraction:

---

## **TSD_03_Module1_Overview_SyndromeExtraction.md**

```markdown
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
- **Surface Codes**: Distance d=3,5,7,9,11 (planar, toric, rotated)
- **qLDPC Codes**: Quantum Low-Density Parity-Check codes (distance d=3,5,7)
- **Repetition Codes**: 1D error correction for testing/debugging
- **Color Codes**: Hexagonal and triangular lattices
- **Custom CSS Codes**: User-defined stabilizer codes via QCraft-Desktop

### 4.2 Architecture Overview

```mermaid
flowchart TB
    subgraph HW["Hardware Input"]
        ADC[ADC Samples<br/>IQ Data Stream]
    end
    
    subgraph EXTRACT["Syndrome Extraction"]
        DDC[Digital<br/>Downconversion]
        FILT[Matched<br/>Filtering]
        DEM[Demodulation]
        THR[Threshold<br/>Detection]
        SYND[Syndrome<br/>Assembly]
    end
    
    subgraph DECODE["Decoder Engine"]
        LUTDEC[LUT Decoder<br/>Fast Path]
        MLDEC[ML Decoder<br/>Adaptive Path]
        SEL[Decoder<br/>Selector]
        HIST[History<br/>Buffer]
    end
    
    subgraph FEEDBACK["Feedback Control"]
        CORR[Correction<br/>Calculator]
        SEQ[Pulse<br/>Sequencer]
        WAVE[Waveform<br/>Generator]
        DAC_IF[DAC<br/>Interface]
    end
    
    ADC --> DDC --> FILT --> DEM --> THR --> SYND
    SYND --> SEL
    SEL --> LUTDEC --> CORR
    SEL --> MLDEC --> CORR
    HIST --> MLDEC
    CORR --> SEQ --> WAVE --> DAC_IF
```

**Module 1 Firmware Architecture (RTL Sub-modules):**

```
Module 1 Firmware Architecture:
├── module1_top.sv           — Top-level integration, port binding
├── module1_qec_fsm.sv      — QEC round state machine (IDLE→EXTRACT→DECODE→CORRECT)
├── syndrome_extractor.sv   — Stabilizer measurement and syndrome generation
├── decoder_engine.sv       — Decoder mode selection, cascade logic, output mux
│   ├── ml_decoder.sv       — ML (neural network) decoder sub-module
│   ├── lut_decoder.sv      — Lookup table decoder sub-module
│   └── uf_decoder.sv       — Union-Find decoder sub-module
├── feedback_controller.sv  — Qubit mapping and correction delivery
└── m1_ctrl_telemetry.sv   — Cloud connectivity registers and telemetry
```

> **RTL Notes:**
> - `decoder_engine.sv` now implements LUT→ML cascade logic with configurable thresholds (`LOW_WEIGHT_THRESHOLD`, `HIGH_CONFIDENCE_THRESHOLD`)
> - `ml_decoder.sv` now supports round-boundary policy swap (`qec_round_end_i`) and rollback (`policy_rollback_i`, prev weight bank)

### 4.3 Performance Requirements

| **Metric** | **Target** | **Cycle Count** | **Rationale** |
|------------|-----------|-----------------|---------------|
| **Syndrome Extraction Latency** | < 500 ns | — | Minimize error accumulation during measurement |
| **LUT Decode Latency** | < 200 ns | 2 clk_qec cycles | Fast path for common syndromes |
| **ML Decode Latency** | < 1 μs | 5 clk_qec cycles | Acceptable for rare/complex syndromes |
| **Feedback Latency** | < 2 μs (total) | — | Stay within qubit coherence constraints |

> **Note:** Latency cycle counts are from RTL implementation. Nanosecond targets assume clk_qec ≥ 10 MHz for LUT and ≥ 5 MHz for ML.
| **Throughput** | 1M syndromes/sec | Support high-fidelity QEC at 1 MHz syndrome rate |
| **LUT Hit Rate** | > 80% | Most syndromes handled by fast path |
| **Decoder Confidence** | > 0.9 | High-confidence corrections |
| **Memory Footprint** | < 100 MB | Fit on mid-range FPGA (Xilinx Ultrascale+) |

---

## 5. Syndrome Extraction Pipeline

### 5.1 ADC Interface

**Specifications:**
- **Sampling Rate**: 1-4 GSPS (Giga-samples per second)
- **Resolution**: 12-14 bits per sample
- **Channels**: 8-64 parallel channels (multi-qubit readout)
- **Interface**: JESD204B/C for high-speed serial data transfer
- **Data Format**: Interleaved IQ samples (I/Q pairs per channel)

**Signal Flow:**
```
ADC → JESD204B Deserializer → Sample Alignment → IQ Separator → Processing Pipeline
```

**Configuration from Desktop:**
```yaml
adc_config:
  sampling_rate_gsps: 2.0
  resolution_bits: 14
  num_channels: 32
  jesd_lanes: 8
  jesd_mode: "204B"
  sync_mode: "SYSREF"
```

### 5.2 Digital Downconversion (DDC)

**Purpose**: Convert high-frequency IF signals to baseband for processing

**Implementation:**
- **NCO (Numerically Controlled Oscillator)**: Generate local oscillator at qubit readout frequency
- **Mixer**: Complex multiplication with ADC samples
- **Decimation Filter**: Reduce sample rate after downconversion (e.g., 4 GSPS → 100 MSPS)
- **Latency**: < 50 ns per channel

**Configuration Parameters** (from Desktop):
```yaml
ddc_config:
  channels:
    - channel_id: 0
      qubit_id: "Q0"
      nco_frequency_mhz: 5234.567
      decimation_factor: 40
      phase_offset_deg: 0.0
      
    - channel_id: 1
      qubit_id: "Q1"
      nco_frequency_mhz: 5245.123
      decimation_factor: 40
      phase_offset_deg: 90.0
```

**NCO Precision:**
- Frequency resolution: 32-bit phase accumulator (< 1 Hz resolution at 1 GHz clock)
- Phase noise: < -140 dBc/Hz @ 1 kHz offset
- Update rate: Per-shot reconfiguration supported

### 5.3 Matched Filtering

**Purpose**: Maximize SNR for syndrome measurements

**Filter Design:**
- **Type**: FIR matched filter per channel
- **Length**: 32-128 taps (configurable)
- **Coefficients**: Loaded from Desktop based on pulse calibration
- **Implementation**: Parallel FIR engine with DSP slices
- **Latency**: 50-100 ns

**Filter Coefficient Update:**
```c
struct MatchedFilter {
    uint16_t channel_id;
    uint16_t num_taps;
    int16_t coefficients[128];  // Q15 fixed-point format
    uint32_t norm_factor;       // Normalization scaling
    uint64_t timestamp_updated; // Last update time
};
```

**Desktop Upload Protocol:**
```python
message FilterUpdate {
    uint32 channel_id = 1;
    repeated int32 coefficients = 2;  // Q15 fixed-point
    uint32 norm_factor = 3;
    enum FilterType {
        MATCHED = 0;
        WIENER = 1;
        ADAPTIVE = 2;
    }
    FilterType type = 4;
}
```

### 5.4 Demodulation & Threshold Detection

**IQ Demodulation:**
- Compute magnitude: $|IQ| = \sqrt{I^2 + Q^2}$
- Compute phase: $\phi = \arctan2(Q, I)$
- Rotation correction for readout crosstalk

**Threshold Detection:**
- Compare |IQ| against calibrated threshold
- Output binary syndrome bit: 0 = no error, 1 = error detected
- Support soft-decision outputs (magnitude + confidence)

**Adaptive Thresholding:**
```yaml
threshold_config:
  mode: "adaptive"  # "fixed" | "adaptive" | "ml_based"
  fixed_threshold: 1000  # Used if mode=fixed
  adaptive_window: 1000  # samples for running average
  confidence_model: "gaussian"  # "gaussian" | "histogram"
```

### 5.5 Syndrome Assembly

**Process:**
1. Collect syndrome bits across all stabilizer measurements in a round
2. Pack into syndrome word (e.g., 8 stabilizers → 8-bit syndrome)
3. Tag with timestamp, measurement round index, code space ID
4. Compute parity checks for data integrity
5. Forward to decoder engine

**Output Format:**
```c
struct SyndromePacket {
    uint64_t timestamp_ns;        // Hardware timestamp
    uint32_t round_index;         // QEC round number
    uint16_t code_space_id;       // Which code space
    uint16_t syndrome_length;     // Number of stabilizers
    uint8_t syndrome_bits[32];    // Bit-packed syndrome
    uint8_t confidence[32];       // Per-bit confidence (0-255)
    uint16_t weight;              // Hamming weight of syndrome
    uint32_t checksum;            // CRC32 for integrity
};
```

**Syndrome History Buffer:**
- Maintain sliding window of last N syndromes (N=10-100)
- Used by ML decoder for temporal correlation
- Circular buffer implementation for efficiency

### 5.6 Error Detection & Handling

**Syndrome Validation:**
- Check parity constraints for CSS codes
- Detect invalid syndromes (hardware glitches)
- Flag suspicious patterns for desktop analysis

**Error Conditions:**
- **ADC Overflow**: Clip detection and warning
- **Phase Lock Loss**: NCO synchronization failure
- **Filter Overflow**: FIR saturation detection
- **Timeout**: Measurement took too long

**Recovery Actions:**
- Log error event with full context
- Attempt automatic recovery (e.g., re-sync NCO)
- Fall back to safe default (e.g., no correction)
- Notify desktop for intervention if critical
```

### 5.7 Phased Implementation Note (G8)

The current `syndrome_extractor.sv` implements Phase 1 (simple OR-accumulate) syndrome extraction, which collects syndrome bits from measurement data using threshold comparison.

**Phase 1 (Current):** Simple OR-accumulate
- Direct threshold comparison per stabilizer
- Binary syndrome output (0/1 per stabilizer)
- No DDC/matched-filter/demod pipeline in the RTL

**Phase 2 (Target):** Full 5-stage pipeline
- Stage 1: `ddc_channel.sv` + `ddc_bank.sv` — Digital downconversion (already exists in `firmware/rtl/`)
- Stage 2: `cic_droop_compensation.sv` — CIC decimation droop correction (already exists)
- Stage 3: `iq_integrate_decimate.sv` — I/Q integration and decimation (already exists)
- Stage 4: Matched filter — to be implemented as `matched_filter.sv`
- Stage 5: `syndrome_assembler.sv` — New module consuming DDC outputs + threshold decisions → `SyndromePacket`

The infrastructure modules (DDC, CIC droop compensation, I/Q integrate-decimate) already exist in `firmware/rtl/`. A `syndrome_assembler.sv` is needed to tie them together for Phase 2.

**Module 1 QEC FSM (G7):** The `module1_qec_fsm.sv` implements a 7-state FSM: `IDLE → MEASURE_X → DECODE_X → APPLY_X_CORR → MEASURE_Z → DECODE_Z → APPLY_Z_CORR → IDLE`. Each state has a per-phase timeout. The FSM outputs `qec_fault_o` on timeout and `handoff_req_o` when Module 2 cooperation is needed.

---

---
