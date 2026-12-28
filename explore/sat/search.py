"""Minimum-area search: for each box in increasing area, refute it with the
SAT solver or list every solution of the static encoding, then simulate them.

  python3 search.py K [--max-area A] [--cap N] [--out DIR]

Writes DIR/k{K}.json with every box tried, and prints a summary.
"""
import argparse
import json
import os
import random
import sys
import time
from itertools import product
from fractions import Fraction

from pysat.solvers import Solver

from encode import Enc, show, DX, DY, opp, in_range
import sim

ROT = {'>': 0, '^': 1, '<': 2, 'v': 3}


def boxes(area):
    for w in range(2, area + 1):
        if area % w == 0 and area // w >= w:
            yield w, area // w


# ---------- symmetry: canonical form of a grid under the box's symmetries ----------

def transforms(w, h):
    """Maps (x, y, d) -> (x', y', d') for the symmetries of a w x h box that keep it w x h."""
    t = [lambda x, y, d: (x, y, d),
         lambda x, y, d: (w - 1 - x, y, [2, 1, 0, 3][d]),
         lambda x, y, d: (x, h - 1 - y, [0, 3, 2, 1][d]),
         lambda x, y, d: (w - 1 - x, h - 1 - y, (d + 2) % 4)]
    if w == h:
        t += [lambda x, y, d: (y, x, [1, 0, 3, 2][d]),
              lambda x, y, d: (h - 1 - y, x, (d + 1) % 4),
              lambda x, y, d: (y, w - 1 - x, (d + 3) % 4),
              lambda x, y, d: (h - 1 - y, w - 1 - x, [3, 2, 1, 0][d])]
    return t


def blocks_of(g):
    """grid -> list of (kind, x, y, d) with smelters by lower left tile."""
    out = []
    for (x, y), ch in g.items():
        if ch == 'S':
            out.append(('S', x, y, 0))
        elif ch == 'N':
            out.append(('N', x, y, 0))
        elif ch in ROT:
            out.append(('B', x, y, ROT[ch]))
    return sorted(out)


def canon(g, w, h):
    bl = blocks_of(g)
    best = None
    for f in transforms(w, h):
        img = []
        for (kd, x, y, d) in bl:
            if kd == 'S':
                xs = [f(x + a, y + b, 0)[:2] for a in (0, 1) for b in (0, 1)]
                img.append(('S', min(p[0] for p in xs), min(p[1] for p in xs), 0))
            else:
                nx, ny, nd = f(x, y, d)
                img.append((kd, nx, ny, nd if kd == 'B' else 0))
        img = tuple(sorted(img))
        if best is None or img < best:
            best = img
    return best


def grid_of(blocks, w, h):
    g = {(x, y): '.' for x in range(w) for y in range(h)}
    for kd, x, y, d in blocks:
        if kd == 'S':
            for a in (0, 1):
                for b in (0, 1):
                    g[x + a, y + b] = 's'
            g[x, y] = 'S'
        elif kd == 'N':
            g[x, y] = 'N'
        else:
            g[x, y] = '>^<v'[d]
    return g


# ---------- static check of a concrete print with chosen inlets ----------

