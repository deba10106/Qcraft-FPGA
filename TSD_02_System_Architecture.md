## 2. System Architecture

### 2.1 Qcraft-FPGA System Overview

```mermaid
flowchart TB
    subgraph DESKTOP["QCraft-Desktop"]
        direction TB
        COMPILER[Circuit Compiler<br/>& Optimizer]
        MLTRAINING[ML Policy<br/>Training]
        CODESEL[Code Selection<br/>& Mapping]
        CONFIG[Configuration<br/>Manager]
        TELEMETRY[Telemetry<br/>Analysis]
    end
    
    subgraph FPGASYS["Qcraft-FPGA System"]
        direction TB
        
        subgraph COMMS["Desktop Interface"]
            PCIE[PCIe/Ethernet<br/>Interface]
            LUTMGR[LUT Manager]
            FSMMGR[FSM Manager]
            POLICYMGR[Policy Manager]
        end
        
        subgraph MODULE1["Module 1: Syndrome-Decoder-Feedback"]
            direction TB
            SYNDEXT[Syndrome<br/>Extraction]
            DECODER[Real-Time<br/>Decoder]
            FEEDBACK[Feedback<br/>Controller]
            LUTENG[LUT Engine]
        end
        
        subgraph MODULE2["Module 2: Qcraft-AC (TDAQEC)"]
            direction TB
            SYNDMON[Syndrome<br/>Monitor]
            COOLING[Cooling Rate<br/>Controller]
            LIOUV[Liouvillian<br/>Engine]
            RLPOLICY[RL Policy<br/>Network]
        end
        
        subgraph CONTROL["Mode Control & Arbiter"]
            MODESEL[Mode Selector]
            SCHEDULER[QEC Scheduler]
            ARBITER[Resource Arbiter]
        end
        
        subgraph DSP["Signal Processing"]
            ADC_IF[ADC Interface]
            DDC[Digital Down-<br/>conversion]
            FILT[Matched Filters]
            DAC_IF[DAC Interface]
        end
    end
    
    subgraph QUANTUM["Quantum Hardware"]
        QPU[Quantum<br/>Processor]
        READOUT[Readout<br/>Resonators]
        DRIVES[Control<br/>Drives]
    end
    
    DESKTOP <-->|Circuit/Policy<br/>Updates| COMMS
    COMMS -->|Telemetry| DESKTOP
    COMMS --> MODULE1
    COMMS --> MODULE2
    MODULE1 <--> CONTROL
    MODULE2 <--> CONTROL
    CONTROL <--> DSP
    DSP <--> QUANTUM
```

### 2.2 Dual-Module Architecture

Qcraft-FPGA implements two complementary QEC modules:

**Module 1: Syndrome-Decoder-Feedback Loop**
- **Purpose**: Traditional measurement-based error correction
- **Operation**: Discrete syndrome measurements → decoding → correction feedback
- **Latency**: Sub-microsecond syndrome-to-correction
- **Use Case**: Primary QEC during logical gate operations
- **Desktop Input**: LUTs, FSMs, ML decoder policies, code specifications

**Module 2: Qcraft-AC (TDAQEC-Based)**
- **Purpose**: Autonomous continuous error suppression
- **Operation**: Syndrome-activated engineered dissipation (cooling)
- **Latency**: Sub-100ns cooling rate updates
- **Use Case**: Inter-cycle error suppression, correlated noise mitigation
- **Desktop Input**: Liouvillian parameters, cooling policies, jump operators

**Hybrid Operation Modes:**

1. **Sequential Mode** (Default)
   - Module 1 active during syndrome measurement rounds
   - Module 2 active between measurement cycles
   - Maximizes error suppression across entire circuit

2. **Primary-Backup Mode**
   - One module designated as primary QEC
   - Other provides secondary error suppression
   - Adaptive switching based on error rates

3. **Independent Mode**
   - Modules operate on different code spaces
   - Enables multi-code protection strategies
   - Useful for hierarchical concatenated codes

### 2.3 QCraft-Desktop Integration Architecture

