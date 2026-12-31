"""Tests what model/GenGifts.bend takes for granted: a maker's liquid gets to the makers beside it and behind pipes.
tries.py GIFTS COUNT SEED: random prints of givers (spore presses or melters) and drinkers (coal centrifuges or separators) with pipes
between them, run by GIFTS (the program of this folder). Each giver gets items for a part of what is needed, drawn at random
or as uneven as can be. If the law calls the print fair, it has to keep its pace for every such part."""
import json, random, subprocess, sys
from fractions import Fraction as Q
from itertools import combinations
DIR = [(1, 0), (0, 1), (-1, 0), (0, -1)]
# giver: name, size, item, units a second, items a second; drinker: name, units a second, crafts a second
KINDS = [(('spore-press', 2, 'spore-pod', 18, 3), ('coal-centrifuge', 6, 2)), (('melter', 1, 'scrap', 12, 6), ('separator', 4, Q(12, 7)))]
def make(rnd):
    (g, gs, item, gives, eats), (d, takes, crafts) = rnd.choice(KINDS)
    gap = rnd.choice([0, 0, 1, 1, 2, 3]); W = rnd.randint(4, 11); top = 1 + gs + gap; at = {}; tiles = []
    def put(b, x, y, size=1, rot=0):
        cells = [(x + i, y + j) for i in range(size) for j in range(size)]
        if any(c in at or c[0] >= W for c in cells): return False
        for c in cells: at[c] = len(tiles)
        tiles.append(dict(block=b, x=x, y=y, rot=rot, size=size)); return True
    inlets, outlets = [], []
    x = rnd.randint(0, 1)
    while x + gs <= W and len(inlets) < 4:
        if put(g, x, 1, gs): put('titanium-conveyor', x, 0, 1, 1); inlets.append(x)
        x += gs + rnd.choice([0, 0, 1, 2, 3])
    x = rnd.randint(0, 2)
    while x + 2 <= W and len(outlets) < 5:
        if put(d, x, top, 2): put('conveyor', x, top + 2, 1, 1); outlets.append(x)
        x += 2 + rnd.choice([0, 0, 1, 2])
    for y in range(1, top + 2):
        for x in range(W):
            if (x, y) not in at and rnd.random() < .7: put(rnd.choice(['liquid-router', 'liquid-router', 'conduit']), x, y, 1, rnd.randrange(4))
    return tiles, at, W, inlets, outlets, top, item, gives, eats, takes, crafts, g, d
def reach(tiles, at, s, d):
    seen, todo, got = {s}, [s], set()
    while todo:
        t = tiles[todo.pop()]; n = t['size']
        if t['block'] == 'conduit': ways = [(t['x'] + DIR[t['rot']][0], t['y'] + DIR[t['rot']][1], t['rot'])]
        else: ways = [w for k in range(n) for w in ((t['x'] + n, t['y'] + k, 0), (t['x'] + k, t['y'] + n, 1), (t['x'] - 1, t['y'] + k, 2), (t['x'] + k, t['y'] - 1, 3))]
        for x, y, r in ways:
            j = at.get((x, y))
            if j is None:
                if t['block'] == 'conduit': return None
                continue
            b = tiles[j]['block']
            if b == d: got.add(j)
            elif j not in seen and (b == 'liquid-router' or b == 'conduit' and r != (tiles[j]['rot'] + 2) % 4): seen.add(j); todo.append(j)
    return got
def fair(rows, gives, takes, need):  # rows: for each drinker, which givers reach it (GenGifts.fair)
    n = len(rows)
    return all(need <= takes * (n - k) or gives * (len(rows[0]) - sum(any(rows[i][j] for i in S) for j in range(len(rows[0])))) <= takes * (n - k)
               for k in range(n + 1) for S in combinations(range(n), k))
def one(rnd):
    tiles, at, W, inlets, outlets, top, item, gives, eats, takes, crafts, g, d = make(rnd)
    gs = [i for i, t in enumerate(tiles) if t['block'] == g]; ds = [i for i, t in enumerate(tiles) if t['block'] == d]
    if not gs or not ds: return None
    gets = [reach(tiles, at, i, d) for i in gs]
    if None in gets or any(not any(m in r for r in gets) for m in ds): return None
    need = min(gives * len(gs), takes * len(ds)) * rnd.choice([Q(1), Q(1), Q(9, 10), Q(1, 2)])
    rows = [[m in r for r in gets] for m in ds]
    left, parts = need, [Q(0)] * len(gs)
    if rnd.random() < .7:  # as uneven as can be
        for i in rnd.sample(range(len(gs)), len(gs)): parts[i] = min(left, Q(gives)); left -= parts[i]
    else: parts = [need / len(gs)] * len(gs)
    node = dict(block='power-node-large', x=W + 1, y=3, rot=0, links=[[tiles[i]['x'], tiles[i]['y']] for i in gs + ds])
    out = [{k: v for k, v in t.items() if k != 'size'} for t in tiles] + [node]
    makers = [i for i, t in enumerate(tiles) if t['block'] in (g, d)]
    p = dict(name='gifts', tiles=out, inlets=[{'item': item, 'x': tiles[i]['x'], 'y': 0, 'from': 'south', 'rate': float(q * eats / gives)} for i, q in zip(gs, parts) if q],
             outlets=[dict(x=x, y=top + 2, side='north') for x in outlets], nodes=[[W + 1, 3]], want=1, drinkers=[makers.index(i) for i in ds], crafts=float(need / takes * crafts))
    return p, fair(rows, gives, takes, need), len(gs), len(ds), sum(t['block'] in ('liquid-router', 'conduit') for t in tiles)
def main():
    rnd = random.Random(int(sys.argv[3])); got = [r for r in (one(rnd) for _ in range(int(sys.argv[2]))) if r]
    res = subprocess.run([sys.argv[1]], input='\n'.join(json.dumps(r[0]) for r in got), capture_output=True, text=True)
    lines = [tuple(map(float, l.split())) for l in res.stdout.splitlines()]
    assert len(lines) == len(got), res.stderr[-600:]
    bad = [(l, r) for l, r in zip(lines, got) if max(l) > 6]
    print(f'{len(got)} prints, {sum(r[1] for r in got)} of them fair ({sum(r[1] and r[2] > 1 for r in got)} with several givers); behind: {sum(r[1] for _, r in bad)} of the fair ones, {sum(not r[1] for _, r in bad)} of the others')
    print('the most crafts a fair one fell behind in 2000 seconds, and in 1000 seconds after a stop:', max(l[0] for l, r in zip(lines, got) if r[1]), max(l[1] for l, r in zip(lines, got) if r[1]))
    for l, r in [b for b in bad if b[1][1]][:3]: print(l, r[1:], json.dumps(r[0]))
if __name__ == '__main__': main()
