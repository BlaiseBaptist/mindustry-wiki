"""Does a whole print of class 1* sell what it owes? Pauses at random for a while (as if supply ran out), then plenty: is it ever behind for good?
usage: whole.py [-n ticks] [-r runs] name...    The rate asked is the one its bank gives (want), or all the makers can. sim.py of explore/genauto."""
import random, sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'genauto'))
from sim import *
class Lazy(Sim):
    stop = ()
    def visit(s, i):
        if i in s.stop: w, s.warm = s.warm, False; r = super().visit(i); s.warm = w; return r
        return super().visit(i)
def run(job):
    name, d, ticks, seeds = job; worst = 0; grow = 0; most = 0; n = 0
    for sd in seeds:
        rng = random.Random(sd); p = Print(d); p.flow(); s = Lazy(p, sd % 2 == 0, rng); k = len(p.makers); top = Fr(k * s.count * 60, s.T); want = Fr(d.get('want') or top).limit_denominator(1000); ask = min(want, top) / 60
        warm = 1500 + rng.randrange(700); debt = Fr(0); high = [Fr(0), Fr(0)]; kind = rng.randrange(4)
        for t in range(warm + ticks):
            if t < warm: s.stop = [o for j, o in enumerate(p.makers) if (rng.random() < .3 if kind == 0 else (t // 5 + j) % 7 == 0 if kind == 1 else (t // 211 + j) % 2 if kind == 2 else j == t // 97 % k)]
            else: s.stop = ()
            s.done = []; s.begin(); [s.feed(j, 3) for j in range(len(p.feeds))]; a = s.sold; s.run()
            most = max(most, max(s.cells[o]['made'] for o in p.makers))
            if t >= warm: debt += ask - (s.sold - a); h = 2 * (t - warm) // ticks; high[h] = max(high[h], debt)
        worst = max(worst, *high); grow += high[1] > high[0]; n += 1
    return name, float(ask * 60), n, float(worst), grow, most
if __name__ == '__main__':
    import multiprocessing as mp, argparse
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=12000); a.add_argument('-r', type=int, default=16); a.add_argument('names', nargs='*'); a = a.parse_args(); res = {}
    jobs = [(n, d, a.n, range(w, a.r, 4)) for _, n, d in load(a.names) if study(d)['class_'].startswith('1*') for w in range(4)]
    with mp.Pool(4) as pool:
        for n, r, c, w, g, m in pool.imap(run, jobs): o = res.setdefault(n, [r, 0, 0, 0, 0]); o[1] += c; o[2] = max(o[2], w); o[3] += g; o[4] = max(o[4], m)
    for n, o in res.items(): print('%-30s %6.3f a second: %d runs, behind by at most %.2f items, higher in the second half %d, most waiting %d' % (n, *o))
    sys.exit(any(o[3] for o in res.values()))
