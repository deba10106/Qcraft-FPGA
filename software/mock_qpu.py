"""
Mock QPU Emulator for TDAqEC Validation

This module provides a software emulation of transmon qubit dynamics including:
  - Three-level system (|0⟩, |1⟩, |2⟩)
  - T1, T2 decoherence
  - Leakage to |2⟩ from gate errors
  - LRO (Leakage Reduction Operation) effectiveness
  - Stroboscopic cooling dynamics

This allows end-to-end validation of TDAqEC control logic without hardware.
"""

import numpy as np
from dataclasses import dataclass, field
from typing import List, Tuple, Optional, Callable
from enum import Enum
import matplotlib.pyplot as plt


class QubitState(Enum):
    """Transmon energy level"""
    GROUND = 0
    EXCITED = 1
    LEAKED = 2


@dataclass
class TransmonParams:
    """Physical parameters for transmon simulation"""
    # Coherence times (in µs)
    T1: float = 50.0           # Energy relaxation |1⟩ → |0⟩
    T2: float = 30.0           # Dephasing time
    T1_leak: float = 100.0     # Leakage relaxation |2⟩ → |1⟩ (natural)
    
    # Gate error parameters
    pi_pulse_error: float = 0.001      # π pulse infidelity
    leakage_per_gate: float = 0.002    # Probability of |1⟩ → |2⟩ per gate
    
    # LRO parameters  
    lro_efficiency: float = 0.95       # |2⟩ → |1⟩ success rate
    lro_duration_ns: float = 100.0     # LRO pulse duration
    
    # Stroboscopic parameters
    strobe_period_ns: float = 1000.0   # Time between strobes
    
    # Measurement parameters
    measurement_fidelity: float = 0.99
    measurement_duration_ns: float = 500.0


@dataclass
class QubitDensityMatrix:
    """3-level density matrix representation"""
    rho: np.ndarray = field(default_factory=lambda: np.array([
        [1, 0, 0],
        [0, 0, 0],
        [0, 0, 0]
    ], dtype=complex))
    
    @property
    def p0(self) -> float:
        """Population in |0⟩"""
        return self.rho[0, 0].real
    
    @property
    def p1(self) -> float:
        """Population in |1⟩"""
        return self.rho[1, 1].real
    
    @property
    def p2(self) -> float:
        """Population in |2⟩ (leakage)"""
        return self.rho[2, 2].real
    
    @property
    def coherence_01(self) -> complex:
        """Off-diagonal coherence |0⟩↔|1⟩"""
        return self.rho[0, 1]
    
    def reset(self):
        """Reset to ground state"""
        self.rho = np.array([
            [1, 0, 0],
            [0, 0, 0],
            [0, 0, 0]
        ], dtype=complex)
    
    def apply_operator(self, U: np.ndarray):
        """Apply unitary operator"""
        self.rho = U @ self.rho @ U.conj().T
    
    def measure(self, fidelity: float = 0.99) -> int:
        """Projective measurement with readout error"""
        probs = np.array([self.p0, self.p1, self.p2])
        
        # Add measurement error
        error = 1 - fidelity
        error_matrix = np.array([
            [fidelity, error/2, error/2],
            [error/2, fidelity, error/2],
            [error/2, error/2, fidelity]
        ])
        probs = error_matrix @ probs
        probs /= probs.sum()  # Renormalize
        
        result = np.random.choice([0, 1, 2], p=probs)
        
        # Collapse state
        self.rho = np.zeros((3, 3), dtype=complex)
        self.rho[result, result] = 1.0
        
        return result


