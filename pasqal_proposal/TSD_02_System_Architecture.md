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
