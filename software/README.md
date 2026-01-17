# TDAqEC Software Package

Python software for TDAqEC validation, simulation, and IBM cloud integration.

## Components

### 1. `tdaqec_isa.py` - FPGA Instruction Set & Compiler
Defines the instruction set that maps to the FPGA `pulse_sequencer.sv`.

```python
from tdaqec_isa import TDAqECProgram

prog = TDAqECProgram()
prog.set_freq(0, 5.0e9)
prog.loop_start(100)
prog.stroboscopic_cycle(0, with_lro=True)
prog.loop_end()
prog.halt()

print(prog.to_assembly())
binary = prog.compile()
```

### 2. `mock_qpu.py` - Transmon Qubit Emulator
Software emulation of 3-level transmon with:
- T1/T2 decoherence
- Leakage to |2⟩
- LRO effectiveness
- CKL monitoring

```python
from mock_qpu import MockQPU, TDAqECExperiment

qpu = MockQPU()
exp = TDAqECExperiment(qpu)
results = exp.compare_with_without_lro(num_trials=100)
exp.plot_leakage_comparison()
```

### 3. `ibm_pulse_bridge.py` - IBM Quantum Integration
Bridge to IBM Pulse API for cloud experiments.

```python
from ibm_pulse_bridge import IBMPulseBridge, StroboscopicAdvantageDemo

bridge = IBMPulseBridge(backend_name="ibm_brisbane")
demo = StroboscopicAdvantageDemo(bridge)
results = demo.run_advantage_demo(qubit=0)
```

## What Can Be Demonstrated on IBM Cloud

| Feature | Cloud Viable? | Notes |
|---------|--------------|-------|
| Leakage accumulation | ✅ Yes | Observable in measurement statistics |
| Periodic LRO benefit | ✅ Yes | Open-loop, fixed schedule |
| Extended T2 | ✅ Yes | Statistical comparison |
| Real-time feedback | ❌ No | Cloud latency prevents |
| CKL compliance | ❌ No | Requires FPGA |
| RL policy execution | ❌ No | Requires FPGA |

## Validation Workflow

```
┌─────────────────────────────────────────────────────────────┐
│                    Development Flow                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  1. Mock QPU Simulation                                     │
│     └── Validate algorithms, tune parameters                │
│                                                             │
│  2. IBM Cloud Experiments                                   │
│     └── Collect real qubit data, calibrate pulses          │
│     └── Demonstrate partial advantages (open-loop)         │
│                                                             │
│  3. FPGA Deployment                                         │
│     └── Full closed-loop control                           │
│     └── Real-time CKL feedback                             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Quick Start

```bash
# Install dependencies
pip install numpy scipy matplotlib

# Optional: IBM Quantum
pip install qiskit qiskit-ibm-runtime

# Run mock QPU demo
python mock_qpu.py

# Run IBM bridge demo (simulated if no credentials)
python ibm_pulse_bridge.py
```

## Collecting RL Training Data

Even without real-time feedback, IBM can provide training data:

```python
bridge = IBMPulseBridge()
data = bridge.collect_rl_training_data(
    qubit=0,
    num_episodes=100,
    strobes_per_episode=50
)

# Data format: [(state, action, reward, next_state), ...]
# Use to pre-train RL policy before FPGA deployment
```

## Hardware Integration Path

1. **Now**: Validate with mock_qpu.py
2. **Soon**: Run on IBM cloud for partial validation
3. **Later**: Deploy on RFSoC/QICK with real cryogenic QPU

The FPGA firmware is designed to "plug in" with minimal changes when hardware access is available.
