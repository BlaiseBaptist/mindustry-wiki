"""Re-check the working prints in results/k{K}.json.

  python3 replay.py K [--float-ticks N]

For each witness: rerun it (Nominal) to its cycle; check that no silicon
ever sits on a belt whose chain ends in a smelter (a jam risk the static
encoding does not exclude); count how many of the listed tile orders also
work; and run it with Float timing (the game's rounding) for N ticks,
reporting silicon delivered against k * 1.5/s.
"""
import argparse
import json
import os
import sys
from fractions import Fraction

import sim
from sim import in_range
from search import Print, make_tiles, tile_orders, grid_of, show, compositions
import random

HERE = os.path.dirname(os.path.abspath(__file__))


def machine(p, wit, order, timing='nominal', scale=Fraction(1)):
    tiles, index = make_tiles(p, wit['speeds'], order)
    inl = []
    ports = wit['coal'] + wit['sand']
    nc = len(wit['coal'])
    for j, b in enumerate(ports):
        item = 'c' if j < nc else 'a'
        rate = Fraction(wit['coal_rates'][j], 40) if j < nc else Fraction(wit['sand_rates'][j - nc], 40)
        rate *= scale
        inl.append((index[b], item, rate, wit['sides'][j]))
    return sim.Machine(tiles, inl, timing=timing), index


def feeders(p):
    """Belts whose chain ends in a smelter."""
    return set(b for b in p.belts if p.chain[b][0][0] == 'smelter')


def node_range(nx, ny, tx, ty):
    """Laser range from a node to a 1x1 block (centre to edge < 6 tiles)."""
    def reach(n, t):
        return max(0, 2 * t - (2 * n + 1)) + max(0, (2 * n + 1) - (2 * t + 2))
    return reach(nx, tx) ** 2 + reach(ny, ty) ** 2 < 144


def power_plan(p):
    """Can ONE grid connection power every smelter? Edges: touching (free;
    node-node and node-smelter), laser node-node and node-smelter in range
    (each uses a slot on every node it joins). 0-1 BFS from each node as the
    grid node, touching first; returns the best plan's laser links per node
    (with the grid's link), or None if some smelter can't be reached."""
    import collections
    S, N = p.smelters, p.nodes
    def adj(a, b):
        ka, xa, ya, _ = p.blocks[a]
        kb, xb, yb, _ = p.blocks[b]
        cells = lambda k, x, y: [(x + i, y + j) for i in range(2 if k == 'S' else 1) for j in range(2 if k == 'S' else 1)]
        A, B = cells(ka, xa, ya), cells(kb, xb, yb)
        return any(abs(c[0] - d[0]) + abs(c[1] - d[1]) == 1 for c in A for d in B)
    edges = collections.defaultdict(list)
    for n in N:
        _, nx, ny, _ = p.blocks[n]
        for m in N + S:
            if m == n:
                continue
            if adj(n, m):
                edges[n].append((m, 0)); edges[m].append((n, 0))
            else:
                _, mx, my, _ = p.blocks[m]
                ok = node_range(nx, ny, mx, my) if m in N else in_range(nx, ny, mx, my)
                if ok:
                    edges[n].append((m, 1)); edges[m].append((n, 1))
    best = None
    for g in N:
        dist = {g: 0}
        parent = {}
        dq = collections.deque([g])
        while dq:
            u = dq.popleft()
            for v, c in edges[u]:
                if v not in dist or dist[u] + c < dist[v]:
                    dist[v] = dist[u] + c
                    parent[v] = (u, c)
                    (dq.appendleft if c == 0 else dq.append)(v)
        if any(s not in dist for s in S):
            continue
        slots = collections.Counter({g: 1})
        for v, (u, c) in parent.items():
            if c:
                for x in (u, v):
                    if x in N:
                        slots[x] += 1
        worst = max(slots[n] for n in N)
        if best is None or worst < best[0]:
            best = (worst, g, dict(slots))
    if best is None:
        return None
    return dict(max_slots=best[0], ok=best[0] <= 10, grid_node=p.blocks[best[1]][1:3])


def check(p, wit, k, float_ticks):
    m, index = machine(p, wit, wit['order'])
    ok, why, info = m.run(k)
    # silicon on a feeding belt, over the transient and one period
    bad = set(index[b] for b in feeders(p))
    st = m.start()
    dirty = 0
    for t in range(info.get('start', 0) + info.get('period', 0) + 1):
        m.tick(st)
        for i in bad:
            if any(it == 's' for it, _ in st['cells'][i][1]):
                dirty += 1
                break
    rng = random.Random(1)
    orders = tile_orders(p, rng, 6)
    good = 0
    for o in orders:
        mm, _ = machine(p, wit, o)
        good += mm.run(k)[0]
    res = dict(power=power_plan(p), nominal=[ok, why, info], silicon_on_feeding_belt_ticks=dirty,
               orders_working='%d of %d' % (good, len(orders)))
    if float_ticks:
        mf, _ = machine(p, wit, wit['order'], timing='float')
        st = mf.start()
        made = 0
        try:
            for t in range(float_ticks):
                made += mf.tick(st)[0]
            res['float'] = '%d silicon in %d ticks; k*1.5/s would be %.1f' % (made, float_ticks, k * float_ticks / 40)
        except sim.Fault as f:
            res['float'] = 'fault: %s' % f
    # drift: crafts take 40 + 1/50 ticks on average; feeds slowed to match
    md, _ = machine(p, wit, wit['order'], timing='drift', scale=Fraction(2000, 2001))
    st = md.start()
    made = 0
    try:
        for t in range(160080):
            s = md.tick(st)[0]
            if t >= 80040:
                made += s
        res['drift'] = '%d silicon in ticks 80040-160080; crafting rate gives %d' % (made, k * 80040 * 50 // 2001)
        res['drift_ok'] = made >= k * 80040 * 50 // 2001 - 3 * k
    except sim.Fault as f:
        res['drift'] = 'fault: %s' % f
        res['drift_ok'] = False
    return res


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('k', type=int)
    ap.add_argument('--float-ticks', type=int, default=36000)
    ap.add_argument('--limit', type=int, default=1000)
    ap.add_argument('--tag', default='')
    a = ap.parse_args()
    path = os.path.join(HERE, 'results', 'k%d%s.json' % (a.k, a.tag))
    d = json.load(open(path))
    out = []
    n = 0
    for box in d['boxes']:
        for pr in box['prints']:
            if not pr.get('works') or n >= a.limit:
                continue
            n += 1
            w, h = box['w'], box['h']
            # rebuild the print from the grid rows (top row first)
            blocks = []
            for r, row in enumerate(pr['grid']):
                y = h - 1 - r
                for x, ch in enumerate(row):
                    if ch == 'S':
                        blocks.append(('S', x, y, 0))
                    elif ch == 'N':
                        blocks.append(('N', x, y, 0))
                    elif ch in '>^<v':
                        blocks.append(('B', x, y, '>^<v'.index(ch)))
            blocks.sort()
            p = Print(blocks, w, h)
            res = check(p, pr['witness'], a.k, a.float_ticks)
            res['grid'] = pr['grid']
            out.append(res)
            print(' / '.join(pr['grid']), json.dumps({x: res[x] for x in res if x != 'grid'}), flush=True)
    with open(os.path.join(HERE, 'results', 'replay_k%d%s.json' % (a.k, a.tag)), 'w') as f:
        json.dump(out, f, indent=1)


if __name__ == '__main__':
    main()
