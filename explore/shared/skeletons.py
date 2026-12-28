#!/usr/bin/env python3
"""Writes what shared_search.py leaves as lines for blocks/: w h; smelters; node; movers; kinds; links.
usage: skeletons.py K AREA"""
import sys
import shared_search as S
k, area = int(sys.argv[1]), int(sys.argv[2])
for h in range(2, area + 1):
    if area % h or area // h < h: continue
    w = area // h
    for sm in S.placings(w, h, k):
        own = {(x + a, y + b) for x, y in sm for a in (0, 1) for b in (0, 1)}
        for node in [(x, y) for y in range(h) for x in range(w) if (x, y) not in own]:
            if not S.first_of_symmetry(w, h, sm, node): continue
            f = S.Foot(w, h, sm, node)
            seen = {(''.join(g[0]), tuple(g[1].get(i, 99) for i in range(f.n))) for g in S.hits(f, False)}
            put = lambda ps: ' '.join(f'{x} {y}' for x, y in ps)
            for kinds, to in sorted(seen):
                print(f'{w} {h};{put(sm)};{put([node])};{put(f.mov)};{kinds};' + ' '.join(map(str, to)))
