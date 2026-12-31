"""Writes model/PlastClock.bend: python3 explore/plast/proof/clock.py > model/PlastClock.bend

The shape is from explore/graphite/proof/clock.py (claude/bend2-graphite fb20c37a)."""
GAIN, WHOLE, TICKS = 8947849, 2 ** 29, 60


def cut(s, up):
    if s < 2 ** 24:
        return s
    h = 1
    while s >= h * 2 ** 25:
        h *= 2
    return (s + (h if up else h - 1)) & ~(2 * h - 1)


def most(g, full):
    """[j]: the most progress with which the next j steps don't end a craft."""
    xs = [full - 1]
    for _ in range(TICKS - 1):
        lo, hi = 0, xs[-1]
        while lo < hi:
            m = (lo + hi + 1) // 2
            lo, hi = (m, hi) if cut(m + g, True) <= xs[-1] else (lo, m - 1)
        xs.append(lo)
    return xs


def show(xs):
    rows = [', '.join(map(str, xs[i:i + 12])) for i in range(0, len(xs), 12)]
    return '[' + ',\n    '.join(rows) + ']'


F, N = most(GAIN, WHOLE), most(1, TICKS)
assert F[-1] >= cut(WHOLE - 1 + GAIN, True) - WHOLE and N[-1] == 0 and len(F) == 60
s = open(__file__.replace('clock.py', 'clock.src')).read()
print(s.replace('$FLOAT', show(F)).replace('$NOMINAL', show(N)).replace('$MARKS', show(list(range(TICKS, -1, -1)))), end='')
