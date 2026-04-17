"""
Module 2 TDAQEC cooling controller — computes cooling + pulse control parameters.

Wraps the Verilator-simulated RTL when available, falls back to behavioral.

The cooling model adjusts gamma_phys (cooling rate) and pulse control parameters
(pulse_amplitude, pulse_duration_ns, pulse_shape, repetition_count) based on:
1. Syndrome defect information
2. Fault-tolerant circuit context (gate schedule, idle windows) from Qcraft-Cloud
3. QPU grid mapping (which physical qubits form the logical code space)

CRITICAL: Cooling pulses are ONLY applied during idle windows (between gate
operations). The timing_envelope in the response indicates when cooling can
safely occur without disrupting quantum computation.
"""

from __future__ import annotations

import logging
import math
import os
import shutil
import subprocess
import tempfile
from typing import Any, Dict, List, Optional

logger = logging.getLogger(__name__)

PULSE_SHAPE_GAUSSIAN = "gaussian"
PULSE_SHAPE_SQUARE = "square"
PULSE_SHAPE_DRAG = "DRAG"
PULSE_SHAPE_COSINE = "cosine"

PULSE_SHAPES = [
    PULSE_SHAPE_GAUSSIAN,
    PULSE_SHAPE_SQUARE,
    PULSE_SHAPE_DRAG,
    PULSE_SHAPE_COSINE,
]

MIN_IDLE_GAP_FOR_COOLING_NS = 20


class IdleWindow:
    __slots__ = ("start_ns", "end_ns", "reason")

    def __init__(self, start_ns: int, end_ns: int, reason: str = ""):
        self.start_ns = start_ns
        self.end_ns = end_ns
        self.reason = reason

    @property
    def duration_ns(self) -> int:
        return max(0, self.end_ns - self.start_ns)

    def can_fit(
        self, pulse_duration_ns: int, repetitions: int, inter_delay_ns: int
    ) -> bool:
        total = pulse_duration_ns * repetitions + inter_delay_ns * max(
            0, repetitions - 1
        )
        return (
            total <= self.duration_ns
            and self.duration_ns >= MIN_IDLE_GAP_FOR_COOLING_NS
        )

    def contains(self, time_ns: int) -> bool:
        return self.start_ns <= time_ns < self.end_ns


