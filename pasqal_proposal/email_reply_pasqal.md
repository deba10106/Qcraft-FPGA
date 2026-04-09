# Email Reply to Pasqal

**Subject:** Proposal for Scoped Commercial Collaboration – Thermodynamic Stabilization for Pasqal Analog Systems

---

Dear Jean-Étienne,

Thank you for outlining the requirements for a commercial collaboration. We appreciate your guidance and have structured a concrete proposal that addresses your specific requirements for a scoped paid engagement.

Following your request, please find below our response to the key points you outlined:

## Target Use Case and Success Criteria

**Primary Use Case:**  
Enhancing coherence stability and mitigating analog control drift in neutral-atom quantum simulations using our **Thermodynamic Dissipative Autonomous QEC (TDAQEC)** framework combined with reinforcement learning-driven adaptive control.

Our approach provides **continuous thermodynamic stabilization of analog trajectories** rather than implementing gate-based QEC, which is naturally aligned with Pasqal's analog Hamiltonian evolution architecture. Specifically, we target:

- **Laser amplitude and phase noise mitigation** through engineered energy penalties
- **Rydberg decay and dephasing suppression** via dissipative return-to-manifold channels
- **Control drift correction** during long analog evolutions through RL-adaptive pulse reshaping
- **Structural response to atom loss events** via adaptive analog reconfiguration

**Application Context:**  
Benchmark performance improvements in analog simulations including:
- Maximum Independent Set / QUBO optimization problems
- Quantum many-body dynamics simulations
- Analog adiabatic evolution stability under realistic noise

**Success Criteria:**

*Technical Metrics:*
- ≥20–30% improvement in effective coherence time (T₂*)
- ≥15% improvement in final state fidelity versus baseline
- Measurable reduction in analog evolution variance across repeated runs
- Demonstrated robustness under injected noise models representative of real hardware

*Strategic Outcomes:*
- Joint technical whitepaper positioning Pasqal as the first neutral-atom platform demonstrating hybrid thermodynamic stabilization compatibility
- Performance benchmark data suitable for internal review and potential public showcase
- Foundation for future joint grant applications (EU Quantum Flagship, etc.)

---

## Expected Hardware and Control Requirements

We structure this in two phases to minimize risk and maximize deliverable value:

**Phase A – Emulator & Simulator Access (Primary Focus, 8 weeks)**
- Access to Pasqal Cloud emulator with pulse-level control via Pulser
- Configurable noise models (laser noise, decay, atom loss, drift)
- API-level job orchestration for batch-based RL feedback loop
- **No cryogenic or physical backend access required**

**Phase B – Limited Hardware Validation (Optional, 2 weeks)**
- Controlled access to backend for limited validation runs
- Pulse upload capability for refined adaptive schedules
- Measurement result streaming (batch-based acceptable)
- **No raw cryogenic layer control needed; pulse-level API suffices**

This two-phase structure allows us to deliver concrete value entirely within your publicly available infrastructure, with optional hardware validation as a stretch goal.

---

## Indicative Timeline and Budget

**Timeline:** 8–10 weeks (Phase A), with optional 2-week Phase B extension

| Phase | Duration | Milestone |
|-------|----------|-----------|
| Setup & Baseline Benchmarking | 2 weeks | Baseline metrics established on Pasqal emulator |
| Adaptive Pulse Policy Integration | 3 weeks | RL-optimized pulse schedules validated |
| Thermodynamic Stabilization Integration | 2 weeks | TDAQEC protocol demonstrated |
| Analysis & Joint Reporting | 1–2 weeks | Technical report and performance data |
| **Optional:** Hardware Validation | 2 weeks | Limited backend validation runs |

**Indicative Budget:** €95,000 – €120,000

This covers:
- Dedicated engineering effort (FPGA/ML team)
- Cloud resource consumption (emulator compute time)
- Performance analysis, benchmarking, and technical documentation
- Joint review sessions and knowledge transfer
- Optional limited backend access validation

The budget can be refined based on the level of hardware access and exclusivity terms desired.

---

## Strategic Value to Pasqal

1. **First-mover advantage:** Position Pasqal as the first neutral-atom platform to demonstrate analog-native thermodynamic stabilization—a capability complementary to (not overlapping with) IBM's gate-based evaluation work.

2. **Ecosystem strengthening:** Leverages our recent partnership with **Qruise**, a key Pasqal ecosystem partner, creating natural integration pathways.

3. **Differentiation narrative:** TDAQEC provides continuous stabilization during analog evolution (the majority of computation time), whereas traditional QEC focuses on gate operations. This is a unique selling point for Pasqal's analog advantage.

4. **IP and publication opportunities:** Joint technical publications and potential co-filing of IP for hybrid analog stabilization methods.

5. **Future collaboration pathways:** Establishes foundation for larger EU Quantum Flagship proposals, collaborative research programs, and potential commercialization of the integrated stack.

6. **Risk mitigation:** Phase A requires only emulator access, allowing Pasqal to evaluate technical feasibility and team capability before committing to hardware access.

---

## Next Steps

We have attached a detailed technical proposal document that expands on the methodology, theoretical foundations, and expected deliverables. The proposal includes:

- Scientific background on TDAQEC and Continuous Knill-Laflamme (CKL) conditions
- Detailed work package breakdown with milestones
- Risk assessment and mitigation strategies
- Team composition and relevant expertise

We would welcome the opportunity to discuss this proposal in detail and refine the scope to align with Pasqal's 2026 roadmap priorities. We are available for a call at your convenience to address any technical questions or commercial considerations.

Thank you for considering this collaboration. We believe this represents a low-risk, high-value engagement that can deliver measurable technical advancement while strengthening both organizations' positions in the quantum computing ecosystem.

Best regards,

**Debasis Mondal**  
Principal Investigator  
Qcraft / TDAQEC Project  
[Contact Information]

---

**Attachments:**
1. Technical Proposal: "Thermodynamic Stabilization for Pasqal Analog Quantum Systems"
2. Team CVs and Relevant Publications
3. Qruise Partnership Letter of Support
