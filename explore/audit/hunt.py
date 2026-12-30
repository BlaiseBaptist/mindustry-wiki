"""Random prints with given smelters in a box, run by sim2: does any keep up?

    python3 explore/audit/hunt.py SIM2 BOX K COUNT SEED WANT
BOX: last (four smelters in 11x2 as in SharedSize.left_22), two (two smelters in 6x2, the control), or leak (a smelter whose
only neighbour is an unset unloader on an outlet, Flow.Leaky, with K smelters in a random box of up to 9x5). Or WxH, K smelters
anywhere in that box; with +in one or two inlets of each item, with +node the power node stands outside.
Free tiles get random blocks, items, turns and links, ports lie on random edge tiles. First 60 s of game time, then 1200 s for
the prints that made 95% of WANT, then with other orders and supplies. Prints how many got how far."""
import json, os, random, subprocess, sys, tempfile
sim, box, k, count, seed, want = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5]), float(sys.argv[6])
R = random.Random(seed)
box, *more = box.split('+')
D = {'east': (1, 0), 'north': (0, 1), 'west': (-1, 0), 'south': (0, -1)}; S = list(D)
COLS = [[0, 3, 5, 8], [0, 3, 5, 9], [0, 3, 6, 9], [0, 4, 6, 9], [1, 4, 6, 9]]
KINDS = ['conveyor', 'titanium-conveyor', 'sorter', 'inverted-sorter', 'overflow-gate', 'underflow-gate', 'router', 'junction',
         'unloader', 'unloader', 'phase-conveyor', 'phase-conveyor', 'bridge-conveyor']

