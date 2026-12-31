"""The second form of the line law: free places travel back to the inlet. usage: holes.py [-n ticks] [-r runs] [name or file.json...]
L: ticks a free place needs from the makers to the inlet (the lags of check.py added up, and one). need = ceil(k L / q).
 (6) the credit of the inlet (k more in a tick in which an item is refused, q less for one that gets in; 0 again when nothing
 waits or the stock is F2 = full - q need or more) never goes over k L + q.
Nothing is counted for one tick or one block. A print passes if F2 - (k L + q) > low + 2 k (steps of work)."""
import argparse
from check import *
class Holes(Watch):
    def __init__(s, sim, owed, m, lines): super().__init__(sim, owed, m, lines); s.last = {}; s.least = {}
    def tick(s, come, debt, t):
        sim = s.sim; s.hungry = set(); s.t = t; sim.begin()
        for i, (h, x) in enumerate(sim.p.feeds):
            l = s.L[x]; q = s.Q[x]; s.level[x] += come[x]; want = min(6, int(s.level[x] // q)); before = s.stock(x); n = sim.feed(i, want); s.level[x] = min(s.level[x] - n * q, 5 * q)
            c = max(s.last.get(x, 0) + l.k - n * l.q, 0) if n < want else 0
            if before >= l.F2: c = min(c, l.k)
            s.last[x] = c; s.least[x] = max(s.least.get(x, 0), c)
            if c > l.k * l.L + l.q: s.fail('(6) %s' % x, 'credit %d over %d' % (c, l.k * l.L + l.q))
        sim.run()
        for x in s.hungry:
            if s.stock(x) > s.L[x].low: s.fail('(4) %s' % x, '')
def prepare(l):
    def far(v): return 0 if v[0] in l.p.makers or v in l.pit else l.lag[v] + max([0] + [far(w) for w in l.to[v]])
    l.L = far(l.head) + 1; l.need = -(-l.k * l.L // l.q); caps = sum(c for v, c in l.cap.items() if v not in l.pit); l.F2 = l.k * (l.q * l.C - l.T) + l.q * (caps - len(l.shared)) - l.q * l.need
    l.spare2 = l.F2 - l.k * l.L - l.q - l.low
def one(job):
    n, d, ticks, runs = job; p = Print(d); p.flow(); sim = Lines(p); lines = {}
    try:
        for x in sim.items: lines[x] = Line(p, x, sim.T, sim.need, sim.C, sim.goal); lines[x].T = sim.T; prepare(lines[x])
    except AssertionError as e: return '%-30s no: %s' % (n, e)
    bad = {}; least = {}
    for s in range(runs):
        w, e = go(p, ticks, s, None, lambda sim, o, m: Holes(sim, o, m, lines), Stalled if s % 2 else Lines)
        if e: bad['fault'] = (s, e)
        for a, b in w.bad.items(): bad.setdefault(a, (s,) + b)
        for x, v in w.least.items(): least[x] = max(least.get(x, 0), v)
    return '%-30s %s %s %s' % (n, 'FAILS' if bad else 'ok' if all(l.spare2 > 2 * l.k for l in lines.values()) else 'sums', '; '.join('%s: L %d, need %d, credit at most %d (seen %d), spare %d of %d' % (x, l.L, l.need, l.k * l.L + l.q, least.get(x, 0), l.spare2, 2 * l.k) for x, l in lines.items()), bad or '')
if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=3000); a.add_argument('-r', type=int, default=8); a.add_argument('names', nargs='*'); a = a.parse_args()
    own = [(f, json.load(open(f))) for f in a.names if f.endswith('.json')]; names = [f for f in a.names if not f.endswith('.json')]
    J = [(n, d, a.n, a.r) for n, d in own] + [(n, d, a.n, a.r) for _, n, d in (load(names) if names else [])]
    with mp.Pool(2) as pool: [print(x, flush=True) for x in pool.imap(one, J)]
