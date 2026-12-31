#!/usr/bin/env python3
"""Tests the invariant for the 3x4 with one multi-press on random and nasty supplies: invariant.py [seconds] [first seed]
The belt rules (visit, enter, ready) are written here again; they are those of model/GenBlocks.bend.
q = 10 ticks of work a coal. lag: work asked and not done, never below 0. left: ticks the craft still has to go.
  lag <= q (coal in press + on belt) + left + C + q (waiting + owed)
  lag + N wait <= q (coal in press + on belt) + left + C + 5 q       wait: visits until the belt takes a coal
  lag <= B, and when a craft ends both graphite leave at once."""
import random, sys, time
from fractions import Fraction as F
ONE, GAP, SLOW, QUICK = 1 << 29, 214748368, 18790482, 43003360
def rounded(x):          # a float's 24 bits, half to even
    s = max(x.bit_length() - 24, 0)
    if not s: return x
    d, r = x >> s, x & ((1 << s) - 1); h = 1 << (s - 1)
    return (d + (r > h or (r == h and d & 1))) << s
def visit(st, free, sp):
    ps, low = st
    if not ps: return ((), ONE)
    ps = list(ps); out = []; lead = True; prev = None
    for p in ps:
        if lead:
            p = min(rounded(p + sp), ONE)
            if p >= ONE and free: free -= 1; continue
            lead = False
        else:
            room = max(max(prev - GAP, 0) - p, 0)
            p = min(rounded(p + min(room, sp)), ONE)
        out.append(p); prev = p
    return (tuple(out), min(out + [ONE]))
def ready(st): return len(st[0]) < 3 and st[1] >= GAP
def enter(st): return (st[0] + (0,), st[1]) if ready(st) else None
memo = {}
def wait(st):
    if st not in memo:
        n, t = 0, st
        while not ready(t): t = visit(t, 1, QUICK); n += 1
        memo[st] = n
    return memo[st]
Q = 10
def run(rng, flt, N, C, B, ticks):
    kinds = ['full', 'least', 'burst', 'random', 'late']
    a = 0; p = 0; left = 30; belt = out = ((), ONE); lv = 0; owe = lag = F(0); made = 0; slack = top = F(10**6); top = F(0)
    order = ['m', 'i', 'o']; mode = rng.choice(kinds); step = 0; kept = 0; wmax = 0
    for tick in range(ticks):
        if rng.random() < .01: mode = rng.choice(kinds)
        if rng.random() < .02: rng.shuffle(order)
        lag += N
        must = owe + N / Q >= 1
        come = must or {'full': True, 'least': False, 'burst': tick % 200 < 30, 'random': rng.random() < .15, 'late': False}[mode]
        lv += come; k = 0
        while lv >= 1 and ready(belt):
            w0 = wait(belt); belt = enter(belt); lv -= 1; k += 1
            wmax = max(wmax, wait(belt) - w0)
        lv = min(lv, 5); owe = F(0) if lv == 5 else max(F(0), owe + N / Q - come)
        assert owe < 1
        for e in order:
            if e == 'm':
                if a >= 3:
                    p2 = rounded(p + (17895698 if flt else 1)); one = ONE if flt else 30
                    lag -= 1; left -= 1; step += 1
                    if p2 >= one:
                        if flt: assert step in (29, 30, 31), step
                        kept = max(kept, step); p = p2 - one; a -= 3; left = 30; step = 0
                        for _ in range(2): out = enter(out); assert out, 'graphite stays in the press'
                    else: p = p2; assert left >= 1, 'craft too long'
                else: assert lag <= B, ('idle', float(lag))
            elif e == 'o': out = visit(out, 3, SLOW)
            else:
                n = len(belt[0]); belt = visit(belt, 20 - a, QUICK); a += n - len(belt[0])
        lag = max(lag, F(0)); top = max(top, lag)
        base = Q * (a + len(belt[0])) + left + C; g = Q * (lv + owe)
        assert g <= 5 * Q
        assert lag <= base + g, ('credit', float(lag - base - g))
        assert lag + N * wait(belt) <= base + 5 * Q, ('wait', float(lag))
        slack = min(slack, base + g - lag)
    return slack, top, kept, wmax
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 30); n = first = int(sys.argv[2]) if len(sys.argv) > 2 else 0
    low, top, kept, wm = 10**9, 0, 0, 0
    while time.time() < end:
        rng = random.Random(n); N = rng.choice([F(1), F(1), F(1, 2), F(99, 100), F(7, 9)])
        s, t, k, w = run(rng, n % 2, N, 0, 130, 3000); low = min(low, s); top = max(top, t); kept = max(kept, k); wm = max(wm, w); n += 1
    print(n - first, 'runs of 3000 ticks, held. Least slack', float(low), 'most behind', float(top), 'longest craft', kept, 'a coal adds at most', wm, 'visits,', len(memo), 'belt states')
