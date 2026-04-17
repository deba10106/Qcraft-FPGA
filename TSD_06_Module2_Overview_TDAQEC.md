# TSD_06: Module 2 – Qcraft-AC (TDAQEC-Based)

## 10. Module 2 Overview – Qcraft-AC

### 10.1 Purpose & Scope

Module 2, **Qcraft-AC**, implements **Thermodynamic Dissipative Autonomous Quantum Error Correction (TDAQEC)** on FPGA hardware. It provides **continuous, syndrome-activated cooling** that operates:

- **Between** digital QEC cycles (handled by Module 1), and
- Optionally as a **primary QEC mechanism** for certain regimes.

**Core Function:** Module 2 creates and maintains the **logical space as a thermodynamic fixed point** through engineered dissipation. The code space (stabilizers, logical operators, distance) is defined by Qcraft-cloud/Qcraft-backend when a QEC session is created. Module 2 uses this code space definition to compute:

1. **Cooling parameters** (γ_phys, margin) that control the cooling rate
2. **Pulse control parameters** (size, shape, strength) that implement the unitary U_{j,k} mapping defect states back to the code space

**Goals:**
- Suppress errors continuously via engineered dissipation
- Exploit thermodynamic constraints and CKL conditions
- Handle **correlated noise** and drift more gracefully than pure digital QEC
- Reduce measurement overhead and classical latency costs
- Maintain the code space as an **attractive fixed point** of the cooling Liouvillian

### 10.2 Relationship to Module 1 and Qcraft-Backend

**Module 1:** Discrete **measure–decode–correct** loop
**Module 2:** Continuous-time **cooling** driven by effective Liouvillian
**Qcraft-Backend:** Creates the **code space** (surface code with specific distance d, stabilizer layout, logical operators) that Module 2 protects

**Information Flow:**
```
Qcraft-Backend (creates code space)
  │
  └─► Module 2 receives: code_family, code_distance, stabilizer_layout
  │
  └─► Module 1 receives: decoded corrections, syndrome measurements
  │
  └─► Module 2 uses code space to compute:
        - Cooling parameters (gamma_phys, margin)
        - Pulse parameters (amplitude, duration, shape, repetition)
```

**Coordination modes:**

1. **Interleaved (default):**
   - Module 1 active during measurement/gate windows
   - Module 2 active during idle/wait windows

2. **Hybrid:**
   - Module 2 always on at a baseline cooling rate
   - Module 1 periodically enforces hard resets when error budget exceeded

3. **Fallback:**
   - If digital QEC fails (e.g. decoder failure), Module 2 increases cooling rates temporarily

### 10.3 High-Level Architecture

```mermaid
flowchart TB
subgraph BACKEND["Qcraft-Backend / Cloud"]
CODE_SPACE[Code Space<br/>Definition]
STABILIZER_MAP[Stabilizer<br/>Layout]
end

subgraph M1["Module 1: Digital QEC"]
M1_SYN[Syndrome<br/>Engine]
M1_DEC[Digital<br/>Decoder]
M1_CORR[Feedback<br/>Controller]
end

subgraph M2["Module 2: Qcraft-AC (TDAQEC)"]
CODE_CTX[Code Space<br/>Context]
DEF_MON[Defect<br/>Monitor]
LIOUV[Liouvillian<br/>Engine]
PULSE_GEN[Pulse Control<br/>Parameter Generator]
COOL_CTRL[Cooling<br/>Controller]
RL_COOL[RL Cooling<br/>Policy]
end

subgraph FPGA_RTL["FPGA RTL (Verilator)"]
COOL_CH[Cooling<br/>Channels]
PULSE_SHAPER[Pulse<br/>Shaper]
end

TELE[Telemetry<br/>& Policy Bus]

CODE_SPACE --> CODE_CTX
STABILIZER_MAP --> CODE_CTX

CODE_CTX --> LIOUV
CODE_CTX --> PULSE_GEN
M1_SYN --> DEF_MON
DEF_MON --> LIOUV
LIOUV --> COOL_CTRL
RL_COOL --> COOL_CTRL
PULSE_GEN --> COOL_CTRL

COOL_CTRL --> FPGA_RTL
COOL_CH --> PULSE_SHAPER
PULSE_SHAPER --> COOL_CTRL

M2 --> TELE
M1 --> TELE
TELE --> RL_COOL
```

### 10.4 Inputs and Outputs

**Inputs to Module 2 (from Qcraft-Backend/QEC session creation):**
- **Code space parameters:**
  - `code_family`: "surface_code" or "repetition"
  - `code_distance`: d (1-21)
  - `stabilizer_layout`: mapping of stabilizers to physical qubits
  - `logical_operators`: logical X/Z operators for the code
- Syndrome/defect information from Module 1
- TDAQEC Liouvillian parameters:
  - Cooling rates $\gamma_{j,k}$ (base values from Qcraft-Backend)
  - Physical error rate estimate $\gamma_{\text{phys}}$
- Hardware constraints:
  - Max cooling power (pulse amplitude, duty cycle)
  - Drive bandwidth and hardware limits

**Outputs from Module 2:**
- **Pulse control parameters** (to FPGA/DAC):
  - `pulse_amplitude`: drive strength for U_{j,k} implementation
  - `pulse_duration_ns`: pulse duration for defect correction
  - `pulse_shape`: Gaussian, square, DRAG, etc.
  - `repetition_count`: number of pulse repetitions per cooling cycle
- **Cooling parameters** (to Qcraft-Backend/DTQPU):
  - `gamma_phys`: effective cooling rate
  - `margin_q1_15`: safety margin for CKL conditions
- **Thermodynamic metrics:**
  - Estimated entropy production
  - Energy dissipation per logical qubit
  - Lyapunov function estimates
  - Defect rate convergence

---

## 11. TDAQEC Theory Implementation

### 11.1 Target Liouvillian Form

The target **TDAQEC Liouvillian** for a stabilizer code is:

\[
\mathcal{L}(\rho) = \sum_{j,k} \left(
L_{j,k} \rho L_{j,k}^\dagger
- \frac{1}{2} \{ L_{j,k}^\dagger L_{j,k}, \rho \}
\right)
\]

with **jump operators** (from TDAQEC1/TDAQEC2 papers):

\[
L_{j,k} = \sqrt{\gamma_{j,k}}\, U_{j,k} P_j^{(-)}
\]

Where:
- $P_j^{(-)}$: projector onto "-1" eigenspace (defect subspace) of stabilizer $S_j$
- $U_{j,k}$: partial isometry mapping defect states back to code space (implements the "correction" unitary)
- $\gamma_{j,k}$: cooling rate for channel $(j,k)$

**Fixed-Point Theorem (TDAQEC2):** The code space $P_\code = \prod_j P_j^{(+)}$ is the **unique attractive fixed point** of $\mathcal{L}$. This means:
- All initial states converge to the code space under cooling
- No "spurious" steady states exist outside the code space

