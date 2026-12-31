"""Pauses of one feed that leave a print of class 2 standing still for its goods for good: hill climbing over the times and lengths of a few
pauses; all other time every feed gives all the belt takes. Counted: goods waiting and ticks stood still in the last stretch.
usage: climb.py [-s seed] [-r climbs] [-e seconds] name"""
import time
from hunt import *
def play(d, seed, pauses, T, tail):
    p, sim, _ = fresh(d, seed); F = len(p.feeds); idle = 0; low = {k: 99 for k in p.makers}; off = {}
    for i, a, l in pauses:
        for t in range(a, a + l): off.setdefault(t, set()).add(i)
    for t in range(T):
        sim.begin(); o = off.get(t, ())
        for i in range(F):
            if i not in o: sim.feed(i, 6)
        sim.run()
        if t >= T - tail:
            for k in p.makers:
                m = sim.cells[k]['made']; idle += m + sim.count > sim.C; low[k] = min(low[k], m)
    return idle * 10 + sum(m * m for m in low.values()), idle, list(low.values()), sim
def climb(job):
    n, d, seed, secs = job; rng = random.Random(seed); F = len(d['inlets']); F = len(fresh(d, seed)[0].feeds); end = time.time() + secs; best = (-1,); T = 3600; runs = 0; last = 0
    new = lambda: (rng.randrange(F), rng.randrange(0, 1800), rng.choice([rng.randrange(1, 20), rng.randrange(1, 400)]))
    all_ = (-1,)
    while time.time() < end:
        if last > 60: best = (-1,); last = 0
        ps = list(best[1]) if best[0] >= 0 else [new() for _ in range(rng.randrange(1, 5))]
        if best[0] >= 0:
            for _ in range(rng.choice([1, 1, 2])):
                j = rng.randrange(len(ps)); i, a, l = ps[j]; r = rng.random()
                if r < .3: ps[j] = (i, a, max(1, l + rng.randrange(-6, 7)))
                elif r < .6: ps[j] = (i, max(0, a + rng.randrange(-6, 7)), l)
                elif r < .8 and len(ps) < 8: ps.append(new())
                elif len(ps) > 1: ps.pop(j)
        v, idle, low, _ = play(d, seed, ps, T, 900); runs += 1; last += 1
        if v > best[0]: last = 0
        if v >= best[0]: best = (v, ps, idle, low)
        if v > all_[0]: all_ = (v, ps, idle, low)
        if idle >= 890: break
    v, idle, low, sim = play(d, seed, all_[1], 20000, 900); return n, seed, sim.nom, runs, all_, (idle, low, sim.sold)
if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('-s', type=int, default=0); a.add_argument('-r', type=int, default=6); a.add_argument('-e', type=int, default=50); a.add_argument('names', nargs='+'); a = a.parse_args()
    with mp.Pool(3) as pool:
        for r in pool.imap_unordered(climb, [(n, d, a.s + i, a.e) for _, n, d in load(a.names) for i in range(a.r)]): print(r[0], 'seed', r[1], 'nominal' if r[2] else 'float', r[3], 'runs, best', r[4], 'at tick 20000 (stood still, goods, sold)', r[5], flush=True)
