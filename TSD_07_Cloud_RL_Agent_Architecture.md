# TSD_07: Cloud RL Agent Architecture for TDAQEC Hybrid QEC

**Version**: 1.0  
**Date**: 2026-04-16  
**Status**: Specified  
**Depends on**: TSD_02, TSD_05, TSD_06, TSD_08, CLOUD_RL_AGENT_ARCHITECTURE_PLAN.md

---

## 1. Overview

The Cloud RL Agent is the cloud-side component of the hybrid TDAQEC cooling policy system. It trains PPO-based cooling policies on rich TDAQEC2-aligned observations, distills them into compact FPGA-executable policies, and deploys them via the `qcraft-fpga-bridge` on-prem agent.

**Architecture layers:**

| Layer | Component | Location | Role |
|-------|-----------|----------|------|
| Cloud training | `module2_rl/` PPO pipeline | Qcraft-backend GPU | Train 14-dim teacher policy |
| Distillation | `policy_distiller.py` | Qcraft-backend | Teacher → 2-dim student |
| Quantization | `sb3_to_rlweights.py` | Qcraft-backend | int8/int16 quantization |
| Transport | `qcraft-fpga-bridge` REST API | On-prem C6i VM | Policy push + experience drain |
| FPGA inference | `rl_policy_infer.sv` | FPGA fabric | 2→4→4 MLP, sub-μs inference |
| FPGA safety | `cooling_rate_calculator.sv` + `ckl_monitor.sv` | FPGA fabric | CKL enforcement + robustness |

---

## 2. Problem Formulation (TDAQEC2-Aligned MDP)

### 2.1 Markov Decision Process

The cooling policy is formulated as an MDP aligned with TDAQEC1/TDAQEC2 theoretical guarantees:

- **State**: FPGA observations (8-dim on-chip, 14-dim cloud training) — see §3
- **Action**: Discrete(16) cooling gain scale factors — see §4
- **Reward**: TDAQEC2-derived composite — see §5
- **Transition**: Surrogate environment approximating Lindblad dynamics — see §7

### 2.2 Theoretical Constraints

The RL policy must respect these TDAQEC-derived hard constraints:

1. **TDAQEC1 Theorem 2** (latency-aware threshold): `γ_cool ≥ γ_phys · (1+m) · (1+τ_fb/τ_ref)` — enforced by `cooling_rate_calculator.sv`
2. **TDAQEC2 Theorem 4** (robustness): Steady-state leakage `≤ Cε/γ` — monitored by `ckl_monitor.sv`
3. **CKL Balance**: Cooling rates must satisfy CKL conditions — enforced by `ckl_safety_assertions.sv`

The RL agent's action space is **above** these thresholds; the safety shield guarantees compliance regardless of RL output.

---

## 3. Observation Space

### 3.1 On-FPGA Observation (2-dim → mapped to 8-dim for RTL state encoder)

The `rl_policy_infer.sv` module takes 2 primary features:

| Index | Feature | RTL Source | Format |
|-------|---------|-----------|--------|
| 0 | `v_total_i` | `ckl_monitor.v_total_o` | ACC_WIDTH (32-bit, Q16.16) |
| 1 | `defect_count_i` | `ckl_monitor.defect_count_o` | COUNT_WIDTH (8-bit) |

The `state_encoder.sv` module expands these into 8-dim for the RTL observation space:

| Index | Feature | Derivation |
|-------|---------|-----------|
| 0 | `v_total_norm` | `v_total / V_max` |
| 1 | `defect_count_norm` | `defect_count / N_STAB` |
| 2-5 | `last_action_one_hot[4]` | Previous action one-hot |
| 6 | `ckl_violation` | CKL condition violation flag |
| 7 | `safe_state` | Safety interlock status |

### 3.2 Cloud Training Observation (14-dim)

Extended with TDAQEC2-derived features unavailable on-FPGA:

