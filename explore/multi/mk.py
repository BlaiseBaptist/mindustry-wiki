#!/usr/bin/env python3
"""Prints in short form: `mk.py NAME...` writes tests/fixtures/banks/multi/NAME.json (all without a name).
A tile: block, x, y, rotation (0 east, 1 north, 2 west, 3 south), item or None, bridge end or None."""
import json, os, sys
S = {'e': 'east', 'n': 'north', 'w': 'west', 's': 'south'}
MP, CR, N, SO, IS = 'multi-press', 'silicon-crucible', 'power-node', 'sorter', 'inverted-sorter'
P = {}
def add(name, tiles, inlets, outlets, want=None, links=None):
    ts = []
    big = [t for t in tiles if t[0] in (MP, CR)]
    nodes = []
    for t in tiles:
        b, x, y, r, item, to = (list(t) + [0, None, None])[:6] if len(t) < 6 and len(t) != 4 and len(t) != 5 else (list(t) + [None, None])[:6]
        d = {'block': b, 'x': x, 'y': y, 'rot': r}
        if item: d['item'] = item
        if to: d['to'] = to
        if b.startswith('power-node'):
            d['links'] = links or [[m[1] + 1, m[2] + 1] for m in big]
            nodes.append([x, y])
        ts.append(d)
    j = {'name': name, 'tiles': ts,
         'inlets': [{'item': i, 'x': x, 'y': y, 'from': S[f], 'rate': q} for i, x, y, f, q in inlets],
         'outlets': [{'x': x, 'y': y, 'side': S[f]} for x, y, f in outlets], 'nodes': nodes}
    if want: j['want'] = want
    P[name] = j

C1, S1, Y1 = 2.6666666667, 4.0, 0.6666666667
add("crucible-k1-3x4", [(CR, 0, 0), (SO, 0, 3, 0, 'coal'), (N, 1, 3), (SO, 2, 3, 0, 'sand')],
    [('coal', 0, 3, 'n', C1), ('sand', 2, 3, 'n', S1), ('pyratite', 2, 3, 'e', Y1)], [(0, 3, 'w')], 4.5)
add('press-k1-3x4', [(MP, 0, 0), (SO, 0, 3, 0, 'coal'), (N, 1, 3), ('conduit', 2, 3, 3)],
    [('coal', 0, 3, 'n', 6), ('water', 2, 3, 'n', 6.5)], [(0, 3, 'w')])

if __name__ == '__main__':
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../tests/fixtures/banks/multi')
    for n in sys.argv[1:] or P:
        j = P[n]
        body = lambda k: ',\n    '.join(json.dumps(t) for t in j[k])
        s = '{\n  "name": "%s",\n' % n + ''.join('  "%s": [\n    %s\n  ],\n' % (k, body(k)) for k in ('tiles', 'inlets', 'outlets'))
        s += '  "nodes": %s%s\n}\n' % (json.dumps(j['nodes']), ',\n  "want": %s' % j['want'] if 'want' in j else '')
        open(os.path.join(here, n + '.json'), 'w').write(s)
