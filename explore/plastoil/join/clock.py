"""Prints explore/plastoil/join/clock.src, the clock of the spore press for both timings:
Oil in the game's 32-bit floats, Even with a tick as 1 of 20. After explore/fluids/proof/clock.py.

  python3 explore/plastoil/join/clock.py > explore/plastoil/join/clock.src
"""
# gain a tick, a whole craft, craftTime, ticks for the second table
import re

KINDS = {'Oil': (26843546, 1 << 29, 20, 1), 'Even': (1, 20, 20, 1)}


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


CUT = (('def cut(+z: Brew, +x: U32) -> U32:\n  M.lower(x, full(z))', """# The model cuts progress at a whole craft of the floats, 2^29, in both timings.
def whole(+z: Brew) -> U32:
  536870912

def full_whole(z: Brew) -> T.Below(full(z), whole(z)):
  match z:
    case Oil{}:
      {==}
    case Even{}:
      {==}

def cut(+z: Brew, +x: U32) -> U32:
  M.lower(x, whole(z))"""),
       ('T.lower_le(x, full(z), U32.is_lt(full(z), x), {==})', 'T.lower_le(x, whole(z), U32.is_lt(whole(z), x), {==})'),
       ('C.pick_low(U32.is_lt(full(z), x), x, full(z), m, a, c)', 'C.pick_low(U32.is_lt(whole(z), x), x, whole(z), m, T.below_trans(m, full(z), whole(z), a, full_whole(z)), c)'),
       ('U32.is_eq(x, GL.paced(gain(z), full(z), p))', 'U32.is_eq(x, M.lower(M.pick(U32.is_lt(stepped(z, p), full(z)), stepped(z, p), (stepped(z, p) - full(z) : U32)), whole(z)))'))


def cases(f):
    return '\n'.join(f'    case {k}{{}}:\n      {f(*v)}' for k, v in KINDS.items())


def top(s):
    """The kinds of maker of the source, for the kinds of clock here."""
    for a, b in CUT:
        assert a in s, a
        s = s.replace(a, b)
    s = s.replace('  Slag{}\n  Oil{}\n  Cryo{}\n', '  Oil{}\n  Even{}\n')
    for a in ('Slag', 'Cryo', 'Oil'):
        s = re.sub(rf'    case {a}{{}}:\n(      .*\n)+', lambda m: m[0] + m[0].replace(a, 'Even') if a == 'Oil' else '', s)
    return re.sub(r'# The clocks of the melter(.|\n)*?# mark', '# The clock of the spore press beside a plastanium compressor, for both timings: Oil with\n# the game\'s 32-bit floats, Even with a tick as 1 of 20. A craft never takes more than 20\n# ticks.\n#\n# mark', s).replace('explore/fluids/proof/clock.py', 'explore/plastoil/join/clock.py')


for k, (g, w, n, soon) in KINDS.items():
    assert most(g, w, soon)[0] < w, k
    assert soon > 1 or least(g, n)[0] >= w, k
print(top(open(__file__.replace('plastoil/join/clock.py', 'fluids/proof/clock.top')).read())
      .replace('GAINS', cases(lambda g, w, n, s: g)).replace('WHOLES', cases(lambda g, w, n, s: w))
      .replace('SPANS', cases(lambda g, w, n, s: f'{n}n')).replace('SOONS', cases(lambda g, w, n, s: f'{s}n'))
      .replace('MARKS', cases(lambda g, w, n, s: show(least(g, n)) if s == 1 else '[0]'))
      .replace('BRIMS', cases(lambda g, w, n, s: show(most(g, w, s)))), end='')
