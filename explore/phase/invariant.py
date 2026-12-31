# Tests the invariant of the one-weaver proof on random and nasty supplies: python3 explore/phase/invariant.py [seconds]
# After explore/pyratite/invariant.py. Item 0 is thorium on a plain conveyor, item 1 sand on a titanium one.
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
NEED, Q, SP, CAP, TIME, GAIN = [4, 10], [30, 12], [SLOW, QUICK], 30, 120, 8947849
def run(rng, flt, N, C, B, ticks, seen):
    kinds = ['full', 'least', 'burst', 'random']
    st = [0, 0]; p = 0; r = TIME - 1
    belt = [((), ONE)] * 2; out = ((), ONE)
    lv = [0] * 2; owe = [F(0)] * 2; lag = F(0); sell = F(0)
    order = ['m', 0, 1, 'o']; mode = [rng.choice(kinds) for _ in range(2)]
    for tick in range(ticks):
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
            assert owe[i] < 1
        for e in order:
            if e == 'm':
                if tick and all(st[i] >= NEED[i] for i in range(2)):
                    if flt: p2 = rounded(p + GAIN); end = p2 >= 1 << 30
                    else: p2 = p + 1; end = p2 >= TIME
                    lag -= 1
                    if end:
                        assert r == 0, 'end'; r = TIME - 1; p = p2 - ((1 << 30) if flt else TIME)
                        for i in range(2): st[i] -= NEED[i]
                        assert not out[0], 'outlet'; out = enter(out)
                    else: p = p2; r = max(r - 1, 0)
                else: seen['idle'] = max(seen['idle'], lag)
            elif e == 'o':
                n = len(out[0]); out = visit(out, 1, SLOW); sell -= TIME * (n - len(out[0]))
            else:
                b = visit(belt[e], st[e] < CAP, SP[e])
                st[e] += len(belt[e][0]) - len(b[0]); belt[e] = b
        lag = max(lag, F(0))
        seen['lag'] = max(seen['lag'], lag)
        assert wait(out, SLOW, True) <= r, 'outlet late'
        if not flt: assert sell + r <= lag + TIME * len(out[0]) + TIME - 1, 'sold'
        for i in range(2):
            base = Q[i] * (st[i] + len(belt[i][0])) + r
            g = Q[i] * (lv[i] + owe[i]); assert g <= 5 * Q[i]
            seen['C%d' % i] = max(seen['C%d' % i], lag - base - g, lag + N * wait(belt[i], SP[i]) - base - 5 * Q[i])
            if st[i] >= CAP: seen['full%d' % i] = min(seen['full%d' % i], base)
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 40); n = 0
    seen = {'idle': 0, 'lag': 0, 'C0': -10**9, 'C1': -10**9, 'full0': 10**9, 'full1': 10**9}
    while time.time() < end:
        rng = random.Random(n); N = rng.choice([F(1), F(1), F(1, 2), F(99, 100), F(7, 9)])
        run(rng, n % 2, N, None, None, 4000, seen); n += 1
    print(n, 'runs of 4000 ticks', {k: float(v) for k, v in seen.items()})
