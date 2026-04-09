

## **TSD_04_Module1_Decoder_Feedback.md**

```markdown
## 6. Real-Time Decoder Engine

### 6.1 Decoder Architecture

Module 1 implements a **two-path decoder** for optimal latency/accuracy tradeoff:

**Path 1: LUT Decoder (Fast Path)**
- Precomputed syndrome → correction mapping
- Hash table lookup, O(1) average case
- < 200 ns latency
- 80-90% hit rate for typical noise
- Updated frequently from Desktop (10-100 Hz)

**Path 2: ML Decoder (Adaptive Path)**
- Quantized neural network inference
- Handles rare, high-weight, correlated syndromes
- < 1 μs latency
- Trained offline on Desktop, deployed to FPGA
- Periodic policy updates (1-10 Hz)

```mermaid
flowchart LR
    SYND[Syndrome<br/>Input] --> SEL{Decoder<br/>Selector}
    
    SEL -->|Common Pattern| LUT[LUT Lookup<br/>< 200ns]
    SEL -->|Complex Pattern| ML[ML Inference<br/>< 1μs]
    
    LUT -->|Hit| CORR[Correction<br/>Output]
    LUT -->|Miss| ML
    ML --> CORR
    
    HIST[History<br/>Buffer] --> ML
    CONF[Confidence<br/>Estimator] --> SEL
```

### 6.2 LUT Decoder Specification

**Data Structure:**

```c
#define LUT_MAX_ENTRIES 65536  // Max 2^16 entries

struct LUT_Decoder {
    uint32_t magic;              // 0x4C555400 ("LUT\0")
    uint16_t version;            // LUT format version
    uint16_t code_distance;      // QEC code distance
    uint32_t num_entries;        // Actual entries in table
    uint32_t syndrome_bits;      // Syndrome length in bits
    uint32_t correction_bits;    // Correction length in bits
    uint64_t checksum;           // CRC64 of entire table
    uint64_t timestamp;          // Creation timestamp
    LUT_Entry entries[];         // Variable-length array
};

struct LUT_Entry {
    uint32_t syndrome_hash;      // CRC32 hash of syndrome
    uint8_t correction[16];      // Bit-packed correction
    uint16_t confidence;         // Decoder confidence (0-65535)
    uint16_t access_count;       // Usage statistics for cache optimization
    uint32_t weight;             // Correction weight (Hamming)
};
```

**Lookup Algorithm:**

```python
def lut_lookup(syndrome: bytes) -> Optional[Correction]:
    # 1. Compute hash
    hash_val = crc32(syndrome)
    
    # 2. Hash table lookup (O(1) average)
    entry = lut_table.get(hash_val)
    
    if entry is None:
        # LUT miss - forward to ML decoder
        lut_miss_counter.increment()
        return None
    
    # 3. Verify full syndrome match (collision check)
    if entry.syndrome != syndrome:
        lut_collision_counter.increment()
        return None
    
    # 4. Return correction
    lut_hit_counter.increment()
    entry.access_count += 1
    return Correction(
        data=entry.correction,
        confidence=entry.confidence / 65535.0,
        latency_ns=150  # Typical LUT latency
    )
```

**LUT Update Protocol from Desktop:**

```python
message LUT_Update {
    uint32 lut_id = 1;
    uint32 version = 2;
    uint32 code_distance = 3;
    
    repeated LUT_Entry entries = 4;
    
    enum UpdateMode {
        REPLACE = 0;      // Replace entire LUT
        INCREMENTAL = 1;  // Add/update specific entries
        DELETE = 2;       // Remove specific entries
    }
    UpdateMode mode = 5;
    
    uint64 checksum = 6;  // CRC64 for integrity
}
```

**LUT Optimization Strategies:**

1. **Most Recently Used (MRU) Cache**
   - Keep 256 hottest entries in fast BRAM
   - Remaining entries in DDR4 memory
   - Reduces average latency for frequent syndromes

2. **Adaptive Pruning**
   - Remove entries with very low access_count
   - Desktop analyzes telemetry and sends pruned LUT
   - Keeps LUT size manageable

3. **Multi-Level LUT**
   - L1: 256 entries, < 100 ns
   - L2: 4K entries, < 200 ns
   - L3: Full table, < 500 ns

### 6.3 ML Decoder Specification

**Architecture**: Quantized MLP (Multi-Layer Perceptron)

```yaml
model_architecture:
  type: "MLP"
  quantization: "INT8"
  
  layers:
    - name: "input"
      type: "input"
      shape: [256]  # syndrome_bits + context_features
      
    - name: "hidden1"
      type: "dense"
      units: 128
      activation: "relu"
      quantization: "int8"
      
    - name: "hidden2"
      type: "dense"
      units: 64
      activation: "relu"
      quantization: "int8"
      
    - name: "output"
      type: "dense"
      units: 32  # correction_bits
      activation: "softmax"
      quantization: "int8"
