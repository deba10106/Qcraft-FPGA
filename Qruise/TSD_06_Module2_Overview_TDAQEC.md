Here are the next two TSD parts.

---

## **TSD_06_Module2_Overview_TDAQEC.md**

```markdown
# PART III: MODULE 2 – QCRAFT-AC (TDAQEC-BASED)

## 10. Module 2 Overview – Qcraft-AC

### 10.1 Purpose & Scope

Module 2, **Qcraft-AC**, implements **Thermodynamic Dissipative Autonomous Quantum Error Correction (TDAQEC)** on FPGA hardware. It provides **continuous, syndrome-activated cooling** that operates:

- **Between** digital QEC cycles (handled by Module 1), and
- Optionally as a **primary QEC mechanism** for certain regimes.

**Goals:**
- Suppress errors continuously via engineered dissipation
- Exploit thermodynamic constraints and CKL conditions
- Handle **correlated noise** and drift more gracefully than pure digital QEC
- Reduce measurement overhead and classical latency costs

### 10.2 Relationship to Module 1

- Module 1: Discrete **measure–decode–correct** loop
- Module 2: Continuous-time **cooling** driven by effective Liouvillian

**Coordination modes:**

1. **Interleaved:**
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
    subgraph M1["Module 1: Digital QEC"]
        M1_SYN[Syndrome<br/>Engine]
        M1_DEC[Digital<br/>Decoder]
        M1_CORR[Feedback<br/>Controller]
    end
    
    subgraph M2["Module 2: Qcraft-AC (TDAQEC)"]
        DEF_MON[Defect<br/>Monitor]
        LIOUV[Liouvillian<br/>Engine]
        COOL_CTRL[Cooling<br/>Controller]
        RL_COOL[RL Cooling<br/>Policy]
    end
    
    TELE[Telemetry<br/>& Policy Bus]
    
    M1_SYN --> DEF_MON
    DEF_MON --> LIOUV
    LIOUV --> COOL_CTRL
    RL_COOL --> COOL_CTRL
    
    M2 --> TELE
    M1 --> TELE
    TELE --> RL_COOL
```

### 10.4 Inputs and Outputs

**Inputs to Module 2:**
- Coarse-grained syndrome/defect information (possibly downsampled from Module 1)
- Code space metadata (stabilizers, logical subspace projectors)
- TDAQEC Liouvillian parameters from Desktop:
  - Cooling rates $\gamma_{j,k}$
  - Unitary correction operators $U_{j,k}$
  - Projectors $P_j^{(-)}$ onto defect subspaces
- Hardware constraints:
  - Max cooling power (pulse amplitude, duty cycle)
  - Drive bandwidth and hardware limits

**Outputs from Module 2:**
- Cooling drive commands (continuous or pulsed)
- Effective cooling rate summaries for Desktop
- Thermodynamic metrics:
  - Estimated entropy production
  - Energy dissipation per logical qubit
  - Lyapunov function estimates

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

with **jump operators**:

\[
L_{j,k} = \sqrt{\gamma_{j,k}}\, U_{j,k} P_j^{(-)}
\]

- $P_j^{(-)}$: projector onto “defective” eigenspace of stabilizer $S_j$
- $U_{j,k}$: unitary that maps defect back toward code space
- $\gamma_{j,k}$: cooling rates, tunable control parameters

### 11.2 Firmware Representation

We cannot implement continuous-time Liouvillians exactly in digital logic. Instead, we implement a **discretized approximation** over small time steps $\Delta t$:

- Discrete update:
  \[
  \rho(t + \Delta t) \approx \rho(t) + \Delta t\,\mathcal{L}(\rho(t))
  \]
- Real hardware: QPU + drives; FPGA controls **cooling pulses** corresponding to $L_{j,k}$.

**FPGA Objects:**

```c
typedef struct {
    uint16_t stabilizer_id;     // j index
    uint16_t channel_id;        // drive channel
    float    gamma;             // γ_{j,k} (cooling rate)
    float    duty_cycle;        // fraction of on-time per cycle
    float    amplitude;         // drive amplitude
    float    phase_deg;         // drive phase
    uint32_t flags;             // ENABLED, SAFE, etc.
} CoolingChannel;

typedef struct {
    uint16_t code_space_id;
    uint16_t num_channels;
    CoolingChannel channels[MAX_COOLING_CHANNELS];
} LiouvillianConfig;
```

Desktop maps $(P_j^{(-)}, U_{j,k}, \gamma_{j,k})$ to:
- Which **qubit(s)** and **drive channel(s)** to actuate
- What **waveform** (encoded as pulses) corresponds to $U_{j,k}$
- How strong (amplitude) and how often (duty cycle) to apply

### 11.3 CKL Conditions and Constraints

