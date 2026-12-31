"""Runs one maker with one belt in (slag, oil, cryofluid) by the tick model's rules
with random order, clocks and uneven supply, and checks the invariant of
FluidSums.bend after every single update. After explore/graphite/proof/trial.py.

  python3 explore/fluids/proof/trial.py RUNS TICKS [SEED]
"""
import random
import sys

ONE, GAP, K = 536870912, 214748368, 60

# gain, full, ticks a craft (most for slag and oil, least for cryofluid), counted in crafts, belt speed
MAKERS = {'slag': (53687092, 1 << 29, 10, True, 'fast'), 'oil': (26843546, 1 << 29, 20, True, 'slow'),
          'cryofluid': (8947849, 1 << 30, 120, False, 'slow')}
SPEED = {'slow': 18790482, 'fast': 43003360}


def rounded(s):
    if s < 1 << 24:
        return s
    sh = s.bit_length() - 24
    q, r = s >> sh, s & ((1 << sh) - 1)
    half = 1 << (sh - 1)
    if r > half or (r == half and q & 1):
        q += 1
    return q << sh


def above(a, b):
    return rounded(a - b) if b < a else 0


def trial(rng, ticks, name, tight=0):
    gain, full, C, crafts, sp = MAKERS[name]
    s = SPEED[sp]
    v = s - 32
    E = -(-ONE // v)
    h = -(-(GAP + 96) // v)
    A = E - h
    assert (ONE - GAP) < (A + 1) * v, (A, E, h)
    c = C * K
    cap = 2 * c + E * K - tight
    x = rng.choice([K, K, K, 40, 7])
    style = rng.choice(['late', 'early', 'random', 'bursts', 'pairs'])
    order = [0, 1]
    a = prog = level = 0
    ps, low, es = [], ONE, []
    left, d, g, need, got = C, 0, 0, 0, 0
    worst = 0
    prog = rng.choice([0, 0, rng.randrange(0, 2)])
    for tick in range(ticks):
        came = g + x > c - 1 or (style == 'early' or (style == 'random' and rng.random() < .1)
                                 or (style == 'bursts' and tick // 300 % 2 == 0) or (style == 'pairs' and rng.random() < .5 and tick // 40 % 3 == 0))
        level += came
        d += x
        need += x
        # The model keeps low when it puts an item in, so several may go in at once.
        while level >= 1 and len(ps) < 3 and GAP <= low:
            ps, es = ps + [0], es + [max(E, es[-1] + h) if es else E]
            level -= 1
        level = min(level, 5)
        g = 0 if level >= 5 else max(0, g + x - c) if came else g + x
        assert g <= c
        todo = order[:]
        rng.shuffle(todo)

        def check(at):
            nonlocal worst
            f0, f1 = (todo.count(i) * K for i in (0, 1))
            n, l, L = len(ps), level, left * K
            assert not n or ONE <= low + es[-1] * v, 'low'
            who = (name, tick, at, a, ps, l, left, d, es, f0, f1)
            assert left >= 0 and (a >= 1 or left == C), who
            assert d + c <= (a + n + l) * c + g + L, ('line', who)
            assert d <= cap + (f0 if a else 0), ('cap', who)
            for j, (p, e) in enumerate(zip(ps, es)):
                assert e >= 1 and ONE <= p + e * v, ('near', who)
                assert j == 0 or es[j - 1] + h <= e, ('apart', who)
                assert d + e * K + c <= cap + L + (a + j) * c + f1, ('due', j, who)
            if l:
                assert d + E * K + c <= cap + L + (a + n) * c, ('queue', who)
            if l and f1:
                assert n and es[-1] >= A + 1, ('wait', who)
            assert need <= d + got + (c - L if crafts else 0), ('paid', who)
            worst = max(worst, d / K)
        check('pour')
        while todo:
            i = todo.pop(0)
            if i == 0 and a >= 1:
                p = rounded(prog + gain)
                if p < full:
                    prog = p
                    d = max(0, d - K)
                    left = max(0, left - 1)
                    got += 0 if crafts else K
                    assert not crafts or left >= 1, 'late'
                else:
                    prog = p - full
                    assert crafts or left <= 1, 'early'
                    d = max(0, d - (left * K if crafts else K))
                    got += c if crafts else K
                    a, left = a - 1, C
            elif i == 1:
                if not ps:
                    low = ONE
                else:
                    ahead = None
                    out, eo = [], []
                    last, stuck = 0, False
                    for p, e in zip(ps, es):
                        if ahead is None:
                            q = min(rounded(p + s), ONE)
                            if q >= ONE and a < 10:
                                a += 1
                                last = 0
                                continue
                            stuck = q >= ONE
                            e2 = max(e - 1, 1)
                        else:
                            q = min(rounded(p + min(above(above(ahead, GAP), p), s)), ONE)
                            e2 = max(e - 1, eo[-1] + h)
                        out.append(q)
                        eo.append(e2)
                        ahead = q
                    if stuck:
                        eo = [E + j * h for j in range(len(out))]
                    ps, es = out, eo
                    low = min(ps) if ps else ONE
            check(i)
    return worst


runs, ticks = int(sys.argv[1]), int(sys.argv[2])
rng = random.Random(int(sys.argv[3]) if len(sys.argv) > 3 else 1)
for name in MAKERS:
    print(name, 'held in', runs, 'runs of', ticks, 'ticks; at most', round(max(trial(rng, ticks, name) for _ in range(runs)), 1), 'ticks of work behind')