```mermaid
sequenceDiagram
    participant Desktop as QCraft-Desktop
    participant FPGA as Qcraft-FPGA
    participant QPU as Quantum Hardware
    
    Desktop->>FPGA: 1. Deploy FT Circuit
    Desktop->>FPGA: 2. Upload LUTs/FSMs
    Desktop->>FPGA: 3. Update Policies
    FPGA->>FPGA: 4. Initialize Modules
    
    loop QEC Cycles
        FPGA->>QPU: 5. Execute Syndrome Measurement
        QPU->>FPGA: 6. Return Measurement Results
        
        alt Module 1 Active
            FPGA->>FPGA: 7. Decode Syndrome (LUT/ML)
            FPGA->>QPU: 8. Apply Corrections
        end
        
        alt Module 2 Active (Inter-cycle)
            FPGA->>FPGA: 9. Monitor Syndrome Defects
            FPGA->>QPU: 10. Apply Cooling Drives
        end
        
        FPGA->>Desktop: 11. Send Telemetry
    end
    
    Desktop->>Desktop: 12. Analyze Performance
    Desktop->>FPGA: 13. Update Policies (if needed)
```

### 2.4 System States

```mermaid
stateDiagram-v2
    [*] --> INIT: Power On
    
    INIT --> CALIBRATION: Config Loaded
    CALIBRATION --> IDLE: Cal Complete
    
    IDLE --> LOADING: Circuit Received
    LOADING --> READY: LUTs/Policies Loaded
    
    READY --> RUNNING: Start Command
    
    state RUNNING {
        [*] --> MODULE1_ACTIVE: Measurement Phase
        MODULE1_ACTIVE --> MODULE2_ACTIVE: Inter-Cycle
        MODULE2_ACTIVE --> MODULE1_ACTIVE: Next Measurement
        
        MODULE1_ACTIVE --> POLICY_UPDATE: New Policy
        MODULE2_ACTIVE --> POLICY_UPDATE: New Policy
        POLICY_UPDATE --> MODULE1_ACTIVE: Update Complete
    }
    
    RUNNING --> READY: Circuit Complete
    RUNNING --> ERROR: Fault Detected
    ERROR --> INIT: Reset
    
    READY --> IDLE: Unload Circuit
```

---

## 3. QCraft-Desktop Integration

### 3.1 Integration Overview

Qcraft-FPGA operates as a hardware accelerator for the QCraft-Desktop platform.

**Division of Responsibilities:**

| **Function** | **QCraft-Desktop** | **Qcraft-FPGA** |
|--------------|-------------------|-----------------|
| Circuit Compilation | ✓ Logical → FT transformation | ✗ Receives compiled circuits |
| Code Selection | ✓ RL-based QEC family selection | ✗ Executes selected code |
| Decoder Training | ✓ ML policy training (PyTorch) | ✗ Receives trained policies |
| LUT Generation | ✓ Precompute syndrome→correction | ✓ Fast LUT lookup |
| FSM Synthesis | ✓ Multi-round protocol design | ✓ FSM execution |
| Syndrome Measurement | ✗ Simulation only | ✓ Real hardware |
| Real-Time Decoding | ✗ Too slow (ms latency) | ✓ Sub-μs latency |
| Correction Feedback | ✗ Requires hardware control | ✓ Direct QPU interface |
| Telemetry Analysis | ✓ Performance optimization | ✓ Data collection |
| Policy Updates | ✓ Retrain based on telemetry | ✓ Hot-swap policies |

### 3.2 Communication Protocol

**Transport Layer:**
- **Primary**: PCIe Gen3/4 (high-bandwidth, low-latency for lab setups)
- **Secondary**: 10GbE/40GbE (networked deployments)
- **Fallback**: USB 3.2 (portable/development systems)

**Message Types:**