class MockQPU:
    """
    Software emulator for transmon qubit with TDAqEC control.
    
    Example:
        qpu = MockQPU()
        qpu.reset()
        qpu.pi_half_pulse()
        qpu.free_evolution(1000)  # 1 µs
        result = qpu.measure()
    """
    
    def __init__(self, params: TransmonParams = None, seed: int = None):
        self.params = params or TransmonParams()
        self.state = QubitDensityMatrix()
        self.time_ns = 0.0
        
        # Statistics tracking
        self.leakage_events = 0
        self.lro_applications = 0
        self.total_gates = 0
        self.measurement_history: List[int] = []
        self.leakage_history: List[float] = []
        self.v_history: List[float] = []
        
        if seed is not None:
            np.random.seed(seed)
    
    def reset(self):
        """Reset qubit to ground state"""
        self.state.reset()
        self.time_ns = 0.0
        self.leakage_events = 0
        self.lro_applications = 0
        self.total_gates = 0
        self.measurement_history = []
        self.leakage_history = []
        self.v_history = []
    
    def _apply_decoherence(self, duration_ns: float):
        """Apply T1/T2 decoherence"""
        dt_us = duration_ns / 1000.0
        
        # T1 decay (amplitude damping)
        gamma1 = 1 - np.exp(-dt_us / self.params.T1)
        gamma2_leak = 1 - np.exp(-dt_us / self.params.T1_leak)
        
        # Apply decay |1⟩ → |0⟩
        p1_decay = self.state.p1 * gamma1
        self.state.rho[0, 0] += p1_decay
        self.state.rho[1, 1] -= p1_decay
        
        # Apply natural leak decay |2⟩ → |1⟩
        p2_decay = self.state.p2 * gamma2_leak
        self.state.rho[1, 1] += p2_decay
        self.state.rho[2, 2] -= p2_decay
        
        # T2 dephasing (coherence decay)
        gamma_phi = np.exp(-dt_us / self.params.T2)
        self.state.rho[0, 1] *= gamma_phi
        self.state.rho[1, 0] *= gamma_phi
        self.state.rho[0, 2] *= gamma_phi
        self.state.rho[2, 0] *= gamma_phi
        self.state.rho[1, 2] *= gamma_phi
        self.state.rho[2, 1] *= gamma_phi
        
        self.time_ns += duration_ns
    
    def _apply_gate_errors(self):
        """Apply stochastic gate errors including leakage"""
        self.total_gates += 1
        
        # Leakage: |1⟩ → |2⟩
        if np.random.random() < self.params.leakage_per_gate * self.state.p1:
            leak_amount = min(self.state.p1, self.params.leakage_per_gate)
            self.state.rho[1, 1] -= leak_amount
            self.state.rho[2, 2] += leak_amount
            self.leakage_events += 1
    
    def pi_pulse(self):
        """Apply π pulse (X gate)"""
        # Ideal X gate on {|0⟩, |1⟩} subspace
        X = np.array([
            [0, 1, 0],
            [1, 0, 0],
            [0, 0, 1]  # |2⟩ unaffected by qubit drive
        ], dtype=complex)
        
        self.state.apply_operator(X)
        self._apply_gate_errors()
        self.time_ns += 20  # Typical π pulse duration
    
    def pi_half_pulse(self, phase: float = 0.0):
        """Apply π/2 pulse"""
        # Rotation around X+phase axis
        c = np.cos(np.pi / 4)
        s = np.sin(np.pi / 4) * np.exp(1j * phase)
        
        Rx = np.array([
            [c, -1j*s, 0],
            [-1j*np.conj(s), c, 0],
            [0, 0, 1]
        ], dtype=complex)
        
        self.state.apply_operator(Rx)
        self._apply_gate_errors()
        self.time_ns += 10
    
    def free_evolution(self, duration_ns: float):
        """Free evolution (just decoherence)"""
        self._apply_decoherence(duration_ns)
    
    def lro_pulse(self) -> bool:
        """
        Apply Leakage Reduction Operation.
        Returns True if leakage was removed.
        """
        self.lro_applications += 1
        
        # LRO drives |2⟩ → |1⟩ transition
        if self.state.p2 > 0.01:
            success = np.random.random() < self.params.lro_efficiency
            if success:
                transferred = self.state.p2 * self.params.lro_efficiency
                self.state.rho[2, 2] -= transferred
                self.state.rho[1, 1] += transferred
                self._apply_decoherence(self.params.lro_duration_ns)
                return True
        
        self._apply_decoherence(self.params.lro_duration_ns)
        return False
    
    def stroboscopic_cool(self, gamma: float = 0.5):
        """
        Apply stroboscopic cooling step.
        gamma: cooling rate parameter [0, 1]
        """
        # Measure to determine state
        state = self.measure(apply_collapse=False)
        
        if state == 2:  # Leakage detected
            self.lro_pulse()
        elif state == 1 and np.random.random() < gamma:
            # Optional: apply controlled dissipation
            self._apply_decoherence(self.params.strobe_period_ns * 0.1)
    
    def measure(self, apply_collapse: bool = True) -> int:
        """
        Measure qubit state.
        Returns: 0, 1, or 2 (|2⟩ = leakage detected)
        """
        if apply_collapse:
            result = self.state.measure(self.params.measurement_fidelity)
            self.measurement_history.append(result)
            self.time_ns += self.params.measurement_duration_ns
            return result
        else:
            # Non-destructive (for simulation)
            probs = [self.state.p0, self.state.p1, self.state.p2]
            return np.random.choice([0, 1, 2], p=probs)
    
    def compute_v(self) -> float:
        """
        Compute V(t) Lyapunov function for CKL monitoring.
        V(t) = leakage_population + weighted_defect_measure
        """
        # Simple V: leakage is the primary defect
        v = self.state.p2 * 100 + (1 - self.state.p0 - self.state.p1) * 50
        self.v_history.append(v)
        return v
    
    def get_logical_t2(self) -> float:
        """
        Estimate effective T2 from coherence decay.
        Runs a virtual Ramsey experiment.
        """
        self.reset()
        self.pi_half_pulse()
        
        coherences = []
        times = []
        
        for t in np.linspace(0, 3 * self.params.T2 * 1000, 50):  # ns
            self.free_evolution(100)
            coherences.append(abs(self.state.coherence_01))
            times.append(self.time_ns / 1000)  # µs
        
        # Fit exponential decay
        from scipy.optimize import curve_fit
        try:
            def exp_decay(t, A, T2):
                return A * np.exp(-t / T2)
            popt, _ = curve_fit(exp_decay, times, coherences, p0=[1, self.params.T2])
            return popt[1]
        except:
            return self.params.T2