| Index | Feature | Source | TDAQEC2 Connection |
|-------|---------|--------|-------------------|
| 0-7 | (same as FPGA 8-dim) | — | — |
| 8 | `spectral_gap_est_norm` | `liouvillian_calibrator.spectral_gap_est_o` | Δ(ℒ_γ) = γ·Δ(ℒ₀) (Thm 3) |
| 9 | `leakage_deviation_norm` | `ckl_monitor.leakage_deviation_o` | C·ε/γ leakage bound (Thm 4) |
| 10 | `robustness_violation` | `ckl_monitor.robustness_violation_o` | Perturbative regime indicator |
| 11 | `tau_fb_norm` | `cooling_rate_calculator.tau_fb_i` | Latency-aware threshold (Thm 2) |
| 12 | `gamma_cool_norm` | `cooling_rate_calculator.gamma_cool_vec_o` | Current cooling rate |
| 13 | `power_consumed_norm` | `tdaqec_core.total_power_o` | Power budget consumption |

**Implementation**: `Module2CoolingEnvironment` with `use_extended_obs=True`.

### 3.3 Observation Projection: 14-dim → 2-dim

The `policy_distiller._project_obs_to_fpga()` function maps cloud observations to FPGA inputs:

```python
v_feat_14dim → v_total_i:  v_feat[0] * V_max  (denormalize defect weight)
c_feat_14dim → defect_count_i:  round(v_feat[1] * N_STAB)  (denormalize count)
```

---

## 4. Action Space

### 4.1 Discrete(16) Cooling Gain Levels

| Action | Scale Factor | Description |
|--------|-------------|-------------|
| 0 | 1.0× | Baseline (CKL-safe minimum) |
| 1-3 | 1.1×–1.3× | Mild cooling increase |
| 4-7 | 1.3×–1.7× | Moderate cooling increase |
| 8-11 | 1.7×–2.1× | Strong cooling increase |
| 12-15 | 2.1×–2.5× | Maximum cooling (power-constrained) |

All scale factors are applied **above** the TDAQEC1 latency-aware threshold. The `cooling_rate_calculator.sv` computes:

```
gamma_cool = max(gamma_threshold, gamma_phys * scale_factor[action])
gamma_threshold = gamma_phys * (1 + margin) * (1 + tau_fb / tau_ref)
```

### 4.2 Backward Compatibility

The original `Module2CoolingEnvironment` uses `Discrete(4)`. The extended environment supports both `Discrete(4)` (backward-compatible) and `Discrete(16)` via `n_actions` config parameter.

---

## 5. Reward Function

### 5.1 On-FPGA Reward (Q8.8 Fixed-Point)

```
R_FPGA = w_fidelity · F + w_lyapunov · (1 - V/V_max) + w_power · (1 - P/P_max) + w_stability · S
```

Implemented in `rl_reward_compute.sv`. This is the on-FPGA proxy — it must be computable in a single clock cycle with 4 multiplies.

### 5.2 Cloud Training Reward (TDAQEC2-Derived)

```python
R_cloud = w_V · R_V + w_Δ · R_Δ + w_leak · R_leak + w_power · R_power + w_smooth · R_smooth

R_V     = -ΔV_norm                      # Lyapunov decay (TDAQEC2 Thm 2 / Lemma 2)
R_Δ     = +λ · Δ̂_norm                   # Spectral gap bonus (TDAQEC2 Thm 3)
R_leak  = -max(0, |ε/γ - V̂/N| - thr)    # Robustness penalty (TDAQEC2 Thm 4)
R_power = -γ_cool_norm · P_factor        # Power consumption
R_smooth = -|Δa|                         # Action smoothness
```

**Theoretical connections:**

| Term | TDAQEC Source | Physical Meaning |
|------|-------------|-----------------|
| R_V | Lemma 2 / Thm 2 | Directly incentivizes exponential V(t) decay with rate Γ_min |
| R_Δ | Thm 3 | Rewards policies that increase convergence rate via spectral gap |
| R_leak | Thm 4 | Penalizes when steady-state deviation exceeds C·ε/γ bound |
| R_power | Conservation | Prevents excessive cooling power consumption |
| R_smooth | Physical constraint | Ensures adiabatic gate transitions (no abrupt cooling jumps) |

### 5.3 Curriculum Learning Phases