**Convergence Rate (Lemma 2 in TDAQEC2):** Defect populations decay exponentially:
\[
w_j(t) \leq e^{-\Gamma_j t} w_j(0), \quad \Gamma_j = \sum_k \gamma_{j,k}
\]
The minimum rate $\Gamma_{\min} = \min_j \Gamma_j$ determines convergence speed.

### 11.2 Code Space Context (from Qcraft-Backend)

The code space is **created by Qcraft-Backend** when a QEC session is initialized. Module 2 receives this context to compute proper pulse parameters.

**Code Space Parameters:**

```python
{
    "code_family": "surface_code",           # or "repetition"
    "code_distance": 5,                       # d = 5
    "n_qubits": 25,                           # d^2 = 25 for surface code
    "n_stabilizers": 48,                      # 2*(d^2-1) = 48
    "stabilizer_layout": {                     # maps stabilizer_id to qubits
        0: {"qubits": [0,1,4,3], "type": "Z"},
        1: {"qubits": [1,2,5,4], "type": "Z"},
        ...
    },
    "logical_operators": {                    # for fixed-point verification
        "LZ": {"qubits": [0,3,6,9,12], "type": "Z"},
        "LX": {"qubits": [0,1,2,3,4], "type": "X"}
    },
    "code_space_id": "cs_surface_d5"          # unique identifier
}
```

**For surface code (d=5):**
- Physical qubits: $d^2 = 25$
- Stabilizers: $2 \times (d^2 - 1) = 48$ (24 Z-type + 24 X-type)
- Logical operators: 2 (LZ, LX)

### 11.3 Pulse Control Parameters for Fixed Point Creation

The **pulse control parameters** implement the $U_{j,k}$ unitary that maps defect states back to the code space. These are the **key new output** from Module 2.

**Pulse Parameter Computation (per stabilizer j):**

```python
{
    "stabilizer_id": j,
    "channel_id": k,

    # Cooling parameters
    "gamma_phys": 0.02,              # effective cooling rate γ_{j,k}
    "margin_q1_15": 1.0,             # CKL safety margin

    # Pulse control parameters (NEW - implement U_{j,k})
    "pulse_amplitude": 0.85,         # relative drive strength [0, 1]
    "pulse_duration_ns": 40,         # pulse width in nanoseconds
    "pulse_shape": "gaussian",       # Gaussian, square, DRAG, cosine
    "pulse_sigma_ns": 8,             # Gaussian sigma for DRAG shaping
    "repetition_count": 3,           # pulses per cooling cycle
    "inter_pulse_delay_ns": 5,       # delay between repetitions

    # Derived from code space
    "stabilizer_weight": 4,          # number of qubits in stabilizer
    "defect_qubit_indices": [1, 4],  # which qubits are in defect state
    "correction_axis": "X",          # Pauli axis for U_{j,k}
}
```

**Pulse Shape Options:**
- `"gaussian"`: Standard Gaussian pulse for qubit rotation
- `"square"`: Rectangular pulse for fast excitation
- `"DRAG"`: Derivative removal by adiabatic gate (suppresses leakage)
- `"cosine"`: Cosine-shaped pulse for smooth control

**Amplitude Scaling Law (from TDAQEC theory):**

```python
def compute_pulse_amplitude(gamma_phys, code_distance, defect_rate):
    # Amplitude scales with sqrt(gamma) for jump operator strength
    base_amp = min(1.0, 0.3 * math.sqrt(gamma_phys / 0.01))

    # Higher defect rate → stronger correction pulse
    if defect_rate > 0.1:
        amp_scale = 1.5
    elif defect_rate > 0.05:
        amp_scale = 1.2
    else:
        amp_scale = 1.0

    # Larger code distance → slightly higher amplitude (longer range)
    dist_scale = 1.0 + 0.05 * (code_distance - 3)

    return min(1.0, base_amp * amp_scale * dist_scale)
```

**Duration Scaling Law:**

```python
def compute_pulse_duration(code_distance, gamma_phys, defect_rate):
    # Base duration: ~40ns for d=3, scales with distance
    base_dur = 20 + 4 * code_distance  # nanoseconds

    # Higher gamma_phys → shorter pulses (faster cooling)
    gamma_scale = max(0.5, 1.0 - 10 * gamma_phys)

    # Higher defect rate → longer pulses (stronger correction)
    if defect_rate > 0.1:
        dur_scale = 1.3
    elif defect_rate > 0.05:
        dur_scale = 1.15
    else:
        dur_scale = 1.0

    return base_dur * gamma_scale * dur_scale  # nanoseconds
```

### 11.4 CKL Conditions and Constraints

**Continuous Knill-Laflamme (CKL) Conditions** ensure:

- The code space is an attractive subspace under $\mathcal{L}$
- Logical information is preserved while physical errors are cooled away

**Implementation in Module 2:**

1. **Code-Space Invariance:**
   - Pulse parameters computed from code space layout ensure $U_{j,k}$ only acts within the correct qubit subset
   - Pre-validated pulse library per code family
   - Static checks: only allowed channels for given code space

2. **Energy Budget Constraints:**
   - Total cooling power per qubit limited:
\[
\sum_{j,k} \gamma_{j,k} \leq \gamma_{\text{max}}(\text{hardware})
\]
   - FPGA enforces:
```c
if (total_gamma > gamma_max_hw) {
    scale_down_all_gammas();
    raise_warning();
}
```

3. **CKL Margin ($margin_{q1\_15}$):**
   - Safety margin ensuring $V(\rho)$ decreases under cooling
   - Computed from: $\gamma_{\text{cool}}$ vs $\gamma_{\text{phys}}$ ratio
   - If $\gamma_{\text{cool}} / \gamma_{\text{phys}}$ too small → increase margin

### 11.5 Logical Error Rate Scaling Targets

From TDAQEC theory (TDAQEC1 Eq. and TDAQEC2 Theorem 4):

\[
\Gamma_L \propto \frac{\gamma_{\text{phys}}^d}{\gamma_{\text{cool}}^{2(d-1)}}
\]

**Engineering Implications:**
- For fixed physical error rate $\gamma_{\text{phys}}$ and code distance $d$:
  - Increase $\gamma_{\text{cool}}$ (up to hardware limits) to reduce $\Gamma_L$
  - $\gamma_{\text{cool}}$ within thermodynamic and hardware safe region
  - Cooling does not destabilize device (e.g. heating, crosstalk)

**Cooling Profiles:**

```yaml
cooling_profiles:
- name: "aggressive_cooling"
  target_logical_error_rate: 1e-5
  gamma_cool_scale: 1.5
  max_power_fraction: 0.8

- name: "balanced"
  target_logical_error_rate: 5e-5
  gamma_cool_scale: 1.0
  max_power_fraction: 0.5

- name: "low_power"
  target_logical_error_rate: 1e-4
  gamma_cool_scale: 0.5
  max_power_fraction: 0.2
```

Desktop selects a profile per experiment; Module 2 translates this into per-channel $\gamma_{j,k}$, duty cycles, and **pulse parameters**.

### 11.6 Mapping Code-Theoretic Objects to Firmware

