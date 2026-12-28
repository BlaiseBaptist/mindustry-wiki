# Ghost deadlines on top of mini.py: test the schedule invariant numerically (not a proof).
import sys, random
from mini import *
V = SPEED - 100
def hu(h): return (h + 1) // 2
class Gh:
    def __init__(g):
        g.cc = 39; g.sig = 68; g.d = {1: [], 2: []}; g.tu = {1: 40, 2: 20}
PER = {1: 40, 2: 20}
def check(s, g, t, tag):
    bad = []
    for k in (1, 2):
        ds = g.d[k]; n = len(ds); b = s.b[k]
        assert n == len(b), (t, tag, k, ds, b)
        for d, p in zip(ds, b):
            if p + d * V < ONE: bad.append(('pos', k, d, p))
        lv = s.l[k]; unit = UNIT[k]; num = NUM[k]
        if lv + g.tu[k] * num < unit: bad.append(('tu', k, lv, g.tu[k]))
        stock = s.a if k == 1 else s.s
        if n and ds[0] == 0 and stock < 10: bad.append(('d0', k, stock))
        K = max([1, g.tu[k]] + ([ds[-1] - 16] if n else []) + ([ds[0] + 1] if n == 3 else []))
        Df = 28 + K
        if k == 1:
            for j, d in enumerate(ds, 1):
                if d + 39 > g.cc + 40 * (s.a + j - 1) + g.sig: bad.append(('I', k, j, d, g.cc, s.a, g.sig))
            if Df + 39 > g.cc + 40 * (s.a + n) + g.sig: bad.append(('F', k, Df, g.cc, s.a, n, g.sig, ds, g.tu[k]))
        else:
            for j, d in enumerate(ds, 1):
                if d + 79 > g.cc + g.sig + 40 * hu(s.s + j): bad.append(('I', k, j, d, g.cc, s.s, g.sig))
            if Df + 79 > g.cc + g.sig + 40 * hu(s.s + n + 1): bad.append(('F1', k, Df, g.cc, s.s, n, g.sig, ds, g.tu[k]))
            if Df + 20 + 79 > g.cc + g.sig + 40 * hu(s.s + n + 2): bad.append(('F2', k, Df, g.cc, s.s, n, g.sig, ds, g.tu[k]))
    return bad
def gtick(s, g, r1, r2, t):
    # mirror of mini.tick with ghost updates
    now = 0 if s.clock >= 19 else s.clock + 1
    fire = now % 5 == 0
    todo = list(s.order); done = []
    for k, r in ((1, r1), (2, r2)):
        c = feed(s, k, r[0], r[1], todo)
        if c: g.tu[k] = PER[k]; g.d[k] += [29] * c
        else: g.tu[k] = max(g.tu[k] - 1, 0)
    worked = None
    while todo:
        i = todo.pop(0)
        if i == 0:
            a0 = s.a; pr0 = s.pr
            worked = smelter(s, fire, todo)
            if worked:
                if s.a < a0:
                    assert g.cc == 0, ('early finish', t, g.cc)
                    g.cc = 39
                else: g.cc = max(g.cc - 1, 0)
            else:
                if g.sig == 0: print('LOST AT SIGMA 0', t, s.a, s.s, s.m, s.warm); sys.exit(1)
                g.sig -= 1
            done.append(0)
        elif i in (1, 2, 3):
            r = belt(s, i)
            if r is None:
                s.lo[i] = ONE
                if s.n[i] < 60: s.n[i] += 1
                if s.n[i] == 60:
                    if todo: todo.insert(0, todo.pop())
                else: done.append(i)
            else:
                s.n[i] = 0; done.append(i)
                if i != 3:
                    ds = g.d[i][r:]; nd = []
                    for j, d in enumerate(ds):
                        if j == 0: nd.append(max(d - 1, 0))
                        else: nd.append(max(max(d - 1, 0), nd[-1] + 12))
                    g.d[i] = nd
        elif i in (5, 6):
            if s.n[i] < 60: s.n[i] += 1
            if s.n[i] == 60:
                if todo: todo.insert(0, todo.pop())
            else: done.append(i)
        else: done.append(i)
    s.order = done; s.clock = now; s.warm = True
    return worked
def run(cn, cd, sn, sd, T, quiet=False):
    global UNIT, NUM
    r1 = (cn, 60 * (cd + 1)); r2 = (sn, 60 * (sd + 1))
    UNIT = {1: r1[1], 2: r2[1]}; NUM = {1: r1[0], 2: r2[0]}
    s = S(); g = Gh(); lost = 0; nbad = 0
    for t in range(1, T + 1):
        w = gtick(s, g, r1, r2, t)
        if not w: lost += 1
        bad = check(s, g, t, 'end')
        if bad:
            nbad += 1
            if nbad <= 3: print('  BAD t', t, bad[:3], 'a', s.a, 's', s.s, 'd', g.d, 'tu', g.tu, 'cc', g.cc, 'sig', g.sig)
    if not quiet or nbad: print((cn, cd, sn, sd), 'lost', lost, 'sigma', g.sig, 'bad ticks', nbad, 'a', s.a, 's', s.s, 'm', s.m, 'order', s.order)
    return nbad
if __name__ == '__main__':
    if len(sys.argv) > 2:
        run(*[int(x) for x in sys.argv[1:6]])
    else:
        random.seed(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
        tot = 0
        for it in range(60):
            cd = random.randint(0, 6); sd = random.randint(0, 6)
            cn = (3 * (cd + 1) + 1) // 2 + random.choice([0, 0, 0, 1, 2, 5, 30, 200])
            sn = 3 * (sd + 1) + random.choice([0, 0, 0, 1, 2, 5, 30, 200])
            tot += run(cn, cd, sn, sd, 6000, quiet=True) > 0
        print('supplies with violations:', tot)
