# TDAqEC Firmware Analysis

## Weak Areas & Improvement Opportunities

### 1. RL Policy Network (CRITICAL)

**Current State:**
- Fixed 2-input, 4-hidden, 4-output MLP
- Only 2 features: V(t) and defect_count
- 4 actions (2-bit) expanded to 16-level action space

**Weaknesses:**
- Too simple for complex error dynamics
- No recurrent/temporal memory (beyond state_encoder history)
- Feature engineering is minimal (only 2 raw features)

**Improvements:**
```
[ ] Expand to 8-16 hidden neurons
[ ] Add more input features:
    - v_delta (rate of change)
    - v_mean (smoothed V)
    - per-stabilizer defect mask
    - CKL violation flags
[ ] Support 16+ actions natively
[ ] Add epsilon-greedy exploration mode for training
[ ] Implement batch normalization layers
```

### 2. CKL Compliance Monitoring (HIGH)

**Current State:**
- Monitors V(t) rising, slow decay, saturation
- Smoothed dV/dt estimation
- History buffer for trend analysis

**Weaknesses:**
- No predictive capability (only reactive)
- Fixed thresholds may not adapt to varying conditions
- No Lyapunov certificate verification

**Improvements:**
```
[ ] Add V(t) prediction (linear extrapolation)
[ ] Implement adaptive thresholds based on recent history
[ ] Add formal Lyapunov decay rate verification
[ ] Compute moving average violation rate for telemetry
```

### 3. Reward Function (MEDIUM)

**Current State:**
- Simple: reward = V_old - V_new
- No shaping, no penalty terms

**Weaknesses:**
- Doesn't penalize CKL violations explicitly
- No bonus for maintaining low V(t)
- No discount for action magnitude

**Improvements:**
```
[ ] Add CKL violation penalty: -100 on violation
[ ] Add stability bonus: +10 when V(t) < threshold
[ ] Add action cost: -0.1 * action_magnitude
[ ] Implement configurable reward components via registers
```

### 4. Safety Interlock (MEDIUM)

**Current State:**
- Watchdog timer
- Power budget monitoring
- Slew rate limiting
- Force safe state on kill

**Weaknesses:**
- No graduated response (binary safe/unsafe)
- No logging of safety events
- Watchdog timeout is fixed

**Improvements:**
```
[ ] Add configurable watchdog timeout via register
[ ] Implement graduated response levels
[ ] Add safety event counter/log
[ ] Support multiple kill input sources with priority
```

### 5. Test Coverage (HIGH)

**Current State:**
- Basic tb_tdaqec_core testbench
- No formal verification
- No coverage metrics

**Weaknesses:**
- Untested: experience_buffer, telemetry_streamer, ddc_channel
- No corner case testing
- No randomized stimulus

**Improvements:**
```
[ ] Create tb_experience_buffer with fill/read tests
[ ] Create tb_telemetry_streamer with streaming tests  
[ ] Create tb_ddc_channel with frequency sweep tests
[ ] Add UVM-style constrained random testing
[ ] Add assertion-based checks in RTL
```

### 6. Missing TSD Features (MEDIUM-HIGH)

From gap analysis with tsd.md:

```
[ ] JESD204B/C ADC/DAC interfaces
[ ] Polyphase FIR filter (CIC alone has droop)
[ ] Multi-channel DDC bank (48 parallel channels)
[ ] Decoder integration (MWPM/Union-Find)
[ ] Continuous learning hooks (policy gradient)
[ ] Resource utilization monitoring
```

---

## Cloud/Hybrid Deployment Options

### Cannot Work (Real-time Control)
- IBM Pulse API has 10-100+ ms latency
- CKL requires sub-µs feedback
- Direct cloud deployment is impossible

### Could Work (Hybrid Approaches)

1. **Simulation Training Pipeline**
   - Train RL policy in Qiskit Aer / QuTiP
   - Export quantized weights
   - Load weights into FPGA registers
   
2. **Offline Calibration**
   - Run characterization on IBM hardware
   - Collect syndrome statistics
   - Use data to tune thresholds/weights

3. **Software Emulation**
   - Port core algorithms to Python
   - Run on IBM runtime with relaxed timing
   - Validate algorithms before FPGA deployment

4. **On-Premise FPGA**
   - Use FPGA co-located with QPU (not IBM cloud)
   - Qiskit Metal for chip design
   - Custom control stack with TDAqEC

---

## Priority Action Items

| Priority | Item | Effort |
|----------|------|--------|
| P0 | Testbenches for new modules | 1 day |
| P0 | Reward function enhancement | 2 hours |
| P1 | RL feature expansion | 4 hours |
| P1 | CKL predictive monitoring | 4 hours |
| P2 | Polyphase FIR filter | 1 day |
| P2 | DDC bank instantiation | 4 hours |
| P3 | UVM testbench framework | 2 days |

