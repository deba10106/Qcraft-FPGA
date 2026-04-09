import os
import numpy as np
import qutip as qt
#from sims.common import pauli_ops, chain_ZZ_stabilizers, cooling_jump_X_on, amp_damp_collapse, dephasing_collapse, product_zero_state, apply_error, mesolve_run, expectation_ops_summary, save_curve
from common import pauli_ops, chain_ZZ_stabilizers, cooling_jump_X_on, amp_damp_collapse, dephasing_collapse, product_zero_state, apply_error, mesolve_run, expectation_ops_summary, save_curve

out_dir = os.path.join(os.path.dirname(__file__), '..', 'results')
os.makedirs(out_dir, exist_ok=True)

N = 4
T = 5.0
steps = 400
tlist = np.linspace(0.0, T, steps)

gamma_cool = 1.0
gamma_x = 0.02
gamma1 = 0.0
gamma_phi = 0.0

X, Y, Z, I = pauli_ops(N)
S = chain_ZZ_stabilizers(N)
psi0 = product_zero_state(N)
psi_err = apply_error(psi0, X[1])

H = 0 * I

c_ops_cool = []
for i in range(N - 1):
    c_ops_cool.append(cooling_jump_X_on(i, S[i], gamma_cool))
    c_ops_cool.append(cooling_jump_X_on(i + 1, S[i], gamma_cool))

c_ops_noise = [np.sqrt(gamma_x) * X[i] for i in range(N)]
if gamma1 > 0:
    c_ops_noise += [amp_damp_collapse(i, N, gamma1) for i in range(N)]
if gamma_phi > 0:
    c_ops_noise += [dephasing_collapse(i, N, gamma_phi) for i in range(N)]

P0 = qt.ket2dm(psi0)
e_ops = [P0] + expectation_ops_summary(S)

res_cool = mesolve_run(H, c_ops_cool + c_ops_noise, psi_err, tlist, e_ops)
res_nocool = mesolve_run(H, c_ops_noise, psi_err, tlist, e_ops)

p0_cool = np.real(res_cool.expect[0])
p0_nocool = np.real(res_nocool.expect[0])

save_curve(tlist, [("with_cooling", p0_cool), ("no_cooling", p0_nocool)], "Cooling recovers |0>^N from X error", "Fidelity to |0>^N", os.path.join(out_dir, "cooling_chain_fidelity.png"))

stab_cool = np.mean(np.vstack([np.real(res_cool.expect[i+1]) for i in range(N-1)]), axis=0)
stab_nocool = np.mean(np.vstack([np.real(res_nocool.expect[i+1]) for i in range(N-1)]), axis=0)

save_curve(tlist, [("with_cooling", stab_cool), ("no_cooling", stab_nocool)], "Average ZZ stabilizer", "<Z_i Z_{i+1}>", os.path.join(out_dir, "cooling_chain_stabilizers.png"))

print("Saved:")
print(os.path.join(out_dir, "cooling_chain_fidelity.png"))
print(os.path.join(out_dir, "cooling_chain_stabilizers.png"))
