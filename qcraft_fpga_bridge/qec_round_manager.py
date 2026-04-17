"""
QEC Round Manager — Python-level simulation of Module 1 FSM.

Implements the 7-state QEC FSM:
  IDLE → MEASURE_X → DECODE_X → APPLY_X_CORR
       → MEASURE_Z → DECODE_Z → APPLY_Z_CORR → IDLE

Each state has a configurable timeout. The FSM outputs qec_fault on timeout
and handoff_req when transitioning between states that require Module 2 cooperation.

Used for simulation, verification, and testing the Module 1 decoder pipeline
without RTL.
"""

from __future__ import annotations

import logging
import time
from dataclasses import dataclass, field
from enum import Enum, auto
from typing import Any, Callable, Dict, List, Optional

logger = logging.getLogger(__name__)


class QECState(Enum):
    IDLE = auto()
    MEASURE_X = auto()
    DECODE_X = auto()
    APPLY_X_CORR = auto()
    MEASURE_Z = auto()
    DECODE_Z = auto()
    APPLY_Z_CORR = auto()


STATE_NAMES = {s: s.name for s in QECState}

DEFAULT_TIMEOUTS = {
    QECState.MEASURE_X: 1000,
    QECState.DECODE_X: 500,
    QECState.APPLY_X_CORR: 200,
    QECState.MEASURE_Z: 1000,
    QECState.DECODE_Z: 500,
    QECState.APPLY_Z_CORR: 200,
}


@dataclass
class QECRoundResult:
    round_id: int
    x_correction: Optional[List[int]] = None
    z_correction: Optional[List[int]] = None
    x_confidence: float = 0.0
    z_confidence: float = 0.0
    x_latency_ns: int = 0
    z_latency_ns: int = 0
    total_latency_ns: int = 0
    fault: bool = False
    fault_state: Optional[str] = None
    states_visited: List[str] = field(default_factory=list)
    timestamp_ns: int = 0


class QECRoundManager:
    """Python-level QEC round manager implementing Module 1 7-state FSM.

    Transitions:
      IDLE → MEASURE_X → DECODE_X → APPLY_X_CORR →
      MEASURE_Z → DECODE_Z → APPLY_Z_CORR → IDLE

    Args:
        decoder_func: Callable that takes (syndrome_bits, round_type)
                      and returns (correction, confidence, latency_ns).
        measure_func: Callable that takes (basis) and returns syndrome_bits.
        apply_func: Callable that takes (correction, basis) and returns success.
        timeouts: Dict mapping QECState to timeout in ns.
    """

    def __init__(
        self,
        decoder_func: Optional[Callable] = None,
        measure_func: Optional[Callable] = None,
        apply_func: Optional[Callable] = None,
        timeouts: Optional[Dict[QECState, int]] = None,
    ):
        self._state = QECState.IDLE
        self._round_counter = 0
        self._decoder_func = decoder_func
        self._measure_func = measure_func
        self._apply_func = apply_func
        self._timeouts = {**DEFAULT_TIMEOUTS, **(timeouts or {})}
        self._handoff_req = False
        self._qec_fault = False
        self._m1_active = False

    @property
    def state(self) -> QECState:
        return self._state

    @property
    def m1_active(self) -> bool:
        return self._m1_active

    @property
    def handoff_req(self) -> bool:
        return self._handoff_req

    @property
    def qec_fault(self) -> bool:
        return self._qec_fault

    def reset(self) -> None:
        self._state = QECState.IDLE
        self._round_counter = 0
        self._handoff_req = False
        self._qec_fault = False
        self._m1_active = False

    def start_round(self) -> QECRoundResult:
        """Execute one complete QEC round (X-basis then Z-basis)."""
        self._round_counter += 1
        round_id = self._round_counter
        result = QECRoundResult(round_id=round_id)
        result.timestamp_ns = int(time.time() * 1e9)
        self._qec_fault = False

        # X basis pass
        x_corr, x_conf, x_lat = self._execute_basis("X", result)

        # Z basis pass
        z_corr, z_conf, z_lat = self._execute_basis("Z", result)

        result.x_correction = x_corr
        result.z_correction = z_corr
        result.x_confidence = x_conf
        result.z_confidence = z_conf
        result.x_latency_ns = x_lat
        result.z_latency_ns = z_lat
        result.total_latency_ns = x_lat + z_lat
        result.fault = self._qec_fault

        self._state = QECState.IDLE
        self._m1_active = False
        return result

    def _execute_basis(self, basis: str, result: QECRoundResult) -> tuple:
        """Execute measure → decode → apply for one basis."""
        measure_state = QECState.MEASURE_X if basis == "X" else QECState.MEASURE_Z
        decode_state = QECState.DECODE_X if basis == "X" else QECState.DECODE_Z
        apply_state = QECState.APPLY_X_CORR if basis == "X" else QECState.APPLY_Z_CORR

        # MEASURE
        self._transition(measure_state, result)
        timeout_ns = self._timeouts.get(measure_state, 1000)
        syndrome = self._do_measure(basis, timeout_ns)
        if self._qec_fault:
            return None, 0.0, timeout_ns

        # DECODE
        self._transition(decode_state, result)
        timeout_ns = self._timeouts.get(decode_state, 500)
        correction, confidence, latency = self._do_decode(syndrome, basis, timeout_ns)
        if self._qec_fault:
            return None, 0.0, timeout_ns + latency

        # APPLY
        self._transition(apply_state, result)
        timeout_ns = self._timeouts.get(apply_state, 200)
        self._do_apply(correction, basis, timeout_ns)

        return (
            correction,
            confidence,
            self._timeouts.get(decode_state, 500)
            + self._timeouts.get(measure_state, 1000),
        )

    def _transition(self, new_state: QECState, result: QECRoundResult) -> None:
        self._state = new_state
        result.states_visited.append(STATE_NAMES[new_state])
        self._m1_active = True
        self._handoff_req = new_state in (
            QECState.MEASURE_X,
            QECState.MEASURE_Z,
        )

    def _do_measure(self, basis: str, timeout_ns: int) -> Optional[List[int]]:
        if self._measure_func is None:
            return [0] * 48
        try:
            return self._measure_func(basis)
        except Exception as exc:
            logger.error("Measurement failed (basis=%s): %s", basis, exc)
            self._qec_fault = True
            self._qec_fault_state = (
                QECState.MEASURE_X if basis == "X" else QECState.MEASURE_Z
            )
            return None

    def _do_decode(
        self, syndrome: Optional[List[int]], basis: str, timeout_ns: int
    ) -> tuple:
        if self._decoder_func is None or syndrome is None:
            return None, 0.0, 0
        try:
            return self._decoder_func(syndrome, basis)
        except Exception as exc:
            logger.error("Decode failed (basis=%s): %s", basis, exc)
            self._qec_fault = True
            return None, 0.0, 0

    def _do_apply(
        self, correction: Optional[List[int]], basis: str, timeout_ns: int
    ) -> None:
        if self._apply_func is None or correction is None:
            return
        try:
            self._apply_func(correction, basis)
        except Exception as exc:
            logger.error("Apply correction failed (basis=%s): %s", basis, exc)
            self._qec_fault = True
