"""Writes model/PulvClock.bend: python3 explore/pulver/proof/clock.py > model/PulvClock.bend"""
GAIN, WHOLE, TICKS, SOON = 13421773, 2 ** 29, 40, 39


def cut(s, up):
    if s < 2 ** 24:
        return s
    h = 1
    while s >= h * 2 ** 25:
        h *= 2
    return (s + (h if up else h - 1)) & ~(2 * h - 1)


def least(g, r, n):
    xs = [0]
    for _ in range(n):
        xs.append(r(xs[-1] + g, False))
    return xs[::-1]


def most(g, full, r):
    xs = [r(full - 1 + g, True) - full]
    for _ in range(SOON):
        xs.append(r(xs[-1] + g, True))
    return xs[::-1]


def show(xs):
    rows = [', '.join(map(str, xs[i:i + 12])) for i in range(0, len(xs), 12)]
    return '[' + ',\n    '.join(rows) + ']'


F1, F2 = least(GAIN, cut, TICKS + 1), most(GAIN, WHOLE, cut)
N1, N2 = least(1, cut, TICKS), most(1, TICKS, cut)
assert F1[0] >= WHOLE and N1[0] >= TICKS and F2[0] < WHOLE and N2[0] < TICKS
print(f'''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressRound.bend as Rd
import ./Timing.bend as T

# The clock of a pulverizer: what one working tick does to its progress, for
# both timings. A craft takes {TICKS} ticks at most under Nominal timing and {TICKS + 1} under
# Float, and one that has just begun doesn't end in the next {SOON}.
#
# mark(t, c): the least progress when at most c ticks are left.
# brim(t, j): the most progress when at least j ticks more don't end the craft.
# Both are tables, checked step by step with PressRound.
#
# The general lemmas (on, off; from claude/bend2-graphite) hold for any maker; only the tables are the pulverizer's.
# Written by explore/pulver/proof/clock.py.

def gain(t: M.Timing) -> U32:
  match t:
    case M.Float{{}}:
      {GAIN}
    case M.Nominal{{}}:
      1

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{{}}:
      {WHOLE}
    case M.Nominal{{}}:
      {TICKS}

def marks(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{{}}:
      {show(F1)}
    case M.Nominal{{}}:
      {show(N1)}

def brims(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{{}}:
      {show(F2)}
    case M.Nominal{{}}:
      {show(N2)}
''')
print(open(__file__.replace('clock.py', 'clock.bend')).read(), end='')
