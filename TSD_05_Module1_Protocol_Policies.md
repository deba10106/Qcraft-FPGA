Here is **TSD Part 5** covering the Module 1 communication protocol and policy/LUT/FSM lifecycle.

---

## **TSD_05_Module1_Protocol_Policies.md**

```markdown
## 8. Desktop-FPGA Communication Protocol (Module 1 Focus)

### 8.1 Control-Plane vs Data-Plane Channels

Module 1 uses two logical channels between QCraft-Desktop and Qcraft-FPGA:

- **Control Plane (CP):**
  - Low-rate, high-reliability
  - Used for: circuit deployment, LUT/FSM upload, policy updates, configuration
  - Transport: PCIe (BAR-mapped registers + DMA) or TCP over 10/40GbE

- **Data Plane (DP):**
  - High-rate, streaming
  - Used for: telemetry, syndrome samples (optional), performance counters
  - Transport: PCIe DMA rings or UDP over 10/40GbE

```mermaid
flowchart LR
    DESK[QCraft-Desktop] -->|Control Plane| CP[Control Endpoint]
    DESK -->|Data Plane| DP[Telemetry Endpoint]
    
    CP --> M1[Module 1 Core]
    M1 --> DP
```

### 8.2 Control-Plane Message Set (Module 1)

All messages are length-prefixed binary frames with a small, fixed header:

```c
typedef struct {
    uint16_t  msg_type;      // MessageType enum
    uint16_t  version;       // Protocol version
    uint32_t  length_bytes;  // Payload length (excl. header)
    uint64_t  seq_id;        // Monotonic sequence number
} MsgHeader;
```

**Core Message Types:**

| **Type ID** | **Name**              | **Direction**     | **Purpose**                           |
|-------------|-----------------------|-------------------|---------------------------------------|
| 0x0001      | CIRCUIT_DEPLOY        | Desktop → FPGA    | Deploy FT circuit & code spaces       |
| 0x0002      | LUT_UPDATE            | Desktop → FPGA    | Upload/modify LUTs for Module 1       |
| 0x0003      | FSM_UPDATE            | Desktop → FPGA    | Upload QEC FSMs                       |
| 0x0004      | POLICY_UPDATE         | Desktop → FPGA    | Upload ML decoder policies            |
| 0x0005      | CONFIG_UPDATE         | Desktop → FPGA    | Low-level configuration parameters    |
| 0x0006      | MODULE_CONTROL        | Desktop → FPGA    | Start/stop/pause Module 1             |
| 0x0007      | STATUS_QUERY          | Desktop ↔ FPGA    | Health/status checks                  |
| 0x0008      | ERROR_REPORT          | FPGA → Desktop    | Critical/latched error events         |

**Timing Constraints:**
- CIRCUIT_DEPLOY, LUT_UPDATE, FSM_UPDATE, POLICY_UPDATE:
  - Non-real-time, may take ms
  - Must complete before `MODULE_CONTROL(start)` is accepted
- MODULE_CONTROL (start/stop/pause/resume):
  - Must be acknowledged within **< 10 μs**
  - Start/stop aligned to QEC-round boundaries

### 8.3 CIRCUIT_DEPLOY Payload (Module 1 View)

Module 1 only needs the **classical view** of the FT circuit:

```python
{
    "circuit_id": "uuid-v4",
    "version": 1,
    "code_family": "surface_code|qldpc|repetition|css_custom",
    "code_distance": 5,
    "logical_qubits": 10,
    "module1": {
        "enabled": true,
        "qec_rounds": {
            "total_rounds": 10,
            "round_duration_ns": 10000
        },
        "stabilizer_schedule": [
            {
                "round_index": 0,
                "stabilizers": ["S1", "S2", "S3", "S4"]
            },
            ...
        ],
        "syndrome_layout": {
            "num_stabilizers": 32,
            "mapping": {
                "S1": {"channel": 0, "threshold": 0.8},
                "S2": {"channel": 1, "threshold": 0.85},
                ...
            }
        }
    }
}
```

### 8.4 LUT_UPDATE Payload

```python
{
    "lut_id": "uuid",
    "code_space_id": "cs_surface_d5",
    "version": 3,
    "code_distance": 5,
    "syndrome_bits": 32,
    "correction_bits": 32,
    "mode": "REPLACE|INCREMENTAL|DELETE",
    "entries": [
        {
            "syndrome": "01001100...",  # bitstring
            "correction": "00010000...", # bitstring
            "confidence": 0.98
        },
        ...
    ],
    "checksum": "hex-crc64"
}
```

**FPGA-Side Behavior:**

- REPLACE:
  - Reject if Module 1 is running with this LUT (must pause or wait for round boundary)
- INCREMENTAL:
  - Safe to apply mid-run; only affects future lookups
- DELETE:
  - Marks entries as invalid; subsequent hits fall back to ML

The same schema is used for multiple LUTs:
- Different **code_spaces** (distances, layouts)
- Different operating regimes (e.g. high-noise vs low-noise LUTs)

### 8.5 FSM_UPDATE Payload (QEC Control FSM)

```yaml
fsm_id: "surface_code_d5_standard"
version: 1
initial_state: "IDLE"
error_state: "FAULT"

