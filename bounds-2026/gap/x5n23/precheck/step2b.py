"""Step 2 variants: (a) beta = 2*halfBeta exact; (b) cost = sum over 2 squares, 4 quarters of (m-1)^2."""
import sys, os, json
sys.path.insert(0, os.path.dirname(__file__))
from lib import *
import step2
from step2 import *

def msq(edges):
    m = {}
    for e in edges:
        for q in tile(*e):
            m[q] = m.get(q, 0) + 1
    return sum((m.get((i, j, k), 0) - 1) ** 2 for (i, j) in SQ for k in range(4))

tr = transitions()
NS = step2.NEXT_SRC
tb = []
for s, a, t, hb, abn in tr:
    sb = [(s >> i) & 1 for i in range(9)]; ab = [(a >> i) & 1 for i in range(8)]
    val = {}
    for i, e in enumerate(STATE_EDGES): val[norm(*e)] = sb[i]
    for i, e in enumerate(ACTION_EDGES): val[norm(*e)] = ab[i]
    present = [norm(*e) for e in ROW_EDGES if val[norm(*e)]]
    c2 = msq(present)
    assert c2 <= 2 * hb
    tb.append((s, a, t, c2, abn))

def bf(trw):
    psi = [0] * 512
    for it in range(600):
        ch = False
        for s, t, c in trw:
            if psi[s] + c < psi[t]:
                psi[t] = psi[s] + c; ch = True
        if not ch:
            return psi
    return None

# (b): c2 >= 2 + 2 abn + 2 psi(t) - 2 psi(s): integer psi needs floor((c2-2-2abn)/2) per edge
psi = bf([(s, t, (c2 - 2 - 2 * abn) // 2) for s, a, t, c2, abn in tb])
if psi is None:
    print("(b) with integer psi: negative cycle")
    psih = bf([(s, t, c2 - 2 - 2 * abn) for s, a, t, c2, abn in tb])
    print("(b) with half-integer psi:", "negative cycle" if psih is None else "feasible span %d/2" % (max(psih) - min(psih)))
else:
    lo = min(psi); psi = [p - lo for p in psi]
    for s, a, t, c2, abn in tb:
        assert c2 >= 2 + 2 * abn + 2 * psi[t] - 2 * psi[s]
    print("(b) feasible, integer psi span", max(psi))
    open("psi_b.txt", "w").write("".join(str(p) for p in psi) + "\n")
psi_a = json.load(open("psi.json"))["psi"]
open("psi_a.txt", "w").write("".join(str(p) for p in psi_a) + "\n")
print("wrote psi_a.txt (exact halfBeta certificate)")
