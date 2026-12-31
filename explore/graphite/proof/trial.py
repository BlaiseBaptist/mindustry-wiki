"""Runs the 3x2 print for one graphite press by the tick model's rules with random
order, turns, clocks and uneven coal, and checks the invariant of PressSums.bend
(Stock, Paid) and what is said of the two belts after every single update.

  python3 explore/graphite/proof/trial.py RUNS TICKS [SEED]
"""
import random
import sys

ONE, GAP, SPEED, V, E = 536870912, 214748368, 18790482, 18790450, 29
K = 60  # one working tick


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
    gain, full = rng.choice([(11930465, 1 << 30), (1, 90)])
    x = rng.choice([K, K, K, 40, 7])
    style = rng.choice(['late', 'early', 'random', 'bursts'])
    order = [0, 1, 2, 3, 4]
    rng.shuffle(order)
    near = rng.choice([[1, 2], [2, 1]])
    a = made = prog = turn = sold = level = clock = 0
    belts = {i: [[], ONE, 0] for i in (1, 2, 3)}
    left, wait, d, g, e, eo, base, out = 90, 0, 0, 0, E, E, 0, 0
    worst = 0
    for tick in range(ticks):
        clock = 0 if clock >= 19 else clock + 1
        came = g + x > 45 * K - 1 or (style == 'early' or (style == 'random' and rng.random() < .1) or (style == 'bursts' and tick // 300 % 2 == 0))
        level += came
        todo, done = order[:], []
        d += x
        base += x
        for _ in range(6):
            b = belts[1]
            if level >= 1 and len(b[0]) < 3 and GAP <= b[1]:
                if b[2] == 60:
                    todo.append(1)
                # push keeps low, as the model does
                b[0], b[2] = b[0] + [0], 0
                level -= 1
        level = min(level, 5)
        g = 0 if level >= 5 else max(0, g + x - 45 * K) if came else g + x
        assert g <= 45 * K

        def check(at):
            nonlocal worst
            f0, f1, f2 = (todo.count(i) for i in (0, 1, 2))
            n, l = len(belts[1][0]), level
            m = n + l
            who = (tick, at, a, n, l, left, d, e, f0, f1)
            assert left >= 1 and (a >= 2 or left == 90), who
            assert d + 90 * K <= 45 * (a + m) * K + g + left * K, ('line', who)
            assert d <= 180 * K + (f0 * K if a >= 2 else 0), ('cap', who)
            fk, wk = f1 * K, left * K
            if a == 0 and m >= 2:
                assert d + (e + 29) * K <= 180 * K + fk, ('due', who)
            if a == 1 and m >= 1:
                assert d + e * K <= 180 * K + fk, ('due', who)
            if a == 2 and m >= 2:
                assert d + (e + 29) * K <= 180 * K + wk + fk, ('due', who)
            if a == 3 and m >= 1:
                assert d + e * K <= 180 * K + wk + fk, ('due', who)
            assert 1 <= e <= 29 and made == 0, who
            assert base + left * K <= d + 90 * K + 90 * K * (sold + len(belts[2][0])), ('paid', who)
            if n:
                assert ONE <= belts[1][0][0] + e * V, ('near', who)
            else:
                assert e == 29 and (l == 0 or f1 == 0), ('empty', who)
            o = belts[2][0]
            assert len(o) <= 1, who
            if o:
                assert ONE <= o[0] + eo * V and 1 <= eo and eo + f0 <= wait + f2, ('out', who, eo, wait, f2)
            assert belts[3][0] == [], who
            for i in (0, 1, 2, 3, 4):
                nap = belts[i][2] if i in belts else 0
                assert todo.count(i) + done.count(i) + (nap == 60) == 1, who
            worst = max(worst, d / K)
        check('pour')
        while todo:
            i = todo.pop(0)
            slept = False
            if i == 0:
                if a >= 2:
                    p = rounded(prog + gain)
                    if p < full:
                        prog = min(p, 1 << 30)
                        d = max(0, d - K)
                        left -= 1
                        wait = max(0, wait - 1)
                    else:
                        prog = min(p - full, 1 << 30)
                        d = max(0, d - left * K)
                        a, left, wait = a - 2, 90, 40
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
    return worst


runs, ticks = int(sys.argv[1]), int(sys.argv[2])
rng = random.Random(int(sys.argv[3]) if len(sys.argv) > 3 else 1)
print('held in', runs, 'runs of', ticks, 'ticks; at most', max(trial(rng, ticks) for _ in range(runs)), 'ticks of work behind')
