# Module 1 FPGA Firmware – Syndrome-Decoder-Feedback Loop

This directory contains the **Module 1 firmware** for Qcraft-FPGA: a measurement-based **syndrome–decoder–feedback** pipeline that runs on FPGA as an extension of QICK or Qubec, analogous to the Module 2 (TDAQEC) firmware in `firmware/`.

The design and requirements are defined in the split TSD:

- `TSD_03_Module1_Overview_SyndromeExtraction.md` – Module 1 overview and syndrome extraction pipeline
- `TSD_04_Module1_Decoder_Feedback.md` – real-time decoder (LUT + ML) and feedback controller
- `TSD_05_Module1_Protocol_Policies.md` – Desktop–FPGA protocol, LUT/policy lifecycle, security

## Repository Mapping

- `rtl/`
  - FPGA RTL for Module 1 blocks (syndrome extraction, decoder engine, feedback controller, QICK/Qubec-facing interfaces).
  - Organized to mirror the logical blocks in TSD Parts 3–5.
- `sim/`
  - Verilator/cocotb and higher-level simulations for Module 1, using mock QPU or waveform traces.
- `docs/`
  - Module 1–specific implementation notes and diagrams that complement the main `TSD_*.md` files.

## Integration Context

- **Qcraft-Desktop** provides:
  - Fault-tolerant circuits, stabilizer layouts, and code specs.
  - LUT tables, ML decoder policies, and QEC FSMs.
  - Configuration and control for Module 1 via the control-plane protocol described in `TSD_05`.

- **QICK / Qubec / control stack**:
  - Owns low-level waveform generation, calibration flows, and UI.
  - Treats Module 1 firmware as a QEC-focused extension that consumes digitized readout (ADC) streams and drives correction pulses (via DAC or control instructions).

Implementation will be added incrementally in this directory, keeping a clean separation from the existing Module 2 (`firmware/`) code.
