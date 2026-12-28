# Abstract inductiveness test of the line invariant with a demand clock, event by event (not a proof).
# A line: stock x, deadlines ds (lead first), tu, period P (40 coal, 20 sand), q = 40 / P items a craft, c = cc + sigma.
# Events of a tick: feed, then the smelter's visit (S) and the belt's visit (B) in either order.
import random, sys
def inv(P, c, x, ds, tu, vS, vB, fed):
    n = len(ds)
    for j, d in enumerate(ds, 1):
        if j >= 2 and d < 12: return 'd12'
        if d + 12 * (n - j) > 53: return 'bound'
        if d + 80 + vB > c + P * (x + j) + vS: return 'I%d' % j
    if 109 + tu > c + P * (x + n + 1): return 'F'
    if fed and not vS and tu < 1: return 'tu'
    return None
def feeds(P, ds, tu):
    n = len(ds); outs = []
    blocked = n == 3 or (n >= 1 and ds[-1] >= 18)
    if tu >= 1 or blocked: outs.append((list(ds), max(tu, 1)))
    for c in range(1, 3 - n + 1):
        outs.append(([min(d, 18) for d in ds] + [29] * c, tu + P * c))
    return outs
def smelts(P, c, x, tu):
    q = 40 // P; outs = []
    for dem in (0, 1):
        for taken in ([0, 1] if x >= q else [0]):
            c2 = c + 40 * taken - dem
            if c2 < 0: continue
            if tu - dem < 0: outs.append(None); continue
            outs.append((c2, x - q * taken, tu - dem))
    return outs
def visits(x, ds):
    outs = []
    def go(x, ds):
        if not ds:
            outs.append((x, [])); return
        d = ds[0]
        for e in ([True] if d == 0 else [True, False]):
            if e and x < 10: go(x + 1, ds[1:])
            elif e or d >= 1:
                nd = [max(d - 1, 0)]
                for f in ds[1:]: nd.append(max(max(f - 1, 0), nd[-1] + 12))
                outs.append((x, nd))
    go(x, ds)
    return outs
def step_ok(P, c, x, ds, tu):
    bad = []
    for ds1, tu1 in feeds(P, ds, tu):
        e = inv(P, c, x, ds1, tu1, 0, 0, True)
        if e: bad.append(('feed', e, ds1, tu1)); continue
        # S then B
        for o in smelts(P, c, x, tu1):
            if o is None: bad.append(('S tu',)); continue
            c2, x2, tu2 = o
            e = inv(P, c2, x2, ds1, tu2, 1, 0, True)
            if e: bad.append(('S', e, o)); continue
            for x3, ds3 in visits(x2, ds1):
                e = inv(P, c2, x3, ds3, tu2, 1, 1, True) or inv(P, c2, x3, ds3, tu2, 0, 0, False)
                if e: bad.append(('SB', e, o, x3, ds3))
        # B then S
        for x2, ds2 in visits(x, ds1):
            e = inv(P, c, x2, ds2, tu1, 0, 1, True)
            if e: bad.append(('B', e, x2, ds2)); continue
            for o in smelts(P, c, x2, tu1):
                if o is None: bad.append(('S tu',)); continue
                c3, x3, tu3 = o
                e = inv(P, c3, x3, ds2, tu3, 1, 1, True) or inv(P, c3, x3, ds2, tu3, 0, 0, False)
                if e: bad.append(('BS', e, o, x2, ds2))
    return bad
random.seed(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
tested = fails = short = 0
for it in range(int(sys.argv[2]) if len(sys.argv) > 2 else 2000000):
    P = random.choice([20, 40]); q = 40 // P
    x = random.randint(0, 11); n = random.randint(0, 3)
    ds = sorted(random.randint(0, 53) for _ in range(n))
    tu = random.randint(0, P + 3) if random.random() < 0.8 else random.randint(0, 200)
    need = max([109 + tu - P * (x + n + 1)] + [d + 80 - P * (x + j) for j, d in enumerate(ds, 1)] + [0])
    c = need + random.choice([0, 0, 0, 1, 2, 5, 20, 300])
    if inv(P, c, x, ds, tu, 0, 0, False): continue
    tested += 1
    if x < q and c < 40: short += 1      # an idle demand tick must leave sigma >= 0: needs c >= 40 > cc
    bad = step_ok(P, c, x, ds, tu)
    if bad:
        fails += 1
        if fails <= 8: print('FAIL P', P, 'c', c, 'x', x, 'ds', ds, 'tu', tu, '->', bad[0])
print('tested', tested, 'failing states', fails, 'states with no stock and c < 40:', short)