| Phase | Steps | Active Terms | Goal |
|-------|-------|-------------|------|
| 0 | 0–500 | R_V + R_smooth | Learn basic cooling (V decay) |
| 1 | 500–2000 | + R_power | Learn power-efficient cooling |
| 2 | 2000–5000 | + R_leak | Learn CKL-compliant cooling |
| 3 | 5000+ | + R_Δ | Learn gap-optimizing cooling |

### 5.4 RTL vs Cloud Reward Mapping (I-1)

Both rewards optimize V(t) decay. The RTL reward is a 4-term proxy computable in 1 clock cycle; the cloud reward has 5 TDAQEC2-derived terms with richer heuristics. The mapping:

| RTL Term | Cloud Counterpart | Notes |
|----------|------------------|-------|
| w_fidelity · F | R_V (indirectly) | F=1 when stable (V low), R_V directly tracks ΔV |
| w_lyapunov · (1-V/V_max) | R_V | Same Lyapunov function, different parameterization |
| w_power · (1-P/P_max) | R_power | Same physical constraint |
| w_stability · S | R_leak | S=1 when CKL compliant, R_leak penalizes violation |

---

## 6. Policy Architecture

### 6.1 Cloud Teacher Policy

```
PPO MLP: input_dim=14 → [64, 32] → 16 (Q-values for Discrete(16))
         ReLU activations, trained with SB3
```

Trained in `module2_cooling_trainer.py` with `Module2CoolingEnvironment(use_extended_obs=True, n_actions=16)`.

### 6.2 FPGA Student Policy

```
rl_policy_infer.sv: input_dim=2 → hidden[4] → output[4] (Q-values for 4 actions)
                    Weights: int8 (8 per neuron), Biases: int16 (4 per neuron)
                    Total: 32 parameters (8 weights × 2 layers + 4 biases × 2 layers)
```

This matches the RTL implementation exactly. Runtime-configurable via `config_regs.sv` addresses 0x50–0x7F.

### 6.3 Distillation Pipeline

```
1. Train cloud teacher π_cloud(s_14) with PPO (module2_cooling_trainer.py)
2. Collect teacher rollouts in 14-dim env → record teacher actions
3. Project 14-dim obs → 2-dim via _project_obs_to_fpga()
4. Train FPGA student π_fpga(s_2) via behavioral cloning on teacher actions
5. Validate CKL compliance: simulate ≥100K steps, verify >99.9% compliance
6. Quantize: sb3_to_rlweights.py → int8/int16
7. Bundle: policy_bundle.py → JSON policy bundle
8. Deploy: qcraft-fpga-bridge → config_regs shadow bank → policy_swap at round boundary
```

**Implementation**: `module2_rl/policy_distiller.py`.

### 6.4 Distillation Architecture Diagram

```mermaid
flowchart LR
    subgraph Cloud
        PPO[PPO MLP<br/>14→64→32→16]
        BC[Behavioral<br/>Cloning]
        QUANT[SB3→RLWeights<br/>Quantization]
    end
    subgraph OnPrem[qcraft-fpga-bridge]
        PUSH[POST /policy/push/module2]
        SWAP[POST /policy/hot-swap/module2]
    end
    subgraph FPGA
        SHADOW[Shadow Weight Bank]
        ACTIVE[Active Weight Bank]
        INFER[rl_policy_infer.sv<br/>2→4→4 MLP]
    end
    PPO -->|teacher rollouts| BC
    BC -->|student weights| QUANT
    QUANT -->|int8/int16 bundle| PUSH
    PUSH -->|write shadow| SHADOW
    SWAP -->|atomic swap| ACTIVE
    ACTIVE --> INFER
```

---

## 7. Training Pipeline

### 7.1 Surrogate Environment

`Module2CoolingEnvironment` provides a gymnasium-compatible environment that approximates Lindblad dynamics:

- **State transition**: Empirical Markov model calibrated from FPGA telemetry
- **Syndrome simulation**: Noise injection (depolarizing, biased, correlated)
- **CKL modeling**: Penalty for cooling rates below `gamma_threshold`

### 7.2 PPO Training Configuration

