#!/usr/bin/env python3
"""Tests the invariant for the 3x4 with one crucible on random and nasty supplies: invariant_crucible.py [seconds] [first seed]
Work is counted in steps, 90 a craft; N <= 3/4 is asked in a tick (4 silicon a second).
q: what one item is worth: coal 22.5, sand 15, pyratite 90; a silicon V = 11.25. lag: work asked and not done, never below 0.
s: silicon in the crucible. f: ticks to the next tick in which it hands out from its store (every fifth). R = f + 5 j: in R ticks
the belt outside is free for sure and the crucible hands out. left: steps the craft still has to go.
  item       lag <= q (in crucible + on belt) + left + C + what the inlet owes,   lag + N wait <= q (..) + left + C + 5 q
  way out    the belt outside is free within R visits;  lag + V s + N R + 90 - left <= K
  lag <= B after the crucible's turn."""
import random, sys, time
from fractions import Fraction as F
from invariant import rounded, visit, ready, enter, wait, ONE, GAP, SLOW, QUICK
Q = [F(45, 2), F(15), F(90)]; NEED = [4, 6, 1]; V = F(45, 4); B = 810; CC = [F(450), F(525), F(0)]; K = 935
from outpot import table
WAIT = table(12)[0]
def owait(st): return WAIT[st]
def run(rng, flt, N, ticks):
    kinds = ['full', 'least', 'burst', 'random', 'late', 'none']
    a = [0]*3; p = 0; left = 90; belt = [((), ONE)]*3; out = ((), ONE); lv = [0]*3; owe = [F(0)]*3; lag = F(0); s = 0; sold = 0; asked = F(0)
    R = None; order = [0, 1, 2, 3]; mode = [rng.choice(kinds) for _ in a]; step = 0; best = F(10**6); most = 0; hist = []; f = rng.randrange(5); R = f; big = F(0)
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
        # the crucible
        def put():
            nonlocal out, s, R
            if not ready(out): return False
            out = enter(out); R += 15; hist.append((tick, f, owait(out))); assert owait(out) <= 35; return True
        assert owait(out) <= R, ('way out', out, owait(out), R, f, s, tick, hist[-6:])
        if s <= 22 and all(a[i] >= NEED[i] for i in range(3)):
            p2 = rounded(p + (11930465 if flt else 1)); one = 2*ONE if flt else 90
            lag = max(F(0), lag - 1); left -= 1; step += 1
            if p2 >= one:
                assert step in (89, 90, 91), step
                p = p2 - one; left = 90; step = 0
                for i in range(3): a[i] -= NEED[i]
                for _ in range(8):
                    if not put(): s += 1
            else: p = p2; assert left >= 1
        elif s <= 22: assert lag <= B, ('lacks', a, float(lag))
        else: assert lag <= B, ('stands', float(lag))
        if f == 0:
            had = s
            for _ in range(8):
                if s and put(): s -= 1
            assert not had or R or s < had
            if R == 0: assert had == 0; R = 35
        assert s <= 30; R = min(R, f + 35)
        assert owait(out) or ready(out)
        psi = lag + V*s + N*R + 90 - left
        assert psi <= K, ('psi', float(psi), s, R, left)
        most = max(most, psi); assert R % 5 == f and R <= 39
        for e in order:
            if e == 3: n = len(out[0]); out = visit(out, 3, SLOW); sold += n - len(out[0])
            else:
                n = len(belt[e][0]); belt[e] = visit(belt[e], 30 - a[e], QUICK); a[e] += n - len(belt[e][0])
        R -= 1; f = (f - 1) % 5
        big = max(big, asked - sold*V)
        for i in range(3):
            base = Q[i]*(a[i] + len(belt[i][0])) + left + CC[i]; g = Q[i]*(lv[i] + owe[i])
            assert lag <= base + g, ('credit', i); assert lag + N*wait(belt[i]) <= base + 5*Q[i], ('wait', i, float(lag), a, float(base))
            best = min(best, base + g - lag)
    return best, most, big
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 30); n = first = int(sys.argv[2]) if len(sys.argv) > 2 else 0
    lo, hi, bg = F(10**9), F(0), F(0)
    while time.time() < end:
        rng = random.Random(n); N = F(3, 4) if n % 3 else F(rng.randrange(1, 76), 100)
        x, y, z = run(rng, n % 2, N, 6000); lo, hi, bg = min(lo, x), max(hi, y), max(bg, z); n += 1
    print(n - first, 'runs fine; least slack', float(lo), 'largest psi', float(hi), 'of', K, 'most behind', float(bg))
