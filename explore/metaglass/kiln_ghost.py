# Tests the invariant of the 4x2 with a kiln on random uneven arrivals, both timings. Not a proof.
# Half of the crafts under Float start with a random progress up to one step, often just below it, so that early ends are common.
# usage: python3 kiln_ghost.py SEED RUNS TICKS [shuffle]
import random, sys
ONE = 536870912; GAP = 214748368; SPEED = 18790482; G = 17895698; W = SPEED - 32; P = 30
M32 = (1 << 32) - 1
def nearest(s, half):
    bit = 2 * half; tie = half - 1 if (s & bit) == 0 else half
    return ((s + tie) & M32) & ~(bit - 1) & M32
def rounded(s):
    if s < 16777216: return s
    n, half, fits = 7, 1, s < 33554432
    while n > 0 and not fits: fits = s < half * 67108864; half *= 2; n -= 1
    return nearest(s, half)
def above(a, b): return rounded(a - b) if b < a else 0
def lead(p): return min(rounded(p + SPEED), ONE)
def follow(q, a): return min(rounded(q + min(above(above(a, GAP), q), SPEED)), ONE)
LO = [0]; HI = [G]
for _ in range(29): LO.append(rounded(LO[-1] + G)); HI.append(rounded(HI[-1] + G))
def clk(tm, cc, pr): return LO[29 - cc] <= pr <= HI[29 - cc] if tm == 'F' else pr == 29 - cc
class S: pass
def pos(d, p): return p + d * W >= ONE
def start():
    s = S(); s.a = {1: 0, 2: 0}; s.m = 0; s.pr = 0; s.b = {1: [], 2: [], 3: []}; s.lo = {1: ONE, 2: ONE, 3: ONE}
    s.n = {1: 0, 2: 0, 3: 0, 5: 0, 6: 0}; s.order = [0, 1, 2, 3, 5, 6, 7]; s.l = {1: 0, 2: 0}; s.clock = 0; s.warm = False
    s.cc = 29; s.sig = SIG; s.r = 0; s.d = {1: [], 2: []}; s.tu = {1: P, 2: P}; s.d3 = []
    return s
SIG = 70
SHUFFLE = len(sys.argv) > 4      # a fourth argument: any order of updates at any time, more than the game does
def can(s, k): return s.lo[k] >= GAP and len(s.b[k]) < 3
def push(s, k, todo):
    s.b[k].append(0)
    if s.n[k] == 60: todo.append(k)
    s.n[k] = 0
def check(s, tm, kd, md, gs, V, vS, vB, tag):
    bad = []; c = s.cc + s.sig
    for k in (1, 2):
        ds = s.d[k]; n = len(ds); x = s.a[k]
        for j, (d, p) in enumerate(zip(ds, s.b[k]), 1):
            if not pos(d, p): bad.append(('pos', k))
            if d + 2 * P + vB[k] > c + P * (x + j) + vS: bad.append(('I', k, j, d, c, x))
            if j >= 2 and d < 12: bad.append('d12')
            if d + 12 * (n - j) > 53: bad.append(('bound', k, j, d, n))
        if 2 * P + 29 + s.tu[k] > c + P * (x + n + 1): bad.append(('F', k, s.tu[k], c, x, n))
        r = s.r + (kd if tag != 'end' and not vS else 0); D = gs[k][1]
        if P * md * D + r * D > P * md * V[k] + md * D * s.tu[k]: bad.append(('K', k))
        if tag != 'end' and not vS and s.tu[k] < 1: bad.append('tu0')
    if s.m: bad.append('m')
    b3 = s.b[3]
    if len(b3) > 2 or len(b3) == 2 and (vB[3] or not vS): bad.append(('b3', len(b3), vS, vB[3]))
    if b3:
        d = s.d3
        for x, p in zip(d, b3):
            if not pos(x, p): bad.append('pos3')
        if d[-1] < 1: bad.append('d3 zero')
        if d[-1] + vB[3] > s.cc + vS: bad.append(('d3', d, s.cc, vS, vB[3]))
        if len(b3) == 2 and d[0] > 1: bad.append(('two', d))
    if not clk(tm, s.cc, s.pr): bad.append(('clk', s.cc, s.pr))
    return bad
