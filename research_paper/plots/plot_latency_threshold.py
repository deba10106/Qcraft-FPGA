#!/usr/bin/env python3
# Copyright (c) 2025 Debasis Mondal. All rights reserved.
# Proprietary Software — Use restricted. See LICENSE.

import argparse
import os
import numpy as np
import matplotlib.pyplot as plt


def required_cooling_vs_latency(dS_err: float, k_max: int) -> tuple[np.ndarray, np.ndarray]:
    # From Eq. (latency-threshold): dS_cool >= max over windows length k_l of sum dS_err[n+j]
    # For a constant per-step dS_err, requirement per actuation is k_l * dS_err
    k = np.arange(1, k_max + 1)
    req = k * dS_err
    return k, req


def main():
    parser = argparse.ArgumentParser(description="Plot required cooling per actuation vs latency window length k_l")
    parser.add_argument("--dS_err", type=float, default=1.0e-4, help="Per-step entropy injection (nat)")
    parser.add_argument("--k_max", type=int, default=30, help="Max latency window length k_l")
    parser.add_argument("--out", type=str, default="../figures/latency_threshold.png", help="Output figure path")

    args = parser.parse_args()

    k, req = required_cooling_vs_latency(args.dS_err, args.k_max)

    plt.rcParams.update({
        "font.size": 12,
        "axes.titlesize": 13,
        "axes.labelsize": 12,
        "xtick.labelsize": 11,
        "ytick.labelsize": 11,
        "legend.fontsize": 11,
    })
    fig = plt.figure(figsize=(6.5, 6.5))
    ax = fig.add_subplot(1, 1, 0 + 1)
    ax.plot(k, req, marker="o", markersize=4, linewidth=2, color="tab:purple", label=r"Requirement: $\Delta S_{cool} \geq k_\ell\,\Delta S_{err}$")
    ax.set_xlabel(r"Latency window length $k_\ell$")
    ax.set_ylabel(r"Required per-actuation $\Delta S_{cool}$ (nat)")
    ax.set_title("Latency-aware cooling requirement")
    ax.grid(True, ls=":", alpha=0.4)
    ax.legend(frameon=True, loc="upper left")
    # Aggressive trimming of margins to maximize visible width
    fig.subplots_adjust(left=0.12, right=0.98, top=0.92, bottom=0.14)

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    plt.savefig(args.out, dpi=300, bbox_inches="tight", pad_inches=0.0)
    print(f"Saved {args.out}")


if __name__ == "__main__":
    main()