**Continuous Knill-Laflamme (CKL) Conditions** ensure:

- The code space is an attractive subspace under $\mathcal{L}$
- Logical information is preserved while physical errors are cooled away

Desktop verifies CKL-aligned design; FPGA enforces:

1. **Code-Space Invariance:**
   - Drives must not couple different logical codewords
   - Implemented as:
     - Pre-validated pulse library
     - Static checks that only allowed channels are used for a given code space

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

3. **Stability Margins:**
   - Desktop provides Lyapunov function $V(\rho)$ and bounds (from original TDAQEC theory)
   - FPGA monitors discrete proxy $V_\text{est}(t)$ via defect rates and cooling activity
   - If $V_\text{est}(t)$ increases persistently, Module 2 requests policy update / fallback to Module 1 intensive mode.

### 11.4 Logical Error Rate Scaling Targets

From TDAQEC theory (adapted to engineering form):

\[
\Gamma_L \propto \frac{\gamma_{\text{phys}}^d}{\gamma_{\text{cool}}^{2(d-1)}}
\]

Target engineering constraints:

- For fixed physical error rate $\gamma_{\text{phys}}$ and code distance $d$:
  - Increase $\gamma_{\text{cool}}$ (up to hardware limits) to reduce $\Gamma_L$
  - FPGA ensures:
    - $\gamma_{\text{cool}}$ within thermodynamic and hardware safe region
    - Cooling does not destabilize device (e.g. heating, crosstalk)

The firmware exposes tunable **cooling profiles**:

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

Desktop selects a profile per experiment; FPGA translates this into per-channel $\gamma_{j,k}$ and duty cycles.

### 11.5 Mapping Code-Theoretic Objects to Firmware

**Code Space Data (from Desktop):**

```python
{
  "code_space_id": "cs_surface_d5",
  "stabilizer_map": {
    "S1": {"qubits": [0,1,4,3], "type": "Z"},
    "S2": {"qubits": [1,2,5,4], "type": "Z"},
    ...
  },
  "logical_operators": {
    "LZ1": {"qubits": [0,3,6,9,12], "type": "Z"},
    "LX1": {"qubits": [0,1,2,3,4], "type": "X"}
  },
  "projectors": {
    "P_S1_minus": "encoded as matrix or Pauli string",
    ...
  }
}
```

Desktop precomputes:

- Which stabilizers correspond to which **cooling channels**
- Approximate **effective action** of $U_{j,k} P_j^{(-)}$ as pulses or gate sequences
- A **LiouvillianConfig** + pulse library that Qcraft-FPGA can interpret directly

### 11.6 Safety and Fail-Safe Modes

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

## 20. Module 2 Integration Hook Points

Module 2 (Qcraft-AC / TDAQEC) is designed to **plug into** broader Qcraft-FPGA stacks (Module 1, Desktop, QICK/Qubec). Key integration signals and modules:

### 20.1 Cooling/Gate Coordination (Gate Sync Controller)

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

### 20.2 Liouvillian Calibration Interface

Implemented by `liouvillian_calibrator.sv`:

- **Inputs (from configuration plane / Desktop):**
  - `code_distance_i` – current code distance (d).
  - `gamma_phys_base_i` – estimated physical error/dissipation scale.
  - `target_logical_err_i` – target logical error proxy (reserved for future tuning).
  - `recalibrate_i` – pulse to recompute optimal rates and thresholds.

- **Outputs (to Module 2 core / CKL monitor):**
  - `gamma_optimal_o`, `gamma_lro_o` – calibrated cooling and LRO rates.
  - `ckl_v_max_o`, `ckl_decay_min_o` – Lyapunov thresholds used by `ckl_monitor`.
  - `margin_optimal_o` – recommended CKL safety margin.
  - `n_stabilizers_o`, `calibration_valid_o` – derived stabilizer count and status.

These outputs parameterize the **Liouvillian engine** and CKL monitor in Module 2 and are driven by configuration writes from Desktop.

### 20.3 Telemetry & Experience Streaming

Implemented by `telemetry_streamer.sv` and `experience_buffer.sv`:

- **Telemetry streamer:**
  - Consumes: `v_total_i`, `defect_count_i`, `action_i`, `gamma_effective_i`, CKL flags, health trend flags, and 2 configurable `custom_field*_i` words.
  - Produces: AXI-Stream packets with timestamped summaries for Desktop, which decodes them into JSON-like metrics (e.g., avg/max defect rates, power fractions, gap proxies) described in Sec. 15.4.

- **Experience buffer:**
  - Logs on-device `(state, action, reward, next_state)` tuples compatible with the `ExperienceRecord` schema in the policy lifecycle section.

These modules define the primary **data-plane hook points** between Module 2 firmware and QCraft-Desktop’s MLOps stack.

---