class Print:
    def __init__(self, blocks, w, h):
        self.w, self.h = w, h
        self.blocks = blocks
        self.at = {}
        for i, (kd, x, y, d) in enumerate(blocks):
            if kd == 'S':
                for a in (0, 1):
                    for b in (0, 1):
                        self.at[x + a, y + b] = i
            else:
                self.at[x, y] = i
        self.belts = [i for i, b in enumerate(blocks) if b[0] == 'B']
        self.smelters = [i for i, b in enumerate(blocks) if b[0] == 'S']
        self.nodes = [i for i, b in enumerate(blocks) if b[0] == 'N']
        self.chain = {b: self.follow(b) for b in self.belts}
        # inlets: edge belts whose front is inside the box
        self.inlet_spots = []
        for b in self.belts:
            _, x, y, d = blocks[b]
            fx, fy = x + DX[d], y + DY[d]
            if (x in (0, w - 1) or y in (0, h - 1)) and self.inside(fx, fy):
                self.inlet_spots.append(b)

    def inside(self, x, y):
        return 0 <= x < self.w and 0 <= y < self.h

    def follow(self, b):
        """('sink',) / ('smelter', i) / ('stop',) / ('loop',), and the belts on the way."""
        seen = []
        while True:
            seen.append(b)
            _, x, y, d = self.blocks[b]
            fx, fy = x + DX[d], y + DY[d]
            if not self.inside(fx, fy):
                return ('sink',), seen
            t = self.at.get((fx, fy))
            if t is None or self.blocks[t][0] == 'N':
                return ('stop',), seen
            if self.blocks[t][0] == 'S':
                return ('smelter', t), seen
            if self.blocks[t][3] == opp(d):
                return ('stop',), seen
            if t in seen:
                return ('loop',), seen
            b = t

    def touching(self, s):
        _, x, y, _ = self.blocks[s]
        for b in self.belts:
            _, bx, by, d = self.blocks[b]
            t = sim.touch(x, y, bx, by)
            if t is not None:
                yield b, t

    def powered_possible(self, s):
        _, x, y, _ = self.blocks[s]
        return any(in_range(self.blocks[n][1], self.blocks[n][2], x, y) for n in self.nodes)

    def emits(self, s):
        for b, t in self.touching(s):
            if self.blocks[b][3] != opp(t) and self.chain[b][0] == ('sink',):
                return True
        return False

    def running(self, coal, sand):
        """Smelters that pass the static test for these inlets, or None if an
        inlet's chain does not end in such a smelter."""
        gets = {}
        for b in coal:
            e = self.chain[b][0]
            if e[0] != 'smelter':
                return None
            gets.setdefault(e[1], set()).add('c')
        for b in sand:
            e = self.chain[b][0]
            if e[0] != 'smelter':
                return None
            gets.setdefault(e[1], set()).add('a')
        run = set(s for s in self.smelters if gets.get(s) == {'c', 'a'}
                  and self.powered_possible(s) and self.emits(s))
        if any(s not in run for s in gets):
            return None
        return run

    def assignments(self, k, limit=None):
        """Choices of coal and sand inlets that pass the static test. Only an
        inlet spot whose chain ends in a smelter can be an inlet, and a fed
        smelter needs both items, so the spots are grouped by the smelter they
        reach; per group: no inlets, or a labelling with both items. Generated
        lazily, fewest inlets first, every fed group before fewer; at most
        `limit` choices (None: all)."""
        groups = {}
        for b in self.inlet_spots:
            e = self.chain[b][0]
            if e[0] == 'smelter':
                groups.setdefault(e[1], []).append(b)
        keys = sorted(groups)
        opts = []
        for s in keys:
            g = groups[s]
            labs = [lab for lab in product((None, 'c', 'a'), repeat=len(g))
                    if 'c' in lab and 'a' in lab]
            labs.sort(key=lambda lab: sum(x is not None for x in lab))
            opts.append(labs + [(None,) * len(g)])
        n = 0
        for choice in product(*opts):
            coal, sand = [], []
            for s, lab in zip(keys, choice):
                for b, x in zip(groups[s], lab):
                    if x == 'c':
                        coal.append(b)
                    elif x == 'a':
                        sand.append(b)
            if not coal or not sand:
                continue
            run = self.running(coal, sand)
            if run is not None and len(run) >= k:
                yield coal, sand, run
                n += 1
                if limit is not None and n >= limit:
                    return

    def feed_sides(self, b):
        """For an inlet: True (from the side) / False (from behind), for each
        outside neighbour that is not the belt's front."""
        _, x, y, d = self.blocks[b]
        res = set()
        for o in range(4):
            if self.inside(x + DX[o], y + DY[o]) or o == d:
                continue
            moving = opp(o)
            res.add(moving != d)
        return sorted(res)


def compositions(n, parts):
    if parts == 1:
        if n >= 1:
            yield (n,)
        return
    for first in range(1, n - parts + 2):
        for rest in compositions(n - first, parts - 1):
            yield (first,) + rest


