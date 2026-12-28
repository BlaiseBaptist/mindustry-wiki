#!/usr/bin/env python3
"""real.py THIN FILE...: does the automaton take prints that run in the real game?
Each block becomes the kind of tile that covers it; the print is also tried turned by 90 degrees."""
import json, re, subprocess, sys, tempfile

def grid(path):
    d = json.load(open(path))
    size = {'silicon-smelter': 2, 'distributor': 2, 'mass-driver': 3}
    # an outlet names the print's own block in some files, the block outside in others
    own = {(t['x'] + dx, t['y'] + dy) for t in d['tiles'] if not t.get('outside') for dx in range(size.get(t['block'], 1)) for dy in range(size.get(t['block'], 1))}
    into = {'south': (0, 1), 'north': (0, -1), 'west': (1, 0), 'east': (-1, 0)}
    out = {(o['x'], o['y']) if (o['x'], o['y']) in own else (o['x'] + into[o['side']][0], o['y'] + into[o['side']][1]) for o in d['outlets']}
    cell, k = {}, 0
    for t in d['tiles']:
        if t.get('outside'):
            continue
        b, n = t['block'], size.get(t['block'], 1)
        k += b == 'silicon-smelter'
        linked = bool(t.get('link') or t.get('to') or t.get('links')) and 'node' not in b
        for dx in range(n):
            for dy in range(n):
                p = (t['x'] + dx, t['y'] + dy)
                kind = 'S' if b == 'silicon-smelter' else 'I' if b == 'power-node' else 'U' if b == 'unloader' else \
                    ('B' if linked else 'E') if b in ('bridge-conveyor', 'phase-conveyor') else 'M'
                cell[p] = 'O' if p in out and kind != 'S' else kind
    xs, ys = [p[0] for p in cell], [p[1] for p in cell]
    w, h = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
    m = [[cell.get((x + min(xs), y + min(ys)), 'I') for y in range(h)] for x in range(w)]
    return m, k

def smelters(m):
    """the lower left cell of a smelter is S, the others s"""
    m = [c[:] for c in m]
    for x in range(len(m)):
        for y in range(len(m[0])):
            if m[x][y] == 'S':
                m[x + 1][y] = m[x][y + 1] = m[x + 1][y + 1] = 's'
    return m

for path in sys.argv[2:]:
    m, k = grid(path)
    for turned in (False, True):
        g = [list(r) for r in zip(*m)] if turned else m
        if len(g[0]) > 6:
            continue
        with tempfile.NamedTemporaryFile('w', suffix='.txt') as f:
            f.write('\n'.join(''.join(c) for c in smelters(g)) + '\n')
            f.flush()
            r = subprocess.run([sys.argv[1], 'accept', str(len(g[0])), str(k), f.name], capture_output=True, text=True, timeout=50)
        print(path.split('/')[-1], f'k={k} {len(g)}x{len(g[0])}', r.stdout.split(': ')[-1].strip() or r.stderr[-200:])
