"""The sharper invariant for the stock of an item, tested on runs of the real prints (sim.py of explore/genauto).
usage: stock.py [-n ticks] [-r runs] name...     exits 1 if it fails
For an item: q steps of work each, M = q * (in the makers) - (steps done of the crafts under way), k makers with room for C, n a craft of T ticks.
A line is a belt, or a phase conveyor A that sends one item in 2 ticks to its end E, which gives one a tick; E = 0 for a belt.
debt: work asked and not done. When all is full and an item is refused, the opponent may set it to FULL = q (C k + line + 5) - T k, the most that the
stock then pays for. Between ticks, for each maker i that has R ticks of work left:
  (end)   E <= 2, or R >= 2 T' - 24                T' = T for each craft that a full maker has beyond the first
  (line)  debt <= M + q E + q (1 + H), or M + q E + s R >= q C k + q (10 or 0) - T k + s (full R) - q (1, belt: 2)        s = q (items a tick of the line) - k
  At R = 0 the second case of (line) has to be impossible: it asks for more than the makers can hold ('apart').
  (starve) a maker without the item: debt <= LOW = q (n - 1 + C (k - 1)) + q 2 + q (1 + H)
The print passes if LOW + (what one wait adds) < FULL. Prints the room, and how close each line came."""
import random, sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'genauto'))
from sim import *