**Module 2 Firmware Data Structures:**

```c
typedef struct {
    // Code space context (from Qcraft-Backend)
    uint16_t code_family;        // 0=surface_code, 1=repetition
    uint16_t code_distance;      // d
    uint16_t n_qubits;           // d^2 for surface code
    uint16_t n_stabilizers;      // 2*(d^2-1)
    uint8_t stabilizer_map[256]; // stabilizer_id -> qubit bitmask

    // Cooling parameters
    float gamma_base;            // base cooling rate
    float gamma_phys;            // effective cooling rate
    float margin_q1_15;          // CKL safety margin

    // Pulse control parameters
    float pulse_amplitude;       // [0, 1] relative drive strength
    uint16_t pulse_duration_ns;  // pulse width
    uint8_t pulse_shape;         // 0=gaussian, 1=square, 2=DRAG, 3=cosine
    uint8_t repetition_count;    // pulses per cooling cycle
} Module2ChannelConfig;

typedef struct {
    uint16_t session_id;
    uint16_t code_space_id;
    Module2ChannelConfig channels[MAX_COOLING_CHANNELS];
    uint32_t flags;              // ENABLED, RL_ACTIVE, etc.
} Module2LiouvillianConfig;
```

### 11.7 Safety and Fail-Safe Modes

Module 2 includes safeguards:

- **Thermal Budget Monitor:**
  - Integrated power over time cannot exceed budget
  - If exceeded, scale down cooling or pause Module 2

- **Stability Watchdog:**
  - Monitors defect rates and Lyapunov proxy
  - If cooling appears to destabilize (defects increase), revert to:
    - Lower cooling profile, or
    - Module 1 intensive QEC mode (more frequent digital QEC cycles)

- **Emergency Off:**
  - Single control-plane message can:
    - Immediately disable all Module 2 drives
    - Leave Module 1 intact for last-resort protection

```

---

## **TSD_07_Module2_Cooling_RL_Intercycle.md**

```markdown
## 12. Syndrome-Activated Cooling

### 12.1 Defect Monitoring

Module 2 does **not** need full fine-grained syndromes at every cycle. Instead, it consumes **aggregated defect information**:

```c
typedef struct {
    uint64_t timestamp_ns;
    uint16_t code_space_id;
    uint16_t stabilizer_id;
    uint16_t defect_count_window;   // # of times S_j = -1 in last W rounds
    float    defect_rate;           // estimated rate λ_j
    uint16_t window_size;           // W (# of rounds)
} DefectRecord;
```

- Module 1 (or a shared post-processing block) produces these records every W QEC cycles.
- Module 2 uses them to:
  - Estimate defect intensities per stabilizer
  - Adjust cooling channel strengths $\gamma_{j,k}$

### 12.2 Cooling Control Law (Static)

Baseline cooling law (no RL yet):

\[
\gamma_{j,k}^{\text{eff}} = \gamma_{j,k}^{\text{base}} \cdot f(\lambda_j)
\]

Example piecewise-linear $f(\lambda_j)$:

```yaml
cooling_gain_curve:
  - defect_rate_leq: 0.01
    gain: 0.5
  - defect_rate_leq: 0.05
    gain: 1.0
  - defect_rate_leq: 0.10
    gain: 1.5
  - defect_rate_gt: 0.10
    gain: 2.0
```

FPGA implementation:

1. Lookup the bin for $\lambda_j$
2. Multiply base $\gamma_{j,k}^{\text{base}}$ by the gain
3. Clip to [0, $\gamma_{\text{max,hw}}$]

### 12.3 Pulse Scheduling

Cooling pulses are interleaved with gate and measurement pulses:

```mermaid
sequenceDiagram
    participant CLK as Clock
    participant M1 as Module 1
    participant M2 as Module 2
    
    rect rgb(230,230,250)
    Note over M1,M2: QEC Round n
    CLK->>M1: Start Round n
    M1->>M1: Measure Syndromes
    M1->>M1: Decode & Apply Corrections
    end
    
    rect rgb(220,255,220)
    Note over M1,M2: Inter-Cycle Cooling
    M2->>M2: Compute γ_eff from defect history
    M2->>M2: Schedule Cooling Pulses
    end
    
    rect rgb(230,230,250)
    Note over M1,M2: QEC Round n+1
    CLK->>M1: Start Round n+1
    ...
    end
```

Constraints:
- Cooling pulses must **not** overlap critical readout windows.
- Desktop provides timing windows where cooling is permitted:
  ```yaml
  cooling_windows:
    - name: "between_rounds"
      start_offset_ns: 2000
      end_offset_ns: 8000
  ```

---

## 13. Inter-Cycle Operation

### 13.1 Operating Modes

Module 2 supports:

1. **Background Cooling:**
   - Low-amplitude, always-on cooling
   - Minimal interference with gates and readout

2. **Burst Cooling:**
   - Short, high-amplitude bursts between QEC rounds
   - Used when defect rates spike

3. **Adaptive Duty Cycling:**
   - Duty cycle $\in [0,1]$ per channel, controlled by RL/heuristics
   - FPGA enforces global max duty cycle to respect power budget

### 13.2 Coordination with Module 1

- Module 1 exposes **round boundaries** and **safe windows**
- Module 2 registers for callbacks:
  - `on_round_start(round_index)`
  - `on_round_end(round_index)`
- Cooling operations must be:
  - Quiescent during readout and critical gate segments
  - Active primarily during idle/park segments

### 13.3 Error Budget Sharing

Desktop sets a **combined error budget** for (Module 1 + Module 2):

```yaml
error_budget:
  target_logical_error_rate: 1e-4
  allocation:
    module1_fraction: 0.6
    module2_fraction: 0.4
```

Telemetry from both modules is used to re-balance:
- If Module 2 is very effective → reduce Module 1 frequency
- If Module 2 underperforms → increase Module 1 QEC rate

---

## 14. Reinforcement Learning Engine (Cooling Policy)

### 14.1 RL Problem Formulation

Module 2 uses an RL policy (trained on Desktop) to choose cooling actions:

- **State $s_t$** (features from FPGA):
  - Recent defect rates per stabilizer ($\lambda_j$)
  - Current cooling rates $\gamma_{j,k}$
  - Temperature / power proxy metrics
  - Module 1 performance indicators (logical error estimates)

- **Action $a_t$**:
  - Scale factors for $\gamma_{j,k}$ (per channel or per group)
  - Switch between cooling profiles (aggressive/balanced/low_power)
  - Adjust duty cycles within safe bounds

- **Reward $r_t$**:
  - Negative of estimated logical error rate
  - Penalty for high power consumption
  - Penalty for rapid changes (smoothness term)

### 14.2 Policy Representation (Firmware)

Similar to Module 1’s ML decoder, but lower-dimensional:

```yaml
cooling_policy:
  type: "MLP"
  quantization: "INT8"
  input_dim: 64     # compressed defect + power metrics
  hidden_dims: [64, 32]
  output_dim: 16    # scaling factors / profile logits
```

