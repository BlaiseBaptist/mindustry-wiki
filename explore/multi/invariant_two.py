#!/usr/bin/env python3
"""Tests the invariant for the 6x4 with two crucibles and two ways out (crucible-k2-6x4-proof): invariant_two.py [seconds] [first seed]
Work is counted in steps, 90 a craft; each crucible does 1 in a tick; N <= 2 is asked (32/3 silicon a second).
Way out of each crucible by itself: in R ticks its belt is free for sure and it hands out from its store (every fifth tick);
  wait of the belt <= R,   10 s + R <= left + OUT,   so s <= 22 always: a crucible never stands because of its silicon.
Items, for both together:
  lag <= q (in both + on belt) + left0 + left1 + C + what the inlet owes;   lag + N wait <= the same without that + 5 q;   lag <= B."""
import random, sys, time
from fractions import Fraction as F
from invariant import rounded, visit, ready, enter, wait, ONE, GAP, QUICK
Q = [F(45, 2), F(15), F(90)]; NEED = [4, 6, 1]; B = F(3600); CC = [F(2490), F(2775), F(0)]; V = F(45, 4); OUT = 4
from outpot import quick
POT = quick()
def run(rng, flt, N, ticks):
    kinds = ['full', 'least', 'burst', 'random', 'late', 'none']
    a = [[0]*3, [0]*3]; p = [0, 0]; left = [90, 90]; belt = [((), ONE)]*3; out = [((), ONE)]*2; lv = [0]*3; owe = [F(0)]*3; lag = F(0); s = [0, 0]; sold = 0; asked = F(0)
    order = list(range(7)); mode = [rng.choice(kinds) for _ in range(3)]; f = rng.randrange(5); R = [f, f]; top = big = F(0); smax = 0; way = -99; slack = F(10**6)
    for tick in range(ticks):
        for i in range(3):
            if rng.random() < .01: mode[i] = rng.choice(kinds)
        if rng.random() < .02: rng.shuffle(order)
        lag += N; asked += N
        for i in range(3):
            must = owe[i] + N / Q[i] >= 1
            come = must or {'full': True, 'burst': tick % 400 < 40, 'random': rng.random() < .15}.get(mode[i], False)
            lv[i] += come
            while lv[i] >= 1 and ready(belt[i]): belt[i] = enter(belt[i]); lv[i] -= 1
            lv[i] = min(lv[i], 5); owe[i] = F(0) if lv[i] == 5 else max(F(0), owe[i] + N / Q[i] - come)
            assert owe[i] < 1
        for e in order:
            if e < 2:
                m = e
                def put():
                    if not ready(out[m]): return False
                    out[m] = enter(out[m]); R[m] += 10; return True
                if s[m] <= 22 and all(a[m][i] >= NEED[i] for i in range(3)):
                    p2 = rounded(p[m] + (11930465 if flt else 1)); one = 2*ONE if flt else 90
                    lag = max(F(0), lag - 1); left[m] -= 1
                    if p2 >= one:
                        p[m] = p2 - one; left[m] = 90
                        for i in range(3): a[m][i] -= NEED[i]
                        for _ in range(8):
                            if not put(): s[m] += 1
                    else: p[m] = p2; assert left[m] >= 1
                else: assert s[m] <= 22; assert lag <= B, ('lacks', a, float(lag))
                if f == 0:
                    for _ in range(8):
                        if s[m] and put(): s[m] -= 1
                smax = max(smax, s[m])
            elif e < 4: m = e - 2; n = len(out[m][0]); out[m] = visit(out[m], 3, QUICK); sold += n - len(out[m][0])
            else:
                i = e - 4; n = len(belt[i][0]); belt[i] = visit(belt[i], 60 - a[0][i] - a[1][i], QUICK); n -= len(belt[i][0])
                for _ in range(n):
                    g = (1, 0) if i == 0 else (0, 1); m = g[0] if a[g[0]][i] < 30 else g[1]; a[m][i] += 1
        assert lag <= B, float(lag)
        f = (f - 1) % 5
        for m in (0, 1):
            R[m] -= 1
            if R[m] < 0:
                assert s[m] == 0, 'late'; R[m] = 4
            assert POT[out[m]] <= R[m] and R[m] % 5 == f and 10*s[m] + R[m] <= left[m] + OUT, ('way', POT[out[m]], R[m], f, s[m], tick)
            way = max(way, 10*s[m] + R[m] - left[m])
        top = max(top, lag); big = max(big, asked - sold*V)
        for i in range(3):
            base = Q[i]*(a[0][i] + a[1][i] + len(belt[i][0])) + left[0] + left[1] + CC[i]; g = Q[i]*(lv[i] + owe[i])
            assert lag <= base + g, ('credit', i); assert lag + N*wait(belt[i]) <= base + 5*Q[i], ('wait', i, float(lag), a, float(base))
            slack = min(slack, base + g - lag, base + 5*Q[i] - lag - N*wait(belt[i]))
    return top, big, F(smax), F(way), -slack
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 30); n = first = int(sys.argv[2]) if len(sys.argv) > 2 else 0; best = [F(-10**6)]*5
    while time.time() < end:
        rng = random.Random(n); N = F(2) if n % 3 else F(rng.randrange(1, 201), 100)
        try: best = [max(x, y) for x, y in zip(best, run(rng, n % 2, N, 6000))]
        except AssertionError as e: print('seed', n, 'fails', e); break
        n += 1
    print(n - first, 'runs fine; largest lag, most behind in sales, most silicon in a crucible, 10 s + R - left, least slack:', *[round(float(x), 1) for x in best])
