"""Find qFlux(k, .) mod 3 supported on the L-layer by solving the per-edge identity over GF(3)."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from lib import *

def vs(p): return 1 if (p[0] + p[1]) % 2 == 0 else -1

def solve(k, n, support):
    qs = sorted(support)
    idx = {q: i for i, q in enumerate(qs)}
    rows = []
    for e in knight_edges(n):
        inside = [p for p in e if p[0] <= k and p[1] <= k]
        rhs = sum(vs(p) for p in inside) % 3
        row = [0] * (len(qs) + 1)
        ok = True
        for q in tile(*e):
            if q in idx:
                row[idx[q]] = (row[idx[q]] + 1) % 3
        row[-1] = rhs
        rows.append(row)
    # gaussian elimination mod 3
    m = len(qs); piv = []; r = 0
    for c in range(m):
        p = next((i for i in range(r, len(rows)) if rows[i][c]), None)
        if p is None: continue
        rows[r], rows[p] = rows[p], rows[r]
        inv = 1 if rows[r][c] == 1 else 2
        rows[r] = [(v * inv) % 3 for v in rows[r]]
        for i in range(len(rows)):
            if i != r and rows[i][c]:
                f = rows[i][c]
                rows[i] = [(a - f * b) % 3 for a, b in zip(rows[i], rows[r])]
        piv.append(c); r += 1
    if any(all(v == 0 for v in row[:-1]) and row[-1] for row in rows):
        return None, None
    sol = {q: 0 for q in qs}
    for i, c in enumerate(piv):
        sol[qs[c]] = rows[i][-1]
    free = [qs[c] for c in range(m) if c not in piv]
    return sol, free

for k in range(2, 8):
    n = k + 6
    Lsq = [(k, y) for y in range(0, k + 1)] + [(x, k) for x in range(0, k)]
    sup_all = [(i, j, d) for (i, j) in Lsq for d in range(4)]
    sol, free = solve(k, n, sup_all)
    print("k=%d all 4 quarters on L-layer: %s, free vars %s" % (k, "solvable" if sol else "NO", None if free is None else len(free)))
    # summary-style support: N,S on column squares (k,y), y<k ; W,E on row squares (x,k), x<k; corner (k,k) all 4
    sup = [(k, y, d) for y in range(k) for d in (N, S)] + [(x, k, d) for x in range(k) for d in (W, E)] + [(k, k, d) for d in range(4)]
    sol2, free2 = solve(k, n, sup)
    print("   N/S column + W/E row + corner all:", "solvable" if sol2 else "NO", "free", None if free2 is None else len(free2))
    if sol2:
        print("   corner (k,k):", {QNAME[d]: sol2[(k, k, d)] for d in range(4)}, " free:", free2)
        # check against formula: column N=-vs, S=+vs; row E=-vs, W=+vs (mod 3)
        bad = [q for q in sup if (q[0], q[1]) != (k, k) and sol2[q] != ((-vs(q[:2]) if q[2] in (N, E) else vs(q[:2])) % 3)]
        print("   off-corner deviations from formula:", bad[:6])
