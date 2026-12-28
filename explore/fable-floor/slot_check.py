#!/usr/bin/env python3
"""Brute-force check of the geometric step of model/FloorTight.bend.

Claim (Tap => Slot). In a print whose blocks do not overlap, let s be a
smelter of the print and t a belt of the print that leads out of the tight
box (sink(t) = Out) with s behind or beside it. Then some belt T of the
print leads out of the box and s covers one of the two cells diagonally
behind T.

The definitions repeat those of FloorTight.bend (sink, exits, taps, slots). The
script tries random prints on small grids and reports any counterexample.
It is evidence, not proof; the proof is `slotted` in FloorTight.bend.
"""
import random
import sys

E, N, W, S = 0, 1, 2, 3
STEP = {E: (1, 0), N: (0, 1), W: (-1, 0), S: (0, -1)}
BACK = {E: W, N: S, W: E, S: N}
LEFT = {E: N, N: W, W: S, S: E}
RIGHT = {r: BACK[LEFT[r]] for r in STEP}


def cells(t):
    kind, x, y, _ = t
    n = 2 if kind == 'smelter' else 1
    return {(x + i, y + j) for i in range(n) for j in range(n)}


def box(ps):
    xs = [c[0] for t in ps for c in cells(t)]
    ys = [c[1] for t in ps for c in cells(t)]
    return min(xs), max(xs) + 1, min(ys), max(ys) + 1


def find(ps, c):
    for t in ps:
        if c in cells(t):
            return t
    return None


def exits(ps, t):
    lx, hx, ly, hy = box(ps)
    _, x, y, r = t
    return {E: hx <= x + 1, N: hy <= y + 1, W: x <= lx, S: y <= ly}[r]


def sink(ps, t):
    for _ in range(len(ps)):
        if exits(ps, t):
            return 'out'
        _, x, y, r = t
        c = (x + STEP[r][0], y + STEP[r][1])
        u = find(ps, c)
        if u is None or u[0] == 'node':
            return 'stuck'
        if u[0] == 'smelter':
            return ('into', c)
        if u[3] == BACK[r]:
            return 'stuck'
        t = u
    return 'stuck'


def add(c, *rs):
    x, y = c
    for r in rs:
        x, y = x + STEP[r][0], y + STEP[r][1]
    return (x, y)


def taps(t):
    c, r = (t[1], t[2]), t[3]
    return [add(c, BACK[r]), add(c, LEFT[r]), add(c, RIGHT[r])]


def slots(t):
    c, r = (t[1], t[2]), t[3]
    return [add(c, BACK[r], LEFT[r]), add(c, BACK[r], RIGHT[r])]


def random_print(rng, w, h, tries):
    ps, used = [], set()
    for _ in range(tries):
        kind = rng.choice(['smelter', 'belt', 'belt', 'belt', 'node'])
        t = (kind, rng.randrange(w), rng.randrange(h), rng.randrange(4))
        cs = cells(t)
        if cs & used or any(c[0] >= w or c[1] >= h for c in cs):
            continue
        used |= cs
        ps.append(t)
    return ps


def check(ps):
    outs = [t for t in ps if t[0] == 'belt' and sink(ps, t) == 'out']
    bad = 0
    for s in ps:
        if s[0] != 'smelter':
            continue
        cs = cells(s)
        tapped = any(c in cs for t in outs for c in taps(t))
        slotted = any(c in cs for t in outs for c in slots(t))
        if tapped and not slotted:
            bad += 1
    return bad, len(outs)


def main():
    rng = random.Random(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
    rounds = int(sys.argv[2]) if len(sys.argv) > 2 else 200000
    seen = tapped = 0
    for _ in range(rounds):
        w, h = rng.randrange(2, 7), rng.randrange(2, 7)
        ps = random_print(rng, w, h, rng.randrange(2, 30))
        if not ps:
            continue
        bad, outs = check(ps)
        seen += 1
        tapped += outs > 0
        if bad:
            print('COUNTEREXAMPLE', ps)
            return 1
    print(f'{seen} prints, {tapped} with a belt that leads out, no counterexample')
    return 0


if __name__ == '__main__':
    sys.exit(main())