states:
  - name: "IDLE"
    actions: ["wait_trigger"]
  
  - name: "MEASURE"
    actions: ["trigger_readout", "start_timer"]
  
  - name: "DECODE"
    actions: ["run_decoder", "log_syndrome"]
  
  - name: "APPLY_CORRECTIONS"
    actions: ["apply_corrections", "update_history"]
  
  - name: "FAULT"
    actions: ["halt_qec", "raise_alarm"]

transitions:
  - from: "IDLE"
    to: "MEASURE"
    condition: "qec_cycle_trigger"
  
  - from: "MEASURE"
    to: "DECODE"
    condition: "measurements_complete && !timeout"
  
  - from: "DECODE"
    to: "APPLY_CORRECTIONS"
    condition: "decoder_success"
  
  - from: "DECODE"
    to: "FAULT"
    condition: "decoder_failure"
  
  - from: "APPLY_CORRECTIONS"
    to: "IDLE"
    condition: "round_complete"
```

FPGA compiles this into:
- A compact state table (state ID, action bitmap)
- A condition-evaluator block wired to hardware events

### 8.6 Security & Access Control

The control and data planes may run over PCIe or Ethernet and **must** support secure deployment options:

- **Transport Security:**
  - PCIe: trusted in-rack deployment with physical access control.
  - Ethernet: recommended to run over VPN/IPsec or TLS-secured TCP where possible.
- **Authentication & Authorization (Desktop-side):**
  - Only authorized services may issue `CIRCUIT_DEPLOY`, `POLICY_UPDATE`, and `CONFIG_UPDATE`.
  - Operational tooling may restrict `MODULE_CONTROL` (start/stop/pause) to specific roles.

For deployments integrated with Qubec/QICK or cloud lab infrastructure, it is expected that:

- Endpoint authentication (e.g., mTLS or signed tokens) is handled by the surrounding control stack.
- Qcraft-FPGA enforces a minimal safety policy:
  - Reject malformed or unauthenticated control-plane frames when a secure mode is enabled.
  - Never execute `CONFIG_UPDATE` or `POLICY_UPDATE` without checksum and version validation.

---

## 9. Policy Update Mechanism (Module 1)

### 9.1 Policy Objects & Versioning

Module 1 uses three policy objects, each versioned independently:

1. **LUT Policy** (fast path)
   - Defines:
     - Active LUT IDs per code space
     - Thresholds for LUT vs ML selection
   - Example:
     ```yaml
     lut_policy:
       active_lut: "lut_surface_d5_v3"
       low_weight_threshold: 3
       high_confidence_threshold: 0.95
     ```

2. **ML Decoder Policy** (adaptive path)
   - Defines:
     - Active ML model ID
     - Feature set, input normalization
     - Inference timeout and fallback behavior
   - Example:
     ```yaml
     ml_policy:
       model_id: "ml_surface_d5_v7"
       max_latency_ns: 1200
       use_history_window: 16
       min_confidence_for_use: 0.6
     ```

3. **FSM/QEC Policy** (control logic)
   - Defines:
     - FSM ID
     - How often to run QEC cycles
     - Which module (1 vs 2) is primary in each phase

Each policy object carries:

```yaml
metadata:
  policy_id: "uuid"
  version: 7
  created_at: "2026-01-16T15:00:00Z"
  created_by: "qcraft-desktop"
  description: "Surface code d=5, calibrated for device X"
