"""Prints explore/fluids/proof/clock.src, the clocks of the melter, the spore press and
the cryofluid mixer in the game's 32-bit floats. After explore/graphite/proof/clock.py.

  python3 explore/fluids/proof/clock.py > explore/fluids/proof/clock.src
"""
# gain a tick, a whole craft, craftTime, ticks for the second table
KINDS = {'Slag': (53687092, 1 << 29, 10, 1), 'Oil': (26843546, 1 << 29, 20, 1), 'Cryo': (8947849, 1 << 30, 120, 119)}


def cut(s, up):
    if s < 1 << 24:
        return s
    h = 1
    while s >= h << 25:
        h *= 2
    return (s + (h if up else h - 1)) & ~(2 * h - 1)


def least(g, n):
    xs = [0]
    for _ in range(n):
        xs.append(cut(xs[-1] + g, False))
    return xs[::-1]


def most(g, full, n):
    xs = [max(cut(full - 1 + g, True) - full, cut(g, True))]
    for _ in range(n):
        xs.append(cut(xs[-1] + g, True))
    return xs[::-1]


def show(xs):
    rows = [', '.join(map(str, xs[i:i + 12])) for i in range(0, len(xs), 12)]
    return '[' + ',\n    '.join(rows) + ']'


def cases(f):
    return '\n'.join(f'    case {k}{{}}:\n      {f(*v)}' for k, v in KINDS.items())


for k, (g, w, n, soon) in KINDS.items():
    assert most(g, w, soon)[0] < w, k
    assert soon > 1 or least(g, n)[0] >= w, k
print(open(__file__.replace('clock.py', 'clock.top')).read()
      .replace('GAINS', cases(lambda g, w, n, s: g)).replace('WHOLES', cases(lambda g, w, n, s: w))
      .replace('SPANS', cases(lambda g, w, n, s: f'{n}n')).replace('SOONS', cases(lambda g, w, n, s: f'{s}n'))
      .replace('MARKS', cases(lambda g, w, n, s: show(least(g, n)) if s == 1 else '[0]'))
      .replace('BRIMS', cases(lambda g, w, n, s: show(most(g, w, s)))), end='')
