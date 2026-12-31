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
            d['links'] = (links[len(nodes)] if links and isinstance(links[0][0], list) else links) or [[m[1] + 1, m[2] + 1] for m in big]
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

U, AR, TI = 'unloader', 'armored-conveyor', 'titanium-conveyor'
# An unloader without a setting between two crucibles shares out all three inputs.
add('crucible-k3-9x4', [(CR, 0, 0), (CR, 3, 1), (CR, 6, 0), (TI, 0, 3, 1), (AR, 1, 3, 3), (U, 2, 3), (AR, 3, 0, 1), (AR, 4, 0, 1), (U, 5, 0), (TI, 6, 3, 1), (TI, 7, 3, 1), (N, 8, 3)],
    [('sand', 3, 0, 's', 11), ('coal', 4, 0, 's', 7.3333333334), ('pyratite', 1, 3, 'n', 1.8333333334)], [(0, 3, 'n'), (6, 3, 'n'), (7, 3, 'n')], 14.6666)
add('press-k2-6x4', [(MP, 0, 0), (MP, 3, 1), ('liquid-router', 3, 0), ('conveyor', 4, 0, 3), ('conveyor', 0, 3, 1), (N, 1, 3), ('overflow-gate', 2, 3)],
    [('coal', 2, 3, 'n', 11), ('water', 3, 0, 's', 13)], [(0, 3, 'n'), (4, 0, 's')], 7.3333)

PH = 'phase-conveyor'
add('crucible-k3-10x4', [(CR, 0, 0), (CR, 3, 1), (CR, 6, 0), (TI, 0, 3, 1), (AR, 1, 3, 3), (U, 2, 3), (TI, 3, 0, 3), (AR, 4, 0, 1), (U, 5, 0), (PH, 6, 3), (TI, 7, 3, 1), (N, 8, 3), (PH, 9, 3, 0, None, [6, 3])],
    [('sand', 9, 3, 'n', 12), ('coal', 4, 0, 's', 8), ('pyratite', 1, 3, 'n', 2)], [(0, 3, 'n'), (3, 0, 's'), (7, 3, 'n')], 16, [[1, 1], [4, 2], [7, 1], [6, 3], [9, 3]])
add('press-k3-10x4', [(MP, 0, 0), (MP, 3, 1), (MP, 6, 0), (TI, 0, 3, 1), (U, 2, 3, 0, 'coal'), ('phase-conduit', 3, 0), (TI, 4, 0, 3), (PH, 6, 3), (TI, 7, 3, 1), (N, 8, 3), ('phase-conduit', 9, 0, 0, None, [3, 0]), ('liquid-router', 9, 1), (PH, 9, 3, 0, None, [6, 3])],
    [('coal', 9, 3, 'n', 18), ('water', 9, 1, 'e', 20)], [(0, 3, 'n'), (4, 0, 's'), (7, 3, 'n')], 12, [[1, 1], [4, 2], [7, 1], [6, 3], [9, 3], [9, 0], [3, 0]])
# The end of a phase conveyor gives nothing back in the direction it comes from, so sand ends above the third crucible.
add('crucible-k4-13x4', [(CR, 0, 0), (CR, 3, 1), (CR, 6, 0), (CR, 9, 1), (TI, 0, 3, 1), (N, 1, 3), (U, 2, 3), (TI, 3, 0, 3), (AR, 4, 0, 1), (U, 5, 0), (PH, 6, 3), (AR, 7, 3, 3), (U, 8, 3), (TI, 9, 0, 3), (TI, 10, 0, 3), (N, 12, 1), (PH, 12, 3, 0, None, [6, 3])],
    [('sand', 12, 3, 'e', 16), ('coal', 4, 0, 's', 10.6666666667), ('pyratite', 7, 3, 'n', 2.6666666667)], [(0, 3, 'n'), (3, 0, 's'), (9, 0, 's'), (10, 0, 's')], 21.3333, [[[1, 1], [4, 2], [7, 1]], [[7, 1], [10, 2], [6, 3], [12, 3]]])

if __name__ == '__main__':
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../tests/fixtures/banks/multi')
    for n in sys.argv[1:] or P:
        j = P[n]
        body = lambda k: ',\n    '.join(json.dumps(t) for t in j[k])
        s = '{\n  "name": "%s",\n' % n + ''.join('  "%s": [\n    %s\n  ],\n' % (k, body(k)) for k in ('tiles', 'inlets', 'outlets'))
        s += '  "nodes": %s%s\n}\n' % (json.dumps(j['nodes']), ',\n  "want": %s' % j['want'] if 'want' in j else '')
        open(os.path.join(here, n + '.json'), 'w').write(s)