| **Message Type** | **Direction** | **Frequency** | **Size** | **Priority** |
|------------------|---------------|---------------|----------|--------------|
| `CIRCUIT_DEPLOY` | Desktop → FPGA | Per-circuit | 10-100 KB | High |
| `LUT_UPDATE` | Desktop → FPGA | 10-100 Hz | 1-10 KB | Medium |
| `FSM_UPDATE` | Desktop → FPGA | Per-circuit | 1-10 KB | Medium |
| `POLICY_UPDATE` | Desktop → FPGA | 1-10 Hz | 100KB-1MB | Medium |
| `CONFIG_UPDATE` | Desktop → FPGA | On-demand | < 1 KB | High |
| `TELEMETRY_STREAM` | FPGA → Desktop | 100-1000 Hz | < 1 KB/msg | Low |
| `SYNDROME_DATA` | FPGA → Desktop | Per measurement | 100-1000 bytes | Low |
| `ERROR_EVENT` | FPGA → Desktop | On-error | < 100 bytes | Critical |
| `STATUS_QUERY` | Desktop ↔ FPGA | 1-10 Hz | < 100 bytes | Low |

### 3.3 Policy Hot-Swap Protocol

```mermaid
sequenceDiagram
    participant D as Desktop
    participant F as FPGA
    
    D->>F: POLICY_UPDATE_PREPARE (new_policy_id)
    F->>D: ACK (ready, buffer_available)
    D->>F: POLICY_DATA (chunked transfer)
    F->>D: ACK (chunk received, checksum_ok)
    D->>F: POLICY_ACTIVATE (switch to new policy)
    F->>F: Atomic swap at round boundary
    F->>D: ACK (policy_active, old_policy_archived)
```

**Consistency Guarantees:**
- Policy updates occur at QEC round boundaries (never mid-round)
- Old policy retained for 10 seconds (rollback capability)
- All telemetry tagged with active policy version

---

## 4. Cloud Integration Architecture

### 4.1 TDQPU Architecture

> **Note**: The FPGA modules (Module 1 decoder + Module 2 TDAQEC cooling) are **internal components**
> of TDQPU (DigitalTwinQPU + Module 1 RTL + Module 2 RTL + qcraft-fpga-bridge on C6i VM). They are
> NOT a separate provider. The Qcraft-cloud provider name is `providerName='TDQPU'` for the combined
> deployment. `qcraft-fpga-bridge` (TDAQEC version) runs within the TDQPU C6i VM on port 8444.
> A separate `qcraft-fpga-bridge` (Qcraft-cloud version) exists for future physical FPGA deployments.

**Provider Dispatch Flow:**

Note: `fpga` and `fpga_controller` are **NOT** QPU providers. The FPGA modules (Module 1 + Module 2) are **internal components** of TDQPU. `ExecutionSimulator` raises `NotImplementedError` for both with guidance to use `digital_twin` (which resolves to TDQPU).

```
Qcraft Cloud ExecutionSimulator
│
├── if provider == 'ibm': → IBM Quantum SDK (sync)
├── elif provider == 'digital_twin': → DigitalTwinClient → TDQPU C6i VM (async + callback)
│   └── TDQPU internally uses Module 1 + Module 2 RTL via qcraft-fpga-bridge
├── elif provider in ('fpga', 'fpga_controller'): → NotImplementedError (use 'digital_twin' for TDQPU)
└── elif provider == 'local': → Aer.get_backend() (sync)
```

**FPGA Bridge (On-Prem Agent):**

The pip-installable package that runs on the FPGA host machine:
- FastAPI server on port 8444 (T2 HTTPS, default)
- Wraps existing `Module1FpgaClient` / `Module2FpgaClient` Protocol interfaces for AXI-Lite access
- Calls `POST /internal/executions/callback` to Spring Boot on job completion
- Provides `/health`, `/capabilities`, `/policy/push/{module}`, `/telemetry/{backendId}` endpoints
- DTQPU uses `FpgaBridgeClient` to push cooling policies for `/cooling/{session_id}/round/{n}`

**On-Prem Agent (`qcraft-fpga-bridge`):**

The pip-installable package that runs on the FPGA host machine:
- FastAPI server (T2 HTTPS, default)
- Optional gRPC server (T3 for low-latency)
- Wraps existing `Module1FpgaClient` / `Module2FpgaClient` Protocol interfaces for AXI-Lite access
- Calls `POST /internal/executions/callback` to Spring Boot on job completion
- Provides `/health`, `/capabilities`, `/policy/push/{module}`, `/telemetry/{backendId}` endpoints

