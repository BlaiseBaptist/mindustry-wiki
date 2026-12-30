# Ghost deadlines with a demand clock on top of mini.py: tests the flagged invariant at every event of real runs.
# Not a proof.  Demand rate kd/md <= 1 a tick; coal supply num/unit >= kd/(40 md), sand >= kd/(20 md).
import sys, random
from mini import *
W = SPEED - 32
PER = {1: 40, 2: 20}
class Gh: pass
def pos(d, p): return p + d * W >= ONE
def check(s, g, vS, vB, tag, t):
    bad = []
    c = g.cc + g.sig
    for k in (1, 2):
        P = PER[k]; ds = g.d[k]; n = len(ds); b = s.b[k]; x = s.a if k == 1 else s.s
        if n != len(b): bad.append(('len', k)); continue
        for j, (d, p) in enumerate(zip(ds, b), 1):
            if not pos(d, p): bad.append(('pos', k, j, d, p))
            if d + 80 + vB[k] > c + P * (x + j) + vS: bad.append(('I', k, j, d, c, x))
            if j >= 2 and d < 12: bad.append(('d12', k, j, d))
            if d + 12 * (n - j) > 53: bad.append(('bound', k, j, d, n))
        if 109 + g.tu[k] > c + P * (x + n + 1): bad.append(('F', k, g.tu[k], c, x, n))
        # K: P m U + r U <= P m L + m U tu   (r + kd before the smelter's visit of this tick, once fed)
        r = g.r + (g.kd if (tag != 'end' and not vS) else 0)
        if P * g.md * UNIT[k] + r * UNIT[k] > P * g.md * s.l[k] + g.md * UNIT[k] * g.tu[k]: bad.append(('K', k, g.tu[k], s.l[k], r))
        if tag != 'end' and not vS and g.tu[k] < 1: bad.append(('tu0', k))
    if s.m != 0: bad.append(('m', s.m))
    if len(s.b[3]) > 1: bad.append(('b3', s.b[3]))
    if s.b[3]:
        if not pos(g.d3, s.b[3][0]): bad.append(('pos3', g.d3, s.b[3][0]))
        if g.d3 + 1 + vB[3] > g.cc + vS: bad.append(('d3', g.d3, g.cc, vS, vB[3]))
    if g.cc > 39: bad.append(('cc', g.cc))
    return bad
def gtick(s, g, r1, r2, t, report):
    now = 0 if s.clock >= 19 else s.clock + 1
    fire = now % 5 == 0
    todo = list(s.order); done = []
    vS = 0; vB = {1: 0, 2: 0, 3: 0}
    for k, r in ((1, r1), (2, r2)):
        P = PER[k]
        opened = s.lo[k] >= GAP
        c = feed(s, k, r[0], r[1], todo)
        if c:
            assert opened
            g.d[k] = [min(d, 18) for d in g.d[k]] + [29] * c
            g.tu[k] += P * c
        else:
            if s.l[k] >= r[1]: g.tu[k] = max(g.tu[k], 1)     # blocked: the entrance is shut or the belt is full
    report(check(s, g, vS, vB, 'fed', t), 'fed')
    worked = None
    while todo:
        i = todo.pop(0)
        if i == 0:
            a0 = s.a; n3 = len(s.b[3])
            worked = smelter(s, fire, todo)
            dem = g.r + g.kd >= g.md
            g.r = g.r + g.kd - (g.md if dem else 0)
            if worked:
                if s.a < a0:
                    if g.cc != 0: report([('early finish', g.cc)], 'S')
                    g.cc = 39
                    if len(s.b[3]) > n3: g.d3 = 29
                else: g.cc = max(g.cc - 1, 0)
                if not dem: g.sig += 1
            else:
                if dem:
                    if g.sig == 0: report([('LOST AT SIGMA 0', s.a, s.s, s.m, s.warm)], 'S'); g.sig = 1
                    g.sig -= 1
            for k in (1, 2): g.tu[k] -= 1 if dem else 0
            vS = 1; done.append(0)
        elif i in (1, 2, 3):
            r = belt(s, i)
            if r is None:
                s.lo[i] = ONE
                if s.n[i] < 60: s.n[i] += 1
                if s.n[i] == 60:
                    if todo: todo.insert(0, todo.pop())
                else: done.append(i); vB[i] = 1
            else:
                s.n[i] = 0; done.append(i); vB[i] = 1
                if i != 3:
                    ds = g.d[i][r:]; nd = []
                    for j, d in enumerate(ds):
                        if j == 0: nd.append(max(d - 1, 0))
                        else: nd.append(max(max(d - 1, 0), nd[-1] + 12))
                    g.d[i] = nd
                else:
                    if not r: g.d3 = max(g.d3 - 1, 0)
        elif i in (5, 6):
            if s.n[i] < 60: s.n[i] += 1
            if s.n[i] == 60:
                if todo: todo.insert(0, todo.pop())
            else: done.append(i)
        else: done.append(i)
        report(check(s, g, vS, vB, 'mid', t), 'visit %d' % i)
    s.order = done; s.clock = now; s.warm = True
    if not vS: report([('smelter not visited',)], 'end')
    for k in (1, 2, 3):
        if s.b[k] and not vB[k]: report([('belt not visited', k)], 'end')
    report(check(s, g, 0, {1: 0, 2: 0, 3: 0}, 'end', t), 'end')
    return worked
