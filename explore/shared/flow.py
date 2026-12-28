#!/usr/bin/env python3
"""The most silicon a second each surviving way could make, by linear programming.
usage: flow.py K AREA   (needs scipy)
Bounds used, each true of every print: an unloader moves at most 11 items/s in
all, a bridge or phase end takes in at most 30, a smelter makes at most 1.5
silicon/s from a coal and two sand each. Four smelters are needed only for a
request above 4.5/s, so a way with 4.5 or less is out."""
import sys, io, contextlib
import numpy as np
from scipy.optimize import linprog
import shared_search as S
def best(f, kind, to, c, s, outs):
    n, k = f.n, f.k; arcs = []   # (from, to, item): movers 0..n-1, smelters n..n+k-1, outside n+k
    for i in range(n):
        for it in (0, 1, 2):
            if kind[i] == 'S': arcs.append((i, to[i], it)); continue
            for j in f.near[i]:
                if kind[j] in 'PS' or kind[j] == 'U' and kind[i] == 'P': arcs.append((i, j, it))
            if it < 2: arcs += [(i, n + q, it) for q in f.ovens[i]]
            elif i in outs: arcs.append((i, n + k, it))
        for q in f.ovens[i]:
            if kind[i] in 'PS': arcs.append((n + q, i, 2))
            if kind[i] == 'U': arcs += [(n + q, i, it) for it in (0, 1, 2)]
    m = len(arcs); N = m + k + 2      # flows, silicon made by each smelter, coal in, sand in
    A, b = [], []
    for v in range(n + k):
        for it in (0, 1, 2):
            r = np.zeros(N)
            for a, (x, y, i) in enumerate(arcs):
                if i == it: r[a] += (y == v) - (x == v)
            if v == c and it == 0: r[m + k] = 1
            if v == s and it == 1: r[m + k + 1] = 1
            if v >= n: r[m + v - n] = (-1, -2, 1)[it]
            A.append(r); b.append(0)
    G, g = [], []
    for v in range(n):
        if kind[v] in 'USE':
            r = np.zeros(N)
            for a, (x, y, i) in enumerate(arcs): r[a] += y == v
            r[m + k] = v == c; r[m + k + 1] = v == s
            G.append(r); g.append(11 if kind[v] == 'U' else 30)
    cost = np.zeros(N); cost[m:m + k] = -1
    res = linprog(cost, G or None, g or None, A, b, [(0, None)] * m + [(0, 1.5)] * k + [(0, 30)] * 2)
    return -res.fun
if __name__ == '__main__':
    k, area = int(sys.argv[1]), int(sys.argv[2])
    for h in range(2, area + 1):
        if area % h or area // h < h: continue
        for sm in S.placings(area // h, h, k):
            own = {(x + a, y + b) for x, y in sm for a in (0, 1) for b in (0, 1)}
            for node in [(x, y) for y in range(h) for x in range(area // h) if (x, y) not in own]:
                if not S.first_of_symmetry(area // h, h, sm, node): continue
                f = S.Foot(area // h, h, sm, node); seen = {}
                for w in S.hits(f, False):
                    t = round(best(f, *w), 3)
                    if t > 1.5 * (k - 1): print(t, sm, node, f.mov, ''.join(w[0]), w[1], *w[2:])
                    seen[t] = seen.get(t, 0) + 1
                if seen: print('##', sm, node, dict(sorted(seen.items())), flush=True)
