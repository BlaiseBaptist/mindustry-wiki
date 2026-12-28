#!/usr/bin/env python3
"""Reads the prints that `shared-blocks ... --sim` marks RUNS and checks the flow
fact `touches` of model/SharedSize.bend on each drawing (k smelters, one node).
usage: touch_runs.py OUTPUT"""
import json, re, sys
text = open(sys.argv[1]).read(); dec = json.JSONDecoder(); seen = {}; n = 0
for m in re.finditer(r'RUNS [^{]*', text):
    try: p, _ = dec.raw_decode(text, m.end())
    except ValueError: continue  # cut off by the time limit
    n += 1
    size = lambda b: 2 if 'smelter' in b[0] else 1
    ts = [(t.get('block') or t.get('b'), t['x'], t['y']) for t in p['tiles']]
    sm = tuple(sorted((x, y) for b, x, y in ts if 'smelter' in b)); nd = tuple((x, y) for b, x, y in ts if 'node' in b)
    w = max(x + size((b,)) for b, x, y in ts); h = max(y + size((b,)) for b, x, y in ts)
    seen[(w, h, sm, nd)] = seen.get((w, h, sm, nd), 0) + 1
bad = 0
for (w, h, sm, nd) in seen:
    own = {(x + a, y + b) for x, y in sm for a in (0, 1) for b in (0, 1)}
    for v in nd:
        free = {(x, y) for x in range(w) for y in range(h)} - own - {v}
        near = lambda c: {(c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1)} & free
        for x, y in sm:
            r = set().union(*(near((x + a, y + b)) for a in (0, 1) for b in (0, 1)))
            if not r or (len(r) == 1 and not near(next(iter(r)))): bad += 1
print(f'{n} prints that run, {len(seen)} drawings, {bad} smelters without the flow fact')
