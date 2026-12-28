#!/usr/bin/env python3
"""The search must accept every print known to run: reads prints and looks its own kinds up.
usage: accepts.py print.json..."""
import json, sys
import shared_search as S
SIDE = {'east': (1, 0), 'north': (0, 1), 'west': (-1, 0), 'south': (0, -1)}
for path in sys.argv[1:]:
    d = json.load(open(path)); T = [t for t in d['tiles'] if not t.get('outside')]
    X, Y = min(t['x'] for t in T), min(t['y'] for t in T)
    size = lambda t: 2 if t['block'] == 'silicon-smelter' else 1
    w, h = max(t['x'] + size(t) for t in T) - X, max(t['y'] + size(t) for t in T) - Y
    sm = [(t['x'] - X, t['y'] - Y) for t in T if size(t) == 2]
    nodes = [(t['x'] - X, t['y'] - Y) for t in T if t['block'] == 'power-node']
    f = S.Foot(w, h, sm, nodes[0]); at = {c: i for i, c in enumerate(f.mov)}
    kind, to = ['P'] * f.n, {}
    for t in T:
        c = (t['x'] - X, t['y'] - Y)
        if c not in at: continue
        i = at[c]
        if t['block'] == 'unloader': kind[i] = 'U'
        if t['block'] in ('bridge-conveyor', 'phase-conveyor'):
            kind[i] = 'S' if t.get('to') else 'E'
            if t.get('to'): to[i] = at[t['to'][0] - X, t['to'][1] - Y]
    def inner(x, y, side):
        for _ in range(4):
            if (x - X, y - Y) in at: return at[x - X, y - Y]
            x, y = x - SIDE[side][0], y - SIDE[side][1]
    ins = {i['item']: inner(i['x'], i['y'], i['from']) for i in (d.get('print', {}).get('ports') or d['inlets'])}
    outs = [inner(o['x'], o['y'], o['side']) for o in d['outlets']]
    k = len(sm); kind = tuple(kind)
    r = [len(S.reach(f, kind, to, ins[i], outs, s)) for i in ('coal', 'sand') for s in (False, True)] + [len(S.drained(f, kind, to, outs))]
    print(path.split('/')[-1], f'k={k} {w}x{h}', ''.join(kind), 'accepted' if r == [k] * 5 else f'REFUSED {r}')
