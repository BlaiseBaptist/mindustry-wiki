#!/usr/bin/env python3
"""join.py : joins the summaries of the columns (columns.py) and looks for joins that serve all four smelters without
letting coal or sand out. Links may reach any other column: their length is left out."""
import itertools, sys
from columns import *
def serve(k, w):
    """At best: can this column alone serve the smelter at its side w?"""
    return all(any(r and r[0][w] for _, _, r in k[2 + i]) for i in (0, 1)) and any(o[0][w] for _, o in k[4])
def run(ks, need, to):
    n = len(ks); ls = list(to)
    for i in (0, 1):
        t = [{(q, on): r for q, on, r in k[2 + i]} for k in ks]
        inn = [(0, 0)] * n; on = [0] * n
        while True:
            r = [t[c].get((inn[c], on[c])) for c in range(n)]
            if None in r: return False
            i2 = [[0, 0] for _ in range(n)]
            for l in ls:
                if r[l[0]][1][l[1]]: i2[to[l][0]][to[l][1]] = 1
            fed = [any(r[c][0][w] for c, w in q) for q in need]
            o2 = [int(any(f and any(x[0] == c for x in q) for f, q in zip(fed, need))) for c in range(n)]
            i2 = [tuple(x) for x in i2]
            if i2 == inn and o2 == on: break
            inn, on = i2, o2
        if not all(fed): return False
    t = [dict(k[4]) for k in ks]; go = [(0, 0)] * n
    while True:
        r = [t[c][go[c]] for c in range(n)]
        g2 = [[0, 0] for _ in range(n)]
        for l in ls:
            if r[to[l][0]][1][to[l][1]]: g2[l[0]][l[1]] = 1
        g2 = [tuple(x) for x in g2]
        if g2 == go: break
        go = g2
    return all(any(r[c][0][w] for c, w in q) for q in need)
def joins(cols, need):
    alone = [list(t) for t in cols]
    for q in need:
        if len(q) == 1: c, w = q[0]; alone[c] = [k for k in alone[c] if serve(k, w)]
    print('left of each column', [len(a) for a in alone], flush=True)
    for a in alone: print('   ', len({k[:2] for k in a}), sorted({k[:2] for k in a})[:20])
    res = []; n = len(cols); tried = 0
    for ks in itertools.product(*alone):
        if not any(k[j] == '.' for k in ks for j in (0, 1)): continue
        ls = [(c, j) for c in range(n) for j in (0, 1) if ks[c][j] == 'L']
        es = [(c, j) for c in range(n) for j in (0, 1) if ks[c][j] in 'EVL']
        for ts in itertools.product(es, repeat=len(ls)):
            if any(t[0] == l[0] for l, t in zip(ls, ts)): continue
            tried += 1
            if run(ks, need, dict(zip(ls, ts))): res.append((ks, ts))
    print('tried', tried)
    return res
if __name__ == '__main__':
    b = {True: table(True), False: table(False)}
    print(len(b[True]), len(b[False]))
    for name, cols, need in (('A', [True, True, False], [[(0, 0)], [(0, 1)], [(1, 0)], [(1, 1), (2, 0)]]), ('C', [True] * 3, [[(0, 0)], [(0, 1), (1, 0)], [(1, 1), (2, 0)], [(2, 1)]])):
        if name not in sys.argv[1:]: continue
        r = joins([b[c] for c in cols], need)
        print(name, len(r))
        for ks, to in r[:12]: print('   ', to, [b[c][k] for k, c in zip(ks, cols)])