**Inference Frequency:**
- Much lower than per-syndrome:
  - E.g. every 10–100 QEC rounds
- Ample time budget (tens of μs) for inference

### 14.3 Safety Wrappers Around RL

RL outputs are **suggestions**, not direct commands:

```python
def apply_rl_action(a_t):
    proposed_gamma = base_gamma * a_t.scale_vector
    # 1. Clip to hardware limits
    proposed_gamma = clip(proposed_gamma, 0, gamma_max_hw)
    # 2. Enforce smoothness
    if norm(proposed_gamma - gamma_prev) > delta_gamma_max:
        proposed_gamma = gamma_prev + limited_step()
    # 3. Enforce thermodynamic constraints
    if not passes_thermo_checks(proposed_gamma):
        log_warning()
        return gamma_prev
    return proposed_gamma
```

- Hard constraints checked in RTL/Microcode:
  - Max cooling power
  - Max per-channel amplitude
  - Max rate of change

---

## 15. Liouvillian Calibrator

### 15.1 Purpose

The **Liouvillian Calibrator** bridges theory and hardware:

- Ensures that the implemented cooling channels approximate the target Liouvillian
- Adapts parameters $(\gamma_{j,k}, \text{pulse shapes})$ based on:
  - Measured device response
  - Defect statistics
  - Temperature / power constraints

### 15.2 Calibration Data

From calibration experiments, Desktop provides:

```yaml
liouvillian_calibration:
  code_space_id: "cs_surface_d5"
  channels:
    - stabilizer_id: 1
      channel_id: 0
      gamma_base: 0.02
      gamma_min: 0.0
      gamma_max: 0.1
      estimated_effective_gap: 0.005  # energy gap proxy
      notes: "Good linear regime"
    - stabilizer_id: 2
      channel_id: 1
      gamma_base: 0.03
      ...
```

### 15.3 Online Adjustment

Module 2 adjusts $\gamma_{j,k}$ using:

1. **Closed-Loop Defect Feedback:**
   - If defect rate at stabilizer $S_j$ remains high despite cooling:
     - Increase $\gamma_{j,k}$ (up to $\gamma_{\text{max}}$)
   - If defect rate is near zero for long periods:
     - Decrease $\gamma_{j,k}$ to save power

2. **Power Budget Enforcement:**
   - If total cooling power exceeds budget:
     - Scale all $\gamma_{j,k}$ by a common factor
     - Preferentially reduce least effective channels (based on telemetry)

3. **Drift Compensation:**
   - If calibration indicates drift (from separate calibration runs):
     - Desktop updates `liouvillian_calibration`
     - FPGA smoothly transitions to new parameters

### 15.4 Telemetry for Liouvillian Health

```python
{
  "timestamp_ns": 1234567890,
  "module": "module2",
  "code_space_id": "cs_surface_d5",
  "metrics": {
    "avg_defect_rate": 0.012,
    "max_defect_rate": 0.032,
    "cooling_power_fraction": 0.45,
    "estimated_gap_proxy": 0.006,
    "lyapunov_estimate": 0.12
  }
}
```

Desktop uses this to:
- Refit Liouvillian models
- Recompute optimal $\gamma_{j,k}$ schedules
- Retrain RL policies if needed
```

---

## 16. Reward Design & Continuous Learning

### 16.1 Normalized Reward Function

Module 2’s RL agent optimizes a **normalized scalar reward** that balances logical error suppression, power usage, and stability:

\[
 r_t = w_L \cdot \tilde{L}_t + w_P \cdot \tilde{P}_t + w_S \cdot \tilde{S}_t
\]

Where:

- \(\tilde{L}_t \in [-1, 0]\): normalized logical-error proxy (higher is better).
- \(\tilde{P}_t \in [-1, 0]\): normalized power penalty (higher when power is low).
- \(\tilde{S}_t \in [-1, 0]\): normalized stability term based on Lyapunov estimate and defect variance.
- \(w_L, w_P, w_S \ge 0\), \(w_L + w_P + w_S = 1\).

Example normalization (Desktop-side):

```python
def normalize_logical_error(est_ler, target_ler):
    # Map est_ler >= target_ler to [-1, 0]
    ratio = est_ler / max(target_ler, 1e-9)
    return -min(ratio, 2.0) / 2.0  # cap at -1

def normalize_power(power_frac):
    # power_frac in [0,1]
    return -(power_frac ** 2)  # mild penalty for small, strong for large

def normalize_stability(lyap, lyap_ref):
    # lyap, lyap_ref >= 0
    return -min(lyap / max(lyap_ref, 1e-9), 2.0) / 2.0
```

### 16.2 Running Statistics & Adaptation

Reward normalization relies on **running statistics** maintained on Desktop and periodically synced to FPGA:

```yaml
reward_normalization:
  window_size_rounds: 10000
  metrics:
    - name: "logical_error_rate"
      ema_alpha: 0.01
    - name: "cooling_power_fraction"
      ema_alpha: 0.01
    - name: "lyapunov_estimate"
      ema_alpha: 0.01
```

- Desktop updates EMAs and normalization constants.
- Normalization parameters are packed into `POLICY_UPDATE` messages alongside RL weights.
- This supports **continuous learning** by keeping the reward landscape well-conditioned as hardware and noise drift over time.

### 16.3 Multi-Time-Scale Learning

Continuous learning occurs on two time scales:

1. **Fast Adaptation (On-FPGA heuristics)**
   - Adjusts cooling gains \(\gamma_{j,k}^{\text{base}}\) and duty cycles using simple heuristics (Sec. 12.2, 15.3).
   - Time scale: 10–100 QEC rounds.

2. **Slow Adaptation (Offline RL retraining)**
   - Uses ExperienceRecord logs over many experiments.
   - Time scale: hours–days.

Desktop orchestrates when to:
- Freeze old policies and start a new training run.
- Deploy new bundles as shadow, then potentially promote.

---

## 17. Safe RL Constraints & Kill Switches

### 17.1 Hard Safety Envelopes

RL actions for Module 2 **must always** obey hard constraints enforced in hardware:

- **Cooling rate bounds per channel**:
  - \(0 \leq \gamma_{j,k} \leq \gamma^{\max}_{j,k}\) from Liouvillian calibration.
- **Global power budget**:
  - \(\sum_{j,k} P_{j,k}(\gamma_{j,k}) \leq P_{\text{budget}}\).
- **Maximum rate of change**:
  - \(|\gamma_{j,k}(t+1) - \gamma_{j,k}(t)| \leq \Delta\gamma^{\max}_{j,k}.\)

These are enforced **after** RL proposes an action but **before** any pulses are generated.

### 17.2 RL Enable/Disable and Fallback Profiles

Module 2 exposes a **global RL enable flag**:

```c
typedef struct {
    bool rl_enabled;          // Master RL enable
    uint8_t fallback_profile; // 0=balanced,1=low_power,2=aggressive
} Module2SafetyCtrl;
```

Behavior:

- If `rl_enabled == false`:
  - Cooling uses a static profile (e.g. "balanced" or "low_power") defined in config.
  - RL engine may still run in **shadow mode** for evaluation, but output is ignored.
- If `rl_enabled == true`:
  - RL outputs pass through safety wrappers (Sec. 14.3) and hard envelopes (Sec. 17.1).

Desktop and operators can **force RL off** at any time via a control-plane message, independent of policy bundle contents.

### 17.3 Safety Invariants

The following invariants must hold regardless of RL behavior:

1. **CKL Compatibility**
   - Effective cooling parameters must respect CKL-derived bounds on \(\gamma_{\text{cool}}\) vs \(\gamma_{\text{phys}}\).
2. **Thermal Budget**
   - Average cooling power over any window of N rounds must stay below configured budget.
3. **Stability Monotonicity**
   - Over long windows, Lyapunov proxy should not systematically increase.

Violation of these invariants triggers:
- Immediate reduction to safe fallback profile.
- Optional disabling of RL (`rl_enabled = false`).
- Emission of CRITICAL `ERROR_EVENT` for operator attention.

---

## 18. Sim2Real and DigitalTwinQPU Gap Monitoring

### 18.1 Domain Randomization and Training Regimes

To reduce Sim2Real gap, Desktop trains policies under **domain-randomized** simulation conditions:

```yaml
sim2real_training:
  noise_models:
    - name: "depolarizing"
      p_range: [1e-4, 1e-3]
    - name: "biased_z"
      p_range: [5e-5, 5e-4]
    - name: "correlated_1d"
      strength_range: [0.0, 0.3]

  device_params:
    t1_range_us: [20, 100]
    t2_range_us: [10, 80]
    readout_fidelity_range: [0.95, 0.995]

  liouvillian_params:
    gamma_cool_range: [0.01, 0.2]
    gap_proxy_range: [0.001, 0.01]
