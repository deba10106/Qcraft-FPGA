# Module 1 FPGA Architecture – Syndrome–Decoder–Feedback Firmware

This document describes the FPGA-side architecture for **Module 1** of Qcraft-FPGA: the **syndrome–decoder–feedback loop** that implements traditional digital QEC. It is the firmware counterpart to the desktop-side Qcraft-Desktop application and is intended to run as an extension of **QICK** or **Qubec**, similar to how `firmware/` implements Module 2 (TDAQEC).

Authoritative requirements and behavior are defined in:

- `TSD_03_Module1_Overview_SyndromeExtraction.md`
- `TSD_04_Module1_Decoder_Feedback.md`
- `TSD_05_Module1_Protocol_Policies.md`

This file focuses on **implementation-oriented structure and interfaces** for `module1_firmware/`.

---

## 1. Top-Level View: module1_firmware on FPGA

At a high level, Module 1 on FPGA sits between:

- **Upstream**: QICK/Qubec or equivalent control stack, which provides
  - Digitized readout / measurement data (ADC or processed IQ streams).
  - Configuration and control commands over a control-plane bus.
- **Downstream**: QICK/Qubec control paths and/or DAC hardware, which consume
  - Correction instructions or pulse descriptors for QEC feedback.
- **Sideband**: Qcraft-Desktop, which communicates via the Module 1 protocol (TSD_05 §8) using PCIe/Ethernet transports, typically mediated by a host driver.

On FPGA, we model this as a single logical top-level:

- `module1_top` (to be implemented in `rtl/module1_top.sv`)
  - Clock/reset and timing integration with QICK/Qubec.
  - Ingests syndrome-related data from the measurement/readout chain.
  - Implements decoding (LUT + ML) and feedback pulse/correction generation.
  - Exposes a control-plane register/bus interface for configuration and policy/LUT management.
  - Streams telemetry for Desktop (decoder stats, latency, success rates, etc.).

---

## 2. Internal Block Decomposition

Following TSD Parts 3–5, `module1_firmware` is decomposed into four primary RTL blocks:

1. **Syndrome Extraction** (`syndrome_extractor`)
2. **Decoder Engine** (`decoder_engine`, with `lut_decoder` and `ml_decoder`)
3. **Feedback Controller** (`feedback_controller`)
4. **Control/Status and Telemetry** (`m1_ctrl_telemetry`)

These blocks are instantiated and wired by `module1_top`.

### 2.1 Syndrome Extraction

**Purpose**

Convert ADC or already-processed IQ/readout signals into stabilized, debounced syndrome bits as described in TSD_03 §5.

**Responsibilities**

- Interface to the readout chain provided by QICK/Qubec (JESD204B/C or parallelized data).
- Optional digital downconversion / filtering / demodulation, if not already done upstream.
- Threshold detection and binarization of measurement outcomes.
- Assembly of per-round syndrome packets (bit-vectors plus metadata such as round index and code id).

**Planned RTL module**

- `rtl/syndrome_extractor.sv`

**Conceptual interface** (signal naming may change in RTL skeletons):

- Inputs (from QICK/Qubec readout or ADC wrapper):
  - `clk_qec`, `rst_n_qec`
  - `meas_data_i` – vector of readout samples or measurement results
  - `meas_valid_i` – indicates valid measurement data
  - `round_start_i`, `round_end_i` – QEC round boundaries
  - Configuration registers controlling stabilizer layout, channel mapping, thresholds
- Outputs (to `decoder_engine`):
  - `syndrome_bits_o[N_STAB-1:0]`
  - `syndrome_valid_o`
  - Optional metadata bus for round index, code id, etc.

### 2.2 Decoder Engine

**Purpose**

Implement the two-path decoder described in TSD_04 §6:

- Fast-path LUT decoder.
- Adaptive ML decoder for complex/rare syndromes.

**Responsibilities**

- Receive syndrome packets from `syndrome_extractor`.
- Select decoder path (LUT vs ML) based on configurable criteria.
- Produce correction bit-vectors and decoder metadata (path, confidence, latency estimate).

**Planned RTL modules**

- `rtl/decoder_engine.sv`
- `rtl/lut_decoder.sv`
- `rtl/ml_decoder.sv`

**Conceptual interface**

