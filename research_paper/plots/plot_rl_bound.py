#!/usr/bin/env python3
# Copyright (c) 2025 Debasis Mondal. All rights reserved.
# Proprietary Software — Use restricted. See LICENSE.

import argparse
import os
import numpy as np
import matplotlib.pyplot as plt


def rl_entropy_bound(n_max: int,
                     m_eff: float,
                     sigma: float,
                     delta: float) -> np.ndarray:
    n = np.arange(1, n_max + 1)
    # High-probability upper bound on Delta S_L[n] := S_L[n] - S_L[0]
    # Eq: Delta S_L[n] <= - n m_eff + sigma * sqrt(2 n ln(1/delta))
    return -n * m_eff + sigma * np.sqrt(2.0 * n * np.log(1.0 / delta))


def simulate_trajectory(n_max: int,
                        m_eff: float,
                        sigma: float,
                        rng: np.random.Generator) -> np.ndarray:
    # X_n := dS_err[n] - dS_cool[n] = (noise) - (drift)
    # Model: E[X_n] = -m_eff, with sub-Gaussian var proxy sigma^2
    noise = rng.normal(loc=0.0, scale=sigma, size=n_max)
    x = -m_eff + noise
    # Cumulative change in S_L from 0..n
    delta = np.cumsum(x)
    return delta


def main():
    parser = argparse.ArgumentParser(description="Plot RL high-probability entropy bound vs cycles and Monte Carlo trajectories.")
    parser.add_argument("--n_max", type=int, default=1000, help="Number of cycles (max n)")
    parser.add_argument("--m_eff", type=float, default=1.5e-4, help="Effective drift margin per cycle (nat)")
    parser.add_argument("--sigma", type=float, default=1.2e-3, help="Sub-Gaussian sigma of increments (nat)")
    parser.add_argument("--delta", type=float, default=0.01, help="Failure probability for high-probability bound")
    parser.add_argument("--trials", type=int, default=200, help="Monte Carlo trials")
    parser.add_argument("--seed", type=int, default=42, help="RNG seed")
    parser.add_argument("--label", type=str, default="", help="Label to include in plot title (e.g., platform)")
    parser.add_argument("--out", type=str, default="../figures/rl_bound.png", help="Output figure path")

    args = parser.parse_args()
    rng = np.random.default_rng(args.seed)

    n = np.arange(1, args.n_max + 1)
    bound = rl_entropy_bound(args.n_max, args.m_eff, args.sigma, args.delta)

    # Monte Carlo trajectories
    samples = np.zeros((args.trials, args.n_max))
    for t in range(args.trials):
        samples[t] = simulate_trajectory(args.n_max, args.m_eff, args.sigma, rng)

    q05 = np.quantile(samples, 0.05, axis=0)
    q50 = np.quantile(samples, 0.50, axis=0)
    q95 = np.quantile(samples, 0.95, axis=0)

    plt.figure(figsize=(7, 4))
    plt.plot(n, bound, label=f"High-prob bound (δ={args.delta})", color="tab:red", linewidth=2)
    plt.plot(n, q50, label="Median (MC)", color="tab:blue")
    plt.fill_between(n, q05, q95, color="tab:blue", alpha=0.2, label="5–95% (MC)")

    plt.axhline(0, color="gray", linewidth=1, linestyle="--")
    plt.xlabel("Cycles n")
    plt.ylabel(r"Δ$S_L$[n] (nat)")
    title = "RL-driven cooling: entropy change vs cycles"
    if args.label:
        title = f"{title} ({args.label})"
    plt.title(title)
    plt.legend()
    plt.tight_layout()
    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    plt.savefig(args.out, dpi=200)
    # Print a quick summary at n_max
    print(f"Saved {args.out}")
    print(f"n_max={args.n_max}, m_eff={args.m_eff}, sigma={args.sigma}, delta={args.delta}")
    print(f"Bound at n_max: {bound[-1]:.4e} nat (negative is good)")


if __name__ == "__main__":
    main()