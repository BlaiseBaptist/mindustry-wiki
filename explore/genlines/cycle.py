"""Does a print of class 2 end in a rhythm in which a maker stands still for good? A few pauses of the supply, then every feed gives all the belt
takes, until the whole state repeats: from then on nothing changes any more. usage: cycle.py [-s seed] [-e seconds] [-o orders] [--from file] name"""
import time
from hunt import *
def key(sim):
    c = [dict(x, lanes=[[(i, min(26, sim.time - a)) for i, a in l] for l in x['lanes']]) if 'lanes' in x else dict(x, buf=[(i, min(74, sim.time - a)) for i, a in x['buf']]) if 'buf' in x else x for x in sim.cells]
    return repr((c, sim.todo, sim.clock))
def ends(d, order, nom, pauses, most=9000):
    """after the pauses: (ticks to the cycle, its length, for each maker the ticks it worked in it) or None"""
    p = Print(d); p.flow(); rng = random.Random(order); sim = Free(p, nom, rng if order else None); F = len(p.feeds); off = {}; step = 20 * sim.T // math.gcd(20, sim.T)
    for i, a, l in pauses:
        for t in range(a, a + l): off.setdefault(t, set()).add(i)
    t = 0; last = max(off, default=0) + 1; seen = {}; w = {k: 0 for k in p.makers}
    def on(s, what, k, *a):
        if what == 'oven': w[k] += a[0]
    sim.watch = on
    while t < last + most:
        if t >= last and (t - last) % step == 0:
            k = key(sim)
            if k in seen: a, w0, sold = seen[k]; return a, t - a, [w[m] - w0[m] for m in p.makers], [sim.cells[m]['made'] for m in p.makers], sim.sold - sold
            seen[k] = (t, dict(w), sim.sold)
        sim.begin(); o = off.get(t, ())
        for i in range(F):
            if i not in o: sim.feed(i, 6)
        sim.run(); t += 1
def hunter(job):
    n, d, seed, secs, orders, start = job; rng = random.Random(seed); F = len(fresh(d, 0)[0].feeds); end = time.time() + secs; runs = cyc = 0; found = []
    while time.time() < end and len(found) < 3:
        if start and rng.random() < .7: o, ps = rng.choice(start); ps = [(i, max(0, a + rng.choice([0, 0, 1]) * rng.randrange(-9, 10)), max(1, l + rng.choice([0, 1]) * rng.randrange(-9, 10))) for i, a, l in ps]
        else: o = rng.randrange(orders); ps = [(rng.randrange(F), rng.randrange(1600), rng.choice([rng.randrange(1, 20), rng.randrange(1, 300)])) for _ in range(rng.randrange(1, 6))]
        nom = rng.random() < .5; r = ends(d, o, nom, ps); runs += 1
        if r: cyc += 1
        if r and min(r[2]) < r[1] * .97: found.append((o, nom, ps, r))
    return n, seed, runs, cyc, found
if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('-s', type=int, default=0); a.add_argument('-e', type=int, default=50); a.add_argument('-o', type=int, default=40); a.add_argument('-f', '--from', dest='start'); a.add_argument('names', nargs='+'); a = a.parse_args(); st = json.load(open(a.start)) if a.start else []
    with mp.Pool(3) as pool:
        for r in pool.imap_unordered(hunter, [(n, d, a.s + i, a.e, a.o, st) for _, n, d in load(a.names) for i in range(3)]): print(r[0], 'seed', r[1], r[2], 'runs,', r[3], 'ended in a cycle; a maker stands still in', len(r[4]), *['\n   order %d %s pauses %s: cycle from %d, %d ticks, worked %s, goods %s, sold %d' % (o, 'nominal' if nm else 'float', ps, *q) for o, nm, ps, q in r[4]], flush=True)
