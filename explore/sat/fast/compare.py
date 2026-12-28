"""Compares the Rust simulator with ../sim.py (itself checked against the kernel trace by
../check_trace.py): the full state after every tick, hashed, on configs from stdin."""
import os, subprocess, sys
from fractions import Fraction
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..'))
import sim
TICKS = int(sys.argv[1])
IT = {'c': 0, 'a': 1, 's': 2}


def digest(line, timing):
    grid, inl, fast, order = line.strip().split('|')
    rows = [r.strip() for r in grid.split('/')]
    h, w = len(rows), len(rows[0])
    blocks = []
    for y in range(h):
        for x in range(w):
            c = rows[h - 1 - y][x]
            if c in '>^<v': blocks.append(('B', x, y, '>^<v'.index(c)))
            elif c == 'S': blocks.append(('smelter', x, y, 0))
            elif c == 'N': blocks.append(('node', x, y, 0))
    order = [int(o) for o in order.split(',')]
    tiles = [((['conveyor', 'titanium'][fast[i] == '1'],) + blocks[i][1:]) if blocks[i][0] == 'B' else blocks[i] for i in order]
    pos = {(t[1], t[2]): i for i, t in enumerate(tiles)}
    feeds = []
    for e in inl.split(';'):
        x, y, d, item, r = e.split(',')
        i = pos[int(x), int(y)]
        feeds.append((i, 'ca'[int(item)], Fraction(r), (int(d) + 2) % 4 != tiles[i][3]))
    m = sim.Machine(tiles, feeds, timing=timing)
    st, H, sold = m.start(), 0, 0
    def mix(v):
        nonlocal H
        H = ((H * 1000003) ^ v) & 0xffffffffffff
    # the Rust side does not reduce the fractions, levels are compared as multiples
    scale = [int(e.split('/')[1]) // Fraction(e.split(',')[4]).denominator for e in inl.split(';')]
    for _ in range(TICKS):
        try:
            s, _t = m.tick(st)
        except sim.Fault:
            mix(999); break
        sold += s
        for c in st['cells']:
            if c[0] == 'belt':
                mix(len(c[1]))
                for a, p in c[1]: mix(IT[a]); mix(p)
                mix(c[2]); mix(c[3])
            elif c[0] == 'smelt':
                for v in c[1:]: mix(v)
        for o in st['order']: mix(o)
        for v, z in zip(st['levels'], scale): mix(v * z)
        mix(sold)
    return H, sold


lines = [l for l in sys.stdin if l.strip()]
bad = 0
for timing in ('float', 'nominal', 'drift'):
    out = subprocess.run([os.path.join(HERE, 'target/release/trace'), timing, str(TICKS)], input=''.join(lines),
                         capture_output=True, text=True, check=True).stdout.split('\n')
    for l, o in zip(lines, out):
        if o.split()[0] != str(digest(l, timing)[0]): bad += 1; print('DIFFERENT', timing, l)
print('%d configs x 3 timings x %d ticks, %d different' % (len(lines), TICKS, bad))
