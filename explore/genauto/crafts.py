"""How many ticks a craft takes with the game's floats (GenBlocks.cook), over 3 million ticks. usage: crafts.py"""
from sim import *
for T in sorted({int(c['craftTimeTicks']) for c in FACTS['crafters'] if c['craftTimeTicks']}):
    (g, f), p, n, seen = gain(T), 0, 0, {}
    for _ in range(3000000):
        q = rounded(p + g); n += 1
        if q >= f: p = q - f; seen[n] = seen.get(n, 0) + 1; n = 0
        else: p = q
    print(T, dict(sorted(seen.items())))
