# Tests the invariant of the one-mixer proof (REPORT.md) on random and nasty supplies: python3 explore/pyratite/invariant.py [seconds]
import random, sys, time
from fractions import Fraction as F
from gen_belt import visit, enter, ready, ONE, GAP
from clock import rounded
SLOW, QUICK = 18790482, 43003360
memo = {}
def wait(st, sp, empty=False):
    k = (st, sp, empty)
    if k not in memo:
        n, t = 0, st
        while not ready(t, empty): t = visit(t, 1, sp); n += 1
        memo[k] = n
    return memo[k]
NEED, Q, SP = [2, 2, 1], [40, 40, 80], [QUICK, SLOW, QUICK]
def run(rng, flt, N, C, B, ticks):
    kinds = ['full', 'least', 'burst', 'random']
    st = [0, 0, 0]; p = 0; r = 79
    belt = [((), ONE)] * 3; out = ((), ONE)
    lv = [0] * 3; owe = [F(0)] * 3; lag = F(0); slack = F(10**9); sell = F(0)
    order = ['m', 0, 1, 2, 'o']; mode = [rng.choice(kinds) for _ in range(3)]
    for tick in range(ticks):
        if rng.random() < .003: mode[rng.randrange(3)] = rng.choice(kinds)
        if rng.random() < .01: rng.shuffle(order)
        lag += N; sell += N
        for i in range(3):
            must = owe[i] + N / Q[i] >= 1
            come = must or {'full': True, 'least': False, 'burst': tick % 400 < 40, 'random': rng.random() < .05}[mode[i]]
            lv[i] += come
            while lv[i] >= 1 and enter(belt[i]): belt[i] = enter(belt[i]); lv[i] -= 1
            lv[i] = min(lv[i], 5)
            owe[i] = F(0) if lv[i] == 5 else max(F(0), owe[i] + N / Q[i] - come)
            assert owe[i] < 1
        for e in order:
            if e == 'm':
                if tick and all(st[i] >= NEED[i] for i in range(3)):
                    if flt: p2 = rounded(p + 13421773); end = p2 >= 1 << 30
                    else: p2 = p + 1; end = p2 >= 80
                    lag -= 1
                    if end:
                        assert r == 0, 'end'; r = 79; p = p2 - ((1 << 30) if flt else 80)
                        for i in range(3): st[i] -= NEED[i]
                        assert not out[0], 'outlet'; out = enter(out)
                    else: p = p2; r = max(r - 1, 0)
                else: assert lag <= B, ('idle', float(lag))
            elif e == 'o':
                n = len(out[0]); out = visit(out, 1, SLOW); sell -= 80 * (n - len(out[0]))
            else:
                b = visit(belt[e], st[e] < 10, SP[e])
                st[e] += len(belt[e][0]) - len(b[0]); belt[e] = b
        lag = max(lag, F(0))
        assert lag <= B, ('lag', float(lag))
        assert wait(out, SLOW, True) <= r, 'outlet late'
        if not flt: assert sell + r <= lag + 80 * len(out[0]) + 79, 'sold'
        for i in range(3):
            base = Q[i] * (st[i] + len(belt[i][0])) + r + C[i]
            g = Q[i] * (lv[i] + owe[i]); assert g <= 5 * Q[i]
            assert lag <= base + g, ('credit', i, float(lag - base - g))
            assert lag + N * wait(belt[i], SP[i]) <= base + 5 * Q[i], ('wait', i)
            slack = min(slack, base + g - lag)
    return slack
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 40); n = 0; low = 10**9
    while time.time() < end:
        rng = random.Random(n); N = rng.choice([F(1), F(1), F(1, 2), F(99, 100), F(7, 9)])
        low = min(low, run(rng, n % 2, N, [150, 150, 0], 719, 4000)); n += 1
    print(n, 'runs of 4000 ticks, invariant held, least slack', float(low))
