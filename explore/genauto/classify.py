"""Which prints can get their proof from one general law with a certificate (GenAuto.sound)?
usage: classify.py [-v] [-t] [name part...]    -v: every line, where it goes; -t: a table for TABLE.md
Reads the prints of the sessions from git at the commits in BANKS and the numbers from explore/facts/facts.json. For
each item it follows every block that can ever hold it, without looking at amounts, so it may name a way that is
never taken. Then it works out the sums of explore/auto/DESIGN.md for the recipe. Nothing is proved here."""
import json, subprocess, sys, os, math
from fractions import Fraction as Fr
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
BANKS = [l.split() for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'banks.txt')) if l.strip() and l[0] != '#']
FACTS = json.load(open(os.path.join(ROOT, 'explore/facts/facts.json')))
CRAFT = {c['name']: c for c in FACTS['crafters']}; SIZE = {t['name']: t['size'] for t in FACTS['transport']}; SIZE.update({n: c['size'] for n, c in CRAFT.items()})
LIQUIDS = {'water', 'oil', 'slag', 'cryofluid'}
PIPES = {'conduit', 'pulse-conduit', 'plated-conduit', 'liquid-router', 'liquid-junction', 'bridge-conduit', 'phase-conduit', 'liquid-container', 'liquid-tank'}
NODES = {'power-node', 'power-node-large', 'surge-tower'}
SPEED = {'conveyor': 18790482, 'titanium-conveyor': 43003360, 'armored-conveyor': 43003360}
GATES = {'sorter': 'sort', 'inverted-sorter': 'invert', 'overflow-gate': 'over', 'underflow-gate': 'under'}
LINKS = {'phase-conveyor', 'bridge-conveyor'}
SIDES = dict(east=0, north=1, west=2, south=3); DX = (1, 0, -1, 0); DY = (0, 1, 0, -1)
back = lambda d: (d + 2) % 4
right = lambda d: (d + 3) % 4
left = lambda d: (d + 1) % 4
ONE, GAP, SIDE, MID = 536870912, 214748368, 375809632, 268435456

SHORT = (30, 90)  # explore/genauto/crafts.py: with the game's floats these crafts are now and then a tick shorter

