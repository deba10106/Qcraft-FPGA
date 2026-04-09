import os
import numpy as np
import qutip as qt
import scipy.sparse.linalg as spla
from sims.common import pauli_ops, projector_minus

out_dir = os.path.join(os.path.dirname(__file__), '..', 'results')
os.makedirs(out_dir, exist_ok=True)

def plaquette_ops(N):
    X, Y, Z, I = pauli_ops(N)
    SX = X[0]*X[1]*X[2]*X[3]
    SZ = Z[0]*Z[1]*Z[2]*Z[3]
    return SX, SZ


def two_plaquettes_ops(N):
    X, Y, Z, I = pauli_ops(N)
    SX1 = X[0]*X[1]*X[2]*X[3]
    SZ1 = Z[0]*Z[1]*Z[2]*Z[3]
    SX2 = X[2]*X[3]*X[4]*X[5]
    SZ2 = Z[2]*Z[3]*Z[4]*Z[5]
    return [SX1, SX2], [SZ1, SZ2]


def cooling_from_css(N, SX_list, SZ_list, gamma):
    X, Y, Z, I = pauli_ops(N)
    c_ops = []
    for idx, SZ in enumerate(SZ_list):
        Pm = projector_minus(SZ)
        supp = [0,1,2,3] if idx == 0 else [2,3,4,5]
        for q in supp:
            c_ops.append(np.sqrt(gamma) * (X[q]*Pm))
    for idx, SX in enumerate(SX_list):
        Pm = projector_minus(SX)
        supp = [0,1,2,3] if idx == 0 else [2,3,4,5]
        for q in supp:
            c_ops.append(np.sqrt(gamma) * (Z[q]*Pm))
    return c_ops


def smallest_nonzero_real_gap_sparse(H, c_ops, k=6):
    L = qt.liouvillian(H, c_ops).data.as_scipy()
    evals = None

    # Prefer computing rightmost eigenvalues (largest real part), which should
    # include the full 0-eigenspace and the slowest decaying mode.
    try:
        evals = spla.eigs(L, k=k, which='LR', return_eigenvectors=False, tol=1e-10, maxiter=20000)
    except Exception:
        try:
            # Shift-invert around 0 as a fallback.
            evals = spla.eigs(L, k=k, sigma=0.0, which='LM', return_eigenvectors=False, tol=1e-10, maxiter=20000)
        except Exception:
            vals = qt.liouvillian(H, c_ops).eigenenergies()
            evals = np.array(vals)

    evals = np.asarray(evals)
    evals = evals[np.isfinite(evals)]

    # Filter out (approximately) stationary modes.
    zero_tol = 1e-8
    nz = evals[np.abs(evals) > zero_tol]
    if nz.size == 0:
        return 0.0

    rp = np.real(nz)
    negatives = rp[rp < -1e-12]
    if negatives.size == 0:
        return 0.0

    # Gap is the smallest non-zero decay rate, i.e. the eigenvalue with
    # real part closest to 0 from below.
    return float(-np.max(negatives))


def run():
    rows = []
    sizes = [(4, 'plaquette'), (6, 'two_plaquettes')]
    gammas = [0.5, 1.0, 2.0]
    for N, label in sizes:
        X, Y, Z, I = pauli_ops(N)
        H = 0*I
        if N == 4:
            SX, SZ = plaquette_ops(N)
            SX_list, SZ_list = [SX], [SZ]
        else:
            SX_list, SZ_list = two_plaquettes_ops(N)
        for g in gammas:
            c_ops = cooling_from_css(N, SX_list, SZ_list, g)
            gap = smallest_nonzero_real_gap_sparse(H, c_ops, k=40)
            rows.append((N, label, g, gap))
    path = os.path.join(out_dir, 'gap_sparse.csv')
    with open(path, 'w') as f:
        f.write('N,label,gamma,gap\n')
        for N, label, g, gap in rows:
            f.write(f'{N},{label},{g},{gap}\n')

    try:
        import matplotlib
        matplotlib.use('Agg')
        import matplotlib.pyplot as plt

        plt.figure(figsize=(4.8, 3.4))
        for N, label in sizes:
            xs = [g for (NN, ll, g, gap) in rows if NN == N and ll == label]
            ys = [gap for (NN, ll, g, gap) in rows if NN == N and ll == label]
            plt.plot(xs, ys, 'o-', label=label)
        plt.xlabel(r'$\gamma_{\rm cool}$')
        plt.ylabel(r'$\Delta(\mathcal{L})$')
        plt.title('Liouvillian gap estimate (sparse eigensolver)')
        plt.grid(alpha=0.25)
        plt.legend(fontsize=8)
        plt.tight_layout()
        plt.savefig(os.path.join(out_dir, 'gap_sparse.png'), dpi=150)
        plt.close()
    except Exception:
        pass

    print('Saved:')
    print(path)

if __name__ == '__main__':
    run()
