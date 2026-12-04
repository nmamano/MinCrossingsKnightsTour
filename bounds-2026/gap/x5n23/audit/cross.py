import json, sys
def orient(a, b, c):
    return (b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0])
def check(path):
    d = json.load(open(path))
    n = d["n"]
    edges = set()
    for e in d["E"]:
        u, v = (e[0], e[1]), (e[2], e[3])
        assert u != v
        edges.add(frozenset((u, v)))
    edges = [tuple(sorted(e)) for e in edges]
    cells = {(x, y) for x in range(n) for y in range(n)}
    deg = {}
    adj = {}
    for u, v in edges:
        assert u in cells and v in cells, (u, v)
        dx, dy = abs(u[0]-v[0]), abs(u[1]-v[1])
        assert {dx, dy} == {1, 2}, (u, v)
        for a, b in ((u, v), (v, u)):
            deg[a] = deg.get(a, 0) + 1
            adj.setdefault(a, []).append(b)
    assert set(deg) == cells and all(k == 2 for k in deg.values())
    # connectivity: one cycle = closed tour
    seen = {edges[0][0]}; st = [edges[0][0]]
    while st:
        x = st.pop()
        for y in adj[x]:
            if y not in seen: seen.add(y); st.append(y)
    one_cycle = len(seen) == n*n
    # proper crossings: unordered pairs of distinct edges with strict opposite orientations both ways
    bucket = {}
    for i, (u, v) in enumerate(edges):
        bucket.setdefault((min(u[0], v[0]), min(u[1], v[1])), []).append(i)
    X = 0
    for i, (a, b) in enumerate(edges):
        bx, by = min(a[0], b[0]), min(a[1], b[1])
        for dx in range(-2, 3):
            for dy in range(-2, 3):
                for j in bucket.get((bx+dx, by+dy), ()):
                    if j <= i: continue
                    c, e = edges[j]
                    if orient(a, b, c)*orient(a, b, e) < 0 and orient(c, e, a)*orient(c, e, b) < 0:
                        X += 1
    print(f"{path.split('/')[-1]}: n={n} edges={len(edges)} one_cycle={one_cycle} X={X} 5n-23={5*n-23} ok={X >= 5*n-23}")
for p in sys.argv[1:]:
    check(p)
