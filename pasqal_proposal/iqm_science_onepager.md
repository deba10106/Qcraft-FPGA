# IQM–Qcraft–Qruise: Scientific Foundation One‑Pager

## Problem

DAQC systems must:

- Run **long analog evolutions** (simulation / optimization).
- Insert **digital gate blocks** for control and readout.
- Operate in noisy superconducting environments with:
  - Energy relaxation, dephasing, leakage.
  - Control drift and residual coupling.

Traditional digital QEC alone is:

- Gate‑centric and latency‑sensitive.
- Overly expensive during long analog segments.

---

## TDAQEC + Digital QEC: Core Ideas

### Continuous Knill–Laflamme (CKL)

We generalize Knill–Laflamme conditions to continuous‑time channels via a **Lindblad generator**:

```math
\mathcal{L}(\rho) = \sum_{j,k} \left(
L_{j,k} \rho L_{j,k}^\dagger - \tfrac{1}{2}\{L_{j,k}^\dagger L_{j,k},\rho\}
\right),
\quad
L_{j,k} = \sqrt{\gamma_{j,k}}\, U_{j,k} P_j^{(-)}.
```

- \(P_j^{(-)}\): projector onto stabilizer defect subspace.
- \(U_{j,k}\): partial isometries returning state toward code space.
- \(\gamma_{j,k}\): cooling rates realizing engineered dissipation.

**Results (TDAQEC1 / TDAQEC2):**

- The code space is the **unique fixed manifold** of the dynamics.
- Defect weights decay **exponentially** at rate  
  \(\Gamma_{\min} = \min_j \sum_k \gamma_{j,k}\).
- Under additional weak noise \(\varepsilon\), leakage scales as  
  \(\mathcal{O}(\varepsilon / \gamma_{\text{cool}})\).
- Logical error rate scaling:

```math
\Gamma_L \propto \frac{\gamma_{\text{phys}}^{d}}{\gamma_{\text{cool}}^{2(d-1)}}.
```

This gives **engineering‑grade design rules**: logical lifetime vs. physical noise and cooling power.

---

## Mapping to IQM Superconducting DAQC

- **Digital phases (gates)**  
  Use **Module 1** (standard digital QEC) with stabilizer measurements and ML/LUT decoders.
  - Integrates naturally with IQM’s gate set and readout.
  - Compatible with surface and LDPC‑style codes.

- **Analog phases (continuous evolution)**  
  Use **Module 2 (TDAQEC)** to:
  - Implement effective jump operators via shaped microwave drives.
  - Continuously stabilize low‑energy manifolds or encoded subspaces.
  - Compensate drift by RL‑adapted \(\gamma_{j,k}\) and pulse envelopes.

- **Hybrid Strategy**  
  - Digital QEC handles sharp, gate‑bounded noise events.
  - TDAQEC handles **slow drift and cumulative decoherence** during analog segments.

**Qruise’s** calibration and noise‑learning data parameterize the noise model used by TDAQEC and digital decoders.

---

## Scientific Advantages for IQM

- **DAQC‑native**  
  Error mitigation is matched to IQM’s actual operating modes (long analog segments + gate bursts).

- **Thermodynamic consistency**  
  TDAQEC explicitly accounts for **energy dissipation and entropy flow**, important for realistic superconducting hardware.

- **Scalability**  
  Hybrid strategy reduces measurement and decoding load, making large‑scale QEC **more realistic at 54+ qubits and beyond**.

---

## References (Conceptual)

- TDAQEC1 – Cooling for Correction: Thermodynamic constraints on continuous‑time QEC.
- TDAQEC2 – Syndrome‑activated cooling for autonomous QEC and Liouvillian gap analysis.
- Qcraft‑FPGA – Patent‑pending controller for hybrid digital / TDAQEC architectures.
- Qruise – Control‑stack calibration and ML‑based pulse optimization on superconducting devices.
