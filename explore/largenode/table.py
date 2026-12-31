#!/usr/bin/env python3
"""How many small nodes and how many large ones N machines of one size need, and the
tiles for it. Machines stand in rows, two rows on each free lane one tile wide (the
belts); small nodes stand in lanes.
Small: found by search, so the true number may be lower. Large: a lower bound (range
from the best point anywhere, 30 tiles and two machines wide at most, 15 links less one for the grid, 4 to 8 machines by
touch), given for nothing: no room asked, no links between large nodes. So where the
table says small, small wins; where it says large?, the bound leaves it possible.
Two nodes are joined by touch, by a link (one place at each) or through a machine both
link to (one place at each, and the machine is served)."""
import random, sys
def gap(p, a, s): return max(a-p, 0, p-a-s)
def near(px, py, m, s, r): return gap(px, m[0], s)**2 + gap(py, m[1], s)**2 < r*r
def yard(n, s, rows):
    cols = -(-n//rows); ms = []; ys = []; y = 0
    for r in range(rows):
        ys.append(y); y += s
        if r % 2 == 0: y += 1          # a lane above every other row
    for i in range(n): ms.append((i % cols*s, ys[i//cols]))
    lanes = [y0+s for r, y0 in enumerate(ys) if r % 2 == 0]
    return ms, cols*s, y, [(x, l) for l in lanes for x in range(cols*s)]
def assign(ms, s, ns, reach, touch, cap):
    """Can all machines be served? ns in a tree: greedy joins, then matching."""
    k = len(ns); used = [0]*k; used[0] = 1; served = set(); inn = {0}
    while len(inn) < k:
        best = None
        for a in inn:
            for b in range(k):
                if b in inn: continue
                (x, y), (u, v) = ns[a], ns[b]
                if abs(x-u)+abs(y-v) == 1: c = (0, a, b, None)
                else:
                    sh = [m for m in reach[ns[a]] & reach[ns[b]] if m not in served]
                    if sh: c = (1, a, b, min(sh))
                    elif near(x+.5, y+.5, ns[b], 1, 6): c = (2, a, b, None)
                    else: continue
                if best is None or c[0] < best[0]: best = c
        if best is None: return False
        t, a, b, m = best; inn.add(b)
        if t: used[a] += 1; used[b] += 1
        if m is not None: served.add(m)
    if max(used) > cap: return False
    todo = [i for i in range(len(ms)) if i not in served and not any(i in touch[n] for n in ns)]
    own = [[] for _ in ns]
    def put(i, seen):
        for j in range(k):
            if j in seen or i not in reach[ns[j]]: continue
            seen.add(j)
            if len(own[j]) < cap-used[j]: own[j].append(i); return True
            for t in list(own[j]):
                if put(t, seen): own[j].remove(t); own[j].append(i); return True
        return False
    return all(put(i, set()) for i in todo)
def small(ms, s, w, spots, rng, tries=400):
    reach = {p: {i for i, m in enumerate(ms) if near(p[0]+.5, p[1]+.5, m, s, 6)} for p in spots}
    touch = {p: {i for i, m in enumerate(ms) if (m[0] <= p[0] < m[0]+s and p[1] in (m[1]-1, m[1]+s)) or (m[1] <= p[1] < m[1]+s and p[0] in (m[0]-1, m[0]+s))} for p in spots}
    allm = set(range(len(ms)))
    for k in range(1, 30):
        if k == 1: groups = [[p] for p in spots]
        else:
            groups = []
            for _ in range(tries):
                g = []; left = set(allm)
                for _ in range(k):
                    c = rng.sample(spots, min(12, len(spots)))
                    g.append(max(c, key=lambda p: (min(10, len(reach[p] & left)), rng.random()) if p not in g else (-1, 0))); left -= reach[g[-1]]
                if len(set(g)) == k and not left: groups.append(g)
        for g in groups:
            if set().union(*(reach[p] for p in g)) >= allm and assign(ms, s, g, reach, touch, 10): return k
    return 99
def large(ms, s, w, h):
    n = len(ms); by = 14 + {1: 8, 2: 6, 3: 4}[s]
    k = -(-n//by) if n > by else 1
    if k == 1 and not any(all(near(x, y, m, s, 15) for m in ms) for y in range(0, h+1) for x in range(0, w+1)): k = 2
    return max(k, -(-w//(30+2*s)))      # one node reaches 15 to each side and ends at most two machines
if __name__ == "__main__":
    rng = random.Random(1); sizes = [int(sys.argv[1])] if len(sys.argv) > 1 else [1, 2, 3]
    for s in sizes:
        for rows in (1, 2, 4, 6):
            for n in range(1, 41):
                if n < rows: continue
                ms, w, h, sp = yard(n, s, rows)
                a, b = small(ms, s, w, sp, rng), large(ms, s, w, h)
                print("%d %d %2d %3dx%-2d %2d %2d %3d %s" % (s, rows, n, w, h, a, b, 4*b, "small" if a < 4*b else "tie?" if a == 4*b else "large?"), flush=True)
