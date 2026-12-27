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
    res = dict(nominal=[ok, why, info], silicon_on_feeding_belt_ticks=dirty,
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
    a = ap.parse_args()
    path = os.path.join(HERE, 'results', 'k%d.json' % a.k)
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
    with open(os.path.join(HERE, 'results', 'replay_k%d.json' % a.k), 'w') as f:
        json.dump(out, f, indent=1)


if __name__ == '__main__':
    main()