```

**Quantization Details:**

```c
struct QuantizedLayer {
    int8_t weights[MAX_UNITS][MAX_UNITS];  // INT8 weights
    int32_t biases[MAX_UNITS];             // INT32 biases
    float input_scale;                      // Input quantization scale
    float output_scale;                     // Output quantization scale
    int32_t zero_point_input;              // Input zero point
    int32_t zero_point_output;             // Output zero point
};
```

**Inference Engine:**

```python
def ml_inference(syndrome: SyndromePacket) -> Correction:
    # 1. Feature extraction
    features = extract_features(syndrome)
    # features = [syndrome_bits, weight, history, temporal_correlation]
    
    # 2. Quantize inputs
    x = quantize_input(features, scale=model.input_scale)
    
    # 3. Layer 1: Dense + ReLU
    z1 = matmul_int8(x, model.layer1.weights)
    z1 = add_bias(z1, model.layer1.biases)
    a1 = relu_int8(z1)
    
    # 4. Layer 2: Dense + ReLU
    z2 = matmul_int8(a1, model.layer2.weights)
    z2 = add_bias(z2, model.layer2.biases)
    a2 = relu_int8(z2)
    
    # 5. Output layer: Dense + Softmax
    z3 = matmul_int8(a2, model.output.weights)
    z3 = add_bias(z3, model.output.biases)
    probs = softmax_int8(z3)
    
    # 6. Decode to correction
    correction = argmax(probs)
    confidence = max(probs)
    
    return Correction(
        data=correction,
        confidence=confidence,
        latency_ns=850  # Typical ML latency
    )
```

**Performance Optimizations:**

1. **INT8 Matrix Multiplication**
   - Use DSP slices for efficient INT8×INT8 operations
   - Fused multiply-accumulate (MAC) units
   - Throughput: 1024 MACs per cycle @ 250 MHz

2. **Pipeline Parallelism**
   - Pipeline stages for each layer
   - Overlapping execution of multiple inferences
   - Throughput: One inference every 200 clock cycles

3. **Batch Processing**
   - Process multiple syndromes in parallel
   - Amortize memory access overhead
   - Useful during high syndrome rate periods

### 6.4 Decoder Selection Logic

**Selection Criteria:**

```python
def select_decoder(syndrome: SyndromePacket) -> DecoderPath:
    # 1. Check syndrome weight
    if syndrome.weight <= LOW_WEIGHT_THRESHOLD:
        return DecoderPath.LUT
    
    # 2. Check LUT confidence
    lut_entry = lut_probe(syndrome)
    if lut_entry and lut_entry.confidence > HIGH_CONFIDENCE_THRESHOLD:
        return DecoderPath.LUT
    
    # 3. Check temporal correlation
    if has_temporal_correlation(syndrome):
        return DecoderPath.ML  # ML better for correlated errors
    
    # 4. Default: Try LUT first
    return DecoderPath.LUT_THEN_ML
```

**Thresholds (configurable from Desktop):**

```yaml
decoder_selection:
  low_weight_threshold: 3        # Always use LUT for weight ≤ 3
  high_confidence_threshold: 0.95  # Use LUT if conf > 0.95
  lut_timeout_ns: 500           # Max time to wait for LUT
  ml_timeout_ns: 2000           # Max time to wait for ML
  force_ml_for_rare: true       # Use ML for never-seen syndromes