```

This ensures the policy sees a broad range of plausible conditions before deployment.

### 18.2 Gap Metrics

During operation, Qcraft-FPGA and DigitalTwinQPU produce comparable statistics to estimate a **Sim2Real gap score** \(G \in [0,1]\).

Example configuration:

```yaml
sim2real_gap_monitor:
  enabled: true

  metrics:
    - name: "state_prediction_error"
      formula: "||s_real - s_pred||"
      threshold: 0.1
    - name: "reward_mismatch"
      formula: "|r_real - r_sim|"
      threshold: 0.2
    - name: "action_effect_mismatch"
      formula: "||e_real - e_sim||"
      threshold: 0.1

  aggregation:
    window_rounds: 1000
    gap_score_function: "weighted_max"  # or "weighted_avg"

  actions:
    - gap_level: "small"
      threshold: 0.3
      actions:
        - log_warning: true
    - gap_level: "medium"
      threshold: 0.5
      actions:
        - trigger_system_id: true
        - increase_domain_rand: true
    - gap_level: "large"
      threshold: 0.8
      actions:
        - alert_operator: true
        - switch_to_fallback: true
        - request_recalibration: true
```

### 18.3 Operational Responses

When the gap score exceeds configured thresholds, Desktop and firmware may:

- Increase domain randomization in subsequent training runs.
- Trigger additional **system identification** and calibration experiments.
- Temporarily switch Module 2 to a conservative cooling profile.
- Flag policies as **needing retraining** or **not suitable** for certain hardware regimes.

This closes the Sim2Real loop between DigitalTwinQPU, simulation, and real Qcraft-AC operation.

---

## 19. Fine-Tuning on Real Hardware

Fine-tuning RL policies **directly on hardware** is optional and only recommended in controlled lab settings.

### 19.1 Goals and Constraints

- Refine policies to account for residual Sim2Real gap after domain-randomized training.
- Maintain strict safety and stability guarantees while allowing small improvements.

### 19.2 Example Fine-Tuning Configuration

```yaml
fine_tuning:
  enabled: true

  # Very conservative learning on real hardware
  learning_rate: 1.0e-6
  max_steps: 10000

  # Safety constraints during fine-tuning
  constraints:
    max_exploration: 0.05          # Fractional deviation from baseline gamma
    fallback_health_threshold: 0.3  # If health < 0.3 → abort and rollback

  # Early stopping
  early_stopping:
    patience: 1000
    min_improvement: 0.001
```

During fine-tuning:

- Actions from the fine-tuning policy are wrapped in the same safety envelopes (Sec. 17).
- Health scores (Sec. 28 in hardware TSD) and gap metrics (Sec. 18) are monitored more aggressively.
- If health degrades or gap score becomes large, the system:
  - Immediately reverts to the previous stable policy bundle.
  - Marks the fine-tuning run as unsuccessful for later analysis.

---

## 20. Circuit-Aware Timing Coordination

### 20.1 Fault-Tolerant Circuit Context

Module 2 must receive the **fault-tolerant circuit** from Qcraft-Backend/Cloud to understand:
1. **Which logical operations** are being performed
2. **When idle windows occur** (gaps between gate operations)
3. **Physical qubit mapping** of logical qubits to the QPU grid

**Circuit Context Schema:**

```python
{
    "circuit_id": "ft_circuit_abc123",
    "code_family": "surface_code",
    "code_distance": 5,

    # QPU Grid Mapping (physical qubit layout)
    "qubit_mapping": {
        # logical qubit L0 -> physical qubit (row, col) on QPU grid
        "L0": {"qubit_id": 0, "row": 0, "col": 0},
        "L1": {"qubit_id": 1, "row": 0, "col": 1},
        ...
    },

    # Grid topology
    "grid_rows": 5,
    "grid_cols": 5,
    "coupling_map": [
        [0,1], [1,2], [2,3], [3,4],  # row connections
        [0,5], [1,6], [2,7], [3,8],  # col connections
        ...
    ],

    # Stabilizer to physical qubit mapping
    "stabilizer_layout": {
        "Z_stabilizers": [
            {"id": 0, "qubits": [0, 1, 5, 6]},
            {"id": 1, "qubits": [1, 2, 6, 7]},
            ...
        ],
        "X_stabilizers": [
            {"id": 24, "qubits": [0, 1, 2, 3]},
            ...
        ]
    },

    # Timing: gate execution windows vs idle windows
    "gate_schedule": [
        {"time_ns": 0, "gate": "H", "qubits": [0], "duration_ns": 40},
        {"time_ns": 40, "gate": "CNOT", "qubits": [0, 5], "duration_ns": 80},
        {"time_ns": 120, "gate": "measure", "qubits": [0,1,2,3,4], "duration_ns": 200},
        # ... more gates
    ],

    # Idle windows where cooling CAN be applied
    "idle_windows": [
        {"start_ns": 320, "end_ns": 600, "reason": "inter_measure_gap"},
        {"start_ns": 900, "end_ns": 1200, "reason": "circuit_idle"},
        ...
    ],

    # Total circuit duration
    "total_duration_ns": 50000,
}
```

### 20.2 Critical: Cooling Only During Idle Windows

**CRITICAL CONSTRAINT:** Module 2 cooling pulses **MUST ONLY** be applied during idle windows when:
- No gate operations are executing
- No syndrome measurement is in progress
- The QPU is not actively processing quantum information

**Why This Matters:**
1. Cooling pulses (U_{j,k} unitary implementations) would disrupt gate operations
2. The Liouvillian cooling acts on defect states - applying it during gates could corrupt logical information
3. From TDAQEC2 Theorem 3 (perturbed robustness): $\varepsilon/\gamma$ leakage bound assumes cooling is OFF during coherent operations

**Idle Window Classification:**

| Window Type | Description | Cooling Allowed |
|------------|-------------|-----------------|
| `inter_gate_gap` | Between sequential gates | Yes (short pulses) |
| `inter_measure_gap` | After measurement, before next round | Yes (full cooling) |
| `circuit_idle` | Explicit idle in circuit | Yes (aggressive cooling) |
| `gate_execution` | During H, CNOT, etc. | **NEVER** |
| `syndrome_readout` | During measurement | **NEVER** |
| `decoder_processing` | While decoder runs | Partial (background only) |

**Cooling Window Constraints:**

```yaml
cooling_window_constraints:
  max_cooling_duration_ns: 500      # Never exceed idle window
  min_idle_gap_for_cooling_ns: 20   # Minimum gap to consider cooling
  pulse_must_fit_in_window: true    # Abort if pulse exceeds window
  allow_overlapping_windows: false  # Cooling in one region, gates in another
