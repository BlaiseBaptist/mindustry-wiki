# Tests the invariant of the two-weaver proof on random and nasty supplies: python3 explore/phase/invariant2.py [seconds]
# The 4x3 with gates: sand goes to weaver 0 first, thorium to weaver 1 first; both weavers give onto one belt.
# After explore/pyratite/invariant2.py (claude/bend2-pyratite bf788717). New: sharp. Units: D = 1.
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
gapmemo = {}
def gap(st):
    # visits before the belt can hand an item on, the handing one included; at most 5
    if st not in gapmemo:
        t = st; j = 1
        while j < 5:
            u = visit(t, 1, QUICK)
            if len(u[0]) < len(t[0]): break
            t = u; j += 1
        gapmemo[st] = j
    return gapmemo[st]
NEED, Q, FIRST, CAP = [10, 4], [12, 30], [0, 1], 30
TOP, C = 1590, [831, 0]; T0 = 1468 + 119
def run(rng, flt, N, ticks):
    kinds = ['full', 'least', 'burst', 'random', 'long']
    st = [[0, 0], [0, 0]]; k = [0, 0]; p = [0, 0]; r = [119, 119]
    belt = [((), ONE)] * 2; out = ((), ONE)
    lv = [0] * 2; owe = [F(0)] * 2; lag = F(0); sell = F(0)
    base = rng.randrange(5); M = (-base) % 5
    order = ['m0', 'm1', 0, 1, 'o']; rng.shuffle(order); mode = [rng.choice(kinds) for _ in range(2)]
    slack = [10**9] * 4; T1 = 1468; most = 0
    def sharp(i, ua, ul, where):
        # 5 a + r + (5 - gap) + ul <= 224 + ua, or lag + r <= T0 + 2 ua
        a = st[i][0]; x = 224 + ua - ul - (5 * a + r[i] + 5 - gap(belt[0])); y = T0 + 2 * ua - lag - r[i]
        slack[2] = min(slack[2], max(x, y) if y < 0 or x < 0 else 10**9); assert x >= 0 or y >= 0, (where, i, a, r[i], gap(belt[0]), float(lag), x, float(y))
    for tick in range(ticks):
        fire = (tick + base) % 5 == 0
        if rng.random() < .003: mode[rng.randrange(2)] = rng.choice(kinds)
        if rng.random() < .01: rng.shuffle(order)
        lag += N; sell += N
        for i in range(2):
            must = owe[i] + N / Q[i] >= 1
            come = must or {'full': True, 'least': False, 'burst': tick % 400 < 40, 'random': rng.random() < .05, 'long': tick % 2600 < 1300}[mode[i]]
            lv[i] += come
            while lv[i] >= 1 and enter(belt[i]): belt[i] = enter(belt[i]); lv[i] -= 1
            lv[i] = min(lv[i], 5)
            owe[i] = F(0) if lv[i] == 5 else max(F(0), owe[i] + N / Q[i] - come)
        u3 = 1; seen = 0; ua = [1, 1]; ul = int(len(belt[0][0]) > 0)
        for i in (0, 1): sharp(i, 1, 1, 'start')
        def put():
            nonlocal out, M
            if not enter(out): return False
            w0 = wait(out, SLOW); out = enter(out); assert wait(out, SLOW) <= w0 + 24, 'rise'
            M += 25; return True
        for e in order:
            if e in ('m0', 'm1'):
                m = int(e[1])
                if tick and all(st[m][i] >= NEED[i] for i in range(2)) and k[m] <= 29:
                    if flt: p2 = rounded(p[m] + 8947849); end = p2 >= 1 << 30
                    else: p2 = p[m] + 1; end = p2 >= 120
                    lag = max(F(0), lag - 1)
                    if end:
                        assert r[m] == 0; r[m] = 119; p[m] = p2 - ((1 << 30) if flt else 120)
                        for i in range(2): st[m][i] -= NEED[i]
                        if not put(): k[m] += 1
                    else: p[m] = p2; r[m] = max(r[m] - 1, 0)
                else:
                    slack[3] = min(slack[3], TOP - lag); assert lag <= TOP, ('idle', float(lag))
                    if tick and st[m][0] >= 10: assert lag <= T1, ('idle for thorium', float(lag))
                if fire and k[m]:
                    if put(): k[m] -= 1
                    else: assert M > 0, 'should be open'
                seen += 1; ua[m] = 0
            elif e == 'o':
                n = len(out[0]); out = visit(out, 1, SLOW); sell -= 120 * (n - len(out[0])); u3 = 0
            else:
                f = FIRST[e]; room = [st[m][e] < CAP for m in (0, 1)]
                b = visit(belt[e], any(room), QUICK)
                if len(b[0]) < len(belt[e][0]): st[f if room[f] else 1 - f][e] += 1
                belt[e] = b
                if e == 0: ul = 0
            for i in (0, 1): sharp(i, ua[i], ul, e)
            assert wait(out, SLOW) <= max(0, M + u3 - 1), 'outlet wait'
            assert 80 * (25 * sum(k) + M) <= 400 + 25 * sum(r) + 25 * seen, 'pending'
        if M: M -= 1
        else: assert sum(k) == 0; M = 4
        most = max(most, sum(k))
        assert lag <= TOP, ('lag', float(lag))
        if not flt: assert sell + sum(r) <= lag + 120 * (len(out[0]) + sum(k)) + 238, 'sold'
        for i in range(2):
            bs = Q[i] * (st[0][i] + st[1][i] + len(belt[i][0])) + sum(r) + C[i]
            g = Q[i] * (lv[i] + owe[i]); assert g <= 5 * Q[i]
            assert lag <= bs + g, ('credit', i)
            assert lag + N * wait(belt[i], QUICK) <= bs + 5 * Q[i], ('wait', i)
            slack[0] = min(slack[0], bs + g - lag)
        slack[1] = min(slack[1], TOP - lag)
    return slack + [-most]
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 40); n = 0; low = [10**9] * 5
    while time.time() < end:
        rng = random.Random(n); N = rng.choice([F(2), F(2), F(1), F(199, 100), F(14, 9)])
        low = [min(a, b) for a, b in zip(low, run(rng, n % 2, N, 6000))]; n += 1
    print(n, 'runs of 6000 ticks, invariant held, least slack', *[float(x) for x in low[:4]], 'most waiting', -low[4])