class CircuitContext:
    """Fault-tolerant circuit context received from Qcraft-Cloud/Qcraft-Backend.

    Contains:
    - FT circuit gate schedule (when gates execute)
    - Idle windows (when cooling is allowed)
    - QPU grid mapping (which physical qubits form logical code space)
    - Stabilizer layout (which qubits belong to which stabilizer)
    """

    def __init__(self, data: Optional[Dict[str, Any]] = None):
        self._raw = data or {}
        self._idle_windows: List[IdleWindow] = []
        self._qubit_mapping: Dict[str, int] = {}
        self._stabilizer_qubits: Dict[int, List[int]] = {}
        self._coupling_map: List[List[int]] = []
        self._gate_schedule: List[Dict[str, Any]] = []
        self._avoid_qubits: List[int] = []
        self._grid_rows: int = 0
        self._grid_cols: int = 0
        self._total_duration_ns: int = 0

        if data:
            self._parse(data)

    def _parse(self, data: Dict[str, Any]) -> None:
        for w in data.get("idle_windows", []):
            self._idle_windows.append(
                IdleWindow(
                    start_ns=int(w.get("start_ns", 0)),
                    end_ns=int(w.get("end_ns", 0)),
                    reason=w.get("reason", ""),
                )
            )

        qm = data.get("qubit_mapping", {})
        if isinstance(qm, dict):
            for logical_id, info in qm.items():
                if isinstance(info, dict) and "qubit_id" in info:
                    self._qubit_mapping[logical_id] = int(info["qubit_id"])

        sl = data.get("stabilizer_layout", {})
        if isinstance(sl, dict):
            for stab_type in ("Z_stabilizers", "X_stabilizers"):
                for s in sl.get(stab_type, []):
                    sid = s.get("id", 0)
                    qubits = s.get("qubits", [])
                    self._stabilizer_qubits[sid] = [int(q) for q in qubits]

        cm = data.get("coupling_map", [])
        if isinstance(cm, list):
            self._coupling_map = [
                [int(e) for e in edge] for edge in cm if len(edge) >= 2
            ]

        gs = data.get("gate_schedule", [])
        if isinstance(gs, list):
            self._gate_schedule = gs

        for region in data.get("avoid_regions", []):
            if isinstance(region, dict) and "qubits" in region:
                self._avoid_qubits.extend(int(q) for q in region["qubits"])

        self._grid_rows = int(data.get("grid_rows", 0))
        self._grid_cols = int(data.get("grid_cols", 0))
        self._total_duration_ns = int(data.get("total_duration_ns", 0))

        if not self._idle_windows and self._gate_schedule:
            self._idle_windows = self._compute_idle_windows_from_schedule()

    def _compute_idle_windows_from_schedule(self) -> List[IdleWindow]:
        if not self._gate_schedule:
            return []
        sorted_gates = sorted(self._gate_schedule, key=lambda g: g.get("time_ns", 0))
        windows: List[IdleWindow] = []
        prev_end = 0
        for gate in sorted_gates:
            start = int(gate.get("time_ns", 0))
            dur = int(gate.get("duration_ns", 40))
            end = start + dur
            if start > prev_end and (start - prev_end) >= MIN_IDLE_GAP_FOR_COOLING_NS:
                windows.append(
                    IdleWindow(start_ns=prev_end, end_ns=start, reason="inter_gate_gap")
                )
            prev_end = max(prev_end, end)
        if self._total_duration_ns > prev_end:
            remaining = self._total_duration_ns - prev_end
            if remaining >= MIN_IDLE_GAP_FOR_COOLING_NS:
                windows.append(
                    IdleWindow(
                        start_ns=prev_end,
                        end_ns=self._total_duration_ns,
                        reason="circuit_end",
                    )
                )
        return windows

    @property
    def idle_windows(self) -> List[IdleWindow]:
        return self._idle_windows

    @property
    def qubit_mapping(self) -> Dict[str, int]:
        return self._qubit_mapping

    @property
    def stabilizer_qubits(self) -> Dict[int, List[int]]:
        return self._stabilizer_qubits

    @property
    def coupling_map(self) -> List[List[int]]:
        return self._coupling_map

    @property
    def avoid_qubits(self) -> List[int]:
        return self._avoid_qubits

    @property
    def total_duration_ns(self) -> int:
        return self._total_duration_ns

    def get_active_qubits(self) -> List[int]:
        return sorted(set(self._qubit_mapping.values()))

    def find_next_idle_window(self, from_time_ns: int) -> Optional[IdleWindow]:
        for w in self._idle_windows:
            if w.end_ns > from_time_ns:
                return w
        return None

    def to_dict(self) -> Dict[str, Any]:
        return {
            "idle_windows": [
                {"start_ns": w.start_ns, "end_ns": w.end_ns, "reason": w.reason}
                for w in self._idle_windows
            ],
            "qubit_mapping": self._qubit_mapping,
            "stabilizer_qubits": self._stabilizer_qubits,
            "coupling_map": self._coupling_map,
            "avoid_qubits": self._avoid_qubits,
            "grid_rows": self._grid_rows,
            "grid_cols": self._grid_cols,
            "total_duration_ns": self._total_duration_ns,
        }


class TimingEnvelope:
    """Timing constraints for a cooling pulse within an idle window."""

    def __init__(
        self,
        earliest_start_ns: int,
        latest_end_ns: int,
        cooling_slot_available: bool,
        target_qubits: List[int],
        avoid_qubits: List[int],
        warning: Optional[str] = None,
    ):
        self.earliest_start_ns = earliest_start_ns
        self.latest_end_ns = latest_end_ns
        self.cooling_slot_available = cooling_slot_available
        self.target_qubits = target_qubits
        self.avoid_qubits = avoid_qubits
        self.warning = warning

    def to_dict(self) -> Dict[str, Any]:
        return {
            "earliest_start_ns": self.earliest_start_ns,
            "latest_end_ns": self.latest_end_ns,
            "cooling_slot_available": self.cooling_slot_available,
            "target_qubits": self.target_qubits,
            "avoid_qubits": self.avoid_qubits,
            "warning": self.warning,
        }


