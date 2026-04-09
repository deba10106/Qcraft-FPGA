# IQM–Qcraft–Qruise: Technical One‑Pager

## Objective

Integrate the **Qcraft unified QEC platform** with **IQM’s hybrid DAQC superconducting processors**, leveraging **Qruise** as an ecosystem partner for calibration and optimization, to deliver a production‑ready hybrid **digital + thermodynamic QEC** stack.

---

## System Architecture (High-Level)

```mermaid
graph TB
    subgraph Cloud["Qcraft Cloud"]
        CO[Circuit Compiler<br/>& Optimizer]
        PM[Policy Manager<br/>(ML/RL)]
        TE[Telemetry<br/>Analytics]
    end

    subgraph Qruise["Qruise Stack"]
        QR[Calibration &<br/>Noise Characterization]
        QO[Control Optimization]
    end

    subgraph FPGA["Qcraft‑FPGA"]
        M1[Module 1<br/>Digital QEC]
        M2[Module 2<br/>TDAQEC Cooling]
        MC[Mode Controller<br/>& Scheduler]
    end

    subgraph IQM["IQM Control & QPU"]
        IC[IQM QPU<br/>Controller]
        QPU[Superconducting<br/>DAQC Qubits]
    end

    CO --> M1
    PM --> M1
    PM --> M2
    TE <-- M1
    TE <-- M2

    QR --> CO
    QR --> PM
    QO --> IC

    M1 <--> MC
    M2 <--> MC
    MC <--> IC
    IC <--> QPU

    style Cloud fill:#E8F4FF
    style Qruise fill:#F4E8FF
    style FPGA fill:#FFEBD5
    style IQM fill:#E5F8EC
```

---

## Qcraft Cloud

- **Role:** Orchestrates error correction and optimization.
- **Functions:**
  - Fault‑tolerant circuit compilation (OpenQASM 3.0 + QEC annotations).
  - ML decoders and RL cooling policy training and deployment.
  - Telemetry ingestion from Qcraft‑FPGA and IQM control stack.
- **Interfaces:**
  - gRPC / REST to IQM control API.
  - Model and parameter push to Qcraft‑FPGA.

---

## Qcraft‑FPGA

- **Module 1 – Digital QEC**
  - Syndrome extraction, ML/LUT decoding, fast feedback.
  - Target latency: **< 1 μs** syndrome‑to‑correction.
  - Supports surface, qLDPC and app‑specific stabilizer codes.

- **Module 2 – TDAQEC Cooling (Patent pending)**
  - Continuous thermodynamic stabilization during analog evolution.
  - Target update latency: **< 100 ns** cooling‑rate updates.
  - RL‑driven adaptation of cooling rates and schedules.

- **Mode Controller**
  - Coordinates **digital (gates)** vs **analog (evolution)** phases.
  - Exposes triggers to IQM controller to align with DAQC timing.

---

## Qruise Integration

- Provides:
  - Noise spectroscopy, calibration, drift tracking.
  - Pulse and parameter suggestions back into Qcraft Cloud and IQM stack.
- Benefit:
  - Shortens calibration loops and improves fidelity of both digital QEC and TDAQEC cooling.

---

## Key Technical KPIs

- ≥ **25%** logical‑fidelity improvement vs. IQM baseline.
- ≥ **30%** reduction in digital QEC overhead (syndrome cycles).
- ≥ **40%** improvement in effective coherence during analog evolution.
- Stable operation on ≥ **54‑qubit** DAQC devices.
