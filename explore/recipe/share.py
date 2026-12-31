"""Tests what model/GenSprings.bend takes for granted: water is shared out as well as any way of sharing can.
share.py SIM2 COUNT SEED: random prints of cultivators with extractors, liquid routers and conduits, run in explore/sim2,
against the largest flow. Prints every print that makes less than the flow allows, by more than a craft."""
import json, random, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from fractions import Fraction as Q
from itertools import combinations
sim, count, seed = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
SECONDS = sys.argv[4] if len(sys.argv) > 4 else '4000'  # the pipes have to fill first
DIR = [(1, 0), (0, 1), (-1, 0), (0, -1)]
def make(rnd):
    m = rnd.choice([1, 1, 2, 2, 3, 4]); at = {}; tiles = []; W = 2 * m + rnd.randint(2, 6); H = 8
    def put(b, x, y, size=1, rot=0):
        cells = [(x + i, y + j) for i in range(size) for j in range(size)]
        if any(c in at or c[0] >= W or c[1] >= H for c in cells): return False
        for c in cells: at[c] = len(tiles)
        tiles.append(dict(block=b, x=x, y=y, rot=rot, size=size)); return True
    x = 0
    for _ in range(m):
        x += rnd.randint(0, 1) if x + 2 * m < W else 0
        if put('cultivator', x, 1, 2): put('conveyor', x, 0, 1, 3); x += 2
    for _ in range(rnd.randint(1, 14)): put('water-extractor', rnd.randrange(W), rnd.randint(1, H - 2), 2)
    for y in range(1, H - 1):
        for x in range(W):
            if rnd.random() < .55: put(rnd.choice(['liquid-router', 'liquid-router', 'conduit']), x, y, 1, rnd.randrange(4))
    return tiles, at, W, H
def reach(tiles, at, s):  # the cultivators that water from tile s gets to; None: it pours on the ground
    seen, todo, got = {s}, [s], set()
    while todo:
        i = todo.pop(); t = tiles[i]; n = t['size']; ways = []
        if t['block'] == 'conduit': ways = [(t['x'] + DIR[t['rot']][0], t['y'] + DIR[t['rot']][1], t['rot'])]
        else: ways = [w for k in range(n) for w in ((t['x'] + n, t['y'] + k, 0), (t['x'] + k, t['y'] + n, 1), (t['x'] - 1, t['y'] + k, 2), (t['x'] + k, t['y'] - 1, 3))]
        for x, y, d in ways:
            j = at.get((x, y))
            if j is None:
                if t['block'] == 'conduit': return None
                continue
            b = tiles[j]['block']
            if b == 'cultivator': got.add(j)
            elif j not in seen and (b == 'liquid-router' or b == 'conduit' and d != (tiles[j]['rot'] + 2) % 4): seen.add(j); todo.append(j)
    return got
def one(k):
    rnd = random.Random(seed * 100000 + k); tiles, at, W, H = make(rnd)
    makers = [i for i, t in enumerate(tiles) if t['block'] == 'cultivator']; wells = [i for i, t in enumerate(tiles) if t['block'] == 'water-extractor']
    gets = [reach(tiles, at, w) for w in wells]
    if not wells or None in gets or any(not any(m in g for g in gets) for m in makers): return None
    best = min(Q(33, 5) * sum(1 for g in gets if g & set(S)) + 18 * (len(makers) - n) for n in range(len(makers) + 1) for S in combinations(makers, n))
    node = dict(block='power-node-large', x=W + 1, y=2, rot=0, links=[[tiles[i]['x'], tiles[i]['y']] for i in makers + wells])
    out = [{k: v for k, v in t.items() if k != 'size'} for t in tiles] + [node]
    print_ = dict(name=f'share{k}', tiles=out, inlets=[], outlets=[dict(x=t['x'], y=0, side='south') for t in tiles if t['block'] == 'conveyor'], nodes=[[W + 1, 2]], want=float(best / 30))
    with tempfile.NamedTemporaryFile('w', suffix='.json') as f:
        json.dump(print_, f); f.flush()
        text = subprocess.run([sim, 'run', '--timing', 'float', '--seconds', SECONDS, f.name], capture_output=True, text=True).stdout
    r = re.search(r'([\d.]+) silicon/s', text)
    return (k, float(best / 30), float(r.group(1)) if r else None, sum(t['block'] in ('liquid-router', 'conduit') for t in tiles), (best < 18 * len(makers), Q(33, 5) * sum(1 for g in gets if g) > best), print_, text[:300])
with ThreadPoolExecutor(4) as pool: got = [r for r in pool.map(one, range(count)) if r]
short = [r for r in got if r[2] is None or r[2] < r[1] - 2.1 / float(SECONDS)]  # one craft in the half that is measured
print(f'{len(got)} prints, {sum(r[4][0] for r in got)} of them short of water, {sum(all(r[4]) for r in got)} of these with water left over elsewhere, {len(short)} make less than the flow allows')
for r in sorted(short, key=lambda r: (r[2] or 0) / r[1])[:8]: print(r[0], 'flow', round(r[1], 4), 'made', r[2], 'pipes', r[3], '' if r[2] is not None else r[6])
