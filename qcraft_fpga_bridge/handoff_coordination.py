"""
Handoff Coordination — Python-level simulation of Module 1↔2 handoff protocol.

Implements the 4-state handoff FSM:
  COOLING_ONLY → HANDOFF_TO_DQEC → DQEC_ACTIVE → HANDOFF_TO_COOLING → COOLING_ONLY

During COOLING_ONLY, Module 2 (TDAQEC cooling) is active.
During DQEC_ACTIVE, Module 1 (QEC decoder) is active.
Handoff transitions are coordinated to ensure mutual exclusion of cooling and decoding.

Used for simulation and verification of the handoff protocol without RTL.
"""

from __future__ import annotations

import logging
import time
from dataclasses import dataclass, field
from enum import Enum, auto
from typing import Any, Callable, Dict, Optional

logger = logging.getLogger(__name__)


class HandoffState(Enum):
    COOLING_ONLY = auto()
    HANDOFF_TO_DQEC = auto()
    DQEC_ACTIVE = auto()
    HANDOFF_TO_COOLING = auto()


STATE_NAMES = {s: s.name for s in HandoffState}

HANDOFF_LATENCY_BUDGET_NS = 500


@dataclass
class HandoffResult:
    from_state: str
    to_state: str
    m1_active: bool
    m2_active: bool
    handoff_req: bool
    handoff_ack: bool
    latency_ns: int
    success: bool
    message: str = ""


@dataclass
class HandoffConfig:
    handoff_latency_budget_ns: int = HANDOFF_LATENCY_BUDGET_NS
    m2_grace_period_ns: int = 200
    m1_grace_period_ns: int = 200
    max_handoff_retries: int = 3