_MODULE2_VERILATOR_BINARY_CACHE: Dict[str, str] = {}


def _build_module2_verilator_binary(rtl_dir: str) -> Optional[str]:
    """Compile Module 2 RTL (tdaqec_top.sv) once and return cached binary path."""
    cache_key = f"{rtl_dir}:tdaqec"
    if cache_key in _MODULE2_VERILATOR_BINARY_CACHE:
        cached = _MODULE2_VERILATOR_BINARY_CACHE[cache_key]
        if os.path.exists(cached):
            return cached
        del _MODULE2_VERILATOR_BINARY_CACHE[cache_key]

    top_sv = os.path.join(rtl_dir, "tdaqec_top.sv")
    if not os.path.exists(top_sv):
        logger.info("Module 2 RTL not found at %s", top_sv)
        return None

    verilator_bin = shutil.which("verilator")
    if not verilator_bin:
        logger.info("Verilator not found in PATH")
        return None

    try:
        with tempfile.TemporaryDirectory() as tmpdir:
            cc_dir = os.path.join(tmpdir, "cc")
            os.makedirs(cc_dir, exist_ok=True)

            build_cmd = [
                verilator_bin,
                "--cc",
                top_sv,
                "-CFLAGS",
                "-O2 -DTOPLEVEL=tdaqec",
                "--build",
                "-j",
                "4",
                "-o",
                os.path.join(tmpdir, "Vtdaqec"),
            ]

            compile_result = subprocess.run(
                build_cmd,
                cwd=cc_dir,
                capture_output=True,
                timeout=180,
            )

            if compile_result.returncode != 0:
                stderr_tail = compile_result.stderr[-1000:].decode(
                    "utf-8", errors="replace"
                )
                logger.warning(
                    "Module 2 Verilator compile failed (exit %d): %s",
                    compile_result.returncode,
                    stderr_tail,
                )
                return None

            binary = os.path.join(cc_dir, "Vtdaqec")
            if not os.path.exists(binary):
                alt_binary = os.path.join(tmpdir, "Vtdaqec")
                if os.path.exists(alt_binary):
                    binary = alt_binary

            if not os.path.exists(binary):
                logger.warning(
                    "Module 2 Verilator build completed but binary not found"
                )
                return None

            cached_binary = os.path.join(tmpdir, "Vtdaqec")
            shutil.copy(binary, cached_binary)
            _MODULE2_VERILATOR_BINARY_CACHE[cache_key] = cached_binary
            logger.info("Module 2 Verilator binary cached at %s", cached_binary)
            return cached_binary

    except subprocess.TimeoutExpired:
        logger.warning("Module 2 Verilator compile timed out after 180s")
        return None
    except Exception as exc:
        logger.warning("Module 2 Verilator build failed: %s", exc)
        return None


