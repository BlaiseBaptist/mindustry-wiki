"""Runs the 4x1 with two pulverizers on random arrivals and checks what the proof says of every
state, after every single visit: python3 explore/pulver/proof/try_two.py RUNS TICKS [SEED]
Tested, not proved. Two pulverizers (0, 1), the unset sorter between them, belt 4 in, belt 5 out.

Of each pulverizer: a scrap in it, s scrap on its way that is for it, q 1 if the first on its way is
for the other, h 1 if the next to arrive is for it, w ticks
it can work before the one that ends its craft at least, d ticks of work behind. e visits of belt 4 until its first is in
(13 for the whole belt), g what the supply owes, twice as much a tick as one pulverizer asks.
c: visits of belt 5 until it surely takes the next sand; 12 more for each sand put on it. A
belt looks for room only in its own turn, so more than one sand can go on it in one tick. z: ticks until all sand is out of the
pulverizers and belt 5 is free again."""
import collections, random, sys
ONE, GAP, SLOW, FAST = 536870912, 214748368, 18790482, 43003360
K, E, B = 60, 13, 66
V = 17895706          # a visit of belt 5 is at least V, rounding and all
R1 = ONE - GAP
R2 = R1 - 12 * V
R4 = R2 - 5 * V
twice = 0
least = collections.defaultdict(lambda: 10**12)

def rounded(s):
    if s < 1 << 24: return s
    sh = s.bit_length() - 24
    q, r = s >> sh, s & ((1 << sh) - 1)
    half = 1 << (sh - 1)
    if r > half or (r == half and q & 1): q += 1
    return q << sh
lead = lambda p, s: min(rounded(p + s), ONE)
above = lambda a, b: rounded(a - b) if b < a else 0
follow = lambda q, ahead, s: min(rounded(q + min(above(above(ahead, GAP), q), s)), ONE)

def le(name, a, b, who):
    assert a <= b, (name, a, b, who)
    least[name] = min(least[name], b - a)