```yaml
ppo_config:
  policy: "MlpPolicy"
  n_steps: 2048
  batch_size: 64
  n_epochs: 10
  learning_rate: 3e-4
  clip_range: 0.2
  ent_coef: 0.01
  vf_coef: 0.5
  gamma: 0.99
  total_timesteps: 1_000_000
```

### 7.3 Telemetry-Driven Retraining

`telemetry_adapter.py` monitors FPGA telemetry and triggers retraining when:

- CKL violation rate exceeds 1% in a 1000-round window
- Logical error rate increases by >20% over baseline
- Noise model drift detected (spectral gap deviation >2σ)
- Scheduled retraining (configurable cron: default daily at 03:00)

### 7.4 Training Entrypoint

Cloud training orchestration via `training_entrypoint.py`:
- **AWS SageMaker**: `Estimator(entry_point="module2_cooling_trainer.py")`
- **GCP Vertex AI**: Custom training job
- **SSH**: Direct execution on GPU instance

---

## 8. Deployment Pipeline

### 8.1 Build Phase

```mermaid
sequenceDiagram
    participant Cloud as Cloud Training
    participant Distiller as Policy Distiller
    participant Bridge as qcraft-fpga-bridge
    participant FPGA as FPGA Config Regs
    
    Cloud->>Distiller: 1. Trained PPO model (PyTorch)
    Distiller->>Distiller: 2. Behavioral cloning → student weights
    Distiller->>Distiller: 3. CKL compliance validation (100K steps)
    Distiller->>Distiller: 4. Quantize to int8/int16
    Distiller->>Bridge: 5. POST /policy/push/module2 (32 params)
    Bridge->>FPGA: 6. Write shadow bank (addrs 0x50-0x7F)
    Bridge->>FPGA: 7. POST /policy/hot-swap/module2
    FPGA->>FPGA: 8. Atomic shadow→active swap at round boundary
    Bridge->>Cloud: 9. ACK (policy_active, version_id)
```

### 8.2 Rollback

If post-deployment telemetry shows CKL violation rate > 5%:

1. `telemetry_adapter` detects violation
2. Cloud issues `POST /policy/hot-swap/module2` with `rollback=True`
3. FPGA swaps active bank back to previous shadow (old policy retained for 10 seconds)
4. Cloud increments retraining priority

### 8.3 Policy Versioning

All policy bundles are versioned and stored in cloud artifact storage (S3/GCS):

```
s3://qcraft-policies/module2/{bundle_id}/v{version}/
    policy_weights.json    (int8/int16 arrays)
    metadata.json          (training step, reward, compliance rate)
    teacher_config.json    (PPO hyperparams used)
```

---

## 9. Safety Shield

### 9.1 Three-Layer Architecture

| Layer | Component | Enforced By | Latency | Coverage |
|-------|-----------|-------------|---------|----------|
| 1 | CKL threshold | `cooling_rate_calculator.sv` | 1 cycle | TDAQEC1 Thm 2 |
| 2 | Robustness monitor | `ckl_monitor.sv` | 1 cycle | TDAQEC2 Thm 4 |
| 3 | Cloud validation | `policy_distiller.validate_ckl_compliance()` | Offline (minutes) | Pre-deployment |

### 9.2 FPGA Hard Threshold

`cooling_rate_calculator.sv` enforces:

```systemverilog
gamma_cool = max(gamma_threshold, gamma_phys * scale_factor[action_i]);
gamma_threshold = gamma_phys * (1 + margin) * (1 + tau_fb / tau_ref);  // TDAQEC1 Thm 2
```

Regardless of RL action, `gamma_cool` never falls below `gamma_threshold`.

### 9.3 Robustness Monitor

`ckl_monitor.sv` continuously checks:

```
robustness_violation = (|leakage_deviation| > robustness_threshold_q8_8)
```

If `robustness_violation` asserts for >N consecutive rounds, `safety_interlock.sv` forces Module 2 to `SAFE_IDLE`.

### 9.4 Cloud Pre-Deployment Validation

`policy_distiller.validate_ckl_compliance()`:

