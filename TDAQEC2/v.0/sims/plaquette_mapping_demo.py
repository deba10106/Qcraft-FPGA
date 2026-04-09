import os
import numpy as np
import qutip as qt
from sims.common import pauli_ops, projector_minus, save_curve, apply_error, mesolve_run
from sims.mapping import pure_dephasing_c_ops, thermal_relaxation_c_ops, correlated_dephasing_c_ops, zz_crosstalk_hamiltonian

out_dir = os.path.join(os.path.dirname(__file__), '..', 'results')
os.makedirs(out_dir, exist_ok=True)

N = 4
X, Y, Z, I = pauli_ops(N)

SX = X[0]*X[1]*X[2]*X[3]
SZ = Z[0]*Z[1]*Z[2]*Z[3]

PXp = 0.5*(I + SX)
PZp = 0.5*(I + SZ)
PC = PXp*PZp

psi_seed = qt.tensor([qt.basis(2,0) for _ in range(N)])
psi_code = (PC * psi_seed).unit()

E = X[1]
psi_err = apply_error(psi_code, E)

H = 0 * I

JJ = [(0,1, 0.01), (2,3, 0.01)]
H += zz_crosstalk_hamiltonian(JJ, N)

T1_list = [200.0, 150.0, 220.0, 180.0]
Tphi_list = [300.0, 300.0, 300.0, 300.0]
omega_list = [5.0, 5.0, 5.0, 5.0]
Temp = 0.02

c_ops_noise = []
c_ops_noise += pure_dephasing_c_ops(Tphi_list, N)
c_ops_noise += thermal_relaxation_c_ops(T1_list, omega_ghz_list=omega_list, temp_K=Temp, N=N)

corr_pairs = [(0,1, 0.002), (2,3, 0.002)]
c_ops_noise += correlated_dephasing_c_ops(corr_pairs, N)


PmZ = projector_minus(SZ)
PmX = projector_minus(SX)

def cooling_ops(gamma_cool: float):
    c_ops = []
    for q in range(4):
        c_ops.append(np.sqrt(gamma_cool) * (X[q] * PmZ))
        c_ops.append(np.sqrt(gamma_cool) * (Z[q] * PmX))
    return c_ops

T = 6.0
steps = 600
tlist = np.linspace(0.0, T, steps)

gamma_list = [0.1, 0.3, 0.5, 1.0]
curves_pc = []
for g in gamma_list:
    res = mesolve_run(H, cooling_ops(g) + c_ops_noise, psi_err, tlist, [PC])
    p_code = np.real(res.expect[0])
    curves_pc.append((f"gamma={g}", p_code))

gamma_rep = 0.3
res_rep = mesolve_run(H, cooling_ops(gamma_rep) + c_ops_noise, psi_err, tlist, [SX, SZ])
sx = np.real(res_rep.expect[0])
sz = np.real(res_rep.expect[1])

save_curve(tlist, curves_pc, "Plaquette: code-subspace recovery under mapped noise", "Tr(P_code rho)", os.path.join(out_dir, "plaquette_code_prob.png"))
save_curve(tlist, [("<XXXX>", sx), ("<ZZZZ>", sz)], "Plaquette stabilizers under mapped noise (gamma=0.3)", "Expectation", os.path.join(out_dir, "plaquette_stabilizers.png"))

print("Saved:")
print(os.path.join(out_dir, "plaquette_code_prob.png"))
print(os.path.join(out_dir, "plaquette_stabilizers.png"))
