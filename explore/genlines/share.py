"""Prints whose goal and raw items share blocks (class 2): how full do these blocks get of the goal, how long does an item wait there, and how
near is a jam? Runs with hostile supply. usage: share.py [-n ticks] [-r runs] [-s first seed] [-j jobs] [name or file.json...]"""
import random, argparse, json, multiprocessing as mp
from lines import *
from margin import MODES
SHARED = HUBS + ('junction',) + tuple(LINKS)
class Share:
    """goal: most goal items in the shared blocks at once; wait: the longest that one item stood in a shared block, by kind; made: most goods in a
    maker; still: the longest that a maker stood still for its goods; short: ... for lack of an item though the supply had brought all it asked for"""
    def __init__(s, sim):
        s.sim = sim; p = sim.p; sim.watch = s.on; s.t = 0; s.both = {}; s.goal = 0; s.wait = {}; s.since = {}; s.made = 0; s.still = 0; s.run = {k: 0 for k in p.makers}; s.work = 0; s.last = 0; s.dead = 0; s.items = sorted(sim.need) + [sim.goal]
        s.blocks = [k for k, b in enumerate(p.B) if b.b in SHARED]; s.w = {k: 0 for k in p.makers}
    def on(s, sim, what, k, *a):
        if what == 'oven':
            c = sim.cells[k]; s.work += a[0]; s.w[k] += a[0]
            if a[0]: s.last = s.t
            s.run[k] = s.run[k] + 1 if not a[0] and c['made'] + sim.count > sim.C else 0
            if s.run[k] > s.still: s.still = s.run[k]
            if c['made'] > s.made: s.made = c['made']
        if what == 'got' and sim.p.B[k].b in SHARED: s.both.setdefault(k, set()).add(a[1])
        if what == 'seen' and k in s.blocks: s.look(k)
    def look(s, k):
        c = s.sim.cells[k]; b = s.sim.p.B[k].b
        if b in HUBS: now = [c['item']] if c['item'] else []; key = [(k, 0)]
        elif b == 'junction': now = [l[0][0] if l else None for l in c['lanes']]; key = [(k, d) for d in range(4)]
        else: return
        for q, i in zip(key, now + [None] * len(key)):
            ident = (i, None) if i else None
            if b == 'junction' and i: ident = (i, c['lanes'][q[1]][0][1])
            if b in HUBS and i and c['age'] <= 1: ident = (i, s.t if c['age'] == 1 else None)
            old = s.since.get(q)
            if not ident: s.since[q] = None
            elif not old or (b == 'junction' and old[0] != ident) or (b in HUBS and c['age'] == 1): s.since[q] = (ident, s.t)
            else: w = s.t - old[1]; key2 = (k, i); s.wait[key2] = max(s.wait.get(key2, 0), w)
    def tick(s):
        s.t += 1; sh = [k for k in s.blocks if s.sim.goal in s.both.get(k, ()) and len(s.both[k]) > 1]
        s.goal = max(s.goal, sum(s.sim.held(k, s.sim.goal) for k in sh)); s.dead = max(s.dead, s.t - s.last)
def supply(sim, seed, ticks, steady=None):
    rng = random.Random(seed); k = len(sim.p.makers); lev = [Fr(0)] * len(sim.p.feeds); per = [Fr(k * sim.need[x], sim.T) for _, x in sim.p.feeds]; debt = [Fr(0)] * len(lev); pause = rng.choice([300, 900, 2500]); mode = []
    for t in range(ticks):
        if t % 2000 == 0: mode = [steady or rng.choice(MODES) for _ in lev]
        for i, md in enumerate(mode):
            c = per[i] if md == 'even' else 2 * per[i] if md == 'rich' else 1 if debt[i] + per[i] >= 1 or (md == 'lump' and rng.random() < .02) or (md == 'pause' and t % 700 > 400) or (md == 'burst' and t % pause < 200) else 0
            debt[i] = max(Fr(0), debt[i] + per[i] - c); lev[i] += c
        yield lev
def go(p, ticks, seed, kind=Lines, steady=None, nominal=None):
    rng = random.Random(seed); sim = kind(p, rng.random() < .5 if nominal is None else nominal, rng); s = Share(sim)
    for lev in supply(sim, seed, ticks, steady):
        sim.begin()
        for i in range(len(lev)): n = sim.feed(i, min(6, int(lev[i]))); lev[i] = min(lev[i] - n, Fr(5))
        sim.run(); s.tick()
    return s
def one(job):
    n, d, ticks, seed, steady = job; p = Print(d); p.flow(); s = go(p, ticks, seed, steady=steady); return n, seed, steady, s.goal, s.wait, s.made, s.still, s.dead, Fr(s.work, ticks), {k: sorted(v) for k, v in s.both.items()}, s.w, s.sim.nom
if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=6000); a.add_argument('-r', type=int, default=8); a.add_argument('-s', type=int, default=0); a.add_argument('-j', type=int, default=3); a.add_argument('--steady'); a.add_argument('names', nargs='*'); a = a.parse_args()
    D = [(f, json.load(open(f))) for f in a.names if f.endswith('.json')]; N = [f for f in a.names if not f.endswith('.json')] or ([] if D else ['graphite/k4-5x4', 'graphite/k6-5x6', 'surge/k2-6x4-cheap', 'plast/k3-5x4'])
    D += [(n, d) for _, n, d in load(N)] if N else []; J = [(n, d, a.n, a.s + i, a.steady) for n, d in D for i in range(a.r)]; R = {}
    with mp.Pool(a.j) as pool:
        for r in pool.imap_unordered(one, J): R.setdefault(r[0], []).append(r)
    for n, d in D:
        p = Print(d); wait = {}; r = R[n]
        for x in r:
            for k, w in x[4].items(): wait[k] = max(wait.get(k, (0, 0)), (w, x[1]))
        top = lambda i: '%s (seed %d)' % max((x[i], x[1]) for x in r); low = min((x[8], x[1]) for x in r)
        print('%s: goal in shared blocks %s, goods in a maker %s, stood still for goods %s ticks, no maker worked for %s ticks; least work %.3f of %d (seed %d)' % (n, top(3), top(5), top(6), top(7), low[0], len(p.makers), low[1]))
        print('   longest wait: ' + ', '.join('%s %s %s %d (seed %d)' % (p.B[k].b, (p.B[k].x, p.B[k].y), i, w, sd) for (k, i), (w, sd) in sorted(wait.items(), key=str)))
