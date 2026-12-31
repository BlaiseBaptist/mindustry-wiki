"""The invariant of a line of blocks (README.md), tested on runs, with (3) to (5) of check.py. usage: serve.py [-n ticks] [-r runs] [name or file.json...]
gap: what a maker or a block and all behind it lack to be full. through: ticks an item needs for its way through a block. The targets of v are
hungry from when together they lack more than their losses and (lag_v + 1) steps for each maker behind them, until they lack no more than their losses. An item is due if it is in v for more than
through + lag ticks. Debts: q more for an item that comes in, k less a tick, never under 0. D: the largest debt among the targets of v.
 (a) the targets of v become hungry only while no item of v is due.
While they are:
 (b) an item of v is due only while D >= k, so never if v hands to makers alone;
 (c) debt_v + k (through + lag) >= q held_v + D;
 (d) if v refuses, debt_v >= k (1 + lag of the block before v); 0 for the first. It follows from (c) if q cap_v is k (through + lag + 1 + lag before) or more.
So if the first block refuses with a debt under k, no targets anywhere are hungry, and the stock is at least F."""
from check import *
class Serve(Watch):
    def __init__(s, *a):
        super().__init__(*a); s.fed = {}; s.d0 = {}; s.least = {}; s.empty = {}; s.age = {}
        for x, l in s.L.items():
            l.sure = {}
            for v in l.post: l.sure[v] = l.q * l.C - l.T if v[0] in l.p.makers else 0 if v in l.pit else l.q * l.cap[v] + sum(l.sure[w] for w in l.to[v])
    def take(s, x, l, v):
        super().take(x, l, v); s.age.setdefault((x, v), []).append(s.sim.time); s.d0[x, v] = s.d0.get((x, v), 0) + l.q
        for u in l.to:
            if v in l.to[u] and u not in l.pit:
                if s.age.get((x, u)): s.age[x, u].pop(0)
    def look(s): pass
    def ready(s, x, l, v): a = s.age.get((x, v)); return bool(a) and s.sim.time - a[0] > l.through[v] + l.lag[v]
    def tick(s, come, debt, t):
        for x, l in s.L.items():
            for v in l.to: s.empty[x, v] = v[0] not in l.p.makers and not s.ready(x, l, v)
        for a in s.d0: s.d0[a] = max(s.d0[a] - s.L[a[0]].k, 0)
        super().tick(come, debt, t)
        if not s.sim.warm: return
        for x, l in s.L.items():
            sub = {}
            for v in l.post:
                sub[v] = l.q * l.held(s.sim, v) - s.sim.cells[v[0]]['step'] if v[0] in l.p.makers else 0 if v in l.pit else l.q * l.held(s.sim, v) + sum(sub[w] for w in l.to[v])
            for v in l.order:
                if v[0] in l.p.makers or v in l.pit: continue
                ws = [w for w in l.to[v] if w not in l.pit]; due = s.ready(x, l, v)
                over = sum(l.full[w] - sub[w] - len(l.under[w]) * (l.lag[v] + 1) for w in ws); was = s.fed.get((x, v), True)
                ok = over <= 0 if was else over + sum(len(l.under[w]) * (l.lag[v] + 1) for w in ws) <= 0
                if not ok and was and (x, v) in s.fed and due and not s.empty[x, v]: s.fail('(a)', (x, l.kind[v], v, 'over by %d' % over))
                s.fed[x, v] = ok
                if ok: continue
                D = lambda u: s.d0.get((x, u), 0)
                top = max([0] + [D(w) for w in ws if w[0] not in l.p.makers]); far = l.through[v] + l.lag[v]
                if due and not was and top < l.k: s.fail('(b)', (x, l.kind[v], v, 'over by %d' % over, 'ticks', s.sim.time - s.age[x, v][0], float(top)))
                if D(v) + l.k * far < l.q * l.held(s.sim, v) + top: s.fail('(c)', (x, l.kind[v], v, float(D(v)), l.held(s.sim, v), float(top)))
                if s.shut(l, v):
                    y = D(v) / l.k - l.back[v]; s.least[x, v] = min(s.least.get((x, v), 10**6), y)
                    if y < 1: s.fail('(d)', (x, l.kind[v], v, float(D(v))))
def through(l, v):
    b = l.kind[v]
    if b in SPEED: j = belt(SPEED[b]); return (j['h'] if l.cap[v] == 2 else j['j']) + 1
    if b in HUBS and l.lag[v] == 1: return 0
    return {'junction': 26, 'link': 74, 'phase-conveyor': 2 if l.p.B[v[0]].to else 1}.get(b, 1)
def work(job):
    n, d, ticks, runs = job; p = Print(d); p.flow(); sim = Lines(p); L = {}
    try:
        for x in sim.items: L[x] = Line(p, x, sim.T, sim.need, sim.C, sim.goal); L[x].T = sim.T; L[x].through = {v: through(L[x], v) for v in L[x].to}
    except AssertionError as e: return '%-32s %d  no: %s' % (n, len(p.makers), e)
    bad = {}; least = {}
    for l in L.values(): l.back = {w: l.lag[v] for v in l.to for w in l.to[v]}; l.back[l.head] = 0
    for s in range(runs):
        w, e = go(p, ticks, s, None, lambda sim, o, m: Serve(sim, o, m, L), Stalled if s % 2 else Lines)
        if e: bad['fault'] = e
        for a, b in w.bad.items(): bad.setdefault(a, (s,) + b)
        for a, b in w.least.items(): least[a] = min(least.get(a, 10**6), b)
    r = ''; good = True
    for x, l in L.items():
        slow = [v for v in l.order if v[0] not in p.makers and v not in l.pit and l.q * l.cap[v] < l.k * (l.through[v] + l.lag[v] + 1 + l.back[v])]; good &= not slow and l.spare > l.k
        r += '\n   %s: F %d, low %d, spare %d, needs over %d; places in ticks / needed (least debt over what (d) asks): ' % (x, l.F, l.low, l.spare, l.k) + ', '.join('%s %.1f / %d%s (%s)' % (l.kind[v], l.q * l.cap[v] / l.k, l.through[v] + l.lag[v] + 1 + l.back[v], ' TOO SLOW' if v in slow else '',
            '%.1f' % least[x, v] if (x, v) in least else '-') for v in l.order if v[0] not in p.makers and v not in l.pit)
    return '%-32s %d  %s' % (n, len(p.makers), 'FAILS' if bad else 'ok' if good else 'sums') + r + ''.join('\n      %s %s' % (a, str(b)[:200]) for a, b in bad.items())
if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=3000); a.add_argument('-r', type=int, default=6); a.add_argument('names', nargs='*'); a = a.parse_args()
    J = [(f, json.load(open(f)), a.n, a.r) for f in a.names if f.endswith('.json')] + [(n, d, a.n, a.r) for _, n, d in load([f for f in a.names if not f.endswith('.json')])]
    with mp.Pool(2) as pool: [print(x, flush=True) for x in pool.imap(work, J)]