```

### 20.3 Physical Qubit Grid-Aware Cooling

Module 2 must know **which physical qubits** are part of the logical code space to apply cooling correctly.

**Grid-Aware Pulse Targeting:**

```python
{
    # For a surface code with d=5, the logical space is a d×d grid
    "logical_region": {
        "top_left_qubit": 0,
        "bottom_right_qubit": 24,
        "grid_anchor_row": 0,
        "grid_anchor_col": 0,
        "total_physical_qubits": 25,
    },

    # Per-qubit cooling priority (based on recent error history)
    "qubit_cooling_priority": {
        0: {"priority": 0.8, "recent_errors": 2},
        1: {"priority": 0.9, "recent_errors": 5},  # Cool this qubit more
        ...
    },

    # Regions to avoid cooling (ancilla qubits, readout resonators)
    "avoid_regions": [
        {"type": "readout_resonator", "qubits": [25, 26, 27]},
        {"type": "ancilla", "qubits": [28, 29]},
    ]
}
```

**Pulse Spatial Constraints:**
- Cooling pulses for stabilizer $S_j$ should only affect qubits in `stabilizer_layout[S_j].qubits`
- Cross-region cooling could couple different logical qubits → violate CKL conditions
- Module 2 firmware enforces this via channel masking

### 20.4 Timing-Resolved Cooling Protocol

**Per-Round Cooling Protocol with Circuit Context:**

```
QEC Round N:
1. GET /qec_session/v1/{id}/round/{n}/syndrome
   → Returns syndrome_bits + cooling_params (with timing hints)

2. POST /qec_session/v1/{id}/round/{n}/correction
   → Module 1 decodes and applies correction

3. POST /cooling/{id}/round/{n} with:
   {
     "round_number": n,
     "defect_rate": 0.05,
     "gamma": 0.02,
     "circuit_context": {
       "idle_windows": [...],
       "next_gate_time_ns": 1200,
       "cooling_deadline_ns": 1000
     }
   }
   → Module 2 computes:
     - pulse_amplitude, pulse_duration_ns
     - earliest_cooling_start_ns (must wait for idle)
     - latest_cooling_end_ns (must finish before next gate)
     - target_qubits (from stabilizer layout)
```

**Response includes timing envelope:**

```python
{
    "cooling_params": {
        "gamma_phys": 0.02,
        "pulse_amplitude": 0.7,
        "pulse_duration_ns": 40,
        "repetition_count": 3,
    },
    "timing_envelope": {
        "earliest_start_ns": 320,
        "latest_end_ns": 600,
        "cooling_slot_available": True,
        "warning": "next_gate_at_600ns_short" if duration > 280 else None
    },
    "target_qubits": [0, 1, 5, 6],
    "avoid_qubits": [25, 26, 27],
}
```

---

## 21. Gate Synchronization (Hardware-Enforced Safety)

### 21.1 Gate Sync Controller (RTL)

The `gate_sync_controller.sv` (see TSD_08) provides **hardware-enforced mutual exclusion** between cooling pulses and gate operations:

- **Inputs:**
  - `gate_active_i`: High during coherent gate execution
  - `measurement_active_i`: High during syndrome/readout
  - `decoder_busy_i`: External decoder processing
  - `cooling_request_i`: Module 2 requests to apply cooling

- **Outputs:**
  - `cooling_allowed_o`: **ONLY high when QPU is genuinely idle**
  - `gamma_cool_out_o`: Gated cooling rates (zeroed during gates)
  - `cooling_active_o`: Indicates cooling pulse in progress

**Timing Diagram:**

```
Time:    |---gate---|----idle----|---gate---|----idle----|
         0         100          300        400          500
                  ^            ^           ^
                  |            |           |
         cooling_request_i: ___/¯¯¯¯\______/¯¯¯¯¯\____
                             (Module 2 wants to cool)
         cooling_allowed_o: ________/¯¯¯¯¯\________________
                             (Sync controller grants)
         cooling_active_o:  ________/▓▓▓▓▓▓\________________
                                        (cooling happens)
