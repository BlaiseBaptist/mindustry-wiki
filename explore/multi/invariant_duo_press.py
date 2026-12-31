#!/usr/bin/env python3
"""Tests the invariant for the 6x4 with two multi-presses (press-k2-6x4): invariant_duo_press.py [seconds] [first seed]
Work is counted in steps, 30 a craft, 10 a coal; N <= 11/6 steps a tick are asked (22/3 graphite a second).
  lag <= 10 (coal in both + on belt) + left0 + left1 + C + 10 (waiting + owed);   lag + N wait <= the same without that + 50;   lag <= B.
Each press hands both graphite to its own titanium belt in the tick its craft ends."""
import random, sys, time
from fractions import Fraction as F
from invariant import rounded, visit, ready, enter, wait, ONE, QUICK
def run(rng, flt, N, C, B, ticks):
    kinds = ['full', 'least', 'burst', 'random', 'late', 'none']
    a = [0, 0]; p = [0, 0]; left = [30, 30]; belt = ((), ONE); out = [((), ONE)]*2; lv = 0; owe = lag = top = F(0); slack = F(10**6); kept = [0, 0]; most = 0
    order = list(range(5)); mode = rng.choice(kinds); f = rng.randrange(5)
    for tick in range(ticks):
        if rng.random() < .01: mode = rng.choice(kinds)
        if rng.random() < .02: rng.shuffle(order)
        lag += N; must = owe + N / 10 >= 1
        come = must or {'full': True, 'burst': tick % 200 < 30, 'random': rng.random() < .15}.get(mode, False)
        lv += come
        while lv >= 1 and ready(belt): belt = enter(belt); lv -= 1
        lv = min(lv, 5); owe = F(0) if lv == 5 else max(F(0), owe + N / 10 - come); assert owe < 1
        for e in order:
            if e < 2:
                if a[e] >= 3 and kept[e] <= 18:
                    p2 = rounded(p[e] + (17895698 if flt else 1)); one = ONE if flt else 30
                    lag = max(F(0), lag - 1); left[e] -= 1
                    if p2 >= one:
                        p[e] = p2 - one; left[e] = 30; a[e] -= 3
                        for _ in range(2):
                            if ready(out[e]): out[e] = enter(out[e])
                            else: kept[e] += 1
                    else: p[e] = p2
                if f == 0 and kept[e] and ready(out[e]): out[e] = enter(out[e]); kept[e] -= 1
                most = max(most, kept[e])
            elif e < 4: out[e-2] = visit(out[e-2], 3, QUICK)
            else:
                n = len(belt[0]); belt = visit(belt, 40 - a[0] - a[1], QUICK)
                for _ in range(n - len(belt[0])): a[0 if a[0] < 20 else 1] += 1
        f = (f - 1) % 5; top = max(top, lag); assert lag <= B, ('lag', float(lag))
        base = 10*(a[0] + a[1] + len(belt[0])) + left[0] + left[1] + C
        s1 = base + 10*(lv + owe) - lag; s2 = base + 50 - lag - N*wait(belt); slack = min(slack, s1, s2)
        assert s1 >= 0, ('credit', float(s1)); assert s2 >= 0, ('wait', float(s2), wait(belt), a)
    return top, most, -slack
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 30); n = first = int(sys.argv[2]) if len(sys.argv) > 2 else 0
    C = F(sys.argv[3]) if len(sys.argv) > 3 else F(400); B = F(2000); best = [F(-10**6)]*3
    while time.time() < end:
        rng = random.Random(n); N = F(11, 6) if n % 3 else F(rng.randrange(1, 110), 60)
        try: best = [max(x, y) for x, y in zip(best, run(rng, n % 2, N, C, B, 6000))]
        except AssertionError as e: print('seed', n, 'fails', e); break
        n += 1
    print(n - first, 'runs fine; largest lag, most graphite kept, least slack:', *[round(float(x), 1) for x in best])
