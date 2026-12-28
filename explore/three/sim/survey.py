"""How far the smelters fall behind the request, in smelter-ticks (Timing.busy_on allows any constant), on random cases.
usage: survey.py seed cases ticks wide(0/1)"""
import sys, random
from compare import case, machine
seed, n, ticks, wide = map(int, sys.argv[1:5]); rng = random.Random(seed); worst = 0; grew = 0; made = 0; faults = 0
for i in range(n):
    c = case(rng, ticks, bool(wide), i % 3 == 0); s = machine(c); D = half = top = 0
    lam = 2 * c['ask'][0] / (3 * (c['ask'][1] + 1))
    for t in range(ticks):
        s.tick(); D += lam - (3 - len(s.idle)); top = max(top, D)
        if t == ticks // 2: half = top
        made = max(made, max(o.made for o in s.ov.values()))
    worst = max(worst, top); faults += s.lost
    if top > half + 1:
        grew += 1
        if grew <= 3: print('still growing', half, top, {k: c[k] for k in ('ask', 'rates', 'float')}, 'near', s.near, 'order', c.get('order'))
print('9x2' if wide else '6x3', 'seed', seed, 'cases', n, 'ticks', ticks, 'most behind %.0f' % worst, 'grew in the second half', grew, 'most silicon in an oven', made, 'faults', faults)
