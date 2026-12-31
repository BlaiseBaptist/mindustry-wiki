# Tests the invariant of the proof that the 4x3 (pyratite mixer P and blast mixer B) keeps up, on random and nasty
# supplies, orders and both timings: python3 explore/blast/chain/invariant.py [seconds]
import os, random, sys, time
from fractions import Fraction as F
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from gen_belt import visit, enter, ready, ONE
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
# lines: maker, need, worth, C, speed, most
LINES = {'S': (0, 2, 40, 280, SLOW, 35), 'K': (0, 1, 80, 0, QUICK, 15), 'L': (0, 2, 40, 280, QUICK, 15), 'D': (1, 1, 80, 81, SLOW * 0 + QUICK, 15)}
TOP = [719, 800]
CLK = {}
def clock(n, flt):
    """k, p, r, c after n steps: crafts, progress, steps left at least, steps left at most."""
    l = CLK.setdefault(flt, [(0, 0, 79, 81)])
    while len(l) <= n:
        k, p, r, c = l[-1]
        p2 = rounded(p + 13421773) if flt else p + 1; full = 1 << 30 if flt else 80
        if p2 < full: assert c > 1; l.append((k, p2, max(r - 1, 0), c - 1))
        else: assert r == 0; l.append((k + 1, p2 - full, 79, 81))
    return l[n]
def run(rng, flt, N, ticks):
    kinds = ['full', 'least', 'burst', 'random', 'least', 'full']
    n = [0, 0]; asked = F(0); y = e = 0; s = {x: 0 for x in LINES}; b = {x: ((), ONE) for x in LINES}
    lv = {x: 0 for x in LINES}; ow = {x: F(0) for x in LINES}; mode = {x: rng.choice(kinds) for x in LINES}
    out = ((), ONE); m = 0; g = 0; order = ['P', 'B', 'S', 'K', 'L', 'D', 'O']; clk = 0; long = rng.choice([400, 3000, 9000])
    low = [10**9] * 4
    for tick in range(ticks):
        clk = (clk + 1) % 20; fire = clk % 5 == 0
        if rng.random() < .002: mode[rng.choice('SKLD')] = rng.choice(kinds)
        if rng.random() < .02: rng.shuffle(order)
        asked += N
        for x, (mk, need, q, C, sp, most) in LINES.items():
            must = ow[x] + N / q >= 1
            come = must or {'full': True, 'least': False, 'burst': tick % long < long // 10, 'random': rng.random() < .05}[mode[x]]
            lv[x] += come
            while lv[x] and enter(b[x]): b[x] = enter(b[x]); lv[x] -= 1
            lv[x] = min(lv[x], 5)
            ow[x] = F(0) if lv[x] == 5 else max(F(0), ow[x] + N / q - come)
        u = dict.fromkeys(order, 1); fired = False
        def lag(i): return max(F(0), asked - n[i])
        def check():
            for x, (mk, need, q, C, sp, most) in LINES.items():
                k, p, r, c = clock(n[mk], flt); E = q * (lv[x] + ow[x]); assert E <= 5 * q
                h = C + q * (s[x] + len(b[x][0])) + r
                assert lag(mk) <= h + E, ('credit', x)
                assert lag(mk) + N * wait(b[x], sp) <= h + 5 * q + N * u[x], ('wait', x, float(lag(mk)), wait(b[x], sp), h, u[x])
                low[0] = min(low[0], h + E - lag(mk))
            kP, pP, rP, cP = clock(n[0], flt); kB, pB, rB, cB = clock(n[1], flt)
            assert kB == m + len(out[0]); assert kP == kB + y + e
            assert y == 0 or 800 + u['B'] <= 80 * e + rB + 1 + g, ('store', y, e, rB, g)
            if fire and not u['P']: assert g == 0
            assert not out[0] or wait(out, SLOW, True) + u['B'] <= rB + u['O'], 'outlet'
            for i, X in enumerate('PB'): assert lag(i) <= TOP[i] + N * u[X], ('top', i)
        check()
        for o in order:
            if o == 'P':
                k, p, r, c = clock(n[0], flt)
                if tick and y < 10 and all(s[x] >= LINES[x][1] for x in 'SKL'):
                    n[0] += 1
                    if clock(n[0], flt)[0] > k:
                        for x in 'SKL': s[x] -= LINES[x][1]
                        if e < 10: e += 1
                        else: y += 1
                else:
                    assert lag(0) <= TOP[0], ('idle P', y, float(lag(0)))
                    if y >= 10: low[1] = min(low[1], TOP[0] - lag(0)); assert n[0] - n[1] >= 721
                if fire:
                    g = 0
                    if y and e < 10: y -= 1; e += 1
                u['P'] = 0
            elif o == 'B':
                k, p, r, c = clock(n[1], flt)
                if tick and s['D'] and e:
                    n[1] += 1
                    if clock(n[1], flt)[0] > k:
                        s['D'] -= 1; e -= 1; assert not out[0], 'outlet full'; out = enter(out)
                else:
                    if not e: assert y == 0 and n[0] <= n[1] + 80, ('lack', y, n)
                    assert lag(1) <= TOP[1], 'idle B'; low[2] = min(low[2], TOP[1] - lag(1))
                u['B'] = 0
            elif o == 'O':
                a = len(out[0]); out = visit(out, 1, SLOW); m += a - len(out[0]); u['O'] = 0
            else:
                b2 = visit(b[o], s[o] < 10, LINES[o][4]); s[o] += len(b[o][0]) - len(b2[0]); b[o] = b2; u[o] = 0
            check()
        g += 1; assert g <= 5 or y == 0
        if g > 5: g = 5 # nothing stored
        if y: assert 800 <= 80 * e + clock(n[1], flt)[2] + g
        low[3] = min(low[3], g)
    return low
if __name__ == '__main__':
    end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 40); k = 0; low = [10**9] * 4
    while time.time() < end:
        rng = random.Random(k); N = rng.choice([F(1), F(1), F(1, 2), F(99, 100), F(7, 9)])
        low = [min(a, c) for a, c in zip(low, run(rng, k % 2, N, 12000))]; k += 1
    print(k, 'runs of 12000 ticks, invariant held; least slack: supply', float(low[0]), 'P full', float(low[1]), 'B idle', float(low[2]))