def belt(speed):
    """as explore/auto/check.py. c: updates between two items, j: to the end, h: from the middle, z: left when there is room behind"""
    v = speed - 32; up = lambda a, b: -(-a // b)
    return dict(c=up(GAP + 96, v), j=up(ONE, v) - 1, h=up(ONE - MID, v) - 1, z=(ONE - GAP) // v, y=(ONE - SIDE - 1) // v)

class Block:
    def __init__(s, b, x, y, rot=0, item=None, to=None, own=True):
        s.b, s.x, s.y, s.rot, s.item, s.to, s.own, s.size = b, x, y, rot, item, to, own, SIZE.get(b, 1)
        if b == 'power-node-large': s.size = 2
    def has(s, x, y): return s.x <= x < s.x + s.size and s.y <= y < s.y + s.size

class Print:
    """the blocks with the belts that the law puts outside (GenBlocks: leads and sinks)"""
    def __init__(s, d):
        s.d = d; s.liquid_out = 0
        T = [t for t in d['tiles'] if not t.get('outside')]
        s.B = [Block(t['block'], t['x'], t['y'], t.get('rot') or 0, t.get('item'), tuple(t['to']) if t.get('to') else None) for t in T]
        find = lambda x, y: next((k for k, t in enumerate(s.B) if t.has(x, y)), None)
        s.feeds = []; ports = []; s.wet = []; s.makers = [k for k, t in enumerate(s.B) if t.b in CRAFT]
        for i in d['inlets']:
            if i['item'] in LIQUIDS: s.wet.append(i['item']); continue
            f = SIDES[i['from']]; x, y = s.inside(find, i['x'], i['y'], back(f)); k = find(x, y); t = s.B[k]
            if (x, y, i['item']) in ports: continue
            ports.append((x, y, i['item']))
            if t.b in SPEED and t.rot == back(f): s.feeds.append((k, i['item'])); continue
            if t.b in LINKS and t.to is None: t.link = True; s.B.append(Block('phase-conveyor', x + 2 * DX[f], y + 2 * DY[f], back(f), None, (x, y), False))
            else: s.B.append(Block(t.b if t.b in SPEED else 'titanium-conveyor', x + DX[f], y + DY[f], back(f), own=False))
            s.feeds.append((len(s.B) - 1, i['item']))
        for o in d['outlets']:
            f = SIDES[o['side']]; x, y = s.inside(find, o['x'], o['y'], back(f)); t = s.B[find(x, y)]
            if t.b in PIPES: s.liquid_out += 1; continue
            if t.b in SPEED and t.rot == f: s.B.append(Block('sink', x + DX[f], y + DY[f], own=False))
            else: s.B += [Block('conveyor', x + DX[f], y + DY[f], f, own=False), Block('sink', x + 2 * DX[f], y + 2 * DY[f], own=False)]
        s.near = [s.around(k) for k in range(len(s.B))]
        s.tail = {find(*t.to): k for k, t in enumerate(s.B) if t.to and find(*t.to) is not None}
    def inside(s, find, x, y, d):
        """Some files name the port by a block outside: follow those to the print. Two of them can feed one phase conveyor."""
        out = {(t['x'], t['y']): t for t in s.d['tiles'] if t.get('outside')}
        for _ in range(9):
            if find(x, y) is not None: return x, y
            t = out.get((x, y), {})
            if t.get('to'): (x, y), a = t['to'], (x, y); d = 0 if x > a[0] else 2 if x < a[0] else 1 if y > a[1] else 3
            else: x, y = x + DX[d], y + DY[d]
        raise ValueError('a port without a block')
    def around(s, k):
        t = s.B[k]; r = []
        for j, q in enumerate(s.B):
            ox = t.x < q.x + q.size and q.x < t.x + t.size; oy = t.y < q.y + q.size and q.y < t.y + t.size
            if oy and q.x == t.x + t.size: r.append((j, 0))
            elif ox and q.y == t.y + t.size: r.append((j, 1))
            elif oy and q.x + q.size == t.x: r.append((j, 2))
            elif ox and q.y + q.size == t.y: r.append((j, 3))
        return r
    def at(s, k, d): return next((j for j, e in s.near[k] if e == d), None)
    def outs(s, k, d, item, is_belt=False, two=0):
        """where an item can land that is offered to block k in direction d: (holder, entry)"""
        if k is None: return []
        t = s.B[k]
        if t.b in GATES:
            if two == 2: return []
            g = GATES[t.b]; hit = t.item == item
            ds = (d, right(d), left(d)) if g in ('over', 'under') else (d,) if hit == (g == 'sort') else (right(d), left(d))
            return [x for e in ds for x in s.outs(s.at(k, e), e, item, True, two + 1)]
        if t.b in SPEED:
            if d == back(t.rot) or (t.b == 'armored-conveyor' and d != t.rot and not is_belt): return []
            return [((k, 0), 'behind' if d == t.rot else 'side')]
        if t.b in CRAFT: return [((k, 0), '')] if item in [i['item'] for i in CRAFT[t.b].get('inputItems', [])] else []
        if t.b in LINKS:
            if t.to: q = s.B[s.link(k)]; way = 0 if q.x > t.x else 2 if q.x < t.x else 1 if q.y > t.y else 3; return [((k, 0), '')] if back(d) != way else []
            return []
        if t.b == 'junction': return [((k, d), '')] if s.at(k, d) is not None else []
        if t.b in ('router', 'distributor', 'sink'): return [((k, 0), '')]
        return []
    def link(s, k): return next(j for j, q in enumerate(s.B) if q.has(*s.B[k].to))
    def leaves(s, h, item):
        """the places an item can go from the holder h"""
        k, lane = h; t = s.B[k]
        if t.b in SPEED: return s.outs(s.at(k, t.rot), t.rot, item, True)
        if t.b == 'junction': return s.outs(s.at(k, lane), lane, item)
        if t.b in ('router', 'distributor') or t.b in CRAFT or t.b == 'plastanium-conveyor': return [x for j, d in s.near[k] for x in s.outs(j, d, item)]
        if t.b in LINKS:
            if t.to: return [((s.link(k), 0), 'link')]
            shut = [back(d) for d in [s.way(j) for j, q in enumerate(s.B) if q.b in LINKS and q.to and s.link(j) == k]]
            return [x for j, d in s.near[k] if d not in [back(e) for e in [s.way(i) for i, q in enumerate(s.B) if q.b in LINKS and q.to and s.link(i) == k]] for x in s.outs(j, d, item)]
        return []
    def way(s, k): t, q = s.B[k], s.B[s.link(k)]; return 0 if q.x > t.x else 2 if q.x < t.x else 1 if q.y > t.y else 3
    def flow(s):
        """for each holder and item: the places it goes to. An unloader takes any item a maker beside it can hold."""
        s.go = {}; todo = [((k, 0), i) for k, i in s.feeds]; done = set(todo)
        for k in s.makers:
            for o in CRAFT[s.B[k].b].get('outputItems', []) + CRAFT[s.B[k].b].get('randomOutputs', []): todo.append(((k, 0), o['item'])); done.add(todo[-1])
        s.drawn = {}
        while todo:
            h, i = todo.pop(); t = s.B[h[0]]
            needs = t.b in CRAFT and i in [q['item'] for q in CRAFT[t.b]['inputItems']]
            r = [] if needs or t.b == 'sink' else s.leaves(h, i)
            s.go[h, i] = r; new = [(x, i) for x, _ in r]
            if t.b in CRAFT:
                for j, d in s.near[h[0]]:
                    if s.B[j].b == 'unloader' and s.B[j].item in (None, i):
                        u = [x for m, e in s.near[j] if m != h[0] for x in s.outs(m, e, i)]; s.drawn.setdefault((j, i), set()).update(x for x, _ in u); new += [(x, i) for x, _ in u]
            for n in new:
                if n not in done: done.add(n); todo.append(n)

def recipe(p):
    names = {p.B[k].b for k in p.makers}
    return CRAFT[names.pop()] if len(names) == 1 else None

def study(d):
    p = Print(d); p.flow(); r = recipe(p); why = []; k = len(p.makers); res = dict(k=k, why=why, sums='', class_='?')
    raw = {i for _, i in p.feeds}; nm = lambda h: '%s@%d,%d' % (p.B[h[0]].b, p.B[h[0]].x, p.B[h[0]].y)
    res['trace'] = [(nm(h), i, [nm(x) + (':' + e if e else '') for x, e in o]) for (h, i), o in p.go.items() if o] + [('unloader@%d,%d' % (p.B[j].x, p.B[j].y), i, [nm(x) for x in o]) for (j, i), o in p.drawn.items() if o]
    if r is None: why.append('two kinds of maker'); res['class_'] = 'none'; return res
    if r['class'] == 'Separator': why.append('makes items at random'); res['class_'] = 'none'; return res
    wet = bool(p.wet); goal = r['outputItems'][0]['item'] if r['outputItems'] else None
    # (3) an unloader with something to do
    makers = {(m, 0) for m in p.makers}; draws = {}
    for (j, i), o in p.drawn.items():
        if o: draws.setdefault('goal' if i == goal else 'supply', set()).add(j)
    # (2) blocks that hold supply and goal at once
    held = {}
    for (h, i) in p.go:
        if p.B[h[0]].b not in CRAFT and p.B[h[0]].b != 'sink': held.setdefault(h, set()).add(i)
    mixed = [h for h, s in held.items() if goal in s and s & raw]
    pairs = [h for h, s in held.items() if len(s & raw) > 1]
    leak = sorted({i for (h, i) in p.go if p.B[h[0]].b == 'sink' and i in raw})
    # the lines of (1)
    heads = {}; steps = []; short = []; odd = set()
    for h, item in [((k0, 0), i) for k0, i in p.feeds]:
        line = [h]; seen = {h}; goals = set()
        while line:
            a = line.pop()
            for x, _ in p.go.get((a, item), []):
                if x in makers: goals.add(x)
                elif x not in seen: seen.add(x); line.append(x)
        for a in seen:
            if p.B[a[0]].b not in SPEED and p.B[a[0]].b not in LINKS: odd.add(p.B[a[0]].b)
        hold = [a for a in seen if not (p.B[a[0]].b in LINKS and p.B[a[0]].to and not p.B[a[0]].own)]
        if len(hold) > 1: steps.append('%s through %d blocks' % (item, len(hold)))
        reach = {a: {x for x, _ in p.go.get((a, item), []) if x in makers} for a in hold}
        if len(goals) < k: short.append('%s from its line reaches %d of %d' % (item, len(goals), k))
        elif any(v and len(v) < k for v in reach.values()): steps.append('%s parts on its way' % item)
        heads.setdefault(item, []).append((h, hold))
    drains = {}; far = []
    for m in makers:
        for x, e in p.go.get((m, goal), []) if goal else []:
            drains.setdefault(x, {}).setdefault(m, set()).add(e)
    for x in drains:
        o = p.go.get((x, goal), [])
        if not (p.B[x[0]].b in SPEED and o and all(p.B[y[0]].b == 'sink' for y, _ in o)): far.append(nm(x))
    if any(len(v) > 1 for v in heads.values()): why.append('two inlets for one item')
    if short: why += short
    if steps: why += steps
    if odd: why.append('supply through ' + ', '.join(sorted(odd)))
    if pairs: why.append('two supplies share ' + ', '.join(map(nm, pairs)))
    if mixed: why.append('goal and supply share ' + ', '.join(map(nm, mixed)))
    if far and not mixed: why.append('goal passes ' + ', '.join(sorted(set(far))))
    if leak: why.append('no way seen that keeps %s in' % ', '.join(leak))
    if draws: why.append('unloader draws ' + ' and '.join(sorted(draws)))
    if p.liquid_out: why.append('goal is a liquid')
    # the sums of (1), for each item: is a starved maker below the level that a full line leaves?
    T = Fr(r['craftTimeTicks']); C = r['itemCapacity']; sums = []; bad = []
    for i in r['inputItems']:
        n = i['amount']; q = T / n; line = heads.get(i['item'])
        if not line: continue
        h, hold = line[0]; b = p.B[h[0]]
        if b.b in SPEED:
            v = belt(SPEED[b.b]); j, c, z = v['j'], v['c'], v['z']; grow, tall = max(c, 1 + j - z), j + 2 * c - z
            loss = min(2 * q - k * max(0, j - z), 3 * q - k * (j + c - z)) - 3 * q
        else: grow, tall, loss = 3, 3, -3 * k
        m = q * C * k - T * k + loss - q * (C * (k - 1) + n - 1); sums.append('%s %d' % (i['item'], math.floor(m)))
        if k * tall > 4 * q or k * grow > q: bad.append('%s comes too slowly on its line' % i['item'])
        elif m <= 0: bad.append('stock of %s says too little (%d)' % (i['item'], math.floor(m)))
    for x, who in drains.items():
        if p.B[x[0]].b not in SPEED: continue
        v = belt(SPEED[p.B[x[0]].b]); z = v['z'] if all('behind' in w for w in who.values()) else v['y']; g = 0; one = r['outputItems'][0]['amount']
        for w in who.values(): n = max([v['c']] + [1 + (v['j'] if e == 'behind' else v['h']) - z for e in w]); g += 5 * -(-(n + 1) // 5)
        sums.append('outlet %d of %s' % (g * one, T))
        if g * one == T and T in SHORT: bad.append('outlet %s: no time to spare, and a craft can be a tick shorter' % nm(x))
        if g * one > T: bad.append('outlet %s: %d ticks needed, %s there' % (nm(x), g * one, T))
    res['sums'] = '; '.join(sums); res['bad'] = bad
    base = '3' if 'supply' in draws else '3g' if draws else '2' if mixed or leak else '1+' if (far or steps or odd or pairs or short or any(len(v) > 1 for v in heads.values())) else '1'
    if base == '1' and bad: base = '1*'
    res['class_'] = base + (' +4' if wet else '') + (' +out' if p.liquid_out else '')
    return res

def load(names=()):
    for b, c, folder in BANKS:
        ls = subprocess.run(['git', 'ls-tree', '-r', '--name-only', c, folder], cwd=ROOT, capture_output=True, text=True, check=True).stdout.split()
        for f in sorted(ls, key=lambda f: (f.split('/')[-2], [int(x) if x.isdigit() else x for x in __import__('re').split(r'(\d+)', f)])):
            n = '/'.join(f.split('/')[-2:])[:-5]
            if f.endswith('.json') and (not names or any(a in n for a in names)): yield b, n, json.loads(subprocess.run(['git', 'show', c + ':' + f], cwd=ROOT, capture_output=True, text=True, check=True).stdout)

def rows(names):
    """the table of TABLE.md"""
    said = dict(l.split(None, 1) for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'proofs.txt')).read().split('\n') if l and l[0] != '#')
    print('| print | makers | class | why, and what is missing | sums | proved by hand |\n| --- | ---: | --- | --- | --- | --- |')
    for b, n, d in load(names):
        r = study(d); why = '; '.join(r['why'] + ([] if r['class_'][0] == '3' else r.get('bad', []))).replace(' from its line reaches ', ' reaches ')
        print('| %s | %d | %s | %s | %s | %s |' % (n, r['k'], r['class_'], why or '-', r['sums'].replace(' of ', '/') if r['class_'][0] in '1' else '-', said.get(n, '-').strip()))

if __name__ == '__main__':
    if '-t' in sys.argv: rows([a for a in sys.argv[1:] if a[0] != '-']); sys.exit()
    A = [a for a in sys.argv[1:] if a[0] != '-']; count = {}
    for b, n, d in load(A):
        r = study(d); count.setdefault(r['class_'], []).append(n)
        print('%-38s %2d  %-8s %s%s' % (n, r['k'], r['class_'], '; '.join(r['why'] + r.get('bad', [])), '  [' + r['sums'] + ']' if r['sums'] else ''))
        if '-v' in sys.argv:
            for h, i, o in r['trace']: print('      %s: %s -> %s' % (h, i, ', '.join(o)))
    print(); [print('%-8s %3d  %s' % (c, len(v), ' '.join(v))) for c, v in sorted(count.items())]
