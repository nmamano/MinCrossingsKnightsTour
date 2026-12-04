"""Step 1 checks: tile lemma, max m(q), local fact, halfBeta integrality / >=1, global identity."""
import sys, random, itertools
sys.path.insert(0, __import__("os").path.dirname(__file__))
from lib import *

# (a) tile lemma, all pairs of distinct moves with start points in a window
cnt = 0
for d in KV:
    e = ((0, 0), d)
    for x in range(-3, 4):
        for y in range(-3, 4):
            for dd in KV:
                f = ((x, y), (x + dd[0], y + dd[1]))
                if norm(*e) == norm(*f):
                    continue
                ov = tile(*e) & tile(*f)
                pc = proper_cross(e, f)
                assert (len(ov) in (1, 2)) == pc and len(ov) <= 2, (e, f)
                cnt += 1
print("tile lemma iff: ok on", cnt, "ordered pairs")

# (b) max m(q): moves covering quarter (0,0,k)
for k in range(4):
    cov = set()
    for x in range(-3, 4):
        for y in range(-3, 4):
            for dd in KV:
                f = norm((x, y), (x + dd[0], y + dd[1]))
                if (0, 0, k) in tile(*f):
                    cov.add(f)
    cov = sorted(cov)
    best = 0
    for r in range(len(cov), 0, -1):
        for sub in itertools.combinations(cov, r):
            deg = {}
            for a, b in sub:
                deg[a] = deg.get(a, 0) + 1; deg[b] = deg.get(b, 0) + 1
            if max(deg.values()) <= 2:
                best = r; break
        if best: break
    print("quarter", QNAME[k], ": moves covering it", len(cov), "; max with degree<=2:", best)

# (c) local fact for m in 0..4 (w2 >= C(m,2) since each pair sharing q crosses, weight>=1)
for mm in range(0, 9):
    assert 2 * (mm * (mm - 1) // 2) - mm + 1 == (mm - 1) ** 2
print("local fact: 2*C(m,2) - m + 1 = (m-1)^2 exactly; so 2w2-m+1 >= (m-1)^2 iff w2 >= C(m,2)")

def check(name, n, ed):
    m, w2, X = quarter_data(n, ed)
    assert max(m.values()) <= 4
    for q in m:
        mm = m[q]
        assert w2[q] >= mm * (mm - 1) // 2
        assert 2 * w2[q] - mm + 1 >= (mm - 1) ** 2
    hb = half_beta(n, m, w2)
    for s, v in hb.items():
        ms = [m.get((s[0], s[1], k), 0) for k in range(4)]
        assert 2 * v >= sum((t - 1) ** 2 for t in ms)
        if any(t != 1 for t in ms):
            assert v >= 1
    assert sum(hb.values()) == 2 * X - 4 * n + 2, (name, sum(hb.values()), X)
    return X, max(m.values())

if __name__ == "__main__":
    tours = real_tours()
    for fn, n, ed in tours:
        X, mx = check(fn, n, ed)
        print("real %-28s n=%3d X=%5d  maxm=%d  5n-23=%d" % (fn, n, X, mx, 5 * n - 23))
    rng = random.Random(1)
    for n in [6, 8, 10, 12, 16, 22, 24, 30]:
        for t in range(6 if n < 20 else 3):
            ed = random_two_factor(n, rng)
            assert is_two_factor(n, ed)
            if n <= 12:
                m, w2, X = quarter_data(n, ed)
                assert X == count_crossings_brute(ed)
            X, mx = check("rand", n, ed)
        print("random n=%d ok (last X=%d)" % (n, X))
