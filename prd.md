# Product Requirements Document: Qcraft-FPGA / TDAQEC Firmware
## Unified Qcraft-FPGA and Thermodynamic Dissipative Autonomous Quantum Error Correction System

**Version:** 1.1.0  
**Date:** December 2024  
**Classification:** Product Requirements Document  
**Companion Document:** `tsd.md` (Technical Specification Document)

---

## Table of Contents

1. [Document Purpose & Scope](#1-document-purpose--scope)
2. [Stakeholder Requirements](#2-stakeholder-requirements)
   - 2.4 [New Feature Requirements (v2.0)](#24-new-feature-requirements-v20)
3. [Development Languages & Standards](#3-development-languages--standards)
4. [Tool Chain & Libraries](#4-tool-chain--libraries)
5. [Development Methodology](#5-development-methodology)
6. [Team Structure & Responsibilities](#6-team-structure--responsibilities)
7. [Project Timeline & Milestones](#7-project-timeline--milestones)
8. [Risk Management](#8-risk-management)
9. [Quality Assurance & Acceptance Criteria](#9-quality-assurance--acceptance-criteria)
10. [Licensing & Compliance](#10-licensing--compliance)
11. [Support & Maintenance](#11-support--maintenance)
12. [Budget & Resource Allocation](#12-budget--resource-allocation)
13. [Hardware Platform Selection](#13-hardware-platform-selection)
14. [Security Requirements](#14-security-requirements)
15. [Training & Knowledge Management](#15-training--knowledge-management)
16. [Change Management](#16-change-management)

---

## 1. Document Purpose & Scope

### 1.1 Purpose

This Product Requirements Document (PRD) defines the **non-technical requirements** for the Qcraft-FPGA / TDAQEC firmware project, including development tools, languages, methodologies, team organization, timelines, and acceptance criteria.

**This document complements the `TSD_*.md` split** and intentionally avoids overlap:
- TSD files cover: Architecture, module specifications, configurations, algorithms, data formats for **Module 1 (digital QEC)** and **Module 2 (Qcraft-AC/TDAQEC)**.
- `prd.md` covers: Languages, tools, libraries, processes, team, timeline, quality, business requirements.

### 1.2 Intended Audience

| Audience | Sections of Interest |
|----------|---------------------|
| Project Managers | Sections 5, 6, 7, 12 |
| Hardware Engineers | Sections 3, 4 |
| Software/ML Engineers | Sections 3, 4 |
| QA Engineers | Sections 5, 9 |
| Executives/Stakeholders | Sections 2, 7, 8, 12 |

### 1.3 Document Relationships

```
┌─────────────────────────────────────────────────────────────┐
│                    Project Documentation                     │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────┐     ┌─────────────┐     ┌──────────────┐  │
│  │   prd.md    │────▶│  TSD_*.md   │────▶│  RTL / Code  │  │
│  │  (This Doc) │     │ (Tech Specs)│     │   Artifacts  │  │
│  └─────────────┘     └─────────────┘     └──────────────┘  │
│        │                   │                    │          │
│        ▼                   ▼                    ▼          │
│  ┌─────────────┐     ┌─────────────┐     ┌──────────────┐  │
│  │  Test Plan  │     │  Interface  │     │   User       │  │
│  │             │     │    Docs     │     │   Manual     │  │
│  └─────────────┘     └─────────────┘     └──────────────┘  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 2. Stakeholder Requirements

### 2.1 Primary Stakeholders

| Stakeholder | Role | Key Requirements |
|-------------|------|------------------|
| Quantum Hardware Team | End Users | Sub-100ns latency, reliable operation, easy calibration |
| Research Scientists | Domain Experts | Faithful implementation of CKL theory, configurable experiments |
| System Integrators | Deployment | Clean interfaces, comprehensive documentation, standard protocols |
| Operations Team | Maintenance | Monitoring, logging, remote diagnostics, OTA updates |

### 2.2 Business Requirements

| ID | Requirement | Priority | Success Metric |
|----|-------------|----------|----------------|
| BR-001 | System shall operate autonomously for ≥24 hours without intervention | Critical | MTBF ≥ 24h |
| BR-002 | System shall support multiple quantum hardware platforms | High | ≥2 platforms validated |
| BR-003 | Development shall complete within 18 months from kickoff | High | Milestone adherence |
| BR-004 | System shall be deployable by a trained operator in <4 hours | Medium | Deployment time measured |
| BR-005 | Total cost of ownership shall be minimized through reusable components | Medium | Component reuse ≥60% |

### 2.3 User Stories

```
US-001: As a quantum physicist, I want to configure the cooling parameters 
        via YAML files so that I can rapidly iterate on experiments without 
        recompiling firmware.

US-002: As an operations engineer, I want real-time telemetry dashboards 
        so that I can monitor system health and detect anomalies early.

US-003: As an ML engineer, I want to train RL policies in simulation and 
        deploy them to FPGA with a single command so that I can minimize 
        the sim-to-real gap.

US-004: As a system integrator, I want well-documented APIs and standard 
        interfaces so that I can integrate TDAqEC with existing quantum 
        control stacks.

US-005: As a firmware developer, I want comprehensive testbenches and CI 
        pipelines so that I can confidently make changes without breaking 
        existing functionality.

US-006: As a quantum physicist, I want the cooling rates to auto-calibrate 
        based on code distance so that I can scale experiments from d=3 to d=17 
        without manual parameter tuning. (NEW)

US-007: As a system integrator, I want cooling to automatically pause during 
        gate operations so that dissipative processes don't interfere with 
        coherent quantum gates. (NEW)

US-008: As an ML engineer, I want the FPGA to collect experience tuples 
        (state, action, reward, next_state) so that I can train RL policies 
        offline without simulation-to-real gaps. (NEW)

US-009: As a system integrator, I want the TDAqEC firmware to interface with 
        external DQEC decoders (MWPM, Union-Find) so that I can combine 
        dissipative cooling with digital error correction. (NEW)

US-010: As a QCraft-Desktop user, I want to deploy and monitor **dual-module** Qcraft-FPGA (Module 1 + Module 2) from a single UI so that I can manage digital QEC and TDAQEC cooling as one system. (NEW)

US-011: As a QICK/Qubec integrator, I want Qcraft-FPGA to expose a stable API and configuration schema so that I can plug it into existing quantum control stacks without modifying low-level firmware. (NEW)

US-012: As an ML engineer, I want a well-defined MLOps pipeline (policy registry, shadow testing, automated promotion/rollback) so that I can iterate on decoder and cooling policies safely. (NEW)

US-013: As an operations / ML engineer, I want an **always-online Module 1 policy service** in the lab/cloud that stays connected to the QPU controller/FPGA even when users close QCraft-Desktop, so that queued and long-running jobs can still receive updated decoder policies (LUTs, ML models, hierarchical UF edge graphs) based on fresh syndrome and telemetry data. (NEW)
```

### 2.4 New Feature Requirements (v2.0)

| ID | Feature | Description | Priority |
|----|---------|-------------|----------|
| FR-001 | Liouvillian Calibration | Auto-scale γ, V_max, margins based on code distance d | Critical |
| FR-002 | Gate Synchronization | Mutual exclusion between cooling and gate operations | Critical |
| FR-003 | External DQEC Interface | Support for external decoders (MWPM, Union-Find) | High |
| FR-004 | Experience Buffer | On-chip (s,a,r,s') collection for RL training | High |
| FR-005 | Stroboscopic Sync | Periodic cooling windows aligned to external triggers | Medium |
| FR-006 | Enhanced Reward Function | CKL penalties, stability bonuses, action costs | High |
| FR-007 | Telemetry Streaming | AXI-Stream DMA for real-time metrics to host | High |
| FR-008 | Dual-Module Qcraft-FPGA Support | Synchronized deployment and control of Module 1 + Module 2 via QCraft-Desktop | Critical |
| FR-009 | QICK/Qubec Integration | Provide QICK/Qubec-compatible configuration and API layers | High |
| FR-010 | Policy MLOps Pipeline | Model registry, shadow evaluation, and automated policy promotion/rollback | High |
| FR-011 | Module 1 Cloud Policy Service | Introduce a lab/cloud-resident service that (a) stays connected to the QPU controller/FPGA when Desktop is offline, (b) consumes circuit metadata and Module 1 telemetry/syndromes, and (c) pushes updated decoder policies (LUTs, ML models, hierarchical UF edge RAM layouts) over the control plane while respecting TSD_05 hot-swap rules. Desktop decides the initial decoder stack and submits jobs; the cloud service owns ongoing policy adaptation. | High |

> **Implementation Note (FR-007)**: telemetry_streamer module instantiated in tdaqec_top, connected to M2 datapath. AXI-Stream output propagated through tdaqec_fpga_top → qcraft_fpga_top. Cloud connectivity registers (ADDR 200-215) implemented in config_regs.sv. Heartbeat, uptime, capability_flags, link_status registers functional. Telemetry enable/sample_period configurable via AXI-Lite.

> **Implementation Note (FR-008)**: Runtime module enable/disable via ADDR_MODULE_CTRL (0xD2) in config_regs.sv. M1 output gating implemented in qcraft_fpga_top (qec_complete_o, qec_fault_o, m1_corr_cmd_valid_o, m1_tlm_tvalid_o gated by module_ctrl_i[0]). Module 1 cloud connectivity (fw_version, heartbeat, uptime, capability_flags, module_status) added to m1_ctrl_telemetry.sv. Both modules can be independently enabled/disabled from AXI-Lite.

> **Implementation Note (FR-011)**: The cloud policy service is implemented as the `qcraft-fpga-bridge`
> pip package (analogous to `digital_twin_qpu`). It runs within the TDQPU C6i VM, registers as `providerName='TDQPU'`
> in Qcraft Cloud's `DeviceProfileConfig` with onboarding type `QPU`, and receives jobs via HTTPS (T2) through the Spring
> Cloud Gateway. The FPGA modules (Module 1 + Module 2) are **internal components** of TDQPU — they are NOT a separate provider.
> It is NOT a cloud-hosted microservice. Cloud push of decoder policies uses the same
> `FpgaBridgeClient.push_policy()` call as Module 2 cooling policy push.

---

## 3. Development Languages & Standards

### 3.1 FPGA/ASIC RTL Development

| Component | Language | Standard | Rationale |
|-----------|----------|----------|-----------|
| **Core RTL** | SystemVerilog | IEEE 1800-2017 | Industry standard, strong typing, interfaces, assertions |
| **Testbenches** | SystemVerilog + UVM | UVM 1.2 | Constrained random verification, coverage-driven |
| **High-Level Synthesis** | C++17 / HLS | Vitis HLS / Catapult | Rapid prototyping of DSP and RL inference blocks |
| **Formal Verification** | SVA (SystemVerilog Assertions) | IEEE 1800-2017 | Prove safety properties on critical paths |

#### 3.1.1 RTL Coding Standards

```yaml
rtl_standards:
  naming_conventions:
    modules: "snake_case"           # e.g., syndrome_detector
    signals: "snake_case"           # e.g., syndrome_valid
    parameters: "UPPER_SNAKE_CASE"  # e.g., NUM_STABILIZERS
    types: "PascalCase_t"           # e.g., SyndromeVector_t
    interfaces: "snake_case_if"     # e.g., axi_stream_if
    
  file_organization:
    one_module_per_file: true
    header_comments: required
    synthesis_guards: required
    
  design_rules:
    max_module_lines: 500
    max_always_block_lines: 50
    registered_outputs: required
    async_reset: prohibited  # Use sync reset only
    inferred_latches: prohibited
    
  documentation:
    port_descriptions: required
    parameter_descriptions: required
    state_machine_diagrams: required
```

### 3.2 Host Software Development

| Component | Language | Standard/Version | Rationale |
|-----------|----------|------------------|-----------|
| **RL Training** | Python | 3.10+ | ML ecosystem, rapid prototyping |
| **Host Driver** | C++ | C++20 | Performance, low-level hardware access |
| **Configuration Tools** | Python | 3.10+ | YAML handling, scripting |
| **Visualization** | Python + TypeScript | - | Dashboards, real-time plots |
| **FPGA Interaction** | Python (via pybind11) | - | High-level API for researchers |

#### 3.2.1 Python Coding Standards

```yaml
python_standards:
  version: "3.10+"
  
  style:
    formatter: "black"
    line_length: 100
    linter: "ruff"
    type_checker: "mypy"
    docstrings: "google"
    
  organization:
    src_layout: true
    tests_directory: "tests/"
    
  requirements:
    pinned_versions: true
    lock_file: "poetry.lock"
    virtual_env: "poetry"
```

#### 3.2.2 C++ Coding Standards

```yaml
cpp_standards:
  version: "C++20"
  
  style:
    formatter: "clang-format"
    style_guide: "Google"
    
  safety:
    warnings: "-Wall -Wextra -Werror"
    sanitizers: ["address", "undefined"]
    static_analysis: "clang-tidy"
    
  memory:
    smart_pointers: required
    raw_new_delete: prohibited
    raii: required
```

### 3.3 Documentation Languages

| Document Type | Format | Tooling |
|---------------|--------|---------|
| Specifications | Markdown | MkDocs + Material theme |
| API Documentation | Doxygen + Sphinx | Auto-generated from code |
| Diagrams | Mermaid + Draw.io | Embedded in Markdown |
| Waveforms | WaveDrom | For timing diagrams |

---

## 4. Tool Chain & Libraries

### 4.1 FPGA Development Tools

#### 4.1.1 Synthesis & Implementation

| Tool | Vendor | Version | Purpose |
|------|--------|---------|---------|
| **Vivado Design Suite** | AMD/Xilinx | 2023.2+ | Synthesis, P&R, bitstream (Ultrascale+) |
| **Quartus Prime Pro** | Intel/Altera | 23.3+ | Alternative for Intel FPGAs |
| **Vitis HLS** | AMD/Xilinx | 2023.2+ | High-level synthesis for DSP/RL |
| **Catapult HLS** | Siemens | 2023.1+ | Alternative HLS (ASIC-friendly) |

#### 4.1.2 Simulation & Verification

| Tool | Purpose | License |
|------|---------|---------|
| **Verilator** | Fast RTL simulation, lint | Open Source (LGPL) |
| **cocotb** | Python-based testbenches | Open Source (BSD) |
| **Icarus Verilog** | Quick functional simulation | Open Source (GPL) |
| **Questa/ModelSim** | Full UVM, mixed-signal | Commercial |
| **VCS** | High-performance simulation | Commercial |
| **Xcelium** | Alternative commercial sim | Commercial |

#### 4.1.3 Formal Verification

| Tool | Purpose |
|------|---------|
| **JasperGold** | Formal property verification |
| **SymbiYosys** | Open-source formal verification |
| **Questa Formal** | Assertion-based verification |

### 4.2 RL Training Libraries

#### 4.2.1 Core ML Stack

```yaml
ml_dependencies:
  # Core frameworks
  pytorch: ">=2.1.0"          # Primary DL framework
  numpy: ">=1.24.0"           # Numerical computing
  scipy: ">=1.11.0"           # Scientific computing
  
  # RL libraries
  stable-baselines3: ">=2.2.0"  # PPO, SAC, TD3 implementations
  gymnasium: ">=0.29.0"         # RL environment API
  tianshou: ">=0.5.0"           # Alternative RL library
  
  # Experiment tracking
  mlflow: ">=2.9.0"           # Model registry, tracking
  wandb: ">=0.16.0"           # Alternative experiment tracking
  
  # Distributed training
  ray: ">=2.8.0"              # Distributed RL (RLlib)
  
  # Hyperparameter optimization
  optuna: ">=3.4.0"           # Hyperparameter search
```

#### 4.2.2 Quantum Simulation

```yaml
quantum_simulation:
  # Lindblad simulation
  qutip: ">=5.0.0"            # Quantum Toolbox in Python
  
  # Alternative simulators
  cirq: ">=1.3.0"             # Google's quantum SDK
  qiskit: ">=1.0.0"           # IBM's quantum SDK (for comparison)
  
  # Custom fast simulator
  numba: ">=0.58.0"           # JIT compilation for simulation
  jax: ">=0.4.20"             # Accelerated numpy (GPU support)
```

#### 4.2.3 Model Deployment

```yaml
deployment_tools:
  # Quantization & optimization
  onnx: ">=1.15.0"            # Model interchange format
  onnxruntime: ">=1.16.0"     # Optimized inference
  
  # FPGA deployment
  hls4ml: ">=0.8.0"           # ML to HLS conversion
  finn: "latest"              # Xilinx NN framework (optional)
  
  # Quantization-aware training
  brevitas: ">=0.10.0"        # PyTorch quantization library
```

### 4.3 Host Software Libraries

#### 4.3.1 FPGA Communication

```yaml
fpga_communication:
  # PCIe / DMA
  xrt: ">=2.15.0"             # Xilinx Runtime Library
  pynq: ">=3.0.0"             # Python for Zynq (if applicable)
  
  # Low-level access
  pybind11: ">=2.11.0"        # C++/Python bindings
  cffi: ">=1.16.0"            # C FFI for Python
  
  # Serial / JTAG
  pyserial: ">=3.5"           # UART communication
  openocd: ">=0.12.0"         # JTAG debugging
```

#### 4.3.2 Configuration & Data

```yaml
configuration_libs:
  # YAML handling
  pyyaml: ">=6.0.1"           # YAML parser
  ruamel.yaml: ">=0.18.0"     # Advanced YAML (round-trip)
  pydantic: ">=2.5.0"         # Data validation
  
  # Schema validation
  jsonschema: ">=4.20.0"      # JSON/YAML schema validation
  
  # Data storage
  h5py: ">=3.10.0"            # HDF5 for telemetry data
  zarr: ">=2.16.0"            # Chunked array storage
  pyarrow: ">=14.0.0"         # Columnar data (Parquet)
```

#### 4.3.3 Visualization & Monitoring

```yaml
visualization:
  # Dashboards
  grafana: ">=10.0.0"         # Metrics dashboards
  prometheus: ">=2.47.0"      # Metrics collection
  
  # Python plotting
  matplotlib: ">=3.8.0"       # Static plots
  plotly: ">=5.18.0"          # Interactive plots
  bokeh: ">=3.3.0"            # Real-time streaming plots
  
  # Web UI
  streamlit: ">=1.28.0"       # Quick dashboards
  dash: ">=2.14.0"            # Production dashboards
```

### 4.4 DevOps & Infrastructure

#### 4.4.1 CI/CD Tools

| Tool | Purpose |
|------|---------|
| **GitHub Actions** | Primary CI/CD platform |
| **GitLab CI** | Alternative (self-hosted option) |
| **Jenkins** | Legacy/complex pipelines |
| **Docker** | Containerization |
| **Podman** | Rootless containers (security) |

#### 4.4.2 Infrastructure as Code

```yaml
infrastructure:
  # Container orchestration
  kubernetes: ">=1.28"        # If cloud deployment needed
  docker-compose: ">=2.23"    # Local development
  
  # Configuration management
  ansible: ">=2.16"           # Lab machine provisioning
  
  # Secrets management
  vault: ">=1.15"             # HashiCorp Vault
  
  # Artifact storage
  artifactory: ">=7.0"        # Binary artifacts
  minio: "latest"             # S3-compatible (local)
```

### 4.5 Recommended IDE & Editor Setup

```yaml
development_environment:
  fpga_rtl:
    primary: "VS Code + Verilog/SystemVerilog extensions"
    alternative: "Vivado IDE (for block design)"
    extensions:
      - "mshr-h.veriloghdl"
      - "eirikpre.systemverilog"
      - "wavetrace.wavetrace"
    
  python:
    primary: "VS Code + Python extension"
    alternative: "PyCharm Professional"
    extensions:
      - "ms-python.python"
      - "ms-python.vscode-pylance"
      - "charliermarsh.ruff"
    
  cpp:
    primary: "VS Code + clangd"
    alternative: "CLion"
    extensions:
      - "llvm-vs-code-extensions.vscode-clangd"
      - "ms-vscode.cmake-tools"
```

---

## 5. Development Methodology

### 5.1 Agile Framework

The project follows a **Scrum-based Agile methodology** with hardware-specific adaptations.

```
┌─────────────────────────────────────────────────────────────────┐
│                      Sprint Structure (2 weeks)                  │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  Day 1: Sprint Planning                                         │
│  Days 2-9: Development & Daily Standups                        │
│  Day 10: Integration & Testing                                  │
│  Day 11-12: Sprint Review & Retrospective                       │
│                                                                 │
│  Hardware-Specific:                                             │
│  - Synthesis runs scheduled overnight                           │
│  - Long simulations run in parallel                             │
│  - Hardware lab time blocked in advance                         │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

### 5.2 Version Control Strategy

```yaml
git_workflow:
  branching_model: "GitFlow"
  
  branches:
    main: "Production-ready code"
    develop: "Integration branch"
    feature/*: "New features"
    bugfix/*: "Bug fixes"
    release/*: "Release preparation"
    hotfix/*: "Critical production fixes"
    
  commit_conventions:
    format: "Conventional Commits"
    types:
      - "feat"      # New feature
      - "fix"       # Bug fix
      - "docs"      # Documentation
      - "rtl"       # RTL changes
      - "tb"        # Testbench changes
      - "hls"       # HLS changes
      - "ml"        # ML/RL changes
      - "ci"        # CI/CD changes
      - "refactor"  # Code refactoring
      
  code_review:
    required_approvals: 2
    rtl_changes_require: "Hardware lead approval"
    ml_changes_require: "ML lead approval"
```

### 5.3 Continuous Integration Pipeline

```yaml
ci_pipeline:
  stages:
    - name: "lint"
      jobs:
        - rtl_lint: "verilator --lint-only"
        - python_lint: "ruff check"
        - cpp_lint: "clang-tidy"
      duration: "~5 minutes"
      
    - name: "unit_test"
      jobs:
        - rtl_unit: "cocotb individual modules"
        - python_unit: "pytest unit/"
        - cpp_unit: "ctest"
      duration: "~15 minutes"
      
    - name: "integration_test"
      jobs:
        - rtl_integration: "cocotb system tests"
        - rl_integration: "policy evaluation"
      duration: "~30 minutes"
      
    - name: "synthesis"
      jobs:
        - vivado_synth: "Out-of-context synthesis"
      duration: "~2 hours"
      trigger: "merge to develop only"
      
    - name: "full_build"
      jobs:
        - bitstream: "Full P&R + bitstream"
        - timing_check: "Verify timing closure"
      duration: "~6 hours"
      trigger: "nightly + release branches"
```

### 5.4 Documentation Requirements

| Document | Owner | Review Cycle | Location |
|----------|-------|--------------|----------|
| PRD (this) | Product Manager | Quarterly | `docs/prd.md` |
| TSD | Tech Lead | Per release | `docs/tsd.md` |
| API Reference | Developers | Continuous | Auto-generated |
| User Guide | Tech Writer | Per release | `docs/user_guide/` |
| Release Notes | Release Manager | Per release | `CHANGELOG.md` |

---

## 6. Team Structure & Responsibilities

### 6.1 Core Team

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          Project Organization                                │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│                         ┌──────────────────┐                                │
│                         │  Project Manager │                                │
│                         │    (1 FTE)       │                                │
│                         └────────┬─────────┘                                │
│                                  │                                          │
│      ┌────────────┬──────────────┼──────────────┬────────────┐              │
│      │            │              │              │            │              │
│      ▼            ▼              ▼              ▼            ▼              │
│ ┌─────────┐ ┌──────────┐ ┌─────────────┐ ┌─────────┐ ┌───────────┐         │
│ │Hardware │ │ Software │ │     QA      │ │ DevOps/ │ │  Quantum  │         │
│ │  Lead   │ │   Lead   │ │    Lead     │ │Platform │ │ Physicist │         │
│ │ (1 FTE) │ │ (1 FTE)  │ │  (1 FTE)    │ │ (1 FTE) │ │ (0.5 FTE) │         │
│ └────┬────┘ └────┬─────┘ └──────┬──────┘ └─────────┘ └───────────┘         │
│      │           │              │                                           │
│      ▼           ▼              ▼                                           │
│ ┌─────────┐ ┌──────────┐ ┌─────────────┐                                   │
│ │RTL Eng  │ │ ML Eng   │ │ Test Eng    │                                   │
│ │ (2 FTE) │ │ (2 FTE)  │ │ (1 FTE)     │                                   │
│ │         │ │          │ │             │                                   │
│ │HLS Eng  │ │ Host SW  │ │ Security    │                                   │
│ │ (1 FTE) │ │ (1 FTE)  │ │ (0.5 FTE)   │                                   │
│ └─────────┘ └──────────┘ └─────────────┘                                   │
│                                                                             │
│  Total: 13 FTE                                                              │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 6.2 Role Descriptions

| Role | Responsibilities | Required Skills |
|------|------------------|-----------------|
| **Project Manager** | Timeline, resources, stakeholder communication | PMP, hardware project experience |
| **Hardware Lead** | RTL architecture, timing closure, ASIC liaison | 10+ years FPGA/ASIC, SV expert |
| **RTL Engineers** | Module implementation, verification | SystemVerilog, UVM, FPGA tools |
| **HLS Engineer** | DSP blocks, RL inference in HLS | C++, Vitis/Catapult HLS |
| **Software Lead** | Host stack, integration, deployment | C++, Python, system architecture |
| **ML Engineers** | RL training, quantization, sim2real | PyTorch, RL algorithms |
| **Host SW Engineer** | Drivers, APIs, configuration tools | C++, Linux, PCIe |
| **QA Lead** | Test strategy, coverage, automation | Verification methodology, CI/CD |
| **Test Engineer** | Test implementation, regression | cocotb, pytest, automation |
| **DevOps/Platform Eng** | CI/CD, infrastructure, containerization | GitHub Actions, Docker, Ansible |
| **Quantum Physicist** | Domain expertise, CKL validation, physics consultation | PhD in quantum physics, superconducting qubits |
| **Security Engineer** | Bitstream protection, secure boot, threat modeling | FPGA security, cryptography, penetration testing |

### 6.3 RACI Matrix

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                                    RACI Matrix                                           │
│  R=Responsible, A=Accountable, C=Consulted, I=Informed                                  │
├─────────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                         │
│  Decision / Activity       │ PM │ HW │ SW │ QA │DevOps│Phys│ Sec │                     │
│  ──────────────────────────┼────┼────┼────┼────┼──────┼────┼─────┤                     │
│  Architecture decisions    │ A  │ R  │ R  │ C  │  C   │ C  │  C  │                     │
│  RTL implementation        │ I  │ A  │ C  │ C  │  I   │ C  │  I  │                     │
│  RL algorithm design       │ I  │ C  │ A  │ C  │  I   │ R  │  I  │                     │
│  CKL compliance validation │ I  │ C  │ C  │ R  │  I   │ A  │  I  │                     │
│  Security implementation   │ I  │ C  │ C  │ C  │  C   │ I  │  A  │                     │
│  CI/CD pipeline            │ I  │ C  │ C  │ C  │  A   │ I  │  C  │                     │
│  Test strategy             │ I  │ C  │ C  │ A  │  C   │ C  │  C  │                     │
│  Release approval          │ A  │ R  │ R  │ R  │  R   │ C  │  R  │                     │
│  Budget allocation         │ A  │ C  │ C  │ C  │  C   │ I  │  C  │                     │
│  Vendor selection          │ A  │ R  │ R  │ C  │  C   │ I  │  C  │                     │
│  Quantum hardware access   │ A  │ C  │ C  │ C  │  I   │ R  │  I  │                     │
│  Incident response         │ I  │ C  │ C  │ C  │  R   │ I  │  A  │                     │
│                                                                                         │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```

### 6.4 External Dependencies

| Resource | Provider | Purpose |
|----------|----------|---------|
| Quantum Hardware Access | Partner Lab | Validation & testing |
| FPGA Boards | Vendor (AMD/Intel) | Development & deployment |
| Commercial EDA Tools | Siemens/Cadence/Synopsys | ASIC flow, advanced verification |
| Cloud Compute | AWS/GCP | RL training at scale |

---

## 7. Project Timeline & Milestones

### 7.1 Phase Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           18-Month Project Timeline                          │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  M1-M3        M4-M6        M7-M9       M10-M12      M13-M15     M16-M18    │
│  ┌────┐       ┌────┐       ┌────┐       ┌────┐       ┌────┐      ┌────┐    │
│  │ P1 │──────▶│ P2 │──────▶│ P3 │──────▶│ P4 │──────▶│ P5 │─────▶│ P6 │    │
│  │    │       │    │       │    │       │    │       │    │      │    │    │
│  │Found│       │Core│       │RL  │       │Integ│      │Valid│     │Prod│    │
│  │ation│       │RTL │       │Eng │       │ration│     │ation│     │    │    │
│  └────┘       └────┘       └────┘       └────┘       └────┘      └────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 7.2 Milestone Definitions

| Milestone | Target Date | Deliverables | Exit Criteria |
|-----------|-------------|--------------|---------------|
| **M1: Foundation** | Month 3 | Development environment, CI/CD, architecture freeze | All tools operational, TSD v1.0 approved |
| **M2: Core RTL** | Month 6 | DSP, syndrome engine, basic cooling control | Modules pass unit tests, synthesis clean |
| **M3: RL Integration** | Month 9 | RL inference on FPGA, training pipeline | Policy deploys, latency target met |
| **M4: System Integration** | Month 12 | Full system, host stack, telemetry | End-to-end demo in simulation |
| **M5: Hardware Validation** | Month 15 | Validated on quantum hardware | CKL conditions verified experimentally |
| **M6: Production Release** | Month 18 | Documentation, training, handoff | All acceptance criteria met |

### 7.3 Detailed Phase Breakdown

#### Phase 1: Foundation (Months 1-3)

| Week | Activities |
|------|------------|
| 1-2 | Environment setup, tool installation, repo structure |
| 3-4 | Architecture review, interface definitions |
| 5-6 | CI/CD pipeline, linting, basic tests |
| 7-8 | Skeleton RTL structure, cocotb framework |
| 9-10 | TSD finalization, design review |
| 11-12 | Risk assessment, resource planning |

#### Phase 2: Core RTL (Months 4-6)

| Week | Activities |
|------|------------|
| 13-16 | ADC/DAC interfaces, clock domains |
| 17-20 | DDC, FIR filter bank, demodulation |
| 21-24 | Syndrome detector, defect weight calculator |

#### Phase 3: RL Engineering (Months 7-9)

| Week | Activities |
|------|------------|
| 25-28 | Simulation environment (QuTiP), baseline RL training |
| 29-32 | Quantization, HLS implementation of policy network |
| 33-36 | Continuous learning framework, safe RL constraints |

#### Phase 4: System Integration (Months 10-12)

| Week | Activities |
|------|------------|
| 37-40 | Full system integration, host driver |
| 41-44 | Configuration system, telemetry |
| 45-48 | End-to-end simulation validation |

#### Phase 5: Hardware Validation (Months 13-15)

| Week | Activities |
|------|------------|
| 49-52 | FPGA deployment, lab bring-up |
| 53-56 | Quantum hardware integration |
| 57-60 | CKL validation experiments |

#### Phase 6: Production (Months 16-18)

| Week | Activities |
|------|------------|
| 61-64 | Performance optimization, bug fixes |
| 65-68 | Documentation, user training |
| 69-72 | Handoff, support transition |

### 7.4 Critical Path Analysis

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                              Critical Path (18 months)                                   │
├─────────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                         │
│  CRITICAL PATH (no slack):                                                              │
│  ═══════════════════════════════════════════════════════════════════════════════════   │
│                                                                                         │
│  [M1-M3]           [M4-M6]           [M7-M9]          [M13-M15]        [M16-M18]        │
│  TSD Freeze ──────▶ Syndrome  ──────▶ RL on   ──────▶ Quantum  ──────▶ Production       │
│  + Interfaces       Detector         FPGA            Hardware          Release          │
│                     Complete         Working         Validated                          │
│                                                                                         │
│  PARALLEL PATHS (have slack):                                                           │
│  ───────────────────────────────────────────────────────────────────────────────────   │
│                                                                                         │
│  [M1-M6]                              [M10-M12]                                         │
│  CI/CD Pipeline ────────────────────▶ Host Stack ──────────────────────▶               │
│  (2 months slack)                     (1 month slack)                                   │
│                                                                                         │
│  [M4-M9]                                                                                │
│  RL Training in Sim ───────────────────────────────────────────────────▶               │
│  (parallel to RTL, feeds into M7)                                                       │
│                                                                                         │
│  DEPENDENCIES:                                                                          │
│  • RL on FPGA requires: Syndrome detector + trained policy + HLS inference             │
│  • Quantum validation requires: Full system + lab access + physicist availability      │
│  • Production release requires: All validation passed + docs complete                   │
│                                                                                         │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```

### 7.5 Go/No-Go Decision Points

| Gate | Timing | Go Criteria | No-Go Actions |
|------|--------|-------------|---------------|
| **G1: Architecture Freeze** | End M3 | TSD approved, interfaces frozen, resource budget validated | Extend P1 by 2 weeks, escalate blockers |
| **G2: RTL Complete** | End M6 | All modules synthesize, unit tests pass, timing met | Identify failing modules, add resources, replan |
| **G3: RL Integration** | End M9 | Policy deploys to FPGA, latency <100ns, fidelity >0.99 in sim | Simplify network, relax targets, or extend phase |
| **G4: System Integration** | End M12 | End-to-end demo works in simulation, host stack functional | Debug integration issues, extend by 1 month max |
| **G5: Hardware Validation** | End M15 | CKL conditions verified, MTBF >24h on quantum hardware | Iterate on policy, extend lab time, physics review |
| **G6: Release** | End M18 | All acceptance criteria met, docs complete, training done | Hotfix release, defer features, extend support |

#### Go/No-Go Meeting Protocol

```yaml
go_nogo_protocol:
  attendees:
    required: ["PM", "Hardware Lead", "Software Lead", "QA Lead"]
    optional: ["Quantum Physicist", "Stakeholder Rep"]
    
  inputs:
    - "Milestone completion report"
    - "Test results summary"
    - "Risk register update"
    - "Resource status"
    
  decision_criteria:
    go:
      - "All critical criteria met"
      - "No blocking issues"
      - "Resources available for next phase"
    conditional_go:
      - "Minor issues with mitigation plan"
      - "Criteria met with documented exceptions"
    no_go:
      - "Critical criteria not met"
      - "Blocking issues without resolution"
      - "Unacceptable risk to proceed"
      
  outputs:
    - "Decision record (Go/Conditional Go/No-Go)"
    - "Action items with owners and dates"
    - "Updated schedule if needed"
    - "Communication to stakeholders"
```

### 7.6 Schedule Buffer Strategy

| Phase | Planned Duration | Buffer | Total | Buffer Usage Trigger |
|-------|------------------|--------|-------|---------------------|
| P1: Foundation | 12 weeks | 2 weeks | 14 weeks | Architecture disagreements |
| P2: Core RTL | 12 weeks | 2 weeks | 14 weeks | Timing closure issues |
| P3: RL Engineering | 12 weeks | 3 weeks | 15 weeks | Sim-to-real gap >15% |
| P4: Integration | 12 weeks | 2 weeks | 14 weeks | Interface mismatches |
| P5: Validation | 12 weeks | 4 weeks | 16 weeks | Quantum hardware access delays |
| P6: Production | 12 weeks | 1 week | 13 weeks | Documentation gaps |

**Total buffer: 14 weeks (available for reallocation across phases)**

---

## 8. Risk Management

### 8.1 Risk Register

#### 8.1.1 Technical Risks

| ID | Risk | Probability | Impact | Mitigation | Owner |
|----|------|-------------|--------|------------|-------|
| R-001 | Timing closure failure on FPGA | Medium | High | Early floorplanning, incremental synthesis, timing-driven design | HW Lead |
| R-002 | RL policy doesn't generalize to real hardware | High | High | Domain randomization, system ID, conservative initial deployment | SW Lead |
| R-003 | Latency target not achievable | Medium | Critical | Architecture review early, HLS optimization, pipelining | HW Lead |
| R-004 | CKL conditions not satisfied in practice | Medium | Critical | Conservative margins, fallback policies, physics consultation | Physicist |
| R-005 | ADC/DAC integration issues | Medium | High | Early prototyping, vendor support engagement, backup components | HW Lead |
| R-006 | Power budget exceeded (FPGA thermal) | Medium | Medium | Power analysis early, clock gating, reduce RL network size | HW Lead |
| R-007 | Memory bandwidth insufficient for RL | Low | High | On-chip buffers, memory architecture review, compression | HW Lead |
| R-008 | Quantization degrades RL performance | Medium | Medium | Quantization-aware training, increase bit-width, mixed precision | SW Lead |

#### 8.1.2 External Risks

| ID | Risk | Probability | Impact | Mitigation | Owner |
|----|------|-------------|--------|------------|-------|
| R-009 | Quantum hardware access delays | Medium | High | Parallel simulation work, schedule buffers, alternative labs | PM |
| R-010 | FPGA supply chain disruption | Medium | High | Order early, maintain inventory, identify alternative boards | PM |
| R-011 | Key component obsolescence | Low | Medium | Long-term supply agreements, design for component flexibility | HW Lead |
| R-012 | Cryogenic cable/connector failures | Medium | Medium | Qualified components, spares inventory, thermal cycling tests | HW Lead |
| R-013 | Vendor tool bugs (Vivado, etc.) | Medium | Medium | Version pinning, regression testing, vendor support contract | DevOps |

#### 8.1.3 Organizational Risks

| ID | Risk | Probability | Impact | Mitigation | Owner |
|----|------|-------------|--------|------------|-------|
| R-014 | Key personnel departure | Low | High | Documentation, cross-training, knowledge sharing, retention incentives | PM |
| R-015 | Scope creep | Medium | Medium | Change control process, prioritized backlog, stakeholder alignment | PM |
| R-016 | Tool licensing issues | Low | Medium | Budget allocation, open-source alternatives, multi-year agreements | PM |
| R-017 | Insufficient domain expertise | Medium | High | Quantum physicist on team, academic partnerships, training | PM |
| R-018 | Team communication breakdown (remote/hybrid) | Medium | Medium | Regular syncs, documentation culture, co-location for critical phases | PM |

#### 8.1.4 Security & Compliance Risks

| ID | Risk | Probability | Impact | Mitigation | Owner |
|----|------|-------------|--------|------------|-------|
| R-019 | IP theft or unauthorized access | Low | Critical | Encryption, access controls, audit logging, NDAs | Security |
| R-020 | Export compliance violation | Low | Critical | Legal review, classification assessment, training | PM |
| R-021 | Open-source license violation | Low | Medium | License scanning, SBOM, legal review of dependencies | DevOps |
| R-022 | Supply chain attack (compromised tools/libs) | Low | High | Verified sources, hash checking, isolated build environment | Security |

### 8.2 Risk Scoring Methodology

```yaml
risk_scoring:
  probability:
    low: 
      range: "<20%"
      score: 1
    medium:
      range: "20-60%"
      score: 2
    high:
      range: ">60%"
      score: 3
      
  impact:
    low:
      description: "Minor delay or cost increase <5%"
      score: 1
    medium:
      description: "Moderate delay (1-4 weeks) or cost increase 5-15%"
      score: 2
    high:
      description: "Major delay (1-3 months) or cost increase 15-30%"
      score: 3
    critical:
      description: "Project failure, >3 month delay, or cost increase >30%"
      score: 4
      
  risk_score: "probability_score × impact_score"
  
  thresholds:
    low: "1-2"
    medium: "3-6"
    high: "8-12"
    
  review_frequency:
    high_risks: "Weekly"
    medium_risks: "Bi-weekly"
    low_risks: "Monthly"
```

### 8.3 Contingency Plans

```yaml
contingency_plans:
  timing_closure_failure:
    triggers:
      - "Timing slack negative after 3 P&R iterations"
    actions:
      - "Reduce clock frequency by 10% increments"
      - "Simplify RL network architecture"
      - "Move non-critical logic to slower clock domain"
    escalation: "Architecture change review within 1 week"
    
  rl_generalization_failure:
    triggers:
      - "Sim-to-real gap >20% on key metrics"
    actions:
      - "Increase domain randomization range"
      - "Collect more real hardware data"
      - "Switch to more conservative baseline policy"
    escalation: "Research collaboration within 2 weeks"
    
  quantum_hardware_delay:
    triggers:
      - "Hardware access delayed >4 weeks"
    actions:
      - "Extend simulation validation"
      - "Use alternative hardware platform if available"
      - "Focus on FPGA-only testing"
    escalation: "Schedule revision within 1 week"
```

---

## 9. Quality Assurance & Acceptance Criteria

### 9.1 Quality Gates

| Gate | Stage | Criteria | Approver |
|------|-------|----------|----------|
| **G1** | Architecture | TSD approved, interfaces defined | Tech Lead + Stakeholders |
| **G2** | Module Complete | Unit tests pass, lint clean, coverage >90% | HW/SW Lead |
| **G3** | Integration | System tests pass, latency verified | QA Lead |
| **G4** | Validation | CKL conditions met on hardware | Tech Lead + Scientists |
| **G5** | Release | All acceptance criteria met, docs complete | PM + Stakeholders |

### 9.2 Acceptance Criteria

#### 9.2.1 Functional Acceptance

| ID | Criterion | Verification Method |
|----|-----------|---------------------|
| FA-001 | System detects and corrects single-qubit errors | HIL test with injected errors |
| FA-002 | RL policy achieves fidelity ≥0.995 in simulation | Benchmark suite |
| FA-003 | All YAML configurations load without error | Automated config tests |
| FA-004 | Hot-swap of RL policy completes in <10ms | Timing measurement |
| FA-005 | Telemetry streams at configured rate without loss | Stress test |
| FA-006 | Liouvillian calibrator scales γ correctly for d=3-17 | Parameterized unit tests |
| FA-007 | Gate sync controller guarantees γ=0 during gates | Assertion-based verification |
| FA-008 | External DQEC decoder interface functions correctly | Integration test with mock decoder |
| FA-009 | Experience buffer collects valid (s,a,r,s') tuples | RL training pipeline test |

#### 9.2.2 Performance Acceptance

| ID | Criterion | Verification Method |
|----|-----------|---------------------|
| PA-001 | End-to-end latency <100ns (target 50ns) | Hardware timing measurement |
| PA-002 | FPGA resource utilization <80% | Synthesis report |
| PA-003 | Host CPU usage <20% during operation | Profiling |
| PA-004 | Telemetry data rate sustained at 1 MHz | DMA throughput test |

#### 9.2.3 Reliability Acceptance

| ID | Criterion | Verification Method |
|----|-----------|---------------------|
| RA-001 | MTBF ≥24 hours continuous operation | Soak test |
| RA-002 | Graceful recovery from host disconnect | Fault injection |
| RA-003 | No data corruption in config/telemetry | Checksums, integrity tests |
| RA-004 | Safe state achieved within 10ns of critical fault | Assertion monitoring |

### 9.3 Test Coverage Requirements

```yaml
coverage_targets:
  rtl:
    line_coverage: ">= 95%"
    toggle_coverage: ">= 90%"
    fsm_coverage: "100% states, >= 90% transitions"
    assertion_coverage: "100%"
    
  python:
    line_coverage: ">= 90%"
    branch_coverage: ">= 85%"
    
  cpp:
    line_coverage: ">= 90%"
    branch_coverage: ">= 85%"
    
  integration:
    use_case_coverage: "100% of defined use cases"
    error_path_coverage: ">= 80%"
```

---

## 10. Licensing & Compliance

### 10.1 Open Source Licenses (Used)

| Component | License | Compatibility | Notes |
|-----------|---------|---------------|-------|
| Verilator | LGPL-3.0 | ✓ | Simulation only, no linking |
| cocotb | BSD-3-Clause | ✓ | Permissive |
| PyTorch | BSD-style | ✓ | Permissive |
| stable-baselines3 | MIT | ✓ | Permissive |
| QuTiP | BSD-3-Clause | ✓ | Permissive |
| hls4ml | Apache-2.0 | ✓ | Permissive |

### 10.2 Commercial Licenses Required

| Tool | Vendor | License Type | Seats Needed |
|------|--------|--------------|--------------|
| Vivado Design Suite | AMD | Node-locked or floating | 3 |
| Questa/ModelSim | Siemens | Floating | 2 |
| JasperGold (optional) | Cadence | Floating | 1 |

### 10.3 Software Bill of Materials (SBOM)

```yaml
sbom_requirements:
  format: "SPDX 2.3 or CycloneDX 1.5"
  
  generation:
    tool: "syft or trivy"
    frequency: "Every CI build"
    storage: "Artifact repository with build"
    
  contents:
    - "All direct dependencies with versions"
    - "Transitive dependencies"
    - "License information"
    - "Package checksums (SHA-256)"
    - "Supplier information"
    
  automation:
    license_scanning:
      tool: "FOSSA, Snyk, or scancode-toolkit"
      policy: "Block builds with GPL in linked code, warn on LGPL"
      exceptions: "Documented and approved by legal"
      
    vulnerability_scanning:
      tool: "Grype, Trivy, or Snyk"
      policy: "Block on Critical/High CVEs in production deps"
      sla:
        critical: "Patch within 24 hours"
        high: "Patch within 7 days"
        medium: "Patch within 30 days"
        
  review:
    cadence: "Quarterly full review"
    owner: "DevOps Lead"
    approval: "Security Engineer + Legal (for new licenses)"
```

### 10.4 Export Compliance

```yaml
export_compliance:
  classification:
    pending_review: true
    potential_categories:
      - "EAR Category 3 (Electronics)"
      - "EAR Category 5 (Information Security)"
      - "Potential quantum computing controls"
      
  requirements:
    - "Consult legal/compliance before international sharing"
    - "Document all technology transfers"
    - "Screen recipients against denied parties lists"
    - "Maintain export records for 5 years"
    
  training:
    required_for: ["All team members", "External collaborators"]
    frequency: "Annual refresher"
    
  countries_of_concern:
    - "Review any collaboration with entities in restricted countries"
    - "Additional approval required for China, Russia, Iran, North Korea"
```

### 10.5 IP Protection

```yaml
ip_protection:
  proprietary_components:
    - "RL reward function design"
    - "CKL-compliant cooling algorithms"
    - "Quantized policy network architecture"
    - "Syndrome detection optimizations"
    - "Continuous learning mechanisms"
    
  protection_measures:
    - "Code repository access control (role-based)"
    - "NDA for all external collaborators"
    - "Bitstream encryption enabled (AES-256)"
    - "Watermarking of documentation"
    - "Access logging and monitoring"
    
  patent_considerations:
    - "Review novel algorithms with IP counsel"
    - "Document invention disclosures within 30 days"
    - "Prior art search before publication"
    
  open_source_contribution:
    policy: "Contribution requires legal approval"
    allowed:
      - "Bug fixes to upstream projects"
      - "Generic utilities (not core algorithms)"
    prohibited:
      - "Core RL algorithms"
      - "CKL-specific implementations"
      - "Performance optimizations"
```

### 10.6 Data Governance

| Data Type | Classification | Retention | Access |
|-----------|---------------|-----------|--------|
| Source Code | Confidential | Indefinite | Dev team only |
| Bitstreams | Confidential | 5 years per version | Ops + Dev |
| Telemetry (raw) | Internal | 1 year | Ops + Research |
| Telemetry (aggregated) | Internal | 5 years | All team |
| Experiment Results | Confidential | 10 years | Research + Legal |
| Training Data (RL) | Internal | 3 years | ML team |
| Documentation | Internal/Public | Indefinite | Varies |

---

## 11. Support & Maintenance

### 11.1 Support Tiers

| Tier | Response Time | Resolution Target | Coverage |
|------|---------------|-------------------|----------|
| **Critical** (System down) | 1 hour | 4 hours | 24/7 |
| **High** (Major degradation) | 4 hours | 24 hours | Business hours |
| **Medium** (Minor issue) | 1 business day | 1 week | Business hours |
| **Low** (Enhancement) | 1 week | Next release | Business hours |

### 11.2 Maintenance Schedule

```yaml
maintenance:
  software_updates:
    security_patches: "Within 1 week of disclosure"
    bug_fixes: "Monthly release cycle"
    feature_releases: "Quarterly"
    
  firmware_updates:
    critical_fixes: "As needed with validation"
    regular_updates: "Quarterly aligned with software"
    
  calibration:
    recommended_interval: "Weekly or after hardware changes"
    automated_checks: "Daily"
```

### 11.3 End-of-Life Policy

- **Minimum support period:** 3 years from release
- **End-of-life notice:** 12 months in advance
- **Migration assistance:** Provided for 6 months after EOL

---

## 12. Budget & Resource Allocation

### 12.1 Cost Breakdown (Estimated)

| Category | Year 1 | Year 2 | Total | Notes |
|----------|--------|--------|-------|-------|
| **Personnel (13 FTE)** | $1,950K | $1,950K | $3,900K | Avg $150K/FTE fully loaded |
| **Hardware (FPGA boards)** | $200K | $75K | $275K | ZCU216 ~$30K each, 5 units + spares |
| **EDA Tool Licenses** | $250K | $250K | $500K | Vivado, Questa, cloud licenses |
| **Cloud Compute (Training)** | $75K | $75K | $150K | GPU instances for RL training |
| **Lab Access & Consumables** | $150K | $150K | $300K | Cryostat time, cables, components |
| **Training & Travel** | $50K | $50K | $100K | Conferences, vendor training, site visits |
| **Security (HSM, audit)** | $30K | $20K | $50K | HSM procurement, security audit |
| **Contingency (15%)** | $410K | $385K | $795K | Risk buffer |
| **Total** | **$3,115K** | **$2,955K** | **$6,070K** | |

**Notes:**
- Personnel costs assume US-based team; adjust for geographic location
- Hardware costs based on 2024 pricing; subject to supply chain fluctuations
- Does not include potential ASIC NRE (~$1-5M if pursued post-FPGA validation)

### 12.2 Resource Allocation by Phase

```
Phase 1 (Foundation):     15% budget, 20% personnel
Phase 2 (Core RTL):       20% budget, 30% personnel  
Phase 3 (RL Engineering): 20% budget, 25% personnel
Phase 4 (Integration):    15% budget, 25% personnel
Phase 5 (Validation):     20% budget, 25% personnel (lab costs)
Phase 6 (Production):     10% budget, 15% personnel
```

### 12.3 Procurement Timeline

| Item | Lead Time | Order By | Required By |
|------|-----------|----------|-------------|
| FPGA Development Boards | 4-8 weeks | Month 1 | Month 2 |
| EDA Licenses | 2-4 weeks | Month 1 | Month 1 |
| Cloud Compute Setup | 1-2 weeks | Month 1 | Month 1 |
| Production FPGA Boards | 8-12 weeks | Month 10 | Month 13 |

---

## 13. Hardware Platform Selection

### 13.1 Target FPGA Platforms

#### 13.1.1 Primary Development Platform

| Parameter | Specification | Rationale |
|-----------|---------------|-----------|
| **Board** | AMD/Xilinx ZCU216 | Integrated RF-ADC/DAC, Zynq Ultrascale+ RFSoC |
| **FPGA Device** | XCZU49DR | 930K logic cells, 4,272 DSP slices |
| **RF-ADC** | 8 channels, 14-bit, 2.5 GSPS | Direct RF sampling, no external ADC needed |
| **RF-DAC** | 8 channels, 14-bit, 10 GSPS | High-speed pulse generation |
| **Memory** | 4GB DDR4 (PS), 512MB DDR4 (PL) | Sufficient for experience replay buffer |
| **Interfaces** | PCIe Gen3 x8, 10GbE, SFP+ | High-bandwidth host communication |

#### 13.1.2 Alternative Platforms

| Platform | Use Case | Trade-offs |
|----------|----------|------------|
| **ZCU111** | Lower-cost development | Fewer RF channels, older RFSoC |
| **VCU118** | Pure FPGA (no ARM) | Requires external ADC/DAC, higher latency |
| **Intel Agilex** | Intel ecosystem | Different toolchain, less RFSoC integration |
| **Custom Board** | Production deployment | Higher NRE, optimized form factor |

#### 13.1.3 FPGA Resource Budget

```yaml
fpga_resource_budget:
  target_device: "XCZU49DR"
  
  allocation:
    dsp_blocks:
      total_available: 4272
      rl_inference: 800        # Policy network MAC operations
      ddc_dsp: 512            # Digital down-conversion
      fir_filters: 256        # FIR filter bank
      syndrome_calc: 128      # Syndrome extraction
      margin: 2576            # 60% margin for growth
      
    block_ram_kb:
      total_available: 38000
      experience_buffer: 8192  # Replay buffer (on-chip portion)
      policy_weights: 2048     # Quantized NN weights
      lookup_tables: 1024      # Precomputed values
      fifos_buffers: 4096      # Interface FIFOs
      margin: 22640            # 60% margin
      
    logic_cells_k:
      total_available: 930
      rl_engine: 150
      dsp_frontend: 100
      syndrome_detector: 80
      pulse_sequencer: 60
      interfaces: 50
      control_misc: 40
      margin: 450              # 48% margin
```

### 13.2 Analog Frontend Specification

#### 13.2.1 ADC Requirements

| Parameter | Requirement | Notes |
|-----------|-------------|-------|
| **Sample Rate** | ≥2 GSPS | Nyquist for GHz-range qubit frequencies |
| **Resolution** | ≥12 bits | ENOB ≥10 bits at operating frequency |
| **Input Bandwidth** | DC to 6 GHz | Direct RF sampling preferred |
| **Channels** | ≥4 (≥8 preferred) | One per readout resonator |
| **Synchronization** | Multi-chip sync, <1ps jitter | Phase-coherent multi-channel |
| **Interface** | JESD204B/C | High-speed serial to FPGA |

#### 13.2.2 DAC Requirements

| Parameter | Requirement | Notes |
|-----------|-------------|-------|
| **Sample Rate** | ≥5 GSPS | Nyquist for direct synthesis |
| **Resolution** | ≥14 bits | Low spurious for qubit control |
| **Output Bandwidth** | DC to 6 GHz | Direct RF synthesis |
| **Channels** | ≥4 (≥8 preferred) | Qubit drive + flux control |
| **Latency** | <10ns analog path | Minimize total loop delay |

#### 13.2.3 Recommended Components (if external ADC/DAC needed)

| Component | Part Number | Vendor | Notes |
|-----------|-------------|--------|-------|
| ADC | ADC12DJ5200RF | Texas Instruments | 12-bit, 5.2 GSPS, dual-channel |
| DAC | DAC38RF89 | Texas Instruments | 14-bit, 9 GSPS, dual-channel |
| Clock | LMX2594 | Texas Instruments | Ultra-low jitter PLL |
| LO | HMC833 | Analog Devices | Wideband synthesizer |

### 13.3 Cryogenic Compatibility

#### 13.3.1 Operating Environment

| Zone | Temperature | Components |
|------|-------------|------------|
| **Room Temperature** | 300K | FPGA, ADC/DAC, host PC |
| **Cryogenic Interface** | 4K - 300K | Attenuators, filters, cables |
| **Base Temperature** | 10-20 mK | Qubits, resonators |

#### 13.3.2 Signal Path Requirements

```yaml
signal_path:
  input_path:  # From qubit to FPGA
    - stage: "Sample holder"
      temp: "20 mK"
      component: "Readout resonator"
    - stage: "4K stage"
      temp: "4 K"
      component: "HEMT amplifier (LNF-LNC4_8C)"
      gain: "40 dB"
      noise_temp: "2 K"
    - stage: "Room temp"
      temp: "300 K"
      component: "RT amplifier + IQ mixer or direct ADC"
      
  output_path:  # From FPGA to qubit
    - stage: "Room temp"
      temp: "300 K"
      component: "DAC + upconversion (if needed)"
    - stage: "4K stage"
      temp: "4 K"
      component: "Attenuator (-20 dB)"
    - stage: "Still"
      temp: "700 mK"
      component: "Attenuator (-10 dB)"
    - stage: "Mixing chamber"
      temp: "20 mK"
      component: "Attenuator (-20 dB), IR filter"
      
  cables:
    type: "Semi-rigid coax (room temp), NbTi (cryo)"
    connectors: "SMA (room temp), GPO (cryo bulkhead)"
    
  total_attenuation_cold: "50-60 dB"  # Thermal photon suppression
```

#### 13.3.3 Latency Budget

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        Total Latency Budget: <100ns                          │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ADC Sampling          →  5 ns   (pipeline delay)                          │
│  DDC Processing        → 10 ns   (4 clock cycles @ 400 MHz)                │
│  Syndrome Detection    → 10 ns   (threshold + logic)                       │
│  RL Inference          → 25 ns   (policy network forward pass)             │
│  Pulse Lookup          →  5 ns   (LUT access)                              │
│  DAC Output            →  5 ns   (pipeline delay)                          │
│  Cable Propagation     → 30 ns   (~6m coax round trip)                     │
│  ─────────────────────────────────────────────────────────────             │
│  Total                 → 90 ns   (10ns margin)                             │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 13.4 Power and Cooling

| Component | Typical Power | Cooling Method |
|-----------|---------------|----------------|
| FPGA (ZCU216) | 80-120 W | Forced air, heatsink |
| External ADC/DAC | 10-20 W each | Heatsink |
| Host PC | 300-500 W | Standard air/liquid |
| Cryostat | 10-15 kW | Water-cooled compressor |

**Note:** FPGA power dissipation must be carefully managed to avoid thermal noise coupling to cryostat.

---

## 14. Security Requirements

### 14.1 Threat Model

```yaml
threat_model:
  assets:
    - "RL policy weights (proprietary algorithms)"
    - "Experimental configuration data"
    - "Telemetry/measurement data"
    - "FPGA bitstream"
    - "Calibration parameters"
    
  threat_actors:
    - "External attackers (network-based)"
    - "Malicious insiders"
    - "Compromised supply chain"
    
  attack_vectors:
    - "Network intrusion via host PC"
    - "Physical access to lab equipment"
    - "Malicious firmware/bitstream"
    - "Side-channel attacks on FPGA"
    - "Supply chain compromise (counterfeit components)"
```

### 14.2 Security Controls

#### 14.2.1 Bitstream Protection

| Control | Implementation | Priority |
|---------|----------------|----------|
| **Bitstream Encryption** | AES-256-GCM, device-specific key | Critical |
| **Authentication** | RSA-4096 or ECDSA signature | Critical |
| **Secure Boot** | eFUSE-based root of trust | High |
| **Anti-Tamper** | Zeroization on tamper detect | Medium |
| **Readback Disable** | Prevent bitstream extraction | High |

#### 14.2.2 Host Security

```yaml
host_security:
  os_hardening:
    - "Minimal Linux installation (no GUI on production)"
    - "SELinux/AppArmor enforcing mode"
    - "Automatic security updates"
    - "Disabled unnecessary services"
    
  network:
    - "Isolated VLAN for quantum control"
    - "Firewall: deny all, allow specific"
    - "No direct internet access"
    - "VPN for remote access"
    
  authentication:
    - "Multi-factor authentication for all users"
    - "SSH key-based only (no passwords)"
    - "Privilege separation (no shared root)"
    
  audit:
    - "All commands logged (auditd)"
    - "Centralized log collection (rsyslog → SIEM)"
    - "Integrity monitoring (AIDE/Tripwire)"
```

#### 14.2.3 Data Protection

| Data Type | At Rest | In Transit | Access Control |
|-----------|---------|------------|----------------|
| Policy Weights | AES-256 | TLS 1.3 | Role-based |
| Telemetry | Optional encryption | TLS 1.3 | Read: operators, Write: system |
| Configurations | Signed + encrypted | TLS 1.3 | Write: admins only |
| Calibration | Integrity-protected | TLS 1.3 | Write: calibration role |

### 14.3 Key Management

```yaml
key_management:
  hierarchy:
    root_key:
      storage: "HSM (Hardware Security Module)"
      rotation: "Never (device lifetime)"
      backup: "Secure escrow with M-of-N recovery"
      
    bitstream_key:
      storage: "eFUSE (FPGA) + HSM backup"
      rotation: "Per device, never after provisioning"
      
    data_encryption_key:
      storage: "HSM or TPM"
      rotation: "Annually or on compromise"
      
    session_keys:
      derivation: "HKDF from master secret"
      rotation: "Per session"
      
  provisioning:
    - "Keys generated in HSM, never exported"
    - "Secure provisioning environment (air-gapped)"
    - "Chain of custody documented"
```

### 14.4 Incident Response

| Phase | Actions | Owner |
|-------|---------|-------|
| **Detection** | Automated alerts, anomaly detection | Security/Ops |
| **Containment** | Isolate affected systems, preserve evidence | Security |
| **Eradication** | Remove threat, patch vulnerabilities | Security + Dev |
| **Recovery** | Restore from known-good state, verify integrity | Ops |
| **Lessons Learned** | Post-incident review, update procedures | All |

---

## 15. Training & Knowledge Management

### 15.1 Onboarding Program

#### 15.1.1 New Team Member Onboarding (2 weeks)

| Week | Topics | Deliverables |
|------|--------|--------------|
| **Week 1** | Project overview, TSD/PRD review, dev environment setup | Environment running, first build |
| **Week 2** | Module deep-dive (assigned area), code walkthrough, first task | First commit merged |

#### 15.1.2 Role-Specific Training

| Role | Required Training | Duration |
|------|-------------------|----------|
| RTL Engineer | SystemVerilog refresher, UVM basics, project coding standards | 1 week |
| ML Engineer | RL fundamentals, hls4ml, quantization techniques | 1 week |
| QA Engineer | cocotb, coverage analysis, CI/CD pipeline | 3 days |
| All | Quantum computing basics, CKL theory overview | 2 days |

### 15.2 Cross-Training Matrix

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           Cross-Training Matrix                              │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│              │ RTL │ HLS │ RL  │ Host│ QA  │ Ops │                          │
│  ────────────┼─────┼─────┼─────┼─────┼─────┼─────┤                          │
│  RTL Eng 1   │ ██  │ ░░  │     │ ░░  │ ░░  │     │  ██ = Primary            │
│  RTL Eng 2   │ ██  │ ░░  │     │     │ ░░  │     │  ░░ = Cross-trained      │
│  HLS Eng     │ ░░  │ ██  │ ░░  │     │     │     │                          │
│  ML Eng 1    │     │ ░░  │ ██  │ ░░  │     │     │                          │
│  ML Eng 2    │     │ ░░  │ ██  │     │     │     │                          │
│  Host SW     │     │     │ ░░  │ ██  │     │ ░░  │                          │
│  QA Lead     │ ░░  │     │     │ ░░  │ ██  │ ░░  │                          │
│  Test Eng    │ ░░  │     │     │     │ ██  │     │                          │
│                                                                             │
│  Goal: Every critical area has ≥2 people with knowledge                     │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 15.3 Knowledge Base Structure

```yaml
knowledge_base:
  platform: "Confluence or GitBook (linked to repo)"
  
  structure:
    getting_started:
      - "Development environment setup"
      - "First build guide"
      - "Running tests locally"
      
    architecture:
      - "System overview"
      - "Module interaction diagrams"
      - "Data flow documentation"
      
    runbooks:
      - "Deployment procedures"
      - "Troubleshooting guides"
      - "Common error resolutions"
      
    decision_log:
      - "Architecture Decision Records (ADRs)"
      - "Trade-off analyses"
      - "Meeting notes (key decisions)"
      
    references:
      - "API documentation (auto-generated)"
      - "Register maps"
      - "Configuration schema"
      
  maintenance:
    review_cadence: "Monthly"
    stale_threshold: "90 days without update triggers review"
    ownership: "Each section has designated owner"
```

### 15.4 Knowledge Transfer Protocol

| Trigger | Process | Timeline |
|---------|---------|----------|
| **Planned Departure** | Document handoff, 1:1 knowledge transfer, shadow period | 4 weeks |
| **Unplanned Departure** | Emergency knowledge capture, assign backup, review docs | Immediate |
| **Role Change** | Cross-training, documentation update, gradual handoff | 2 weeks |
| **New Technology** | Lunch-and-learn, documentation, hands-on workshop | 1 week |

---

## 16. Change Management

### 16.1 Change Request Process

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         Change Request Workflow                              │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐              │
│  │ Request  │───▶│ Triage   │───▶│ Impact   │───▶│ Approval │              │
│  │ Submitted│    │          │    │ Analysis │    │          │              │
│  └──────────┘    └──────────┘    └──────────┘    └────┬─────┘              │
│                                                       │                     │
│                       ┌───────────────────────────────┼───────────┐        │
│                       │                               │           │        │
│                       ▼                               ▼           ▼        │
│                  ┌──────────┐                   ┌──────────┐ ┌──────────┐  │
│                  │ Rejected │                   │ Approved │ │ Deferred │  │
│                  │          │                   │          │ │          │  │
│                  └──────────┘                   └────┬─────┘ └──────────┘  │
│                                                      │                     │
│                                                      ▼                     │
│                                                ┌──────────┐                │
│                                                │ Implement│                │
│                                                │ & Verify │                │
│                                                └──────────┘                │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 16.2 Change Categories

| Category | Examples | Approval Authority | Lead Time |
|----------|----------|-------------------|-----------|
| **Emergency** | Critical bug, security vulnerability | Tech Lead (verbal OK) | Immediate |
| **Standard** | Bug fixes, minor enhancements | Team Lead | 1 sprint |
| **Significant** | New features, interface changes | Tech Lead + PM | 2 sprints |
| **Major** | Architecture changes, scope changes | Steering Committee | 1 month |

### 16.3 Impact Assessment Template

```yaml
change_impact_assessment:
  change_id: "CR-XXXX"
  title: ""
  requester: ""
  date: ""
  
  description:
    current_state: ""
    proposed_change: ""
    rationale: ""
    
  impact_analysis:
    schedule:
      delay_risk: "None / Low / Medium / High"
      estimated_effort: "X person-days"
      
    technical:
      modules_affected: []
      interfaces_affected: []
      test_impact: "New tests required / Existing tests affected"
      
    resource:
      additional_skills_needed: []
      hardware_required: []
      
    risk:
      new_risks_introduced: []
      risks_mitigated: []
      
  alternatives_considered:
    - option: ""
      pros: []
      cons: []
      
  recommendation: "Approve / Reject / Defer"
  approvers: []
```

### 16.4 Configuration Control

```yaml
configuration_control:
  baselines:
    - name: "Architecture Baseline"
      established: "End of Phase 1"
      contents: ["TSD v1.0", "Interface definitions", "Resource budgets"]
      change_authority: "Steering Committee"
      
    - name: "Design Baseline"
      established: "End of Phase 2"
      contents: ["RTL source", "Testbenches", "Synthesis constraints"]
      change_authority: "Tech Lead"
      
    - name: "Product Baseline"
      established: "End of Phase 6"
      contents: ["All deliverables", "Documentation", "Test results"]
      change_authority: "Steering Committee"
      
  version_control:
    tool: "Git"
    branching: "GitFlow"
    tagging: "Semantic versioning (vX.Y.Z)"
    
  audit_trail:
    all_changes_tracked: true
    commit_signing: "GPG required for releases"
    merge_requires_approval: true
```

---

## 17. Module-Specific Milestones & Acceptance Criteria

### 17.1 Module 2 (Qcraft-AC / TDAQEC) – This Repository

- **Milestones (Module 2 Focused):**
  - **M2a – Core Cooling & Safety RTL Complete:**
    - `tdaqec_core`, `liouvillian_calibrator`, `ckl_monitor`, `cooling_rate_calculator`, `safety_interlock`, `gate_sync_controller`, and `telemetry_streamer` implemented and lint-clean.
    - Basic Verilator and cocotb tests pass for nominal and key fault-injection scenarios.
  - **M2b – Simulation & Mock-QPU Validation:**
    - End-to-end runs using `mock_qpu.py` and IBM Pulse bridge demonstrate leakage reduction vs a no-cooling baseline.
    - Telemetry packets decode correctly into host-side metrics (defect rates, CKL flags, health trends).
  - **M2c – FPGA Bring-Up & Lab Demo:**
    - Bitstream runs on at least one target FPGA platform with stable clocks/resets, basic thermal/power within budget.
    - Lab data shows improvement in logical error proxies consistent with TSD assumptions.

- **Acceptance Criteria (Module 2):**
  - All Module 2-related features (FR-001 to FR-007) implemented and covered by regression tests.
  - No cooling is applied during `gate_active` or `measurement_active` windows in simulation and on-hardware traces.
  - CKL/Lyapunov monitor detects violations and transitions to a defined safe state under injected failure modes.
  - AXI4-Lite configuration and AXI-Stream telemetry paths are exercised by example host scripts with no protocol violations.

### 17.2 Module 1 (Digital QEC) – External/Companion Repositories

- **Milestones (Module 1 Focused):**
  - **M1a – Syndrome & Decoder Pipeline Prototype:**
    - Reference surface-code (e.g., d=3,5) pipeline from ADC → syndrome → decoder → correction implemented for at least one platform.
  - **M1b – Performance & Latency Validation:**
    - Meets TSD latency target for small codes (e.g., <2 µs end-to-end for ADC→syndrome→correction in reference setups).
  - **M1c – Integration with Module 2:**
    - Demonstrates coordinated operation with TDAQEC cooling via defined gate/measurement/decoder-busy signals and correction hooks.

### 17.3 Firmware Bug Fix Status (v1.3.0)

#### Module 2 (TDAQEC) Bug Fixes
| Bug | Severity | File | Status |
|-----|----------|------|--------|
| Double-driven heartbeat/uptime counters | CRITICAL | config_regs.sv | FIXED |
| Weight range address collision (addr >= 16 caught cloud regs) | CRITICAL | config_regs.sv | FIXED |
| Telemetry streamer not instantiated | HIGH | tdaqec_top.sv | FIXED |
| state_encoder v_delta always zero | HIGH | state_encoder.sv | FIXED |
| Waveform generator phase offset accumulation | HIGH | waveform_generator.sv | FIXED |
| Telemetry read FSM off-by-one | HIGH | telemetry_streamer.sv | FIXED |
| JESD204B DAC FIFO blocking assignment | HIGH | jesd204b_wrapper.sv | FIXED |
| CKL monitor mean includes uninitialized entries | MEDIUM | ckl_monitor.sv | FIXED |
| DMA counter wrap on zero count | MEDIUM | axi_stream_dma_readout.sv | FIXED |

#### Module 1 (QEC Decoder) Bug Fixes
| Bug | Severity | File | Status |
|-----|----------|------|--------|
| All always_ff blocks use blocking assignments (=) | CRITICAL | ml_decoder.sv | FIXED (12 blocks converted to <=) |
| gate_sync connected to gated outputs | CRITICAL | qcraft_fpga_top.sv | FIXED |
| Signals used before declaration | MEDIUM | m1_ctrl_telemetry.sv | FIXED |
| Implicit net declaration | MEDIUM | module1_top.sv | FIXED |

#### Cloud Connectivity Features Implemented
| Feature | Module | Status |
|---------|--------|--------|
| Telemetry AXI-Stream (FR-007) | M2 | DONE — propagated through full hierarchy |
| Runtime module enable/disable (FR-008) | M1+M2 | DONE — M1 gating + M2 config_regs |
| M1 cloud registers (fw_version, heartbeat, uptime, capability_flags) | M1 | DONE |
| M2 cloud registers (ADDR 200-215) | M2 | DONE |
| tdaqec_axi_top full port wiring | M2 | DONE |

#### Test Results
- Verilator lint: 38/38 PASS
- cocotb tests: 22/22 PASS (7 config_cloud + 6 telemetry + 6 M1_cloud + 3 cic_droop)

- **Acceptance Criteria (Module 1 & Integration):**
  - Features FR-008, FR-009, and FR-010 implemented across Qcraft-FPGA and Desktop repositories (dual-module operation, QICK/Qubec integration, MLOps pipeline).
  - End-to-end demos show ≥10× logical error rate improvement vs a no-QEC baseline on reference workloads.
  - Qcraft-FPGA exposes a stable configuration and control interface for Module 1 that is consumable by QCraft-Desktop and at least one third-party control stack.

---

## Appendix A: Glossary (PRD-Specific Terms)

| Term | Definition |
|------|------------|
| **FTE** | Full-Time Equivalent (personnel measure) |
| **HIL** | Hardware-in-the-Loop testing |
| **P&R** | Place and Route (FPGA implementation step) |
| **MTBF** | Mean Time Between Failures |
| **OTA** | Over-the-Air (updates) |
| **UVM** | Universal Verification Methodology |
| **HLS** | High-Level Synthesis |
| **EDA** | Electronic Design Automation |
| **RACI** | Responsible, Accountable, Consulted, Informed (decision matrix) |
| **SBOM** | Software Bill of Materials |
| **HSM** | Hardware Security Module |
| **NRE** | Non-Recurring Engineering (one-time development costs) |
| **RFSoC** | Radio Frequency System-on-Chip |
| **HEMT** | High Electron Mobility Transistor (cryogenic amplifier) |
| **JESD204B/C** | High-speed serial interface standard for ADC/DAC |
| **eFUSE** | Electrically programmable fuse (for secure key storage) |
| **CVE** | Common Vulnerabilities and Exposures |
| **ADR** | Architecture Decision Record |
| **Go/No-Go** | Decision point to proceed or halt project phase |

---

## Appendix B: Acronyms

| Acronym | Expansion |
|---------|-----------|
| PRD | Product Requirements Document |
| TSD | Technical Specification Document |
| RTL | Register Transfer Level |
| CI/CD | Continuous Integration / Continuous Deployment |
| SV | SystemVerilog |
| SVA | SystemVerilog Assertions |
| DMA | Direct Memory Access |
| API | Application Programming Interface |
| SDK | Software Development Kit |

---

## Appendix C: Reference Documents

| Document | Location | Description |
|----------|----------|-------------|
| `tsd.md` | `docs/tsd.md` | Technical Specification Document |
| FPGA User Guide | Vendor website | Board-specific documentation |
| QuTiP Documentation | qutip.org | Quantum simulation library |
| stable-baselines3 Docs | stable-baselines3.readthedocs.io | RL library documentation |

---

## 17. Cloud Integration Requirements

### 17.1 Architecture: TDQPU — Consolidated QPU Simulator on C6i VM

**TDQPU** is the name for the **combined deployment** on a single C6i VM (AWS or on-prem) that includes:

1. **DigitalTwinQPU** — QPU simulator (gate-level execution, noise model, job queue)
2. **FPGA Module 1** — QEC syndrome decoder RTL (Verilator-emulated)
3. **FPGA Module 2** — TDAQEC cooling controller RTL (Verilator-emulated)
4. **qcraft-fpga-bridge** — REST API bridge (Verilator subprocess manager + FastAPI on port 8444)

This stack emulates a **complete QPU system** including:
- **QPU controller** (pulse/schedule execution via DigitalTwinQPU)
- **QEC controller** (Module 1 decoder + Module 2 cooling via Verilator RTL)
- **Cryo controller** (temperature → T1/T2 multipliers within DigitalTwinQPU)

**Onboarding**: TDQPU is onboarded like any other QPU provider. It registers as `providerName='TDQPU'` with `onboardingType='QPU'` in Qcraft Cloud's `DeviceProfileConfig`. No separate FPGA controller onboarding — the FPGA modules are internal to the TDQPU deployment.

**Provider Dispatch** (`ExecutionSimulator._run_backend_job`):
- TDQPU is accessed via `provider == 'digital_twin'` (the standard QPU provider dispatch)
- The DigitalTwinQPU instance on the C6i VM internally uses Verilator-emulated Module 1/2 RTL for QEC sessions
- `FpgaBridgeClient` is used internally by DigitalTwinQPU for cooling policy push (`/cooling/{session_id}/round/{n}`)
- No separate `fpga` or `fpga_controller` dispatch — these raise `NotImplementedError` with guidance to use `digital_twin`

**Two qcraft-fpga-bridge packages** (distinct roles):

| Package | Location | Role | Backend |
|---------|----------|------|---------|
| `qcraft-fpga-bridge` (TDAQEC) | `/home/shoperbox/Downloads/TDAQEC/qcraft_fpga_bridge/` | **RTL co-simulation** — wraps Verilator subprocess for Module 1/2 RTL | Runs within TDQPU VM |
| `qcraft-fpga-bridge` (Qcraft-cloud) | `/home/shoperbox/Downloads/Qcraft-cloud/qcraft-fpga-bridge/` | **On-prem agent** — connects physical FPGA to Qcraft Cloud (future real HW) | Runs on FPGA host |

### 17.2 C6i VM Deployment

The C6i VM runs the following services on a single host:

| Service | Port | Description |
|---------|------|-------------|
| DigitalTwinQPU | 8000 | QPU simulator API, QEC session API, job execution |
| qcraft-fpga-bridge (TDAQEC) | 8444 | Verilator subprocess manager for Module 1/2 RTL |
| Module 1 RTL (Verilator) | via bridge | QEC syndrome decoder RTL |
| Module 2 RTL (Verilator) | via bridge | TDAQEC cooling controller RTL |

The `docker-compose.yml` in TDAQEC root defines this deployment:
```yaml
services:
  digital-twin-qpu:
    build: /opt/digitalTwinQPU
    ports: ["8000:8000"]
    environment:
      - FPGA_BRIDGE_URL=http://localhost:8444
  fpga-bridge:
    build: /opt/TDAQEC
    dockerfile: Dockerfile.bridge
    ports: ["8444:8444"]
```

### 17.3 QEC Session Flow (TDQPU)

```
QCraft Cloud
│
│ digital_twin provider dispatch
▼
DigitalTwinQPU (port 8000)
│
│ POST /qec_session/v1/ → create session
│
│ ┌─── Loop per QEC round ───────────────────┐
│ │ GET /qec_session/v1/{id}/round/{n}/syndrome │
│ ▼                                          │
│ qcraft-fpga-bridge (port 8444)             │
│ ├── Module 2 computes cooling params       │
│ │   (returns syndrome_bits + cooling_params)│
│ │◄─ syndrome_bits ──────────────────────│
│ │   (Verilator subprocess)                │
│ │                                           │
│ │ POST /qec_session/v1/{id}/round/{n}/correction
│ │   (correction_bits from Module 1 decoder │
│ │    + cooling_params from Module 2)       │
│ │                                           │
│ │ POST /cooling/{id}/round/{n}             │
│ │   (defect_rate → Module 2 computes       │
│ │    next cooling_params)                  │
│ └── Module 1 (decoder)RTL ──────────────│
│     Module 2 (cooling)RTL ──────────────│
└┴──────────────────────────────────────────┘
│
│ POST /qec_session/v1/{id}/end → finalize
▼ Returns to DigitalTwinQPU → Qcraft Cloud callback
```

**Per-Round Flow** (detailed):
1. `GET /qec_session/v1/{session_id}/round/{n}/syndrome` → synthetic syndrome bits from Module 1 + cooling params from Module 2
2. `POST /qec_session/v1/{session_id}/round/{n}/correction` → submit correction bits + cooling params update
3. `POST /cooling/{session_id}/round/{n}` → per-round cooling update (defect_rate → Module 2 produces next cooling params)
QCraft Cloud
    │
    │ digital_twin provider dispatch
    ▼
DigitalTwinQPU (port 8000)
    │
    │ /qec_session/v1/{id}/round/{n}/syndrome
    ▼
qcraft-fpga-bridge (port 8444) ──Verilator subprocess──
    │                                              │
    │                                              ▼
    │                           ┌─────────────────────┐
    │                           │ Module 1 (decoder)  │
    │                           │ Module 2 (cooling)  │
    │                           │ RTL (Verilator)     │
    │                           └─────────────────────┘
    │
    │ /qec_session/v1/{id}/round/{n}/correction
    ▼
Returns to DigitalTwinQPU → Qcraft Cloud callback
```

### 17.4 Connectivity Tiers

| Tier | Transport | Latency | Use Case |
|------|-----------|---------|----------|
| T2 (default) | HTTPS REST + callback | 50ms-5s | Standard cloud deployment |
| T3 (optional) | gRPC bidirectional | 1-50ms | Low-latency HIL testing |
| T4 (local) | Direct AXI-Lite (future) | <1μs | Real FPGA hardware (not Verilator) |

### 17.5 Runtime Configurability Requirements

The following parameters are configurable at runtime via DigitalTwinQPU's controller API:

| Parameter | Mechanism | Runtime Changeable |
|-----------|-----------|-------------------|
| Module enable (M1/M2) | `POST /controller/{backend_id}/commands` | Yes |
| Code distance (d) | `POST /qec_session` at session creation | Per session |
| Decoder mode | `POST /policy/push/m1` | Yes |
| Cooling policy | `POST /policy/push/m2` | Yes |
| Safety thresholds | `POST /controller/{backend_id}/commands` | Yes |
| Cryo temperature | `POST /controller_api/{backend_id}/cryo` | Yes |

### 17.6 Backward Compatibility

- **Desktop deployment** (Section 3): Remains fully supported — no changes required
- **Existing `Module*FpgaClient` classes**: Used by the bridge internally for Verilator subprocess management
- **Existing QICK integration**: Not affected — QICK targets real FPGA hardware separately
- **DigitalTwinQPU API**: Fully backward compatible — existing endpoints unchanged

### 17.7 Out of Scope (for this PRD)

- QICK Python API changes (handled by QICK team)
- Real cryogenic controller integration (Phase 5+)
- Multi-FPGA synchronization
- FPGA bitstream encryption/hardware attestation (security hardening)
- Physical FPGA deployment (separate from C6i VM Verilator emulation)

---

*End of Product Requirements Document*

**Document Control:**
- **Version:** 1.2.0
- **Status:** Draft
- **Author:** TDAqEC Product Team
- **Approved By:** [Pending]
- **Next Review:** Q2 2026

---

## Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0.0 | 2024-12-04 | TDAqEC Team | Initial PRD |
| 1.1.0 | 2024-12-04 | TDAqEC Team | Added: Hardware Platform Selection (§13), Security Requirements (§14), Training & Knowledge Management (§15), Change Management (§16). Enhanced: Team structure with RACI matrix, quantum physicist, DevOps roles. Expanded risk register (22 risks). Added critical path analysis, Go/No-Go criteria, SBOM requirements. |
| 1.2.0 | 2026-04-10 | Architecture Team | Added §17 Cloud Integration Requirements. FPGA modules (M1/M2) are internal to TDQPU deployment on C6i VM, NOT a separate provider. `providerName='TDQPU'` for the combined QPU simulator. Connectivity tiers (T2/T3/T4). Runtime configurability matrix. Backward compatibility notes. |
| 1.2.1 | 2026-04-14 | Architecture Team | Removed `providerName='fpga_controller'`. FPGA modules are internal components of TDQPU (DigitalTwinQPU + Module 1 RTL + Module 2 RTL + qcraft-fpga-bridge on C6i VM). Use `providerName='TDQPU'` for the combined deployment. |
