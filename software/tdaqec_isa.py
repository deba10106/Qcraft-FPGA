"""
TDAqEC FPGA Instruction Set Architecture (ISA)

This module defines the instruction set that maps to the FPGA pulse_sequencer
and control logic. It provides a high-level Python interface for generating
sequences that can be:
  1. Executed on the FPGA hardware
  2. Emulated in software for validation
  3. Translated to IBM Pulse schedules for cloud experiments

Instruction Format (64-bit):
  [63:56] opcode (8 bits)
  [55:48] channel/target (8 bits)  
  [47:32] duration/parameter1 (16 bits)
  [31:0]  address/parameter2 (32 bits)
"""

from dataclasses import dataclass
from enum import IntEnum
from typing import List, Optional, Union
import struct

class Opcode(IntEnum):
    """FPGA instruction opcodes matching pulse_sequencer.sv"""
    NOP         = 0x00
    PLAY        = 0x01  # Play waveform from LUT
    SET_FREQ    = 0x02  # Set NCO frequency
    SET_PHASE   = 0x03  # Set NCO phase offset
    SET_AMP     = 0x04  # Set amplitude scaling
    ACQUIRE     = 0x05  # Trigger ADC acquisition
    WAIT        = 0x06  # Wait N cycles
    JUMP        = 0x07  # Unconditional jump
    COND_JUMP   = 0x08  # Conditional jump based on measurement
    LOOP_START  = 0x09  # Begin loop
    LOOP_END    = 0x0A  # End loop (decrement, branch if nonzero)
    TRIGGER     = 0x0B  # External trigger
    STORE       = 0x0C  # Store value to memory
    LOAD        = 0x0D  # Load value from memory
    
    # TDAqEC-specific extensions
    LRO_PULSE   = 0x10  # Leakage Reduction Operation pulse
    COOL_PULSE  = 0x11  # Cooling/dissipation pulse  
    STROBE_SYNC = 0x12  # Stroboscopic sync marker
    READ_V      = 0x13  # Read V(t) from CKL monitor
    CHECK_CKL   = 0x14  # Check CKL violation flags
    SET_GAMMA   = 0x15  # Set cooling rate parameter
    RL_ACTION   = 0x16  # Execute RL policy and apply action
    HALT        = 0xFF  # Halt execution


@dataclass
class Instruction:
    """Single FPGA instruction"""
    opcode: Opcode
    channel: int = 0
    duration: int = 0
    param: int = 0
    label: Optional[str] = None
    comment: Optional[str] = None
    
    def encode(self) -> bytes:
        """Encode instruction to 64-bit binary"""
        word = (
            (self.opcode & 0xFF) << 56 |
            (self.channel & 0xFF) << 48 |
            (self.duration & 0xFFFF) << 32 |
            (self.param & 0xFFFFFFFF)
        )
        return struct.pack('>Q', word)
    
    @classmethod
    def decode(cls, data: bytes) -> 'Instruction':
        """Decode 64-bit binary to instruction"""
        word = struct.unpack('>Q', data)[0]
        return cls(
            opcode=Opcode((word >> 56) & 0xFF),
            channel=(word >> 48) & 0xFF,
            duration=(word >> 32) & 0xFFFF,
            param=word & 0xFFFFFFFF
        )
    
    def __str__(self) -> str:
        label_str = f"{self.label}: " if self.label else ""
        comment_str = f"  // {self.comment}" if self.comment else ""
        return f"{label_str}{self.opcode.name}(ch={self.channel}, dur={self.duration}, param=0x{self.param:08X}){comment_str}"


