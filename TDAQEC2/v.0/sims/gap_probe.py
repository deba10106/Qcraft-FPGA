import os
import numpy as np
import qutip as qt
from sims.common import pauli_ops, chain_ZZ_stabilizers, cooling_jump_X_on, liouvillian_gap

out_dir = os.path.join(os.path.dirname(__file__), '..', 'results')
os.makedirs(out_dir, exist_ok=True)

sizes = [3, 4, 5]
gamma_cool = 1.0

rows = []
for N in sizes:
    X, Y, Z, I = pauli_ops(N)
    S = chain_ZZ_stabilizers(N)
    H = 0 * I
    c_ops = []
    for i in range(N - 1):
        c_ops.append(cooling_jump_X_on(i, S[i], gamma_cool))
        c_ops.append(cooling_jump_X_on(i + 1, S[i], gamma_cool))
    gap = liouvillian_gap(H, c_ops)
    rows.append((N, gap))

path_txt = os.path.join(out_dir, "gap_probe.txt")
with open(path_txt, "w") as f:
    for N, g in rows:
        f.write(f"N={N}, gap~{g:.6f}\n")

print("Saved:")
print(path_txt)
