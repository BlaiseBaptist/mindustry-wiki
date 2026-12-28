"""The invariant of INVARIANT.md at many close supply rates just above the use, and with uneven arrivals.
usage: close.py part parts ticks. Asked: 9/2, 7/2 or 3 silicon a second. Both lines go up in steps of 1/4000 of the use, up to 5 %.
uneven: 0 or 1 item a tick, at least floor(r t) in every stretch, the rest by chance (not Law's feed: a stricter rule)."""
import sys, random
from compare import permute
from ghost import G63, PER
from mini import P63
part, parts, ticks = map(int, sys.argv[1:4])
class Uneven(G63):
    """lev counts items (unit 1). debt: r t less what came, worst stretch, below 1. The credit may count the debt as here."""
    def setup(s, rng, extra):
        s.rng = rng; s.more = extra; s.rate = [n / u for n, u in zip(s.num, s.unit)]; s.debt = [0.0, 0.0]; s.unit = [1, 1]
    def tick(s):
        for f in (0, 1):
            d = s.debt[f] + s.rate[f]; come = d >= 1 or s.rng.random() < s.more
            s.debt[f] = max(d - come, 0.0); s.num[f] = int(come)
        super().tick()
        for f in (0, 1):
            if s.lev[f] >= 5: s.debt[f] = 0.0
    def check(s):
        lev = s.lev; s.lev = [l + d + 1e-9 for l, d in zip(lev, s.debt)]
        bad = super().check(); s.lev = lev; return bad
bad = runs = 0; worst = 0
for i in range(part, 1200, parts):
    rng = random.Random(i); a, p = [(9, 1), (7, 1), (3, 0)][i % 3]; uneven = i % 2 == 1
    # Coal and sand step on their own, so that the two are close but not equal.
    c, d = i % 200, (i * 7) % 200
    rates = [(a * (4000 + c), 4000 * (p + 1) - 1), (2 * a * (4000 + d), 4000 * (p + 1) - 1)]
    near = {k: permute([rng.randint(0, 5) for _ in range(6)], ws) for k, ws in P63.NEAR.items()}
    s = (Uneven if uneven else G63)(i % 4 < 2, rates, P63.ORDER, near); s.L, s.m = 2 * a, 3 * (p + 1)
    if uneven: s.setup(rng, rng.choice([0, .01, .05]))
    n = 0
    for t in range(ticks):
        s.tick(); b = s.check()
        if b and not n: print('BAD case', i, 'uneven', uneven, 'tick', t, b[:3], 'es', s.es, 'g', s.g, 'lev', s.lev)
        n += bool(b)
    runs += 1; bad += n > 0; worst = max(worst, s.D / s.m)
print('part', part, 'runs', runs, 'ticks each', ticks, 'runs with a violation', bad, 'most behind at the end', worst)