```

---

## 7. Feedback Controller

### 7.1 Correction Application

**Process Flow:**

```mermaid
sequenceDiagram
    participant DEC as Decoder
    participant CORR as Correction<br/>Calculator
    participant MAP as Qubit<br/>Mapper
    participant SEQ as Pulse<br/>Sequencer
    participant DAC as DAC<br/>Interface
    participant QPU as Quantum<br/>Hardware
    
    DEC->>CORR: Correction bits [c0,c1,...]
    CORR->>MAP: Map to physical qubits
    MAP->>SEQ: Generate pulse sequence
    SEQ->>DAC: Waveform samples
    DAC->>QPU: Correction pulses (X/Z gates)
```

**Latency Budget:**

| **Stage** | **Target** | **Typical** |
|-----------|-----------|-------------|
| Decoder → Mapper | < 50 ns | 30 ns |
| Qubit mapping | < 50 ns | 40 ns |
| Pulse generation | < 200 ns | 150 ns |
| DAC output | < 50 ns | 30 ns |
| **Total** | **< 350 ns** | **250 ns** |

### 7.2 Qubit Mapping

**Purpose**: Map logical correction qubits to physical hardware qubits

**Mapping Table from Desktop:**

```c
struct QubitMapping {
    uint16_t logical_qubit_id;
    uint16_t physical_qubit_id;
    uint16_t dac_channel;
    float correction_amplitude;   // Calibrated pulse amplitude
    float correction_duration_ns; // Calibrated pulse duration
    uint32_t flags;              // ACTIVE, FAULTY, etc.
};
```

**Dynamic Remapping:**
- Desktop can update mapping during operation
- Handle faulty qubits by remapping on-the-fly
- Support for redundant encoding schemes

### 7.3 Pulse Sequencer

**Capabilities:**

1. **Multi-Qubit Parallel Corrections**
   - Apply corrections to multiple qubits simultaneously
   - Respect hardware connectivity constraints
   - Optimize gate scheduling to minimize depth

2. **Arbitrary Waveform Generation**
   - Gaussian, DRAG, or custom pulse shapes
   - Phase and amplitude control
   - Envelope shaping for crosstalk mitigation

3. **Timing Synchronization**
   - Precise alignment with QEC cycle boundaries
   - Trigger signals for external instruments
   - Hardware timestamp tracking

**Pulse Library:**

```yaml
pulse_library:
  - name: "X_correction"
    type: "gaussian"
    duration_ns: 20
    amplitude: 1.0
    sigma_ns: 5
    detuning_mhz: 0
    
  - name: "Z_correction"
    type: "virtual_z"
    duration_ns: 0  # Instantaneous phase update
    phase_shift_deg: 180
    
  - name: "DRAG_correction"
    type: "drag"
    duration_ns: 20
    amplitude: 1.0
    derivative_amplitude: 0.5
```

### 7.4 DAC Interface

**Specifications:**
- **Sampling Rate**: 1-4 GSPS
- **Resolution**: 14-16 bits
- **Channels**: 8-64 parallel outputs
- **Latency**: < 50 ns from command to output
- **Interface**: High-speed serial (JESD204B/C)

**Waveform Buffering:**
- Pre-computed waveforms stored in BRAM
- Fast playback on trigger
- Support for real-time waveform modification

### 7.5 Correction Verification

**Verification Methods:**

1. **Parity Check Verification**
   - Apply correction and immediately measure syndromes
   - Verify syndrome is reduced to zero
   - Log discrepancies for Desktop analysis

2. **Confidence Tracking**
   - Track decoder confidence for each correction
   - Correlate with subsequent syndrome patterns
   - Update LUT/ML based on success rates

3. **Error Budget**
   - Monitor cumulative error from multiple corrections
   - Alert if error budget exceeded
   - Trigger fallback to safe state if critical

**Telemetry:**

```c
struct CorrectionTelemetry {
    uint64_t timestamp_ns;
    uint32_t round_index;
    uint8_t syndrome_in[32];
    uint8_t correction[32];
    uint8_t syndrome_out[32];  // After correction
    float decoder_confidence;
    uint32_t decoder_latency_ns;
    uint32_t total_latency_ns;
    bool success;  // syndrome_out == 0?
};
```
```

---