```

### 9.2 Hot-Swap Procedure

**High-Level Sequence:**

1. Desktop sends `POLICY_UPDATE_PREPARE(policy_id, type)`
2. FPGA checks:
   - Buffer availability
   - Policy type and compatibility
3. Desktop streams policy data in fixed-size chunks
4. FPGA validates checksum and structure
5. Desktop sends `POLICY_ACTIVATE(policy_id)`
6. FPGA:
   - Waits for end-of-round boundary
   - Atomically swaps policy pointer
   - Keeps old policy for rollback window
7. FPGA sends `POLICY_UPDATE_COMPLETE` with status

**Timing:**
- Policy data transfer: ms-scale (non-real-time)
- Activation: bounded by 1 QEC cycle (e.g. 10 μs)
- No mid-round policy changes allowed

### 9.3 Update Triggers (Desktop-Side)

QCraft-Desktop decides to update policies when:

1. **Performance Degradation**
   - Observed logical error rate > target threshold
   - E.g. target = 1e-4, measured = 3e-4 across last N circuits

2. **LUT Miss Rate High**
   - Fraction of syndromes not found in LUT > 20%
   - Indication of new error patterns or drift

3. **Hardware Drift**
   - Calibration indicates drift in T1/T2 or readout fidelity
   - Noise model updated, requiring new LUT/ML training

4. **Scheduled Retraining**
   - Periodic retraining every N runs or weekly
   - Used in lab automation pipelines

5. **Manual Override**
   - User explicitly selects different policy from GUI
   - Immediate (next-round) activation after safe checks

### 9.4 Consistency Guarantees

To avoid inconsistent or mixed policies:

- **Atomic Policy Set:**
  - A `PolicyBundle` groups LUT, ML, and FSM policies
  - Either the entire bundle is active or none of it is
  - Prevents mismatched LUT/ML pairs

```yaml
policy_bundle:
  bundle_id: "pb_surface_d5_bundle_v3"
  lut_policy_id: "lut_surface_d5_v3"
  ml_policy_id: "ml_surface_d5_v7"
  fsm_policy_id: "fsm_surface_d5_v2"