def balanced(n, parts, keep=2000):
    """compositions, the most even first (only the `keep` most even when
    there are more than 50000)"""
    from math import comb
    if comb(n - 1, parts - 1) > 50000:
        import heapq
        return heapq.nsmallest(keep, compositions(n, parts), key=lambda c: (max(c) - min(c), c))
    return sorted(compositions(n, parts), key=lambda c: (max(c) - min(c), c))


def tile_orders(p, rng, extra):
    """A few tile orders: smelters first, belts first, downstream first,
    upstream first, then `extra` random ones."""
    S, B, N = p.smelters, p.belts, p.nodes
    depth = {b: len(p.chain[b][1]) for b in B}
    orders = [S + B + N, B + S + N, S + sorted(B, key=lambda b: depth[b]) + N,
              S + sorted(B, key=lambda b: -depth[b]) + N]
    allb = S + B + N
    for _ in range(extra):
        o = list(allb)
        rng.shuffle(o)
        orders.append(o)
    out = []
    for o in orders:
        if o not in out:
            out.append(o)
    return out


def simulate(p, k, budget):
    """Try inlet choices, feed sides, integer rate splits, belt speeds and tile
    orders until one runs k smelters. Cheap, likely combinations go first,
    round-robin over the inlet choices. Returns (witness or None, tries,
    complete, reasons) where complete says every combination of the family
    (all inlet choices, sides, integer splits, the listed tile orders, and
    every speed assignment when there are at most speed_bits belts) was tried."""
    rng = random.Random(1)
    nb = len(p.belts)
    uniform = [('titanium',) * nb, ('conveyor',) * nb]
    mixed = []
    complete = True
    if nb <= budget['speed_bits']:
        mixed = [s for s in product(('conveyor', 'titanium'), repeat=nb) if s not in uniform]
    else:
        complete = False
    orders = tile_orders(p, rng, budget['random_orders'])
    jobs = []
    na = 0
    for ai, (coal, sand, run) in enumerate(p.assignments(k, budget.get('max_assign'))):
        na += 1
        sides = list(product(*[p.feed_sides(b) for b in coal + sand]))
        crs = balanced(k, len(coal))
        srs = balanced(2 * k, len(sand))
        ms = budget.get('max_splits')
        if ms and (len(crs) > ms or len(srs) > ms):
            crs, srs, complete = crs[:ms], srs[:ms], False
        for si, side in enumerate(sides):
            for ci, cr in enumerate(crs):
                for ri, sr in enumerate(srs):
                    for pi, speeds in enumerate(uniform + mixed):
                        for oi, order in enumerate(orders):
                            pri = (pi >= 2, ci + ri, pi, oi, si, ai)
                            jobs.append((pri, coal, sand, side, cr, sr, speeds, order))
                if len(jobs) > 2000000:
                    complete = False
                    break
    if budget.get('max_assign') and na >= budget['max_assign']:
        complete = False
    jobs.sort(key=lambda j: j[0])
    reasons = {}
    tries = 0
    for (pri, coal, sand, side, cr, sr, speeds, order) in jobs:
        if tries >= budget['max_tries']:
            return None, tries, False, reasons
        tries += 1
        res = run_one(p, coal, sand, side, cr, sr, speeds, order, k)
        if res[0]:
            return dict(coal=coal, sand=sand, sides=list(side), coal_rates=list(cr),
                        sand_rates=list(sr), speeds=list(speeds), order=order,
                        result=res[2]), tries, complete, reasons
        why = res[1] if not res[1].startswith('fault') else 'fault: ' + res[1].split(': ', 1)[1]
        if res[1] == 'cycle':
            why = 'cycle, %d of %d silicon' % (res[2]['silicon'] * 40, k * res[2]['period'])
        reasons[why] = reasons.get(why, 0) + 1
    return None, tries, complete, reasons


def make_tiles(p, speeds, order):
    sp = dict(zip(p.belts, speeds))
    tiles, index = [], {}
    for i in order:
        kd, x, y, d = p.blocks[i]
        index[i] = len(tiles)
        if kd == 'S':
            tiles.append(('smelter', x, y, 0))
        elif kd == 'N':
            tiles.append(('node', x, y, 0))
        else:
            tiles.append((sp[i], x, y, d))
    return tiles, index


