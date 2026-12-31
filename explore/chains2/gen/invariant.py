"""Tests the invariant for a pulverizer P that feeds a kiln B (print 1) on random and nasty supplies, orders and both timings, on a short
model of the print: python3 explore/chains2/gen/invariant.py [seconds]. Work in steps of P: N <= 1 is asked a tick, an item is 40."""
import random, sys, time
from fractions import Fraction as F
from gen_belt import visit, enter, ready, ONE
SLOW, QUICK = 18790482, 43003360
memo = {}
def wait(st, sp, empty=False):
    k = (st, sp, empty)
    if k not in memo:
        n, t = 0, st
        while not ready(t, empty): t = visit(t, 1, sp); n += 1
        memo[k] = n
    return memo[k]
TOPP, IDLEB, TOPB = 360, 402, 431
def run(rng, flt, N, ticks):
    """flt: a craft of P takes 40 or 41 steps, one of B 30 or 29, as chance has it (what ChainBeat allows); else 40 and 30."""
    kinds = ['full', 'least', 'burst', 'random', 'least', 'full']; odd = rng.choice([0, .01, .5, 1])
    tP = lambda: 40 + (flt and rng.random() < odd); tB = lambda: 30 - (flt and rng.random() < odd)
    eP, eB = tP(), tB(); sP = sB = 0; k = 0; n = 0; vP = vB = 0; Q = []
    asked = F(0); q = y = e = a = 0; b = {x: ((), ONE) for x in 'LD'}; lv = {x: 0 for x in 'LD'}; ow = {x: F(0) for x in 'LD'}
    mode = {x: rng.choice(kinds) for x in 'LD'}; out = ((), ONE); m = 0; g = 0; clk = 0; order = list('PBLDO'); long = rng.choice([400, 3000, 9000])
    low = {}
    def lo(nm, v): low[nm] = min(low.get(nm, 10**9), v); assert v >= 0, (nm, float(v))
    for tick in range(ticks):
        clk = (clk + 1) % 20; fire = clk % 5 == 0
        if rng.random() < .002: mode[rng.choice('LD')] = rng.choice(kinds)
        if rng.random() < .02 + .3 * (odd == 1): rng.shuffle(order)
        asked += N
        for x in 'LD':
            must = ow[x] + N / 40 >= 1
            come = must or {'full': True, 'least': False, 'burst': tick % long < long // 10, 'random': rng.random() < .05}[mode[x]]
            lv[x] += come
            while lv[x] and enter(b[x]): b[x] = enter(b[x]); lv[x] -= 1
            lv[x] = min(lv[x], 5); ow[x] = F(0) if lv[x] == 5 else max(F(0), ow[x] + N / 40 - come)
        u = dict.fromkeys(order, 1)
        def check():
            lagP, lagB = max(F(0), asked - n), max(F(0), asked - vB)
            assert n == vP + sP and sP <= 40 and sB <= 29; assert k == m + len(out[0]); assert len(Q) == y + e
            c = [vB] + Q; assert c[-1] == vP and all(40 <= j - i <= 41 for i, j in zip(c, c[1:])); assert vB <= (41 if flt else 40) * k
            for x, lag, st, R in (('L', lagP, q, max(0, 39 - sP)), ('D', lagB, a, 0)):
                h = 40 * (st + len(b[x][0])) + R
                lo('credit ' + x, h + 40 * (lv[x] + ow[x]) - lag); lo('wait ' + x, h + 200 + N * u[x] - lag - N * wait(b[x], QUICK))
            if y: lo('store', 30 * e + max(0, 28 - sB) + 1 + g - 299 - u['B'])
            if len(out[0]) == 1: lo('outlet', 29 - sB + u['O'] - wait(out, SLOW, True) - u['B'])
            if len(out[0]) == 2: assert u['O'] and wait(((out[0][0],), out[0][0]), SLOW, True) == 1 and out[0][1] == 0 and sB == 0
            assert len(out[0]) < 3
            lo('top P', TOPP + N * u['P'] - lagP); lo('top B', TOPB + N * u['B'] - lagB - 29 + sB)
        check()
        for o in order:
            lagP, lagB = max(F(0), asked - n), max(F(0), asked - vB)
            if o == 'P':
                if tick and y < 10 and q:
                    n += 1; sP += 1
                    if sP == eP:
                        Q.append(n); vP = n; sP = 0; eP = tP(); q -= 1
                        if e < 10: e += 1
                        else: y += 1
                else: lo('idle P', TOPP - lagP)
                if fire:
                    g = 0
                    if y and e < 10: y -= 1; e += 1
            elif o == 'B':
                if tick and a and e:
                    sB += 1
                    if sB == eB: sB = 0; eB = tB(); k += 1; vB = Q.pop(0); a -= 1; e -= 1; out = enter(out); assert out
                else: lo('idle B', IDLEB - lagB)
            elif o == 'O': r = len(out[0]); out = visit(out, 1, SLOW); m += r - len(out[0])
            else:
                r = len(b[o][0]); b[o] = visit(b[o], (q if o == 'L' else a) < 10, QUICK); r -= len(b[o][0])
                if o == 'L': q += r
                else: a += r
            u[o] = 0; check()
        g += 1
        if not y: g = min(g, 5)
        assert g <= 5
    return low
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 40); i = 0; low = {}
    while time.time() < end:
        rng = random.Random(i); r = run(rng, i % 2, rng.choice([F(1), F(1), F(1, 2), F(99, 100), F(7, 9)]), 8000); i += 1
        for a, b in r.items(): low[a] = min(low.get(a, b), b)
    print(i, 'runs of 8000 ticks, the invariant held; least slack:', {a: round(float(b), 2) for a, b in low.items()})