```

### 9.5 Deployment Roles: Desktop vs Cloud Policy Service vs FPGA

In early prototypes, the **Desktop application** both:

- Acts as the user-facing UI and experiment launcher, and
- Directly drives `CIRCUIT_DEPLOY`, `LUT_UPDATE`, `FSM_UPDATE`, and `POLICY_UPDATE` messages to the FPGA.

However, in production deployments the following **problem** arises:

- Circuit execution is often **queued** (submitted now, executed later).
- The user’s Desktop may be **closed, suspended, or disconnected** while jobs are waiting in the queue or actively running.
- If policy adaptation (e.g., updated LUTs, UF edge sets, ML policies) depends on a live Desktop process, then:
  - Policy updates stop as soon as the Desktop goes offline.
  - Long-running experiments cannot benefit from drift-aware or performance-aware policy refinement.
  - There is no always-on component responsible for monitoring Module 1 performance and pushing improved policies.

To address this, we distinguish **three roles**:

1. **Desktop (Client / Experiment Authoring):**
   - Reads local YAML configuration such as `configs/module1_firmware.yaml`.
   - Chooses **which decoder stack** to use for Module 1 (e.g., `builtin | lut | ml | uf`).
   - Packages an initial **PolicyBundle** (LUT policy, ML policy, FSM/QEC policy, UF edge configuration) as part of `CIRCUIT_DEPLOY`.
   - Submits jobs and their initial policy contracts to the orchestration layer.

2. **Cloud Policy Service (Always-Online, GPU-Capable):**
   - Lives in the lab/cloud infrastructure, **always connected** to the QPU controller / FPGA.
   - Has access to:
     - Circuit metadata (from `CIRCUIT_DEPLOY` and job packages).
     - Telemetry and syndrome statistics (from the Module 1 data plane and aggregated logs).
     - Model weights, LUT banks, and UF edge graphs stored in a **policy registry**.
   - Responsibilities:
     - Monitor logical error rate, LUT miss rate, and drift indicators (Section 9.2/9.3).
     - Train or select updated decoder policies (e.g., retrain ML models, recompute LUTs, reconfigure UF edge RAM layouts).
     - Issue `POLICY_UPDATE`, `LUT_UPDATE`, and `FSM_UPDATE` messages to the FPGA while respecting the hot-swap rules.
   - May use GPUs/accelerators for training and inference, but only **publishes compact policy artifacts** to FPGA.

3. **FPGA (Module 1 Firmware):**
   - Implements the **fixed, real-time decoding and control pipeline**:
     - Syndrome extractor → decoder engine (LUT / ML / hierarchical UF) → feedback controller.
   - Exposes a small, stable configuration surface:
     - Control-plane register bank (e.g., `m1_ctrl_telemetry.sv`).
     - Policy upload paths (LUT tables, UF edge RAM contents, FSM tables).
   - Does **not** perform heavy training or large-scale optimization; all such work occurs in the cloud policy service.

#### 9.5.1 Parameter Ownership and Lifetimes (Module 1)

Using the `module1_firmware` YAML schema as an example, parameters are partitioned as follows:

- **Desktop-chosen at job submission (per-circuit, relatively static):**
  - `module1_firmware.enabled`
  - `module1_firmware.pipeline.active_decoder` (e.g., `builtin | lut | ml | uf`)
  - `module1_firmware.decoder_engine.mode` and `fallback_order`
  - High-level experiment flags: `apply_corrections`, `dry_run_mode`, `telemetry_enabled`
  - Initial decoder selection details:
    - `lut_decoder.lut_bank_id`
    - `ml_decoder.model_id`, `confidence_threshold`
    - `uf_decoder.max_passes`, `uf_decoder.max_edges`

- **Cloud policy service–managed (adaptive, updated over time):**
  - Concrete **LUT contents** (entries and confidence scores) used by Module 1 LUT decoder.
  - Concrete **UF edge RAM contents** (graph structure and hierarchy) for the hierarchical union-find decoder.
  - ML model weights, normalization settings, and metadata referenced by `ml_decoder.model_id`.
  - Policy bundle versioning and promotion/rollback workflows (Section 9.1 / 9.2 / 9.4).

- **FPGA-local (compile-time or slow-changing hardware limits):**
  - Maximum number of stabilizers, correction width, and UF edge RAM depth.
  - Tight real-time constraints and hardware resource usage.

In the **initial implementation**, QCraft-Desktop may temporarily act as the **cloud policy service** itself:

- It remains connected to the FPGA for the duration of the experiment.
- It periodically evaluates telemetry, re-computes or fetches updated policies, and issues `*_UPDATE` messages.
- The architecture and YAML schema are designed so this behavior can later be **lifted into a separate cloud service** without changing the Module 1 firmware interface.

- **Version Tagging:**
  - Every syndrome, correction, and telemetry record carries:
    - `active_policy_bundle_id`
    - `lut_policy_version`
    - `ml_policy_version`
    - `fsm_policy_version`

- **Rollback:**
  - FPGA retains previous bundle for a configurable window (e.g. 10 s)
  - Desktop can issue `POLICY_ROLLBACK(previous_bundle_id)` if:
    - Regression detected
    - User cancels experiment

### 9.5 Telemetry for Policy Evaluation

Module 1 streams telemetry to Desktop for continuous evaluation:

```python
{
  "timestamp_ns": 1234567890,
  "module": "module1",
  "circuit_id": "uuid",
  "round_index": 42,
  "policy_bundle_id": "pb_surface_d5_bundle_v3",
  "metrics": {
    "syndrome_weight": 3,
    "lut_hit": true,
    "ml_invoked": false,
    "decoder_confidence": 0.97,
    "decoder_latency_ns": 180,
    "total_latency_ns": 450,
    "post_correction_syndrome_weight": 0
  }
}
```

Desktop uses this stream to:
- Re-estimate logical error rates
- Compare candidate policies offline
- Decide next LUT/ML/FSM updates

---

## 10. RL Training & Policy Lifecycle (Module 1 & 2)

### 10.1 Experience Collection on FPGA

Both Module 1 (decoder policies) and Module 2 (cooling policies) log **experience tuples** to support offline/online RL training on QCraft-Desktop.

```c
typedef struct {
    uint64_t timestamp_ns;
    uint16_t module_id;     // 1 = M1, 2 = M2
    uint16_t code_space_id;
    uint32_t episode_id;

    // Encoded state features (post-encoding)
    uint8_t  state[64];

    // Action taken by active policy
    uint8_t  action[16];

    // Reward proxy (e.g., negative logical error, power penalty)
    float    reward;

    // Optional: next-state summary for n-step RL
    uint8_t  next_state[64];

    // Policy & bundle version for provenance
    uint64_t policy_bundle_id;
    uint32_t policy_version;
} ExperienceRecord;
```

Records are **buffered on FPGA** (via the Experience Buffer Module) and periodically:

- Flushed to Desktop via telemetry, or
- Sampled by Desktop on demand.

### 10.2 Training Pipeline on QCraft-Desktop

Training is performed **off-device** using QCraft-Desktop’s ML/RL stack:

1. **Data Ingestion**
   - Collect ExperienceRecord batches from multiple experiments/devices.
   - Filter by code_space_id, noise regime, hardware revision.

2. **Training**
   - Apply RL algorithms (e.g., DQN, PPO, SAC) depending on module:
     - Module 1: decoder policy to minimize logical error rate and latency.
     - Module 2: cooling policy to balance defect suppression vs power.

3. **Evaluation**
   - Simulate candidate policies on DigitalTwinQPU and logged trajectories.
   - Compute KPIs: logical error rate, power, stability margins.

4. **Packaging**
   - Export quantized INT8 models + metadata as PolicyBundle objects ready for FPGA.

### 10.3 Shadow Policies & A/B Testing

To avoid promoting bad policies, Qcraft-FPGA supports **shadow policy evaluation**:

- **Active Policy**: controls actual corrections/cooling.
- **Shadow Policy**: sees the same state stream but does not control hardware.

Example bundle:

```yaml
policy_bundle:
  bundle_id: "pb_surface_d5_bundle_v4"
  active:
    lut_policy_id: "lut_surface_d5_v3"
    ml_policy_id:  "ml_surface_d5_v8"
    cooling_policy_id: "cool_surface_d5_balanced_v2"
  shadow:
    ml_policy_id:  "ml_surface_d5_candidate_v9"
    cooling_policy_id: "cool_surface_d5_candidate_v3"
