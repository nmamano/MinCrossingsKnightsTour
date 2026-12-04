"""X5 precheck: shared definitions (stdlib only).  Conventions follow ktlean/Ktlean/Tiles.lean.

Point (x, y), x = column, y = row.  Unit square (i, j) = [i, i+1] x [j, j+1].
Quarter (i, j, k): k = 0 S (bottom), 1 E (right), 2 N (top), 3 W (left).
"""
import json, random, itertools, os

S, E, N, W = 0, 1, 2, 3
QNAME = "SENW"
KV = [(1, 2), (1, -2), (-1, 2), (-1, -2), (2, 1), (2, -1), (-2, 1), (-2, -1)]

TRI0 = {
    (1, 2): [(0, 0, 2), (0, 0, 3), (0, 1, 0), (0, 1, 1)],
    (1, -2): [(0, -2, 1), (0, -2, 2), (0, -1, 0), (0, -1, 3)],
    (-1, 2): [(-1, 0, 1), (-1, 0, 2), (-1, 1, 0), (-1, 1, 3)],
    (-1, -2): [(-1, -2, 2), (-1, -2, 3), (-1, -1, 0), (-1, -1, 1)],
    (2, 1): [(0, 0, 0), (0, 0, 1), (1, 0, 2), (1, 0, 3)],
    (2, -1): [(0, -1, 1), (0, -1, 2), (1, -1, 0), (1, -1, 3)],
    (-2, 1): [(-2, 0, 1), (-2, 0, 2), (-1, 0, 0), (-1, 0, 3)],
    (-2, -1): [(-2, -1, 0), (-2, -1, 1), (-1, -1, 2), (-1, -1, 3)],
}


def tile(a, b):
    """Tile of the edge a-b (as in Lean `tri a (b - a)`)."""
    d = (b[0] - a[0], b[1] - a[1])
    return frozenset((a[0] + t[0], a[1] + t[1], t[2]) for t in TRI0[d])


def det(a, b, c):
    return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])


def proper_cross(e, f):
    a, b = e
    c, d = f
    return det(a, b, c) * det(a, b, d) < 0 and det(c, d, a) * det(c, d, b) < 0


def norm(a, b):
    return (a, b) if a <= b else (b, a)


def knight_edges(n):
    out = []
    for x in range(n):
        for y in range(n):
            for dx, dy in KV:
                u, v = x + dx, y + dy
                if 0 <= u < n and 0 <= v < n and (x, y) < (u, v):
                    out.append(((x, y), (u, v)))
    return out


# ---------------------------------------------------------------- loading
def load_any(path):
    """Return (n, set of normalized edges)."""
    with open(path) as f:
        data = json.load(f)
    if isinstance(data, dict) and "E" in data:
        n = data["n"]
        edges = set()
        for row in data["E"]:
            edges.add(norm((row[0], row[1]), (row[2], row[3])))
        return n, edges
    grid = data["tour"] if isinstance(data, dict) and "tour" in data else data
    if isinstance(grid[0], str):
        grid = [r.split() for r in grid]
    # board.js grid (w-structures/global_strip.py to_grid): grid[i][j], i = n-1-y, j = x,
    # digit m = vector (MJ[m], -MI[m]).
    MI = [-2, -1, 1, 2, 2, 1, -1, -2]; MJ = [1, 2, 2, 1, -1, -2, -2, -1]
    n = len(grid)
    edges = set()
    for i in range(n):
        for x in range(n):
            y = n - 1 - i
            for ch in grid[i][x]:
                dx, dy = MJ[int(ch)], -MI[int(ch)]
                edges.add(norm((x, y), (x + dx, y + dy)))
    return n, edges


def is_two_factor(n, edges):
    deg = {}
    for a, b in edges:
        if not (0 <= a[0] < n and 0 <= a[1] < n and 0 <= b[0] < n and 0 <= b[1] < n):
            return False
        if (abs(a[0] - b[0]), abs(a[1] - b[1])) not in ((1, 2), (2, 1)):
            return False
        deg[a] = deg.get(a, 0) + 1
        deg[b] = deg.get(b, 0) + 1
    return len(deg) == n * n and all(v == 2 for v in deg.values())


def real_tours():
    roots = [os.path.expanduser("~/nil/knights-tour-bounds/knuth-xmas-2026"),
             os.path.expanduser("~/nil/knights-tour-bounds/w-structures/tours"),
             os.path.expanduser("~/nil/knights-tour-bounds/w-structures")]
    out = []
    for r in roots:
        for fn in sorted(os.listdir(r)):
            if not fn.endswith(".json"):
                continue
            p = os.path.join(r, fn)
            try:
                n, ed = load_any(p)
            except Exception:
                continue
            if is_two_factor(n, ed):
                out.append((fn, n, ed))
    return out