def run(r1, r2, kd, md, T, sig0=70, quiet=True):
    global UNIT
    import mini
    UNIT = {1: r1[1], 2: r2[1]}
    assert kd <= md and kd * r1[1] <= 40 * md * r1[0] and kd * r2[1] <= 20 * md * r2[0]
    s = S(); g = Gh(); g.cc = 39; g.sig = sig0; g.r = 0; g.kd = kd; g.md = md; g.d = {1: [], 2: []}; g.tu = {1: 40, 2: 20}; g.d3 = 0
    nbad = [0]; work = 0; minsig = sig0; orders = set()
    for t in range(1, T + 1):
        def report(bad, tag):
            if bad:
                nbad[0] += 1
                if nbad[0] <= 3: print('  BAD t', t, tag, bad[:3], 'a', s.a, 's', s.s, 'd', g.d, 'tu', g.tu, 'cc', g.cc, 'sig', g.sig, 'order', s.order)
        w = gtick(s, g, r1, r2, t, report)
        work += 1 if w else 0
        minsig = min(minsig, g.sig); orders.add(tuple(s.order))
        if md * work + md * sig0 < kd * t: nbad[0] += 1
    if not quiet or nbad[0]: print(r1, r2, kd, md, 'work', work, 'of', T, 'min sigma', minsig, 'bad', nbad[0], 'orders', len(orders))
    return nbad[0], minsig, len(orders)
if __name__ == '__main__':
    random.seed(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
    N = int(sys.argv[2]) if len(sys.argv) > 2 else 200
    T = int(sys.argv[3]) if len(sys.argv) > 3 else 8000
    tot = 0; low = 99; mo = 0
    for it in range(N):
        md = random.choice([1, 2, 3, 7, 40, 97, 1000]); kd = random.randint(1, md) if random.random() < 0.7 else md
        if random.random() < 0.3: kd = max(1, md // random.choice([2, 5, 20, 100]))
        def rate(P):
            unit = 60 * random.randint(1, 30)
            least = -(-kd * unit // (P * md))          # ceil
            num = least + random.choice([0, 0, 0, 1, 2, 5, 30, 200, 3000])
            return (max(num, 1), unit)
        r1 = rate(40); r2 = rate(20)
        b, ms, no = run(r1, r2, kd, md, T)
        tot += b > 0; low = min(low, ms); mo = max(mo, no)
    print('runs with violations:', tot, 'of', N, 'lowest sigma', low, 'most orders in a run', mo)
