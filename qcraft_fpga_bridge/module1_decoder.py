"""
Module 1 decoder — produces correction bits from syndrome.
Wraps the Verilator-simulated RTL when available, falls back to behavioral.

Decoder modes:
- builtin: threshold-based heuristic (original)
- lut: precomputed look-up-table for small syndrome widths
- ml: lightweight single-layer perceptron inference
- uf: Union-Find erasure decoder (Delfosse-Zémor style)

CRITICAL: Verilator is a compiler, NOT a runtime interpreter. It compiles SystemVerilog
to C++ and builds an executable. The correct pattern is:
  1. Compile once: verilator --cc module1_top.sv --exe --build -o Vmodule1
  2. Run the compiled binary for each decode operation

The previous implementation incorrectly tried to use Verilator as a persistent
runtime process, which doesn't work because Verilator compiles on each invocation.
"""

from __future__ import annotations

import logging
import os
import shutil
import subprocess
import tempfile
from typing import Any, Dict, List, Optional

import numpy as np

logger = logging.getLogger(__name__)

_VERILATOR_BINARY_CACHE: Dict[str, str] = {}


def _build_verilator_binary(
    rtl_dir: str, design_name: str = "module1_top"
) -> Optional[str]:
    """Compile Verilator RTL once and return the cached binary path."""
    cache_key = f"{rtl_dir}:{design_name}"
    if cache_key in _VERILATOR_BINARY_CACHE:
        cached = _VERILATOR_BINARY_CACHE[cache_key]
        if os.path.exists(cached):
            return cached
        del _VERILATOR_BINARY_CACHE[cache_key]

    top_sv = os.path.join(rtl_dir, f"{design_name}.sv")
    if not os.path.exists(top_sv):
        logger.info("Module 1 RTL not found at %s", top_sv)
        return None

    verilator_bin = shutil.which("verilator")
    if not verilator_bin:
        logger.info("Verilator binary not found in PATH")
        return None

    try:
        with tempfile.TemporaryDirectory() as tmpdir:
            cc_dir = os.path.join(tmpdir, "cc")
            os.makedirs(cc_dir, exist_ok=True)

            build_cmd = [
                verilator_bin,
                "--cc",
                top_sv,
                "-CFLAGS",
                "-O2 -DTOPLEVEL=module1",
                "--build",
                "-j",
                "4",
                "-o",
                os.path.join(tmpdir, "Vmodule1"),
            ]

            compile_result = subprocess.run(
                build_cmd,
                cwd=cc_dir,
                capture_output=True,
                timeout=180,
            )

            if compile_result.returncode != 0:
                stderr_tail = compile_result.stderr[-1000:].decode(
                    "utf-8", errors="replace"
                )
                logger.warning(
                    "Verilator compile failed (exit %d): %s",
                    compile_result.returncode,
                    stderr_tail,
                )
                return None

            binary = os.path.join(cc_dir, "Vmodule1")
            if not os.path.exists(binary):
                alt_binary = os.path.join(tmpdir, "Vmodule1")
                if os.path.exists(alt_binary):
                    binary = alt_binary

            if not os.path.exists(binary):
                logger.warning(
                    "Verilator build completed but binary not found at %s", binary
                )
                return None

            cached_binary = os.path.join(tmpdir, "Vmodule1")
            shutil.copy(binary, cached_binary)
            _VERILATOR_BINARY_CACHE[cache_key] = cached_binary
            logger.info("Module 1 Verilator binary cached at %s", cached_binary)
            return cached_binary

    except subprocess.TimeoutExpired:
        logger.warning("Verilator compile timed out after 180s")
        return None
    except Exception as exc:
        logger.warning("Verilator build failed: %s", exc)
        return None


def _uf_find(parent: List[int], i: int) -> int:
    while parent[i] != i:
        parent[i] = parent[parent[i]]
        i = parent[i]
    return i


def _uf_union(parent: List[int], rank: List[int], a: int, b: int) -> None:
    ra, rb = _uf_find(parent, a), _uf_find(parent, b)
    if ra == rb:
        return
    if rank[ra] < rank[rb]:
        ra, rb = rb, ra
    parent[rb] = ra
    if rank[ra] == rank[rb]:
        rank[ra] += 1


