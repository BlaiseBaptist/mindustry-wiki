"""What must a longer line satisfy? Runs prints under lumpy supply and measures, per item, S = q W - D (W: items in the line and in
makers, D: steps done of crafts under way): its least value when the credit has to be cut because the line refused too long,
and its greatest when a maker starves. The law of explore/auto needs the first above the second.
usage: margin.py [-n ticks] [-r runs] [-H items] [name...]"""
import random, argparse, multiprocessing as mp
from lines import *

class Meter:
    def __init__(s, sim, owed, m, H, slow):
        s.sim = sim; p = sim.p; s.owed = owed; s.m = m; s.q = {x: Fr(sim.T, n) for x, n in sim.need.items()}; s.Q = {x: int(m * q) for x, q in s.q.items()}; s.H = H; s.g = {(x, h): 0 for x in s.q for h in H}
        s.level = {x: 0 for x in s.q}; s.cut = {x: {h: 10**9 for h in H} if H else None for x in s.q}; s.dry = {x: (-10**9, 0) for x in s.q}; sim.watch = s.on; s.full = 0; s.k = len(p.makers); s.miss = 0; s.stuck = 0; s.slow = slow
    def on(s, sim, what, k, *a):
        if what == 'start' and k in sim.p.makers:
            c = sim.cells[k]
            if sim.warm:
                if c['made'] + sim.count > sim.C: s.full += 1
                for x, n in sim.need.items():
                    if c[x] < n: s.hungry.add(x)
        if what == 'oven': s.miss += not a[0]
    def stock(s, x): sim = s.sim; return s.q[x] * sum(sim.held(k, x) for k in range(len(sim.p.B))) - sum(sim.cells[k]['step'] for k in sim.p.makers)
    def tick(s, come, debt, t):
        sim = s.sim; s.hungry = set(); sim.begin()
        for i, (_, x) in enumerate(sim.p.feeds):
            q = s.Q[x]; s.level[x] += come[x]; n = sim.feed(i, min(6, int(s.level[x] // q))); s.level[x] = min(s.level[x] - n * q, 5 * q)
            
            for h in s.H: s.g[x, h] = max(s.g[x, h] + s.owed - n * q, 0)
        sim.run()
        for x in s.q:
            over = [h for h in s.H if s.g[x, h] > h * s.Q[x]]
            if not over and x not in s.hungry: continue
            v = float(s.stock(x))
            for h in over: s.cut[x][h] = min(s.cut[x][h], v); s.g[x, h] = h * s.Q[x]
            if x in s.hungry: s.dry[x] = max(s.dry[x], (v, t))
MODES = ['even', 'late', 'lump', 'pause', 'rich', 'burst', 'rich', 'burst']
def go(p, ticks, seed, H, make=None, kind=Lines):
    rng = random.Random(seed); sim = kind(p, rng.random() < .5, rng); k = len(p.makers); m = 6 * math.lcm(*sim.need.values()); top = k * m
    owed = rng.choice([top, top, top - 1, top // 2]); w = make(sim, owed, m) if make else Meter(sim, owed, m, H, 0); debt = {x: 0 for x in sim.need}; err = ''; pause = rng.choice([300, 900, 2500])
    for t in range(ticks):
        if t % 2000 == 0: mode = {x: rng.choice(MODES) for x in sim.need}
        come = {}
        for x in sim.need:
            q = w.Q[x]; md = mode[x]
            c = owed if md == 'even' else 2 * owed if md == 'rich' else q if debt[x] + owed >= q or (md == 'lump' and rng.random() < .02) or (md == 'pause' and t % 700 > 400) or (md == 'burst' and t % pause < 200) else 0
            debt[x] = max(0, debt[x] + owed - c); come[x] = c
        try: w.tick(come, debt, t)
        except AssertionError as e: err = 'tick %d: %s' % (t, e); break
    return w, err
def one(job):
    n, d, ticks, runs, H = job; p = Print(d); p.flow(); cut = {}; dry = {}; full = 0; errs = []
    for s in range(runs):
        w, e = go(p, ticks, s, H); full += w.full
        if e: errs.append((s, e))
        for x in w.q:
            dry[x] = max(dry.get(x, -10**9), w.dry[x][0])
            for h in H: cut[x, h] = min(cut.get((x, h), 10**9), w.cut[x][h])
    return '%-30s k=%d %s%s%s' % (n, len(p.makers), '; '.join('%s %s / %.0f' % (x, ' '.join('-' if cut[x, h] == 10**9 else '%.0f' % cut[x, h] for h in H), dry[x]) for x in w.q), '; stood still for its goods %d times' % full if full else '', '; ERROR %s' % errs[:2] if errs else '')
if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=8000); a.add_argument('-r', type=int, default=8); a.add_argument('-H', type=int, nargs='*', default=[1, 2, 3, 5]); a.add_argument('names', nargs='*'); a = a.parse_args()
    print('least stock at which the credit runs over / greatest at which a maker starves, for a credit of', a.H, 'items')
    J = [(n, d, a.n, a.r, a.H) for _, n, d in load(a.names) if study(d)['class_'][0] != 'n' and '3' not in study(d)['class_'][:1]]
    with mp.Pool(3) as pool: [print(r, flush=True) for r in pool.imap(one, J)]
