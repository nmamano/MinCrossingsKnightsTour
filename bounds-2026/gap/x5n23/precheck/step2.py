"""Step 2: width-2 left strip automaton and potential psi.

Row r covers unit squares (0,r), (1,r).  Edge coordinates below are (x, y - r).
State (9 bits, bit i):  V0..V3 = bits 0..3, D0..D4 = bits 4..8
Action (8 bits, bit i): H0..H3 = bits 0..3, W0..W3 = bits 4..7
"""
import sys, os, json, itertools
sys.path.insert(0, os.path.dirname(__file__))
from lib import *

V = [((0, -1), (1, 1)), ((1, -1), (0, 1)), ((1, -1), (2, 1)), ((2, -1), (1, 1))]
D = [((0, 0), (1, -2)), ((1, 0), (0, -2)), ((1, 0), (2, -2)), ((0, 0), (2, -1)), ((1, 0), (3, -1))]
H = [((0, 0), (2, 1)), ((0, 1), (2, 0)), ((1, 0), (3, 1)), ((1, 1), (3, 0))]
Wv = [((0, 0), (1, 2)), ((1, 0), (0, 2)), ((1, 0), (2, 2)), ((2, 0), (1, 2))]
STATE_EDGES = V + D
ACTION_EDGES = H + Wv
ROW_EDGES = V + H + Wv          # the 12 edges whose tiles meet squares (0,0),(1,0)
DEG0 = [D[0], D[3], H[0], Wv[0]]                     # all 4 moves at (0,0) (x>=0)
DEG1 = [D[1], D[2], D[4], H[2], Wv[1], Wv[2]]       # all 6 moves at (1,0) (x>=0)
SQ = [(0, 0), (1, 0)]


def soundness():
    # every knight move with both ends at x >= 0 whose tile meets a strip square of row 0
    found = set()
    for x in range(0, 5):
        for y in range(-4, 5):
            for d in KV:
                b = (x + d[0], y + d[1])
                if b[0] < 0:
                    continue
                e = norm((x, y), b)
                if any((q[0], q[1]) in SQ for q in tile(*e)):
                    found.add(e)
    assert found == set(norm(*e) for e in ROW_EDGES), found
    # all moves at strip vertices (0,0) and (1,0)
    for v, lst in (((0, 0), DEG0), ((1, 0), DEG1)):
        allm = set(norm(v, (v[0] + d[0], v[1] + d[1])) for d in KV if v[0] + d[0] >= 0)
        assert allm == set(norm(*e) for e in lst), v
    # next-state map is the shift by one row
    for i, e in enumerate(next_state_sources()):
        pass
    print("soundness: the 12 row edges are exactly the moves meeting squares (0,r),(1,r); degree lists complete")


def shift(e, dy):
    return tuple((p[0], p[1] + dy) for p in e)


def next_state_sources():
    """For each next-state bit, which (kind, index) of the current (state, action) gives it."""
    src = []
    cur = {}
    for i, e in enumerate(STATE_EDGES):
        cur[norm(*e)] = ("s", i)
    for i, e in enumerate(ACTION_EDGES):
        cur[norm(*e)] = ("a", i)
    for e in STATE_EDGES:
        e1 = norm(*shift(e, 1))       # next row's state edge, in current coordinates
        assert e1 in cur, e
        src.append(cur[e1])
    return src


NEXT_SRC = None


def row_value(edges):
    """halfBeta(0,r)+halfBeta(1,r), abn quantity, given the set of present row edges."""
    tiles = {e: tile(*e) for e in edges}
    m = {}
    w2 = {}
    for e in edges:
        for q in tiles[e]:
            m[q] = m.get(q, 0) + 1
    el = list(edges)
    for i in range(len(el)):
        for j in range(i + 1, len(el)):
            ov = tiles[el[i]] & tiles[el[j]]
            assert (len(ov) > 0) == proper_cross(el[i], el[j])
            for q in ov:
                w2[q] = w2.get(q, 0) + 2 // len(ov)
    tot = 0
    for (i, j) in SQ:
        ws = sum(w2.get((i, j, k), 0) for k in range(4))
        ms = sum(m.get((i, j, k), 0) for k in range(4))
        assert ms % 2 == 0
        tot += ws - ms // 2 + 2
    g = lambda i, k: m.get((i, 0, k), 0)
    abnq = (g(0, W) - g(0, E) - g(1, W) + g(1, E)) % 3
    return tot, (0 if abnq == 2 else 1)


def transitions():
    global NEXT_SRC
    NEXT_SRC = next_state_sources()
    out = []
    for s in range(512):
        for a in range(256):
            sb = [(s >> i) & 1 for i in range(9)]
            ab = [(a >> i) & 1 for i in range(8)]
            val = {}
            for i, e in enumerate(STATE_EDGES):
                val[norm(*e)] = sb[i]
            for i, e in enumerate(ACTION_EDGES):
                val[norm(*e)] = ab[i]
            if sum(val[norm(*e)] for e in DEG0) != 2 or sum(val[norm(*e)] for e in DEG1) != 2:
                continue
            t = 0
            for i, (kind, idx) in enumerate(NEXT_SRC):
                t |= (sb[idx] if kind == "s" else ab[idx]) << i
            present = [norm(*e) for e in ROW_EDGES if val[norm(*e)]]
            hb, abn = row_value(present)
            out.append((s, a, t, hb, abn))
    return out


def bellman_ford(trans, nodes=512):
    psi = [0] * nodes
    for it in range(nodes + 2):
        ch = False
        for s, a, t, hb, abn in trans:
            c = hb - 1 - abn
            if psi[s] + c < psi[t]:
                psi[t] = psi[s] + c
                ch = True
        if not ch:
            return psi, it
    return None, it


if __name__ == "__main__":
    soundness()
    print("next-state sources:", NEXT_SRC or next_state_sources())
    tr = transitions()
    print("legal transitions:", len(tr))
    for const in (1, 2):
        psi = None
        trc = [(s, a, t, hb - (const - 1), abn) for s, a, t, hb, abn in tr]
        psi, it = bellman_ford(trc)
        if psi is None:
            print("constant", const, ": negative cycle")
            continue
        lo = min(psi)
        psi = [p - lo for p in psi]
        print("constant", const, ": feasible, BF iterations", it, " psi span", max(psi))
        if const == 1:
            for s, a, t, hb, abn in tr:
                assert hb >= 1 + abn + psi[t] - psi[s]
            json.dump({"encoding": {"state_bits": ["V0", "V1", "V2", "V3", "D0", "D1", "D2", "D3", "D4"],
                                    "action_bits": ["H0", "H1", "H2", "H3", "W0", "W1", "W2", "W3"],
                                    "V": V, "D": D, "H": H, "W": Wv, "next_src": NEXT_SRC},
                       "psi": psi}, open("psi.json", "w"))
            print("psi values histogram:", {v: psi.count(v) for v in sorted(set(psi))})
