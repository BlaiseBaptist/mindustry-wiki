"""(L) for a supply line that is one belt, with the numbers the Bend state holds, tested on runs of the real prints (sim.py of explore/genauto).
usage: belt.py [-n ticks] [-r runs] name...     exits 1 if a fact fails
An item counts q = T / n steps, k makers with room for C. P: stock of the makers, q (items) - (steps done). debt: what the proof counts for the item (Inv.Stocks).
The belt's items have deadlines e_0 <= e_1 <= e_2 (Drift.Due: c = 5 updates apart, j = 12 for a new item, room behind an item with z = 7 or less).
F = q C k - T k: the least that full makers hold.  FULL = F + 6 q: what debt may be set to when an item is refused and the credit is cut to five.
Between ticks: (A or B) for every item m of the belt:   debt + k e_m <= P + (4 + m) q     or    P + m q >= F + k e_m
  (C) credit h:  h + k (e_last - z) <= 2 q, or B for all m         (D) belt empty: debt <= P + q + k
  At random ticks debt is set to the most that these facts allow, so the test is whether they last, from any state a run gets to.
  (cut) at a cut the stock is FULL at least                        (starved) then debt <= q (n - 1) + q C (k - 1) + 4 q = LOW < FULL
It needs c k <= q, j k <= 3 q, and that F is more than the makers hold with one starved: (k + 1) n <= C."""
import random, sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'genauto'))
from sim import *
c_, j_, z_ = 5, 12, 7