def run(rng, ticks):
    global twice
    flt = rng.random() < .5
    gain, full = (13421773, 1 << 29) if flt else (1, 40)
    x = rng.choice([K, K, K, 40, 7])
    style = rng.choice(['late', 'early', 'random', 'bursts', 'mixed']); period = rng.choice([30, 60, 100, 200, 300, 450]); kind = 0
    order = [0, 1, 4, 5]; rng.shuffle(order)
    a, made, prog, d, w = [0, 0], [0, 0], [0, 0], [0, 0], [39, 39]
    flip = rng.random() < .5
    belts = {4: [[], ONE, 0], 5: [[], ONE, 0]}
    g = level = sold = c = z = done = 0; e = E; tag = 0; clock = 0
    for time in range(ticks):
        clock = 0 if clock >= 19 else clock + 1
        fire = clock % 5 == 0; j = (5 - clock % 5) % 5
        due = g + 2 * x > 40 * K; r = rng.random()
        if style == 'mixed' and time % period == 0: kind = rng.choice([0, 0, .05, .3, 1])
        came = due or style == 'early' or (style == 'random' and r < .1) or (style == 'bursts' and time // period % 2 == 0) or (style == 'mixed' and r < kind)
        level += came
        for i in (0, 1): d[i] += x
        todo, fin = order[:], []
        b = belts[4]
        for _ in range(6):
            if level and len(b[0]) < 3 and GAP <= b[1]:
                if b[2] == 60: todo.append(4)
                b[0].append(0); b[1] = 0; b[2] = 0; level -= 1
        level = min(level, 5)
        g = 0 if level >= 5 else max(0, g + 2 * x - 40 * K * came)
        if 5 not in todo and z: z -= 1
        look = [None]
        while True:
            # ---- what the proof says ----
            f = {i: todo.count(i) for i in (0, 1, 4, 5)}
            scrap, sand = belts[4][0], belts[5][0]; m = len(scrap) + level; who = (time, look, a, d, w, scrap, level, sand, made, c, z, e, f, g)
            first = 1 if flip else 0
            for i in (0, 1):
                q = int(i != first); s = (m + 1 - q) // 2; h = int((m % 2 == 0) == (q == 0))
                le('line', 2 * d[i] + 78 * K, 80 * (a[i] + s) * K + 2 * w[i] * K + g + 40 * h * K, who)
                le('cap', d[i], B * K + (f[i] * K if a[i] else 0), who)
                assert a[i] or w[i] == 39, who
                assert w[i] <= 39, who
                if s and a[i] < 2: le('due' + str(a[i]), d[i] + (e + E * q) * K, B * K + (w[i] * K if a[i] else 0) + f[4] * K, who)
            assert 1 <= e <= E
            if scrap: assert ONE <= scrap[0] + e * 43003328, who
            else: assert e == E and (level == 0 or f[4] == 0), who
            n = len(sand)
            if n:
                assert sand[-1] + c * V + R1 >= ONE, who
                if n > 1: assert sand[-2] + c * V + R2 >= ONE, who
                if n > 2: assert c >= 7 and sand[0] + (c - 7) * V + R4 >= ONE, who
            else: assert c == 0
            assert c or (n < 3 and belts[5][1] >= GAP), who
            twice = max(twice, sum(x == 0 for x in sand))
            held = sum(made)
            if c or held:
                if c: le('hold', c + 17 * held, z, who)
                else:
                    ph = j if j else 5 * any(made[i] and not f[i] for i in (0, 1))
                    le('hold0', 12 + 17 * (held - 1) + f[5] + ph, z, who)
                sl = [z + 17 + f[0] - w[0] - f[5], z + 17 + f[1] - w[1] - f[5], max(z + f[i] - w[i] - f[5] for i in (0, 1))]
                le('slack', sl[tag], 0, who)
            le('held', held, 2, who)
            assert done == sold + held + n
            # ---- the next visit ----
            if not todo: break
            i = todo.pop(0); look = [i]; slept = False
            if i < 2:
                bo = belts[5]
                def out():
                    if len(bo[0]) < 3 and bo[1] >= GAP:
                        if bo[2] == 60: todo.append(5)
                        bo[0].append(0); bo[2] = 0
                        return True
                if a[i] and time:
                    p = rounded(prog[i] + gain)
                    if p < full: prog[i] = p; d[i] = max(0, d[i] - K); w[i] = max(0, w[i] - 1)
                    else:
                        assert w[i] == 0, ('early', who)
                        prog[i] = p - full; d[i] = max(0, d[i] - K); a[i] -= 1; w[i] = 39; done += 1
                        clear = not c and not held
                        if out():
                            c += 12
                        else: made[i] += 1
                        tag, z = (i, 12) if clear else (2, z + 17)
                if fire and made[i] and out(): made[i] -= 1; c += 12
            else:
                b, s = belts[i], FAST if i == 4 else SLOW; gave = False
                if not b[0]:
                    b[1] = ONE; b[2] += b[2] < 60; slept = b[2] == 60
                else:
                    ps = b[0]; ps[0] = lead(ps[0], s)
                    while ps and ps[0] >= ONE:
                        if i == 4:
                            ok = [a[0] < 10, a[1] < 10]
                            if not any(ok): break
                            t = int(flip) if all(ok) else ok.index(True)
                            if all(ok): flip = not flip
                            a[t] += 1; gave = True
                        else: sold += 1
                        ps.pop(0)
                        if ps: ps[0] = lead(ps[0], s)
                    for t in range(1, len(ps)): ps[t] = follow(ps[t], ps[t - 1], s)
                    b[1] = min(ps) if ps else ONE; b[2] = 0
                if i == 4: e = E if not b[0] else E - 1 if gave else 1 if b[0][0] >= ONE else max(1, e - 1)
                else:
                    c = max(0, c - 1) if b[0] else 0; z = max(0, z - 1)
            if slept:
                if todo: todo.insert(0, todo.pop())
            else: fin.append(i)
        order = fin

runs, ticks = int(sys.argv[1]), int(sys.argv[2]); seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
for r in range(runs): run(random.Random(seed * 10**6 + r), ticks)
print('held in', runs, 'runs of', ticks, 'ticks; least room:', {k: round(v / K, 2) if k in ('line', 'cap', 'due0', 'due1') else v for k, v in sorted(least.items())}, 'sand put on the belt out in one tick, at most:', twice)
