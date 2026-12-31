"""Tests the invariant of the one-compressor proof (PlastSums, PlastOne) on random runs of the 2x4 print, tick by tick
and after every block's turn. Shape from explore/graphite/proof/trial.py (claude/bend2-graphite fb20c37a).

  python3 explore/plast/proof/trial.py RUNS TICKS [SEED]

Unit: k is one working tick, one titanium 30 k, a craft 60 k. Blocks: 0 compressor, 1 belt in, 2 belt out, 4 feeder, 5 sink.
"""
import random
import sys

ONE, GAP, SPEED, V = 536870912, 214748368, 18790482, 18790450
K, E = 60, 29


def rounded(s):
    """To 24 significant bits, ties to even (Machine.rounded)."""
    if s < 1 << 24:
        return s
    sh = s.bit_length() - 24
    q, r = s >> sh, s & ((1 << sh) - 1)
    half = 1 << (sh - 1)
    if r > half or (r == half and q & 1):
        q += 1
    return q << sh


def lead(p):
    return min(rounded(p + SPEED), ONE)


def above(a, b):
    return rounded(a - b) if b < a else 0


def follow(q, ahead):
    return min(rounded(q + min(above(above(ahead, GAP), q), SPEED)), ONE)


def trial(rng, ticks):
    flt = rng.random() < .7
    gain, full = (8947849, 1 << 29) if flt else (1, 60)
    x = rng.choice([K, K, K, 40, 7])
    style = rng.choice(['late', 'early', 'random', 'bursts'])
    order = [0, 1, 2, 4, 5]
    rng.shuffle(order)
    near = [1, 2, 3]
    rng.shuffle(near)
    a = turn = sold = level = 0
    prog = 0
    belts = {i: [[], ONE, 0] for i in (1, 2, 4)}
    left, wait, d, g, e, eo, base = 60, 0, 0, 0, E, E, 0
    worst = late = 0
    ws = 0
    for tick in range(ticks):
        warm = tick > 0
        came = g + x > 30 * K - 1 or style == 'early' or (style == 'random' and rng.random() < .1) or (style == 'bursts' and tick // 300 % 2 == 0)
        level += came
        todo, done = order[:], []
        d += x
        base += x
        p0, wb = prog, ws
        for _ in range(6):
            b = belts[1]
            if level >= 1 and len(b[0]) < 3 and GAP <= b[1]:
                if b[2] == 60:
                    todo.append(1)
                b[0], b[2] = b[0] + [0], 0
                level -= 1
        level = min(level, 5)
        g = 0 if level >= 5 else max(0, g + x - 30 * K) if came else g + x
        assert g <= 30 * K

        def check(at):
            nonlocal worst
            f0, f1, f2 = (todo.count(i) for i in (0, 1, 2))
            n, m = len(belts[1][0]), len(belts[1][0]) + level
            who = (tick, at, a, n, level, left, wait, d, e, f0, f1)
            assert left >= 1 and (a >= 2 or left == 60 or start), who
            assert d + 60 * K <= 30 * (a + m) * K + g + left * K, ('line', who)
            assert d <= 120 * K + (f0 * K if a >= 2 else 0), ('cap', who)
            fk, wk = f1 * K, left * K
            if a == 0 and m >= 2:
                assert d + (e + 29) * K <= 120 * K + fk, ('due', who)
            if a == 1 and m >= 1:
                assert d + e * K <= 120 * K + fk, ('due', who)
            if a == 2 and m >= 2:
                assert d + (e + 29) * K <= 120 * K + wk + fk, ('due', who)
            if a == 3 and m >= 1:
                assert d + e * K <= 120 * K + wk + fk, ('due', who)
            assert 1 <= e <= 29 and wait <= left - 1, who
            if not flt:
                assert base + left * K <= d + 60 * K + 60 * K * (sold + len(belts[2][0])), ('paid', who)
                assert prog + left == 60
            elif f0:
                assert prog == p0 and base <= d + wb * K, ('work', who)
            else:
                assert base <= d + ws * K, ('work', who)
            if f0 and not warm:
                assert d <= K
            if n:
                assert ONE <= belts[1][0][0] + e * V, ('near', who)
            else:
                assert e == 29 and (level == 0 or f1 == 0), ('empty', who)
            o = belts[2][0]
            assert len(o) <= 1, who
            if o:
                assert ONE <= o[0] + eo * V and 1 <= eo and eo + f0 <= wait + f2, ('out', who, eo, wait, f2)
            assert belts[4][0] == [], who
            for i in (0, 1, 2, 4, 5):
                nap = belts[i][2] if i in belts else 0
                assert todo.count(i) + done.count(i) + (nap == 60) == 1, who
            worst = max(worst, d / K)
        check('pour')
        while todo:
            i = todo.pop(0)
            slept = False
            if i == 0:
                if a >= 2 and warm:
                    p = rounded(prog + gain)
                    d = max(0, d - K)
                    ws += 1
                    if p < full:
                        prog = p
                        late += left == 1
                        assert left > 1 or flt
                        left, wait = max(1, left - 1), max(0, wait - 1)
                    else:
                        assert left == 1, (tick, left)
                        prog = p - full
                        a, left, wait = a - 2, 60, 40
                        b = belts[2]
                        assert not b[0], 'outlet taken'
                        if b[2] == 60:
                            todo.append(2)
                        b[0], b[2] = [0], 0
                        eo = E
                        turn = near.index(2) + 1
            elif i in belts:
                b = belts[i]
                if not b[0]:
                    b[1] = ONE
                    b[2] += b[2] < 60
                    slept = b[2] == 60
                else:
                    ps = b[0]
                    ps[0] = lead(ps[0])
                    if i == 1:
                        e -= e > 1 and ps[0] < ONE
                    else:
                        eo -= 1
                    while ps and ps[0] >= ONE and (i == 2 or a < 10):
                        ps.pop(0)
                        if i == 1:
                            a, e = a + 1, E
                        else:
                            sold += 1
                        if ps:
                            ps[0] = lead(ps[0])
                    if ps and ps[0] >= ONE and i == 1:
                        e = 1
                    for j in range(1, len(ps)):
                        ps[j] = follow(ps[j], ps[j - 1])
                    b[1] = min(ps) if ps else ONE
                    b[2] = 0
            if slept:
                if todo:
                    todo.insert(0, todo.pop())
            else:
                done.append(i)
            check(i)
        order = done
    return worst, late


if __name__ == '__main__':
    runs, ticks = int(sys.argv[1]), int(sys.argv[2])
    rng = random.Random(int(sys.argv[3]) if len(sys.argv) > 3 else 1)
    rs = [trial(rng, ticks) for _ in range(runs)]
    print('held in', runs, 'runs of', ticks, 'ticks; at most', max(r[0] for r in rs), 'ticks of work behind;', sum(r[1] for r in rs), 'late ticks')
