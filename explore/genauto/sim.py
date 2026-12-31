"""model/GenBlocks.bend for the prints of class (1): belts, makers of any recipe, gates, a linked phase conveyor, sinks.
The blocks and their places come from classify.Print. Same order of steps and the same 32-bit sums as explore/auto/sim.py."""
from classify import *
def rounded(s):
    if s < 1 << 24: return s
    half = 1
    while s >= half * (1 << 25): half *= 2
    if s < 1 << 25: half = 1
    bit = 2 * half; t = half - 1 if (s & bit) == 0 else half
    return (s + t) & ~(bit - 1) & 0xffffffff
def above(a, b): return rounded(a - b) if b < a else 0
def lead(p, s): return min(rounded(p + s), ONE)
def follow(q, a, s): return min(rounded(q + min(above(above(a, GAP), q), s)), ONE)
import re
MAKERS = {int(t): (int(g), int(w)) for f in ('GenRecipes', 'GenWetRecipes') for t, g, w in re.findall(r'G\.Maker\{\d+n, \d+n, \d+n, \w+\{\}, (\d+)n, (\d+), (\d+)', open(os.path.join(ROOT, 'model/%s.bend' % f)).read())}
def gain(T):
    """1f / craftTime and 1f, as in model/GenRecipes.bend"""
    return MAKERS[T]

