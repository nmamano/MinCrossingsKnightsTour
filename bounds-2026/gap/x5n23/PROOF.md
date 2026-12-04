# X ≥ 5n − 23 crossings (Lean-verified)

2026-12-04. **Proved in Lean, audited.**

**Theorem.** Every spanning simple knight 2-factor on an n × n board, and so every closed knight's
tour, has at least `5n − 23` proper crossings, for every n. Crossing pairs from different cycles
count.

**Credit.** An unspecified agent found the idea and wrote a one-page summary. We did not have its
code. The Research Lab agents rebuilt every definition, the strip certificate and the proof from the
summary, checked each step numerically, and wrote the Lean proof in this repository. A separate
agent then audited the result.

**Lean.** [`KT.TwoFactor.five_mul_sub_23_le_numCrossings`, `KT.ClosedTour.five_mul_sub_23_le_numCrossings`](../../ktlean/Ktlean/X5Final.lean),
plus the forms `5 * n ≤ X + 23` (`..._five_mul_le_numCrossings_add_23`). They use the same
`TwoFactor`, `ClosedTour` and `numCrossings` definitions as the `4n − 2` theorem. Axioms:
`[propext, Classical.choice, Quot.sound]`. There is no `sorry` and no `native_decide`, and
`lake build` gives 0 warnings.

## The proof in four steps

Notation: `X` is the number of crossing pairs. Cut each of the `(n−1)²` unit squares by its two
diagonals into four quarters S, E, N, W. A knight move `e` covers four quarters, two in each of two
adjacent unit squares. This set is `tile(e)` (`Tiles.lean`). Two distinct moves cross properly
exactly when their tiles share one or two quarters.

**Step 1: integer excess per square** (`X5Beta.lean`). Let `m(q)` be the number of edges whose
tile holds the quarter `q`. A crossing pair gives each shared quarter the weight `2/|overlap|`, and
`w2(q)` is the sum of these weights. For a unit square `s`, let
`halfBeta(s) = Σ_q w2(q) − ½ Σ_q m(q) + 2`, with both sums over the four quarters of `s`. Then:

- `2 halfBeta(s) ≥ Σ_q (m(q) − 1)² ≥ 0`;
- `halfBeta(s) ≥ 1` if some quarter of `s` has `m ≠ 1`;
- `Σ_s halfBeta(s) = 2X − 4n + 2` (the `n²` edges cover `4n²` quarters, and the board has
  `4(n−1)²` quarters).

This alone gives the old bound `X ≥ 4n − 2`. The rest finds `n` more units of excess.

**Step 2: width-2 side strips** (`X5Cert.lean`, `X5Strip.lean`). Take the squares `(0,r)` and
`(1,r)` for `r = 2, …, n − 4` (`L = n − 5` rows). Row `r` is *abnormal* when
`m(0,r,W) − m(0,r,E) − m(1,r,W) + m(1,r,E) ≢ 2 (mod 3)`. Scan the strip row by row. The state is the
9 edges that come into the row from below. The action is the 8 edges that go up from the row. The
only constraint is degree 2 at the two strip vertices. This gives 512 states and 11,520 legal
transitions. A potential `ψ : states → {0,1,2,3}` satisfies, on every legal transition,
`halfBeta(0,r) + halfBeta(1,r) ≥ 1 + abn(r) + ψ(s′) − ψ(s)`. The Lean kernel checks this with
`decide`. Telescoping gives `Σ_r (halfBeta(0,r) + halfBeta(1,r)) ≥ (n − 8) + Σ_r abn(r)`. The
certificate needs this exact excess: with the weaker cost `Σ (m − 1)²` the automaton has a
negative cycle.

**Step 3: mod-3 corner charge** (`X5Corner.lean`). Take the corner box `[0,k]²` with
`2 ≤ k ≤ n − 2`, and the L-shaped path of squares
`P_k = {(k,y) : 2 ≤ y ≤ k} ∪ {(x,k) : 2 ≤ x < k}`. Every vertex has degree 2 and every knight move
joins the two colours. Thus a signed boundary flux around the box is fixed modulo 3 (the loop
identity `three_dvd_sum_bdry` of `LoopCert.lean`). Suppose both strip rows at the ends of `P_k` are
normal and every quarter of `P_k` has `m = 1`. Then the flux is `1 ≢ 0 (mod 3)`, for both parities
of `k`. Therefore
`Σ_{s ∈ P_k} halfBeta(s) + abnL(k) + abnB(k) ≥ 1`.

**Step 4: disjoint assembly** (`X5Main.lean`, `X5Final.lean`). Let `c = ⌊(n−5)/2⌋`. Use four
strips, one at each side, and at each corner `c` nested L-paths. The four maps are reflections and
the transpose of the board. These regions are pairwise disjoint. The two corners next to a side use
disjoint halves of its rows, so each abnormal row is charged at most once. Add the four strip bounds
`4(n − 8) + A` and the corner bounds `4c − A`, and drop the other squares (each has excess ≥ 0):
`2X − 4n + 2 ≥ 4n − 32 + 4c ≥ 6n − 44`, so `X ≥ 5n − 23`. For `n ≤ 21` the bound follows from
`4n − 2`. (For odd n there is no spanning 2-factor, so the claim is empty there.)

## Checks

- Lean: `cd ktlean && lake exe cache get && lake build`. The build checks all 6 `X5*.lean` files.
- Numerical precheck (stdlib Python, `python3 -I`): [precheck/](precheck/). It rebuilds the
  conventions, the automaton and ψ (`psi_a.txt`), and the mod-3 rule (48,000 checks), and checks the
  full chain on 15 real tours, n = 24 to 96.
- Independent audit, PASS: [audit/REPORT.md](audit/REPORT.md). It checked the meaning of the
  statements, that they are not vacuous (a real 8 × 8 tour satisfies the definitions), the code for
  escapes, a clean rebuild on a second machine, and the axioms.
