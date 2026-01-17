import os
import numpy as np
import qutip as qt
from sims.common import pauli_ops, projector_minus, mesolve_run, save_curve
from sims.mapping import amplitude_damping_c_ops, pure_dephasing_c_ops, thermal_relaxation_c_ops, correlated_dephasing_c_ops, zz_crosstalk_hamiltonian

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
psi_err = (E * psi_code).unit()

JJ = [(0,1, 0.01), (2,3, 0.01)]
H = zz_crosstalk_hamiltonian(JJ, N)

omega_ghz = [5.0]*N
TempK = 0.02
corr_pairs = [(0,1, 0.002), (2,3, 0.002)]

T = 6.0
steps = 600
tlist = np.linspace(0.0, T, steps)


def run_case(gamma_cool, T1_val, Tphi_val):
    c_ops_noise = []
    c_ops_noise += amplitude_damping_c_ops([T1_val]*N, N)
    c_ops_noise += pure_dephasing_c_ops([Tphi_val]*N, N)
    c_ops_noise += thermal_relaxation_c_ops([T1_val]*N, omega_ghz, TempK, N)
    c_ops_noise += correlated_dephasing_c_ops(corr_pairs, N)
    PmZ = projector_minus(SZ)
    PmX = projector_minus(SX)
    c_ops_cool = []
    for q in range(4):
        c_ops_cool.append(np.sqrt(gamma_cool) * (X[q] * PmZ))
        c_ops_cool.append(np.sqrt(gamma_cool) * (Z[q] * PmX))
    res = mesolve_run(H, c_ops_cool + c_ops_noise, psi_err, tlist, [PC])
    pC = np.real(res.expect[0])
    steady = pC[-1]
    thr = 0.9
    idx = np.argmax(pC >= thr)
    t_reach = tlist[idx] if pC[idx] >= thr else np.nan
    return steady, t_reach, pC

# Sweeps
Gammas = [0.1, 0.3, 0.5, 1.0]
T1s = [100.0, 200.0, 400.0]
Tphis = [200.0, 400.0, 800.0]

# 1) Heatmap: steady Tr(Pc) vs gamma x T1 at fixed Tphi
Tphi_fixed = 400.0
steady_map_1 = np.zeros((len(T1s), len(Gammas)))
for i, T1v in enumerate(T1s):
    for j, gv in enumerate(Gammas):
        steady, _, _ = run_case(gv, T1v, Tphi_fixed)
        steady_map_1[i, j] = steady

# 2) Heatmap: steady Tr(Pc) vs gamma x Tphi at fixed T1
T1_fixed = 200.0
steady_map_2 = np.zeros((len(Tphis), len(Gammas)))
for i, Tpv in enumerate(Tphis):
    for j, gv in enumerate(Gammas):
        steady, _, _ = run_case(gv, T1_fixed, Tpv)
        steady_map_2[i, j] = steady

# Save CSVs
csv1 = os.path.join(out_dir, 'mapping_steady_gamma_T1.csv')
with open(csv1, 'w') as f:
    f.write('row=T1,col=gamma,values=steady_TrPc\n')
    f.write('T1\\gamma,' + ','.join(map(str, Gammas)) + '\n')
    for i, T1v in enumerate(T1s):
        f.write(str(T1v) + ',' + ','.join(f'{steady_map_1[i,j]:.4f}' for j in range(len(Gammas))) + '\n')

csv2 = os.path.join(out_dir, 'mapping_steady_gamma_Tphi.csv')
with open(csv2, 'w') as f:
    f.write('row=Tphi,col=gamma,values=steady_TrPc\n')
    f.write('Tphi\\gamma,' + ','.join(map(str, Gammas)) + '\n')
    for i, Tpv in enumerate(Tphis):
        f.write(str(Tpv) + ',' + ','.join(f'{steady_map_2[i,j]:.4f}' for j in range(len(Gammas))) + '\n')

# Quick visualization: use save_curve-style to dump rows as curves
from sims.common import save_curve
for i, T1v in enumerate(T1s):
    curves = [(f'gamma={g}', steady_map_1[i, j] * np.ones_like(tlist)) for j, g in enumerate(Gammas)]
    save_curve(tlist, curves, f'Steady Tr(Pc) vs gamma (T1={T1v}, Tphi={Tphi_fixed})', 'Tr(Pc) (steady repeated)', os.path.join(out_dir, f'mapping_T1_{int(T1v)}.png'))
for i, Tpv in enumerate(Tphis):
    curves = [(f'gamma={g}', steady_map_2[i, j] * np.ones_like(tlist)) for j, g in enumerate(Gammas)]
    save_curve(tlist, curves, f'Steady Tr(Pc) vs gamma (Tphi={Tpv}, T1={T1_fixed})', 'Tr(Pc) (steady repeated)', os.path.join(out_dir, f'mapping_Tphi_{int(Tpv)}.png'))

print('Saved:')
print(csv1)
print(csv2)
