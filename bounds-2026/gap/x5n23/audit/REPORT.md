# X5 audit: X >= 5n - 23 in Lean (ktlean)

STATUS: PASS

Auditor: X5 Audit (agent-1796352663733-d8z8, Opus 5.5), 2026-12-04. I did not read the authors' REPORT.md files.
Files in this folder: X5Audit.lean (my check file), cross.py (my stdlib crossing counter).

## 1. Statements and definitions

The four theorems (printed by Lean from the build, not only read in the source):

    KT.TwoFactor.five_mul_sub_23_le_numCrossings  : ∀ {n} (F : TwoFactor n),  5 * n - 23 ≤ F.numCrossings
    KT.ClosedTour.five_mul_sub_23_le_numCrossings : ∀ {n} (T : ClosedTour n), 5 * n - 23 ≤ T.numCrossings
    KT.TwoFactor.five_mul_le_numCrossings_add_23  : ∀ {n} (F : TwoFactor n),  5 * n ≤ F.numCrossings + 23
    KT.ClosedTour.five_mul_le_numCrossings_add_23 : ∀ {n} (T : ClosedTour n), 5 * n ≤ T.numCrossings + 23

There is no hypothesis on n. The definitions come from Ktlean/Basic.lean (last commit 2026-10-04, unchanged).
I printed them with #print from the built environment, so no later file shadows them:

- Cell n = Fin n × Fin n. IsKnightMove u v: |dx|,|dy| = {1,2} (integer displacement).
- TwoFactor n: nbrs v is a Finset of exactly 2 cells, each a knight move from v, and the relation is symmetric.
  So: every cell has degree 2 (spanning), knight moves only, no loop (a knight move is never 0),
  no multi-edge (Finset). It does not ask for connectivity, as a 2-factor must.
- ClosedTour n: an equivalence Fin (n*n) ≃ Cell n (each cell exactly once), and cell i to cell (i+1 mod n*n)
  is a knight move. This is a closed knight's tour.
- TwoFactor.numCrossings: the number of 2-element sets {e, f} of edges of the SimpleGraph with
  e ≠ f and open segments that meet in ℝ² (Mathlib openSegment).
- ClosedTour.numCrossings: the number of position pairs i < j whose moves have open segments that meet.
  For n*n ≥ 3 each edge has exactly one position, so this is the number of unordered pairs of distinct edges.
- "Open segments meet" = proper crossing for knight moves: a knight move has no lattice point inside it,
  and two distinct knight moves on one line cannot overlap (the direction is primitive and the endpoints
  are lattice points). Thus the count is exactly the count of proper crossings. It does not over-count.

Non-vacuity: Ktlean/Example.lean builds a real 8x8 closed tour (tour8) with decide +kernel. In my file,
tour8 and tour8.toTwoFactor are given to my own restated theorems (audit_ct, audit_tf); this type-checks.
My cross.py also confirms that 12 real tours (n = 24..96) satisfy the same definitions (spanning, degree 2,
knight moves, one cycle).

## 2. Integrity

- grep of Ktlean.lean and all Ktlean/*.lean (X5 files and every file they import) for sorry, admit,
  native_decide, axiom, opaque, implemented_by, extern, unsafe, debug, trust, reduceBool, macro, elab,
  syntax, notation, instance attributes, partial, csimp: no hit. One `set_option linter.style.longLine false`
  in X5Cert.lean (harmless).
- The certificate checks use `decide +kernel` (kernel reduction, no extra axiom) and plain `decide`.
- `git diff HEAD` on tracked files: only Ktlean.lean, +6 import lines. No older definition changed.
- The build log has no "declaration uses 'sorry'" warning.

## 3. Clean rebuild (Nil's desktop)

- New folder ~/nil/x5audit/ (deleted after). Sources copied with rsync from auntie-2 (not the authors'
  desktop copy), .lake excluded. sha256 of the X5 files, Ktlean.lean and Basic.lean were equal on both machines.
- Toolchain leanprover/lean4:v4.35.0-rc3, Mathlib v4.35.0-rc3. `lake exe cache get` (exit 0), `lake build`:
  "Build completed successfully (8991 jobs)", all 6 X5 modules built (exit 0). desktop-run, 4 threads, 8G, nice 19.
- `lake env lean X5Audit.lean` (my file), exit 0. #print axioms of the 4 theorems, of my 4 restatements
  and of tour8: [propext, Classical.choice, Quot.sound] only.

## Arithmetic final step

- n ≤ 21: the older theorem 4n - 2 ≤ X (no hypothesis). In ℕ, max(5n-23, 0) ≤ max(4n-2, 0) for all n ≤ 21
  (equality at n = 21: 82 = 82). I checked n = 0..199 by script.
- n ≥ 22: ten_mul_le_crossPairs gives 10n ≤ crossPairs + 46, and crossPairs ≤ 2X (ordered pairs), so 5n ≤ X + 23.
  Both steps are kernel-checked; the omega steps are in the build.

## 4. Data sanity (python3 -I, my own counter, strict orientation test)

| tour | n | X | 5n-23 |
|---|---|---|---|
| X24 | 24 | 220 | 97 |
| X32 | 32 | 277 | 137 |
| X48 | 48 | 437 | 217 |
| X64 | 64 | 581 | 297 |
| X96 | 96 | 720 | 457 |
| FOLD_n96 | 96 | 720 | 457 |
| T24 / T34 / T44 / T48 | | 591 / 1106 / 2408 / 2859 | 97 / 147 / 197 / 217 |
| T48g, TT16_n48 | 48 | 454 | 217 |

All pass. (This shows only that the claim is not false on these data.)

## Things I could not find wrong

I looked for: a hidden hypothesis on n, a vacuous structure, a count that counts something else (ordered
pairs, touching segments, self-pairs), changed base definitions, extra axioms, unsafe code. I found none.

## Notes (not reasons to fail)

- For n where no 2-factor or tour exists (for example n = 1..4 for tours), the theorems are vacuous. That is
  correct and the bound there is ≤ 0 anyway.
- The proof uses the older 4n - 2 theorem for n ≤ 21. That theorem was already in the published tree.