class TDAqECExperiment:
    """
    Run TDAqEC experiments on mock QPU.
    """
    
    def __init__(self, qpu: MockQPU = None):
        self.qpu = qpu or MockQPU()
    
    def ramsey_with_lro(self, 
                         num_strobes: int = 100,
                         strobe_period_ns: float = 1000,
                         apply_lro: bool = True) -> dict:
        """
        Stroboscopic Ramsey experiment with optional LRO.
        
        Returns dict with:
          - final_coherence
          - leakage_rate
          - measurement_outcomes
        """
        self.qpu.reset()
        
        # Initial superposition
        self.qpu.pi_half_pulse()
        
        leakage_samples = []
        
        for i in range(num_strobes):
            # Free evolution
            self.qpu.free_evolution(strobe_period_ns * 0.8)
            
            # Record leakage
            leakage_samples.append(self.qpu.state.p2)
            self.qpu.leakage_history.append(self.qpu.state.p2)
            
            # Optional LRO
            if apply_lro and self.qpu.state.p2 > 0.01:
                self.qpu.lro_pulse()
            
            # Small gate to accumulate errors
            if i % 10 == 0:
                self.qpu.pi_half_pulse()
                self.qpu.pi_half_pulse()  # Identity with errors
        
        # Final π/2 and measure
        self.qpu.pi_half_pulse(phase=np.pi/2)
        final_coherence = abs(self.qpu.state.coherence_01)
        result = self.qpu.measure()
        
        return {
            'final_coherence': final_coherence,
            'final_p0': self.qpu.state.p0,
            'total_leakage_events': self.qpu.leakage_events,
            'lro_applications': self.qpu.lro_applications,
            'avg_leakage': np.mean(leakage_samples),
            'max_leakage': np.max(leakage_samples),
            'total_time_us': self.qpu.time_ns / 1000,
            'measurement_result': result
        }
    
    def compare_with_without_lro(self, 
                                  num_trials: int = 100,
                                  num_strobes: int = 50) -> dict:
        """
        Compare T2/coherence with and without LRO.
        """
        results_with_lro = []
        results_without_lro = []
        
        for _ in range(num_trials):
            # With LRO
            r = self.ramsey_with_lro(num_strobes, apply_lro=True)
            results_with_lro.append(r)
            
            # Without LRO
            r = self.ramsey_with_lro(num_strobes, apply_lro=False)
            results_without_lro.append(r)
        
        return {
            'with_lro': {
                'mean_coherence': np.mean([r['final_coherence'] for r in results_with_lro]),
                'mean_leakage': np.mean([r['avg_leakage'] for r in results_with_lro]),
                'mean_p0': np.mean([r['final_p0'] for r in results_with_lro]),
            },
            'without_lro': {
                'mean_coherence': np.mean([r['final_coherence'] for r in results_without_lro]),
                'mean_leakage': np.mean([r['avg_leakage'] for r in results_without_lro]),
                'mean_p0': np.mean([r['final_p0'] for r in results_without_lro]),
            }
        }
    
    def plot_leakage_comparison(self, num_strobes: int = 100, save_path: str = None):
        """Plot leakage evolution with and without LRO"""
        fig, axes = plt.subplots(1, 2, figsize=(12, 5))
        
        # Without LRO
        self.qpu.reset()
        self.qpu.pi_half_pulse()
        leakage_no_lro = []
        for _ in range(num_strobes):
            self.qpu.free_evolution(800)
            leakage_no_lro.append(self.qpu.state.p2)
            if _ % 5 == 0:
                self.qpu.pi_half_pulse()
                self.qpu.pi_half_pulse()
        
        # With LRO
        self.qpu.reset()
        self.qpu.pi_half_pulse()
        leakage_with_lro = []
        for _ in range(num_strobes):
            self.qpu.free_evolution(800)
            leakage_with_lro.append(self.qpu.state.p2)
            if self.qpu.state.p2 > 0.01:
                self.qpu.lro_pulse()
            if _ % 5 == 0:
                self.qpu.pi_half_pulse()
                self.qpu.pi_half_pulse()
        
        axes[0].plot(leakage_no_lro, 'r-', label='Without LRO', linewidth=2)
        axes[0].plot(leakage_with_lro, 'b-', label='With LRO', linewidth=2)
        axes[0].set_xlabel('Stroboscopic Cycle')
        axes[0].set_ylabel('Leakage Population (P₂)')
        axes[0].set_title('Leakage Accumulation')
        axes[0].legend()
        axes[0].grid(True, alpha=0.3)
        
        # V(t) comparison
        axes[1].bar(['Without LRO', 'With LRO'], 
                    [np.mean(leakage_no_lro), np.mean(leakage_with_lro)],
                    color=['red', 'blue'], alpha=0.7)
        axes[1].set_ylabel('Average Leakage')
        axes[1].set_title('Leakage Reduction Benefit')
        
        improvement = (1 - np.mean(leakage_with_lro) / max(np.mean(leakage_no_lro), 1e-10)) * 100
        axes[1].text(0.5, max(np.mean(leakage_no_lro), np.mean(leakage_with_lro)) * 0.8,
                     f'{improvement:.1f}% reduction', ha='center', fontsize=12)
        
        plt.tight_layout()
        
        if save_path:
            plt.savefig(save_path, dpi=150)
            print(f"Saved plot to {save_path}")
        
        return fig


