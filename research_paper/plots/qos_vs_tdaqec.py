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
    # Standard scaling: Gamma_L ~ (c * p_phys)^(d/2)
    #c = 100  # Constant factor
    d = 2*(np.log(target_gamma_l) / np.log(p_phys))-1
    return d

def required_d_tdaqec(p_phys, gamma_cool_ratio):
    """Required distance for TDAQEC."""
    #d_values = np.arange(3, 51, 2)  # Odd distances from 3 to 49
    d=(np.log(target_gamma_l)-2 * np.log(gamma_cool_ratio * p_phys)) / (np.log(p_phys)-2 * np.log(gamma_cool_ratio * p_phys))
    return d

def required_d_qoc(p_phys, improvement_factor):
    """Required distance with QOC error suppression."""
    # QOC improves the effective physical error rate
    p_phys_effective = p_phys / improvement_factor
    return required_d_digital(p_phys_effective)

# --- Data Generation ---
start = 0.0004  # 4e-4
end = 0.01      # 1e-2
p_phys_range = np.logspace(np.log10(start), np.log10(end), 10000)
#p_phys_range = np.linspace(0.0004, 0.01, 10000)
#p_phys_range = np.logspace(-3, -2, 50)

# Baseline (Digital QEC)
d_digital = required_d_digital(p_phys_range)

# With QOC (improved effective physical error rate)
improvement_factor = 10
d_qoc = required_d_qoc(p_phys_range, improvement_factor)

# With TDAQEC
gamma_cool_ratio = 100
d_tdaqec = required_d_tdaqec(p_phys_range, gamma_cool_ratio)

# --- Plotting ---
plt.style.use('seaborn-v0_8-paper')
fig, ax = plt.subplots(figsize=(10, 7))

# Baseline
ax.plot(p_phys_range, d_digital, label='Standard Digital QEC', color='black', linestyle='--', linewidth=2)

# QOC
ax.plot(p_phys_range, d_qoc, label=f'With QOC/QES ({improvement_factor}x error suppression)', color='royalblue', linewidth=2.5)

# TDAQEC
ax.plot(p_phys_range, d_tdaqec, 
        label=rf'TDAQEC ($\gamma_{{cool}}/{{\gamma_{{phys}}}} = {gamma_cool_ratio}$)', 
        color='firebrick', linewidth=2.5)

# --- Formatting ---
ax.set_xlabel(r'Physical Error Rate ($\gamma_{phys}$)', fontsize=14)
ax.set_ylabel('Required Code Distance ($d$)', fontsize=14)
ax.set_xscale('log')
ax.set_ylim(5, 20)
ax.set_xlim(4e-4, 1e-2)
ax.set_yticks(np.arange(5, 21, 2))
ax.grid(True, which='both', linestyle='--', linewidth=0.5, alpha=0.7)
ax.legend(fontsize=12, loc='best')
ax.set_title('Comparison of Quantum Error Correction Strategies', fontsize=16, pad=20)

plt.tight_layout()
os.makedirs(os.path.dirname(OUT), exist_ok=True)
plt.savefig(OUT, dpi=300, bbox_inches='tight')

print(f"Figure saved to: {OUT}")
print(f"Physical error rate range: {p_phys_range[0]:.2e} to {p_phys_range[-1]:.2e}")
print(f"Digital QEC distances range: {d_digital.min()} to {d_digital.max()}")
print(f"QOC distances range: {d_qoc.min()} to {d_qoc.max()}")
print(f"TDAQEC distances range: {d_tdaqec.min()} to {d_tdaqec.max()}")
