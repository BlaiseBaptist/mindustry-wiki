#!/usr/bin/env python3
"""As lanes.py, with every sorter and gate seen as a window: what stands on each of its four sides, which
way it sends each item, what it exchanges with a gate beside it, and which corner cells the smelters
need. Prints the bound; the program is too large for a readable certificate. See BOUND.md."""
import itertools, sys, collections
import numpy as np
from scipy.optimize import linprog
from scipy.sparse import coo_matrix
import lanes, make

# Sides: S smelter, G gate, C coal source, Z sand source, K silicon sink, N unset unloader,
# P, Q a store that takes coal or sand, x, y a junction that brings coal or sand and takes silicon,
# u, v the far end of such a junction, - nothing of use.
OTHER = 'SCZKNPQxyuv-'
MODES = [('t', 't', 't'), ('s', 's', 's'), ('a', 'a', 'a')] + [tuple('s' if (i == j) != inv else 't' for i in range(3)) for j in range(3) for inv in (0, 1)]
def goes(mode, d):
    return ((d + 2) % 4,) if mode == 's' else ((d + 1) % 4, (d + 3) % 4) if mode == 't' else ((d + 1) % 4, (d + 2) % 4, (d + 3) % 4)
GO = {(m, d): goes(m, d) for m in 'sta' for d in range(4)}

def corners_ok(side, lat):
    """Every smelter covers one of its two corners, no two the same. lat[d] = (smelter on the neighbor
    gate's side towards d - 1, towards d + 1)."""
    need = [d for d in range(4) if side[d] == 'S']
    if not need: return True
    free = []
    for c in range(4):                       # corner between sides c and c + 1
        a, b = c, (c + 1) % 4
        ok = True
        if side[a] == 'G' and not lat[a][1]: ok = False
        if side[b] == 'G' and not lat[b][0]: ok = False
        free.append(ok)
    for pick in itertools.product((0, 1), repeat=len(need)):
        used = [(d - p) % 4 for d, p in zip(need, pick)]
        if len(set(used)) == len(used) and all(free[u] for u in used): return True
    return False

def look(side, mode, offers, acc):
    """offers[d], acc[d]: what the gate on side d hands over ((unloader ore, coal, sand)) and whether it leads
    silicon out. Returns None for a leak, else (coal contacts, sand contacts, silicon contacts, unloaders
    served, my offers, my acc)."""
    got = [set(), set()]
    mine = {d: [0, 0, 0] for d in range(4) if side[d] == 'G'}
    for x in (0, 1):
        for d in range(4):
            s = side[d]
            kind = 1 + x if s in ('Cx', 'Zy')[x] else 0 if s == 'N' else None
            if s == 'G':
                kinds = [k for k in (0, 1 + x) if offers[d][k]]
            else: kinds = [] if kind is None else [kind]
            for k in kinds:
                for t in GO[mode[x], d]:
                    r = side[t]
                    if r in 'Kxy' or r in ('Qv', 'Pu')[x]: return None
                    if (r == 'S' or r in ('Pu', 'Qv')[x]) and k: got[x].add(t)
                    if r == 'G' and s != 'G': mine[t][k] = 1
    out, my_acc = 0, {}
    lifted = 0
    for d in range(4):
        s = side[d]
        if s not in 'SNGuv': continue
        ts = GO[mode[2], d]
        if s != 'G' or offers_silicon: 
            if s != 'G' and any(side[t] in 'PQ' or side[t] in 'uv' for t in ts): return None
        direct = any(side[t] in 'Kxy' for t in ts)
        if s == 'G': my_acc[d] = int(direct); continue
        if direct or any(side[t] == 'G' and acc[t] for t in ts):
            if s == 'S': out += 1
            elif s in 'uv': pass
            else: lifted += 1
        elif s in 'uv': return None
    return len(got[0]), len(got[1]), out, lifted, {d: tuple(v) for d, v in mine.items()}, my_acc
offers_silicon = False

LAT = [(a, b) for a in (0, 1) for b in (0, 1)]
OFF = list(itertools.product((0, 1), repeat=3))
def lateral(side, d): return (int(side[(d - 1) % 4] == 'S'), int(side[(d + 1) % 4] == 'S'))
columns = set()                 # (coal, sand, silicon, N, coal sources, sand sources, edge labels, wild edges)
def add(side, mode, offers, acc, lat):
    if not corners_ok(side, lat): return
    r = look(side, mode, offers, acc)
    if r is None: return
    c, z, i, n, mine, my = r
    if not (c or z or i or n or mine): return
    edges = []
    for d in mine:
        # seen from the neighbor my lateral sides are swapped
        me = (mine[d], my[d], lateral(side, d)); it = (offers[d], acc[d], lat[d][::-1])
        edges.append((me, it))
    columns.add((c, z, i, n, side.count('C') + side.count('x'), side.count('Z') + side.count('y'), tuple(sorted(edges)), side.count('x') + side.count('y'), side.count('x') - side.count('u'), side.count('y') - side.count('v')))
none = {d: None for d in range(4)}
for side in itertools.product(OTHER, repeat=4):
    if side != min(side[i:] + side[:i] for i in range(4)): continue
    for m in MODES: add(side, m, none, none, none)
