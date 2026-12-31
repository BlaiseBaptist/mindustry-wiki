# Random runs of the numbers in model/NetSums.bend: groups of one or two
# smelters, one belt, with or without an unloader. After every visit and every
# tick the group must be in Hold or Fresh. Prints the most silicon in a smelter.
import random, sys
def later(p): return 4 if p == 0 else p-1
def ok(P, S, A, ph):
    n = len(P); cap = 15*n+15*sum(l for m, l, v in P)
    owed = sum(600*m+(0 if v else 15) for m, l, v in P)
    sb = S[0]-(0 if S[1] else 1)
    lo = max(0, sb)
    if A: lo = max(lo, A[0]-1-(0 if A[1] else 1)); r = lo
    else:
        r = later(ph)
        while r < lo: r += 5
    if 40*r+owed <= 160+cap: return True
    if S[0] or owed > 200+cap: return False
    if A: return A[0] <= 1 and not A[1]
    return ph == 0 and all(m == 0 or not v for m, l, v in P)
def run(n, arm, seed, ticks, worst):
    R = random.Random(seed); most = 0
    P = [[0, R.randrange(40), False] for _ in range(n)]; S = [0, False]; A = [R.randrange(7), False] if arm else None; ph = R.randrange(5)
    pick = lambda hi: hi if R.random() < worst else R.randrange(hi+1)
    lazy = R.choice([0, 0, .02, .3])
    for t in range(ticks):
        order = list(range(n))+['s']+(['a'] if arm else [])
        R.shuffle(order)
        for x in order:
            if x == 's': S = [max(0, S[0]-1-(R.random() > worst)), True]
            elif x == 'a':
                k = A[0]
                have = [p for p in P if p[0]]
                if k <= 1 and have and (S[0] == 0 or R.random() > worst):
                    R.choice(have)[0] -= 1; S[0] += pick(12); A = [pick(6), True]
                else: A = [max(1, k-1) if k > 1 else k, True]
            else:
                p = P[x]; fin = False
                if p[1] == 0: p[0] += 1; p[1] = 39; fin = True
                elif R.random() >= lazy: p[1] -= 1
                p[2] = True
                if not arm and (ph == 0 or fin) and p[0] and (S[0] == 0 or R.random() > worst): p[0] -= 1; S[0] += pick(12)
            most = max([most]+[p[0] for p in P])
            if not ok(P, S, A, ph): return (n, arm, seed, t, x, P, S, A, ph)
        ph = later(ph); S[1] = False
        for p in P: p[2] = False
        if A: A[1] = False
        if not ok(P, S, A, ph): return (n, arm, seed, t, 'night', P, S, A, ph)
    return most
for n in (1, 2, 3):
    for arm in (0, 1):
        res = [run(n, arm, s, 3000, [1, .95, .5][s % 3]) for s in range(150)]
        bad = [r for r in res if isinstance(r, tuple)]
        print(n, arm, 'bad', len(bad), bad[:1], 'most', max([r for r in res if not isinstance(r, tuple)], default=None))