1. Simulate student policy for ≥100,000 steps in `Module2CoolingEnvironment`
2. Verify CKL compliance rate > 99.9%
3. Verify no safety_interlock triggers
4. Verify average reward within 10% of teacher policy
5. If any check fails: reject deployment, retrain

### 9.5 Post-Deployment Monitoring

- Monitor telemetry for CKL violation rate < 1% (rolling 1000-round window)
- If violation rate > 5%: automatic rollback (see §8.2)
- Spectral gap deviation tracking: if Δ drops >2σ from baseline, trigger retraining

---

## 10. Jump Operator → Waveform Pipeline

### 10.1 Complete Signal Flow

```
RL Action (0-15)
    → Scale Factor (1.0×–2.5× baseline)
    → cooling_rate_calculator.sv:
        gamma_cool_vec[stab_idx] = max(gamma_threshold, gamma_phys * scale_factor)
    → cooling_jump_operator.sv:
        L_{j,k} = sqrt(gamma_{j,k}) × U_{j,k}(code_family) × P_j^(-)
        → pulse_target[0:N_QUBITS-1]     (which qubits receive cooling)
        → pulse_amplitude[0:N_STAB-1]     (microwave drive power)
        → pulse_duration[0:N_STAB-1]      (gate time in ns)
        → pulse_shape[0:N_STAB-1]         (Gaussian/DRAG/Square/Cosine)
    → waveform_generator.sv: DAC-ready IQ samples
    → DAC Interface: analog microwave pulses to qubits
```

### 10.2 U_{j,k} Unitary Selection (Code-Family Lookup)

| `code_family_i` | Code | U_{j,k} Entries | Description |
|-----------------|------|----------------|-------------|
| 0 | Repetition [n,k=1,d] | 1 | Single X-type stabilizer |
| 1 | Steane [[7,1,3]] | 3 | 3 X + 3 Z stabilizers |
| 2 | Surface [d²,1,d] | 4 | X/Z boundary + bulk stabilizers |
| 3 | CSS [[n,k,d]] | 4 | General CSS with X/Z sectors |

**Note (I-7)**: The U_{j,k} selection is a hardcoded lookup table per `code_family_i`. TDAQEC2 allows arbitrary stabilizer codes; this implementation intentionally simplifies to 4 code families. Extension point: future firmware can support runtime-loaded unitary tables via config registers.

---

## 11. Experience Data Pipeline

### 11.1 FPGA Experience Buffer

`experience_buffer.sv` records (state, action, reward, next_state) tuples at a configurable sampling rate. Each record contains:

| Field | Width | Format | Description |
|-------|-------|--------|-------------|
| `v_total` | 16 | Q8.8 | Lyapunov defect weight V(t) |
| `defect_count` | 8 | uint8 | Stabilizer violation count |
| `action` | 4 | uint4 | Cooling rate action index |
| `reward` | 16 | Q8.8 | RTL reward from `rl_reward_compute.sv` |

**4-field RTL record → 64-byte cloud expansion (I-3):**

| RTL Field (4 fields) | → Cloud ExperienceRecord (64 bytes) |
|----------------------|--------------------------------------|
| `v_total` | → `v_total` + `v_delta` (computed from consecutive records) |
| `defect_count` | → `defect_count` + `defect_rate` (time derivative) |
| `action` | → `action` + `last_action` + `action_delta` |
| `reward` | → `reward` + `gamma_cool` + `spectral_gap_est` + `leakage_deviation` + `robustness_violation` + `power_consumed` + `tau_fb` |

The expansion is performed in software by `qcraft-fpga-bridge` during the drain operation, using auxiliary telemetry registers.

### 11.2 Transport: FPGA → Cloud

```
experience_buffer.sv → AXI-Stream DMA → qcraft-fpga-bridge
    POST /fpga/experience/drain  (batch drain)
    GET  /fpga/experience/status (buffer fill level)
    → JSONL → cloud replay buffer (S3/GCS)
```

**Drain rate**: Target ≥100K experiences per retraining cycle. At 1000 QEC rounds/sec × 10% sampling = ~100 experiences/sec = ~3.6M experiences/hour.

### 11.3 API Specification

