"""Step 3: qFlux rule, per-edge mod-3 identity (all moves, all k), corner inequality on 2-factors."""
import sys, os, random
sys.path.insert(0, os.path.dirname(__file__))
from lib import *

def vs(p): return 1 if (p[0] + p[1]) % 2 == 0 else -1

def qflux(k, q, corner="lean"):
    """Rim quarters of the box [0,k]^2: column squares (k,y), y<k: S=+v, N=-v;
    row squares (x,k), x<k: W=+v, E=-v; corner square (k,k): S=+1, W=+1, N=E=0.
    v = vsgn of the lower-left vertex of the square."""
    i, j, d = q
    if i == k and 0 <= j < k:
        return {S: vs((i, j)), N: -vs((i, j))}.get(d, 0)
    if j == k and 0 <= i < k:
        return {W: vs((i, j)), E: -vs((i, j))}.get(d, 0)
    if i == k and j == k:
        if corner == "lean":
            return {S: 1, W: 1}.get(d, 0)
        return {S: -1, E: -1, N: 1}.get(d, 0)
    return 0

def edge_div(k, e):
    return sum(vs(p) for p in e if p[0] <= k and p[1] <= k)

def check_per_edge(nmax=14):
    cnt = 0
    for corner in ("lean", "alt"):
        for n in range(5, nmax + 1):
            for k in range(2, n - 1):          # 2 <= k <= n-2
                for e in knight_edges(n):
                    lhs = sum(qflux(k, q, corner) for q in tile(*e))
                    assert (lhs - edge_div(k, e)) % 3 == 0, (corner, n, k, e)
                    cnt += 1
    print("per-edge identity sum_{q in tile(e)} qFlux(k,q) == edgeBoxDiv(k,e) mod 3: ok,", cnt, "checks (both corner rules)")
    # k unrestricted by board: also in the infinite quadrant x,y >= 0 (moves near the box only)
    for k in range(2, 12):
        for x in range(0, k + 4):
            for y in range(0, k + 4):
                for d in KV:
                    b = (x + d[0], y + d[1])
                    if b[0] < 0 or b[1] < 0: continue
                    e = ((x, y), b)
                    lhs = sum(qflux(k, q) for q in tile(*e))
                    assert (lhs - edge_div(k, e)) % 3 == 0
    print("per-edge identity in the quadrant x,y>=0 for k=2..11: ok")

def FL(m, k):
    g = lambda i, j, d: m.get((i, j, d), 0)
    return g(0, k, W) - g(0, k, E) - g(1, k, W) + g(1, k, E)

def FB(m, k):
    g = lambda i, j, d: m.get((i, j, d), 0)
    return g(k, 0, S) - g(k, 0, N) - g(k, 1, S) + g(k, 1, N)

def Pk(k):
    return [(k, y) for y in range(2, k + 1)] + [(x, k) for x in range(2, k)]

def check_corner(n, ed, m=None, hb=None):
    if m is None:
        m, w2, X = quarter_data(n, ed)
        hb = half_beta(n, m, w2)
    res = []
    for k in range(2, n - 1):
        # global identity
        tot = sum(qflux(k, q) * c for q, c in m.items())
        rhs = 2 * sum(vs((x, y)) for x in range(k + 1) for y in range(k + 1))
        assert (tot - rhs) % 3 == 0
        assert rhs == (2 if k % 2 == 0 else 0)
        # decomposition: P_k part + strip ends
        pk_part = sum(qflux(k, (i, j, d)) * m.get((i, j, d), 0) for (i, j) in Pk(k) for d in range(4))
        ends = vs((0, k)) * (FL(m, k) + FB(m, k))
        assert tot == pk_part + ends, (k,)
        if k <= n - 4:
            abnL = 0 if FL(m, k) % 3 == 2 else 1
            abnB = 0 if FB(m, k) % 3 == 2 else 1
            lhs = sum(hb[s] for s in Pk(k)) + abnL + abnB
            assert lhs >= 1, (n, k)
            res.append(lhs)
    return res

if __name__ == "__main__":
    check_per_edge()
    for fn, n, ed in real_tours():
        r = check_corner(n, ed)
        # all 4 corners via symmetries
        for tr in (lambda p: (n - 1 - p[0], p[1]), lambda p: (p[0], n - 1 - p[1]), lambda p: (n - 1 - p[0], n - 1 - p[1])):
            ed2 = set(norm(tr(a), tr(b)) for a, b in ed)
            check_corner(n, ed2)
        print("corner inequality ok on %s (n=%d); min LHS over k=2..n-4: %d" % (fn, n, min(r)))
    rng = random.Random(5)
    for n in [6, 8, 10, 12, 16, 22]:
        for t in range(4):
            check_corner(n, random_two_factor(n, rng))
        print("corner inequality ok on random n=%d" % n)
