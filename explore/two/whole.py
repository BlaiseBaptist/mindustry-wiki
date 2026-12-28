"""Tests the invariant that model/TwoRuns.bend proves (INVARIANT.md, "The form that is proved") after every
single block update of mini.py. A test, not a proof.  Usage: whole.py SEED RUNS TICKS [close]
close: every supply within 5 % above the use, in steps of 1 / 20000 of it."""
import random, sys
from mini import *
G = {3: 12, 6: 5, 7: 5}; NEW = {3: 29, 6: 13, 7: 13}; WAY = {3: 18790450, 6: 43003328, 7: 43003328}
CLOSE = 'close' in sys.argv
P = {6: 40, 7: 20}; CAP = {6: 799, 7: 459}; X2 = 236000000; Y2 = 50000000
def near(k, d, p): return p + d * WAY[k] >= ONE
class Whole(Two):
    def __init__(s, w, *a):
        super().__init__(*a); s.a, s.p = w; s.L = 2 * s.a; s.M = 3 * (1 + s.p)
        s.e = {3: 0, 6: 0, 7: 0}; s.g = {6: 0, 7: 0}; s.cc = [39, 39]; s.seen = set(); s.short = [False, False]
        s.D = 0; s.peak = 0; s.w = 0; s.psi = 0
    def T(s, k): return s.e[k] + G[k] * (len(s.b[k]) - 1) if s.b[k] else 0
    def E(s, k): return s.M * (P[k] * (sum(s.x[k]) + len(s.b[k])) + sum(s.cc)) + s.g[k]
    def need(s, ok, *what):
        if not ok: raise AssertionError((what, {k: v for k, v in vars(s).items()}))
    def push(s, k, y):
        n = len(s.b[k]); super().push(k, y); s.e[k] = max(s.e[k], NEW[k] - G[k] * n) if n else NEW[k]
