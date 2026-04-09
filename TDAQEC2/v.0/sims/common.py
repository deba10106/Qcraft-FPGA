import numpy as np
import qutip as qt
from typing import List, Tuple

def op_at(op: qt.Qobj, i: int, N: int) -> qt.Qobj:
    ops = [qt.qeye(2) for _ in range(N)]
    ops[i] = op
    return qt.tensor(ops)

X1 = qt.sigmax()
Y1 = qt.sigmay()
Z1 = qt.sigmaz()
I1 = qt.qeye(2)
SM1 = qt.destroy(2)

def pauli_ops(N: int):
    X = [op_at(X1, i, N) for i in range(N)]
    Y = [op_at(Y1, i, N) for i in range(N)]
    Z = [op_at(Z1, i, N) for i in range(N)]
    I = qt.tensor([I1 for _ in range(N)])
    return X, Y, Z, I

def chain_ZZ_stabilizers(N: int) -> List[qt.Qobj]:
    X, Y, Z, I = pauli_ops(N)
    return [Z[i] * Z[i + 1] for i in range(N - 1)]

def projector_minus(S: qt.Qobj) -> qt.Qobj:
    N = int(np.log2(S.shape[0]))
    I = qt.tensor([I1 for _ in range(N)])
    return 0.5 * (I - S)

def cooling_jump_X_on(q: int, S: qt.Qobj, gamma: float) -> qt.Qobj:
    N = int(np.log2(S.shape[0]))
    X, _, _, _ = pauli_ops(N)
    Pm = projector_minus(S)
    return np.sqrt(gamma) * (X[q] * Pm)

def correlated_jump(E: qt.Qobj, violated_S: List[qt.Qobj], gamma: float) -> qt.Qobj:
    P = None
    for S in violated_S:
        Pm = projector_minus(S)
        P = Pm if P is None else (P * Pm)
    return np.sqrt(gamma) * (E * P)

def amp_damp_collapse(i: int, N: int, gamma1: float) -> qt.Qobj:
    return np.sqrt(gamma1) * op_at(SM1, i, N)

def dephasing_collapse(i: int, N: int, gamma_phi: float) -> qt.Qobj:
    _, _, Z, _ = pauli_ops(N)
    return np.sqrt(gamma_phi) * Z[i]

def expectation_ops_summary(stabilizers: List[qt.Qobj]) -> List[qt.Qobj]:
    return stabilizers

def product_zero_state(N: int) -> qt.Qobj:
    zero = qt.basis(2, 0)
    return qt.tensor([zero for _ in range(N)])

def logical_plus_state(N: int) -> qt.Qobj:
    plus = (qt.basis(2, 0) + qt.basis(2, 1)).unit()
    return qt.tensor([plus for _ in range(N)])

def apply_error(psi: qt.Qobj, E: qt.Qobj) -> qt.Qobj:
    return (E * psi).unit()

def mesolve_run(H: qt.Qobj, c_ops: List[qt.Qobj], psi0: qt.Qobj, tlist: np.ndarray, e_ops: List[qt.Qobj]):
    opts = {"progress_bar": None, "nsteps": 200000, "atol": 1e-8, "rtol": 1e-6, "method": "adams"}
    return qt.mesolve(H, psi0, tlist, c_ops=c_ops, e_ops=e_ops, options=opts)

def liouvillian_gap(H: qt.Qobj, c_ops: List[qt.Qobj]) -> float:
    L = qt.liouvillian(H, c_ops)
    evals = L.eigenenergies()
    real_parts = np.sort(np.real(evals))
    non_zero = [r for r in real_parts if r < -1e-10]
    if not non_zero:
        return 0.0
    return -non_zero[-1]

def save_curve(tlist: np.ndarray, curves: List[Tuple[str, np.ndarray]], title: str, ylabel: str, out_path: str):
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    plt.figure(figsize=(6, 4))
    for label, y in curves:
        plt.plot(tlist, y, label=label)
    plt.xlabel('Time')
    plt.ylabel(ylabel)
    plt.title(title)
    plt.legend()
    plt.tight_layout()
    plt.savefig(out_path, dpi=150)
    plt.close()
