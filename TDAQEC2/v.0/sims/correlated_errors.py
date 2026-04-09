import os
import numpy as np
import qutip as qt
from sims.common import pauli_ops, chain_ZZ_stabilizers, correlated_jump, cooling_jump_X_on, product_zero_state, apply_error, mesolve_run, expectation_ops_summary, save_curve

out_dir = os.path.join(os.path.dirname(__file__), '..', 'results')
os.makedirs(out_dir, exist_ok=True)

N = 4
T = 5.0
steps = 400
tlist = np.linspace(0.0, T, steps)

gamma_cool = 1.0
gamma_corr = 1.0

X, Y, Z, I = pauli_ops(N)
S = chain_ZZ_stabilizers(N)
psi0 = product_zero_state(N)
E = X[1] * X[2]
psi_err = apply_error(psi0, E)

H = 0 * I

c_ops_single = []
for i in range(N - 1):
    c_ops_single.append(cooling_jump_X_on(i, S[i], gamma_cool))
    c_ops_single.append(cooling_jump_X_on(i + 1, S[i], gamma_cool))

c_ops_corr = list(c_ops_single)
c_ops_corr.append(correlated_jump(E, [S[0], S[2]], gamma_corr))

P0 = qt.ket2dm(psi0)
e_ops = [P0] + expectation_ops_summary(S)

res_single = mesolve_run(H, c_ops_single, psi_err, tlist, e_ops)
res_corr = mesolve_run(H, c_ops_corr, psi_err, tlist, e_ops)

p0_single = np.real(res_single.expect[0])
p0_corr = np.real(res_corr.expect[0])

save_curve(tlist, [("single_only", p0_single), ("with_correlated", p0_corr)], "Correlated error correction", "Fidelity to |0>^N", os.path.join(out_dir, "corr_errors_fidelity.png"))

stab_single = np.mean(np.vstack([np.real(res_single.expect[i+1]) for i in range(N-1)]), axis=0)
stab_corr = np.mean(np.vstack([np.real(res_corr.expect[i+1]) for i in range(N-1)]), axis=0)

save_curve(tlist, [("single_only", stab_single), ("with_correlated", stab_corr)], "Average ZZ stabilizer under correlated error", "<Z_i Z_{i+1}>", os.path.join(out_dir, "corr_errors_stabilizers.png"))

print("Saved:")
print(os.path.join(out_dir, "corr_errors_fidelity.png"))
print(os.path.join(out_dir, "corr_errors_stabilizers.png"))