```
POST /fpga/experience/drain
  Request:  { "max_records": 10000 }
  Response: { "records": [...], "drained_count": 10000, "remaining_count": 54321, "overflow_count": 0 }

GET /fpga/experience/status
  Response: { "fill_level": 0.54, "total_records": 54321, "overflow_count": 0, "last_drain_ts": "2026-04-16T..." }
```

---

## 12. Policy Update Frequency: Four-Timescale Architecture

### 12.1 Timescales

| Timescale | Component | Frequency | Transport | Latency |
|-----------|-----------|-----------|-----------|---------|
| **FPGA inference** | `rl_policy_infer.sv` | 100μs–1ms (1–10 QEC rounds) | On-chip | <1μs |
| **Config update** | `config_regs` via AXI-Lite | 100ms–10s | FPGA bridge REST | ~50ms |
| **Shadow swap** | shadow→active bank | 10–100 QEC rounds | Config register write | ~10μs |
| **Cloud retrain** | PPO on GPU | 1–24h | Cloud training service | Minutes–hours |

### 12.2 Timing Constraints

- **Policy inference latency**: <1μs (1 clock cycle at 250MHz fabric clock)
- **Shadow swap latency**: ≤1 QEC round (atomic at round boundary)
- **Config update round-trip**: <100ms (REST API call from cloud to FPGA bridge)
- **End-to-end deployment**: <10 min from training completion to FPGA active policy

### 12.3 Update Priority

1. Safety-critical updates (CKL violation rollback): immediate, no queuing
2. Scheduled policy upgrade: queued, applied at next round boundary
3. Config parameter tweak (weights, margins): batched with next config update

---

## 13. Module 1 vs Module 2 RL Agents

### 13.1 Comparison

| Aspect | Module 1 (Decoder) | Module 2 (Cooling) |
|--------|-------------------|---------------------|
| RL agent | `scode/rl_agent/` | `module2_rl/` |
| Task | Multi-patch surface code layout | Cooling rate optimization |
| Observation | Code parameters, topology | Syndrome/defect state |
| Action | Qubit mapping, patch layout | Cooling rate scale factor |
| Reward | Logical error rate, overhead | V(t) decay + power + CKL |
| FPGA module | `ml_decoder.sv` | `rl_policy_infer.sv` |
| Cloud push | NOT READY (April 2026) | Functional via `qcraft-fpga-bridge` |
| Safety shield | Decoding error bounds | CKL threshold + robustness |

### 13.2 Shared Infrastructure

Both agents share:
- `qcraft-fpga-bridge` on-prem agent for cloud↔FPGA communication
- `config_regs.sv` for runtime configuration
- `policy_bundle.py` for policy packaging and encryption
- Telemetry streaming infrastructure

---

## 14. Implementation Status

### 14.1 What Exists (Functional)

| Component | File | Status |
|-----------|------|--------|
| RL environment | `module2_cooling_env.py` | ✅ Extended with 14-dim obs, TDAQEC2 reward, latency threshold |
| Reward engine | `module2_cooling_env.py:Module2CoolingRewardEngine` | ✅ Extended with spectral gap, leakage, robustness terms |
| PPO trainer | `module2_cooling_trainer.py` | ✅ Functional |
| Quantization | `sb3_to_rlweights.py` | ✅ Functional |
| Pipeline | `pipeline.py` | ✅ End-to-end |
| Deployer | `deploy_policy_bundle.py` | ✅ Functional |
| Policy distiller | `policy_distiller.py` | ✅ NEW — behavioral cloning |
| RL weights builder | `runtime/module2_policy_plan.py` | ✅ Extended with `build_rl_weights_from_arrays()` |
| Experience drain | `qcraft_fpga_bridge/app.py` | ✅ NEW — `/fpga/experience/drain` and `/status` |
| RTL policy infer | `rl_policy_infer.sv` | ✅ Runtime-configurable 2→4→4 MLP |
| RTL reward | `rl_reward_compute.sv` | ✅ 4-term Q8.8 composite |
| RTL cooling calculator | `cooling_rate_calculator.sv` | ✅ TDAQEC1 latency-aware threshold |
| RTL jump operator | `cooling_jump_operator.sv` | ✅ TDAQEC2 jump operator structure |
| RTL CKL monitor | `ckl_monitor.sv` | ✅ Perturbative robustness (Thm 4) |
| RTL liouvillian | `liouvillian_calibrator.sv` | ✅ Spectral gap estimation (Thm 3) |
| RTL safety | `ckl_safety_assertions.sv` | ✅ 5 SVA properties |
| FPGA bridge | `qcraft_fpga_bridge/app.py` | ✅ REST API endpoints |

