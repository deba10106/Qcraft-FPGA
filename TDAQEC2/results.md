# TDAQEC Simulation Results

- **Cooling chain**
  - What: Fidelity to |0>^N and average ZZ stabilizer vs time after a single X error.
  - How: Master-equation simulation with projector-activated jumps \(L=\sqrt{\gamma} X_q P^{(-)}\), with/without cooling, N=4 chain.
  - Motivation: Validate measurement-free correction mechanism on a minimal stabilizer model.
  - Significance: With cooling, the state autonomously returns to the target and stabilizers recover; without cooling, it does not. This demonstrates the core TDAQEC correction principle.
  - Plots: `results/cooling_chain_fidelity.png`, `results/cooling_chain_stabilizers.png`.

- **Correlated errors**
  - What: Recovery fidelity and stabilizers for a two-qubit correlated X error.
  - How: Add non-local corrective jump \(L=\sqrt{\gamma_{corr}} X_i X_j P^{(-)}_{corr}\) alongside single-error jumps.
  - Motivation: Test CE-TDAQEC framework that targets correlated noise manifolds.
  - Significance: Including the correlated jump materially improves recovery over single-error cooling, validating the appendix design.
  - Plots: `results/corr_errors_fidelity.png`, `results/corr_errors_stabilizers.png`.

- **Gate interference**
  - What: Final-state fidelity of a single-qubit gate under always-on cooling vs stroboscopic cooling.
  - How: Piecewise evolution: gate Hamiltonian on for \(t_{gate}\), then idle; compare cooling always-on vs off-during-gate.
  - Motivation: Probe non-commutation of \(\mathcal{L}_{cool}\) with gate Hamiltonians.
  - Significance: Always-on cooling reduces gate fidelity relative to stroboscopic. Supports the need for dressed/DFS-preserving gates or timed cooling profiles.
  - Plot: `results/gate_interference_fidelity.png`.

- **Liouvillian gap (toy chain)**
  - What: Estimated \(\Delta_{cool}\) vs chain size N.
  - How: Dense spectrum via `liouvillian().eigenenergies()` and nearest non-zero decay rate.
  - Motivation: Heuristic sense of gap behavior with increasing system size.
  - Significance: Gap decreases with N in the chain model; a reminder that 1D toy models are not proof for 2D codes.
  - File: `results/gap_probe.txt`.

- **Plaquette gap (CSS-like jumps)**
  - What: \(\Delta_{cool}\) for a 4-qubit plaquette and two plaquettes sharing an edge.
  - How: Build CSS stabilizers (XXXX, ZZZZ); construct local jumps \(X_q P^{(-)}_Z\), \(Z_q P^{(-)}_X\); compute gap via spectrum.
  - Motivation: Move toward surface-code-like locality and check dependence on size and \(\gamma_{cool}\).
  - Significance: For tested instances, gap scales roughly linearly with \(\gamma_{cool}\) and remains finite for 1- and 2-plaquette systems.
  - File: `results/plaquette_gap.txt`; CSV sweep: `results/gap_sparse.csv`.

- **QTS-based gap estimate**
  - What: Late-time exponential fit of \(\mathrm{Tr}(P_{code} \rho(t))\) to estimate \(\Delta\).
  - How: Master-equation run with cooling only; fit \(A e^{-\Delta t} + B\) on the second half of the trace.
  - Motivation: Cross-check eigenvalue-based estimates using a time-domain observable.
  - Significance: Produces a consistent \(\Delta\) estimate on a plaquette instance; useful when eigensolvers are costly. Current estimate: see `results/gap_qts.txt` (e.g., `Estimated Delta ~ 1.03e-08`).
  - Files: `results/gap_qts.txt`, `results/gap_qts_pc.png`.

- **Physical noise mapping (1.C)**
  - What: Recovery under mapped transmon-like noise (T1, T\(\phi\), thermal excitation, correlated dephasing, ZZ crosstalk).
  - How: Build collapse operators from measured-like parameters; add stabilizer cooling; monitor \(\mathrm{Tr}(P_{code} \rho(t))\) and stabilizers.
  - Motivation: Translate lab-characterized noise into Lindblad form and assess TDAQEC performance.
  - Significance: Demonstrates code-subspace recovery under realistic channels and provides a template for plugging in device-calibrated rates.
  - Plots: `results/plaquette_code_prob.png`, `results/plaquette_stabilizers.png`.

- **Physical noise mapping sweeps (1.C)**
  - What: Steady-state code probability \(\mathrm{Tr}(P_{code} \rho)\) as a function of cooling strength \(\gamma_{cool}\) versus T1 and versus T\(\phi\).
  - How: For each grid point, run plaquette with mapped noise and stabilizer cooling; extract final \(\mathrm{Tr}(P_{code}\rho)\); save as CSV and as quick-look plots (rows repeated to ease visual scan by time).
  - Motivation: Identify operating regions (minimum \(\gamma_{cool}\) needed) under realistic device parameters; guide power budgeting and calibration.
  - Significance: Shows monotonic improvement in steady code probability with increasing \(\gamma_{cool}\), and sensitivity to T1/T\(\phi\). Useful for selecting target cooling rates given hardware noise.
  - Files: `results/mapping_steady_gamma_T1.csv`, `results/mapping_steady_gamma_Tphi.csv` and plots `results/mapping_T1_100.png`, `results/mapping_T1_200.png`, `results/mapping_T1_400.png`, `results/mapping_Tphi_200.png`, `results/mapping_Tphi_400.png`, `results/mapping_Tphi_800.png`.

# Key takeaways

- **Cooling operators with syndrome projectors** work as intended across examples, including with correlated-error channels.
- **Gap behavior** shows linear scaling with \(\gamma_{cool}\) in small CSS plaquette systems and remains finite at those sizes. Larger 2D patches should be the next numerical target.
- **Gate-cooling interference** is evident; supports developing DFS/dressed gates or adiabatic/timed cooling schedules.
- **Noise mapping toolkit** connects T1/T\(\phi\), temperature, ZZ crosstalk, and correlated dephasing to Lindblad terms; ready for device data.

# Next steps

- Extend gap study to 3- and 4-plaquette clusters and a minimal surface-code patch; switch to sparse eigensolvers and/or QTS fits for tractability.
- Add 3-level per-qubit leakage model and LRO channels; quantify confinement condition impact (\(\gamma_{LRO} \gg \gamma_{leak}\)).
- Implement dressed/DFS-preserving gate prototypes and compare against stroboscopic baselines under varying \(\gamma_{cool}\).
- Parameter sweeps using device-calibrated noise to establish operating regions (min \(\gamma_{cool}\), recovery time, steady \(\mathrm{Tr}(P_{code})\)).
