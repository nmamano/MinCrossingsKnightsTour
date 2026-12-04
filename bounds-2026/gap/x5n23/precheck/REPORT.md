STATUS 2026-12-04: DONE. Steps 1-4 rebuilt and checked numerically. Strip certificate: constant 1, psi span 3, 512 states, 11520 legal transitions. X5 Lean used psi_a.txt and this bit order as they are; Lean proof reported done (see ../lean/REPORT.md). Independent audit still open.

# X5 precheck report (stdlib Python, run as `python3 -I <file>` in this folder)

## Conventions (fixed; same as ktlean/Ktlean/Tiles.lean)
- Point (x, y): x = column, y = row. Unit square (i, j) = [i, i+1] x [j, j+1], 0 <= i, j <= n-2.
- Quarter (i, j, k): k = 0 S (bottom), 1 E (right), 2 N (top), 3 W (left).
- tile(e) = Lean `tri a (b - a)` (table TRI0 in lib.py, copied from tri0).
- m(q) = number of edges of G whose tile contains q. w2(q) = sum over crossing pairs {e,f} with q in tile(e) ∩ tile(f) of 2/|tile(e) ∩ tile(f)|.
- halfBeta(s) = Σ_d w2(s,d) - (1/2) Σ_d m(s,d) + 2. (X5 Lean uses beta = 2 halfBeta; fine.)

## Step 1 (step1.py) - all checks pass
- Tile lemma: two distinct moves cross properly iff |tile ∩ tile| ∈ {1,2}; never > 2 (3120 ordered pairs).
- Each quarter is covered by exactly 4 knight moves, so m(q) <= 4 (4 is reached in real tours).
- Local fact: 2C(m,2) - m + 1 = (m-1)^2 exactly, so 2w2 - m + 1 >= (m-1)^2 follows from w2(q) >= C(m,2) (each pair sharing q crosses, weight >= 1).
  Exact form: 2 halfBeta(s) = Σ_d (m(s,d)-1)^2 + #{ordered crossing pairs with |overlap| = 1 inside s}.
- halfBeta integer; halfBeta >= 1 if some m != 1; Σ_s halfBeta = 2X - 4n + 2: checked on 15 real tours
  (knuth-xmas-2026/*.tour.json, w-structures/tours/*.json; n = 24..96) and random 2-factors n = 6..30.
- Note: odd n has no spanning knight 2-factor (bipartite, unequal colour classes); the theorem is vacuous there.

## Step 2 (step2.py, step2b.py) - strip automaton
Left strip, row r covers squares (0,r), (1,r). Coordinates (x, y - r).
- STATE 9 bits (index = Σ bit_i 2^i):
  bit0 V0=(0,-1)-(1,1), bit1 V1=(1,-1)-(0,1), bit2 V2=(1,-1)-(2,1), bit3 V3=(2,-1)-(1,1),
  bit4 D0=(0,0)-(1,-2), bit5 D1=(1,0)-(0,-2), bit6 D2=(1,0)-(2,-2), bit7 D3=(0,0)-(2,-1), bit8 D4=(1,0)-(3,-1).
- ACTION 8 bits:
  bit0 H0=(0,0)-(2,1), bit1 H1=(0,1)-(2,0), bit2 H2=(1,0)-(3,1), bit3 H3=(1,1)-(3,0),
  bit4 W0=(0,0)-(1,2), bit5 W1=(1,0)-(0,2), bit6 W2=(1,0)-(2,2), bit7 W3=(2,0)-(1,2).
- Legal iff D0+D3+H0+W0 = 2 (all moves at (0,r)) and D1+D2+D4+H2+W1+W2 = 2 (all moves at (1,r)). Count 16·6·15·8 = 11520.
- Next state: V'_i = W_i; D'0 = V1, D'1 = V0, D'2 = V3, D'3 = H1, D'4 = H3.
- Soundness (checked): the 12 edges V, H, W are exactly the knight moves (ends at x >= 0) whose tile meets squares (0,r) or (1,r). So halfBeta(0,r)+halfBeta(1,r) and abnL(r) are functions of (state, action).
- abnL(r) = 1 iff (m(0,r,W) - m(0,r,E) - m(1,r,W) + m(1,r,E)) mod 3 != 2.
- Result: psi : 512 -> {0,1,2,3} exists with halfBeta(0,r)+halfBeta(1,r) >= 1 + abnL(r) + psi(next) - psi(s) for all 11520 legal transitions. Constant 2: negative cycle. psi in psi.json and psi_a.txt (512 digits, char s = psi(s)). Histogram {0:4, 1:26, 2:52, 3:430}.
- Weaker cost Σ (m-1)^2 (without single-quarter-overlap pairs), i.e. Σ(m-1)^2 >= 2 + 2abnL + 2Δpsi: FAILS (negative cycle, also with half-integer psi).

## Step 3 (step3.py, step3_solve.py) - qFlux
- vsgn(x,y) = (-1)^(x+y); v(square) = vsgn of its lower-left vertex. Box [0,k]^2 of vertices, 2 <= k <= n-2.
- qFlux(k, q): column squares (k,y), y<k: S = +v, N = -v; row squares (x,k), x<k: W = +v, E = -v; corner square (k,k): S = +1, W = +1, N = E = 0; else 0. (Corner rule from X5 Lean; the GF(3) solve shows a 1-dim family of corner rules; S=E=-1, N=+1, W=0 also works.)
- Per-edge identity Σ_{q∈tile(e)} qFlux(k,q) ≡ edgeBoxDiv(k,e) (mod 3): all moves, n = 5..14, all k (48000 checks), and the quadrant x,y >= 0 for k = 2..11.
- Decomposition: Σ_q qFlux·m = (P_k part) + vsgn(0,k)·(F_L(k) + F_B(k)), with F_L(k) = m(0,k,W)-m(0,k,E)-m(1,k,W)+m(1,k,E), F_B(k) = m(k,0,S)-m(k,0,N)-m(k,1,S)+m(k,1,N). The F_L here is the same expression as Step 2's abnL (orientation matches). With m = 1 on P_k, the P_k part is +2 (corner S+W).
- Corner inequality Σ_{s∈P_k} halfBeta(s) + abnL(k) + abnB(k) >= 1 holds on all real tours (all 4 corners) and random 2-factors.

## Step 4 (step4.py) - full chain
- Strip i = left strip of rot^i G, rot(x,y) = (n-1-y, x). Corner i = bottom-left corner of rot^i G, k = 2..c+1, c = floor((n-5)/2).
  abnB(rot^i G, k) = abnL(rot^(i-1) G, n-2-k) (checked), so each abn indicator is charged at most once (checked).
- Per tour: every row's (state, action) read from G is legal, chains by the next-state map, gives the same halfBeta sum and abnL as the real values, and meets the psi inequality; the 8 regions are pairwise disjoint; strips >= 4(n-8)+A; corners >= 4c; X >= 5n-23.
- Passed on 15 real tours (n = 24..96) and random 2-factors n = 6..24.

## Files
lib.py (definitions, loaders, random 2-factors), step1.py, step2.py, step2b.py, step3_solve.py, step3.py, step4.py, psi.json, psi_a.txt.
Audit note: this is one producer's check. The office rule needs an independent recheck (Lean's kernel `decide` on psi is one).
