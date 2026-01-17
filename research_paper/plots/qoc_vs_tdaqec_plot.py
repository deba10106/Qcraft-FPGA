import os
import numpy as np
import matplotlib.pyplot as plt
# Output path (relative to this script)
OUT = os.path.join(os.path.dirname(__file__), "../figures/qoc_vs_tdaqec.png")

# --- Parameters ---
target_gamma_l = 1e-15  # Target logical error rate

# --- Helper Functions ---
def required_d_digital(p_phys):
    """Required distance for standard digital QEC."""
    # Simplified scaling: Gamma_L ~ (c*p_phys)^(d/2)
    # For illustration, we'll use a simplified relation d ~ log(Gamma_L)/log(p_phys)
    # This captures the essential steepness.
    # We need to solve: target_gamma_l = p_phys^(d/2) => log(target) = d/2 * log(p_phys)
    d = 2 * np.log(target_gamma_l) / np.log(p_phys)
    return np.ceil(d / 2.) * 2 + 1 # Return odd integer

def required_d_tdaqec(p_phys, gamma_cool_ratio):
    """Required distance for TDAQEC."""
    # Gamma_L ~ p_phys^d / (gamma_cool_ratio * p_phys)^(2(d-1))
    # log(target) ~ d*log(p) - 2(d-1)*log(gamma_cool_ratio*p)
    # A bit complex to solve for d directly, so we'll approximate the effect
    # as a vertical shift for illustration.
    # The key idea is that for a fixed p_phys, a higher gamma_cool reduces d.
    # Let's use the formula from the paper to find d iteratively.
    d_values = np.arange(3, 21, 2)
    gamma_cool = gamma_cool_ratio * p_phys
    
    # Check for stability
    if gamma_cool <= p_phys:
        return np.inf

    # Calculate Gamma_L for each d
    gamma_l = (p_phys**d_values) / (gamma_cool**(2 * (d_values - 1)))
    
    # Find the first d that meets the target
    valid_d = d_values[gamma_l < target_gamma_l]
    if len(valid_d) > 0:
        return valid_d[0]
    else:
        return np.inf

# --- Data Generation ---
p_phys_range = np.logspace(-4, -2, 100)

# Baseline (Digital QEC)
d_digital = np.array([required_d_digital(p) for p in p_phys_range])

# With QOC (shifts the threshold horizontally)
p_threshold_qoc = 0.005 # Example improved threshold
p_phys_qoc = p_phys_range[p_phys_range < p_threshold_qoc]
d_qoc = np.array([required_d_digital(p) for p in p_phys_qoc])

# With TDAQEC (shifts the curve vertically)
gamma_cool_ratio = 100 # gamma_cool is 100x p_phys
d_tdaqec = np.array([required_d_tdaqec(p, gamma_cool_ratio) for p in p_phys_range])

# --- Plotting ---
plt.style.use('seaborn-v0_8-paper')
fig, ax = plt.subplots(figsize=(8, 6))

# Baseline
ax.plot(p_phys_range, d_digital, label='Standard Digital QEC', color='black', linestyle='--')

# QOC
ax.plot(p_phys_qoc, d_qoc, label='With QOC/QES (Higher Threshold)', color='royalblue', linewidth=2.5)

# TDAQEC
ax.plot(p_phys_range, d_tdaqec, label=rf'With TDAQEC ($\gamma_{{cool}} = {gamma_cool_ratio} \times \gamma_{{phys}}$)', color='firebrick', linewidth=2.5)

# --- Annotations ---
# QOC Arrow
ax.annotate('QOC/QES improves threshold',
            xy=(0.001, 13), xycoords='data',
            xytext=(0.0005, 17), textcoords='data',
            arrowprops=dict(arrowstyle="->", connectionstyle="arc3,rad=-0.2", color='royalblue'),
            fontsize=12, color='royalblue')

# TDAQEC Arrow
ax.annotate('TDAQEC reduces required distance',
            xy=(0.002, 7), xycoords='data',
            xytext=(0.003, 11), textcoords='data',
            arrowprops=dict(arrowstyle="->", connectionstyle="arc3,rad=0.2", color='firebrick'),
            fontsize=12, color='firebrick')

# --- Formatting ---
ax.set_xlabel(r'Physical Error Rate ($\gamma_{{phys}}$)', fontsize=14)
ax.set_ylabel('Required Code Distance ($d$)', fontsize=14)
ax.set_xscale('log')
ax.set_ylim(3, 25)
ax.set_yticks(np.arange(3, 26, 2))
ax.grid(True, which='both', linestyle='--', linewidth=0.5)
ax.legend(fontsize=12)
ax.set_title('TDAQEC vs. QOC: A Comparison of Fault-Tolerance Strategies', fontsize=16, pad=20)

plt.tight_layout()
#plt.savefig('qoc_vs_tdaqec.png', dpi=300)
os.makedirs(os.path.dirname(OUT), exist_ok=True)
plt.savefig(OUT, dpi=300)

print("Figure 'qoc_vs_tdaqec.png' generated successfully.")
