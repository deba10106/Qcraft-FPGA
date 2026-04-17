"""Experience record adapter: expands 4-field RTL records to 64-byte cloud format (I-3).

The RTL experience_buffer.sv stores 4 fields per record:
  v_total (Q8.8), defect_count (uint8), action (uint4), reward (Q8.8)

The cloud Module2CoolingEnvironment expects rich ExperienceRecord with 64+ bytes
including derived TDAQEC2 features. This adapter performs the expansion by
computing derived fields from consecutive RTL records and current device config.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import List, Optional


@dataclass
class RTLExperienceRecord:
    v_total_q8_8: int
    defect_count: int
    action: int
    reward_q8_8: int


@dataclass
class CloudExperienceRecord:
    v_total: float
    v_delta: float
    defect_count: int
    defect_rate: float
    action: int
    last_action: int
    action_delta: int
    reward: float
    gamma_cool: float
    spectral_gap_est: float
    leakage_deviation: float
    robustness_violation: bool
    power_consumed: float
    tau_fb_ns: float


def expand_rtl_to_cloud(
    records: List[RTLExperienceRecord],
    *,
    gamma_phys: float = 0.001,
    margin: float = 0.1,
    tau_fb_ns: float = 0.0,
    tau_ref_ns: float = 1.0,
    delta_l0: float = 0.1,
    epsilon: float = 0.001,
    robustness_threshold: float = 0.5,
    max_cooling_power: float = 1.0,
) -> List[CloudExperienceRecord]:
    """Expand RTL 4-field records to 64-byte cloud format.

    Derived fields are computed from:
    - v_delta: difference between consecutive v_total values
    - defect_rate: time derivative of defect_count (approximated from consecutive records)
    - gamma_cool: computed from action scale factor + TDAQEC1 latency-aware threshold
    - spectral_gap_est: gamma_cool * delta_l0 (TDAQEC2 Thm 3 surrogate)
    - leakage_deviation: |expected - actual| leakage (TDAQEC2 Thm 4 surrogate)
    - robustness_violation: deviation > threshold (TDAQEC2 Thm 4)
    - power_consumed: cooling power proxy
    """
    gamma_threshold = (
        gamma_phys * (1.0 + margin) * (1.0 + tau_fb_ns / max(1e-9, tau_ref_ns))
    )
    cloud_records: List[CloudExperienceRecord] = []

    for i, rec in enumerate(records):
        v_total = rec.v_total_q8_8 / 256.0
        reward = rec.reward_q8_8 / 256.0

        v_delta = 0.0
        last_action = 0
        if i > 0:
            prev = records[i - 1]
            v_delta = v_total - (prev.v_total_q8_8 / 256.0)
            last_action = prev.action
        action_delta = rec.action - last_action

        n_actions = 16
        scale_factor = 1.0 + (1.5 * rec.action / max(1, n_actions - 1))
        gamma_cool = max(gamma_threshold, gamma_phys * scale_factor)

        spectral_gap_est = gamma_cool * delta_l0

        expected_leakage = epsilon / max(1e-9, gamma_cool)
        actual_leakage = v_total / max(1, rec.defect_count + 1)
        leakage_deviation = abs(actual_leakage - expected_leakage)

        robustness_violation = leakage_deviation > robustness_threshold

        power_consumed = min(1.0, gamma_cool / max(1e-9, max_cooling_power))

        defect_rate = 0.0
        if i > 0:
            dt = 1
            defect_rate = (rec.defect_count - records[i - 1].defect_count) / max(1, dt)

        cloud_records.append(
            CloudExperienceRecord(
                v_total=v_total,
                v_delta=v_delta,
                defect_count=rec.defect_count,
                defect_rate=defect_rate,
                action=rec.action,
                last_action=last_action,
                action_delta=action_delta,
                reward=reward,
                gamma_cool=gamma_cool,
                spectral_gap_est=spectral_gap_est,
                leakage_deviation=leakage_deviation,
                robustness_violation=robustness_violation,
                power_consumed=power_consumed,
                tau_fb_ns=tau_fb_ns,
            )
        )

    return cloud_records


def compute_robustness_threshold_i6(
    *,
    code_distance: int = 5,
    epsilon: float = 0.001,
    gamma_cool: float = 0.01,
) -> float:
    """I-6: Compute robustness threshold from TDAQEC2 Theorem 4.

    Theorem 4 states: leakage <= C * epsilon / gamma
    For surface codes: C ~ d^2 / (d^2 - 1)

    Returns threshold in [0,1] (matches Q8.8 normalized range).
    """
    c_factor = code_distance**2 / max(1, code_distance**2 - 1)
    threshold = c_factor * epsilon / max(1e-9, gamma_cool)
    return min(1.0, max(0.0, threshold))
