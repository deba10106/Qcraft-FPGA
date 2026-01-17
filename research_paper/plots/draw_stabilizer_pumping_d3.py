#!/usr/bin/env python3
import os
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, FancyArrow, Circle

# Output path (relative to this script)
OUT = os.path.join(os.path.dirname(__file__), "../figures/stabilizer_pumping_d3.png")

plt.rcParams.update({
    "font.size": 11,
    "axes.titlesize": 12,
    "axes.labelsize": 11,
})

fig, ax = plt.subplots(figsize=(5.6, 3.6), dpi=200)
ax.set_aspect('equal')
ax.set_xlim(0, 14)
ax.set_ylim(0, 8)
ax.axis('off')

# Left ghost-panel: satisfied plaquette (S_k=+1), no action (QND)
ghost = Rectangle((0.8, 2.5), 4, 3, linewidth=1.5, edgecolor='#6c757d', facecolor='#f1f3f5', alpha=0.8)
ax.add_patch(ghost)
ax.text(2.8, 4, r"$S_k=+1$", ha='center', va='center', color='#495057')
# Data qubits on ghost plaquette
for (x, y) in [(0.8,4),(4.8,4),(2.8,2.5),(2.8,5.5)]:
    ax.add_patch(Circle((x, y), 0.16, facecolor='white', edgecolor='#6c757d', linewidth=1.0))
ax.text(2.8, 1.6, "no action", ha='center', va='center', color='#6c757d', fontsize=9)

# Right main panel: violated Z-plaquette (B_p=-1) with action
plaquette = Rectangle((7.0, 2.5), 4, 3, linewidth=2.0, edgecolor='#c1121f', facecolor='#fde0dd')
ax.add_patch(plaquette)
ax.text(9.0, 4, r"$S_k=-1$", ha='center', va='center', color='#7f0000')

# Draw data qubits on edges of the plaquette
qubit_positions = [
    (7.0, 4),   # left edge
    (11.0, 4),  # right edge
    (9.0, 2.5), # bottom edge
    (9.0, 5.5), # top edge
]
for (x, y) in qubit_positions:
    circ = Circle((x, y), 0.18, facecolor='white', edgecolor='black', linewidth=1.2)
    ax.add_patch(circ)

# Designated edge e(p) on the right edge, indicate X flip
ex, ey = (11.0, 4)
arrow = FancyArrow(12.2, 4, -0.8, 0, width=0.06, head_width=0.4, head_length=0.4,
                   length_includes_head=True, color='#1b4332')
ax.add_patch(arrow)
ax.text(12.3, 3.82, r"$X_{e(k)}$", color='#1b4332')

# Projector label P_- and jump operator
ax.text(9.0, 1.2, r"$P_k^{(-)}=\frac{1}{2}(\mathrm{1}-S_k)$", ha='center', va='center', color='black')
ax.text(9.0, 0.5, r"$L_k=\sqrt{\gamma_{\rm cool}}\,X_{e(k)}\,P_k^{(-)}$", ha='center', va='center', color='black')

# Frame and caption-like annotations inside the graphic
ax.text(0.8, 7.4, "Stabilizer pumping (d=3 surface code)", fontsize=10, color='#2b2d42')
ax.text(0.8, 6.8, "Left: satisfied plaquette (QND, no action).", fontsize=9, color='#2b2d42')
ax.text(0.8, 6.2, "Right: violated plaquette triggers X on e(k)", fontsize=9, color='#2b2d42')

os.makedirs(os.path.dirname(OUT), exist_ok=True)
plt.savefig(OUT, bbox_inches='tight', pad_inches=0.05)
print(f"Saved {OUT}")