def run(seed, ticks):
    rnd = random.Random(seed); p = rnd.randint(0, 11); a = rnd.choice([3 * (1 + p), 3 * (1 + p), rnd.randint(1, 3 * (1 + p))]); r = {}
    for k, m in ((6, 1), (7, 2)):
        q = 20000 if CLOSE else rnd.choice([1, 1, 7, 50, rnd.randint(1, 1000)]); lo, hi = m * a * q, 11 * (1 + p) * q
        r[k] = (lo + m * a * rnd.randint(0, 1000) if CLOSE else min(hi, rnd.choice([lo, lo, lo + 1, lo + lo // 50 + 1, hi, rnd.randint(lo, hi)])), 60 * (1 + p) * q)
    t = rnd.choice(['Float', 'Nominal']); s = Whole((a, p), t, rnd.choice(['gb', 'bg']), SLOW, rnd.choice(['gn', 'ng']))
    gain = 13421773 if t == 'Float' else 1; L, M = s.L, s.M
    for tick in range(ticks):
        E0 = {k: s.E(k) for k in (6, 7)}; K1 = {k: s.g[k] + L * s.T(k) <= (5 * P[k] + 0) * M + 7 * L for k in (6, 7)}
        g0 = dict(s.g); T0 = {k: s.T(k) for k in (6, 7)}; n0 = {k: len(s.b[k]) for k in (6, 7)}; x0 = {k: list(s.b[k]) for k in (6, 7)}
        for k in (6, 7):                       # an open entrance: the items are further than the ghost says
            if s.lo[k] >= GAP and 0 < n0[k] < 3: s.e[k] = min(s.e[k], {1: 8, 2: 7}[n0[k]])
            if n0[k] == 2 and s.lo[k] >= GAP: s.need(x0[k][0] >= X2, 'spacing')
        m0 = list(s.pr); keep = s.g; s.g = gain; s.start(r[6], r[7]); s.g = keep
        for k, c in ((6, s.c[0]), (7, s.c[1])):
            s.g[k] += L
            for _ in range(c): s.g[k] = max(0, s.g[k] - P[k] * M)
            s.g[k] = min(s.g[k], 5 * P[k] * M); s.need(s.g[k] * r[k][1] <= P[k] * M * s.l[k], 'credit', k)
        s.seen = set(); s.w = 0; stall = False; fire = s.fire; psi0 = s.psi; psi1 = 0 if fire else psi0 + 1
        def check():
            v = lambda k: int(k in s.seen or (k in s.x and False))
            for k in (3, 6, 7):
                b = s.b[k]; n = len(b)
                for j, q in enumerate(b): s.need(near(k, s.e[k] + G[k] * j, q), 'near', k)
                if n: s.need(near(k, s.T(k), s.lo[k]), 'low', k)
                else: s.need(s.lo[k] == ONE, 'low1')
                if k == 3 or n0 is None: continue
                s.need(s.g[k] <= 5 * P[k] * M and max(s.x[k]) <= 10, 'full')
                w, T, d, E = s.w, s.T(k), v(k), s.E(k)
                s.need(s.g[k] + L * (T + d) <= 5 * P[k] * M + 8 * L or M * (CAP[k] + 2 * T + 2 * d) <= E + M * w + 14 * M, 'K', k)
                s.need(E0[k] + L <= E + M * w or M * (CAP[k] + 2) <= E + M * w, 'line', k)
                for j in range(n - 1): s.need(b[j] >= X2 or b[j + 1] <= Y2, 'space', b)
            mm = sum(s.m); T, d = s.T(3), v(3)
            s.need(34 * mm + 2 * T + 2 * d <= 58 + sum(s.cc) + v(0) + v(1), 'out')
            for i in (0, 1):
                if s.m[i]: s.need(T + (psi1 if v(i) else psi0) + d >= 17, 'wait', i)
            s.need(s.w == v(0) + v(1) or s.E(6) < CAP[6] * M or s.E(7) < CAP[7] * M, 'stall')
            if t == 'Nominal':
                for i in (0, 1): s.need(s.pr[i] + s.cc[i] == 39, 'exact')
        check()
        while s.todo:
            k = s.todo[0]; b0 = len(s.b.get(k, [])); e0 = s.e.get(k); T1 = s.T(k) if k in s.e else 0; before = list(s.worked)
            keep = s.g; s.g = gain; s.next(); s.g = keep
            s.need(k not in s.seen, 'twice'); s.seen.add(k)
            if k < 2:
                if s.worked[k]:
                    s.w += 1
                    if s.made[k]: s.need(s.cc[k] == 0, 'early'); s.cc[k] = 39
                    else: s.need(t == 'Float' or s.cc[k] > 0, 'exact cc'); s.cc[k] = max(0, s.cc[k] - 1)
            elif k in s.e and b0:
                n = len(s.b[k])
                if n < b0: s.e[k] = max(0, T1 - 1 - G[k] * (n - 1)) if n else 0
                else: s.e[k] = max(0, e0 - 1)
            check()
        s.need({0, 1} <= s.seen and all(k in s.seen for k in (3, 6, 7) if s.b[k]), 'all')
        s.psi = psi1; s.order = s.done + s.todo; s.warm = True
        for k in (6, 7): s.need(E0[k] + L <= s.E(k) + M * s.w or M * CAP[k] <= s.E(k), 'Line', k)
        s.need(L <= M * s.w or s.E(6) < M * CAP[6] or s.E(7) < M * CAP[7], 'Reason')
        s.D = max(0, s.D + L - M * s.w); s.peak = max(s.peak, s.D / M)
    s.need(not s.lost, 'lost'); return s.peak
if __name__ == '__main__':
    seed, runs, ticks = map(int, sys.argv[1:4]); bad = 0; peak = 0
    for i in range(runs):
        try: peak = max(peak, run(seed * 1000003 + i, ticks))
        except AssertionError as e:
            bad += 1
            if bad <= 2: print('FAIL', i, str(e)[:700])
    print(runs, 'runs of', ticks, 'ticks,', bad, 'fail; most behind', round(peak))
