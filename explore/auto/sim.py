"""A port of the parts of model/Blocks.bend that explore/auto/DESIGN.md covers:
belts, smelters, sorters and gates, one phase link, sinks. Same order of steps,
same 32-bit arithmetic. Prints are read from the .bend files."""
import re
E_, N_, W_, S_ = 0, 1, 2, 3
DX = (1, 0, -1, 0); DY = (0, 1, 0, -1)
ONE = 536870912; GAP = 214748368; SIDE = 375809632; MID = 268435456
SPEED = {'Conveyor': 18790482, 'Titanium': 43003360, 'Armored': 43003360}
KIND = {'Sorter': 'sort', 'Inverted': 'invert', 'Overflow': 'over', 'Underflow': 'under'}

def rounded(s):
    if s < 1 << 24: return s
    half = 1
    while s >= half * (1 << 25): half *= 2
    if s < 1 << 25: half = 1
    bit = 2 * half
    t = half - 1 if (s & bit) == 0 else half
    return (s + t) & ~(bit - 1) & 0xffffffff
def above(a, b): return rounded(a - b) if b < a else 0
def lead(p, s): return min(rounded(p + s), ONE)
def follow(q, a, s): return min(rounded(q + min(above(above(a, GAP), q), s)), ONE)
back = lambda d: (d + 2) % 4
right = lambda d: (d + 3) % 4
left = lambda d: (d + 1) % 4

class Tile:
    def __init__(s, b, x, y, rot=E_, item=None, to=None):
        s.b, s.x, s.y, s.rot, s.item, s.to = b, x, y, rot, item, to
        s.size = {'Smelter': 2}.get(b, 1)
    def covers(s, x, y): return s.x <= x < s.x + s.size and s.y <= y < s.y + s.size

def prints(text):
    out = {}
    rots = dict(East=0, North=1, West=2, South=3)
    for m in re.finditer(r'def (\w+)\(\) -> (?:Tb\.)?Print:\n(.*?)(?=\n#|\ndef |\Z)', text, re.S):
        body = m[2]
        ts = [Tile(a[0], int(a[1]), int(a[2]), rots[a[3]], a[4] or None, (int(a[5]), int(a[6])) if a[5] else None)
              for a in re.findall(r'B\.Tile\{B\.(\w+)\{\}, (\d+)n, (\d+)n, Game\.(\w+)\{\}, (?:None\{\}|Some\{M\.(\w+)\{\}\}), (?:None\{\}|Some\{Game\.Link\{(\d+)n, (\d+)n\}\})', body)]
        ins = [(int(a), int(b), rots[c], d) for a, b, c, d in re.findall(r'P\.Inlet\{(\d+)n, (\d+)n, Game\.(\w+)\{\}, M\.(\w+)\{\}', body)]
        outs = [(int(a), int(b), rots[c]) for a, b, c in re.findall(r'P\.Outlet\{(\d+)n, (\d+)n, Game\.(\w+)\{\}', body)]
        if ts: out[m[1]] = (ts, ins, outs)
    return out

class Part: pass

