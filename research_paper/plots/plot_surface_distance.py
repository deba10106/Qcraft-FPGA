#!/usr/bin/env python3
# Copyright (c) 2025 Debasis Mondal. All rights reserved.
# Proprietary Software — Use restricted. See LICENSE.

import argparse
import os
import numpy as np
import matplotlib.pyplot as plt


from scipy.optimize import fsolve

def solve_for_d(gamma_phys, gamma_cool, gamma_l_target, A=0.1):
    """Numerically solve for d in the TDAQEC scaling law."""
    def equation(d):
        return A * (gamma_phys**d) / (gamma_cool**(2*(d-1))) - gamma_l_target
    
    # Initial guess for d can be important. Let's provide a reasonable one.
    # From log(A) + d*log(g_p) - 2(d-1)*log(g_c) = log(g_l)
    # d * (log(g_p) - 2*log(g_c)) = log(g_l/A) - 2*log(g_c)
    # d = (log(g_l/A) - 2*log(g_c)) / (log(g_p) - 2*log(g_c))
    d_guess = (np.log(gamma_l_target / A) + 2*np.log(gamma_cool)) / (np.log(gamma_phys) - 2*np.log(gamma_cool))
    d_solution, = fsolve(equation, x0=max(3, d_guess))
    return d_solution


def main():
    parser = argparse.ArgumentParser(description="Plot TDAQEC threshold boundary.")
    parser.add_argument("--gamma_phys_min", type=float, default=1e-5, help="Min physical error rate")
    parser.add_argument("--gamma_phys_max", type=float, default=1e-3, help="Max physical error rate")
    parser.add_argument("--points", type=int, default=100, help="Number of samples")
    parser.add_argument("--gamma_l_target", type=float, default=1e-15, help="Target logical error rate")
    parser.add_argument("--out", type=str, default="../figures/threshold_boundary.png", help="Output figure path")

    args = parser.parse_args()

    gamma_phys_range = np.logspace(np.log10(args.gamma_phys_min), np.log10(args.gamma_phys_max), args.points)
    
    # Different cooling rates to plot
    gamma_cool_values = [0.05, 0.1, 0.2, 0.5]
    
    plt.figure(figsize=(6.8, 4.2))

    for gamma_cool in gamma_cool_values:
        distances = [solve_for_d(gp, gamma_cool, args.gamma_l_target) for gp in gamma_phys_range]
        plt.plot(gamma_phys_range, distances, label=f'$\gamma_{{cool}} = {gamma_cool:.2f}$')

    plt.xscale('log')
    plt.xlabel(r"Physical Error Rate $\gamma_{phys}$")
    plt.ylabel(r"Required Code Distance $d$")
    plt.title("TDAQEC Threshold Boundary")
    plt.grid(True, which="both", ls=":", alpha=0.4)
    plt.legend(title="Cooling Rate")
    plt.ylim(2, 25)
    plt.tight_layout()

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    plt.savefig(args.out, dpi=200)
    print(f"Saved {args.out}")


if __name__ == "__main__":
    main()