# Demo
if __name__ == "__main__":
    print("=== TDAqEC Mock QPU Demo ===\n")
    
    # Create QPU with realistic parameters
    params = TransmonParams(
        T1=50.0, T2=30.0,
        leakage_per_gate=0.003,
        lro_efficiency=0.92
    )
    qpu = MockQPU(params, seed=42)
    
    # Run experiment
    exp = TDAqECExperiment(qpu)
    
    print("Running comparison experiment...")
    results = exp.compare_with_without_lro(num_trials=50, num_strobes=80)
    
    print("\n=== Results ===")
    print(f"WITHOUT LRO:")
    print(f"  Mean coherence: {results['without_lro']['mean_coherence']:.4f}")
    print(f"  Mean leakage:   {results['without_lro']['mean_leakage']:.4f}")
    print(f"  Mean P(|0⟩):    {results['without_lro']['mean_p0']:.4f}")
    
    print(f"\nWITH LRO (TDAqEC):")
    print(f"  Mean coherence: {results['with_lro']['mean_coherence']:.4f}")
    print(f"  Mean leakage:   {results['with_lro']['mean_leakage']:.4f}")
    print(f"  Mean P(|0⟩):    {results['with_lro']['mean_p0']:.4f}")
    
    coherence_improvement = (results['with_lro']['mean_coherence'] / 
                             max(results['without_lro']['mean_coherence'], 1e-10) - 1) * 100
    leakage_reduction = (1 - results['with_lro']['mean_leakage'] / 
                         max(results['without_lro']['mean_leakage'], 1e-10)) * 100
    
    print(f"\n=== Improvement ===")
    print(f"  Coherence improvement: {coherence_improvement:+.1f}%")
    print(f"  Leakage reduction:     {leakage_reduction:.1f}%")
    
    # Generate plot
    print("\nGenerating comparison plot...")
    exp.plot_leakage_comparison(num_strobes=100, 
                                 save_path='/home/shoperbox/Downloads/TDAQEC/software/leakage_comparison.png')
    print("Done!")