def run(p, ticks, seed):
    rng = random.Random(seed); s = Sim(p, rng.random() < .5, rng); T, C, k = s.T, s.C, len(p.makers); ask = Fr(k * rng.choice([1000, 1000, 999, 995, 980, 950, 800, 500]), 1000); I = {}
    for j, (h, x) in enumerate(p.feeds):
        if p.B[h].b in SPEED and p.B[h].b != 'conveyor':
            q = Fr(T, s.need[x]); F = q * C * k - T * k
            I[x] = dict(j=j, h=h, q=q, F=F, full=F + 6 * q, low=q * (s.need[x] - 1 + C * (k - 1)) + 4 * q, debt=None, D=[], h_=Fr(0), wait=Fr(0), least={}, starved=0)
    who = {}; lvl = {x: Fr(0) for _, x in p.feeds}; owe = {x: Fr(0) for _, x in p.feeds}
    def on(sim, what, i, *a):
        if what == 'oven': who[i] = a[0]
        for v in I.values():
            if i != v['h']: continue
            if what == 'got': v['D'].append(j_)
            if what == 'start': v['had'] = len(sim.cells[i]['load'])
            if what == 'seen':
                D = v['D']; gone = v['had'] - len(sim.cells[i]['load'])
                D = [max(0, d - 1) for d in D][gone:]
                for m in range(1, len(D)): D[m] = max(D[m], D[m-1] + c_)
                v['D'] = D
    s.watch = on
    def least(v, name, x): v['least'][name] = min(v['least'].get(name, 10**9), x)
    for t in range(ticks):
        if t % 3000 == 0:
            star = rng.choice(list(s.need)); mode = {x: rng.choice(['late', 'late', 'mean', 'late lump']) if x == star else 'rich' for x in s.need} if rng.random() < .8 else {x: rng.choice(['late', 'even', 'lump', 'pause', 'rich', 'mean']) for x in s.need}
        if t % 3000 == 2500 and rng.random() < .6: mode = {x: 'rich' for x in s.need}
        s.done = []; s.begin()
        for j, (h, x) in enumerate(p.feeds):
            # lvl: worth of what waits, owe: guaranteed and not come. The credit of the proof is at most lvl + owe.
            q = Fr(T, s.need[x]); owe[x] += ask; md = mode[x]; c = Fr(0); low = min(s.cells[o][x] for o in p.makers) < s.need[x]
            if md == 'even': c = ask
            elif md == 'rich': c = 2 * ask
            elif owe[x] >= q or (md == 'lump' and rng.random() < .03) or (md == 'pause' and t % 700 > 400) or (md == 'mean' and low and rng.random() < .5) or (md == 'late lump' and t % 311 < 9): c = q
            owe[x] = max(Fr(0), owe[x] - c); lvl[x] += c; n = s.feed(j, min(6, int(lvl[x] // q))); lvl[x] -= n * q
            if x in I: I[x]['h_'] = max(Fr(0), I[x]['h_'] + ask - n * q)
            if lvl[x] >= 5 * q: lvl[x] = 5 * q; owe[x] = Fr(0)
        s.run(); work = sum(who.values())
        for x, v in I.items():
            q = v['q']; a = [s.cells[o][x] for o in p.makers]; P = q * sum(a) - sum(s.cells[o]['step'] for o in p.makers); D = v['D']; F = v['F']
            assert len(D) == len(s.cells[v['h']]['load'])
            B = [P + m * q - F - k * e for m, e in enumerate(D)]; allB = bool(D) and min(B) >= 0
            assert v['h_'] <= 5 * q or lvl[x] == 5 * q, 'the credit is paid for'
            if v['h_'] > 5 * q:
                v['h_'] = 5 * q
                least(v, 'cut', P + q * len(D) + 5 * q - v['full'])
                least(v, 'cut B', min(B, default=-10**6)); v['debt'] = v['full']
            elif v['debt'] is not None: v['debt'] += ask - work
            if v['debt'] is None or rng.random() < .01:   # the most debt that the facts allow: do they last from there?
                top = [P + q * len(D) + v['h_'], v['full']] + [P + (4 + m) * q - k * e for m, e in enumerate(D) if B[m] < 0] + ([] if D else [P + q + k])
                if D and not allB and v['h_'] + k * max(0, D[-1] - z_) > 2 * q: assert v['debt'] is None; continue
                v['debt'] = max(v['debt'], min(top)) if v['debt'] is not None and min(top) >= v['debt'] else min(top) if v['debt'] is None else v['debt']; v['raised'] = v.get('raised', 0) + 1
            least(v, 'ledger', P + q * len(D) + v['h_'] - v['debt'])
            starved = any(y < s.need[x] and not who[o] for o, y in zip(p.makers, a))
            if not starved: v['debt'] = min(v['debt'], v['full'])
            N = v['debt'] - P
            for m, e in enumerate(D): least(v, 'A|B', max((4 + m) * q - N - k * e, B[m]))
            if not D: least(v, 'D', q + k - N)
            if D and not allB: least(v, 'C', 2 * q - v['h_'] - k * max(0, D[-1] - z_))
            if starved: v['starved'] += 1; least(v, 'starved', v['low'] - v['debt'])
    return {x: (v['least'], v['starved'], v['full'] - v['low'], v['F'] - q_top(v, s, k)) for x, v in I.items()}

def q_top(v, s, k): return v['q'] * (s.need[next(x for x in s.need if Fr(s.T, s.need[x]) == v['q'])] - 1 + s.C * (k - 1))

def one(job):
    name, d, ticks, seeds = job; p = Print(d); p.flow(); r = {}
    for sd in seeds:
        for x, (l, n, a, b) in run(p, ticks, sd).items():
            o = r.setdefault(x, [{}, 0, a, b]); o[1] += n
            for y, w in l.items(): o[0][y] = min(o[0].get(y, 10**9), w)
    return name, r
if __name__ == '__main__':
    import multiprocessing as mp, argparse
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=9000); a.add_argument('-r', type=int, default=24); a.add_argument('names', nargs='*'); a = a.parse_args(); W = 4; res = {}
    with mp.Pool(2) as pool:
        for n, r in pool.imap(one, [(n, d, a.n, range(w, a.r, W)) for _, n, d in load(a.names) for w in range(W)]):
            for x, v in r.items():
                o = res.setdefault((n, x), [{}, 0, *v[2:]]); o[1] += v[1]
                for y, w in v[0].items(): o[0][y] = min(o[0].get(y, 10**9), w)
    bad = 0
    for (n, x), (l, t, room, apart) in res.items():
        wrong = min(l.values(), default=0) < 0 or room <= 0 or apart <= 0; bad += wrong
        print('%-28s %-8s FULL - LOW %5d, F - starved %5d | kept by: %s | %d ticks starved%s' % (n, x, room, apart, ', '.join('%s %d' % (y, math.floor(l[y])) for y in ('ledger', 'A|B', 'C', 'D', 'cut', 'cut B', 'starved') if y in l), t, '  FAILS' if wrong else ''))
    sys.exit(bad > 0)
