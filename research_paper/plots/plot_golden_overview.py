#!/usr/bin/env python3
# Copyright (c) 2025 Debasis Mondal. All rights reserved.
# Proprietary Software — Use restricted. See LICENSE.

import os
import numpy as np
import matplotlib.pyplot as plt


def main():
    # Time axis
    t = np.arange(0, 16, 1.0)

    # (a) Error injection spikes (arbitrary but illustrative)
    spikes = np.array([0.5, 0.2, 0.7, 0.1, 0.4, 0.6, 0.3, 0.2, 0.1, 0.35, 0.25, 0.15, 0.45, 0.2, 0.1, 0.05])

    # (b) Sliding-window positive-part accumulation E+(t) (simple smoothed proxy)
    # Use a moving-window sum over last k_l=4 steps of positive increments
    k_l = 4
    dS_err = spikes.copy()
    Eplus = np.zeros_like(dS_err)
    for i in range(len(dS_err)):
        start = max(0, i - k_l + 1)
        window = dS_err[start:i+1]
        Eplus[i] = np.sum(np.maximum(window, 0.0))

    # (c) Feasibility lines: eta P vs lambdabar (constants for schematic)
    etaP = 0.9 + 0.02 * np.arange(len(t)) / len(t)  # gentle increasing
    lambdabar = np.full_like(t, 0.8, dtype=float)

    # (d) Actuation pulses (times where both invariants hold)
    pulses = [(6.5, 0.8), (12.5, 0.8)]  # (start, height)

    plt.rcParams.update({
        "font.size": 11,
        "axes.titlesize": 12,
        "axes.labelsize": 11,
        "xtick.labelsize": 10,
        "ytick.labelsize": 10,
        "legend.fontsize": 10,
    })

    fig, axes = plt.subplots(3, 1, figsize=(7.0, 5.8), sharex=True)

    # (a) Error spikes and (b) E+ overlay
    ax0 = axes[0]
    ax0.bar(t, spikes, width=0.7, color="tab:red", alpha=0.8, label=r"$\Delta S_{err}$")
    ax0.plot(t, Eplus, color="tab:blue", linewidth=2.0, label=r"$E^+(t)$")
    # Highlight one latency window for illustration
    ax0.axvspan(3, 6, color="tab:blue", alpha=0.1)
    ax0.set_ylabel("Entropy (nat)")
    ax0.set_title("Golden overview: entropy window and feasibility")
    ax0.legend(loc="upper right", frameon=True)
    ax0.grid(True, ls=":", alpha=0.3)

    # (c) Feasibility: eta P vs lambdabar
    ax1 = axes[1]
    ax1.plot(t, etaP, color="tab:green", linewidth=2.0, label=r"$\eta P$")
    ax1.hlines(lambdabar[0], t[0], t[-1], colors="gray", linestyles="--", label=r"$\bar{\lambda}$")
    ax1.set_ylabel("Rate (nat/s)")
    ax1.legend(loc="upper left", frameon=True)
    ax1.grid(True, ls=":", alpha=0.3)

    # (d) Actuation pulses when both inequalities hold
    ax2 = axes[2]
    ax2.set_ylim(0, 1.2)
    for x, h in pulses:
        ax2.add_patch(plt.Rectangle((x, 0.0), 0.8, h, color="tab:blue"))
    ax2.set_ylabel("Actuation")
    ax2.set_xlabel("Time (arb. units)")
    ax2.grid(True, ls=":", alpha=0.3)

    fig.subplots_adjust(left=0.1, right=0.98, top=0.93, bottom=0.12, hspace=0.2)

    out_dir = os.path.join(os.path.dirname(__file__), "..", "figures")
    os.makedirs(out_dir, exist_ok=True)
    out_path = os.path.join(out_dir, "golden_overview.png")
    plt.savefig(out_path, dpi=300)
    print(f"Saved {out_path}")


if __name__ == "__main__":
    main()
