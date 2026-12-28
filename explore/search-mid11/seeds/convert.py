"""Turns a file of tests/fixtures/banks/tricks (with its test's feeders) into a plain print:
corner at 0,0, only its own tiles, ports on its own blocks.  convert.py IN OUT"""
import json, sys
D = {'east': (1, 0), 'north': (0, 1), 'west': (-1, 0), 'south': (0, -1)}
R = ['east', 'north', 'west', 'south']
d = json.load(open(sys.argv[1]))
mine = [t for t in d['tiles'] if not t.get('outside')]
out = [t for t in d['tiles'] if t.get('outside')]
x0, y0 = min(t['x'] for t in mine), min(t['y'] for t in mine)
spot = {(t['x'], t['y']) for t in mine}
sm = [t for t in mine if t['block'] == 'silicon-smelter']
for t in mine:
    if 'to' in t: t['to'] = [t['to'][0] - x0, t['to'][1] - y0]
    if 'links' in t: t['links'] = [[a - x0, b - y0] for a, b in t['links'] if (a, b) in spot]
outlets = d['outlets']
inlets = d['inlets']
if 'print' in d and 'ports' in d['print']:
    inlets = d['print']['ports']
    outlets = []
    for t in out:
        if t['block'] == 'conveyor':
            a, b = D[R[t['rot']]]
            outlets.append({'x': t['x'] - a, 'y': t['y'] - b, 'side': R[t['rot']]})
    outlets += [o for o in d['outlets'] if (o['x'], o['y']) in spot]
    seen = []
    [seen.append(o) for o in outlets if o not in seen]
    outlets = seen
for o in inlets + outlets: o['x'] -= x0; o['y'] -= y0
for t in mine: t['x'] -= x0; t['y'] -= y0
nodes = [[t['x'], t['y']] for t in mine if t['block'] == 'power-node']
json.dump({'name': d['name'], 'tiles': mine, 'inlets': inlets, 'outlets': outlets, 'nodes': nodes[:1], 'want': 1.5 * len(sm)}, open(sys.argv[2], 'w'))