class Module2Cooling:
    """Module 2 TDAQEC cooling controller.

    Computes:
    1. Cooling parameters (gamma_phys, margin) for the Liouvillian
    2. Pulse control parameters (amplitude, duration, shape) for fixed-point creation
    3. Timing envelope (when cooling can be applied during idle windows)
    4. Target qubits (which physical qubits to cool based on FT circuit mapping)

    CRITICAL: Cooling is ONLY applied during idle windows between gate operations.

    Verilator is used as a compiler (compile once → run compiled binary per request).
    """

    def __init__(self, rtl_dir: Optional[str] = None):
        self._rtl_dir = rtl_dir or os.environ.get(
            "MODULE2_RTL_DIR", "/opt/tdaqec/firmware/rtl"
        )
        self._verilator_binary = _build_module2_verilator_binary(self._rtl_dir)
        self._verilator_available = self._verilator_binary is not None
        self._policy_data: Dict[str, Any] = {}
        self._gamma_smoothing: float = 0.85
        self._prev_gamma: Optional[float] = None
        self._defect_history: List[float] = []
        self._circuit_context: CircuitContext = CircuitContext()
        self._code_space_context: Dict[str, Any] = {}

        if self._verilator_available:
            logger.info("Module 2 RTL ready: binary=%s", self._verilator_binary)
        else:
            logger.info("Module 2 RTL not available, using behavioral cooling")

    def set_code_space_context(self, code_context: Dict[str, Any]) -> None:
        self._code_space_context = code_context
        circuit_data = code_context.get("circuit_context")
        if circuit_data:
            self._circuit_context = CircuitContext(circuit_data)
        logger.info(
            "Module 2 code space context set: family=%s d=%d n_qubits=%d idle_windows=%d",
            code_context.get("code_family", "unknown"),
            code_context.get("code_distance", 0),
            code_context.get("n_qubits", 0),
            len(self._circuit_context.idle_windows),
        )

    def set_circuit_context(self, circuit_data: Dict[str, Any]) -> None:
        self._circuit_context = CircuitContext(circuit_data)
        logger.info(
            "Module 2 circuit context updated: idle_windows=%d total_duration_ns=%d",
            len(self._circuit_context.idle_windows),
            self._circuit_context.total_duration_ns,
        )

    def apply_policy(self, policy_data: Dict[str, Any]) -> None:
        self._policy_data.update(policy_data)
        smoothing = policy_data.get("gamma_smoothing")
        if smoothing is not None:
            self._gamma_smoothing = float(smoothing)

    def compute_cooling(
        self,
        syndrome: List[int],
        gamma_cool: float,
        margin: float,
        code_context: Optional[Dict[str, Any]] = None,
        circuit_context: Optional[Dict[str, Any]] = None,
        tau_fb_ns: Optional[int] = None,
        gamma_phys: Optional[float] = None,
    ) -> Dict[str, Any]:
        """Compute cooling + pulse control parameters + timing envelope.

        Args:
            syndrome: syndrome bits from Module 1
            gamma_cool: base cooling rate (renamed from gamma_base for TDAQEC2 consistency)
            margin: CKL safety margin
            code_context: code space context (code_family, code_distance, stabilizer_layout)
            circuit_context: FT circuit context (gate_schedule, idle_windows, qubit_mapping)
            tau_fb_ns: measured or estimated feedback latency in nanoseconds
                       (TDAQEC1 Theorem 2: entropy-aware threshold requires this)
            gamma_phys: physical error rate (required for CKL balance check;
                       if not provided, estimated from syndrome defect rate)

        Returns:
            Dict with cooling params, pulse params, and timing envelope.
        """
        if code_context and code_context != self._code_space_context:
            self.set_code_space_context(code_context)
        if circuit_context:
            self.set_circuit_context(circuit_context)

        if gamma_phys is None:
            n = max(1, len(syndrome))
            gamma_phys = sum(syndrome) / n * 0.001

        gamma_threshold = gamma_phys * (1.0 + margin)
        if tau_fb_ns is not None and tau_fb_ns > 0:
            tau_ref_ns = 1000.0
            gamma_threshold *= 1.0 + tau_fb_ns / tau_ref_ns

        if gamma_cool < gamma_threshold:
            logger.warning(
                "CKL balance violation: gamma_cool=%.6f < gamma_threshold=%.6f "
                "(gamma_phys=%.6f, margin=%.2f, tau_fb=%s ns). Clamping to threshold.",
                gamma_cool,
                gamma_threshold,
                gamma_phys,
                margin,
                tau_fb_ns if tau_fb_ns is not None else "N/A",
            )
            gamma_cool = gamma_threshold

        if self._verilator_available:
            return self._rtl_cooling(syndrome, gamma_cool, margin)
        return self._behavioral_cooling(syndrome, gamma_cool, margin)

    def _rtl_cooling(
        self,
        syndrome: List[int],
        gamma_base: float,
        margin: float,
    ) -> Dict[str, Any]:
        if not self._verilator_available or not self._verilator_binary:
            return self._behavioral_cooling(syndrome, gamma_base, margin)
        try:
            payload = self._build_rtl_payload(syndrome, gamma_base, margin)
            result = subprocess.run(
                [self._verilator_binary],
                input=payload.encode(),
                capture_output=True,
                timeout=30.0,
            )
            parsed = self._parse_rtl_output(result.stdout)
            if parsed:
                return parsed
        except Exception as exc:
            logger.warning("RTL cooling failed, falling back to behavioral: %s", exc)
        return self._behavioral_cooling(syndrome, gamma_base, margin)

    def _build_rtl_payload(
        self,
        syndrome: List[int],
        gamma_base: float,
        margin: float,
    ) -> str:
        syndrome_str = ",".join(str(b) for b in syndrome)
        ctx = self._code_space_context
        cc = self._circuit_context
        return (
            f"{syndrome_str}\n"
            f"{gamma_base}\n{margin}\n"
            f"{ctx.get('code_distance', 3)}\n"
            f"{ctx.get('n_stabilizers', 0)}\n"
            f"{cc.total_duration_ns}\n"
            f"{len(cc.idle_windows)}\n"
        )

    def _parse_rtl_output(self, out: bytes) -> Optional[Dict[str, Any]]:
        try:
            parts = out.decode().strip().split(",")
            if len(parts) >= 12:
                return {
                    "gamma_phys": float(parts[0]),
                    "margin_q1_15": float(parts[1]),
                    "defect_rate_observed": float(parts[2]),
                    "v_total": int(float(parts[3])),
                    "pulse_amplitude": float(parts[4]),
                    "pulse_duration_ns": int(float(parts[5])),
                    "pulse_shape": PULSE_SHAPES[int(parts[6])]
                    if int(parts[6]) < len(PULSE_SHAPES)
                    else PULSE_SHAPE_GAUSSIAN,
                    "repetition_count": int(float(parts[7])),
                    "cooling_efficiency": float(parts[8]) if len(parts) > 8 else 0.8,
                    "defect_rate_avg": float(parts[9]) if len(parts) > 9 else 0.0,
                    "defect_variance": float(parts[10]) if len(parts) > 10 else 0.0,
                    "pulse_sigma_ns": int(float(parts[11])) if len(parts) > 11 else 8,
                }
        except (ValueError, IndexError):
            pass
        return None

    def _behavioral_cooling(
        self,
        syndrome: List[int],
        gamma_cool: float,
        margin: float,
    ) -> Dict[str, Any]:
        ctx = self._code_space_context
        cc = self._circuit_context

        n = max(1, len(syndrome))
        defect_rate = sum(syndrome) / n
        self._defect_history.append(defect_rate)
        if len(self._defect_history) > 64:
            self._defect_history = self._defect_history[-64:]

        avg_defect = sum(self._defect_history) / len(self._defect_history)
        defect_variance = sum(
            (d - avg_defect) ** 2 for d in self._defect_history
        ) / len(self._defect_history)
        defect_trend = 0.0
        if len(self._defect_history) >= 4:
            recent = self._defect_history[-4:]
            older = (
                self._defect_history[-8:-4]
                if len(self._defect_history) >= 8
                else self._defect_history[:4]
            )
            if older:
                defect_trend = (sum(recent) / len(recent)) - (sum(older) / len(older))

        gamma_raw = gamma_cool * (1.0 + defect_rate * 0.5 + defect_trend * 0.3)
        if avg_defect > 0.3:
            gamma_raw *= 1.2
        elif avg_defect < 0.05:
            gamma_raw *= 0.8

        alpha = self._gamma_smoothing
        if self._prev_gamma is not None:
            gamma_phys = alpha * self._prev_gamma + (1.0 - alpha) * gamma_raw
        else:
            gamma_phys = gamma_raw
        gamma_phys = min(0.5, max(0.001, gamma_phys))
        self._prev_gamma = gamma_phys

        if defect_variance > 0.01:
            adaptive_margin = margin * (1.0 + math.sqrt(defect_variance) * 2.0)
        else:
            adaptive_margin = margin
        adaptive_margin = min(2.0, max(0.1, adaptive_margin))

        v_total = int(defect_rate * 1000) + int(defect_variance * 500)
        cooling_efficiency = 1.0 - min(1.0, defect_rate * 2.0)
        q1_improvement = max(0.0, cooling_efficiency * gamma_phys * 0.1)

        pulse_params = self._compute_pulse_parameters(
            gamma_phys=gamma_phys,
            defect_rate=defect_rate,
            avg_defect=avg_defect,
            code_context=ctx,
        )

        timing_envelope = self._compute_timing_envelope(
            pulse_duration_ns=pulse_params["pulse_duration_ns"],
            repetition_count=pulse_params["repetition_count"],
            inter_pulse_delay_ns=pulse_params["inter_pulse_delay_ns"],
        )

        target_qubits = self._compute_target_qubits(syndrome)
        avoid_qubits = cc.avoid_qubits

        return {
            "gamma_cool": round(gamma_phys, 6),
            "gamma_phys": round(gamma_phys, 6),
            "margin_q1_15": round(adaptive_margin, 4),
            "defect_rate_observed": round(defect_rate, 6),
            "defect_rate_avg": round(avg_defect, 6),
            "defect_variance": round(defect_variance, 6),
            "v_total": v_total,
            "cooling_efficiency": round(cooling_efficiency, 4),
            "q1_improvement": round(q1_improvement, 6),
            "ckl_balance": gamma_phys >= 0.001,
            "spectral_gap_estimate": round(gamma_phys * 0.5, 6),
            "jump_operators": self._derive_jump_operators(syndrome),
            **pulse_params,
            "timing_envelope": timing_envelope.to_dict(),
            "target_qubits": target_qubits,
            "avoid_qubits": avoid_qubits,
        }

    def _derive_jump_operators(self, syndrome: List[int]) -> List[Dict[str, Any]]:
        """Derive TDAQEC2 jump operator structure L_jk = sqrt(gamma) * U_jk * P_j^(-).

        For surface code stabilizers:
          L_X,j = sqrt(gamma_X) * X_j * P_Z^(-),j  (flip data qubit j if Z-stabilizer j is violated)
          L_Z,j = sqrt(gamma_Z) * Z_j * P_X^(-),j  (flip data qubit j if X-stabilizer j is violated)

        Returns partial isometry U_jk and syndrome projector info per active stabilizer.
        """
        n = len(syndrome)
        ops = []
        for j, s in enumerate(syndrome):
            if s == 1:
                stab_type = "Z" if j < (n // 2) else "X"
                pauli = "X" if stab_type == "Z" else "Z"
                ops.append(
                    {
                        "stabilizer_index": j,
                        "stabilizer_type": stab_type,
                        "defect_projector": f"P_{stab_type}{j}^(-)",
                        "partial_isometry": f"{pauli}_{j}",
                        "jump_operator": f"L_{{{stab_type},{j}}} = sqrt(gamma_{stab_type.lower()}) * {pauli}_{j} * P_{stab_type}{j}^(-)",
                    }
                )
        return ops

    def _compute_pulse_parameters(
        self,
        gamma_phys: float,
        defect_rate: float,
        avg_defect: float,
        code_context: Dict[str, Any],
    ) -> Dict[str, Any]:
        code_family = code_context.get("code_family", "surface_code")
        code_distance = code_context.get("code_distance", 3)

        pulse_amplitude = min(
            1.0,
            0.3
            * math.sqrt(gamma_phys / 0.01)
            * (1.5 if defect_rate > 0.1 else 1.2 if defect_rate > 0.05 else 1.0)
            * (1.0 + 0.05 * (code_distance - 3)),
        )

        base_dur = 20 + 4 * code_distance
        gamma_scale = max(0.5, 1.0 - 10 * gamma_phys)
        dur_scale = 1.3 if defect_rate > 0.1 else 1.15 if defect_rate > 0.05 else 1.0
        if avg_defect < 0.01:
            dur_scale *= 0.9
        pulse_duration_ns = max(10, int(base_dur * gamma_scale * dur_scale))

        if defect_rate > 0.1:
            pulse_shape = PULSE_SHAPE_DRAG
        elif gamma_phys > 0.1:
            pulse_shape = PULSE_SHAPE_SQUARE
        else:
            pulse_shape = PULSE_SHAPE_GAUSSIAN

        if pulse_shape == PULSE_SHAPE_DRAG:
            pulse_sigma_ns = max(2, pulse_duration_ns // 5)
        elif pulse_shape == PULSE_SHAPE_GAUSSIAN:
            pulse_sigma_ns = max(2, pulse_duration_ns // 6)
        else:
            pulse_sigma_ns = pulse_duration_ns // 4

        if defect_rate > 0.1:
            repetition_count = 4
        elif defect_rate > 0.05:
            repetition_count = 3
        elif gamma_phys < 0.01 or avg_defect < 0.01:
            repetition_count = 1
        else:
            repetition_count = 2

        inter_pulse_delay_ns = max(2, pulse_duration_ns // 8)
        stabilizer_weight = 4 if code_family == "surface_code" else 2

        return {
            "pulse_amplitude": round(pulse_amplitude, 4),
            "pulse_duration_ns": pulse_duration_ns,
            "pulse_shape": pulse_shape,
            "pulse_sigma_ns": pulse_sigma_ns,
            "repetition_count": repetition_count,
            "inter_pulse_delay_ns": inter_pulse_delay_ns,
            "stabilizer_weight": stabilizer_weight,
        }

    def _compute_timing_envelope(
        self,
        pulse_duration_ns: int,
        repetition_count: int,
        inter_pulse_delay_ns: int,
    ) -> TimingEnvelope:
        cc = self._circuit_context
        target_qubits = cc.get_active_qubits()
        avoid_qubits = cc.avoid_qubits

        if not cc.idle_windows:
            return TimingEnvelope(
                earliest_start_ns=0,
                latest_end_ns=0,
                cooling_slot_available=False,
                target_qubits=target_qubits,
                avoid_qubits=avoid_qubits,
                warning="no_idle_windows_circuit_context_missing",
            )

        total_pulse_ns = (
            pulse_duration_ns * repetition_count
            + inter_pulse_delay_ns * max(0, repetition_count - 1)
        )

        for window in cc.idle_windows:
            if window.can_fit(
                pulse_duration_ns, repetition_count, inter_pulse_delay_ns
            ):
                warning = None
                slack = window.duration_ns - total_pulse_ns
                if slack < total_pulse_ns * 0.2:
                    warning = "tight_fit_in_idle_window"

                return TimingEnvelope(
                    earliest_start_ns=window.start_ns,
                    latest_end_ns=window.end_ns,
                    cooling_slot_available=True,
                    target_qubits=target_qubits,
                    avoid_qubits=avoid_qubits,
                    warning=warning,
                )

        return TimingEnvelope(
            earliest_start_ns=0,
            latest_end_ns=0,
            cooling_slot_available=False,
            target_qubits=target_qubits,
            avoid_qubits=avoid_qubits,
            warning=f"no_idle_window_fits_pulse_{total_pulse_ns}ns",
        )

    def _compute_target_qubits(self, syndrome: List[int]) -> List[int]:
        cc = self._circuit_context
        active_qubits = cc.get_active_qubits()

        if cc.stabilizer_qubits and syndrome:
            target_set: set = set()
            for i, bit in enumerate(syndrome):
                if bit and i in cc.stabilizer_qubits:
                    target_set.update(cc.stabilizer_qubits[i])
            if target_set:
                return sorted(target_set - set(cc.avoid_qubits))

        return sorted(set(active_qubits) - set(cc.avoid_qubits))

    def get_code_space_context(self) -> Dict[str, Any]:
        return self._code_space_context.copy()

    def get_circuit_context(self) -> CircuitContext:
        return self._circuit_context
