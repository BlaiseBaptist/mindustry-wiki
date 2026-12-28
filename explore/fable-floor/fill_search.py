#!/usr/bin/env python3
"""Search for prints that meet the arguments of FloorTight.floor at a given size.

usage: fill_search.py WIDTH HEIGHT K [LIMIT] [apart]

It places K smelters in a WIDTH x HEIGHT box, fills other cells with belts,
one node or nothing, and keeps the prints where every smelter is the end of
two belts (fed), is behind or beside a belt that leads out (tapped), and at
least one node exists (lit is then met by listing links; laser range is not
checked). It is stricter than `fed` in one way: the two belts must be inlets,
that is, stand on the edge of the box with an outer side that is not their
front, because coal and sand are different inlets (P3). These are static
conditions only: a print found here need not run in the game. With `apart`
the two inlets must also reach the smelter through different last belts, so
coal and sand never share a belt (prints that merge them jam in the game).
"""
import itertools
import sys

E, N, W, S = 0, 1, 2, 3
STEP = {E: (1, 0), N: (0, 1), W: (-1, 0), S: (0, -1)}
BACK = {E: W, N: S, W: E, S: N}
NAME = {E: '>', N: '^', W: '<', S: 'v'}


def doors_fit(combo, owner, free, k):
    """With `apart`, 2k different free cells must each touch their smelter,
    two per smelter. A quick matching test that skips hopeless placements."""
    free = set(free)
    near = []
    for n in range(k):
        mine = set()
        for c, o in owner.items():
            if o == n:
                for dx, dy in STEP.values():
                    d = (c[0] + dx, c[1] + dy)
                    if d in free:
                        mine.add(d)
        near += [mine, mine]
    match = {}

    def place(i, seen):
        for c in near[i]:
            if c not in seen:
                seen.add(c)
                if c not in match or place(match[c], seen):
                    match[c] = i
                    return True
        return False

    return all(place(i, set()) for i in range(2 * k))


def search(width, height, k, limit, apart=False):
    cells = [(x, y) for y in range(height) for x in range(width)]
    spots = [(x, y) for y in range(height - 1) for x in range(width - 1)]
    found = 0
    for combo in itertools.combinations(spots, k):
        owner = {}
        ok = True
        for n, (x, y) in enumerate(combo):
            for c in ((x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)):
                if c in owner:
                    ok = False
                owner[c] = n
        if not ok:
            continue
        free = [c for c in cells if c not in owner]
        if apart and not doors_fit(combo, owner, free, k):
            continue
        # the tight box must be the whole box
        grid = {}
        last = [None]

        def target(c, r):
            return (c[0] + STEP[r][0], c[1] + STEP[r][1])

        def inside(c):
            return 0 <= c[0] < width and 0 <= c[1] < height

        def sink(c):
            for _ in range(len(free) + 1):
                r = grid[c]
                d = target(c, r)
                if not inside(d):
                    return 'out'
                if d in owner:
                    last[0] = c
                    return owner[d]
                v = grid.get(d)
                if v is None or v == 'n' or v == BACK[r]:
                    return None
                c = d
            return None

        def check():
            nonlocal found
            if 'n' not in grid.values():
                return
            fed = [0] * k
            doors = [set() for _ in range(k)]
            tapped = [False] * k
            for c in free:
                v = grid.get(c)
                if v is None or v == 'n':
                    continue
                e = sink(c)
                if e is None:
                    return
                if e == 'out':
                    for r in STEP:
                        if r != v and target(c, r) in owner:
                            tapped[owner[target(c, r)]] = True
                elif any(r != v and not inside(target(c, r)) for r in STEP):
                    fed[e] += 1
                    doors[e].add(last[0])
            if apart and min(len(d) for d in doors) < 2:
                return
            if min(fed) >= 2 and all(tapped):
                # every row and column of the box must be used
                used = set(owner) | {c for c in free if grid.get(c) is not None}
                if {c[0] for c in used} == set(range(width)) and \
                        {c[1] for c in used} == set(range(height)):
                    found += 1
                    show(combo)

        def show(combo):
            print('smelters at', combo)
            for y in reversed(range(height)):
                row = ''
                for x in range(width):
                    c = (x, y)
                    if c in owner:
                        row += 'ABCDEFGH'[owner[c]]
                    else:
                        v = grid.get(c)
                        row += '.' if v is None else ('n' if v == 'n' else NAME[v])
                print('  ' + row)

        need = width * height - 4 * k - (2 * k + (k + 1) // 2 + 1)  # cells that may stay empty

        def fill(i, empties, nodes):
            if found >= limit:
                return
            if i == len(free):
                check()
                return
            c = free[i]
            for r in STEP:
                d = target(c, r)
                if inside(d) and d not in owner:
                    v = grid.get(d, 'later')
                    if v is None or v == 'n' or v == BACK[r]:
                        continue
                grid[c] = r
                fill(i + 1, empties, nodes)
            if nodes == 0:
                grid[c] = 'n'
                fill(i + 1, empties, 1)
            if empties < need:
                grid[c] = None
                fill(i + 1, empties + 1, nodes)
            del grid[c]

        fill(0, 0, 0)
        if found >= limit:
            break
    return found


if __name__ == '__main__':
    w, h, k = (int(a) for a in sys.argv[1:4])
    limit = int(sys.argv[4]) if len(sys.argv) > 4 else 1
    n = search(w, h, k, limit, 'apart' in sys.argv[5:])
    print(n, 'found' if n < limit else 'found (stopped at the limit)')