class Sim:
    def __init__(s, p, nominal=True, rng=None):
        s.p = p; s.nom = nominal; s.r = recipe(p); s.T = int(s.r['craftTimeTicks']); s.C = s.r['itemCapacity']; s.need = {i['item']: i['amount'] for i in s.r['inputItems']}
        s.goal = s.r['outputItems'][0]['item']; s.count = s.r['outputItems'][0]['amount']
        s.gain, s.full = (1, s.T) if nominal else gain(s.T)
        s.near = [list(n) for n in p.near]
        if rng: [rng.shuffle(n) for n in s.near]
        s.four = [{d: j for j, d in n} for n in s.near]; s.cells = []; s.order = []
        for k, t in enumerate(p.B):
            if t.b in SPEED: c = dict(load=[], low=ONE, nap=0)
            elif t.b in CRAFT: c = dict(made=0, prog=0, turn=0, step=0, **{i: 0 for i in s.need})
            elif t.b in LINKS: c = dict(take=0, turn=0, count=0, had=False, **{i: 0 for i in s.need})
            elif t.b in GATES: c = dict(flip=[bool(t.rot & 1), bool(t.rot & 2), False, False])
            else: c = {}
            s.cells.append(c)
        # as GenBlocks.site: the print, belts before inlets, belts after outlets, supply belts (numbers from len(B)), sinks
        ups = [k for k, t in enumerate(p.B) if t.b not in GATES and t.b not in NODES]; fed = {k for k, _ in p.feeds}; group = lambda k: 0 if p.B[k].own or k in fed or p.B[k].b in LINKS else 3 if p.B[k].b == 'sink' else 1
        back_ = range(len(p.B), len(p.B) + len(p.feeds)); s.cells += [dict(nap=0) for _ in back_]
        s.order = [k for k in ups if group(k) == 0] + [k for k in ups if group(k) == 1] + list(back_) + [k for k in ups if group(k) == 3]
        s.ends = {p.link(k): p.way(k) for k, t in enumerate(p.B) if t.b in LINKS and t.to}
        s.items = sorted(s.need, key=lambda i: s.item_no(i)); s.todo = list(s.order); s.done = []; s.clock = 0; s.warm = False; s.sold = 0; s.watch = lambda *a: None
        if rng:
            own = [k for k in s.order if k < len(p.B) and p.B[k].own]; rng.shuffle(own); s.todo = own + [k for k in s.order if k not in own]
    @staticmethod
    def item_no(i): return ['copper', 'lead', 'metaglass', 'graphite', 'sand', 'coal', 'titanium', 'thorium', 'scrap', 'silicon', 'plastanium', 'phase-fabric', 'surge-alloy', 'spore-pod', 'blast-compound', 'pyratite'].index(i)
    def ok(s, k, d, inst, third, bel, link, item):
        if k is None: return False
        t, c = s.p.B[k], s.cells[k]
        if t.b in SPEED:
            if d == back(t.rot): return False
            side = d != t.rot
            return (c['low'] > SIDE if side else c['low'] >= GAP) and (t.b != 'armored-conveyor' or bel or not side) and len(c['load']) < 3
        if t.b in CRAFT: return item in s.need and c[item] < s.C
        if t.b in LINKS: return sum(c[i] for i in s.need) < 10 and link
        if t.b in GATES: return not third and s.pick(k, d, inst, item) is not None
        return t.b == 'sink'
    # a gate: from it, an item is offered as by a belt (B.onward)
    def pick(s, k, d, inst, item):
        a = {e: s.ok(s.four[k].get(e), e, True, inst, False, False, item) for e in (d, right(d), left(d))}
        fl = s.cells[k]['flip']; g = GATES[s.p.B[k].b]
        def split(x, y, at):
            if a[x] and a[y]: return (y if fl[at] else x, at)
            return (x, None) if a[x] else (y, None) if a[y] else None
        if g == 'over': return (d, None) if a[d] else split(left(d), right(d), back(d))
        if g == 'under': return split(left(d), right(d), back(d)) or ((d, None) if a[d] else None)
        if (s.p.B[k].item == item) == (g == 'sort'): return (d, None) if a[d] else None
        return split(right(d), left(d), d)
    def hand(s, k, d, inst, item):
        t, c = s.p.B[k], s.cells[k]
        if t.b in GATES:
            e, at = s.pick(k, d, inst, item)
            if at is not None: c['flip'][at] = not c['flip'][at]
            return s.hand(s.four[k][e], e, True, item)
        if t.b == 'sink': assert item == s.goal, 'fault'; s.sold += 1
        elif t.b in SPEED:
            c['load'].append([item, 0 if d == t.rot else MID])
            if c['nap'] == 60: s.todo.append(k)
            c['nap'] = 0
        else: c[item] += 1
        s.watch(s, 'got', k, d, item)
    def give(s, k, d, bel, link, item):
        if not s.ok(k, d, False, False, bel, link, item): return False
        s.hand(k, d, False, item); return True
    def scan(s, k, turn, items, shut=None):
        near = s.near[k]; n = len(near)
        for i in list(range(turn, n)) + list(range(min(turn, n))):
            j, d = near[i]
            if shut is not None and d == back(shut): continue
            for it in items:
                if s.ok(j, d, False, False, False, False, it): s.hand(j, d, False, it); return i + 1, it
        return None
    def visit(s, i):
        if i >= len(s.p.B): s.cells[i]['nap'] += 1; return s.cells[i]['nap'] == 60
        t, c = s.p.B[i], s.cells[i]; s.watch(s, 'start', i)
        if t.b in SPEED:
            L = c['load']; sp = SPEED[t.b]
            if not L: c['low'] = ONE; c['nap'] = min(60, c['nap'] + 1); return c['nap'] == 60
            L[0][1] = lead(L[0][1], sp)
            while L and L[0][1] >= ONE and s.give(s.four[i].get(t.rot), t.rot, True, False, L[0][0]):
                L.pop(0)
                if L: L[0][1] = lead(L[0][1], sp)
            for a, b in zip(L, L[1:]): b[1] = follow(b[1], a[1], sp)
            c['nap'] = 0; c['low'] = min([x[1] for x in L], default=ONE)
        elif t.b in CRAFT:
            worked = s.warm and c['made'] + s.count <= s.C and all(c[x] >= n for x, n in s.need.items()); paid = 0
            if worked:
                q = rounded(c['prog'] + s.gain); c['step'] += 1; paid = 1
                if q < s.full: c['prog'] = min(q, ONE * 2)
                else:
                    c['prog'] = q - s.full; paid += max(0, s.T - c['step']); c['step'] = 0
                    for x, n in s.need.items(): c[x] -= n
                    for _ in range(s.count):
                        r = s.scan(i, c['turn'], [s.goal])
                        if r: c['turn'] = r[0]
                        else: c['made'] += 1
            if s.clock % 5 == 0:
                for _ in range(s.count):
                    r = s.scan(i, c['turn'], [s.goal]) if c['made'] else None
                    if not r: break
                    c['turn'] = r[0]; c['made'] -= 1
            s.watch(s, 'oven', i, worked, paid)
        elif t.b in LINKS:
            if t.to is None:
                r = s.scan(i, c['turn'], [x for x in s.items if c[x]], s.ends.get(i))
                if r: c['turn'] = r[0]; c[r[1]] -= 1
                c['had'] = False
            else:
                n = c['count'] + (s.warm and c['had']); c['had'] = True
                if n >= 2:
                    n -= 2; it = next((x for x in s.items if c[x]), None)
                    if it:
                        c[it] -= 1
                        if not s.give(s.p.link(i), s.p.way(i), False, True, it): c[it] += 1
                c['count'] = n
        s.watch(s, 'seen', i); return False
    def feed(s, j, n):
        k, item = s.p.feeds[j]; got = 0; t = s.p.B[k]
        while got < n and s.give(k, t.rot, True, True, item): got += 1
        return got
    def begin(s): s.clock = (s.clock + 1) % 20
    def run(s):
        s.done = []
        while s.todo:
            i = s.todo.pop(0)
            if s.visit(i):
                if s.todo: s.todo.insert(0, s.todo.pop())
            else: s.done.append(i)
        s.todo = s.done; s.warm = True