class TDAqECProgram:
    """
    High-level program builder for TDAqEC sequences.
    
    Example:
        prog = TDAqECProgram()
        prog.set_freq(0, 5.0e9)  # Set qubit drive freq
        prog.loop_start(100)     # 100 stroboscopic cycles
        prog.play_pi_pulse(0)
        prog.acquire(0)
        prog.cond_lro(0)         # Conditional LRO if leakage detected
        prog.wait(1000)
        prog.loop_end()
        
        binary = prog.compile()
    """
    
    def __init__(self, clock_freq_hz: float = 500e6):
        self.instructions: List[Instruction] = []
        self.labels: dict = {}
        self.clock_freq = clock_freq_hz
        self.clock_period_ns = 1e9 / clock_freq_hz
        
        # Waveform library (ID -> description)
        self.waveforms = {
            0: "pi_pulse",
            1: "pi_half_pulse", 
            2: "lro_pulse",
            3: "cooling_pulse",
            4: "readout_pulse",
        }
    
    def _add(self, instr: Instruction):
        """Add instruction to program"""
        if instr.label:
            self.labels[instr.label] = len(self.instructions)
        self.instructions.append(instr)
        return self
    
    def ns_to_cycles(self, ns: float) -> int:
        """Convert nanoseconds to clock cycles"""
        return int(ns / self.clock_period_ns)
    
    def hz_to_ftw(self, freq_hz: float, nco_bits: int = 32) -> int:
        """Convert frequency to NCO frequency tuning word"""
        return int(freq_hz / self.clock_freq * (1 << nco_bits))
    
    # ==================== Basic Instructions ====================
    
    def nop(self, label: str = None) -> 'TDAqECProgram':
        return self._add(Instruction(Opcode.NOP, label=label))
    
    def play(self, channel: int, waveform_id: int, duration_ns: float, 
             label: str = None) -> 'TDAqECProgram':
        """Play waveform from LUT"""
        return self._add(Instruction(
            Opcode.PLAY, channel, 
            self.ns_to_cycles(duration_ns), 
            waveform_id,
            label=label,
            comment=f"Play waveform {self.waveforms.get(waveform_id, waveform_id)}"
        ))
    
    def set_freq(self, channel: int, freq_hz: float, label: str = None) -> 'TDAqECProgram':
        """Set NCO frequency"""
        return self._add(Instruction(
            Opcode.SET_FREQ, channel, 0, 
            self.hz_to_ftw(freq_hz),
            label=label,
            comment=f"Set freq to {freq_hz/1e9:.3f} GHz"
        ))
    
    def set_phase(self, channel: int, phase_deg: float, label: str = None) -> 'TDAqECProgram':
        """Set NCO phase offset"""
        phase_word = int(phase_deg / 360.0 * (1 << 32)) & 0xFFFFFFFF
        return self._add(Instruction(
            Opcode.SET_PHASE, channel, 0, phase_word,
            label=label
        ))
    
    def acquire(self, channel: int, duration_ns: float = 1000, 
                label: str = None) -> 'TDAqECProgram':
        """Trigger ADC acquisition"""
        return self._add(Instruction(
            Opcode.ACQUIRE, channel, 
            self.ns_to_cycles(duration_ns), 0,
            label=label,
            comment="Acquire readout"
        ))
    
    def wait(self, duration_ns: float, label: str = None) -> 'TDAqECProgram':
        """Wait for specified duration"""
        return self._add(Instruction(
            Opcode.WAIT, 0, 
            self.ns_to_cycles(duration_ns), 0,
            label=label,
            comment=f"Wait {duration_ns:.0f} ns"
        ))
    
    def jump(self, target_label: str, label: str = None) -> 'TDAqECProgram':
        """Unconditional jump (resolved at compile time)"""
        return self._add(Instruction(
            Opcode.JUMP, 0, 0, 0,  # param filled in during resolve
            label=label,
            comment=f"Jump to {target_label}"
        ))
    
    def cond_jump(self, channel: int, target_label: str, condition: int = 1,
                  label: str = None) -> 'TDAqECProgram':
        """Conditional jump based on measurement result"""
        return self._add(Instruction(
            Opcode.COND_JUMP, channel, condition, 0,
            label=label,
            comment=f"If meas[{channel}]=={condition}, jump to {target_label}"
        ))
    
    def loop_start(self, count: int, label: str = None) -> 'TDAqECProgram':
        """Begin loop with specified iteration count"""
        return self._add(Instruction(
            Opcode.LOOP_START, 0, 0, count,
            label=label,
            comment=f"Loop {count} times"
        ))
    
    def loop_end(self, label: str = None) -> 'TDAqECProgram':
        """End loop"""
        return self._add(Instruction(Opcode.LOOP_END, label=label))
    
    # ==================== TDAqEC-Specific Instructions ====================
    
    def lro_pulse(self, channel: int, duration_ns: float = 100,
                  label: str = None) -> 'TDAqECProgram':
        """Leakage Reduction Operation pulse (|2⟩ → |1⟩)"""
        return self._add(Instruction(
            Opcode.LRO_PULSE, channel, 
            self.ns_to_cycles(duration_ns), 0,
            label=label,
            comment="LRO: |2⟩ → |1⟩ transition"
        ))
    
    def cool_pulse(self, channel: int, gamma: int = 0x8000,
                   label: str = None) -> 'TDAqECProgram':
        """Cooling/dissipation pulse with configurable rate"""
        return self._add(Instruction(
            Opcode.COOL_PULSE, channel, 0, gamma,
            label=label,
            comment=f"Cooling pulse γ={gamma}"
        ))
    
    def strobe_sync(self, strobe_id: int = 0, label: str = None) -> 'TDAqECProgram':
        """Stroboscopic synchronization marker"""
        return self._add(Instruction(
            Opcode.STROBE_SYNC, 0, 0, strobe_id,
            label=label,
            comment=f"Strobe sync #{strobe_id}"
        ))
    
    def read_v(self, dest_reg: int = 0, label: str = None) -> 'TDAqECProgram':
        """Read V(t) from CKL monitor"""
        return self._add(Instruction(
            Opcode.READ_V, dest_reg, 0, 0,
            label=label,
            comment="Read V(t) Lyapunov function"
        ))
    
    def check_ckl(self, label: str = None) -> 'TDAqECProgram':
        """Check CKL violation flags"""
        return self._add(Instruction(
            Opcode.CHECK_CKL, 0, 0, 0,
            label=label,
            comment="Check CKL compliance"
        ))
    
    def set_gamma(self, gamma: int, label: str = None) -> 'TDAqECProgram':
        """Set cooling rate parameter"""
        return self._add(Instruction(
            Opcode.SET_GAMMA, 0, 0, gamma,
            label=label,
            comment=f"Set γ={gamma}"
        ))
    
    def rl_action(self, label: str = None) -> 'TDAqECProgram':
        """Execute RL policy inference and apply chosen action"""
        return self._add(Instruction(
            Opcode.RL_ACTION, 0, 0, 0,
            label=label,
            comment="RL policy → action"
        ))
    
    def halt(self, label: str = None) -> 'TDAqECProgram':
        """Halt execution"""
        return self._add(Instruction(Opcode.HALT, label=label))
    
    # ==================== High-Level Sequences ====================
    
    def play_pi_pulse(self, channel: int, duration_ns: float = 20) -> 'TDAqECProgram':
        """Convenience: play a π pulse"""
        return self.play(channel, 0, duration_ns)
    
    def play_pi_half(self, channel: int, duration_ns: float = 10) -> 'TDAqECProgram':
        """Convenience: play a π/2 pulse"""
        return self.play(channel, 1, duration_ns)
    
    def measure_and_lro(self, channel: int) -> 'TDAqECProgram':
        """Measure qubit and apply LRO if in |2⟩ state"""
        self.acquire(channel, 1000)
        self.cond_jump(channel, f"_lro_{len(self.instructions)}", condition=2)
        self.jump(f"_skip_{len(self.instructions)}")
        self.lro_pulse(channel, label=f"_lro_{len(self.instructions)-2}")
        self.nop(label=f"_skip_{len(self.instructions)-1}")
        return self
    
    def stroboscopic_cycle(self, channel: int, strobe_period_ns: float = 10000,
                           with_lro: bool = True) -> 'TDAqECProgram':
        """Single stroboscopic cooling cycle"""
        self.strobe_sync()
        self.acquire(channel, 500)
        if with_lro:
            self.rl_action()  # Let RL decide cooling action
        self.wait(strobe_period_ns - 500)
        return self
    
    # ==================== Compilation ====================
    
    def compile(self) -> bytes:
        """Compile program to binary"""
        # Resolve labels (simplified - would need proper pass in real impl)
        binary = b''
        for instr in self.instructions:
            binary += instr.encode()
        return binary
    
    def to_assembly(self) -> str:
        """Generate human-readable assembly listing"""
        lines = ["; TDAqEC FPGA Program", f"; {len(self.instructions)} instructions", ""]
        for i, instr in enumerate(self.instructions):
            lines.append(f"{i:04d}:  {instr}")
        return "\n".join(lines)
    
    def __len__(self) -> int:
        return len(self.instructions)


# Example usage
if __name__ == "__main__":
    # Build a simple stroboscopic T2 experiment
    prog = TDAqECProgram()
    
    # Setup
    prog.set_freq(0, 5.0e9)      # Qubit drive frequency
    prog.set_freq(1, 7.0e9)      # Readout frequency
    prog.set_gamma(0x4000)       # Set cooling rate
    
    # Initial state prep
    prog.play_pi_half(0)
    prog.wait(100)
    
    # Stroboscopic Ramsey with LRO
    prog.loop_start(100, label="ramsey_loop")
    prog.stroboscopic_cycle(0, strobe_period_ns=1000, with_lro=True)
    prog.loop_end()
    
    # Final measurement
    prog.play_pi_half(0)
    prog.acquire(0)
    prog.halt()
    
    # Output
    print(prog.to_assembly())
    print(f"\nBinary size: {len(prog.compile())} bytes")
