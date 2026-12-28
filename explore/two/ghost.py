"""Tests the invariant of INVARIANT.md after every single block update of mini.py. A test, not a proof.
Usage: ghost.py SEED RUNS TICKS [slow: the 2x6 only]"""
import random, sys
from mini import *
VS = {SLOW: (29, 12, 17), FAST: (13, 5, 7)}      # ticks to the end, ticks between items, open when at most
# the outlet: weight of a waiting silicon, base of its line, least ticks after a refusal
OUT = {SLOW: (17, 58, 18), FAST: (10, 26, 8)}
K, CC, CS = 360, 0, 40
class Ghost(Two):
    def __init__(s, w, *a):
        super().__init__(*a); s.wn, wd = w; s.R = 3 * wd        # the use: wn / wd silicon a second for the print
        s.T = {3: 0, 6: 0, 7: 0}; s.D = [0, 0]; s.cc = [39, 39]; s.lam = {6: 0, 7: 0}; s.vis = [0] * 11
        s.v = dict(s.v); s.psi = [0, 0]; s.peak = 0
    def need(s, ok, what):
        if not ok: raise AssertionError((what, vars(s)))
    def push(s, k, y):
        a, g, o = VS[s.v[k]]; super().push(k, y); s.T[k] = max(a, s.T[k] + g)
    def start(s, r1, r2):
        s.vis = [0] * 11; s.rates = {6: r1, 7: r2}; s.old = dict(s.l)
        s.D = [d + 2 * s.wn for d in s.D]; n0 = {k: len(s.b[k]) for k in (6, 7)}
        super().start(r1, r2); s.psi = [p + 1 for p in s.psi]
        for k, c, per in ((6, s.c[0], 40), (7, s.c[1], 20)):
            s.lam[k] += 2 * s.wn
            for _ in range(c): s.lam[k] = max(0, s.lam[k] - per * s.R)
            s.lam[k] = min(s.lam[k], 5 * per * s.R)
            s.need(s.lam[k] * s.rates[k][1] <= per * s.R * s.l[k], 'level')
        s.check()
    def next(s):
        pr, m = list(s.cc), list(s.m); full = {}
        k0 = s.todo[0]; items = len(s.b.get(k0, []))
        k = super().next(); s.need(not s.vis[k], 'twice'); s.vis[k] = 1
        if k < 2:
            if s.worked[k]:
                s.D[k] = max(0, s.D[k] - 2 * s.R)
                if s.made[k]: s.need(s.cc[k] == 0, 'early'); s.cc[k] = 39
                else: s.cc[k] = max(0, s.cc[k] - 1)
            if s.fire: s.psi[k] = 0
        elif k in s.T:
            stuck = k != 3 and s.b[k] and s.b[k][0] == ONE and min(s.x[k]) >= 10
            s.T[k] = 23 if stuck else max(0, s.T[k] - 1)
            if not s.b[k]: s.T[k] = 0
        s.check(); return k
    def check(s):
        R, wn = s.R, s.wn; M = sum(s.m); w, base, least = OUT[s.v[3]]
        for k, T in s.T.items():
            a, g, o = VS[s.v[k]]; n = len(s.b[k]); v = s.v[k] - 100
            for j, p in enumerate(s.b[k], 1):
                d = T - g * (n - j); s.need(d >= 0 and p + d * v >= ONE, ('belt', k))
            s.need(n == 0 or s.vis[k] or s.todo.count(k) == 1, ('visits', k))
            s.need(T > o or (len(s.b[k]) < 3 and s.lo[k] >= GAP), ('open', k))
        s.need(2 * (w * M + s.T[3]) + 2 * s.vis[3] <= base + sum(s.cc) + s.vis[0] + s.vis[1], 'out'); s.peak = max(s.peak, M)
        for i in (0, 1):
            if s.m[i]: s.need(s.T[3] + s.psi[i] >= least - s.vis[3], 'wait')
            pr = 39 - s.cc[i]; s.need(s.D[i] <= K * R + 2 * wn * (1 - s.vis[i]), 'K')
            for k, C, per in ((6, CC, 40), (7, CS, 20)):
                own = R * (C + 2 * per * s.x[k][i] + per * (int(s.f[k]) == i) + per * len(s.b[k])) - s.D[i] - 2 * R * pr
                e = max(0, s.T[k] - 7)
                s.need(own + s.lam[k] >= 0, ('A', k, i))
                s.need(own + 5 * per * R + 2 * wn * (1 - s.vis[k]) - 2 * wn * e >= 0, ('B', k, i))
def run(seed, ticks):
    rnd = random.Random(seed); wd = rnd.randint(1, 12); wn = rnd.choice([3 * wd, 3 * wd, rnd.randint(1, 3 * wd)])
    r = []
    for m in (1, 2):                                             # coal wn/wd, sand twice that, or more, up to 11
        k = rnd.choice([1, 1, 7, 50, rnd.randint(1, 1000)]); lo, hi = m * wn * k, 11 * wd * k
        num = min(hi, rnd.choice([lo, lo, lo + 1, lo + lo // 50 + 1, hi, rnd.randint(lo, hi)])); r.append((num, 60 * wd * k))
    a = (rnd.choice(['Float', 'Nominal']), rnd.choice(['gb', 'bg']), SLOW if 'slow' in sys.argv else rnd.choice([SLOW, FAST, FAST]), rnd.choice(['gn', 'ng']))
    g = Ghost((wn, wd), *a)
    if a[2] == FAST: g.order = [0, 3, 1, 6, 7, 8, 9, 10]
    for t in range(ticks): g.tick(*r)
    assert not g.lost
    return g.peak
if __name__ == '__main__':
    seed, runs, ticks = map(int, sys.argv[1:4]); bad = peak = 0
    for i in range(runs):
        try: peak = max(peak, run(seed * 1000003 + i, ticks))
        except AssertionError as e:
            bad += 1
            if bad <= 3: print('FAIL', i, str(e)[:900])
    print(runs, 'runs of', ticks, 'ticks,', bad, 'break the invariant; most silicon waiting', peak)
