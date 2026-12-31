# Tests the invariant of the two-smelter proof on random and nasty supplies: python3 explore/surge/invariant2.py [seconds] [seed]
# The 6x4 with two gates and two sorters (k2-6x4.json, cost 491). In quarters of a work step, as in invariant.py.
# After explore/pyratite/invariant2.py of claude/bend2-pyratite.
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
NEED, Q, FIRST = [3, 4, 2, 3], [100, 75, 150, 100], [1, 0, 1, 0]  # copper, lead, titanium, silicon; FIRST is drawn anew in every run
C, TOP, V, D = [470, 1620, 0, 470], 4942, 300, 4
R0 = 74
climb = 0
def run(rng, flt, N, ticks):
    global climb
    J = range(4); kinds = ['full', 'least', 'burst', 'random']; first = [rng.randrange(2) for _ in J]
    st = [[0] * 4, [0] * 4]; k = [0, 0]; p = [0, 0]; r = [R0, R0]
    belt = [((), ONE)] * 4; out = ((), ONE)
    lv = [0] * 4; owe = [F(0)] * 4; lag = F(0); sell = F(0)
    base = rng.randrange(5); M = (-base) % 5
    order = ['m0', 'm1', 0, 1, 2, 3, 'o']; mode = [rng.choice(kinds) for _ in J]
    slack = [10**9, 10**9]; most = 0
    for tick in range(ticks):
        fire = (tick + base) % 5 == 0
        if rng.random() < .003: mode[rng.randrange(4)] = rng.choice(kinds)
        if rng.random() < .01: rng.shuffle(order)
        lag += N; sell += N
        for i in J:
            must = owe[i] + N / Q[i] >= 1
            come = must or {'full': True, 'least': False, 'burst': tick % 400 < 40, 'random': rng.random() < .05}[mode[i]]
            lv[i] += come
            while lv[i] >= 1 and enter(belt[i]):
                w0 = wait(belt[i], QUICK); belt[i] = enter(belt[i]); lv[i] -= 1; climb = max(climb, wait(belt[i], QUICK) - w0)
            lv[i] = min(lv[i], 5)
            owe[i] = F(0) if lv[i] == 5 else max(F(0), owe[i] + N / Q[i] - come)
        u3 = 1; seen = 0
        def put():
            nonlocal out, M
            if not enter(out): return False
            w0 = wait(out, SLOW); out = enter(out); assert wait(out, SLOW) <= w0 + 12, 'rise'
            M += 15; return True
        for e in order:
            if e in ('m0', 'm1'):
                m = int(e[1])
                if tick and all(st[m][i] >= NEED[i] for i in J) and k[m] <= 19:
                    if flt: p2 = rounded(p[m] + 14316558); end = p2 >= 1 << 30
                    else: p2 = p[m] + 1; end = p2 >= 75
                    lag = max(F(0), lag - D)
                    if end:
                        assert r[m] == 0; r[m] = R0; p[m] = p2 - ((1 << 30) if flt else 75)
                        for i in J: st[m][i] -= NEED[i]
                        if not put(): k[m] += 1
                    else: p[m] = p2; r[m] = max(r[m] - 1, 0)
                else: assert lag <= TOP, ('idle', float(lag))
                if fire and k[m]:
                    if put(): k[m] -= 1
                    else: assert M > 0, 'should be open'
                seen += 1
            elif e == 'o':
                n = len(out[0]); out = visit(out, 1, SLOW); sell -= V * (n - len(out[0])); u3 = 0
            else:
                f = first[e]; room = [st[m][e] < 20 for m in (0, 1)]
                b = visit(belt[e], any(room), QUICK)
                if len(b[0]) < len(belt[e][0]): st[f if room[f] else 1 - f][e] += 1
                belt[e] = b
            assert wait(out, SLOW) <= max(0, M + u3 - 1), 'outlet wait'
            assert 75 * (15 * sum(k) + M) <= 375 + 15 * sum(r) + 15 * seen, ('pending', k, M, r, seen)
        if M: M -= 1
        else: assert sum(k) == 0; M = 4
        most = max(most, sum(k))
        assert lag <= TOP, ('lag', float(lag))
        if not flt: assert sell + D * sum(r) <= lag + V * (len(out[0]) + sum(k)) + 2 * R0 * D, 'sold'
        for i in J:
            bs = Q[i] * (st[0][i] + st[1][i] + len(belt[i][0])) + D * sum(r) + C[i]
            g = Q[i] * (lv[i] + owe[i]); assert g <= 5 * Q[i]
            assert lag <= bs + g, ('credit', i)
            assert lag + N * wait(belt[i], QUICK) <= bs + 5 * Q[i], ('wait', i)
            slack[0] = min(slack[0], bs + g - lag)
        slack[1] = min(slack[1], TOP - lag)
    return slack + [-most]
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 40); n = int(sys.argv[2]) if len(sys.argv) > 2 else 0; low = [10**9] * 3; n0 = n
    while time.time() < end:
        rng = random.Random(n); N = rng.choice([F(8), F(8), F(4), F(799, 100), F(56, 9)])
        low = [min(a, b) for a, b in zip(low, run(rng, n % 2, N, 4000))]; n += 1
    print(n - n0, 'runs of 4000 ticks, invariant held, least slack', float(low[0]), float(low[1]), 'most waiting', -low[2], 'climb', climb)