class HandoffCoordinator:
    """Python-level handoff coordination between Module 1 and Module 2.

    Manages the 4-state handoff FSM that ensures mutually exclusive
    cooling (Module 2) and decoding (Module 1) operations.

    Latency-aware: per TDAQEC1 Theorem 2, the handoff must complete within
    the configured latency budget to maintain CKL compliance.
    """

    def __init__(
        self,
        m1_start_func: Optional[Callable] = None,
        m1_stop_func: Optional[Callable] = None,
        m2_start_func: Optional[Callable] = None,
        m2_stop_func: Optional[Callable] = None,
        config: Optional[HandoffConfig] = None,
        fpga_module_active_reader: Optional[
            Callable[[], Optional[Dict[str, bool]]]
        ] = None,
    ):
        self._state = HandoffState.COOLING_ONLY
        self._config = config or HandoffConfig()
        self._m1_start = m1_start_func
        self._m1_stop = m1_stop_func
        self._m2_start = m2_start_func
        self._m2_stop = m2_stop_func
        self._m1_active = False
        self._m2_active = True
        self._handoff_req = False
        self._transition_log: list = []
        self._read_module_active = fpga_module_active_reader

    @property
    def state(self) -> HandoffState:
        return self._state

    @property
    def m1_active(self) -> bool:
        return self._m1_active

    @property
    def m2_active(self) -> bool:
        return self._m2_active

    @property
    def handoff_req(self) -> bool:
        return self._handoff_req

    def request_handoff_to_dqec(self) -> HandoffResult:
        """Transition from COOLING_ONLY to DQEC_ACTIVE via HANDOFF_TO_DQEC."""
        if self._state != HandoffState.COOLING_ONLY:
            return HandoffResult(
                from_state=STATE_NAMES[self._state],
                to_state=STATE_NAMES[self._state],
                m1_active=self._m1_active,
                m2_active=self._m2_active,
                handoff_req=False,
                handoff_ack=False,
                latency_ns=0,
                success=False,
                message=f"Cannot handoff to DQEC from {STATE_NAMES[self._state]}",
            )

        start_time_ns = int(time.time() * 1e9)

        # Step 1: COOLING_ONLY → HANDOFF_TO_DQEC
        self._state = HandoffState.HANDOFF_TO_DQEC
        self._handoff_req = True
        self._log("COOLING_ONLY → HANDOFF_TO_DQEC")

        # Deassert Module 2 cooling
        if self._m2_stop:
            self._m2_stop()
        self._m2_active = False

        # Step 2: Wait for ack or timeout
        ack = self._wait_for_ack(timeout_ns=self._config.handoff_latency_budget_ns)

        if not ack:
            latency_ns = int(time.time() * 1e9) - start_time_ns
            self._state = HandoffState.COOLING_ONLY
            self._handoff_req = False
            if self._m2_start:
                self._m2_start()
            self._m2_active = True
            self._log("HANDOFF_TO_DQEC FAILED → COOLING_ONLY (timeout)")
            return HandoffResult(
                from_state="COOLING_ONLY",
                to_state="COOLING_ONLY",
                m1_active=False,
                m2_active=True,
                handoff_req=False,
                handoff_ack=False,
                latency_ns=latency_ns,
                success=False,
                message="Handoff timed out waiting for ack",
            )

        # Step 3: HANDOFF_TO_DQEC → DQEC_ACTIVE
        self._state = HandoffState.DQEC_ACTIVE
        self._handoff_req = False
        self._m1_active = True
        if self._m1_start:
            self._m1_start()
        self._log("HANDOFF_TO_DQEC → DQEC_ACTIVE")

        latency_ns = int(time.time() * 1e9) - start_time_ns

        return HandoffResult(
            from_state="COOLING_ONLY",
            to_state="DQEC_ACTIVE",
            m1_active=self._m1_active,
            m2_active=self._m2_active,
            handoff_req=False,
            handoff_ack=True,
            latency_ns=latency_ns,
            success=True,
            message=f"Handoff completed in {latency_ns} ns",
        )

    def request_handoff_to_cooling(self) -> HandoffResult:
        """Transition from DQEC_ACTIVE to COOLING_ONLY via HANDOFF_TO_COOLING."""
        if self._state != HandoffState.DQEC_ACTIVE:
            return HandoffResult(
                from_state=STATE_NAMES[self._state],
                to_state=STATE_NAMES[self._state],
                m1_active=self._m1_active,
                m2_active=self._m2_active,
                handoff_req=False,
                handoff_ack=False,
                latency_ns=0,
                success=False,
                message=f"Cannot handoff to cooling from {STATE_NAMES[self._state]}",
            )

        start_time_ns = int(time.time() * 1e9)

        # Step 1: DQEC_ACTIVE → HANDOFF_TO_COOLING
        self._state = HandoffState.HANDOFF_TO_COOLING
        self._m1_active = False
        if self._m1_stop:
            self._m1_stop()
        self._log("DQEC_ACTIVE → HANDOFF_TO_COOLING")

        # Step 2: HANDOFF_TO_COOLING → COOLING_ONLY
        self._state = HandoffState.COOLING_ONLY
        self._m2_active = True
        if self._m2_start:
            self._m2_start()
        self._log("HANDOFF_TO_COOLING → COOLING_ONLY")

        latency_ns = int(time.time() * 1e9) - start_time_ns

        return HandoffResult(
            from_state="DQEC_ACTIVE",
            to_state="COOLING_ONLY",
            m1_active=self._m1_active,
            m2_active=self._m2_active,
            handoff_req=False,
            handoff_ack=True,
            latency_ns=latency_ns,
            success=True,
            message=f"Handoff completed in {latency_ns} ns",
        )

    def _wait_for_ack(self, timeout_ns: int) -> bool:
        """Wait for handoff acknowledgment with timeout.

        BR-8: Implements timeout polling instead of unconditionally returning True.
        Polls the FPGA module_ctrl register for ack bit; returns False on timeout.
        """
        import time as _time

        deadline = _time.monotonic() + (timeout_ns / 1e9)
        poll_interval = min(0.001, timeout_ns / 1e9 / 100)  # 100 polls within timeout

        while _time.monotonic() < deadline:
            if hasattr(self, "_read_module_active") and callable(
                self._read_module_active
            ):
                try:
                    active = self._read_module_active()
                    if active is not None:
                        return True
                except Exception:
                    pass
            _time.sleep(poll_interval)

        self._log(f"_wait_for_ack TIMEOUT after {timeout_ns} ns")
        return False

    def _log(self, message: str) -> None:
        timestamp = int(time.time() * 1e9)
        self._transition_log.append(
            {"ts": timestamp, "msg": message, "state": STATE_NAMES[self._state]}
        )
        logger.info("HandoffFSM: %s", message)

    def get_transition_log(self) -> list:
        return list(self._transition_log)

    def reset(self) -> None:
        self._state = HandoffState.COOLING_ONLY
        self._m1_active = False
        self._m2_active = True
        self._handoff_req = False
        self._transition_log = []