labels = [(o, a, l) for o in OFF for a in (0, 1) for l in LAT]
for rest in itertools.product(OTHER, repeat=3):
    side = ('G',) + rest
    for m in MODES:
        for o, a, l in labels: add(side, m, {0: o}, {0: a}, {0: l})
for a, b in ((0, 1), (0, 2)):
    for rest in itertools.product(OTHER, repeat=2):
        side = [None] * 4; side[a] = side[b] = 'G'
        for d, r in zip([d for d in range(4) if d not in (a, b)], rest): side[d] = r
        side = tuple(side)
        if 'S' not in side and not set(side) & set('CZKNxy'): continue
        for m in MODES:
            for (o, x, l), (p, y, q) in itertools.product(labels, repeat=2):
                add(side, m, {a: o, b: p}, {a: x, b: y}, {a: l, b: q})
# three or four gates beside it: the last side r may do anything, and an edge fits every label that r allows
for r in OTHER:
    columns.add((int(r in 'SPu'), int(r in 'SQv'), int(r == 'S'), int(r == 'N'), int(r in 'Cx'), int(r in 'Zy'), (), r, int(r == 'x') - int(r == 'u'), int(r == 'y') - int(r == 'v')))
# beside a sink, silicon comes in from at most two gates (a sorter), or from gates that hand over no coal or sand
columns.add((0, 0, 0, 0, 0, 0, (), 'Kany', 0, 0))
print(len(columns), 'kinds of gate', file=sys.stderr)

rows = [r for r in make.ROWS]
base, names, flat = [], [], []
for n, c, b in rows:
    if n.startswith(('cross-i', 'edges-', 'reach-', 'sink-', 'inputs-', 'match-')): continue
    base.append((n, {v: x for v, x in c.items() if not v.startswith(('G_', 'z_'))}, b))
names = sorted({v for r in base for v in r[1]} | {v for v in make.COST if not v.startswith('G_')})
col = {v: j for j, v in enumerate(names)}; at = {r[0]: i for i, r in enumerate(base)}
I, J, V, cost = [], [], [], [float(make.COST.get(v, 0)) for v in names]
for i, (n, c, b) in enumerate(base):
    for v, x in c.items(): I.append(i); J.append(col[v]); V.append(float(x))
rhs = [-float(r[2]) for r in base]
pair = {}
def edge_row(e):
    """One equation for each pair of labels, counted + from one end and - from the other."""
    if e not in pair: pair[e] = len(pair) // 2 * 2; pair[e[::-1]] = pair[e] + (e != e[::-1])
    return pair[e] // 2, 1 if pair[e] % 2 == 0 else -1
eq = []; j = len(names); wild = []
for c, z, s, n, C, Z, edges, w, dc, dz in columns:
    cost.append(1.0)
    for r, x in (('sides-Gc', c), ('sides-Gs', z), ('silicon', s), ('out-N', n), ('sources-Gc', -C), ('sources-Gs', -Z), ('cross-c', -dc), ('cross-s', -dz)):
        if x: I.append(at[r]); J.append(j); V.append(x)
    for e in edges:
        if e[0] == e[1]: continue
        r, g = edge_row(e); eq.append((r, j, g))
    crossed = w if isinstance(w, int) else int(w in ('x', 'y'))
    if crossed: I.append(at['lanes-J']); J.append(j); V.append(-crossed)
    if isinstance(w, str): wild.append((j, w))
    j += 1
CAN = {'C': (0, 1, 0), 'Z': (0, 0, 1), 'N': (1, 0, 0), 'x': (0, 1, 0), 'y': (0, 0, 1)}
label = {}; other = {}
for e in pair: label[edge_row(e)] = e[0]; other[edge_row(e)] = e[1]          # what the end counted with this sign shows
for a, r in wild:
    wr = len(rhs); rhs.append(0.0); I.append(wr); J.append(a); V.append(4 if r == '-' else 3)
    two = None
    if r in ('K', 'x', 'y'): two = len(rhs); rhs.append(0.0); I.append(two); J.append(a); V.append(2)
    for (q, g), (offer, acc, lat) in label.items():
        if all(x <= y for x, y in zip(offer, CAN.get(r, (0, 0, 0)))) and acc <= (r[0] in 'Kxy') and (r != 'Kany' or not acc or not any(other[q, g][0])) and sum(lat) <= (r == 'S'):
            cost.append(0.0); eq.append((q, j, g)); I.append(wr); J.append(j); V.append(-1)
            if two and acc: I.append(two); J.append(j); V.append(-1)
            j += 1
A = coo_matrix((V, (I, J)), shape=(len(rhs), j)).tocsr()
R, K, G = zip(*eq); E = coo_matrix((G, (R, K)), shape=(max(R) + 1, j)).tocsr()
big = 1e4
bounds = [(big, big) if v == 'k' else (0, None) for v in names] + [(0, None)] * (j - len(names))
s = linprog(cost, A_ub=-A, b_ub=-np.array(rhs), A_eq=E, b_eq=np.zeros(E.shape[0]), bounds=bounds, method='highs')
print(s.message, s.fun / big)
cs = list(columns)
for v, x in zip(names, s.x):
    if x > 1e-3 * big: print(f'  {v} {x / big:.4f}')
for c, x in zip(cs, s.x[len(names):]):
    if x > 1e-3 * big: print(f'  {x / big:.4f}', c)