class Module1Decoder:
    """Module 1 syndrome decoder.

    Attempts to use Verilator-simulated RTL (module1_top.sv) when available.
    Falls back to behavioral Python simulation otherwise.

    Verilator is used as a compiler: RTL is compiled once to a binary, then the
    binary is executed for each decode operation. This is fundamentally different
    from the incorrect pattern of trying to use Verilator as an interpreter.
    """

    def __init__(self, rtl_dir: Optional[str] = None):
        self._rtl_dir = rtl_dir or os.environ.get(
            "MODULE1_RTL_DIR", "/opt/tdaqec/module1_firmware/rtl"
        )
        self._verilator_binary = _build_verilator_binary(self._rtl_dir)
        self._verilator_available = self._verilator_binary is not None
        self._lut_cache: Dict[int, List[int]] = {}
        self._ml_weights: Optional[np.ndarray] = None
        self._ml_bias: Optional[np.ndarray] = None
        self._policy_data: Dict[str, Any] = {}

        if self._verilator_available:
            logger.info("Module 1 RTL ready: binary=%s", self._verilator_binary)
        else:
            logger.info("Module 1 RTL not available, using behavioral decoder")

    def apply_policy(self, policy_data: Dict[str, Any]) -> None:
        self._policy_data.update(policy_data)
        weights_raw = policy_data.get("ml_weights")
        if weights_raw is not None:
            arr = np.array(weights_raw, dtype=np.float64)
            if arr.ndim == 2:
                self._ml_weights = arr
                self._ml_bias = np.zeros(arr.shape[0], dtype=np.float64)
            elif arr.ndim == 1:
                self._ml_weights = arr.reshape(1, -1)
                self._ml_bias = np.zeros(1, dtype=np.float64)
        bias_raw = policy_data.get("ml_bias")
        if bias_raw is not None and self._ml_bias is not None:
            b = np.array(bias_raw, dtype=np.float64)
            if b.shape == self._ml_bias.shape:
                self._ml_bias = b

    def decode(self, syndrome: List[int], mode: str = "builtin") -> List[int]:
        if not syndrome:
            return []
        if self._verilator_available:
            result = self._rtl_decode(syndrome, mode)
            if result is not None:
                return result
        return self._behavioral_decode(syndrome, mode)

    def decode_with_confidence(
        self, syndrome: List[int], mode: str = "builtin"
    ) -> Dict[str, Any]:
        """Decode syndrome and return both correction and confidence score.

        Also returns shadow bank result if mode='ml' (G11).
        """
        correction = self.decode(syndrome, mode)
        confidence = 1.0
        shadow_correction = None
        shadow_confidence = None

        if mode == "ml" and self._ml_weights is not None:
            n = len(syndrome)
            arr = np.array(syndrome, dtype=np.float64)
            w = self._ml_weights
            b = self._ml_bias if self._ml_bias is not None else np.zeros(w.shape[0])
            input_dim = w.shape[1]
            if input_dim != n:
                padded = np.zeros(input_dim, dtype=np.float64)
                padded[: min(n, input_dim)] = arr[: min(n, input_dim)]
                arr = padded
            logits = w @ arr + b
            probs = 1.0 / (1.0 + np.exp(-np.clip(logits, -500, 500)))
            confidence = float(np.max(probs))
            shadow_correction = list((probs > 0.5).astype(int))[:n]
            shadow_confidence = float(np.max(probs))

        return {
            "correction": correction,
            "confidence": round(confidence, 4),
            "mode": mode,
            "shadow_correction": shadow_correction,
            "shadow_confidence": round(shadow_confidence, 4)
            if shadow_confidence
            else None,
        }

    def _rtl_decode(self, syndrome: List[int], mode: str) -> Optional[List[int]]:
        """Run the compiled Verilator binary for decode."""
        if not self._verilator_binary:
            return None

        try:
            payload = ",".join(str(b) for b in syndrome) + f"\n{mode}\n"
            result = subprocess.run(
                [self._verilator_binary],
                input=payload.encode(),
                capture_output=True,
                timeout=5.0,
            )

            if result.returncode != 0:
                logger.warning(
                    "RTL decode process returned %d: %s",
                    result.returncode,
                    result.stderr[-200:].decode("utf-8", errors="replace"),
                )
                return None

            stdout = result.stdout.decode("utf-8", errors="replace").strip()
            if not stdout:
                return None

            correction = [int(x) for x in stdout.split(",")]
            if len(correction) == len(syndrome):
                return correction

            logger.warning(
                "RTL decode returned %d bits, expected %d",
                len(correction),
                len(syndrome),
            )
            return None

        except subprocess.TimeoutExpired:
            logger.warning("RTL decode timed out after 5s")
            return None
        except Exception as exc:
            logger.warning("RTL decode failed: %s", exc)
            return None

    def _behavioral_decode(self, syndrome: List[int], mode: str) -> List[int]:
        if mode == "builtin":
            return self._decode_builtin(syndrome)
        elif mode == "lut":
            return self._decode_lut(syndrome)
        elif mode == "ml":
            return self._decode_ml(syndrome)
        elif mode == "uf":
            return self._decode_uf(syndrome)
        return [0] * len(syndrome)

    def _decode_builtin(self, syndrome: List[int]) -> List[int]:
        n = len(syndrome)
        m = n // 2
        total = sum(syndrome)
        correction = [0] * n
        if total > m:
            for i in range(n):
                if syndrome[i] == 1:
                    correction[i] = 1
                    total -= 1
                    if total <= m:
                        break
        return correction

    def _decode_lut(self, syndrome: List[int]) -> List[int]:
        n = len(syndrome)
        if n > 16:
            return self._decode_builtin(syndrome)
        key = int(sum(b << i for i, b in enumerate(syndrome)))
        if key in self._lut_cache:
            return self._lut_cache[key]
        correction = self._decode_builtin(syndrome)
        self._lut_cache[key] = list(correction)
        return correction

    def _decode_ml(self, syndrome: List[int]) -> List[int]:
        n = len(syndrome)
        arr = np.array(syndrome, dtype=np.float64)
        if self._ml_weights is not None:
            w = self._ml_weights
            b = self._ml_bias if self._ml_bias is not None else np.zeros(w.shape[0])
            input_dim = w.shape[1]
            if input_dim != n:
                padded = np.zeros(input_dim, dtype=np.float64)
                padded[: min(n, input_dim)] = arr[: min(n, input_dim)]
                arr = padded
            logits = w @ arr + b
            probs = 1.0 / (1.0 + np.exp(-np.clip(logits, -500, 500)))
            correction = (probs > 0.5).astype(int).tolist()
            if len(correction) >= n:
                return correction[:n]
            return correction + [0] * (n - len(correction))
        total = sum(syndrome)
        threshold = max(1, n // 4)
        correction = []
        streak = 0
        for i in range(n):
            if syndrome[i] == 1:
                streak += 1
            else:
                streak = 0
            correction.append(
                1 if streak >= 2 or (syndrome[i] == 1 and total > threshold) else 0
            )
        return correction

    def _decode_uf(self, syndrome: List[int]) -> List[int]:
        n = len(syndrome)
        if n == 0:
            return []
        defect_indices = [i for i in range(n) if syndrome[i] == 1]
        if not defect_indices:
            return [0] * n
        parent = list(range(n))
        rank_arr = [0] * n
        boundary = [False] * n
        for i in defect_indices:
            boundary[i] = True
        sorted_pairs = []
        for i in range(n - 1):
            sorted_pairs.append((1, i, i + 1))
        sorted_pairs.sort(key=lambda x: x[0])
        for _, u, v in sorted_pairs:
            _uf_union(parent, rank_arr, u, v)
        cluster_syndrome: Dict[int, int] = {}
        for i in defect_indices:
            root = _uf_find(parent, i)
            cluster_syndrome[root] = cluster_syndrome.get(root, 0) + 1
        cluster_boundary: Dict[int, bool] = {}
        for i in range(n):
            root = _uf_find(parent, i)
            if boundary[i]:
                cluster_boundary[root] = True
        correction = [0] * n
        for root, count in cluster_syndrome.items():
            if cluster_boundary.get(root, False):
                continue
            if count % 2 == 1:
                members = [i for i in range(n) if _uf_find(parent, i) == root]
                if members:
                    mid = members[len(members) // 2]
                    correction[mid] = 1
        return correction
