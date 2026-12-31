# Tests the invariant of the two-mixer proof on random and nasty supplies: python3 explore/blast/invariant2.py [seconds]
# The 2x6 (cost 117): each sorter takes the mixers in turn; mixer 0 gives onto the outlet belt from behind or from the side.
# far: the last item on the outlet belt is at most so many visits from its end (BlastExitLaws.bend).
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
NEED, Q = [1, 1], [80, 80]
def run(rng, flt, N, C, top, ticks):
    kinds = ['full', 'least', 'burst', 'random']
    st = [[0, 0], [0, 0]]; flip = [0, 0]; far = 0; k = [0, 0]; p = [0, 0]; r = [79, 79]
    belt = [((), ONE)] * 2; out = ((), ONE); w = 0
    lv = [0] * 2; owe = [F(0)] * 2; lag = F(0); sell = F(0)
    base = rng.randrange(5); M = (-base) % 5
    order = ['m0', 'm1', 0, 1, 'o']; mode = [rng.choice(kinds) for _ in range(2)]
    slack = [10**9, 10**9]; most = 0
    for tick in range(ticks):
        fire = (tick + base) % 5 == 0
        assert (tick + base + M) % 5 == 0
        if rng.random() < .003: mode[rng.randrange(2)] = rng.choice(kinds)
        if rng.random() < .01: rng.shuffle(order)
        lag += N; sell += N
        for i in range(2):
            must = owe[i] + N / Q[i] >= 1
            come = must or {'full': True, 'least': False, 'burst': tick % 400 < 40, 'random': rng.random() < .05}[mode[i]]
            lv[i] += come
            while lv[i] >= 1 and enter(belt[i]): belt[i] = enter(belt[i]); lv[i] -= 1
            lv[i] = min(lv[i], 5)
            owe[i] = F(0) if lv[i] == 5 else max(F(0), owe[i] + N / Q[i] - come)
        u3 = 1; seen = 0
        def put(m):
            nonlocal out, far, M
            if not enter(out): assert far >= 18, 'far'; return False
            side = m == 0 and out[1] > 375809632 and rng.random() < .5
            out = (out[0] + (1 << 28 if side else 0,), out[1])
            far = max(29, 12 + far); M += 15; return True
        for e in order:
            if e in ('m0', 'm1'):
                m = int(e[1])
                if tick and all(st[m][i] >= NEED[i] for i in range(2)) and k[m] <= 9:
                    if flt: p2 = rounded(p[m] + 13421773); end = p2 >= 1 << 30
                    else: p2 = p[m] + 1; end = p2 >= 80
                    lag = max(F(0), lag - 1)
                    if end:
                        assert r[m] == 0; r[m] = 79; p[m] = p2 - ((1 << 30) if flt else 80)
                        for i in range(2): st[m][i] -= NEED[i]
                        if not put(m): k[m] += 1
                    else: p[m] = p2; r[m] = max(r[m] - 1, 0)
                else: assert lag <= top, ('idle', float(lag))
                if fire and k[m]:
                    if put(m): k[m] -= 1
                    else: assert M > 0, 'should be open'
                seen += 1
            elif e == 'o':
                n = len(out[0]); out = visit(out, 1, SLOW); sell -= 80 * (n - len(out[0])); u3 = 0; far = max(0, far - 1)
            else:
                f = flip[e]; room = [st[m][e] < 10 for m in (0, 1)]
                b = visit(belt[e], any(room), QUICK)
                if len(b[0]) < len(belt[e][0]):
                    g = f if room[f] else 1 - f; st[g][e] += 1; flip[e] = f ^ all(room)
                belt[e] = b
            assert far <= 17 + max(0, M + u3 - 1), 'outlet wait'
            assert 240 * sum(k) + 80 * (M // 5) + 16 * (M % 5) + 3 * (2 - seen) <= 86 + 3 * sum(r), 'pending'
        if M: M -= 1
        else: assert sum(k) == 0; M = 4
        most = max(most, sum(k))
        assert lag <= top, ('lag', float(lag))
        if not flt: assert sell + sum(r) <= lag + 80 * (len(out[0]) + sum(k)) + 158, 'sold'
        for i in range(2):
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
        low = [min(a, b) for a, b in zip(low, run(rng, n % 2, N, [0, 0], 1598, 4000))]; n += 1
    print(n, 'runs of 4000 ticks, invariant held, least slack', float(low[0]), float(low[1]), 'most waiting', -low[2])
