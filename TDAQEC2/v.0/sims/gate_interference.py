import os
import numpy as np
import qutip as qt
from sims.common import pauli_ops, chain_ZZ_stabilizers, cooling_jump_X_on, product_zero_state
from sims.common import mesolve_run, save_curve

out_dir = os.path.join(os.path.dirname(__file__), '..', 'results')
os.makedirs(out_dir, exist_ok=True)

N = 3
T = 4.0
steps = 400

t_gate = 1.0
k = 1

X, Y, Z, I = pauli_ops(N)
S = chain_ZZ_stabilizers(N)
psi0 = product_zero_state(N)

Omega = np.pi / (2 * t_gate)
H_gate = 0.5 * Omega * X[k]
U_gate = (-1j * H_gate * t_gate).expm()
psi_target = (U_gate * psi0).unit()

H_idle = 0 * I

gamma_cool = 1.0
c_ops_cool = []
for i in range(N - 1):
    c_ops_cool.append(cooling_jump_X_on(i, S[i], gamma_cool))
    c_ops_cool.append(cooling_jump_X_on(i + 1, S[i], gamma_cool))


def simulate(always_on: bool):
    t1 = np.linspace(0.0, t_gate, int(steps * t_gate / T), endpoint=True)
    t2 = np.linspace(t_gate, T, steps - len(t1), endpoint=True)
    rho0 = qt.ket2dm(psi0)
    c1 = c_ops_cool if always_on else []
    res1 = qt.mesolve(H_gate, rho0, t1, c_ops=c1, progress_bar=None)
    rho1 = res1.states[-1]
    res2 = qt.mesolve(H_idle, rho1, t2, c_ops=c_ops_cool, progress_bar=None)
    t = np.concatenate([t1, t2[1:]])
    states = list(res1.states) + list(res2.states)[1:]
    fid = np.array([qt.fidelity(st, qt.ket2dm(psi_target)) for st in states])
    return t, fid


t_on, fid_on = simulate(always_on=True)
t_off, fid_off = simulate(always_on=False)

save_curve(t_on, [("cooling_on", fid_on), ("stroboscopic", fid_off)], "Gate under cooling: final fidelity to target", "Fidelity", os.path.join(out_dir, "gate_interference_fidelity.png"))

print("Saved:")
print(os.path.join(out_dir, "gate_interference_fidelity.png"))
