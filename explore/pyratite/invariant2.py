# Tests the invariant of the two-mixer proof on random and nasty supplies: python3 explore/pyratite/invariant2.py [seconds]
# The 4x3 with gates (cost 174): lead and coal go to mixer 0 first, sand to mixer 1 first; both give onto one belt.
import random, sys, time
from fractions import Fraction as F
from gen_belt import visit, enter, ready, ONE
from clock import rounded
SLOW, QUICK = 18790482, 43003360
memo = {}
def wait(st, sp):
    k = (st, sp)
    if k not in memo:
        n, t = 0, st
        while not ready(t, False): t = visit(t, 1, sp); n += 1
        memo[k] = n
    return memo[k]
NEED, Q, FIRST = [2, 2, 1], [40, 40, 80], [0, 1, 0]
def run(rng, flt, N, C, top, ticks):
    kinds = ['full', 'least', 'burst', 'random']
    st = [[0, 0, 0], [0, 0, 0]]; k = [0, 0]; p = [0, 0]; r = [79, 79]
    belt = [((), ONE)] * 3; out = ((), ONE); w = 0
    lv = [0] * 3; owe = [F(0)] * 3; lag = F(0); sell = F(0)
    base = rng.randrange(5); M = (-base) % 5
    order = ['m0', 'm1', 0, 1, 2, 'o']; mode = [rng.choice(kinds) for _ in range(3)]
    slack = [10**9, 10**9]; most = 0
    for tick in range(ticks):
        fire = (tick + base) % 5 == 0
        assert (tick + base + M) % 5 == 0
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
        u3 = 1; seen = 0
        def put():
            nonlocal out, w, M
            if not enter(out): return False
            w0 = wait(out, SLOW); out = enter(out); assert wait(out, SLOW) <= w0 + 24, 'rise'
            M += 25; return True
        for e in order:
            if e in ('m0', 'm1'):
                m = int(e[1])
                if tick and all(st[m][i] >= NEED[i] for i in range(3)) and k[m] <= 9:
                    if flt: p2 = rounded(p[m] + 13421773); end = p2 >= 1 << 30
                    else: p2 = p[m] + 1; end = p2 >= 80
                    lag = max(F(0), lag - 1)
                    if end:
                        assert r[m] == 0; r[m] = 79; p[m] = p2 - ((1 << 30) if flt else 80)
                        for i in range(3): st[m][i] -= NEED[i]
                        if not put(): k[m] += 1
                    else: p[m] = p2; r[m] = max(r[m] - 1, 0)
                else: assert lag <= top, ('idle', float(lag))
                if fire and k[m]:
                    if put(): k[m] -= 1
                    else: assert M > 0, 'should be open'
                seen += 1
            elif e == 'o':
                n = len(out[0]); out = visit(out, 1, SLOW); sell -= 80 * (n - len(out[0])); u3 = 0
            else:
                f = FIRST[e]; room = [st[m][e] < 10 for m in (0, 1)]
                b = visit(belt[e], any(room), QUICK)
                if len(b[0]) < len(belt[e][0]): st[f if room[f] else 1 - f][e] += 1
                belt[e] = b
            assert wait(out, SLOW) <= max(0, M + u3 - 1), 'outlet wait'
            assert 80 * (25 * sum(k) + M) <= 400 + 25 * sum(r) + 25 * seen, 'pending'
        if M: M -= 1
        else: assert sum(k) == 0; M = 4
        most = max(most, sum(k))
        assert lag <= top, ('lag', float(lag))
        if not flt: assert sell + sum(r) <= lag + 80 * (len(out[0]) + sum(k)) + 158, 'sold'
        for i in range(3):
            bs = Q[i] * (st[0][i] + st[1][i] + len(belt[i][0])) + sum(r) + C[i]
            g = Q[i] * (lv[i] + owe[i]); assert g <= 5 * Q[i]
            assert lag <= bs + g, ('credit', i)
            assert lag + N * wait(belt[i], QUICK) <= bs + 5 * Q[i], ('wait', i)
            slack[0] = min(slack[0], bs + g - lag)
        slack[1] = min(slack[1], top - lag)
    return slack + [-most]
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 40); n = 0; low = [10**9] * 3
    while time.time() < end:
        rng = random.Random(n); N = rng.choice([F(2), F(2), F(1), F(199, 100), F(14, 9)])
        low = [min(a, b) for a, b in zip(low, run(rng, n % 2, N, [680, 680, 0], 1598, 4000))]; n += 1
    print(n, 'runs of 4000 ticks, invariant held, least slack', float(low[0]), float(low[1]), 'most waiting', -low[2])
