"""Step 4: full chain on real tours (n >= 22) and random 2-factors.
Strip i = left strip of rot^i G, rot(x,y) = (n-1-y, x).  Corner i = bottom-left corner of rot^i G,
charged abnL(rot^i G, k) and abnB(rot^i G, k) = abnL(rot^(i-1) G, n-2-k)."""
import sys, os, json, random
sys.path.insert(0, os.path.dirname(__file__))
from lib import *
import step2
from step2 import STATE_EDGES, ACTION_EDGES, ROW_EDGES, row_value, next_state_sources
from step3 import FL, FB, Pk, check_corner

PSI = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "psi.json")))["psi"]
NSRC = next_state_sources()

def rot_edges(n, ed):
    f = lambda p: (n - 1 - p[1], p[0])
    return set(norm(f(a), f(b)) for a, b in ed)

def rot_sq_back(n, s, i):
    """square s of rot^i G -> square of G.  rot maps square (a,b) -> (n-2-b, a); inverse (a,b)->(b, n-2-a)."""
    for _ in range(i):
        s = (s[1], n - 2 - s[0])
    return s

def strip_check(n, ed, m, hb):
    """returns list abn(r) for r=2..n-4 (dict) and strip sum; checks every row transition."""
    abn = {}
    states = {}
    acts = {}
    for r in range(2, n - 3):
        sbits = [1 if norm(*[(p[0], p[1] + r) for p in e]) in ed else 0 for e in STATE_EDGES]
        abits = [1 if norm(*[(p[0], p[1] + r) for p in e]) in ed else 0 for e in ACTION_EDGES]
        s = sum(b << i for i, b in enumerate(sbits)); a = sum(b << i for i, b in enumerate(abits))
        states[r] = s; acts[r] = a
        present = [norm(*e) for e in ROW_EDGES if norm(*[(p[0], p[1] + r) for p in e]) in ed]
        v, ab = row_value(present)
        assert v == hb[(0, r)] + hb[(1, r)], (r, v)
        realab = 0 if FL(m, r) % 3 == 2 else 1
        assert ab == realab
        abn[r] = ab
    tot = 0
    for r in range(2, n - 3):
        s, a = states[r], acts[r]
        t = 0
        sb = [(s >> i) & 1 for i in range(9)]; ab_ = [(a >> i) & 1 for i in range(8)]
        for i, (kind, idx) in enumerate(NSRC):
            t |= (sb[idx] if kind == "s" else ab_[idx]) << i
        if r + 1 in states:
            assert t == states[r + 1]
        v = hb[(0, r)] + hb[(1, r)]
        assert v >= 1 + abn[r] + PSI[t] - PSI[s]
        tot += v
    L = n - 5
    assert tot >= (n - 8) + sum(abn.values())
    return abn, tot

def chain(n, ed, name):
    assert n >= 6 and n % 2 == 0
    m0, w20, X = quarter_data(n, ed)
    hb0 = half_beta(n, m0, w20)
    L = n - 5; c = L // 2
    gs = [ed]
    for i in range(3):
        gs.append(rot_edges(n, gs[-1]))
    data = []
    for i, g in enumerate(gs):
        m, w2, Xi = quarter_data(n, g); assert Xi == X
        hb = half_beta(n, m, w2)
        abn, tot = strip_check(n, g, m, hb)
        data.append((m, hb, abn, tot))
    used = {}
    def claim(sq, tag):
        assert sq not in used, (sq, tag, used.get(sq))
        used[sq] = tag
    strip_total = 0; A = 0
    for i in range(4):
        m, hb, abn, tot = data[i]
        for r in range(2, n - 3):
            for x in (0, 1):
                s0 = rot_sq_back(n, (x, r), i)
                claim(s0, "strip%d" % i)
                assert hb[(x, r)] == hb0[s0]
        strip_total += tot; A += sum(abn.values())
    corner_total = 0; charged = []
    for i in range(4):
        m, hb, abn, tot = data[i]
        abn_prev = data[(i - 1) % 4][2]
        for k in range(2, c + 2):
            for s in Pk(k):
                claim(rot_sq_back(n, s, i), "corner%d" % i)
            cl = sum(hb[s] for s in Pk(k))
            aL = abn[k]; aB = 0 if FB(m, k) % 3 == 2 else 1
            assert aB == abn_prev[n - 2 - k]
            assert cl + aL + aB >= 1
            charged.append((i, k)); charged.append(((i - 1) % 4, n - 2 - k))
            corner_total += cl + aL + aB
    assert len(set(charged)) == len(charged)            # each abn indicator charged at most once
    charged_abn = sum(data[i][2][r] for i, r in charged)
    assert charged_abn <= A
    total_hb = sum(hb0.values())
    assert total_hb == 2 * X - 4 * n + 2
    assert total_hb >= strip_total + corner_total - charged_abn
    assert strip_total >= 4 * (n - 8) + A and corner_total >= 4 * c
    assert 4 * c >= 2 * n - 12 and 2 * c <= L
    assert X >= 5 * n - 23
    print("%-26s n=%3d X=%5d >= 5n-23=%4d | strips %d (>= %d+A, A=%d) corners %d (>= 4c=%d) charged %d, sum hb %d >= %d"
          % (name, n, X, 5 * n - 23, strip_total, 4 * (n - 8), A, corner_total, 4 * c, charged_abn,
             total_hb, strip_total + corner_total - charged_abn))

if __name__ == "__main__":
    for fn, n, ed in real_tours():
        if n >= 22:
            chain(n, ed, fn)
    rng = random.Random(9)
    for n in [6, 8, 10, 12, 14, 16, 22, 24]:
        for t in range(3):
            chain(n, random_two_factor(n, rng), "random")