def layout():
    if box == 'last': return 11, 2, [(x, 0) for x in R.choice(COLS)], None
    if box == 'two': return 6, 2, [(0, 0), (4, 0)], None
    if box != 'leak':
        w, h = map(int, box.split('x'))
        if (w // 2) * (h // 2) < k or w * h - 4 * k - ('node' not in more) < 3: sys.exit(f'{sys.argv[2]}: no room for {k} smelters, a node and three ports')
        while True:
            sm = []
            for _ in range(60):
                p = (R.randrange(w - 1), R.randrange(h - 1))
                if all(abs(p[0] - a) > 1 or abs(p[1] - b) > 1 for a, b in sm): sm.append(p)
                if len(sm) == k: return w, h, sm, None
    while True:                       # leak: smelter 0 has one free neighbour, everything else beside it is a smelter, a node or outside
        w, h = R.randint(5, 9), R.randint(2, 5)
        sm = [(R.choice([0, w - 2]), R.choice([0, h - 2]))]
        for _ in range(200):
            if len(sm) == k: break
            p = (R.randrange(w - 1), R.randrange(h - 1))
            if all(abs(p[0] - a) > 1 or abs(p[1] - b) > 1 for a, b in sm): sm.append(p)
        if len(sm) < k: continue
        full = {(a + i, b + j) for a, b in sm for i in (0, 1) for j in (0, 1)}
        x, y = sm[0]
        near = [c for i in (0, 1) for c in ((x - 1, y + i), (x + 2, y + i), (x + i, y - 1), (x + i, y + 2)) if 0 <= c[0] < w and 0 <= c[1] < h and c not in full]
        edge = [c for c in near if c[0] in (0, w - 1) or c[1] in (0, h - 1)]
        if len(near) in (1, 2) and edge: return w, h, sm, (R.choice(edge), near)

def make():
    w, h, sm, leak = layout()
    full = {(a + i, b + j) for a, b in sm for i in (0, 1) for j in (0, 1)}
    free = [(x, y) for x in range(w) for y in range(h) if (x, y) not in full]
    edge = [(p, s) for p in free for s in S if not (0 <= p[0] + D[s][0] < w and 0 <= p[1] + D[s][1] < h)]
    node = (w // 2, h + 4) if 'node' in more else R.choice(free); tiles = {}
    if leak:
        rest = [c for c in leak[1] if c != leak[0]]
        node = rest[0] if rest else R.choice([c for c in free if c != leak[0]] or free)
        tiles[leak[0]] = dict(block='unloader')
    ports = [e for e in edge if e[0] != node]
    if len(ports) < 3: return None
    if 'in' in more:
        what = ['coal', 'sand'] + R.choice([['coal'], ['sand'], ['coal', 'sand']])
        if len(ports) <= len(what): return None
    else: what = ['coal', 'sand']
    outs = R.sample(ports, R.choice([1, 1, 2])); ins = R.sample([p for p in ports if p not in outs], len(what)) if len(ports) - len(outs) >= len(what) else None
    if not ins: return None
    if leak:
        o = [e for e in ports if e[0] == leak[0]]
        if not o: return None
        outs = [R.choice(o)] + [e for e in outs if e[0] != leak[0]]
        ins = [e for e in ins if e not in outs]
        if len(ins) < 2: return None
    spans = [p for p in free if p != node]
    for p in free:
        if p == node or p in tiles: continue
        b = R.choice(KINDS); t = tiles[p] = dict(block=b)
        if b in ('sorter', 'inverted-sorter') or (b == 'unloader' and R.random() < .5): t['item'] = R.choice(['sand', 'coal', 'silicon'])
        if b.endswith('conveyor') and b[0] in 'ct': t['rot'] = R.randrange(4)
        reach = {'phase-conveyor': 12, 'bridge-conveyor': 4}.get(b)
        if reach and R.random() < .6:
            to = [q for q in spans if q != p and (q[0] == p[0] or q[1] == p[1]) and abs(q[0] - p[0]) + abs(q[1] - p[1]) < reach]
            if to: t['to'] = list(R.choice(to))
    for p, t in tiles.items():       # a link goes to a block of the same kind
        if 'to' in t:
            q = tiles[tuple(t['to'])]
            if q['block'] != t['block']:
                if leak and tuple(t['to']) == leak[0]: del t['to']
                else: q.clear(); q['block'] = t['block']
            if q.get('to') == list(p): del q['to']
    for p, s in outs:                # a belt that is an outlet points out
        if 'rot' in tiles[p] or tiles[p]['block'] in ('conveyor', 'titanium-conveyor'): tiles[p]['rot'] = S.index(s)
    for (p, s), i in zip(ins, what):
        if tiles[p]['block'] in ('conveyor', 'titanium-conveyor') and (i == 'sand' or want > 4): tiles[p]['block'] = 'titanium-conveyor'
        if tiles[p].get('rot') == S.index(s) and 'conveyor' in tiles[p]['block']: tiles[p]['rot'] = (S.index(s) + 2) % 4
    links = [list(a) for a in sm] + [list(p) for p, t in tiles.items() if t['block'] == 'phase-conveyor']
    all_ = [dict(block='silicon-smelter', x=a, y=b, rot=0) for a, b in sm] + [dict(t, x=p[0], y=p[1]) for p, t in tiles.items()]
    all_.append(dict(block='power-node', x=node[0], y=node[1], links=links[:9], **({'outside': True} if 'node' in more else {}))); R.shuffle(all_)
    return dict(tiles=all_, inlets=[dict(item=i, x=p[0], y=p[1], **{'from': s}, rate=want * r) for (p, s), i, r in zip(ins, what, [{'coal': 1, 'sand': 2}[i] / what.count(i) for i in what])],
                outlets=[dict(x=p[0], y=p[1], side=s) for p, s in outs], nodes=[list(node)], want=want)

def ask(files, *opts):
    """what sim2 says of each file"""
    out = subprocess.run([sim, 'run', '--json', *opts, *files], capture_output=True, text=True).stdout
    return {j['file']: j for j in map(json.loads, (l for l in out.splitlines() if l.startswith('{')))}

def good(j): return j and j['rate'] >= .995 * want and not j['problems']

HARD = [('--supply', a, '--neighbors', n, '--counters', c, '--tiles', t) for a in ('1.0', '1.1', '2') for n, c, t in (('placed', 'zero', 'placed'), ('3', '5', 'reversed'), ('9', '2', '4'))]
if __name__ == '__main__':
    seen = {}; best = 0.0; passed = 0
    with tempfile.TemporaryDirectory() as d:
        for start in range(0, count, 500):
            files = []
            for i in range(start, min(count, start + 500)):
                p = make()
                while p is None: p = make()
                files.append(f'{d}/{i}.json'); json.dump(p, open(files[-1], 'w'))
            first = ask(files, '--seconds', '60')
            for f in files:
                j = first.get(f); key = j['status'] if j else 'cannot be built'
                seen[key] = seen.get(key, 0) + 1
                if j and not j['problems']: best = max(best, j['rate'])
                if j and j['rate'] >= .95 * want and good(ask([f], '--seconds', '1200').get(f)):
                    passed += 1
                    if all(good(ask([f], '--seconds', '1200', *o).get(f)) for o in HARD):
                        print('KEEPS UP', open(f).read(), flush=True)
            for f in files: os.remove(f)
    print(box, 'smelters', k, 'want', want, 'seed', seed, 'prints', count, seen, 'most without a problem %.3f/s' % best, 'kept up once', passed)