def run(p, ticks, seed):
    rng = random.Random(seed); s = Sim(p, rng.random() < .5, rng); T, C, k = s.T, s.C, len(p.makers); I = {}; m = math.lcm(*s.need.values()); ask = Fr(k * rng.choice([1000, 1000, 999, 995, 980, 950, 800, 500]), 1000); bad = {}; hits = []
    for j, (h, x) in enumerate(p.feeds):
        link = p.B[h].b not in SPEED; q = Fr(T, s.need[x]); rate = Fr(1, 2) if link else Fr(11, 60); I[x] = dict(j=j, h=h, e=p.link(h) if link else None, q=q, s=q * rate - k, line=20 if link else 3, H=1 if link else 3, level=5 * q, owe=Fr(0), debt=None, refused=False)
        i = I[x]; i['full'] = q * (C * k + i['line'] + 5) - T * k; i['low'] = q * (s.need[x] - 1 + C * (k - 1)) + q * (2 if link else 0) + q * (1 + i['H']); i['R'] = T * (C // s.need[x] - 1); i['apart'] = q * C * k + (10 * q if link else 0) - T * k + i['s'] * i['R'] - (q if link else 2 * q) - q * (s.need[x] - 1 + C * (k - 1)) - (2 * q if link else 0); i['starve'] = -10**9; i['times'] = 0; i['near'] = 10**9; i['end'] = 10**9
    who = {}
    def on(sim, what, i, *a):
        if what == 'oven':
            who[i] = a[0]
    s.watch = on
    for t in range(ticks):
        if t % 3000 == 0: # one item is scarce, the others come in plenty; now and then anything goes
            star = rng.choice(list(I)); mode = {x: rng.choice(['late', 'late', 'mean', 'late lump']) if x == star else 'rich' for x in I} if rng.random() < .8 else {x: rng.choice(['late', 'even', 'lump', 'pause', 'rich', 'mean']) for x in I}
        if t % 3000 == 2500 and rng.random() < .6: mode = {x: 'rich' for x in I}
        s.done = []; warm = s.warm; s.begin()
        for x, i in I.items():
            q = i['q']; i['owe'] += ask; md = mode[x]; c = Fr(0); low = min(s.cells[o][x] for o in p.makers) < s.need[x]
            if md == 'even': c = ask
            elif md == 'rich': c = 2 * ask
            elif i['owe'] >= q or (md == 'lump' and rng.random() < .03) or (md == 'pause' and t % 700 > 400) or (md == 'mean' and low and rng.random() < .5) or (md == 'late lump' and t % 311 < 9): c = q
            i['owe'] = max(Fr(0), i['owe'] - c); i['level'] += c; n = s.feed(i['j'], min(6, int(i['level'] // q))); i['level'] -= n * q
            i['refused'] = i['level'] > 5 * q or (i['level'] >= 5 * q)
            if i['refused']: i['level'] = 5 * q; i['owe'] = Fr(0)
        s.run(); work = sum(who.values()); 
        for x, i in I.items():
            q = i['q']; a = [s.cells[o][x] for o in p.makers]; d = [s.cells[o]['step'] for o in p.makers]; E = s.cells[i['e']][x] if i['e'] is not None else 0; A = s.cells[i['h']][x] if i['e'] is not None else len(s.cells[i['h']]['load']); n = s.need[x]
            M = q * sum(a) - sum(d); jam = all(v >= C for v in a) and i['refused']
            if i['debt'] is None:
                if jam and A + E == i['line']: i['debt'] = i['full']
                continue
            starved = [o for o, v in zip(p.makers, a) if v < n and not who[o]]
            i['debt'] = i['debt'] + ask - work if starved else min(i['full'], i['debt'] + ask - work)
            if jam and A + E == i['line']: i['debt'] = i['full']
            assert i['debt'] <= M + q * (A + E) + i['level'] + i['owe'] + q, (t, x, 'ledger', float(i['debt'] - M - q * (A + E) - i['level']))
            i['times'] += bool(starved)
            if starved: i['starve'] = max(i['starve'], i['debt'])
            for v, w in zip(a, d):
                R = T * (v // n) - w if v >= n else 0
                if E > 2: i['end'] = min(i['end'], R - i['R'] + 24)
                one = M + q * E + q * (1 + i['H']) - i['debt']; two = M + q * E + i['s'] * R - (q * C * k + (10 * q if i['e'] is not None else 0) - T * k + i['s'] * i['R'] - (q if i['e'] is not None else 2 * q))
                if max(one, two) < min(0, i['near']) and os.environ.get('SHOW'): print(name_, seed, 'tick', t, x, 'has', a, 'steps', d, 'line', A, 'waits', float(i['level'] / q), 'owed', float(i['owe'] / q), 'debt', float(i['debt']), 'first case', float(one), 'second', float(two), 'belt', [round(z[1] / ONE, 2) for z in s.cells[i['h']].get('load', [])])
                i['near'] = min(i['near'], max(one, two))
    return {x: (i['full'], i['low'], i['starve'], i['near'], i['end'], i['times'], i['apart']) for x, i in I.items()}

def one(job):
    global name_; name, d, ticks, seeds = job; name_ = name; p = Print(d); p.flow(); r = {}
    for sd in seeds:
        for x, v in run(p, ticks, sd).items():
            o = r.get(x, (v[0], v[1], -10**9, 10**9, 10**9, 0, 0)); r[x] = (v[0], v[1], max(o[2], v[2]), min(o[3], v[3]), min(o[4], v[4]), o[5] + v[5], v[6])
    return name, r
if __name__ == '__main__':
    import multiprocessing as mp, argparse
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=9000); a.add_argument('-r', type=int, default=24); a.add_argument('names', nargs='*'); a = a.parse_args(); W = 4; res = {}
    jobs = [(n, d, a.n, range(w, a.r, W)) for _, n, d in load(a.names) for w in range(W)]
    with mp.Pool(3) as pool:
        for n, r in pool.imap(one, jobs):
            for x, v in r.items(): o = res.setdefault((n, x), v); res[n, x] = (v[0], v[1], max(o[2], v[2]), min(o[3], v[3]), min(o[4], v[4]), o[5] + (v[5] if o is not v else 0), v[6])
    bad = 0
    for (n, x), v in res.items():
        wrong = v[0] <= v[1] or v[2] > v[1] or v[3] < 0 or v[4] < 0 or v[6] <= 0; bad += wrong
        print('%-28s %-8s room %5d | most debt when starved %5s, allowed %5d | (line) kept by %4s, apart by %5d | (end) kept by %3s | %5d ticks with one starved%s' % (n, x, v[0] - v[1], *['-' if abs(v[2]) >= 10**9 else '%d' % v[2]], v[1], '-' if v[3] >= 10**9 else '%d' % math.floor(v[3]), v[6], '-' if v[4] >= 10**9 else '%d' % v[4], v[5], '  FAILS' if wrong else ''))
    sys.exit(bad > 0)
