#!/usr/bin/env python3
"""A fixture as plain lines, for `overdrive test FILE` and as a start of a search. python3 plain.py FIXTURE.json [PRODUCT]

Armored conveyors become titanium ones: the simulator doesn't know them, and they only serve as starts."""
import json, sys
p = json.loads(open(sys.argv[1]).read().replace('armored-conveyor', 'titanium-conveyor'))
product = sys.argv[2] if len(sys.argv) > 2 else 'silicon'
size = {}
for l in open(__file__.rsplit('/', 1)[0] + '/blocks.tsv' if '/' in __file__ else 'blocks.tsv'):
    f = l.rstrip('\n').split('\t')
    if f[0] == 'block': size[f[1]] = int(next(x.split('=')[1] for x in f if x.startswith('size=')))
b = p.get('print')
if b and 'x' in b: x0, y0, w, h = b['x'], b['y'], b['width'], b['height']
else:
    x0 = y0 = 0
    w = p.get('width') or max(t['x'] + size[t['block']] for t in p['tiles']); h = p.get('height') or max(t['y'] + size[t['block']] for t in p['tiles'])
STEP = {'east': (1, 0), 'north': (0, 1), 'west': (-1, 0), 'south': (0, -1)}
inside = lambda x, y: x0 <= x < x0 + w and y0 <= y < y0 + h
def inward(x, y, side):
    """The port on the print itself; fixtures may have belts of their own outside."""
    while not inside(x, y): x, y = x - STEP[side][0], y - STEP[side][1]
    return x - x0, y - y0
print('P', p.get('name', sys.argv[1]).replace(' ', '-'), w, h, p.get('power', -1 if any(t['block'] == 'power-node' for t in p['tiles']) else 0))
for t in p['tiles']:
    if not inside(t['x'], t['y']): continue
    to = [t['to'][0] - x0, t['to'][1] - y0] if t.get('to') else ['-', '-']
    links = [f'{a - x0}:{b - y0}' for a, b in t.get('links', []) if inside(a, b)]
    print('T', t['block'], t['x'] - x0, t['y'] - y0, t.get('rot', 0), t.get('item') or '-', *to, ';'.join(links) or '-')
ports = b['ports'] if b and 'ports' in b else p.get('inlets', [])
for i in ports: print('I', i.get('item') or i['liquid'], int('liquid' in i), *inward(i['x'], i['y'], i['from']), i['from'], i['rate'])
outs = p.get('outlets', [])
for o in outs: print('O', o.get('item', product), 0, *inward(o['x'], o['y'], o['side']), o['side'], p.get('want', 0) / len(outs))
