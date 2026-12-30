# Tests the invariant of model/OneAny.bend on random uneven arrivals. Not a proof.
# ghost2.py's clause K counts the backlog as level * D + owed, in 1/D of an item (D: the guarantee's denominator).
# usage: python3 ghost_any.py SEED RUNS TICKS
import copy, random, sys
import ghost2, mini
from mini import ONE, GAP
def lens(s, V):                   # what check() reads: s.l in the guarantee's units
    c = copy.copy(s); c.l = V; return c
def run(gs, kd, md, T, rng):
    s = mini.S(); g = ghost2.Gh()
    g.cc = 39; g.sig = 70; g.r = 0; g.kd = kd; g.md = md; g.d = {1: [], 2: []}; g.tu = {1: 40, 2: 20}; g.d3 = 0
    ghost2.UNIT = {k: gs[k][1] for k in gs}
    owe = {1: 0, 2: 0}; bad = 0; work = 0; mode = {1: 0, 2: 0}; left = {1: 0, 2: 0}; low = 70; full = 0
    base = ghost2.check
    for t in range(T):
        came = {}
        for k in (1, 2):
            n, D = gs[k]
            if left[k] == 0: mode[k] = rng.choice('laerb'); left[k] = rng.randint(1, 400)
            left[k] -= 1
            stuck = s.l[k] == 5 and (s.lo[k] < GAP or len(s.b[k]) == 3)
            must = n + owe[k] >= D and not stuck
            m = mode[k]
            came[k] = 1 if must or m == 'a' or (m == 'e' and rng.random() < .5) or (m == 'r' and rng.random() < n / D) or (m == 'b' and t % 60 < 8) else 0
        h = {k: max(gs[k][0] + owe[k] - gs[k][1], 0) if came[k] else gs[k][0] + owe[k] for k in (1, 2)}
        def check(s_, g_, vS, vB, tag, t_):
            V = {k: s.l[k] * gs[k][1] + (0 if s.l[k] >= 5 else h[k]) for k in (1, 2)}
            return base(lens(s, V), g_, vS, vB, tag, t_)
        ghost2.check = check
        out = []
        w = ghost2.gtick(s, g, (came[1], 1), (came[2], 1), t, lambda b, tag: out.append((tag, b)) if b else None)
        ghost2.check = base
        for k in (1, 2):
            owe[k] = 0 if s.l[k] >= 5 else h[k]; full += s.l[k] >= 5
            assert owe[k] < gs[k][1]
        if out:
            bad += 1
            if bad < 3: print('BAD', gs, kd, md, t, out[:2])
        work += bool(w); low = min(low, g.sig)
        if md * work + 70 * md + md < kd * (t + 1): bad += 1
    return bad, low, full
rng = random.Random(int(sys.argv[1])); tot = 0; low = 99; fulls = 0
for _ in range(int(sys.argv[2])):
    md = rng.choice([1, 2, 3, 7, 40, 97, 1000]); kd = md if rng.random() < .5 else rng.randint(1, md)
    def rate(P):
        D = 60 * rng.randint(1, 30); n = -(-kd * D // (P * md)) + rng.choice([0, 0, 0, 1, 5, 30, D // 10])
        return min(n, D), D
    b, l, f = run({1: rate(40), 2: rate(20)}, kd, md, int(sys.argv[3]), rng); tot += b > 0; low = min(low, l); fulls += f
print('runs with a violation', tot, 'lowest allowance', low, 'full ticks', fulls)