### 4.2 Cloud-Managed FPGA Parameters

The following parameters can be pushed from Qcraft Cloud to the FPGA at runtime:

| Parameter | Register | Cloud-Push | Runtime-Changeable |
|-----------|----------|-----------|-------------------|
| Module enable (M1/M2) | `module_enable_reg` | Yes | Yes |
| Code distance (d) | `code_distance_reg` | Yes | Yes |
| N_STAB | `n_stab_reg` | Yes | Yes |
| Decoder mode | via config bus | Yes | Yes |
| ML weight bank | shadow/active | Yes | Yes |
| Safety thresholds | `safety_threshold_regs` | Yes | Yes |
| Telemetry destination | `telemetry_config_regs` | Yes | Yes |
| Clock periods | `clk_*_period_reg` | Yes | Yes |

### 4.3 Policy Hot-Swap (Cloud-Initiated)

Cloud can trigger atomic policy hot-swap via `FpgaBridgeClient.hot_swap_policy()`:

```
1. Cloud → POST /policy/push/{module} → agent (new policy written to shadow bank)
2. Cloud → POST /policy/hot-swap/{module} → agent (atomic shadow→active swap)
3. Agent → FPGA: atomic swap at round boundary (same protocol as Desktop, Section 3.3)
4. Agent → POST /internal/executions/callback → Spring Boot (completion)
```

### 4.4 Telemetry Streaming

FPGA streams telemetry to cloud via two mechanisms:
- **T2 (default)**: Agent polls FPGA telemetry registers, sends to cloud via `POST /internal/fpga/telemetry/ingest`
- **SSE**: Cloud subscribes to `GET /fpga/{deviceId}/telemetry/stream` via Spring Cloud Gateway → agent

### 4.5 FITL Mode (FPGA-in-the-Loop)

When DTQPU runs in `simulationMode = "hybrid"` or `"real_hardware"`:
1. DTQPU generates syndrome data from quantum circuit simulation
2. DTQPU sends syndrome to `qcraft-fpga-bridge` via HTTP
3. FPGA executes QEC decoding/cooling in real-time
4. Results returned to DTQPU for next simulation round

This uses the **same** `qcraft-fpga-bridge` HTTP API as cloud execution — no separate FITL protocol needed.

### 4.6 Backward Compatibility

The existing Desktop deployment (Section 3) remains fully supported. Cloud integration adds a new execution path without removing the existing local deployment option.

| Deployment | Transport | Use Case |
|-----------|-----------|----------|
| Desktop | PCIe/AXI-Lite direct | Local development, testing |
| Cloud (T2) | HTTPS REST + callback | General cloud deployment |
| Cloud (T3) | gRPC bidirectional | Real-time FITL, sub-100μs latency |
| FITL | HTTPS REST (DTQPU→bridge) | Hybrid simulation with real FPGA |

### 4.A Policy Push API Specification

Cloud-initiated policy deployment to FPGA follows a multi-step protocol via the `qcraft-fpga-bridge` on-prem agent.

**Authentication**: All policy endpoints require `X-API-Key` header. API keys are provisioned by Qcraft-backend and stored in `qcraft_fpga_bridge/config.py`.

**Endpoints:**

| Method | Path | Purpose | Request Body | Response |
|--------|------|---------|-------------|----------|
| `POST` | `/policy/push/module2` | Write shadow bank weights | `PolicyPushRequest` | `PolicyPushResponse` |
| `POST` | `/policy/hot-swap/module2` | Atomic shadow→active swap | `HotSwapRequest` | `HotSwapResponse` |
| `GET` | `/policy/status/module2` | Query active/shadow versions | — | `PolicyStatusResponse` |
| `POST` | `/policy/rollback/module2` | Swap back to previous policy | `RollbackRequest` | `RollbackResponse` |

**Schemas:**