class Plant:
    """rng: neighbour orders (None: placement order)."""
    def __init__(s, design, rng=None):
        ts, ins, outs = design
        belt = lambda b: b in SPEED
        find = lambda x, y: next((k for k, t in enumerate(ts) if t.covers(x, y)), None)
        extra, leads, own = [], [], set()
        for x, y, fr, item in ins:
            k = find(x, y); t = ts[k]; n = len(ts) + len(extra)
            if belt(t.b) and t.rot == back(fr): leads.append((item, k, x + DX[fr], y + DY[fr], back(fr)))
            elif t.b == 'Phase' and t.to is None:
                extra.append(Tile('Phase', x + 2 * DX[fr], y + 2 * DY[fr], back(fr), None, (x, y))); own.add(n)
                leads.append((item, n, x + 3 * DX[fr], y + 3 * DY[fr], back(fr)))
            else:
                extra.append(Tile(t.b if belt(t.b) else 'Titanium', x + DX[fr], y + DY[fr], back(fr)))
                leads.append((item, n, x + 2 * DX[fr], y + 2 * DY[fr], back(fr)))
        dex, voids = [], []
        for x, y, d in outs:
            t = ts[find(x, y)]
            if belt(t.b) and t.rot == d: voids.append(Tile('Void', x + DX[d], y + DY[d], d))
            else:
                dex.append(Tile('Conveyor', x + DX[d], y + DY[d], d)); voids.append(Tile('Void', x + 2 * DX[d], y + 2 * DY[d], d))
        first = leads[0][0]
        leads = [l for l in leads if l[0] == first] + [l for l in leads if l[0] != first]
        backs = [Tile('Conveyor', x, y, d) for _, _, x, y, d in leads]
        P = ts + extra + dex + backs + voids
        nb = len(ts) + len(extra) + len(dex)
        s.feeds = [(k, d, nb + i, item) for i, (item, k, x, y, d) in enumerate(leads)]
        s.places = P; s.parts = []; s.order = []
        find = lambda x, y: next((k for k, t in enumerate(P) if t.covers(x, y)), None)
        links = {k: find(*t.to) for k, t in enumerate(P) if t.to is not None}
        for k, t in enumerate(P):
            p = Part(); p.k = k; p.b = t.b; p.rot = t.rot; p.item = t.item
            near = []
            for j, q in enumerate(P):
                ox = t.x < q.x + q.size and q.x < t.x + t.size; oy = t.y < q.y + q.size and q.y < t.y + t.size
                if oy and q.x == t.x + t.size: near.append((j, E_))
                elif ox and q.y == t.y + t.size: near.append((j, N_))
                elif oy and q.x + q.size == t.x: near.append((j, W_))
                elif ox and q.y + q.size == t.y: near.append((j, S_))
            if rng: rng.shuffle(near)
            p.near = near; p.four = {d: j for j, d in near}
            if belt(t.b): p.front = p.four.get(t.rot); p.speed = SPEED[t.b]
            if t.b == 'Phase':
                p.to = None
                if k in links:
                    q = P[links[k]]; p.to = (links[k], E_ if q.x > t.x else W_ if q.x < t.x else N_ if q.y > t.y else S_)
                p.open = [True] * 4
            s.parts.append(p)
            if t.b not in ('Node', 'Sorter', 'Inverted', 'Overflow', 'Underflow'): s.order.append(k)
        for p in s.parts:
            if p.b == 'Phase' and p.to: s.parts[p.to[0]].open[back(p.to[1])] = False

