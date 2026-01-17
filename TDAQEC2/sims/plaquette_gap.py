import os
import numpy as np
import qutip as qt
from sims.common import pauli_ops, projector_minus, liouvillian_gap

out_dir = os.path.join(os.path.dirname(__file__), '..', 'results')
os.makedirs(out_dir, exist_ok=True)

def plaquette_stabilizers(N):
    X, Y, Z, I = pauli_ops(N)
    SZ = Z[0] * Z[1] * Z[2] * Z[3]
    SX = X[0] * X[1] * X[2] * X[3]
    return SX, SZ


def two_plaquette_stabilizers(N):
    X, Y, Z, I = pauli_ops(N)
    SZ1 = Z[0] * Z[1] * Z[2] * Z[3]
    SZ2 = Z[2] * Z[3] * Z[4] * Z[5]
    SX1 = X[0] * X[1] * X[2] * X[3]
    SX2 = X[2] * X[3] * X[4] * X[5]
    return [SX1, SX2], [SZ1, SZ2]


def cooling_ops_from_css_supports(N, SX_list, SZ_list, gamma):
    X, Y, Z, I = pauli_ops(N)
    c_ops = []
    for SZ in SZ_list:
        Pm = projector_minus(SZ)
        supp = [0, 1, 2, 3] if (SZ_list.index(SZ) == 0) else [2, 3, 4, 5]
        for q in supp:
            c_ops.append(np.sqrt(gamma) * (X[q] * Pm))
    for SX in SX_list:
        Pm = projector_minus(SX)
        supp = [0, 1, 2, 3] if (SX_list.index(SX) == 0) else [2, 3, 4, 5]
        for q in supp:
            c_ops.append(np.sqrt(gamma) * (Z[q] * Pm))
    return c_ops


def cooling_ops_plaquette(N, SX, SZ, gamma):
    X, Y, Z, I = pauli_ops(N)
    PmZ = projector_minus(SZ)
    PmX = projector_minus(SX)
    c_ops = []
    for q in range(4):
        c_ops.append(np.sqrt(gamma) * (X[q] * PmZ))
        c_ops.append(np.sqrt(gamma) * (Z[q] * PmX))
    return c_ops


def run_gap_experiments():
    rows = []
    gamma = 1.0
    N = 4
    X, Y, Z, I = pauli_ops(N)
    SX, SZ = plaquette_stabilizers(N)
    H = 0 * I
    c_ops = cooling_ops_plaquette(N, SX, SZ, gamma)
    g4 = liouvillian_gap(H, c_ops)
    rows.append(("plaquette_N4", g4))
    N = 6
    X, Y, Z, I = pauli_ops(N)
    SX_list, SZ_list = two_plaquette_stabilizers(N)
    H = 0 * I
    c_ops = cooling_ops_from_css_supports(N, SX_list, SZ_list, gamma)
    g6 = liouvillian_gap(H, c_ops)
    rows.append(("two_plaquettes_N6", g6))
    path_txt = os.path.join(out_dir, "plaquette_gap.txt")
    with open(path_txt, "w") as f:
        for name, g in rows:
            f.write(f"{name}, gap~{g:.6f}\n")
    print("Saved:")
    print(path_txt)

if __name__ == "__main__":
    run_gap_experiments()
