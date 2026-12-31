#!/usr/bin/env python3
"""The prints of a file (one JSON object a line) in frame F: 1 left and right swapped, 2 x and y swapped, 3 the first and then the second. usage: frames.py IN F > OUT"""
import json, sys
f = int(sys.argv[2]); C = ['east', 'north', 'west', 'south']
def way(d):
    if f & 1 and d % 2 == 0: d = 2 - d
    return {0: 1, 1: 0, 2: 3, 3: 2}[d] if f & 2 else d
for l in open(sys.argv[1]):
    p = json.loads(l); size = {(t['x'], t['y']): 2 if t['block'] == 'silicon-smelter' else 1 for t in p['tiles']}
    def at(x, y):
        x = 11 - size[x, y] - x if f & 1 else x
        return [y, x] if f & 2 else [x, y]
    for t in p['tiles']:
        for k in ('to', 'link'):
            if k in t: t[k] = at(*t[k])
        if 'links' in t: t['links'] = [at(*q) for q in t['links']]
    for q in p['inlets'] + p['outlets']:
        k = 'from' if 'from' in q else 'side'; q[k] = C[way(C.index(q[k]))]; q['x'], q['y'] = at(q['x'], q['y'])
    p['nodes'] = [at(*q) for q in p['nodes']]; new = [at(t['x'], t['y']) for t in p['tiles']]
    for t, (x, y) in zip(p['tiles'], new): t['x'], t['y'] = x, y
    print(json.dumps(p))