class Sim:
    """timing: 'nominal' or 'float'. watch(sim, what, *args) is told of every visit."""
    def __init__(s, plant, timing='nominal', watch=None):
        s.m = plant; s.nom = timing == 'nominal'; s.gain, s.full = (1, 40) if s.nom else (13421773, ONE)
        s.cells = []
        for p in plant.parts:
            if p.b in SPEED: c = dict(load=[], low=ONE, nap=0)
            elif p.b == 'Smelter': c = dict(Coal=0, Sand=0, made=0, prog=0, turn=0, step=0)
            elif p.b == 'Phase': c = dict(Coal=0, Sand=0, Silicon=0, take='Sand', turn=0, count=0, had=False)
            elif p.b in KIND: c = dict(flip=[bool(p.rot & 1), bool(p.rot & 2), False, False])
            else: c = {}
            s.cells.append(c)
        s.todo = list(plant.order); s.done = []; s.clock = 0; s.warm = False; s.sold = 0; s.t = 0
        s.watch = watch or (lambda *a: None)
    # f: (index, belt, inst, third, link)
    def ok(s, k, d, f, item):
        if k is None: return False
        p, c = s.m.parts[k], s.cells[k]
        if p.b in SPEED:
            if d == back(p.rot): return False
            side = d != p.rot
            return (c['low'] > SIDE if side else c['low'] >= GAP) and (p.b != 'Armored' or f[1] or not side) and len(c['load']) < 3
        if p.b == 'Smelter': return item != 'Silicon' and c[item] < 10
        if p.b == 'Phase': return c['Coal'] + c['Sand'] + c['Silicon'] < 10 and (f[4] or (p.to is not None and back(d) != p.to[1]))
        if p.b in KIND: return not f[3] and s.pick(p, d, f, item) is not None
        return p.b == 'Void'
    def pick(s, p, d, f, item):
        g = (p.k, False, True, f[2], False)
        a = {e: s.ok(p.four.get(e), e, g, item) for e in (d, right(d), left(d))}
        fl = s.cells[p.k]['flip']; k = KIND[p.b]
        def split(x, y, at):
            if a[x] and a[y]: return (y if fl[at] else x, at)
            return (x, None) if a[x] else (y, None) if a[y] else None
        if k == 'over': return (d, None) if a[d] else split(left(d), right(d), back(d))
        if k == 'under': return split(left(d), right(d), back(d)) or ((d, None) if a[d] else None)
        if (p.item == item) == (k == 'sort'): return (d, None) if a[d] else None
        return split(right(d), left(d), d)
    def hand(s, k, d, f, item):
        p, c = s.m.parts[k], s.cells[k]
        if p.b in KIND:
            e, at = s.pick(p, d, f, item)
            if at is not None: c['flip'][at] = not c['flip'][at]
            return s.hand(p.four[e], e, (k, False, True, f[2], False), item)
        if p.b == 'Void':
            assert item == 'Silicon', 'fault'; s.sold += 1
        elif p.b in SPEED:
            c['load'].append([item, 0 if d == p.rot else MID])
            if c['nap'] == 60: s.todo.append(k)
            c['nap'] = 0
            # low is the belt's rearmost position at its last update
        else: c[item] += 1
        s.watch(s, 'got', k, d, item)
    def give(s, k, d, f, item):
        if not s.ok(k, d, f, item): return False
        s.hand(k, d, f, item); return True
    def scan(s, near, turn, f, items, opened=None):
        n = len(near)
        for i in list(range(turn, n)) + list(range(min(turn, n))):
            k, d = near[i]
            if opened and not opened[d]: continue
            for it in items:
                if s.ok(k, d, f, it): s.hand(k, d, f, it); return i + 1, it
        return None
    def visit(s, i):
        p, c = s.m.parts[i], s.cells[i]
        if p.b in SPEED:
            L = c['load']; sp = p.speed
            if not L:
                c['low'] = ONE; c['nap'] = min(60, c['nap'] + 1); return c['nap'] == 60
            L[0][1] = lead(L[0][1], sp)
            while L and L[0][1] >= ONE and s.give(p.front, p.rot, (i, True, False, False, False), L[0][0]):
                L.pop(0)
                if L: L[0][1] = lead(L[0][1], sp)
            for a, b in zip(L, L[1:]): b[1] = follow(b[1], a[1], sp)
            c['nap'] = 0; c['low'] = min([x[1] for x in L], default=ONE)
        elif p.b == 'Smelter':
            worked = s.warm and c['made'] < 10 and c['Coal'] >= 1 and c['Sand'] >= 2
            f = (i, False, False, False, False)
            if worked:
                q = rounded(c['prog'] + s.gain); c['step'] += 1
                if q < s.full: c['prog'] = min(q, ONE)
                else:
                    c['prog'] = min(rounded(q - s.full), ONE) if q > s.full else 0
                    c['Coal'] -= 1; c['Sand'] -= 2; c['step'] = 0
                    r = s.scan(p.near, c['turn'], f, ['Silicon'])
                    if r: c['turn'] = r[0]
                    else: c['made'] += 1
            if s.clock % 5 == 0 and c['made']:
                r = s.scan(p.near, c['turn'], f, ['Silicon'])
                if r: c['turn'] = r[0]; c['made'] -= 1
            s.watch(s, 'oven', i, worked)
        elif p.b == 'Phase':
            if p.to is None:
                have = [x for x in ('Sand', 'Coal', 'Silicon') if c[x]]
                r = s.scan(p.near, c['turn'], (i, False, False, False, False), have, p.open)
                if r: c['turn'] = r[0]; c[r[1]] -= 1
                c['had'] = False
            else:
                n = c['count'] + (s.warm and c['had']); c['had'] = True
                if n >= 2:
                    n -= 2
                    ids = ['Sand', 'Coal', 'Silicon']; j = ids.index(c['take'])
                    it = next((x for x in ids[j:] + ids[:j] if c[x]), None)
                    if it:
                        c['take'] = ids[(ids.index(it) + 1) % 3]
                        c[it] -= 1
                        if not s.give(p.to[0], p.to[1], (i, False, False, False, True), it): c[it] += 1
                c['count'] = n
        s.watch(s, 'seen', i)
        return False
    def feed(s, j, n):
        """Up to n items onto entry j; how many went on."""
        k, d, b, item = s.m.feeds[j]; got = 0
        while got < n and s.give(k, d, (b, True, False, False, False), item): got += 1
        return got
    def begin(s): s.clock = (s.clock + 1) % 20; s.t += 1
    def run(s):
        s.done = []
        while s.todo:
            i = s.todo.pop(0)
            if s.visit(i):
                if s.todo: s.todo.insert(0, s.todo.pop())
            else: s.done.append(i)
        s.todo = s.done; s.warm = True