```

### 21.2 Safety Invariants

**Invariant 1:** `cooling_allowed_o == False` during any gate operation
**Invariant 2:** `cooling_active_o == cooling_allowed_o AND cooling_request_i`
**Invariant 3:** Pulse duration must fit entirely within the idle window

Violations trigger:
- CRITICAL error event to telemetry
- Automatic cooling abort
- Potential fallback to Module 1 intensive mode

---

## 22. Module 2 Integration Hook Points

Module 2 (Qcraft-AC / TDAQEC) is designed to **plug into** broader Qcraft-FPGA stacks (Module 1, Desktop, QICK/Qubec). Key integration signals and modules:

### 22.1 Cooling/Gate Coordination (Gate Sync Controller)

Implemented by `gate_sync_controller.sv` (see hardware TSD):

- **Inputs (from external DQEC / Module 1 / QPU control):**
  - `gate_active_i` – high during coherent gate execution.
  - `measurement_active_i` – high during syndrome/readout windows.
  - `decoder_busy_i` – external decoder is processing syndromes.
  - `dqec_valid_i`, `dqec_correction_i[N_STAB-1:0]` – external digital corrections.
  - `strobe_trigger_i`, `strobe_period_i`, `strobe_enable_i` – stroboscopic timing source.

- **Inputs (from TDAQEC core):**
  - `cooling_request_i` – core indicates it would like to apply cooling this cycle.
  - `gamma_cool_in_i` – proposed per-stabilizer cooling rates from Module 2 core.

- **Outputs (to TDAQEC core / DAC path):**
  - `cooling_allowed_o` – gating signal; cooling only applied when high.
  - `gamma_cool_out_o` – gated cooling rates (zeroed during gates/measurement).
  - `cooling_active_o` – indicates cooling actually happening.
  - `apply_correction_o`, `correction_mask_o` – when to apply external DQEC corrections.

This ensures **mutual exclusion** between coherent gates, syndrome readout, and TDAQEC cooling as required by the TSD safety model.

### 22.2 Liouvillian Calibration Interface

Implemented by `liouvillian_calibrator.sv`:

- **Inputs (from configuration plane / Desktop):**
  - `code_distance_i` – current code distance (d).
  - `gamma_phys_base_i` – estimated physical error/dissipation scale.
  - `target_logical_err_i` – target logical error proxy (reserved for future tuning).
  - `recalibrate_i` – pulse to recompute optimal rates and thresholds.
  - `idle_windows_i` – timing windows where cooling is allowed.

- **Outputs (to Module 2 core / CKL monitor):**
  - `gamma_optimal_o`, `gamma_lro_o` – calibrated cooling and LRO rates.
  - `ckl_v_max_o`, `ckl_decay_min_o` – Lyapunov thresholds used by `ckl_monitor`.
  - `margin_optimal_o` – recommended CKL safety margin.
  - `n_stabilizers_o`, `calibration_valid_o` – derived stabilizer count and status.
  - `next_cooling_window_o` – when the next idle window starts/ends.

These outputs parameterize the **Liouvillian engine** and CKL monitor in Module 2 and are driven by configuration writes from Desktop.

### 22.3 Telemetry & Experience Streaming

Implemented by `telemetry_streamer.sv` and `experience_buffer.sv`:

- **Telemetry streamer:**
  - Consumes: `v_total_i`, `defect_count_i`, `action_i`, `gamma_effective_i`, CKL flags, health trend flags, timing info, and 2 configurable `custom_field*_i` words.
  - Produces: AXI-Stream packets with timestamped summaries for Desktop, which decodes them into JSON-like metrics (e.g., avg/max defect rates, power fractions, gap proxies, cooling utilization) described in Sec. 15.4.

- **Experience buffer:**
  - Logs on-device `(state, action, reward, next_state)` tuples compatible with the `ExperienceRecord` schema in the policy lifecycle section.

These modules define the primary **data-plane hook points** between Module 2 firmware and QCraft-Desktop's MLOps stack.

---

## 23. TDAQEC Workflow Alignment Additions

### 23.1 Jump Operator Design (G1)

The `cooling_jump_operator.sv` module implements the TDAQEC2 jump operator structure:

L_jk = √γ · U_jk · P_j⁻

where:
- γ is the cooling rate from `cooling_rate_calculator.sv`
- U_jk is a partial isometry selected by the active stabilizer pattern and code family
- P_j⁻ is the stabilizer eigenvalue projector

**Code family → U_jk mapping:**
| code_family (2-bit) | Name | Partial Isometry |
|---------------------|------|-----------------|
| 00 | surface_code | X-basis conditional drive for plaquette operators |
| 01 | plaquette | Z-basis conditional drive for star operators |
| 10 | qLDPC | General sparse parity conditional drive |
| 11 | reserved | Fallback to surface_code |

**Outputs:** `pulse_target_o[N_QUBITS-1:0]`, `pulse_amplitude_o[15:0]`, `pulse_duration_o[15:0]`, `pulse_shape_o[1:0]`

### 23.2 Latency-Aware Cooling Threshold (G2)

Per TDAQEC1 Theorem 2, the CKL-compliant cooling threshold accounts for feedback latency τ_fb:

γ_threshold = γ_phys · (1 + margin) · (1 + τ_fb / τ_ref)

Implemented in `cooling_rate_calculator.sv`:
- Input `tau_fb_i[15:0]`: measured feedback latency (Q1.15 format)
- Output `ckl_balance_ok_o`: flag indicating γ_cool ≥ γ_threshold
- The safety_interlock rejects cooling when `ckl_balance_ok_o` is LOW

The Python bridge `compute_cooling()` also implements this check with `gamma_cool = gamma_phys * (1 + margin) * (1 + tau_fb_ns / tau_ref_ns)`, clamping if the CKL balance is violated.

### 23.3 Spectral Gap Estimation (G5)

The `liouvillian_calibrator.sv` now includes a spectral gap measurement unit:

- Triggered by `gap_measure_start_i` pulse
- Collects 4 V(t) samples at 16-cycle intervals after calibration perturbation
- Fits exponential decay: gap ≈ -(1/2Δt) · ln(V(t₃)/V(t₁)) using a Padé approximant for ln(r)
- Outputs `spectral_gap_est_o[15:0]` in Q8.8 fixed-point
- Output `spectral_gap_valid_o` goes HIGH when measurement completes

Config registers: ADDR_GAP_MEASURE_START (0x8C), ADDR_SPECTRAL_GAP (0x8D), ADDR_GAP_VALID (0x8E).

### 23.4 Perturbative Robustness Monitoring (G6)

The `ckl_monitor.sv` now includes perturbative robustness comparison per TDAQEC2 Theorem 4:

- Expected leakage: C · ε / γ_cool (Q8.8 fixed-point division)
- Actual leakage: V(t) / N_stabilizers
- Deviation = |actual - expected|
- `robustness_violation_o` asserted when deviation > 2σ threshold (128 in Q8.8, corresponding to 0.5 in real units)

Config registers: ADDR_EPSILON (0x8F), ADDR_LEAKAGE_DEVIATION (0x90), ADDR_ROBUSTNESS_STATUS (0x91).

### 23.5 Composite Reward Function (G3)

The `rl_reward_compute.sv` module computes the TDAQEC-composite reward:

R = w₀·fidelity + w₁·(1 - V/V_max) + w₂·(1 - P/P_max) + w₃·stability

in Q8.8 fixed-point with configurable weights and clipping to [-1.0, +1.0].

### 24. Cloud RL Agent Architecture for Cooling Policy

#### 24.1 Two-Timescale Policy Architecture

The TDAQEC hybrid QEC architecture uses a **two-timescale** policy system:

1. **Fast loop (FPGA, ~100μs-1ms)**: `rl_policy_infer.sv` executes the quantized policy at every QEC round. Observes 8-dimensional state, selects from 16 cooling gain levels. No cloud involvement.

2. **Slow loop (Cloud, ~1-24 hours)**: `Module2CoolingEnvironment` + PPO trainer in Qcraft-backend trains on accumulated experience data. Observes 14-dimensional state including TDAQEC2-derived features. Outputs quantized weights via `sb3_to_rlweights.py`.

The slow loop's richer observations are distilled into the fast loop's compressed policy through behavioral cloning.

#### 24.2 Observation Spaces

**FPGA Observation Space (8-dim)** — matches `rl_policy_infer.sv` input:

| Index | Feature | RTL Signal | Format |
|-------|---------|------------|--------|
| 0 | v_total_norm | `v_total_o[31:0]` | Q4.12 → [0,1] |
| 1 | defect_count_norm | `defect_count_o[7:0]` | uint8 → [0,1] |
| 2-5 | last_action_one_hot | `action_i[3:0]` decoded | one-hot(4) |
| 6 | ckl_violation | `violation_*_o` OR'd | binary |
| 7 | safe_state | `safe_state_o` | binary |

**Cloud Training Observation Space (14-dim)** — extends FPGA space with TDAQEC2 features:

| Index | Feature | Source | TDAQEC2 Connection |
|-------|---------|--------|-------------------|
| 0-7 | (same as FPGA) | (same) | (same) |
| 8 | spectral_gap_est_norm | `spectral_gap_est_o[15:0]` | Theorem 3: Δ = γ·Δ(ℒ₀) |
| 9 | leakage_deviation_norm | `leakage_deviation_o[15:0]` | Theorem 4: C·ε/γ bound |
| 10 | robustness_violation | `robustness_violation_o` | Perturbative regime indicator |
| 11 | tau_fb_norm | `tau_fb_i[15:0]` | Theorem 2: latency-aware threshold |
| 12 | gamma_cool_norm | `gamma_cool_vec_o` (average) | Current cooling rate |
| 13 | power_consumed_norm | `total_power_o[31:0]` | Power budget |

#### 24.3 TDAQEC2-Derived Reward Function

The cloud training reward function is derived from TDAQEC2 theoretical guarantees:

```
R_cloud = w_V · R_V + w_Δ · R_Δ + w_leak · R_leak + w_power · R_power + w_smooth · R_smooth
```

| Term | Formula | TDAQEC2 Basis |
|------|---------|---------------|
| R_V | -ΔV_norm | Lemma 2: V(t) ≤ e^{-Γt}V(0), Lyapunov decay |
| R_Δ | +λ · Δ̂_norm | Theorem 3: Δ = γ·Δ(ℒ₀), spectral gap incentivization |
| R_leak | -max(0, \|ε/γ - V̂/N\| - threshold) | Theorem 4: C·ε/γ leakage bound |
| R_power | -γ_cool_norm · P_factor | Power penalty (engineering constraint) |
| R_smooth | -\|Δa\| | Action smoothness (hardware adiabaticity) |

**Curriculum phases:**
- Phase 0 (0-500 steps): R_V + R_smooth only
- Phase 1 (500-2000): +R_power
- Phase 2 (2000-5000): +R_leak (robustness)
- Phase 3 (5000+): +R_Δ (spectral gap optimization)

**Mapping to FPGA reward**: The RTL `rl_reward_compute.sv` uses a 4-term Q8.8 linear combination (fidelity, Lyapunov, power, stability). The cloud reward's R_V maps to the RTL Lyapunov term, R_power maps to the RTL power term, and R_leak maps to the RTL stability term. R_Δ and R_smooth are cloud-only terms without RTL equivalents — they shape the training distribution but are not needed for on-chip inference.

#### 24.4 RL Action → Waveform Pipeline

The complete signal path from RL inference to physical cooling pulses:

```
RL Inference (rl_policy_infer.sv):
  action[3:0] → scale_factor (1.0x baseline to 2.5x baseline, 16 levels)
     ↓
