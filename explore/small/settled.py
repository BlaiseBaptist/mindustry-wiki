#!/usr/bin/env python3
"""Ways to stand exactly k smelters in a box, as model/SharedSize.bend scans them.

Two conditions on each smelter are compared: `settled` of SharedSize.bend, and the
corrected one of model/Flow.bend on claude/bend-flow (one unset unloader may be the
outlet and feed its smelter out of another smelter). Prints what each leaves.
Usage: settled.py K AREA...   (boxes w >= h only; the turned ones are mirror images)
"""
import sys


def drawings(w, h, k):
    free_max = w * h - 4 * k
    used, out, pos = set(), [], []

    def go(i, free):
        while i < w * h and (i % w, i // w) in used:
            i += 1
        if len(pos) == k:
            out.append(tuple(pos))
            return
        if i == w * h or free > free_max:
            return
        x, y = i % w, i // w
        four = [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)]
        if x + 1 < w and y + 1 < h and not any(c in used for c in four):
            used.update(four)
            pos.append((x, y))
            go(i + 1, free)
            pos.pop()
            used.difference_update(four)
        go(i + 1, free + 1)

    if free_max >= 0:
        go(0, 0)
    return out


def ring(s):
    x, y = s
    return [(x - 1, y), (x - 1, y + 1), (x + 2, y), (x + 2, y + 1), (x, y - 1), (x + 1, y - 1), (x, y + 2), (x + 1, y + 2)]


def left(w, h, k, fixed):
    res = []
    for ss in drawings(w, h, k):
        taken = {(x + a, y + b) for x, y in ss for a in (0, 1) for b in (0, 1)}
        cells = [(x, y) for x in range(w) for y in range(h) if (x, y) not in taken]
        for v in cells:
            free = set(cells) - {v}
            sides = lambda c: (c[0] == 0) + (c[0] == w - 1) + (c[1] == 0) + (c[1] == h - 1)
            rim = [c for c in free if sides(c)]
            if len(rim) < 2 or sum(map(sides, rim)) < 3:
                continue

            def ok(s):
                fs = [c for c in ring(s) if c in free]
                if len(fs) != 1:
                    return bool(fs)
                x, y = c = fs[0]
                if any(q in free for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))):
                    return True
                if not fixed:
                    return False
                by = [t for t in ss if t != s and c in ring(t)]
                return bool(by) and (sides(c) >= 2 or any(sum(q in free for q in ring(t)) >= 4 for t in by))

            if all(map(ok, ss)):
                res.append((ss, v))
    return res


k = int(sys.argv[1])
for area in map(int, sys.argv[2:]):
    for h in range(2, area):
        if area % h == 0 and area // h >= h:
            w = area // h
            old, new = left(w, h, k, False), left(w, h, k, True)
            print(f"k={k} {w}x{h}={area}: drawings left {len({s for s, v in old})}, with the corrected condition {len({s for s, v in new})}", *sorted({s for s, v in new} - {s for s, v in old})[:3])
