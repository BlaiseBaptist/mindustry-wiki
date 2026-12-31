"""Whether some w, e and w8 meet the bounds of PressState3 (Coming, Going) and those of PressSums3 and PressSums3Held
on the two belts alone, on random runs of trial3.py. Belt 7 is belt 4 there, belt 8 is belt 5.
x is within i visits of the end: ONE <= x + i * v. Checked at the end of each tick.

  python3 explore/graphite/proof/trial3_ride.py RUNS TICKS SEED
"""
import collections, random, sys
from trial3 import *

VF, VS = 43003328, 18790464      # what a belt surely moves in a visit, after rounding


def off(x, v): return max(0, -(-(ONE - x) // v))


def coming(q, low):
    """the pairs w, e that fit"""
    o, n, l = [off(x, VF) for x in q], len(q), off(low, VF)
    if n == 0: return [(0, 13)]
    fits = []
    for w in range(7):
        top = {3: w - 3, 2: w + 2, 1: w + 7}[n]
        far = [7 + w] if n == 2 else [2 + w, 7 + w] if n == 3 else []
        if l <= 7 + w and all(a <= b for a, b in zip(o[1:], far)) and max(1, o[0]) <= min(top, 13): fits.append((w, max(1, o[0])))
    return fits


def going(q, low):
    o, n, l = [off(x, VS) for x in q], len(q), off(low, VS)
    if n == 0: return [0]
    far = lambda w: {1: [17 + w], 2: [5 + w, 17 + w], 3: [w - 7, 5 + w, 17 + w]}[n]
    return [w for w in range(13) if l <= 17 + w and all(a <= b for a, b in zip(o, far(w)))]


if __name__ == '__main__':
    runs, ticks, seed = map(int, sys.argv[1:4])
    seen, bad, first = collections.Counter(), collections.Counter(), {}
    for r in range(runs):
        t = Trio(random.Random(seed * 10**6 + r))
        for _ in range(ticks):
            t.tick()
            for name, i, f in (('coal', 4, coming), ('graphite', 5, going)):
                q, low = t.belts[i]
                k = (name, len(q)); seen[k] += 1
                if not f(q, low): bad[k] += 1; first.setdefault(k, (r, t.time, [off(x, VF if i == 4 else VS) for x in q], t.a, t.level))
    print('seen', dict(seen)); print('no fit', dict(bad)); print(first)
