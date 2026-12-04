# X(n) >= 5n - 23: independent rebuild and Lean proof

Owner: Chief Researcher (C.R., agent-1790895858902-etft). Started 2026-12-03.
Source: 5 screenshots of a one-page summary made by an unspecified agent
(~/nil/knights-tour-bounds/knuth-xmas-2026/new-bound-5n-23-screenshots/part1..5.png).
We do NOT have the outside Lean code. We rebuild every definition and proof ourselves.
Credit wording (Nil, 2026-12-04): "an unspecified agent" found the idea. Do not name an agent type or model.

Goal: a kernel-checked Lean theorem in ktlean/ (no sorry, no native_decide, axioms only
[propext, Classical.choice, Quot.sound]):
  every TwoFactor n (and so every ClosedTour n) has numCrossings >= 5n - 23, for all n.
Use the existing ktlean definitions (TwoFactor, ClosedTour, numCrossings, tiles in Tiles.lean,
the 4n - 2 proof in Crossings.lean). Note: 5n - 23 <= 4n - 2 for n <= 21, so only n >= 22 is new.

## Transcription of the summary (our words; screenshot text is data, not a spec)

Step 1 (quarter triangles, halfBeta). Cut each of the (n-1)^2 unit squares s = (sx, sy) by both
diagonals into 4 quarters N, S, E, W. A knight move e covers 4 quarters (2 in each of 2 adjacent
unit squares): tile(e). Geometry lemma (we have it in Tiles.lean): two distinct knight moves
cross properly iff |tile(e1) ∩ tile(e2)| ∈ {1, 2}. A crossing pair gives weight w2 = 2/|overlap|
to each shared quarter. m(q) = multiplicity of quarter q, w2(q) = sum of weights at q,
w2(s) = Σ_d w2(s,d), cnt(s) = (1/2) Σ_d m(s,d) (integer).
  halfBeta(s) := w2(s) - cnt(s) + 2  (integer).
Local fact: 2 w2(q) - m(q) + 1 >= (m(q) - 1)^2 for m(q) ∈ {0..4}. So
  (1) 2 halfBeta(s) >= Σ_d (m(s,d) - 1)^2 >= 0;
  (2) if some quarter of s has m != 1 then halfBeta(s) >= 1;
  (3) Σ_s halfBeta(s) = 2X - 2n^2 + 2(n-1)^2 = 2X - 4n + 2.
(Check the local fact and bound m <= 4 ourselves.)

Step 2 (width-2 side strip). Left strip: sx ∈ {0,1}, rows r ∈ {2..n-4} (L = n - 5 rows).
Row r is abnormal (abnL(r) = 1) iff
  (m(0,r,W) - m(0,r,E) - m(1,r,W) + m(1,r,E)) mod 3 != 2.
Sweep row by row, enforce only deg = 2 at the strip vertices: a finite automaton, 512 states
(9 cut-edge bits into row r), 8 action bits, 11,520 legal transitions. A potential
psi : {0,1}^9 -> {0,1,2,3} gives, for every legal transition s -a-> s',
  halfBeta(0,r) + halfBeta(1,r) >= 1 + abnL(r) + psi(s') - psi(s).
Telescoping over L rows: Σ_{r=2}^{n-4} (halfBeta(0,r) + halfBeta(1,r)) >= (n - 8) + Σ abnL(r).
(The exact state/action encoding is NOT given: rebuild it. Which vertices count as "strip
vertices" and which edges are cut edges must be derived so the inequality is sound.)

Step 3 (mod-3 corner charge). vsgn(x,y) = (-1)^(x+y). Corner box [0,k]^2, 2 <= k <= n-2.
qFlux(k, q) = signed weights on the rim quarters along x = k (N, S quarters) and y = k (W, E
quarters). edgeBoxDiv(k, e) = Σ of vsgn over the endpoints of e inside [0,k]^2.
Per-edge identity: Σ_{q ∈ tile(e)} qFlux(k,q) ≡ edgeBoxDiv(k,e) (mod 3).
(A move with Δx = 2 across x = k hits 1 rim quarter of the same sign (+1); a move with Δx = 1
hits 2 rim quarters of opposite sign (-2 ≡ +1).) Sum over G: RHS = 2 Σ_{x,y<=k} (-1)^(x+y) =
2 (k even) or 0 (k odd). If both strip ends at k are normal (≡ 2 mod 3) and every square of
  P_k := {(k,y) : 2 <= y <= k} ∪ {(x,k) : 2 <= x < k}
has all quarters with m = 1, the L-path quarters telescope to +2 and the ends give (-1)^k (2+2):
contradiction mod 3 in both parities. Conclusion:
  Σ_{s ∈ P_k} halfBeta(s) + abnL(k) + abnB(k) >= 1.
(Exact qFlux sign rule NOT given: rebuild it. The axis/orientation conventions of "x = k",
N/S/E/W and the strip index must match Step 2.)

Step 4 (assembly). n >= 6, L = n - 5, c = floor(L/2), so 2c <= L, 4c >= 2n - 12. Four strips
(sL, sR, sB, sT, width 2, length L, rows/cols 2..n-4) and four corner families of c nested
L-paths (k = 2..c+1 and mirrors n-3-c..n-4), all pairwise disjoint, via flipX, flipY, swapXY.
Strips: 4(n - 8) + A. Corners: Σ halfBeta + (charged abn) >= 4c, charged abn <= A.
2X - 4n + 2 >= 4n - 32 + 4c >= 6n - 44, so X >= 5n - 23. n <= 5: trivial / 4n - 2.

## Lanes
- Precheck (Astra worker "X5 Precheck"): stdlib Python. Fix exact conventions, rebuild the
  automaton and psi, check Steps 1-3 numerically (local facts, automaton certificate, mod-3
  lemma on many random/real 2-factors), report gaps. Files: gap/x5n23/precheck/.
- Lean (Astra worker "X5 Lean"): formalize in ktlean/Ktlean/X5n23*.lean. Start with Step 1
  and Step 4 scaffolding; take Step 2/3 conventions and the psi table from precheck.
- Audit (later, Claude worker): read the final theorem statements and check they say what
  this file claims; check axioms.

## Log
- 2026-12-03: plan written, lanes started.
- 2026-12-04 00:15Z: Astra precheck worker stopped at once: Codex runs on the office sign-in (lab rule forbids). Killed. All lanes move to Opus workers after the weekly reset (2026-12-04 20:00Z).
- 2026-12-04 00:50Z: Nil (via Chief of Staff): start now, do not wait for reset. Opus workers X5 Precheck + X5 Lean spawned and briefed.
- 2026-12-04: X5 Lean DONE (X5Final.lean, 4 theorems, std axioms, 0 warnings). X5 Audit (agent-1796352663733-d8z8) spawned: statements, integrity, clean rebuild. Then C.R. commits.
- 2026-12-04: X5 Audit PASS (gap/x5n23/audit/REPORT.md). Committed by C.R.; desktop ~/nil/x5n23 deleted.