def run_one(p, coal, sand, side, cr, sr, speeds, order, k):
    tiles, index = make_tiles(p, speeds, order)
    inl = []
    ports = coal + sand
    for j, b in enumerate(ports):
        item = 'c' if j < len(coal) else 'a'
        rate = Fraction(cr[j], 40) if j < len(coal) else Fraction(sr[j - len(coal)], 40)
        inl.append((index[b], item, rate, side[j]))
    # The print's tight box is the search box: make sure the simulator sees it
    m = sim.Machine(tiles, inl)
    if m.box != (0, 0, p.w - 1, p.h - 1):
        return False, 'box', {}
    return m.run(k, limit=200000)


def enumerate_box(w, h, k, cap, proofdir=None, safe=False):
    e = Enc(w, h, k, safe=safe)
    t0 = time.time()
    sols = {}
    proj = e.projection()
    status = 'complete'
    with Solver(name='cadical153', bootstrap_with=e.cnf.clauses) as s:
        while True:
            if not s.solve():
                break
            model = s.get_model()
            g = e.decode(model)
            c = canon(g, w, h)
            sols.setdefault(c, g)
            val = set(l for l in model if l > 0)
            s.add_clause([-l for l in proj if l in val])
            if len(sols) >= cap:
                status = 'capped'
                break
    return e, sols, status, time.time() - t0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('k', type=int)
    ap.add_argument('--max-area', type=int, default=200)
    ap.add_argument('--cap', type=int, default=5000)
    ap.add_argument('--max-tries', type=int, default=200)
    ap.add_argument('--random-orders', type=int, default=2)
    ap.add_argument('--speed-bits', type=int, default=6)
    ap.add_argument('--out', default=os.path.join(os.path.dirname(os.path.abspath(__file__)), 'results'))
    ap.add_argument('--start-area', type=int, default=None)
    ap.add_argument('--safe', action='store_true', help='witness hunting only: see Enc')
    ap.add_argument('--tag', default='')
    ap.add_argument('--max-splits', type=int, default=None, help='cap on rate splits per item')
    ap.add_argument('--max-assign', type=int, default=None, help='cap on inlet choices per print')
    a = ap.parse_args()
    k = a.k
    budget = dict(max_splits=a.max_splits, max_assign=a.max_assign, max_tries=a.max_tries, random_orders=a.random_orders, speed_bits=a.speed_bits)
    os.makedirs(a.out, exist_ok=True)
    log = []
    found_area = None
    area = a.start_area or (5 * k + 2)
    while area <= a.max_area:
        for (w, h) in boxes(area):
            e, sols, status, dt = enumerate_box(w, h, k, a.cap, safe=a.safe)
            entry = dict(w=w, h=h, area=area, safe=a.safe, clauses=len(e.cnf.clauses), vars=e.pool.top,
                         sat_solutions=len(sols), enumeration=status, sat_seconds=round(dt, 2),
                         prints=[])
            print('k=%d %dx%d area %d: %d static solutions (%s) %.1fs' %
                  (k, w, h, area, len(sols), status, dt), flush=True)
            for c, g in sols.items():
                blocks = list(c)
                p = Print(blocks, w, h)
                wit, tries, complete, reasons = simulate(p, k, budget)
                rec = dict(grid=show(grid_of(blocks, w, h), w, h).split('\n'), tries=tries,
                           exhaustive_family=complete and wit is None, works=wit is not None)
                if not wit:
                    rec['fail_reasons'] = dict(sorted(reasons.items(), key=lambda r: -r[1])[:4])
                if wit:
                    rec['witness'] = wit
                    found_area = area
                entry['prints'].append(rec)
                print('   %s  %s tries=%d%s' % (' / '.join(rec['grid']), 'WORKS' if wit else 'fails',
                                                 tries, '' if complete else ' (budget)'), flush=True)
            log.append(entry)
            with open(os.path.join(a.out, 'k%d%s.json' % (k, a.tag)), 'w') as f:
                json.dump(dict(k=k, boxes=log), f, indent=1)
        if found_area is not None:
            break
        area += 1
    print('k=%d: first area with a simulated working print: %s' % (k, found_area))


if __name__ == '__main__':
    main()
