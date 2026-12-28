"""Config lines (fast/src/print.rs) -> tests/fixtures/banks JSON.  python3 tojson.py NAME OUT < line"""
import json, sys
from fractions import Fraction
SIDES = ['east', 'north', 'west', 'south']


def todict(line, name):
    grid, inl, fast, order = line.strip().split('|')
    rows = grid.split('/'); h, w = len(rows), len(rows[0]); bl = []
    for y in range(h):
        for x in range(w):
            c = rows[h - 1 - y][x]
            if c in '>^<vSN': bl.append((c, x, y))
    S = [(x, y) for c, x, y in bl if c == 'S']; N = [(x, y) for c, x, y in bl if c == 'N']
    links = {n: [] for n in N}
    for s in S:
        cells = {(s[0] + a, s[1] + b) for a in (0, 1) for b in (0, 1)}
        if any(abs(n[0] - a) + abs(n[1] - b) == 1 for n in N for a, b in cells): continue
        near = lambda n: max(0, 2 * s[0] - 2 * n[0] - 1, 2 * n[0] + 1 - 2 * s[0] - 4) ** 2 + max(0, 2 * s[1] - 2 * n[1] - 1, 2 * n[1] + 1 - 2 * s[1] - 4) ** 2
        n = next(n for n in sorted(N, key=near) if near(n) < 144 and len(links[n]) < 8)
        links[n].append(list(s))
    for a, b in zip(N, N[1:]): links[a].append(list(b)); links[b].append(list(a))
    tiles, outs = [], []
    for i in map(int, order.split(',')):
        c, x, y = bl[i]
        if c == 'S': tiles.append(dict(block='silicon-smelter', x=x, y=y, rot=0))
        elif c == 'N': tiles.append(dict(block='power-node', x=x, y=y, rot=0, links=links[x, y]))
        else:
            d = '>^<v'.index(c)
            tiles.append(dict(block='titanium-conveyor' if fast[i] == '1' else 'conveyor', x=x, y=y, rot=d))
            if not (0 <= x + (1, 0, -1, 0)[d] < w and 0 <= y + (0, 1, 0, -1)[d] < h): outs.append(dict(x=x, y=y, side=SIDES[d]))
    ins = []
    for e in inl.split(';'):
        x, y, d, it, r = e.split(',')
        r = float(Fraction(r) * 60)
        ins.append(dict(item=['coal', 'sand'][int(it)], x=int(x), y=int(y), **{'from': SIDES[int(d)]}, rate=int(r) if r == int(r) else r))
    return dict(name=name, tiles=tiles, inlets=ins, outlets=outs, nodes=[list(N[0])], want=1.5 * len(S))


if __name__ == '__main__':
    json.dump(todict(sys.stdin.readline(), sys.argv[1]), open(sys.argv[2], 'w'), indent=1)
