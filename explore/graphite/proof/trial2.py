"""Checks the invariant of the two-press proof (5x2) on random runs: random order,
turns, clocks and uneven coal inside the law, after every single visit.

For each press: s, the coal on its way that the sorter will give it; q, 0 if the
lead coal is for it; h, 1 if the next coal to arrive is for it; e, steps of the
lead coal to the end of its belt; f, visits still to come in this tick.
z: ticks until all graphite is out, at 20 for each.

  python3 explore/graphite/proof/trial2.py RUNS TICKS [SEED]
"""
import collections
import random
import sys
from trial2_model import Pair, K, ONE, HALF

B1, B2, E, VI, VO = 71, 120, 13, 43003328, 18790450
least = collections.defaultdict(lambda: 10**9)


def le(name, a, b, who):
    assert a <= b, (name, a, b, who)
    least[name] = min(least[name], b - a)


def run(rng, ticks):
    p = Pair(rng)
    e, eo, z, w = E, 15, 0, [0, 0]
    for _ in range(ticks):
        old = [p.left[0], p.left[1]]
        for at in p.tick():
            f = {i: p.todo.count(i) for i in (0, 1, 3, 4)}
            coal, out = p.belts[4][0], p.belts[3][0]
            if at == 4:
                # a new lead has at most 13 steps, one that waits has 1
                e = E if not coal else p.gave and E - 1 or max(1, e - 1)
                if coal and coal[0] >= ONE:
                    e = 1
            if at == 3:
                z = max(0, z - 1)
                eo = 14 if p.shipped else eo - 1
            if at in (0, 1):
                w[at] = max(0, w[at] - 1)
                if p.ended:
                    assert w[at] == 0
                    w[at] = 40
                    if p.idle_before:
                        z = 0
                    z += 20
                if p.empty_before and out:
                    eo = 15
            who = (p.time, at, p.a, p.d, p.left, len(coal), p.level, e, f)
            m = len(coal) + p.level
            for i in (0, 1):
                a, d, left = p.a[i], p.d[i], p.left[i]
                q = int(i != p.next())
                s = (m + 1 - q) // 2
                h = int((m % 2 == 0) == (q == 0))
                le('line', 2 * d + 180 * K, 90 * (a + s) * K + 2 * left * K + p.g + 45 * h * K, who)
                le('cap', d, B2 * K + (f[i] * K if a >= 2 else 0), who)
                assert left >= 1 and (a >= 2 or left == 90)
                t = d + (e + 13 * q) * K
                more = (left if a >= 2 else 0) * K + f[4] * K
                if a in (0, 2) and s >= 1:
                    le('first', t, B1 * K + more, who)
                if a in (0, 2) and s >= 2:
                    le('second', t + 26 * K, B2 * K + more, who)
                if a in (1, 3) and s >= 1:
                    le('one', t, B2 * K + more, who)
            assert 1 <= e <= E
            if coal:
                assert ONE <= coal[0] + e * VI
            else:
                assert e == E and (p.level == 0 or f[4] == 0)
            held = p.made[0] + p.made[1]
            if out:
                assert 1 <= eo <= 15 and ONE <= out[0] + eo * VO and min(out) >= HALF
                le('out', eo + 15 * (len(out) - 1) + 20 * held, z, who)
            elif held:
                fire = p.clock % 5 == 0
                turn = all(f[i] for i in (0, 1) if p.made[i])
                c = (0 if turn else 5) if fire else 5 - p.clock % 5
                le('hold', 15 + c + 20 * (held - 1) + f[3], z, who)
            if out or held:
                one = [z + 20 + f[i] - w[i] - f[3] for i in (0, 1)]
                both = max(z + f[i] - w[i] - f[3] for i in (0, 1))
                le('slack', min(one + [both]), 0, who)


if __name__ == '__main__':
    runs, ticks = int(sys.argv[1]), int(sys.argv[2])
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    for r in range(runs):
        run(random.Random(seed * 10**6 + r), ticks)
    print('held in', runs, 'runs; least room:', {k: round(v / K, 1) if k in ('line', 'cap', 'first', 'second', 'one') else v for k, v in least.items()})
