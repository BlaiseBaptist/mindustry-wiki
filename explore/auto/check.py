"""Tests the invariants of explore/auto/DESIGN.md on runs of prints.
usage: check.py [ticks] [runs] [place of one print, 0 to 4]   exits 1 at the first one that fails."""
import random, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sim import *
HERE = os.path.dirname(os.path.abspath(__file__)); MODEL = os.path.join(HERE, '..', '..', 'model')
NEED = dict(Coal=1, Sand=2); T = 40; CAP = 10
# belts: v: a safe step, c: steps per gap, j: 1 + j steps from the start to the end, h: 1 + h from the middle,
# z: an item with z steps to go or fewer leaves room behind, y: room at the side
def belt(speed):
    v = speed - 32; up = lambda a, b: -(-a // b)
    return dict(c=up(GAP + 96, v), j=up(ONE, v) - 1, h=up(ONE - MID, v) - 1, z=(ONE - GAP) // v, y=(ONE - SIDE - 1) // v)
FAST, SLOW = belt(43003360), belt(18790482)

class Shape:
    """The certificate: which block does what, from the plant alone."""
    def __init__(s, plant):
        s.p = plant; P = plant.parts
        s.ovens = [p.k for p in P if p.b == 'Smelter']; s.k = len(s.ovens)
        s.heads = {}
        for k, d, b, item in plant.feeds:
            q = P[k]
            if q.b in SPEED: s.heads[item] = ('belt', k, belt(q.speed)); doors = s.outs(q.front, q.rot, (True, False), item)
            else:
                assert q.b == 'Phase' and q.to; e = P[q.to[0]]; assert e.to is None
                s.heads[item] = ('link', k, e.k)
                doors = [x for j, d2 in e.near if e.open[d2] for x in s.outs(j, d2, (False, False), item)]
            assert all(P[j].b == 'Smelter' for j, _ in doors), 'supply may leave the smelters'
            assert {j for j, _ in doors} == set(s.ovens), 'a smelter is out of reach'
        s.exits = {o: [x for j, d in P[o].near for x in s.outs(j, d, (False, False), 'Silicon')] for o in s.ovens}
        s.drains = {}
        for o in s.ovens:
            assert s.exits[o], 'a smelter without an outlet'
            for b, side in s.exits[o]:
                assert P[b].b in SPEED and P[P[b].front].b == 'Void'
                s.drains.setdefault(b, {}).setdefault(o, set()).add(side)
        s.cost = {}
        for b, who in s.drains.items():
            q = belt(P[b].speed); z = q['z'] if all(False in w for w in who.values()) else q['y']
            need = {o: max([q['c']] + [1 + (q['h'] if side else q['j']) - z for side in w]) for o, w in who.items()}
            g = {o: -(-(n + 1) // 5) for o, n in need.items()}
            assert sum(g.values()) <= 8, 'outlet %s too slow %s' % (b, g)
            s.cost[b] = (z, g, q)
        for x, h in s.heads.items():
            q = T // NEED[x]; k = s.k
            if h[0] == 'belt':
                b = h[2]; j, c, z = b['j'], b['c'], b['z']; grow = max(c, 1 + j - z); tall = j + 2 * c - z
                assert k * tall <= 4 * q
                loss = min(2 * q - k * max(0, j - z), 3 * q - k * (j + c - z)) - 3 * q; line = 3
            else: grow = 3; assert k * 3 <= 4 * q; loss = -3 * k; line = 20
            assert k * grow <= q, 'the entry is too slow'
            s_full = q * CAP * k - T * k + loss; s_starved = q * (CAP * (k - 1) + NEED[x] - 1)
            assert s_starved < s_full, 'too little stock for %s: %s' % (x, s_full - s_starved)
            s.heads[x] += (s_full + q * (line + 5), s_full - s_starved)
    def outs(s, k, d, f, item, third=False, fuel=3):
        if k is None or not fuel: return []
        p = s.p.parts[k]; r = []
        if p.b in KIND:
            if third: return []
            kind = KIND[p.b]
            ds = (d, right(d), left(d)) if kind in ('over', 'under') else (d,) if (p.item == item) == (kind == 'sort') else (right(d), left(d))
            for e in ds: r += s.outs(p.four.get(e), e, (False, True), item, f[1], fuel - 1)
            return r
        if p.b in SPEED:
            if d == back(p.rot): return []
            side = d != p.rot
            if p.b == 'Armored' and side and not f[0]: return []
            return [(k, side)]
        if p.b == 'Smelter': return [] if item == 'Silicon' else [(k, None)]
        if p.b == 'Phase' and p.to is None: return []
        return [] if p.b == 'Node' else [(k, None)]

class Watch:
    """Rates in work steps: owed / m a tick, at most k."""
    def __init__(s, shape, sim, owed, m, feed):
        s.sh, s.sim, s.owed, s.m, s.feed = shape, sim, owed, m, feed
        s.due = {h[1]: [] for h in shape.heads.values() if h[0] == 'belt'}; s.due.update({b: [] for b in shape.cost})
        s.g = {x: 0 for x in shape.heads}; s.wait = {b: 0 for b in shape.cost}; s.Z = {b: 0 for b in shape.cost}
        s.min = {x: 10**9 for x in shape.heads}; s.most = 0; s.missed = 0; s.fed = {}
        sim.watch = s.on; s.level = {x: 0 for x in shape.heads}
    # ghosts
    def on(s, sim, what, k, *a):
        P = sim.m.parts
        if what == 'got' and k in s.due:
            d, item = a; D = s.due[k]; q = belt(P[k].speed)
            top = 1 + (q['h'] if d != P[k].rot else q['j'])
            D.append(max(top, D[-1] + q['c']) if D else top); assert len(D) == len(sim.cells[k]['load'])
            if k in s.sh.cost:
                z, g, _ = s.sh.cost[k]; o = s.cur
                if s.calm[k]: s.wait[k] = g[o] - 1; s.calm[k] = False
                else: s.wait[k] += g[o]
                n = 0 if k in sim.done else 1
                assert D[-1] <= z + s.phase + 5 * s.wait[k] + n, ('outlet', D, z, s.phase, s.wait[k], n)
        if what == 'seen':
            if k in s.due:
                L = sim.cells[k]['load']; D = s.due[k]; q = belt(P[k].speed); v = P[k].speed - 32
                n0 = len(D); D[:] = D[len(D) - len(L):]
                jam = L and L[0][1] >= ONE
                if jam: D[:] = [0, q['j'], q['j'] + q['c']][:len(D)]
                elif D: D[:] = [max(0, e - 1) for e in D]
                for e, (it, p) in zip(D, L): assert p + e * v >= ONE, ('deadline', k, D, L)
                for x, h in s.sh.heads.items():
                    if h[1] == k: s.jam[x] = jam
            for x, h in s.sh.heads.items():
                if h[0] == 'link' and h[2] == k: s.jam[x] = sim.cells[k][x] >= 10
        if what == 'oven':
            s.work += a[0]
            for b in s.sh.cost:
                if k in s.sh.cost[b][1]:
                    if s.calm[b] and s.sent_by(k): s.calm[b] = False; s.wait[b] = 0
                    if s.calm[b]: assert sim.cells[k]['made'] == 0, 'an open outlet refused'
        s.cur = s.next(sim)
        if s.cur in s.sh.ovens: s.before = s.unit(s.cur)
    def next(s, sim): return sim.todo[0] if sim.todo else None
    def unit(s, o): c = s.sim.cells[o]; return 40 * c['made'] + c['step']
    def sent_by(s, o): return s.unit(o) < s.before
    def tau(s, x):
        h = s.sh.heads[x]
        if h[0] == 'belt': D = s.due[h[1]]; return max(0, (D[-1] if D else 0) - h[2]['z'])
        a, e = s.sim.cells[h[1]], s.sim.cells[h[2]]
        if a[x] < 10: return 0
        A = 1 if a['count'] >= 1 else 2
        return A if e[x] < 10 else (3 if A == 1 else 2)
    def stock(s, x):
        h = s.sh.heads[x]; C = s.sim.cells; q = T // NEED[x]
        line = len(C[h[1]]['load']) if h[0] == 'belt' else C[h[1]][x] + C[h[2]][x]
        return s.m * (q * (line + sum(C[o][x] for o in s.sh.ovens)) - sum(C[o]['step'] for o in s.sh.ovens))
    def tick(s, come, debt):
        """come[x]: items that arrive, a number of m * q units"""
        sim, sh, m = s.sim, s.sh, s.m; k = sh.k
        old = {x: s.stock(x) + s.g[x] for x in sh.heads}
        fire = (sim.clock + 1) % 5 == 0; s.phase = 4 if fire else 3 - sim.clock % 5; s.calm = {}
        for b in s.wait:
            s.calm[b] = fire and s.wait[b] == 0
            if fire and s.wait[b]: s.wait[b] -= 1
        s.jam = {x: False for x in sh.heads}; s.work = 0
        sim.done = []; s.cur = s.next(sim); s.before = s.unit(s.cur) if s.cur in sh.ovens else 0
        sim.begin(); held = {}
        for i, (kk, d, b, x) in enumerate(sim.m.feeds):
            q = m * T // NEED[x]
            s.level[x] += come[x]; n = sim.feed(i, min(6, s.level[x] // q)); s.level[x] -= n * q
            shut = s.level[x] >= q
            if shut: assert s.tau(x) >= 1, 'refused with room'
            s.level[x] = min(s.level[x], 5 * q)
            h = s.g[x] + s.owed - n * q
            if h > 5 * q: assert shut and 0, 'overflow'
            assert h <= s.level[x] + debt[x] or s.level[x] >= 5 * q, ('credit', h, s.level[x], debt[x]); s.g[x] = max(h, 0)
            held[x] = s.tau(x)
        s.cur = s.next(sim); s.before = s.unit(s.cur) if s.cur in sh.ovens else 0
        sim.run()
        starved = {}
        for x, h in sh.heads.items():
            q = m * T // NEED[x]; H = 5 * q
            if s.g[x] + s.owed * s.tau(x) > H:
                assert s.jam[x], ('no jam', x, s.g[x], s.tau(x), held[x]); s.g[x] = H - s.owed * s.tau(x); assert s.g[x] >= 0
                now = s.stock(x) + s.g[x]; assert now >= m * h[3], ('full', x, now / m, h[3])
            now = s.stock(x) + s.g[x]
            assert old[x] + s.owed <= now + m * s.work or now >= m * h[3], ('line', x)
            starved[x] = now < m * h[3]; s.min[x] = min(s.min[x], now / m)
        assert s.work == k or any(starved.values()), 'a smelter stood still with stock'
        for b, (z, g, q) in sh.cost.items():
            if s.calm[b]: s.wait[b] = 0
            Z = sum(5 * g[o] * s.unit(o) for o in g) + 40 * (s.phase + 5 * s.wait[b])
            assert Z <= max(s.Z[b], 1720), ('outlet potential', b, Z, s.Z[b]); assert Z <= 1720; s.Z[b] = Z
        s.most = max(s.most, max(sim.cells[o]['made'] for o in sh.ovens)); s.missed += k - s.work

def run(design, ticks, rng, owed, m, timing):
    plant = Plant(design, rng); shape = Shape(plant); sim = Sim(plant, timing); w = Watch(shape, sim, owed, m, None)
    mode = {x: rng.choice(['even', 'late', 'lump', 'pause', 'rich']) for x in shape.heads}; debt = {x: 0 for x in shape.heads}
    for t in range(ticks):
        if t % 3000 == 0: mode = {x: rng.choice(['even', 'late', 'lump', 'pause', 'rich']) for x in shape.heads}
        come = {}
        for x in shape.heads:
            q = m * T // NEED[x]; md = mode[x]
            if md == 'even': c = owed
            elif md == 'rich': c = owed * 2
            else: c = q if debt[x] + owed >= q or (md == 'lump' and rng.random() < .02) or (md == 'pause' and t % 700 > 400) else 0
            # the inlet owes: at most one item behind, unless five wait
            debt[x] = max(0, debt[x] + owed - c); assert debt[x] < q
            come[x] = c
        w.tick(come, debt)
    return w

if __name__ == '__main__':
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 4000; runs = int(sys.argv[2]) if len(sys.argv) > 2 else 10
    P = prints(open(os.path.join(MODEL, 'Table.bend')).read())
    good = prints(open(os.path.join(MODEL, 'ThreeGood.bend')).read())
    names = [('4x2', P['one']), ('2x6', P['two']), ('6x3 cost 185', P['three']), ('6x3 cost 192', good['three']), ('6x4 cost 277', P['four'])]
    if len(sys.argv) > 3: names = [names[int(sys.argv[3])]]
    else: print('belts', FAST, SLOW)
    for name, d in names:
        sh = Shape(Plant(d)); print(name, 'smelters', sh.k, {x: (h[0], 'full', h[-2], 'margin', h[-1]) for x, h in sh.heads.items()}, 'outlets', {b: (z, g) for b, (z, g, _) in sh.cost.items()})
        for r in range(runs):
            rng = random.Random(r); m = rng.choice([1, 7, 30]); top = sh.k * m; owed = rng.choice([top, top, max(1, top - 1), max(1, top // 2)])
            w = run(d, n, rng, owed, m, rng.choice(['nominal', 'float']))
            if r < 3: print('  run', r, 'owed', owed, '/', m, 'lowest', w.min, 'most waiting', w.most, 'missed', w.missed)
