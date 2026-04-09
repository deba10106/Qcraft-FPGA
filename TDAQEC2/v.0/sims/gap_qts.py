import os
import numpy as np
import qutip as qt
from sims.common import pauli_ops, projector_minus, save_curve
from scipy.optimize import curve_fit

out_dir = os.path.join(os.path.dirname(__file__), '..', 'results')
os.makedirs(out_dir, exist_ok=True)

def plaquette_ops(N):
    X, Y, Z, I = pauli_ops(N)
    SX = X[0]*X[1]*X[2]*X[3]
    SZ = Z[0]*Z[1]*Z[2]*Z[3]
    return SX, SZ


def cooling_ops_plaquette(N, SX, SZ, gamma):
    X, Y, Z, I = pauli_ops(N)
    PmZ = projector_minus(SZ)
    PmX = projector_minus(SX)
    c_ops = []
    for q in range(4):
        c_ops.append(np.sqrt(gamma) * (X[q] * PmZ))
        c_ops.append(np.sqrt(gamma) * (Z[q] * PmX))
    return c_ops


def run_qts_fit():
    N = 4
    X, Y, Z, I = pauli_ops(N)
    SX, SZ = plaquette_ops(N)
    H = 0*I
    gamma = 1.0
    c_ops = cooling_ops_plaquette(N, SX, SZ, gamma)

    PC = 0.25*(I + SX)*(I + SZ)
    psi_seed = qt.tensor([qt.basis(2,0) for _ in range(N)])
    psi_code = (PC * psi_seed).unit()

    psi_err = (X[1] * psi_code).unit()
    rho0 = qt.ket2dm(psi_err)

    T = 6.0
    steps = 800
    tlist = np.linspace(0.0, T, steps)

    res = qt.mesolve(H, rho0, tlist, c_ops=c_ops, e_ops=[PC], progress_bar=None)
    pC = np.real(res.expect[0])
    defect = 1.0 - pC

    # crude exponential fit on late segment
    mask = slice(steps//2, steps)
    tfit = tlist[mask]
    yfit = defect[mask]

    def model(t, A, Delta, B):
        return A*np.exp(-Delta*t) + B

    p0 = [max(float(yfit[0]), 1e-8), 1.0, 0.0]
    try:
        popt, _ = curve_fit(model, tfit, yfit, p0=p0, bounds=([0, 0, 0], [2, 50, 1]))
        Delta = popt[1]
    except Exception:
        Delta = np.nan

    save_curve(tlist, [("Tr(Pc rho)", pC), ("1-Tr(Pc rho)", defect)], "QTS estimate of gap: defect weight decay", "Observable", os.path.join(out_dir, "gap_qts_pc.png"))
    with open(os.path.join(out_dir, "gap_qts.txt"), "w") as f:
        f.write(f"Estimated Delta ~ {Delta}\n")
    print("Saved:")
    print(os.path.join(out_dir, "gap_qts.txt"))
    print(os.path.join(out_dir, "gap_qts_pc.png"))

if __name__ == "__main__":
    run_qts_fit()
