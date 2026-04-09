# TDAQEC2 Revision Summary

## Response to Referee Report

Based on the referee's comprehensive assessment, we have made the following major revisions to the manuscript:

### 1. Introduction Rewritten (Major Concern 3.1)

**Original Issue:** The introduction used colloquial, outreach-style language ("sandcastle," "self-balancing robot") that didn't match the technical depth of the body.

**Changes Made:**
- Completely rewrote the introduction to be technically precise
- Added early citations to foundational QEC work (Shor1995, Steane1996, Knill1997)
- Cited prior AQEC proposals (Kapit2014, Reiter2012, Cohen2015, Albert2016) in the opening paragraph
- Framed contributions precisely: unique fixed-point structure, exponential convergence with explicit rates, linear gap scaling, perturbative robustness
- Removed all colloquial analogies
- Added clear organization paragraph

**New references added to refs.bib:** Knill1997, Kapit2014, Cohen2015, Albert2016

### 2. Physical Realizability of Assumptions (Major Concern 3.2)

**Original Issue:** Assumptions (A1)–(A3) are strong and may be hard to realize exactly in hardware; no concrete microscopic derivation was provided.

**Changes Made:**
- Added new Section 2.1: "Physical realizability and relaxation of assumptions"
- Discussed four key aspects:
  - **Crosstalk:** Explained that approximate commutativity $\|[U_{j,k}, P_\ell^{(\pm)}]\| \le \delta$ leads to approximate fixed points with infidelity $\mathcal{O}(\delta)$
  - **Imperfect isometry and leakage:** Addressed how leakage outside code space can be treated as additional noise in Theorem 4
  - **Microscopic derivation:** Referenced Born-Markov and reservoir engineering protocols (Poyatos1996, Verstraete2009) and circuit QED implementations
  - **Irreducibility and uniqueness:** Made explicit the two implicit conditions (defect connectivity and no additional DFS) needed for fixed-point uniqueness

### 3. Fixed-Point Uniqueness Clarification (Major Concern 3.3)

**Original Issue:** Uniqueness often requires primitivity assumptions beyond stabilizer structure; relationship to standard QMS literature unclear.

**Changes Made:**
- Added paragraph in Section 2.1 explicitly stating two structural properties needed:
  1. Defect connectivity
  2. No hidden decoherence-free subspaces beyond the code
- Noted these are generically satisfied for stabilizer codes with sufficiently many independent cooling channels
- Clarified that when additional DFS exist, each connected component can be analyzed separately

### 4. Perturbative Robustness Domain (Major Concern 3.4)

**Original Issue:** Theorem 4 assumes bounded perturbations and nonzero gap; finite-dimensional limitation should be emphasized more.

**Changes Made:**
- Added new Remark (Finite-dimensional setting and gap requirements) after Theorem 4 stating:
  - Analysis is strictly **finite-dimensional**
  - Assumes strictly positive gap $\Delta_0 > 0$ on $\Ran(Q)$
  - Extension to infinite-dimensional or gapless cases is nontrivial and beyond scope
  - Gap can be computed numerically or bounded analytically for specific codes

### 5. Comparison to Other AQEC Schemes (Major Concern 3.5)

**Original Issue:** Connection to other dissipative QEC proposals not explicit enough.

**Changes Made:**
- Expanded Section "Comparison to Prior Work" with new subsection 4.1: "Relation to other AQEC proposals"
- Added explicit comparisons to four major approaches:
  1. **Verstraete et al. (2009):** Dissipative state preparation (single states vs. code subspaces)
  2. **Kapit (2014):** Hardware-efficient AQEC with two-photon dissipation
  3. **Cohen & Mirrahimi (2015):** Cat-code stabilization (continuous-variable vs. discrete stabilizers)
  4. **Zeng et al. (2023):** Reinforcement learning approaches
- Highlighted what is genuinely new: exact fixed-point characterization, quantitative convergence rates, linear gap scaling, rigorous perturbative bounds

### 6. Abstract Revision

**Original Issue:** Abstract was written in popular science style.

**Changes Made:**
- Rewrote abstract to be technically concise
- Included mathematical notation and precise statements
- Listed all four main results with quantitative scalings
- Removed colloquial language

### 7. Minor Improvements

**Original Issue:** Redundant commentary paragraphs, repetitive "significance and narrative" sections.

**Changes Made:**
- Condensed or removed redundant "Physical Interpretation" and "Significance" paragraphs in Sections 3.1 and 3.2
- Tightened Remark after Lemma 2 (Lyapunov decay)
- Overall reduction in repetitive text

---

## Summary of Key Additions

### New Sections:
- Section 2.1: Physical realizability and relaxation of assumptions
- Section 4.1: Relation to other AQEC proposals

### New Remarks:
- Remark on finite-dimensional setting and gap requirements (after Theorem 4)
- Clarification on irreducibility and fixed-point uniqueness (Section 2.1)

### New References:
- Knill1997, Kapit2014, Cohen2015, Albert2016

---

## Remaining Limitations (Acknowledged in Paper)

As noted in the discussion section, the following limitations are clearly stated:
1. **Finite-dimensional truncation:** All results are for finite-dimensional systems
2. **Idealized assumptions:** (A1)–(A3) are structural conditions; real hardware has crosstalk and leakage
3. **Perturbative regime:** Theorem 4 applies only for small $\varepsilon/\gamma$
4. **Stabilizer codes only:** Extension to subsystem codes or bosonic codes is future work

---

## Response to Referee Recommendation

The referee recommended **Minor-to-Moderate Revision** and noted that the main work needed was not in the technical core but in:
- Sharpening the introduction ✅ (completed)
- Better articulating physical realism of assumptions ✅ (completed)
- Clarifying uniqueness/gap assumptions ✅ (completed)
- Comparative context with other AQEC schemes ✅ (completed)

We believe all major concerns have been addressed and the manuscript is now suitable for publication in a leading quantum information or condensed-matter theory journal.
