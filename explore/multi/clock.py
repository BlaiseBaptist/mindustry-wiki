"""Writes model/MultiClock.bend from the graphite press's model/PressClock.bend: python3 explore/multi/clock.py"""
GAIN, FULL, TICKS, SOON = 17895698, 2 ** 29, 30, 28
def cut(s, up):
    if s < 2 ** 24: return s
    h = 1
    while s >= h * 2 ** 25: h *= 2
    return (s + (h if up else h - 1)) & ~(2 * h - 1)
def least(g, r):
    xs = [0]
    for _ in range(TICKS): xs.append(r(xs[-1] + g, False))
    return xs[::-1]
def most(g, full, r):
    xs = [max(r(full - 1 + g, True) - full, r(g, True))]
    for _ in range(SOON): xs.append(r(xs[-1] + g, True))
    return xs[::-1]
show = lambda xs: '[' + ',\n    '.join(', '.join(map(str, xs[i:i + 12])) for i in range(0, len(xs), 12)) + ']'
F1, F2, N1, N2 = least(GAIN, cut), most(GAIN, FULL, cut), least(1, cut), most(1, TICKS, cut)
print(F1[0] - FULL, FULL - F2[0], N1[0], N2[0])
assert F1[0] >= FULL and N1[0] >= TICKS and F2[0] < FULL and N2[0] < TICKS
import re
s = open('model/PressClock.bend').read()
i, j = s.index('def gain('), s.index('def at(')
g = s[s.index('# ---- The press ----'):]
g = g.replace('90n', '30n').replace('40n', '28n').replace('1073741824', '536870912').replace('2^30', '2^29').replace('90 ticks', '30 ticks').replace('40 at least', '28 at least')
g = re.sub(r'(?<![\w.])(on|off|zero_least)\(', r'C.\1(', g).replace(' size(', ' C.size(').replace('(climbs(', '(C.climbs(').replace('(stays(', '(C.stays(').replace(', size(', ', C.size(')
head = f'''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressRound.bend as Rd
import ./Timing.bend as T

# The clock of a multi-press: what one working tick does to its progress, for
# both timings. A craft never takes more than {TICKS} ticks, and one that has just
# begun is not over for {SOON} ticks (in floats one in some 93,000 takes 29).
#
# mark(t, c): the least progress when at most c ticks are left.
# brim(t, j): the most progress when at least j ticks more don't end the craft.
# As PressClock.bend, with other tables. Written by explore/multi/clock.py.

def gain(t: M.Timing) -> U32:
  match t:
    case M.Float{{}}:
      {GAIN}
    case M.Nominal{{}}:
      1

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{{}}:
      {FULL}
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

def mark(+t: M.Timing, +c: Nat) -> U32:
  C.at(marks(t), c)

def brim(+t: M.Timing, +j: Nat) -> U32:
  C.at(brims(t), j)

def stepped(+t: M.Timing, +p: U32) -> U32:
  M.rounded((p + gain(t) : U32))

'''
open('model/MultiClock.bend', 'w').write(head + g)
