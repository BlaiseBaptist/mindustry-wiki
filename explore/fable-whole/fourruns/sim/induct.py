# Abstract inductiveness test of the line invariant (not a proof).
# A line: stock x, deadlines ds (lead first), tu, period P (40 coal, 20 sand), q = 40 / P items per craft.
# Budget c = cc + sigma.  One tick: feed, smelter (c, x) -> (c2, x2), belt visit.
import random, itertools, sys
def inv(P, c, x, ds, tu):
    n = len(ds)
    if tu > P or x > 10 + 0: return False
    for j, d in enumerate(ds, 1):
        if j >= 2 and d < 12: return False
        if d + 12 * (n - j) > 53: return False
        if d + 79 > c + P * (x + j): return False
    if n and ds[0] == 0 and x < 10: return False
    if 108 > c + P * (x + n + 1): return False
    if 107 + tu > c + P * (x + n + 1): return False
    return True
def feeds(P, ds, tu):
    n = len(ds)
    enough_must = tu <= 1
    open_must = n == 0 or ds[-1] <= 17
    outs = []
    lo = 1 if (enough_must and open_must and n < 3) else 0
    for c in range(lo, 3 - n + 1):
        if c == 0: outs.append((list(ds), max(tu - 1, 0)))
        else: outs.append(([min(d, 18) for d in ds] + [29] * c, P))
    return outs
def visits(x, ds):
    # all outcomes: list of (x', ds', blocked)
    outs = []
    def go(x, ds, first):
        if not ds:
            outs.append((x, [])); return
        d = ds[0]
        ends = [True] if d <= 1 else [True, False]
        for e in ends:
            if e and x < 10:
                go(x + 1, ds[1:], False)
            else:
                nd = [max(d - 1, 0)]
                for f in ds[1:]: nd.append(max(max(f - 1, 0), nd[-1] + 12))
                outs.append((x, nd))
    go(x, ds, True)
    return outs
def step_ok(P, c, x, ds, tu):
    q = 40 // P
    bad = []
    for ds1, tu1 in feeds(P, ds, tu):
        for taken in ([0, 1] if x >= q else [0]):
            x2 = x - q * taken
            c2 = c + 40 * taken - 1
            if c2 < 0: continue
            for x3, ds3 in visits(x2, ds1):
                if not inv(P, c2, x3, ds3, tu1): bad.append((ds1, tu1, taken, c2, x3, ds3))
    return bad
random.seed(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
tested = fails = 0
for it in range(3000000):
    P = random.choice([20, 40])
    x = random.randint(0, 10); n = random.randint(0, 3)
    ds = sorted(random.randint(0, 53) for _ in range(n))
    tu = random.randint(0, P)
    need = max([108 - P * (x + n + 1), 107 + tu - P * (x + n + 1)] + [d + 79 - P * (x + j) for j, d in enumerate(ds, 1)] + [0])
    c = need + random.choice([0, 0, 0, 1, 2, 5, 20])
    if c > 107: continue
    if not inv(P, c, x, ds, tu): continue
    tested += 1
    bad = step_ok(P, c, x, ds, tu)
    if bad:
        fails += 1
        if fails <= 8: print('FAIL P', P, 'c', c, 'x', x, 'ds', ds, 'tu', tu, '->', bad[0])
print('tested', tested, 'failing states', fails)
