"""Runs the 7x1 with three pulverizers on random arrivals and checks what the proof says of every
state, after every single visit: python3 explore/pulver/proof/try_three.py RUNS TICKS [SEED]
Tested, not proved. Pulverizers 0, 1, 2; the unset sorter 3 between 0 and 1; the unloader 4 set to scrap
between 1 and 2; belt 5 takes the sand of 2; 7 brings scrap to the sorter, 8 takes the sand of 0 and 1,
9 that of belt 5.

d: ticks of work all three together are behind. g: what the supply owes. a: scrap in each, w: ticks before the one
that ends its craft, at least. e: visits of belt 7 until its first item gets in (13 for the whole belt). v: visits
until the unloader is due. n scrap on belt 7, l at the inlet. f: 1 for a turn still to come."""
import collections, random, sys
ONE, GAP, SLOW, FAST = 536870912, 214748368, 18790482, 43003360
K, E, V = 60, 13, 17895706
TOP = 1160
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
    flt = rng.random() < .5
    gain, full = (13421773, 1 << 29) if flt else (1, 40)
    unit, due_at = (2097152, 11439011) if flt else (11, 60)
    x = rng.choice([K, K, K, 40, 7])
    style = rng.choice(['late', 'early', 'random', 'bursts', 'mixed']); period = rng.choice([30, 60, 100, 200, 300, 450]); kind = 0
    order = [0, 1, 2, 4, 5, 7, 8, 9]; rng.shuffle(order)
    a, made, prog, w = [0] * 3, [0] * 3, [0] * 3, [39] * 3
    flip = rng.random() < .5; ps = [[1, 0], [2, 0]]; rng.shuffle(ps); timer = 0
    belts = {i: [[], ONE, 0] for i in (5, 7, 8, 9)}
    d = g = level = sold = done = 0; e = E; clock = 0; c8 = c9 = 0; eo = 0
    for time in range(ticks):
        clock = 0 if clock >= 19 else clock + 1; fire = clock % 5 == 0
        due = g + 3 * x > 40 * K; r = rng.random()
        if style == 'mixed' and time % period == 0: kind = rng.choice([0, 0, .05, .3, 1])
        came = due or style == 'early' or (style == 'random' and r < .15) or (style == 'bursts' and time // period % 2 == 0) or (style == 'mixed' and r < kind)
        level += came; d += 3 * x
        todo, fin = order[:], []
        def put(i, pos):
            b = belts[i]
            ok = len(b[0]) < 3 and (b[1] > 375809638 if pos else b[1] >= GAP)
            if ok:
                if b[2] == 60: todo.append(i)
                b[0].append(pos); b[2] = 0
            return ok
        for _ in range(6):
            if level and put(7, 0): level -= 1
        level = min(level, 5)
        g = 0 if level >= 5 else max(0, g + 3 * x - 40 * K * came)
        look = None
        while True:
            f = [todo.count(i) for i in range(10)]
            n = len(belts[7][0]); m = n + level; A = sum(a); W = sum(w); v = max(1, -(-(due_at - timer) // unit))
            who = (time, look, a, w, d / K, n, level, e, v, g / K, f)
            le('line', d, 40 * (A + m) * K + W * K + g, who)
            le('cap', d, TOP * K + sum(f[:3]) * K, who)
            assert v <= 6
            if not n: assert level == 0 or not f[7], who
            if m and A < 29:
                room = 40 * A * K + W * K
                if a[0] < 10 or a[1] < 10: le('open', d + 3 * e * K, room + (79 + 3 * f[7]) * K, who)
                else:
                    le('shut u', d + 3 * v * K, room + (76 + 3 * f[4]) * K, who)
                    le('shut e', d + 3 * e * K, room + (79 + 3 * f[7]) * K, who)
            assert made[2] == 0
            if belts[5][0]:
                assert len(belts[5][0]) == 1 and c9 == 0 and eo >= 1, who
                assert belts[5][0][0] + eo * V >= ONE
                le('sand 5', eo + 12 + f[2], w[2] + f[5], who)
            elif c9: le('sand 9', c9 + f[2], w[2] + f[9], who)
            for i, c in ((8, c8), (9, c9)): assert c or (len(belts[i][0]) < 3 and belts[i][1] >= GAP), who
            le('held', made[0] + made[1], 1, who)
            assert done == sold + sum(made) + sum(len(belts[i][0]) for i in (5, 8, 9))
            if not todo: break
            i = todo.pop(0); look = i; slept = False
            if i < 3:
                out = lambda: put(5, ONE // 2) if i == 2 else put(8, 0)
                def sent():
                    nonlocal c8, eo
                    if i == 2: eo = 15
                    else: c8 += 12
                if a[i] and time:
                    p = rounded(prog[i] + gain); d = max(0, d - K)
                    if p < full: prog[i] = p; w[i] = max(0, w[i] - 1)
                    else:
                        assert w[i] == 0, who
                        prog[i] = p - full; a[i] -= 1; w[i] = 39; done += 1
                        if out(): sent()
                        else: made[i] += 1
                if fire and made[i] and out(): made[i] -= 1; sent()
            elif i == 4:
                now = timer + unit
                if now < due_at: timer = now
                else:
                    st = [[to, u + 1, a[to], a[to] > 0, a[to] < 10] for to, u in ps]
                    if any(s[3] and t[4] and s is not t for s in st for t in st):
                        key = lambda s: (s[3] and not s[4], s[3] or not s[4], s[2], -s[1])
                        st.sort(key=key)
                        T = next(s for s in st if s[4]); F = next(s for s in reversed(st) if s[3])
                        if F[2] != T[2] or not F[4]:
                            assert F is not T
                            a[T[0]] += 1; a[F[0]] -= 1; timer = now - due_at; T[1] = F[1] = 0
                        else: timer = due_at
                        ps = [[s[0], s[1]] for s in st]
                    else: timer = due_at
            else:
                b, s = belts[i], FAST if i == 7 else SLOW; gave = False
                if not b[0]:
                    b[1] = ONE; b[2] += b[2] < 60; slept = b[2] == 60
                else:
                    q = b[0]; q[0] = lead(q[0], s)
                    while q and q[0] >= ONE:
                        if i == 7:
                            ok = [a[0] < 10, a[1] < 10]
                            if not any(ok): break
                            t = int(flip) if all(ok) else ok.index(True)
                            if all(ok): flip = not flip
                            a[t] += 1; gave = True
                        elif i == 5:
                            assert put(9, 0); c9 += 12
                        else: sold += 1
                        q.pop(0)
                        if q: q[0] = lead(q[0], s)
                    for t in range(1, len(q)): q[t] = follow(q[t], q[t - 1], s)
                    b[1] = min(q) if q else ONE; b[2] = 0
                if i == 7: e = E if not b[0] or gave else max(1, e - 1)
                elif i == 8: c8 = max(0, c8 - 1) if b[0] else 0
                elif i == 9: c9 = max(0, c9 - 1) if b[0] else 0
                else: eo -= 1
            if slept:
                if todo: todo.insert(0, todo.pop())
            else: fin.append(i)
        order = fin

runs, ticks = int(sys.argv[1]), int(sys.argv[2]); seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
for r in range(runs): run(random.Random(seed * 10**6 + r), ticks)
print('held in', runs, 'runs of', ticks, 'ticks; least room:', {k: round(v / K, 2) if k in ('line', 'cap', 'open', 'shut u', 'shut e') else v for k, v in sorted(least.items())})