```

FPGA logs comparative metrics so Desktop can decide whether to **promote** the shadow policy to active or discard it.

### 10.4 Promotion & Rollback Workflow

1. Train & validate candidate policy on Desktop.
2. Deploy as shadow in a new bundle.
3. Run A/B comparison for N experiments.
4. If candidate outperforms active with sufficient margin:
   - Promote by sending a new bundle with candidate as active.
5. If candidate underperforms:
   - Remove candidate from registry or retrain.
6. On unexpected regressions:
   - Use `POLICY_ROLLBACK(previous_bundle_id)` to revert quickly.

### 10.5 Policy Registry & Retention

QCraft-Desktop maintains a **model registry** for decoder and cooling policies:

```yaml
policy_registry:
  bundles:
    - bundle_id: "pb_surface_d5_bundle_v3"
      created_at: "2026-01-16T15:00:00Z"
      status: "active"   # active | shadow | deprecated
      tags: ["surface_d5", "balanced"]
    - bundle_id: "pb_surface_d5_bundle_v2"
      created_at: "2026-01-10T11:00:00Z"
      status: "deprecated"
      tags: ["fallback"]

  retention:
    max_bundles_per_code_space: 10
    min_fallback_bundles: 1
```

Policies are never deleted on-device; instead they are:

- Marked **active**: used for live control.
- Marked **shadow**: evaluated but not controlling hardware.
- Marked **deprecated**: retained for forensic/rollback purposes only.

Desktop enforces retention by pruning old bundles from the registry and distributing only the required set to Qcraft-FPGA.

### 10.6 Automated Evaluation & Scheduling

MLOps logic on Desktop runs scheduled evaluation jobs:

```yaml
auto_eval:
  cron: "0 2 * * *"   # daily at 02:00 local
  metrics:
    - name: "logical_error_rate"
      horizon_rounds: 100000
    - name: "latency_p99"
      horizon_rounds: 100000
    - name: "cooling_power_fraction"
      horizon_rounds: 100000

  promotion_policy:
    min_relative_improvement: 0.2   # 20% better LER
    max_latency_increase: 0.1       # ≤ 10% slower
