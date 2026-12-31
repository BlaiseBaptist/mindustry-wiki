"""lines.py against model/GenBlocks.bend, after every tick, as explore/genauto/compare.py. usage: models.py [-n ticks] name...   Dry prints only."""
import argparse
from lines import *
import compare as Cm
Cm.Sim = Lines
def ours(c, ticks):
    _, n, d, nominal, rev, load_ = c; p = Print(d); p.flow(); r = recipe(p); names = Cm.order(r); sim = Lines(p, nominal); top = Cm.rates(p, r, load_); size = len([t for t in d['tiles'] if not t.get('outside')])
    if rev: [sim.near[k].reverse() for k in range(size)]
    first = p.feeds[0][1]; fs = [i for i, f in enumerate(p.feeds) if f[1] == first] + [i for i, f in enumerate(p.feeds) if f[1] != first]; level = {i: 0 for i in fs}; out = []; unit = 60000
    for _ in range(ticks):
        sim.begin(); sold = sim.sold
        for i in fs: level[i] += top[p.feeds[i][1]]; level[i] = min(level[i] - unit * sim.feed(i, min(6, level[i] // unit)), 5 * unit)
        sim.run(); row = []
        for k in range(size):
            t, b = sim.cells[k], p.B[k].b
            if b in SPEED: row.append('B/%s/%d' % (''.join('%d@%d,' % (names.index(a), q) for a, q in t['load']), t['low']))
            elif b in CRAFT: row.append('C/%s/%d/%d' % (''.join('%d,' % (t['made'] if x == sim.goal else t[x]) for x in names), t['prog'], t['turn']))
            elif b in HUBS: row.append('R/%s/%s' % ('-' if t['item'] is None else names.index(t['item']), ''.join('%d,' % t['turns'].get(x, 0) for x in names)))
            elif b in LINKS: row.append('S/%s/%d' % (''.join('%d,' % t.get(x, 0) for x in names), t['turn']))
            else: row.append('-')
        out.append((sim.sold - sold, row))
    return out
Cm.ours = ours
if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=700); a.add_argument('names', nargs='*'); a = a.parse_args(); jobs = [(n, d) for _, n, d in load(a.names)]; cs = Cm.cases(jobs); bad = 0
    with Cm.ThreadPoolExecutor(3) as pool:
        for c, b in (x for r in pool.map(lambda c: Cm.run(c, a.n), [cs[i::4] for i in range(4)]) for x in r): bad += bool(b); print('%-32s %s %s %s %s' % (c[1], 'nominal' if c[3] else 'float', 'reversed' if c[4] else 'placed', c[5], b or 'same after every tick'))
    sys.exit(bad > 0)
