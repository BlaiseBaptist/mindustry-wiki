"""A supply that drives a print of class 2 towards a jam. Beam search: from each kept state several random ways to supply the next stretch of
ticks; those with the most goods waiting (in makers and shared blocks) stay. Then the supply is steady or plentiful, for `after` ticks: does it
work at full rate again? usage: hunt.py [-s first seed] [-r seeds] [-w width] [-t tries] [-l stretches] [-a after] [--law] [name or file.json...]
--law: the supply never falls behind its rate by more than an item (GenUp's guarantee); else it may stop for as long as it likes."""
import copy, pickle, argparse, json
from share import *
class Free(Lines): pass
def fresh(d, seed):
    p = Print(d); p.flow(); rng = random.Random(seed); sim = Free(p, seed % 2 == 0, rng if seed % 4 > 1 else None); return p, sim, rng
def save(sim): return pickle.dumps((sim.cells, sim.todo, sim.time, sim.clock, sim.warm, sim.sold))
def back_to(sim, b): sim.cells, sim.todo, sim.time, sim.clock, sim.warm, sim.sold = pickle.loads(b)
def plan(rng, F, L):
    """for each feed: blocks of ticks in which it gives nothing, one item, or all it can"""
    out = []
    for i in range(F):
        s = []; r = rng.random()
        if rng.random() < .45: n = rng.randrange(L) if rng.random() < .5 else 0; out.append([0] * n + [9] * (L - n)); continue
        while len(s) < L: s += [0 if r < .25 else 9 if r < .55 else rng.choice([0, 1, 9])] * rng.randrange(1, 40)
        out.append(s[:L])
    return out
def stretch(sim, pl, L, law, debt, per):
    ks = sim.p.makers; idle = 0; debt = list(debt)
    for t in range(L):
        sim.begin()
        for i in range(len(pl)):
            want = pl[i][t]
            if law: debt[i] += per[i]; want = max(want, int(debt[i]))
            sim.feed(i, min(want, 6)) if want else 0
            if law: debt[i] = max(debt[i] - want, Fr(0))
        sim.run()
        for k in ks: idle += sim.cells[k]['made'] + sim.count > sim.C
    return idle, debt
def score(sim, idle):
    g = [sim.cells[k]['made'] for k in sim.p.makers]; return max(g) * 2 + sum(g) + min(idle, 1000) / 20 + sum(sim.held(k, sim.goal) for k, b in enumerate(sim.p.B) if b.b in SHARED) / 4
def heal(sim, F, per, after, rich):
    lev = [Fr(0)] * F; w = []; sold = sim.sold
    for t in range(after):
        sim.begin()
        for i in range(F):
            if rich: sim.feed(i, 6)
            else: lev[i] += per[i]; n = sim.feed(i, int(lev[i])); lev[i] = min(lev[i] - n, Fr(5))
        sim.run()
        if t == after // 2: sold = sim.sold
    return Fr(sim.sold - sold) / (after - after // 2 - 1) * sim.T / sim.count
def work(job):
    n, d, seed, W, R, L, A, law = job; p, sim, rng = fresh(d, seed); F = len(p.feeds); per = [Fr(len(p.makers) * sim.need[x], sim.T) for _, x in p.feeds]; beam = [(0, save(sim), [Fr(0)] * F, [])]; top = (0, None); H = 120
    for s in range(L):
        new = []
        for _, b, debt, hist in beam:
            for r in range(R):
                pl = plan(rng, F, H); back_to(sim, b); idle, e = stretch(sim, pl, H, law, debt, per); new.append((score(sim, idle) + rng.random() / 10, save(sim), e, hist + [pl]))
        new.sort(key=lambda x: -x[0]); beam = new[:W]
        if beam[0][0] > top[0]: top = beam[0]
    out = []
    for b in [top] + beam[:2]:
        for rich in (True, False): back_to(sim, b[1]); g = [sim.cells[k]['made'] for k in p.makers]; out.append((float(heal(sim, F, per, A, rich)), 'rich' if rich else 'even', g, [sim.cells[k]['made'] for k in p.makers]))
    return n, seed, sim.nom, round(top[0], 1), len(p.makers), sorted(out), top[3] if min(out)[0] < len(p.makers) - .2 else None
if __name__ == '__main__':
    a = argparse.ArgumentParser(); [a.add_argument('-' + k, type=int, default=v) for k, v in dict(s=0, r=4, w=6, t=8, l=40, a=6000, j=3).items()]; a.add_argument('--law', action='store_true'); a.add_argument('--out'); a.add_argument('names', nargs='*'); a = a.parse_args()
    D = [(f, json.load(open(f))) for f in a.names if f.endswith('.json')]; N = [f for f in a.names if not f.endswith('.json')] or ([] if D else ['graphite/k4-5x4', 'graphite/k6-5x6', 'surge/k2-6x4-cheap', 'plast/k3-5x4'])
    D += [(n, d) for _, n, d in load(N)] if N else []
    with mp.Pool(a.j) as pool:
        for r in pool.imap_unordered(work, [(n, d, a.s + i, a.w, a.t, a.l, a.a, a.law) for i in range(a.r) for n, d in D]):
            print(r[0], 'seed', r[1], 'nominal' if r[2] else 'float', 'score', r[3], 'of', r[4], 'makers at work after:', *['%.2f %s %s>%s' % x for x in r[5]], 'NEVER BACK' if r[6] else '', flush=True)
            if r[6] and a.out: json.dump(r[6], open('%s-%s-%d.json' % (a.out, r[0].replace('/', '-'), r[1]), 'w'))
