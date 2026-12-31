#!/usr/bin/env python3
"""Boxes below the best known print for 6 to 10 smelters: can a large node help there?
room   too small for k smelters, the node and a free cell at each smelter
cert   below the limits of explore/search-thin for heights 3 to 5 (computed, rest on its assumption B)
twin   four small nodes on the same tiles reach all that the large one does (exchange.py)
cross  2 high, every free column between two smelters: excluded by hand, see NODES.md
open   the twin fails at the places named"""
from exchange import lost, room
best = {6: 35, 7: 40, 8: 45, 9: 50, 10: 60}
for k, top in best.items():
    for a in range(4*k+5, top):
        for h in range(2, 11):
            if a % h or a//h < h: continue
            w = a//h
            if not room(k, w, h): s = "room"
            elif h == 2 and 2*(w-2*k-2) == k: s = "cross"
            elif h in (3, 4, 5) and a < {3: 6*k, 4: 14*k/3-8/3, 5: 5*k}[h]: s = "cert"
            else:
                n1, n2 = len(lost(w, h, 1)), len(lost(w, h, 2))
                s = "twin" if not n1 else "twin but for a 1x1 block at %d of %d places, a smelter at %d" % (n1, (w-1)*(h-1), n2)
            print(k, a, "%dx%d" % (w, h), s)
