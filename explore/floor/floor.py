#!/usr/bin/env python3
"""The area floor of model/Floor.bend, and the best hand-built prints we know.

  python3 -I explore/floor/floor.py          # table for chosen k
  python3 -I explore/floor/floor.py --all    # every k from 1 to 254

floor(k) = 6k + ceil(k/3) + ceil(k/14)            (Floor.bound, proved)
edge:      W + H >= k + 2                          (Floor.edge_bound, proved)
f(k)     = least W*H with 2 <= W, H <= 128 meeting both (computed here).

The hand-built prints are rows of "pairs" (model/Floor.bend's pair, 7 by 2)
plus one "oven" (4 by 2) when k is odd. `check` tests each against the port
rules' geometry: tiles inside the box and apart, inlets on the edge facing a
smelter and fed from outside through a side that is not their front,
outlets pointing out of the box, every smelter touching a silicon belt that
does not face it and a node. It does NOT run the tick model: the prints are
not simulated, only checked against the counting facts.
"""
import sys

E, N, W, S = (1, 0), (0, 1), (-1, 0), (0, -1)


def cdiv(a, b):
    return -(-a // b)


def floor(k):
    return 6 * k + cdiv(k, 3) + cdiv(k, 14)


def f(k):
    best = None
    for w in range(2, 129):
        for h in range(2, 129):
            if w * h >= floor(k) and w + h >= k + 2:
                if best is None or w * h < best[0]:
                    best = (w * h, w, h)
    return best


def pair(x0):
    """Two smelters, 7 by 2, starting at column x0."""
    return [("smelter", x0 + 1, 0, None), ("smelter", x0 + 4, 0, None),
            ("coal", x0, 0, E), ("sand", x0, 1, E),
            ("coal", x0 + 6, 0, W), ("sand", x0 + 6, 1, W),
            ("out", x0 + 3, 0, S), ("node", x0 + 3, 1, None)]


def oven(x0):
    return [("smelter", x0 + 1, 0, None), ("coal", x0, 0, E), ("sand", x0, 1, E),
            ("out", x0 + 3, 0, E), ("node", x0 + 3, 1, None)]


def chain(k):
    tiles, x = [], 0
    for _ in range(k // 2):
        tiles += pair(x)
        x += 7
    if k % 2:
        tiles += oven(x)
        x += 4
    return tiles, x, 2


def cells(t):
    kind, x, y, _ = t
    if kind == "smelter":
        return [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)]
    return [(x, y)]


def check(tiles, w, h):
    seen = {}
    for i, t in enumerate(tiles):
        for c in cells(t):
            assert 0 <= c[0] < w and 0 <= c[1] < h, ("outside", t)
            assert c not in seen, ("overlap", t)
            seen[c] = i
    at = lambda c: tiles[seen[c]] if c in seen else None
    inside = lambda c: 0 <= c[0] < w and 0 <= c[1] < h
    smelters = [i for i, t in enumerate(tiles) if t[0] == "smelter"]
    fed = {i: set() for i in smelters}
    sil = {i: False for i in smelters}
    power = {i: False for i in smelters}
    for t in tiles:
        kind, x, y, d = t
        if kind in ("coal", "sand"):
            front = (x + d[0], y + d[1])
            target = at(front)
            assert target and target[0] == "smelter", ("inlet faces no smelter", t)
            # fed from outside, through a side other than the front
            outs = [(x + a, y + b) for a, b in (E, N, W, S)
                    if not inside((x + a, y + b)) and (a, b) != d]
            assert outs, ("inlet not fed from outside", t)
            fed[seen[front]].add(kind)
        if kind == "out":
            front = (x + d[0], y + d[1])
            assert not inside(front), ("outlet points into the box", t)
            for a, b in (E, N, W, S):
                c = (x + a, y + b)
                if (a, b) != d and c in seen and tiles[seen[c]][0] == "smelter":
                    sil[seen[c]] = True
        if kind == "node":
            for a, b in (E, N, W, S):
                c = (x + a, y + b)
                if c in seen and tiles[seen[c]][0] == "smelter":
                    power[seen[c]] = True
    for i in smelters:
        assert fed[i] == {"coal", "sand"}, ("smelter not fed", tiles[i])
        assert sil[i], ("no silicon belt", tiles[i])
        assert power[i], ("no node touching", tiles[i])
    return len(smelters)


def main():
    ks = range(1, 255) if "--all" in sys.argv else [1, 2, 3, 4, 5, 6, 8, 10, 14, 20, 28, 36, 37,
                                                      50, 100, 128, 200, 254]
    print("k  floor  f(k) (W x H)  best known  gap")
    for k in ks:
        a, w, h = f(k)
        known = ""
        gap = ""
        if k <= 36:
            tiles, bw, bh = chain(k)
            assert check(tiles, bw, bh) == k
            known = "%d (%dx%d)" % (bw * bh, bw, bh)
            gap = "%+d (%.1f%%)" % (bw * bh - a, 100.0 * (bw * bh - a) / a)
        print(k, floor(k), "%d (%dx%d)" % (a, w, h), known, gap)


if __name__ == "__main__":
    main()
