"""outside.py IN.json OUT.json [touch]: puts the supply of a k = 9 print outside it, as in tests/fixtures/banks/tricks: a phase conveyor that
links to the inlet block, fed by two or three titanium conveyors, titanium conveyors for the silicon, and nodes for the grid.
touch: the grid's node stands beside the print's node and takes none of its links."""
import json, sys
D = {'east': (1, 0), 'north': (0, 1), 'west': (-1, 0), 'south': (0, -1)}; R = ['east', 'north', 'west', 'south']
d = json.load(open(sys.argv[1])); touch = 'touch' in sys.argv[3:]
T = d['tiles']; out = []; inl = []
W = max(t['x'] for t in T) + 2; used = {(t['x'] + a, t['y'] + b) for t in T for a in range(2 if t['block'] == 'silicon-smelter' else 1) for b in range(2 if t['block'] == 'silicon-smelter' else 1)}
def put(b, x, y, rot=0, **k):
    assert (x, y) not in used, (x, y); used.add((x, y)); out.append(dict(block=b, x=x, y=y, rot=rot, outside=True, **k))
ph = []
for n, i in enumerate(d['inlets']):
    dx, dy = D[i['from']]; r = R.index(i['from']); m = 3 + 4 * n
    x, y = i['x'] + dx * m, i['y'] + dy * m
    put('phase-conveyor', x, y, to=[i['x'], i['y']]); ph.append([x, y])
    k = 2 if i['rate'] < 20 else 3
    for a, b, rot in [(dx, dy, (r + 2) % 4), (-dy, dx, (r + 3) % 4), (dy, -dx, (r + 1) % 4)][:k]:
        put('titanium-conveyor', x + a, y + b, rot)
        inl.append(dict(item=i['item'], x=x + a, y=y + b, rate=i['rate'] / k, **{'from': R[(rot + 2) % 4]}))
o2 = []
for o in d['outlets']:
    dx, dy = D[o['side']]; put('titanium-conveyor', o['x'] + dx, o['y'] + dy, R.index(o['side'])); o2.append(dict(x=o['x'] + dx, y=o['y'] + dy, side=o['side']))
nodes = []
for x, y in ph: # a node of the grid beside each outer phase conveyor
    a, b = next((x + a, y + b) for a, b in [(0, 1), (0, -1), (1, 0), (-1, 0)] if (x + a, y + b) not in used); put('power-node', a, b); nodes.append([a, b])
if touch:
    for a, b in d['nodes']:
        p = next(((a + p, b + q) for p, q in D.values() if (a + p, b + q) not in used), None)
        put('power-node', *p); nodes.append(list(p))
    d['nodes'] = []
d.update(tiles=T + out, inlets=inl, outlets=o2, nodes=nodes + d['nodes'])
json.dump(d, open(sys.argv[2], 'w'), indent=1)