```python
class PolicyPushRequest(BaseModel):
    bundle_id: str                      # e.g. "pb_surface_d5_cooling_v3"
    version: int                        # Monotonically increasing
    weights_hidden: list[int]           # 8 int8 weights (hidden layer)
    biases_hidden: list[int]           # 4 int16 biases (hidden layer)
    weights_output: list[int]          # 24 int8 weights (output layer)
    biases_output: list[int]           # 4 int16 biases (output layer)
    ckl_margin_q1_15: int = 0x2000     # CKL safety margin (default 0.25)
    robustness_threshold_q8_8: int = 0x0080  # Robustness limit (default 0.5)

class HotSwapRequest(BaseModel):
    bundle_id: str
    version: int
    activate_at_round_boundary: bool = True  # Always true for safety

class PolicyStatusResponse(BaseModel):
    active_bundle_id: str
    active_version: int
    shadow_bundle_id: str | None
    shadow_version: int | None
    last_swap_timestamp: str
    policy_uptime_cycles: int
```

**Versioning**: Policy versions are monotonically increasing integers. A push with version ≤ current version is rejected (409 Conflict).

**Consistency guarantee**: Shadow→active swap is atomic at the next QEC round boundary. Old policy is retained in shadow bank for 10 seconds (rollback window).

### 4.B End-to-End Latency Budget

**Cloud Training Completion → FPGA Active Policy:**

| Stage | Latency | Cumulative |
|-------|---------|-----------|
| PPO training completion | — | 0 (start) |
| Distillation (behavioral cloning) | ~2-5 min | 2-5 min |
| CKL compliance validation (100K steps) | ~5-15 min | 7-20 min |
| Quantization (int8/int16) | <1 min | 8-21 min |
| Policy bundle upload to S3 | <10s | 8-21 min |
| FPGA bridge fetch from S3 | <30s | 9-22 min |
| Shadow bank write (32 params via AXI-Lite) | ~1ms | 9-22 min |
| Round-boundary swap (atomic) | ≤1 QEC round (~10μs-1ms) | 9-22 min |
| Post-deploy telemetry verification (1000 rounds) | ~1-10s | 9-22 min |
| **Total (typical)** | | **~15-25 min** |

**Fast path** (pre-validated policy, no retraining): Distillation + validation skipped → **~1 min** total.

**Critical-path latency bottlenecks:**

1. CKL compliance validation (5-15 min) — parallelizable with distillation
2. S3 artifact transfer (~40s total) — can use direct push to bridge
3. Round-boundary swap — deterministic, ≤1 QEC round

### 4.C FITL Mode Implementation Status

**Current state**: DTQPU `simulationMode = "hybrid"` and `"real_hardware"` paths are **specified but not fully implemented** in Qcraft-backend.

| Component | Status | Gap |
|-----------|--------|-----|
| `ExecutionSimulator` dispatch to `digital_twin` | ✅ Implemented | Routes to TDQPU via `DigitalTwinClient` |
| `DigitalTwinClient` callback handling | ✅ Implemented | Async callback to Spring Boot |
| DTQPU → `qcraft-fpga-bridge` syndrome dispatch | ⚠️ Specified | No code implementing HTTP dispatch of syndrome data to bridge |
| Bridge → DTQPU result return | ⚠️ Specified | No code for QEC round result callback to DTQPU |
| `simulationMode = "hybrid"` flag | ✅ Defined | `ExecutionSimulator` recognizes mode string |
| `simulationMode = "real_hardware"` flag | ⚠️ Stub | Returns `NotImplementedError` (physical QPU not available) |

**Blocking issues**:

1. **Syndrome dispatch protocol**: DTQPU needs a client for `POST /fpga/syndrome/submit` to send per-round syndrome data to the FPGA bridge. This endpoint does not exist in `qcraft_fpga_bridge/app.py`.
2. **Result callback**: Bridge needs to call back to DTQPU (not just Spring Boot) with per-round QEC results.
3. **Session management**: FITL sessions need a session ID tying DTQPU simulation runs to FPGA bridge QEC contexts.

**Migration path**: Once the syndrome dispatch and result callback are implemented, FITL mode reuses the existing `qcraft-fpga-bridge` HTTP API. No separate protocol is needed (as noted in §4.5).
