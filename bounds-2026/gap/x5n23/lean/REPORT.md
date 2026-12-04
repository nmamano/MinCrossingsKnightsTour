STATUS 2026-12-04 (X5 Lean): DONE. X ≥ 5n - 23 is kernel-checked for all n, for TwoFactor and ClosedTour. Full `lake build`: 0 errors, 0 warnings. Not committed (C.R. commits). Audit not done yet.

# X5 Lean report

## Main theorems (Ktlean/X5Final.lean)
- `KT.TwoFactor.five_mul_sub_23_le_numCrossings : ∀ {n} (F : TwoFactor n), 5 * n - 23 ≤ F.numCrossings`
- `KT.ClosedTour.five_mul_sub_23_le_numCrossings : ∀ {n} (T : ClosedTour n), 5 * n - 23 ≤ T.numCrossings`
- Same without truncated subtraction: `KT.TwoFactor.five_mul_le_numCrossings_add_23`,
  `KT.ClosedTour.five_mul_le_numCrossings_add_23` (`5 * n ≤ X + 23`).
- `numCrossings` is the existing definition in Basic.lean (no change).
- `#print axioms` (all four): `[propext, Classical.choice, Quot.sound]`.
- No `sorry`, no `native_decide`, no new axioms. Finite checks use `decide` / `decide +kernel`.

## Build
Nil's desktop, ~/nil/x5n23/ktlean: a copy of bounds-2026/ktlean (without .git) with Mathlib v4.35.0-rc3
from `lake exe cache get` (about 5 GB in .lake; keep it for the audit, delete after).
Sync: `rsync -a Ktlean/X5*.lean <desktop>:nil/x5n23/ktlean/Ktlean/` and Ktlean.lean, then
`lake build` there. Full build of the 6 X5 modules: about 47 s, peak RSS 6.0 GB (= the Mathlib baseline).
Files changed in the repo: Ktlean/X5Beta.lean, X5Corner.lean, X5Cert.lean, X5Strip.lean, X5Main.lean,
X5Final.lean (new, 1788 lines), and 6 import lines at the end of Ktlean.lean. ktlean/STATE.md is not
updated (outside my scope): C.R. may add a line.

## Proof structure (beta = 2 halfBeta; Y = ordered proper crossing pairs = 2X)
- Step 1, X5Beta.lean: `beta s = W(s) - M(s) + 4`, W = Σ over ordered crossing pairs of
  `(2/|o|)·|o ∩ s|`, M = Σ of the 4 multiplicities. `beta_ge` (Σ_k (m-1)² ≤ beta),
  `two_le_beta` (a quarter with m ≠ 1 → beta ≥ 2, via the old `two_bad`), `sum_beta_le`
  (Σ_board beta ≤ 2Y - 8n + 4; an inequality is enough, so the "iff" of the tile lemma is not needed).
- Step 3, X5Corner.lean: `corner_mod3`, `corner_beta`: deg 2 on [0,k]² (k ≥ 2) →
  2 ≤ Σ_{P_k} beta + 2 abnL(k) + 2 abnB(k). Uses the old loop identity `three_dvd_sum_bdry` and
  `flux_eq`: mod 3, ω(q) ≡ χ(q)(m_lo + m_hi + 1) on each boundary step; the outer steps give 1 + χ(0,k),
  the six end steps give χ(0,k)(F_L + 2) + χ(0,k)(F_B + 2), the L-path steps give 0. With
  F_L ≡ F_B ≡ 2: 1 + 9χ ≡ 0, false.
- Step 2, X5Cert.lean + X5Strip.lean: canonical segments (lower end, upward vector); `pres g` = number
  of edges with form g (≤ 1). At row r, beta(0,r)+beta(1,r), abnL(r) and the degree condition are
  functions of 17 bits (Precheck's bit order). `beta_transport` moves beta along translations (and
  rotations). `cert_le` is the certificate (psi from Precheck, psi_a.txt), checked by the kernel in
  8 parts (`checkPart_*`, `decide +kernel`) on generated straight-line code (`costP`, `flP`); `costF_eq`,
  `flF_eq` link it to the tables; `PWT_eq`, `CT_eq`, `MT_eq`, `local_seg` link the tables to the
  geometry. `strip_row`, `strip_sum`: 2L - 6 + 2 Σ abnL ≤ Σ_{r=2}^{L+1} (beta(0,r)+beta(1,r)).
- Step 4, X5Main.lean: `Good` (knight edges in the board, distinct, degree 2 everywhere);
  `quarter_bound` (left strip + c nested L-paths); `abnB_rot` (B of the turned family = U of the
  family); `ten_mul_le_crossPairs`: Good, n² edges, n ≥ 8 → 10n ≤ Y + 46. The four regions are mapped
  back by explicit maps `tau` and are disjoint (omega).
- X5Final.lean: for n ≤ 21 the old 4n - 2 bound is enough; for n ≥ 22 `ten_mul_le_crossPairs`.
  TwoFactor: family over `F.graph.edgeFinset` (as in Crossings.lean), `TwoFactor.deg_eq` via
  `incidenceFinset`.

## Findings
- The certificate needs the EXACT beta (single-quarter-overlap pairs count). The weaker cost
  Σ(m-1)² has a negative cycle (Precheck). So the strip bridge computes W(s) exactly from the 12 local
  segments.
- The strip automaton of the summary is reproduced exactly: 512 states, 256 actions, 11,520 legal
  transitions (state = 5 edges into (0,r),(1,r) from below + 4 two-row edges from row r-1; action = the
  8 upward edges from row r with an end in column 0 or 1).
- A first certificate check on Finset/Matrix sums was killed for memory (exit 137); the generated
  straight-line form needs about 100 MB over the Mathlib baseline.
- Name clashes with old files were renamed (`cform` for canon, `sqBoard`, `tri0_neg_shift`,
  `det_rotPt`, `DistinctEdges.shiftSub`).

## Conventions (agreed with X5 Precheck, 2026-12-04)
Quarter k: 0 S, 1 E, 2 N, 3 W (Tiles.lean). Square (i,j) = [i,i+1]×[j,j+1]. Strip bit order: see
gap/x5n23/precheck (STATE V0..V3, D0..D4; ACTION H0..H3, W0..W3). psi: precheck/psi_a.txt.
qFlux: column squares (k,y), y<k: S=+v, N=-v; row squares (x,k), x<k: W=+v, E=-v; corner: S=W=+1.