def run(tm, gs, kd, md, T, rng, stats):
    s = start(); owe = {1: 0, 2: 0}; mode = {1: 0, 2: 0}; left = {1: 0, 2: 0}; sold = 0; nb = 0
    if tm == 'F': s.pr = 0
    for t in range(T):
        came = {}
        for k in (1, 2):
            n, D = gs[k]
            if left[k] == 0: mode[k] = rng.choice('laerb'); left[k] = rng.randint(1, 400)
            left[k] -= 1
            must = n + owe[k] >= D and not (s.l[k] == 5 and not can(s, k)); m = mode[k]
            came[k] = int(must or m == 'a' or (m == 'e' and rng.random() < .5) or (m == 'r' and rng.random() < n / D) or (m == 'b' and t % 60 < 8))
        h = {k: max(gs[k][0] + owe[k] - gs[k][1], 0) if came[k] else gs[k][0] + owe[k] for k in (1, 2)}
        now = 0 if s.clock >= 19 else s.clock + 1; fire = now % 5 == 0
        todo = list(s.order); done = []; vS = 0; vB = {1: 0, 2: 0, 3: 0}; out = []
        def rep(tag):
            V = {k: s.l[k] * gs[k][1] + (0 if s.l[k] >= 5 else h[k]) for k in (1, 2)}
            b = check(s, tm, kd, md, gs, V, vS, vB, tag)
            if b: out.append((tag, b[:3]))
        for k in (1, 2):
            lv = s.l[k] + came[k]; c = 0
            for _ in range(6):
                if lv >= 1 and can(s, k): push(s, k, todo); lv -= 1; c += 1
            if c: s.d[k] = [min(d, 18) for d in s.d[k]] + [29] * c; s.tu[k] += P * c
            elif lv >= 1: s.tu[k] = max(s.tu[k], 1)
            s.l[k] = min(lv, 5)
        rep('fed')
        while todo:
            i = todo.pop(0)
            if i == 0:
                dem = s.r + kd >= md; s.r += kd - (md if dem else 0)
                def offer():
                    if can(s, 3): push(s, 3, todo); s.d3 = s.d3 + [29]; return True
                    return False
                if s.warm and s.m < 10 and s.a[1] and s.a[2]:
                    p = rounded(s.pr + G) if tm == 'F' else s.pr + 1; full = ONE if tm == 'F' else 30
                    if p < full:
                        s.pr = p
                        if s.cc == 0: out.append('late')
                        s.cc = max(s.cc - 1, 0)
                    else:
                        if s.cc > 1: out.append(('early', s.cc))
                        stats['early'] += s.cc == 1; stats['two'] += len(s.b[3]) > 0
                        s.sig += s.cc; s.cc = 29; s.pr = p - full if tm == 'N' or rng.random() < .5 else rng.choice([rng.randint(0, G), rng.randint(G - 60, G)]); s.a[1] -= 1; s.a[2] -= 1
                        if not offer(): s.m += 1
                    if not dem: s.sig += 1
                elif dem:
                    if s.sig == 0: out.append('LOST AT 0'); s.sig = 1
                    s.sig -= 1
                if fire and s.m and offer(): s.m -= 1
                for k in (1, 2): s.tu[k] -= dem
                vS = 1; done.append(0)
            elif i in (1, 2, 3):
                b = s.b[i]
                if not b:
                    s.lo[i] = ONE; s.n[i] = min(s.n[i] + 1, 60)
                    if s.n[i] == 60:
                        if todo: todo.insert(0, todo.pop())
                    else: done.append(i); vB[i] = 1
                else:
                    r = 0; p = lead(b[0]); rest = b[1:]; nb2 = None
                    while nb2 is None:
                        if p >= ONE and (i == 3 or s.a[i] + r < 10):
                            r += 1
                            if not rest: nb2 = []
                            else: p = lead(rest[0]); rest = rest[1:]
                        else:
                            nb2 = [p]
                            for q in rest: nb2.append(follow(q, nb2[-1]))
                    s.b[i] = nb2; s.lo[i] = min(nb2) if nb2 else ONE; s.n[i] = 0; done.append(i); vB[i] = 1
                    ds = (s.d3 if i == 3 else s.d[i])[r:]; nd = []
                    for j, d in enumerate(ds): nd.append(max(d - 1, 0) if j == 0 else max(d - 1, nd[-1] + 12, 0))
                    if i == 3: s.d3 = nd; sold += r
                    else: s.d[i] = nd; s.a[i] += r
            elif i in (5, 6):
                s.n[i] = min(s.n[i] + 1, 60)
                if s.n[i] == 60:
                    if todo: todo.insert(0, todo.pop())
                else: done.append(i)
            else: done.append(i)
            rep('visit %d' % i)
        if SHUFFLE and rng.random() < .2: rng.shuffle(done)
        s.order = done; s.clock = now; s.warm = True; vS = 0; vB = {1: 0, 2: 0, 3: 0}; rep('end')
        for k in (1, 2): owe[k] = 0 if s.l[k] >= 5 else h[k]
        if md * P * (sold + 5) < kd * (t + 1): out.append('behind')
        stats['low'] = min(stats['low'], s.sig); stats['orders'].add(tuple(done))
        if out:
            nb += 1
            if nb < 3: print('BAD', tm, gs, kd, md, t, out[:3])
            if nb > 5: break
    return nb
if __name__ == '__main__':
    rng = random.Random(int(sys.argv[1])); tot = 0; st = dict(early=0, two=0, low=99, orders=set())
    for _ in range(int(sys.argv[2])):
        tm = rng.choice('FN'); md = rng.choice([1, 2, 3, 7, 40, 97, 1000]); kd = md if rng.random() < .5 else rng.randint(1, md)
        def rate():
            D = 60 * rng.randint(1, 30); n = -(-kd * D // (P * md)) + rng.choice([0, 0, 0, 1, 5, 30, D // 10])
            return min(n, D), D
        tot += run(tm, {1: rate(), 2: rate()}, kd, md, int(sys.argv[3]), rng, st) > 0
    st['orders'] = len(st['orders']); print('runs with a violation', tot, 'of', sys.argv[2], st)