# ---------------------------------------------------------------- random 2-factors
def random_two_factor(n, rng, start_edges=None, steps=None):
    """Random walk on 2-factors by 2-switches: remove ab, cd, add ac, bd (both knight moves)."""
    if start_edges is None:
        start_edges = base_two_factor(n, rng)
    ed = set(start_edges)
    adj = {}
    for a, b in ed:
        adj.setdefault(a, set()).add(b)
        adj.setdefault(b, set()).add(a)
    if steps is None:
        steps = 30 * n * n
    lst = list(ed)
    for _ in range(steps):
        a = (rng.randrange(n), rng.randrange(n))
        b = rng.choice(sorted(adj[a]))
        dx, dy = rng.choice(KV)
        c = (a[0] + dx, a[1] + dy)
        if not (0 <= c[0] < n and 0 <= c[1] < n) or c == b or c in adj[a]:
            continue
        d = rng.choice(sorted(adj[c]))
        if d == a or d == b or d in adj[b]:
            continue
        if (abs(b[0] - d[0]), abs(b[1] - d[1])) not in ((1, 2), (2, 1)):
            continue
        adj[a].discard(b); adj[b].discard(a); adj[c].discard(d); adj[d].discard(c)
        adj[a].add(c); adj[c].add(a); adj[b].add(d); adj[d].add(b)
    ed = set()
    for a, s in adj.items():
        for b in s:
            ed.add(norm(a, b))
    return ed


_BASE_CACHE = {}


def base_two_factor(n, rng):
    """Some 2-factor of the n x n knight graph (n >= 5 needed; n=5 has none? search)."""
    if n in _BASE_CACHE:
        return _BASE_CACHE[n]
    # degree-constrained subgraph by randomized augmenting search (simple local search)
    edges = knight_edges(n)
    for attempt in range(200):
        r = random.Random(attempt)
        sol = _two_factor_search(n, edges, r)
        if sol is not None:
            _BASE_CACHE[n] = sol
            return sol
    raise RuntimeError("no 2-factor found for n=%d" % n)


def _two_factor_search(n, edges, r):
    # 2-factor = perfect 2-matching; use bipartite trick: knight graph is bipartite (colors),
    # so a 2-factor is a 2-regular spanning subgraph = union of 2 perfect matchings of the
    # bipartite graph... not quite (needs simple), but a 2-factor of a bipartite graph exists
    # iff a "2-matching" b-flow exists: max flow with capacity 1 per edge, 2 per vertex.
    black = [(x, y) for x in range(n) for y in range(n) if (x + y) % 2 == 0]
    white = [(x, y) for x in range(n) for y in range(n) if (x + y) % 2 == 1]
    if len(black) != len(white):
        return None
    nbr = {v: [] for v in black}
    for a, b in edges:
        if (a[0] + a[1]) % 2 == 0:
            nbr[a].append(b)
        else:
            nbr[b].append(a)
    for v in nbr:
        r.shuffle(nbr[v])
    used = set()  # (black, white)
    cap = {v: 2 for v in white}
    need = {v: 2 for v in black}
    def augment(src):
        # BFS in residual graph from black src to a white with spare capacity
        from collections import deque
        prev = {("b", src): None}
        dq = deque([("b", src)])
        while dq:
            node = dq.popleft()
            kind, v = node
            if kind == "b":
                for w in nbr[v]:
                    if (v, w) not in used and ("w", w) not in prev:
                        prev[("w", w)] = node
                        if cap[w] > 0:
                            # augment
                            cur = ("w", w)
                            while prev[cur] is not None:
                                p = prev[cur]
                                if cur[0] == "w":
                                    used.add((p[1], cur[1]))
                                else:
                                    used.discard((cur[1], p[1]))
                                cur = p
                            cap[w] -= 1
                            return True
                        dq.append(("w", w))
            else:
                for (b, w2) in list(used):
                    pass
                for b in wb[v]:
                    if (b, v) in used and ("b", b) not in prev:
                        prev[("b", b)] = node
                        dq.append(("b", b))
        return False
    wb = {v: [] for v in white}
    for b in black:
        for w in nbr[b]:
            wb[w].append(b)
    for b in black:
        for _ in range(2):
            if not augment(b):
                return None
    return set(norm(b, w) for (b, w) in used)


# ---------------------------------------------------------------- Step 1 quantities
def quarter_data(n, edges):
    """m[q], w2[q] (integers) for board quarters; also returns X and checks the tile lemma."""
    el = sorted(edges)
    tiles = {e: tile(*e) for e in el}
    cover = {}
    for e in el:
        for q in tiles[e]:
            cover.setdefault(q, []).append(e)
    m = {q: len(v) for q, v in cover.items()}
    w2 = {q: 0 for q in cover}
    X = 0
    # crossings: check all pairs of edges with nearby endpoints
    by_cell = {}
    for e in el:
        by_cell.setdefault(e[0], []).append(e)
    pairs_cross = set()
    for e in el:
        (x, y) = e[0]
        for dx in range(-4, 5):
            for dy in range(-4, 5):
                for f in by_cell.get((x + dx, y + dy), []):
                    if f <= e:
                        continue
                    pc = proper_cross(e, f)
                    ov = tiles[e] & tiles[f]
                    if pc:
                        X += 1
                        assert len(ov) in (1, 2), (e, f, ov)
                        for q in ov:
                            w2[q] += 2 // len(ov)
                    else:
                        assert len(ov) == 0, (e, f, ov)
    return m, w2, X


def half_beta(n, m, w2):
    hb = {}
    for i in range(n - 1):
        for j in range(n - 1):
            ws = sum(w2.get((i, j, k), 0) for k in range(4))
            ms = sum(m.get((i, j, k), 0) for k in range(4))
            assert ms % 2 == 0
            hb[(i, j)] = ws - ms // 2 + 2
    return hb


def count_crossings_brute(edges):
    el = sorted(edges)
    X = 0
    for i in range(len(el)):
        for j in range(i + 1, len(el)):
            if proper_cross(el[i], el[j]):
                X += 1
    return X