### 14.2 What's New (This Session)

| Component | Change |
|-----------|--------|
| `module2_cooling_env.py` | Extended state (6 TDAQEC2 fields), TDAQEC2 reward terms, 8/14-dim obs, Discrete(16) action, latency-aware threshold, CKL-compliant action clamping |
| `policy_distiller.py` | NEW: Behavioral cloning pipeline (14-dim teacher → 2-dim student), CKL compliance validation |
| `runtime/module2_policy_plan.py` | NEW: `build_rl_weights_from_arrays()` supporting distillation output |
| `qcraft_fpga_bridge/app.py` | NEW: Experience drain batch endpoint + buffer status endpoint |

### 14.3 Known Gaps (Future Work)

| Gap | Priority | Description |
|-----|----------|-------------|
| ε measurement procedure | Medium | No automated noise strength estimation; ε set from config not measured |
| C derivation from code | Low | Robustness constant C not computed from code distance d |
| U_{j,k} runtime loading | Low | Hardcoded per code_family; future: config-register-loaded unitary tables |
| Module 1 cloud push | Blocked | "NOT READY" per FPGA Integration Plan (April 2026) |
| Formal RTL verification | Medium | SVA coverage targets not yet defined |
| Cloud policy A/B testing | Low | Shadow bank supports it; no orchestration code yet |

---

## Appendix A: Register Address Map (Policy-Related)

### A.1 Module 2 RL Policy Weights (Shadow + Active)

| Address | Name | R/W | Description |
|---------|------|-----|-------------|
| 0x50–0x5F | `ADDR_WEIGHT0`–`ADDR_WEIGHT15` | RW | Hidden layer weights (int8) — shadow bank |
| 0x60–0x67 | `ADDR_BIAS0`–`ADDR_BIAS7` | RW | Hidden + output layer biases (int16) — shadow bank |
| 0x68–0x7F | `ADDR_OWEIGHT0`–`ADDR_OWEIGHT31` | RW | Output layer weights (int8) — shadow bank |
| 0x80 | `ADDR_POLICY_CTRL` | RW | [0]=swap_trigger, [1]=active_bank_sel |

### A.2 Module 2 TDAQEC Config Registers

| Address | Name | TDAQEC Connection |
|---------|------|-------------------|
| 0x8C | `ADDR_SPECTRAL_GAP_CONFIG` | Liouvillian calibrator config (Thm 3) |
| 0x8D | `ADDR_LIOUVILLIAN_CTRL` | Spectral gap estimation FSM control |
| 0x8E | `ADDR_CKL_ROBUSTNESS_THR` | Robustness threshold Q8.8 (Thm 4) |
| 0x8F | `ADDR_CKL_MONITOR_CTRL` | CKL monitor control |
| 0x90–0x93 | `ADDR_HANDOFF_*` | Module 1↔2 handoff registers |

---

## Appendix B: Cross-References

| Document | Relevant Sections |
|----------|------------------|
| TSD_02 | §4.A (Policy Push API), §4.B (Latency Budget), §4.C (FITL Status) |
| TSD_05 | §9.5 (Cloud Policy Service), §10.4 (Experience Format Mapping) |
| TSD_06 | §14 (RL Engine), §16 (Reward), §20 (Jump Operators), §23 (RTL Additions), §24 (Cloud RL Architecture) |
| TSD_08 | §26.3 (Register Map), §27.A (Formal Verification Plan) |
| CLOUD_RL_AGENT_ARCHITECTURE_PLAN.md | Complete architecture design document |
| TDAQEC_WORKFLOW_ALIGNMENT_PLAN.md | Phase 5 (G12 items) |