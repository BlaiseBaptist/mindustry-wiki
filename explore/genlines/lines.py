"""explore/genauto/sim.py with routers, junctions, bridges and any number of phase conveyors, for prints whose items pass
several blocks. Junctions and bridges count from the ideal clock, as model/GenBlocks.bend does."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'genauto'))
from sim import *
import sim as S0
HUBS = ('router', 'distributor')

class Lines(Sim):
    def __init__(s, p, nominal=True, rng=None):
        r = recipe(p); s.made_of = r.get('outputItems') or []
        if not s.made_of: r = dict(r, outputItems=[dict(item=None, amount=1)])
        old = S0.recipe; S0.recipe = lambda _: r
        try: super().__init__(p, nominal, rng)
        finally: S0.recipe = old
        s.time = 0; s.kinds = sorted(set(s.need) | ({s.goal} if s.goal else set()), key=s.item_no)
        for k, t in enumerate(p.B):
            if t.b in LINKS: s.cells[k] = dict(take=0, turn=0, count=0, had=False, buf=[], **{i: 0 for i in s.kinds}); s.cells[k]['open'] = [True] * 4
            elif t.b in HUBS: s.cells[k] = dict(item=None, age=0, turns={i: 0 for i in s.kinds})
            elif t.b == 'junction': s.cells[k] = dict(lanes=[[], [], [], []])
        for k, t in enumerate(p.B):
            if t.b in LINKS and t.to: s.cells[p.link(k)]['open'][back(p.way(k))] = False
        if rng: s.turn0(rng)
    def turn0(s, rng):
        for k, t in enumerate(s.p.B):
            n = len(s.near[k]) or 1
            if t.b in HUBS: s.cells[k]['turns'] = {i: rng.randrange(n) for i in s.kinds}
            elif t.b in CRAFT: s.cells[k]['turn'] = rng.randrange(n)
            elif t.b in LINKS: s.cells[k]['turn'] = rng.randrange(n)
    def held(s, k, item):
        """how many of item the block k holds"""
        t, c = s.p.B[k], s.cells[k]
        if t.b in SPEED: return sum(i == item for i, _ in c['load'])
        if t.b in LINKS: return c[item] + sum(i == item for i, _ in c['buf'])
        if t.b in HUBS: return int(c['item'] == item)
        if t.b == 'junction': return sum(i == item for l in c['lanes'] for i, _ in l)
        return c[item] if t.b in CRAFT and item in s.need else 0
    def ok(s, k, d, inst, third, bel, link, item):
        if k is None: return False
        t, c = s.p.B[k], s.cells[k]
        if t.b in HUBS: return c['item'] is None
        if t.b == 'junction': return len(c['lanes'][d]) < 6 and s.four[k].get(d) is not None
        if t.b in LINKS: return sum(c[i] for i in s.kinds) < 10 and (link or bool(t.to) and d != back(s.p.way(k)))
        return super().ok(k, d, inst, third, bel, link, item)
    def hand(s, k, d, inst, item):
        t, c = s.p.B[k], s.cells[k]
        if t.b in HUBS:
            g = s.four[k].get(back(d)) if inst else None; c['item'] = item; c['age'] = 0; c['shut'] = g if g is not None and GATES[s.p.B[g].b] == 'over' else None
        elif t.b == 'junction': c['lanes'][d].append((item, s.time))
        elif t.b == 'sink': assert item == s.goal, 'fault: %s got out' % item; s.sold += 1
        else: return super().hand(k, d, inst, item)
        s.watch(s, 'got', k, d, item)
    def scan(s, k, turn, items, shut=None):
        if items == [None]: return turn, None
        return super().scan(k, turn, items, shut)
    def begin(s): s.clock = (s.clock + 1) % 20; s.time += 1
    def took(s, c):
        n = len(s.kinds)
        for i in [(c['take'] + j) % n for j in range(n)]:
            if c[s.kinds[i]]: c['take'] = (i + 1) % n; c[s.kinds[i]] -= 1; return s.kinds[i]
    def visit(s, i):
        if i >= len(s.p.B): return super().visit(i)
        t, c = s.p.B[i], s.cells[i]
        if t.b not in HUBS and t.b not in LINKS and t.b != 'junction': return super().visit(i)
        s.watch(s, 'start', i)
        if t.b in HUBS and c['item'] is not None:
            c['age'] = min(8, c['age'] + 1); it = c['item']; near = s.near[i]; n = len(near)
            for a in [(c['turns'][it] + b) % n for b in range(n)]:
                j, d = near[a]
                if j == c['shut']: continue
                if s.ok(j, d, False, False, False, False, it):
                    if c['age'] >= 8 or not (s.p.B[j].b in HUBS or s.p.B[j].b in GATES): c['turns'][it] = a + 1; s.hand(j, d, False, it); c['item'] = None
                    break
        elif t.b == 'junction':
            for d in range(4):
                l = c['lanes'][d]
                if l and s.time - l[0][1] >= 26 and s.give(s.four[i].get(d), d, False, False, l[0][0]): l.pop(0)
        elif t.b in LINKS and not t.to:
            near = s.near[i]; n = len(near); its = [x for x in s.kinds if c[x]]
            def go():
                for a in list(range(c['turn'], n)) + list(range(min(c['turn'], n))):
                    j, d = near[a]
                    if not c['open'][d]: continue
                    for x in its:
                        if s.ok(j, d, False, False, False, False, x): s.hand(j, d, False, x); c['turn'] = a + 1; c[x] -= 1; return
            go(); c['had'] = False
        elif t.b == 'bridge-conveyor':
            if len(c['buf']) < 14:
                x = s.took(c)
                if x: c['buf'].append((x, s.time))
            if s.time % 4 == 0 and c['buf'] and s.time - c['buf'][0][1] >= 74 and s.give(s.p.link(i), s.p.way(i), False, True, c['buf'][0][0]): c['buf'].pop(0)
        elif t.b == 'phase-conveyor':
            n = c['count'] + (s.warm and c['had']); c['had'] = True
            if n >= 2:
                n -= 2; x = s.took(c)
                if x and not s.give(s.p.link(i), s.p.way(i), False, True, x): c[x] += 1
            c['count'] = n
        s.watch(s, 'seen', i); return False
