"""
QEC session store — manages session lifecycle, syndrome/correction state.
Module 1 (decoder) and Module 2 (TDAQEC cooling) operate within each session.
"""

from __future__ import annotations

import threading
import uuid
from dataclasses import dataclass, field
from datetime import datetime, timedelta
from enum import Enum
from typing import Any, Dict, List, Optional

import numpy as np


class CodeFamily(str, Enum):
    SURFACE_CODE = "surface_code"
    REPETITION = "repetition"


class SessionStatus(str, Enum):
    ACTIVE = "active"
    COMPLETED = "completed"
    FAILED = "failed"


@dataclass
class QECSession:
    session_id: str
    backend_id: str
    code_family: CodeFamily
    code_distance: int
    status: SessionStatus
    created_at: datetime
    current_round: int = 0
    max_rounds: int = 100
    seed: Optional[int] = None

    syndrome_history: List[List[int]] = field(default_factory=list)
    correction_history: List[List[int]] = field(default_factory=list)
    cooling_params_history: List[Dict[str, Any]] = field(default_factory=list)
    last_accessed_at: datetime = field(default_factory=datetime.utcnow)

    n_stabilizers: int = 0
    last_syndrome: Optional[List[int]] = None
    last_correction: Optional[List[int]] = None
    last_cooling_params: Dict[str, Any] = field(default_factory=dict)

    m1_decoder_mode: str = "builtin"
    m2_gamma_phys: float = 0.01
    m2_margin_q1_15: float = 1.0
    error_rate_estimate: float = 0.01

    code_space_context: Dict[str, Any] = field(default_factory=dict)

    def num_stabilizers(self) -> int:
        if self.n_stabilizers > 0:
            return self.n_stabilizers
        if self.code_family == CodeFamily.SURFACE_CODE:
            return max(4, 2 * (self.code_distance**2 - 1))
        return max(2, self.code_distance - 1)

    def next_round(self) -> None:
        self.current_round += 1

    def is_complete(self) -> bool:
        return self.current_round >= self.max_rounds


class QECSessionStore:
    DEFAULT_TTL = timedelta(hours=24)

    def __init__(self, ttl: Optional[timedelta] = None) -> None:
        self._sessions: Dict[str, QECSession] = {}
        self._lock = threading.Lock()
        self._ttl = ttl or self.DEFAULT_TTL

    def create_session(
        self,
        backend_id: str,
        code_family: str,
        code_distance: int,
        max_rounds: int = 100,
        seed: Optional[int] = None,
        m1_decoder_mode: str = "builtin",
        m2_gamma_phys: float = 0.01,
        m2_margin_q1_15: float = 1.0,
        stabilizer_layout: Optional[Dict[str, Any]] = None,
        n_qubits: Optional[int] = None,
    ) -> QECSession:
        with self._lock:
            session_id = str(uuid.uuid4())
            cf = CodeFamily(code_family)
            session = QECSession(
                session_id=session_id,
                backend_id=backend_id,
                code_family=cf,
                code_distance=code_distance,
                status=SessionStatus.ACTIVE,
                created_at=datetime.utcnow(),
                max_rounds=max_rounds,
                seed=seed,
                m1_decoder_mode=m1_decoder_mode,
                m2_gamma_phys=m2_gamma_phys,
                m2_margin_q1_15=m2_margin_q1_15,
            )
            n_qubits_actual = n_qubits
            if n_qubits_actual is None:
                n_qubits_actual = (
                    code_distance * code_distance
                    if cf == CodeFamily.SURFACE_CODE
                    else code_distance + 1
                )
            session.code_space_context = {
                "code_family": code_family,
                "code_distance": code_distance,
                "n_qubits": n_qubits_actual,
                "n_stabilizers": session.num_stabilizers(),
                "stabilizer_layout": stabilizer_layout or {},
            }
            session.n_stabilizers = session.num_stabilizers()
            self._sessions[session_id] = session
            return session

    def get(self, session_id: str) -> Optional[QECSession]:
        with self._lock:
            session = self._sessions.get(session_id)
            if session is not None:
                session.last_accessed_at = datetime.utcnow()
            return session

    def cleanup_expired(self) -> int:
        now = datetime.utcnow()
        expired_ids: List[str] = []
        with self._lock:
            for sid, session in self._sessions.items():
                if session.status != SessionStatus.ACTIVE:
                    idle = now - session.last_accessed_at
                    if idle > self._ttl:
                        expired_ids.append(sid)
            for sid in expired_ids:
                del self._sessions[sid]
        return len(expired_ids)

    def end_session(
        self, session_id: str, status: SessionStatus = SessionStatus.COMPLETED
    ) -> bool:
        with self._lock:
            session = self._sessions.get(session_id)
            if session is None:
                return False
            session.status = status
            return True

    def list_sessions(self) -> List[Dict[str, Any]]:
        with self._lock:
            return [
                {
                    "session_id": s.session_id,
                    "backend_id": s.backend_id,
                    "code_family": s.code_family.value,
                    "code_distance": s.code_distance,
                    "status": s.status.value,
                    "current_round": s.current_round,
                    "max_rounds": s.max_rounds,
                    "created_at": s.created_at.isoformat(),
                }
                for s in sorted(
                    self._sessions.values(), key=lambda x: x.created_at, reverse=True
                )
            ]

    def get_session_summary(self, session_id: str) -> Optional[Dict[str, Any]]:
        session = self.get(session_id)
        if session is None:
            return None
        return {
            "session_id": session.session_id,
            "backend_id": session.backend_id,
            "code_family": session.code_family.value,
            "code_distance": session.code_distance,
            "status": session.status.value,
            "current_round": session.current_round,
            "max_rounds": session.max_rounds,
            "n_stabilizers": session.num_stabilizers(),
            "total_syndrome_bits": len(session.syndrome_history)
            * session.num_stabilizers(),
            "total_corrections": sum(len(c) for c in session.correction_history),
            "m1_decoder_mode": session.m1_decoder_mode,
            "m2_gamma_phys": session.m2_gamma_phys,
            "m2_margin_q1_15": session.m2_margin_q1_15,
            "estimated_physical_error_rate": session.error_rate_estimate,
        }