cooling_rate_calculator.sv:
  action × baseline_gamma × (1 + margin) × (1 + τ_fb/τ_ref) → gamma_cool_vec[N_STAB-1:0]
  Safety: gamma_cool ≥ gamma_threshold (CKL balance enforced)
     ↓
cooling_jump_operator.sv:
  syndrome_vec + gamma_cool_vec + code_family → L_{j,k} = √γ_{j,k} · U_{j,k}(code_family) · P_j^(-)
  → pulse_target_qubits[N_QUBITS-1:0], pulse_amplitude[N_STAB*GAMMA_WIDTH-1:0],
    pulse_duration[N_STAB*15-1:0], pulse_shape[N_STAB*2-1:0]
     ↓
DAC/Waveform Generation (off-FPGA):
  pulse_amplitude → microwave drive power
  pulse_duration → gate duration (ns)
  pulse_shape → Gaussian/DRAG/Square/Cosine envelope
```

The U_{j,k} unitary selection is **NOT an RL output** — it is determined by `code_family_i` (hardcoded lookup table per stabilizer code). This is consistent with TDAQEC2 Assumptions (A1)-(A3): the unitary structure is determined by the code, not by the policy.

#### 24.5 Noise Strength (ε) Estimation Procedure

TDAQEC2 Theorem 4 requires the perturbative noise strength ε for robustness monitoring. The `ckl_monitor.sv` receives ε via `epsilon_i[15:0]` (config register 0x8F). This value must be provided by the cloud/host through one of:

1. **Calibration measurement**: During initialization, measure raw defect rate without cooling → ε ≈ raw_defect_rate / N_stabilizers
2. **T1/T2-derived estimate**: ε = 1 - exp(-t_gate/T1) ≈ t_gate/T1 for T1 >> t_gate
3. **Cloud-specified**: Qcraft-backend provides ε based on qubit characterization data
4. **Auto-estimate from V(t)**: ε ≈ V(t) · γ_cool / (C · N_stabilizers) during steady state (requires known C)

The Liouvillian calibrator's `n_stabilizers_o[9:0]` provides N_stabilizers for the ε computation.

#### 24.6 Policy Update Frequency (Cloud → FPGA)

| Timescale | Component | Frequency | Transport Mechanism |
|-----------|-----------|-----------|---------------------|
| Fast | `rl_policy_infer.sv` inference | Every 1-10 QEC rounds (~100μs-1ms) | On-chip combinational logic |
| Medium | Config register write | Every 100ms-10s | `POST /fpga/policy/push/module2` → AXI-Lite → config_regs |
| Slow | Shadow→Active bank swap | Every 10-100 QEC rounds | Config register 0x89 (ADDR_POLICY_SWAP) |
| Retrain | Cloud PPO training | Every 1-24 hours | Cloud GPU → policy bundle → FPGA bridge push |
| Experience drain | DMA telemetry stream | Continuous | AXI-Stream DMA → FPGA bridge `/telemetry/{id}` |
| Rollback | Active→Previous bank | Within 10 seconds of swap | Config register + `policy_rollback_i` signal |

#### 24.7 Safety Shield Integration

The RL agent's actions are constrained by three layers:

1. **On-FPGA hard shield** (`cooling_rate_calculator.sv`): Enforces γ_cool ≥ γ_threshold (TDAQEC1 Theorem 2). The RL action can only increase cooling above this floor.

2. **On-FPGA robustness monitor** (`ckl_monitor.sv`): Checks TDAQEC2 Theorem 4 perturbative robustness bound. Asserts `robustness_violation_o` when \|actual_leakage - expected_leakage\| > 2σ threshold.

3. **Cloud pre-deployment validation**: Before a policy bundle is pushed to FPGA, simulate ≥100K steps in `Module2CoolingEnvironment` and verify CKL compliance rate > 99.9%. If compliant, deploy via shadow bank swap. If not, reject and retrain.

---

