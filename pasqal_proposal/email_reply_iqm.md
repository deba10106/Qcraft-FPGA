# Email Reply to IQM Quantum Computers

**Subject:** Proposal for Strategic Collaboration – Unified QEC Platform for IQM's Hybrid DAQC Systems

---

Dear IQM Team,

We are reaching out to propose a strategic commercial collaboration that we believe aligns exceptionally well with IQM's hybrid digital-analog quantum computing (DAQC) vision. Our **Qcraft platform** provides a unified quantum error correction solution that seamlessly integrates both traditional digital QEC and thermodynamic autonomous correction—a perfect match for IQM's co-design approach.

## Perfect Alignment with IQM's DAQC Architecture

IQM's hybrid digital-analog approach naturally requires error correction strategies that can protect both:
1. **Digital gate operations** – requiring fast syndrome extraction and feedback
2. **Analog continuous-time evolution** – requiring continuous error suppression without disrupting the dynamics

Our Qcraft platform is specifically architected to address both regimes through a **dual-module approach**:

- **Module 1:** Traditional syndrome-measurement-decode-feedback loop for digital gates
- **Module 2:** TDAQEC-based autonomous cooling for analog evolution phases

This is the first unified platform that can seamlessly switch between or combine digital and autonomous QEC—precisely what hybrid DAQC systems need.

## Qcraft Platform Overview

**Qcraft Cloud:** Cloud-based quantum error correction orchestration platform
- Manages fault-tolerant circuit compilation and optimization
- Hosts ML-trained decoder policies and RL-optimized cooling strategies
- Provides real-time telemetry analysis and adaptive policy updates
- Integrates with quantum control stacks via standard APIs

**Qcraft-FPGA:** Hardware-accelerated real-time QEC controller
- Module 1: Sub-microsecond syndrome extraction, ML/LUT decoding, feedback control
- Module 2: Sub-100ns thermodynamic autonomous cooling with RL-adaptive rates
- Seamless integration with superconducting qubit controllers
- Supports arbitrary stabilizer codes (surface, qLDPC, custom)

**Unique Value for IQM:**
- **Hybrid operation modes** that match IQM's digital-analog workflow
- **Co-design optimization** where cloud and FPGA collaborate for maximum performance
- **Reduced gate overhead** by using autonomous cooling during analog phases
- **Scalability** to 54+ qubits with efficient resource utilization

## Proposed Collaboration Scope

We propose a **scoped commercial pilot** to integrate the Qcraft platform with IQM's DAQC processors:

### Phase 1: Integration & Baseline (6 weeks)
- Integrate Qcraft Cloud with IQM quantum control stack
- Deploy Qcraft-FPGA controller interfacing with IQM QPU
- Establish baseline QEC performance metrics on representative circuits

### Phase 2: Optimization & Validation (6 weeks)
- Optimize hybrid digital-analog QEC strategies for IQM architecture
- Train adaptive policies on IQM noise characteristics
- Benchmark performance improvements on optimization and simulation tasks

### Phase 3: Production Deployment (4 weeks)
- Production hardening and integration testing
- Documentation, training, and knowledge transfer
- Joint technical publication preparation

## Technical Deliverables

1. **Qcraft Cloud deployment** configured for IQM systems
2. **Qcraft-FPGA reference implementation** for superconducting qubits
3. **Performance benchmarks** demonstrating:
   - Improved logical qubit fidelity (target: ≥25% improvement)
   - Reduced digital gate overhead (target: ≥30% reduction in syndrome cycles)
   - Extended coherence during analog evolution (target: ≥40% improvement)
4. **Joint technical whitepaper** on hybrid digital-analog QEC
5. **Open-source integration modules** for IQM control stack

## Budget & Timeline

**Duration:** 16 weeks (4 months)  
**Budget:** €180,000 – €220,000

This covers:
- Full-stack integration (Cloud + FPGA + IQM control stack)
- Custom policy development and training
- Hardware interfacing and validation
- Comprehensive documentation and knowledge transfer
- Joint publication preparation

## Strategic Value for IQM

1. **Competitive differentiation:** First hybrid DAQC platform with unified digital + autonomous QEC
2. **Performance acceleration:** Reduce QEC overhead, enabling faster time-to-quantum-advantage
3. **Ecosystem leadership:** Position IQM as the platform of choice for scalable, efficient quantum computing
4. **Revenue opportunities:**
   - Offer Qcraft-enhanced IQM systems to customers
   - Joint product development and co-marketing
   - Collaborative EU grant applications (Quantum Flagship, Digital Europe)

5. **Technical risk mitigation:**
   - Proven technology: Patent-pending FPGA architecture, published theoretical foundations
   - Multi-platform experience: Adaptable across connectivity graphs and noise profiles
   - Qruise partnership validates commercial credibility

## Next Steps

We have prepared a detailed technical proposal that includes:
- Complete system architecture diagrams
- Integration specifications with IQM control stack
- Detailed work package breakdown
- Performance modeling and expected outcomes
- Team composition and relevant expertise

We would welcome the opportunity to schedule a technical deep-dive call to discuss:
1. IQM's specific control stack architecture and integration points
2. Current noise characteristics and calibration data
3. Priority use cases for initial deployment
4. Collaboration timeline and commercial terms

Thank you for considering this collaboration. We believe the combination of IQM's hybrid DAQC hardware with Qcraft's unified QEC platform represents a unique opportunity to accelerate quantum advantage.

Best regards,

**Debasis Mondal**  
Principal Investigator  
Qcraft Platform & TDAQEC Project  
[Contact Information]

---

**Attachments:**
1. Technical Proposal: "Unified QEC Platform for IQM Hybrid DAQC Systems"
2. System Architecture Documentation
3. Team CVs and Publications
4. Qruise Partnership Letter
