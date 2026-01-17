import numpy as np
import qutip as qt
from sims.common import op_at, pauli_ops, Z1

kB = 1.380649e-23
hbar = 1.054571817e-34

def amplitude_damping_c_ops(T1_list, N):
    c_ops = []
    for i, T1 in enumerate(T1_list):
        if T1 is None or T1 <= 0:
            continue
        gamma = 1.0 / T1
        c_ops.append(np.sqrt(gamma) * op_at(qt.destroy(2), i, N))
    return c_ops

def pure_dephasing_c_ops(Tphi_list, N):
    c_ops = []
    X, Y, Z, I = pauli_ops(N)
    for i, Tphi in enumerate(Tphi_list):
        if Tphi is None or Tphi <= 0:
            continue
        gamma_phi = 1.0 / Tphi
        c_ops.append(np.sqrt(gamma_phi / 2.0) * Z[i])
    return c_ops

def thermal_relaxation_c_ops(T1_list, omega_ghz_list, temp_K, N):
    c_ops = []
    for i, T1 in enumerate(T1_list):
        if T1 is None or T1 <= 0:
            continue
        omega_rad = 2.0 * np.pi * omega_ghz_list[i] * 1e9
        n_th = 0.0 if temp_K <= 0 else 1.0 / (np.exp(hbar * omega_rad / (kB * temp_K)) - 1.0)
        gamma_down = (1.0 + n_th) / T1
        gamma_up = n_th / T1
        sm = op_at(qt.destroy(2), i, N)
        sp = op_at(qt.create(2), i, N)
        c_ops.append(np.sqrt(gamma_down) * sm)
        if gamma_up > 0:
            c_ops.append(np.sqrt(gamma_up) * sp)
    return c_ops

def correlated_dephasing_c_ops(pairs, N):
    c_ops = []
    X, Y, Z, I = pauli_ops(N)
    for i, j, gamma in pairs:
        v = (Z[i] + Z[j]) / np.sqrt(2.0)
        c_ops.append(np.sqrt(gamma) * v)
    return c_ops

def zz_crosstalk_hamiltonian(pairs, N):
    X, Y, Z, I = pauli_ops(N)
    H = 0 * I
    for i, j, J in pairs:
        H = H + 0.5 * J * (Z[i] * Z[j])
    return H