```

Workflow:

1. At scheduled times, Desktop replays recent experiment logs against **candidate** policies.
2. It computes LER, latency, and power metrics for active vs candidate.
3. If candidates meet promotion criteria, they are:
   - Tagged as `shadow` → `active` in the registry.
   - Deployed in the next `POLICY_UPDATE` cycle.
4. If not, candidates are either retrained or deprecated.

---

## 11. TDAQEC Workflow Alignment Additions

### 11.1 Module 1↔2 Handoff Protocol (G4)

Module 1 (QEC decoder) and Module 2 (TDAQEC cooling) operate in a mutually exclusive, sequential mode with an explicit handoff protocol:

**Handoff FSM States:**
- `COOLING_ONLY`: Module 2 (cooling) active, Module 1 idle
- `HANDOFF_TO_DQEC`: Transitioning from cooling to decoding; Module 2 deasserts `m2_active`, Module 1 asserts `m1_active`
- `DQEC_ACTIVE`: Module 1 (decoder) actively correcting; Module 2 paused
- `HANDOFF_TO_COOLING`: Transitioning back to cooling; Module 1 deasserts `m1_active`

**Signals:**
| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `m1_active_o` | Top → Host | 1 | Module 1 is currently active |
| `m2_active_o` | Top → Host | 1 | Module 2 is currently active |
| `handoff_req_o` | Top → Host | 1 | Handoff request pulse |
| `handoff_ack_i` | Host → Top | 1 | Handoff acknowledgement |

**Config register addresses (Module 2 config_regs):**
| Address | Name | Access | Description |
|---------|------|--------|-------------|
| 0x92 | ADDR_HANDOFF_CTRL | RW | bit 0: handoff_req pulse, bit 1: ack |
| 0x93 | ADDR_MODULE_ACTIVE | RO | bit 0: m1_active, bit 1: m2_active |

### 11.2 QEC FSM States (G7)

The `module1_qec_fsm.sv` implements a 7-state FSM:

```
IDLE → MEASURE_X → DECODE_X → APPLY_X_CORR → MEASURE_Z → DECODE_Z → APPLY_Z_CORR → IDLE
```

Each state has a per-phase timeout. If a state exceeds its timeout, `qec_fault_o` is asserted and the FSM returns to `IDLE`. The FSM also outputs `handoff_req_o` on state transitions requiring Module 2 cooperation.

### 11.3 Spectral Gap & Robustness Monitoring (G5/G6)

Config register addresses:
| Address | Name | Access | Description |
|---------|------|--------|-------------|
| 0x8C | ADDR_GAP_MEASURE_START | RW | Write 1 to trigger spectral gap measurement |
| 0x8D | ADDR_SPECTRAL_GAP | RO | Estimated spectral gap (Q8.8 fixed-point) |
| 0x8E | ADDR_GAP_VALID | RO | bit 0 = measurement valid |
| 0x8F | ADDR_EPSILON | RW | Measured noise strength ε (Q8.8) |
| 0x90 | ADDR_LEAKAGE_DEVIATION | RO | Actual vs expected leakage deviation (Q8.8) |
| 0x91 | ADDR_ROBUSTNESS_STATUS | RO | bit 0 = robustness violation |

**Spectral Gap Estimation (G5):** Collects 4 V(t) samples post-calibration perturbation, fits exponential decay via Padé approximant for ln(r). Outputs `spectral_gap_est_o[15:0]` in Q8.8 format. Best-effort online estimator; for precise values, use TDAQEC-Sim offline precomputed lookup tables indexed by (γ_cool, d, noise_model).

**Robustness Monitor (G6):** Compares expected leakage C·ε/γ against actual V/N_stabs. Flag `robustness_violation_o` asserted when deviation exceeds 2σ threshold (threshold = 128 in Q8.8 = 0.5 in real units). This implements TDAQEC2 Theorem 4 perturbative robustness bound.

### 11.4 Shadow Policy Evaluation (G11)

The `decoder_engine.sv` supports online A/B testing of ML decoder policies without swapping the active bank:

**New ports on `decoder_engine.sv`:**
- `evaluate_shadow_i`: When HIGH, the main correction output uses the shadow bank's inference result
- `shadow_correction_o[CORR_WIDTH-1:0]`: Always-available shadow bank correction output
- `shadow_confidence_o[15:0]`: Always-available shadow bank confidence score

This allows comparing active vs shadow policy quality in real time, enabling data-driven promotion decisions per the policy lifecycle described in Section 10.

### 11.5 Cloud Policy Service — Current Reality and Migration Roadmap

**Current Implementation (2026-04):**

The "Cloud Policy Service" described in Section 9.5 is currently implemented as the **`qcraft-fpga-bridge`** on-premise agent, NOT as a cloud-hosted microservice. The deployment path is:

1. Cloud training (`module2_rl/` PPO pipeline) → policy bundle JSON
2. Policy bundle transferred to on-premise host
3. `deploy_policy_bundle.py` → `Module2FpgaClient.apply_plan()` → AXI-Lite → `config_regs`

For Module 1, the Cloud Policy Service is **NOT READY** — FPGA Integration Plan (April 2026) explicitly states this. Module 1 policy push is currently Desktop-only via `Module1FpgaClient`.

**Migration Roadmap:**

| Phase | Module 2 (Cooling) | Module 1 (Decoder) |
|-------|-------------------|---------------------|
| Phase 0 (Current) | On-prem `qcraft-fpga-bridge` agent | Desktop `Module1FpgaClient` only |
| Phase 1 | Cloud PPO training → bundle → on-prem deploy | Cloud Surface Code training → LUT update via Desktop |
| Phase 2 | Cloud telemetry → automatic retraining loop | Cloud ML weight push via `qcraft-fpga-bridge` |
| Phase 3 | Full Cloud Policy Service (always-online, GPU-backed) | Full Cloud Policy Service with shadow bank A/B testing |

### 11.6 Experience Record Format — RTL-to-Cloud Mapping

**RTL Format (experience_buffer.sv):**
- `wr_state_i[63:0]`: Packed as `{v_total[31:0], 24'b0, defect_count[7:0]}`
- `wr_action_i[3:0]`: 4-bit discrete action (16 cooling levels)
- `wr_reward_i[15:0]`: Signed Q8.8 reward
- `wr_next_state_i[63:0]`: Same format as state
- `wr_done_i`: Episode termination flag

**Cloud Format (ExperienceRecord):**

```python
class ExperienceRecord:
    timestamp: float
    module_id: int          # 1=M1, 2=M2
    code_space_id: str      # "surface_d5", "qldpc_d7"
    episode_id: str
    state: list[float]      # 8-dim (FPGA) → 14-dim (cloud, with TDAQEC2 features)
    action: int             # 0-15 discrete
    reward: float           # Cloud reward (TDAQEC2-derived)
    next_state: list[float]
    policy_bundle_id: str
    policy_version: int
```

**Expansion mapping (FPGA 8-dim → Cloud 14-dim):**
- Indices 0-7: Direct copy from FPGA state
- Index 8 (`spectral_gap_est_norm`): Populated from config_regs `ADDR_SPECTRAL_GAP` (0x8D)
- Index 9 (`leakage_deviation_norm`): Populated from config_regs `ADDR_LEAKAGE_DEVIATION` (0x90)
- Index 10 (`robustness_violation`): Populated from config_regs `ADDR_ROBUSTNESS_STATUS` (0x91) bit 0
- Index 11 (`tau_fb_norm`): Populated from cooling_rate_calculator computed threshold
- Index 12 (`gamma_cool_norm`): Populated from telemetry `gamma_phys` data
- Index 13 (`power_consumed_norm`): Populated from telemetry `total_power` data

FPGA experience records are expanded to 14-dim by the FPGA bridge before uploading to the cloud replay buffer.

---
