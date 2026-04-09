# Comprehensive Paper Audit and Compression Plan

## Version Clarification

| File | Lines | Pages | Status |
|------|-------|-------|--------|
| **[paper.tex](file:///home/shoperbox/Downloads/TDAQEC/TDAQEC2/paper.tex)** (root) | 562 | **12** | Original — has the bugs and gaps |
| **[v.0/paper.tex](file:///home/shoperbox/Downloads/TDAQEC/TDAQEC2/v.0/paper.tex)** | 663 | **14** | My edited version — all proof fixes applied |

> [!IMPORTANT]
> The v.0 version is 2 pages **longer** than the root, not shorter.
> It contains **everything** in the root, plus:
> - Explicit cross-term derivation with (A1)–(A3) chain (Thm 3.1 proof)
> - Proof of superoperator identities $P\mathcal{L}_0=0$, $\mathcal{L}_0 P=0$ (Thm 3.5 proof)
> - Full Cauchy–Schwarz norm-equivalence proof (Appendix B)
> - Corrected convergence rate ($\Gamma_\text{min}/2$) + sharpness remark
> - Defect graph definition, P/Q disambiguation, norm specification
>
> **The root does NOT have content missing from v.0.** The root is strictly a subset.

Since the user wants compression, here is the combined plan to trim the extra 2 pages back down while **keeping** the corrected proofs.

---

## 1. Sections to Delete/Merge

### A. Delete §Significance (§2, lines 99–101)
3-sentence summary repeating the Introduction verbatim. **Savings:** ~4 lines + heading.

### B. Fold §Related Work (§7, lines 418–421) into §Comparison (§5)
Append as "Mathematical and hardware context" subsection. **Savings:** 1 section heading.

### C. Compress §Discussion (§6, lines 386–416)
- **Delete** "Key Insights" (lines 390–395) — restates results for the 3rd time
- **Merge** "Limitations" + "Future Directions" into one subsection "Open Questions"
- **Savings:** ~8 lines + 2 headings

---

## 2. Repetition to Remove

| # | What | Where | Fix |
|---|------|-------|-----|
| R1 | Duplicate "proof in Appendix" for Thm 3.1 | Lines 181 **and** 183 | Delete line 183 |
| R2 | Verbose physical-interpretation paragraphs restate theorems | Lines 267, 316–317, 318–328 | Trim each to 1–2 sentences |
| R3 | $V(\rho)$ defined 3 times: Thm 3.2 (L195), Remark (L201), Appendix (L585) | — | Keep in Thm 3.2, delete definition from Remark, reference eq in Appendix |
| R4 | Redundant proof-outline paragraph for Thm 3.5 | Lines 316–317 | Delete |
| R5 | Vacuous unlabeled Remark (lines 338–340) | — | Delete |

---

## 3. Notation / Proof Fixes

| # | Issue | Fix |
|---|-------|-----|
| N1 | `\Id` and `I` used interchangeably | Standardize on `I` everywhere |
| N2 | Lemma 3.4 says $\le$ but corrected proof shows $=$ | Change $\le$ to $=$ in Lemma statement |
| N3 | Abstract still says rate $\Gamma_\text{min}$ | Update to mention both rates |

---

## 4. Minor Cleanups

| # | Issue | Fix |
|---|-------|-----|
| M1 | Commented-out author block (lines 15–24) | Delete |
| M2 | Duplicate `\usepackage{amsthm}` (line 36) | Delete |

---

## Expected Result
- Remove ~1–1.5 pages of redundant content
- Net result: ~12–13 pages with **all** corrected proofs intact
