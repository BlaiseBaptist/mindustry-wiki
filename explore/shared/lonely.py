#!/usr/bin/env python3
"""Which footprints fall to two facts alone: every running smelter touches a
mover, and if it touches just one, that one touches another mover (alone it
would be coal inlet, sand inlet and outlet at once: three outside sides).
usage: lonely.py K AREA..."""
import sys
import shared_search as S
k = int(sys.argv[1])
for area in map(int, sys.argv[2:]):
    for h in range(2, area + 1):
        if area % h or area // h < h: continue
        w = area // h; feet = 0; left = []
        for sm in S.placings(w, h, k):
            own = {(x + a, y + b) for x, y in sm for a in (0, 1) for b in (0, 1)}
            for node in [(x, y) for y in range(h) for x in range(w) if (x, y) not in own]:
                if not S.first_of_symmetry(w, h, sm, node): continue
                feet += 1; f = S.Foot(w, h, sm, node)
                if all(b and (len(b) > 1 or f.near[b[0]]) for b in f.beside): left.append((sm, node))
        print(f'k={k} {w}x{h}={area}: {feet} footprints, {len(left)} left', *left[:12])
