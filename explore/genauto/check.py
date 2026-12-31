"""Tests the invariants of explore/auto/DESIGN.md, written for any recipe, on runs of the prints of class (1).
usage: check.py [-n ticks] [-r runs] [name part...]    exits 1 if a print fails. The supply keeps the law's guarantee.
T: ticks of a craft, C: itemCapacity, a craft takes n of an item and makes c. An item is worth q = T / n steps.
With the game's floats a craft can take T + 1 ticks, or T - 1 for the T in classify.SHORT.
S = m (q W - D) + g for an item, and for an outlet Z = sum 5 g_s (T made_s + c steps_s) + T (phi + 5 i)."""
import random
from sim import *

class Shape:
    def __init__(s, p):
        s.p = p; s.r = r = recipe(p); s.T = int(r['craftTimeTicks']); s.C = r['itemCapacity']; s.k = k = len(p.makers); s.need = {i['item']: i['amount'] for i in r['inputItems']}
        s.goal = r['outputItems'][0]['item']; s.c = r['outputItems'][0]['amount']; s.heads = {}; s.cost = {}; T, C = s.T, s.C
        for h, x in p.feeds:
            q = Fr(T, s.need[x]); link = p.B[h].b not in SPEED; e = p.link(h) if link else h
            assert {y[0] for y, _ in p.go[(e, 0), x]} == set(p.makers), 'a maker is out of reach'
            if link: grow, tall, loss, line = 3, 3, -3 * k, 20; b = None
            else:
                b = belt(SPEED[p.B[h].b]); j, c, z = b['j'], b['c'], b['z']; grow, tall, line = max(c, 1 + j - z), j + 2 * c - z, 3
                loss = min(2 * q - k * max(0, j - z), 3 * q - k * (j + c - z)) - 3 * q
            assert k * tall <= 4 * q and k * grow <= q, 'too slow'
            full = q * C * k - T * k + loss; low = q * (C * (k - 1) + s.need[x] - 1); assert low < full, 'too little stock'
            s.heads[x] = dict(link=link, at=h, end=e, b=b, q=q, full=full + q * (line + 5), margin=full - low)
        who = {}
        for m in p.makers:
            for x, e in p.go[(m, 0), s.goal]: who.setdefault(x[0], {}).setdefault(m, set()).add(e)
        for b, w in who.items():
            q = belt(SPEED[p.B[b].b]); z = q['z'] if all('behind' in e for e in w.values()) else q['y']
            g = {m: -(-(max([q['c']] + [1 + (q['j'] if e == 'behind' else q['h']) - z for e in es]) + 1) // 5) for m, es in w.items()}
            assert sum(5 * n * s.c for n in g.values()) <= T - (T in SHORT), 'outlet too slow'; s.cost[b] = (z, g, q)

class Watch:
    def __init__(s, sh, sim, owed, m):
        s.sh, s.sim, s.owed, s.m = sh, sim, owed, m; s.due = {h['at']: [] for h in sh.heads.values() if not h['link']}; s.due.update({b: [] for b in sh.cost})
        s.g = {x: Fr(0) for x in sh.heads}; s.level = dict(s.g); s.wait = {b: 0 for b in sh.cost}; s.Z = dict(s.wait); s.min = {x: 10**9 for x in sh.heads}; s.most = 0; s.missed = 0; s.starved = 0; sim.watch = s.on
    def on(s, sim, what, k, *a):
        B = sim.p.B; sh = s.sh
        if what == 'start': s.cur = k; s.before = s.unit(k) if k in sh.p.makers else 0
        if what == 'got' and k in s.due:
            d, item = a; D = s.due[k]; q = belt(SPEED[B[k].b]); top = 1 + (q['h'] if d != B[k].rot else q['j'])
            D.append(max(top, D[-1] + q['c']) if D else top)
            if k in sh.cost:
                z, g, _ = sh.cost[k]; o = s.cur
                if s.calm[k]: s.wait[k] = g[o] - 1; s.calm[k] = False
                else: s.wait[k] += g[o]
                assert D[-1] <= z + s.phase + 5 * s.wait[k] + (0 if k in sim.done else 1), 'outlet deadline'
        if what == 'seen':
            if k in s.due:
                L = sim.cells[k]['load']; D = s.due[k]; q = belt(SPEED[B[k].b]); v = SPEED[B[k].b] - 32; D[:] = D[len(D) - len(L):]; jam = bool(L) and L[0][1] >= ONE
                if jam: D[:] = [0, q['j'], q['j'] + q['c']][:len(D)]
                else: D[:] = [max(0, e - 1) for e in D]
                for e, (_, p) in zip(D, L): assert p + e * v >= ONE, 'deadline'
                for x, h in sh.heads.items():
                    if h['at'] == k: s.jam[x] = jam
            for x, h in sh.heads.items():
                if h['link'] and h['end'] == k: s.jam[x] = sim.cells[k][x] >= 10
        if what == 'oven':
            s.work += a[0]; s.paid = max(s.paid, 0) + a[1]
            for b in sh.cost:
                if k in sh.cost[b][1]:
                    if s.calm[b] and s.unit(k) < s.before: s.calm[b] = False; s.wait[b] = 0
                    if s.calm[b]: assert sim.cells[k]['made'] == 0, 'an open outlet refused'
    def unit(s, o): c = s.sim.cells[o]; return s.sh.T * c['made'] + s.sh.c * c['step']
    def tau(s, x):
        h = s.sh.heads[x]
        if not h['link']: D = s.due[h['at']]; return max(0, (D[-1] if D else 0) - h['b']['z'])
        a, e = s.sim.cells[h['at']], s.sim.cells[h['end']]
        if a[x] < 10: return 0
        A = 1 if a['count'] >= 1 else 2
        return A if e[x] < 10 else 3 if A == 1 else 2
    def stock(s, x):
        h = s.sh.heads[x]; C = s.sim.cells; line = C[h['at']][x] + C[h['end']][x] if h['link'] else len(C[h['at']]['load'])
        return s.m * (h['q'] * (line + sum(C[o][x] for o in s.sh.p.makers)) - sum(C[o]['step'] for o in s.sh.p.makers))
    def tick(s, come, debt):
        sim, sh, m = s.sim, s.sh, s.m; old = {x: s.stock(x) + s.g[x] for x in sh.heads}
        fire = (sim.clock + 1) % 5 == 0; s.phase = 4 if fire else 3 - sim.clock % 5; s.calm = {}
        for b in s.wait:
            s.calm[b] = fire and s.wait[b] == 0
            if fire and s.wait[b]: s.wait[b] -= 1
        s.jam = {x: False for x in sh.heads}; s.work = s.paid = 0; sim.done = []; sim.begin(); warm = sim.warm
        for i, (_, x) in enumerate(sim.p.feeds):
            q = m * sh.heads[x]['q']; s.level[x] += come[x]; n = sim.feed(i, min(6, int(s.level[x] // q))); s.level[x] -= n * q
            if s.level[x] >= q: assert s.tau(x) >= 1, 'refused with room'
            s.level[x] = min(s.level[x], 5 * q); h = s.g[x] + s.owed - n * q
            assert h <= s.level[x] + debt[x] or s.level[x] >= 5 * q, 'credit'; s.g[x] = max(h, Fr(0))
        sim.run(); starved = False
        for x, h in sh.heads.items():
            H = 5 * m * h['q']
            if s.g[x] + s.owed * s.tau(x) > H:
                assert s.jam[x], 'no jam'; s.g[x] = H - s.owed * s.tau(x); assert s.g[x] >= 0 and s.stock(x) + s.g[x] >= m * h['full'], 'full'
            now = s.stock(x) + s.g[x]; assert old[x] + s.owed <= now + m * s.paid or now >= m * h['full'], 'line'
            starved |= now < m * h['full']; s.min[x] = min(s.min[x], float(now / m))
        assert s.work == sh.k or starved or not warm, 'a maker stood still with stock'
        for b, (z, g, q) in sh.cost.items():
            if s.calm[b]: s.wait[b] = 0
            Z = sum(5 * g[o] * s.unit(o) for o in g) + sh.T * (s.phase + 5 * s.wait[b]); top = sh.T * (sh.T + 4)
            assert Z <= top, ('outlet level', Z, top); s.Z[b] = Z
        s.most = max(s.most, max(sim.cells[o]['made'] for o in sh.p.makers)); s.missed += sh.k - s.work

def run(p, sh, ticks, seed):
    rng = random.Random(seed); m = rng.choice([1, 7, 30]) * math.lcm(*sh.need.values()); top = sh.k * m; owed = rng.choice([top, top, top - 1, max(1, top // 2)])
    sim = Sim(p, rng.random() < .5, rng); w = Watch(sh, sim, owed, m); debt = {x: 0 for x in sh.heads}
    for t in range(ticks):
        if t % 3000 == 0: mode = {x: rng.choice(['even', 'late', 'lump', 'pause', 'rich']) for x in sh.heads}
        come = {}
        for x in sh.heads:
            q = m * sh.heads[x]['q']; md = mode[x]
            c = owed if md == 'even' else 2 * owed if md == 'rich' else q if debt[x] + owed >= q or (md == 'lump' and rng.random() < .02) or (md == 'pause' and t % 700 > 400) else 0
            debt[x] = max(0, debt[x] + owed - c); come[x] = c
        try: w.tick(come, debt)
        except AssertionError as e: return w, 'tick %d: %s' % (t, e)
    return w, ''

def one(job):
    n, d, ticks, runs = job; p = Print(d); p.flow()
    try: sh = Shape(p)
    except AssertionError as e: return n, 'no certificate: %s' % e, False
    most = 0; bad = []; low = {}
    for s in range(runs):
        w, e = run(p, sh, ticks, s); most = max(most, w.most)
        for x in w.min: low[x] = min(low.get(x, 10**9), w.min[x])
        if e: bad.append((s, e))
    return n, '%s; most waiting %d of %d' % ('%d runs of %d ticks' % (runs, ticks) if not bad else '%d of %d runs fail, seed %d %s' % (len(bad), runs, *bad[0]), most, sh.C), bool(bad)

if __name__ == '__main__':
    import multiprocessing as mp, argparse
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=6000); a.add_argument('-r', type=int, default=12); a.add_argument('names', nargs='*'); a = a.parse_args()
    jobs = [(n, d, a.n, a.r) for _, n, d in load(a.names) if study(d)['class_'].split(' ')[0] in ('1', '1*') and ('+out' not in study(d)['class_'])]
    with mp.Pool(3) as pool:
        r = [print('%-34s %s' % (n, t), flush=True) or b for n, t, b in pool.imap(one, jobs)]
    sys.exit(any(r))