- Inputs (from `syndrome_extractor` and control-plane):
  - `clk_qec`, `rst_n_qec`
  - `syndrome_bits_i[N_STAB-1:0]`, `syndrome_valid_i`
  - LUT and ML policy load/config buses (exposed at `module1_top` level)
- Outputs (to `feedback_controller` and telemetry):
  - `correction_bits_o[CORR_WIDTH-1:0]`
  - `correction_valid_o`
  - `decoder_path_o`
  - `decoder_confidence_o`
  - `decoder_latency_cycles_o`

### 2.3 Feedback Controller

**Purpose**

Map decoder corrections to physical-qubit operations and generate control outputs compatible with QICK/Qubec or DAC interfaces, as in TSD_04 §7.

**Responsibilities**

- Map logical correction bits to physical qubits and channels using a mapping table.
- Generate pulse sequences or high-level correction descriptors.
- Drive DAC/control interfaces within latency budgets.

**Planned RTL module**

- `rtl/feedback_controller.sv`

**Conceptual interface**

- Inputs (from `decoder_engine` and control-plane):
  - `clk_qec`, `rst_n_qec`
  - `correction_bits_i[CORR_WIDTH-1:0]`, `correction_valid_i`
  - Mapping/config data for logical→physical qubits and pulse parameters
- Outputs (to QICK/Qubec or DAC / control fabric):
  - `corr_cmd_o` – encoded correction command(s)
  - `corr_cmd_valid_o`
  - Optional: direct waveform or envelope control signals, depending on integration pattern

### 2.4 Control/Status and Telemetry

**Purpose**

Provide a clean control-plane and telemetry interface for Module 1, consistent with TSD_05.

**Responsibilities**

- Implement a register/bus interface for configuration (CIRCUIT_DEPLOY, LUT_UPDATE, POLICY_UPDATE, CONFIG_UPDATE).
- Expose status and counters (decoder hit/miss, latency stats, error reports).
- Stream telemetry records to host (e.g., `CorrectionTelemetry` as sketched in TSD_04 §7.5) over a data-plane path.

**Planned RTL module**

- `rtl/m1_ctrl_telemetry.sv` (name may be adjusted later)

**Conceptual interface**

- Control-plane side:
  - Bus or register bank connected to PCIe/Ethernet endpoint logic.
  - Message parsing and write/read strobes to internal modules.
- QEC-domain side:
  - Configuration outputs to `syndrome_extractor`, `decoder_engine`, `feedback_controller`.
  - Status/telemetry inputs from those modules.

---

## 3. Clocking and Domain Considerations

Module 1 is expected to operate primarily in a **QEC clock domain** (`clk_qec`), which should be synchronized with QICK/Qubec timing for syndrome rounds and corrections. Control-plane and data-plane interfaces may live in separate, slower clock domains.

Key points:

- `clk_qec` domain:
  - `syndrome_extractor`, `decoder_engine`, `feedback_controller` operate here.
  - Latency-sensitive paths (syndrome→correction→output) are localized in this domain.
- Control-plane domain:
  - PCIe/Ethernet endpoint logic, message parsing, register banks.
  - Cross-domain synchronization into `clk_qec` for configuration registers.
- Data-plane/telemetry domain:
  - May share `clk_qec` or use a separate streaming clock, depending on physical interface.

Implementation of CDC and detailed clock/reset schemes will be specified once target platforms (QICK vs Qubec variants) are fixed.

---

## 4. Integration with QICK/Qubec

Module 1 is designed to be integrated into an existing QICK or Qubec build as an add-on FPGA region:

- **Input side**:
  - Connect to readout processing chain that terminates in syndrome-relevant metrics or samples.
  - Align QEC round control (`round_start`, `round_end`) with the experiment schedule.
- **Output side**:
  - Present corrections either as:
    - High-level gate/correction descriptors that QICK/Qubec translate into waveforms, or
    - Direct low-level control signals to DAC/waveform engines, depending on integration choice.
- **Control side**:
  - Expose configuration and status registers reachable from the same host path QICK/Qubec use (e.g., PCIe BARs), with semantics matching TSD_05 message structures.

This architecture keeps Module 1 firmware focused on digital QEC responsibilities while delegating generic control-stack concerns (experiment orchestration, calibration, UI) to QICK/Qubec and Qcraft-Desktop.
