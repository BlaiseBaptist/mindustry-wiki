#!/usr/bin/env python3
"""Writes model/MultiDuoClock.bend: a craft that has just begun isn't over for 80 ticks."""
import os
H = os.path.dirname(os.path.abspath(__file__)); G = 11930465
def rounded(x): u = 1 << max(0, x.bit_length() - 24); return (x + u // 2) // u * u  # a tie goes up: the most it can be
f = [11930496]
while len(f) < 81: f.append(rounded(f[-1] + G))
f = f[::-1]; assert f[40:][:3] == [489149088, 477218624, 465288160], f[40:43]
def tab(xs): return '[' + ',\n    '.join(', '.join(map(str, xs[i:i+12])) for i in range(0, len(xs), 12)) + ']'
open(f'{H}/../../model/MultiDuoClock.bend', 'w').write(f'''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressClock.bend as Ck
import ./Timing.bend as T

# The clock of a crucible from below: PressClock.bend says that a craft that has just
# begun isn't over for 40 ticks, this says it for 80. Both timings.
# Written by explore/multi/gen_duo_clock.py.

# The most progress when at least so many ticks more don't end the craft.
def brims(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{{}}:
      {tab(f)}
    case M.Nominal{{}}:
      {tab(list(range(81, 0, -1)))}

def stays_ok(t: M.Timing) -> M.Yes(Ck.stays(brims(t), Ck.gain(t), Ck.full(t))):
  match t:
    case M.Float{{}}:
      {{==}}
    case M.Nominal{{}}:
      {{==}}

def long(t: M.Timing) -> T.Le(80n, Ck.size(brims(t))):
  match t:
    case M.Float{{}}:
      {{==}}
    case M.Nominal{{}}:
      {{==}}

def fresh_is(t: M.Timing) -> {{Ck.brim(t, 40n) == Ck.at(brims(t), 80n) : U32}}:
  match t:
    case M.Float{{}}:
      {{==}}
    case M.Nominal{{}}:
      {{==}}

# The next r working ticks don't end the craft.
def Rest(+t: M.Timing, r: Nat, +p: U32) -> Data:
  match r:
    case 0n:
      Unit
    case 1n++j:
      M.Both(T.Below(p, Ck.at(brims(t), 1n+j)), T.Le(1n+j, 80n))

def step(+t: M.Timing, +j: Nat, +p: U32, +low: T.Under(p, Ck.full(t)), +fit: T.Le(1n+j, 80n), +h: T.Below(p, Ck.at(brims(t), 1n+j))) -> M.Both(T.Below(Ck.stepped(t, p), Ck.at(brims(t), j)), T.Under(Ck.stepped(t, p), Ck.full(t))):
  Ck.off(brims(t), j, Ck.gain(t), Ck.full(t), p, stays_ok(t), Ck.gain_short(t), Ck.sum_in(t, p, low), A.le_trans(1n+j, 80n, Ck.size(brims(t)), fit, long(t)), h)

# A working tick that doesn't end the craft.
def rest_on(+t: M.Timing, r: Nat, +p: U32, +low: T.Under(p, Ck.full(t)), h: Rest(t, r, p)) -> Rest(t, A.pred(r), Ck.cut(Ck.stepped(t, p))):
  match r:
    case 0n:
      Unit{{}}
    case 1n:
      Unit{{}}
    case 2n++j:
      (+b, +fit) = h
      (T.below_trans(Ck.cut(Ck.stepped(t, p)), Ck.stepped(t, p), Ck.at(brims(t), 1n+j), Ck.cut_le(Ck.stepped(t, p)), T.first(T.Below(Ck.stepped(t, p), Ck.at(brims(t), 1n+j)), T.Under(Ck.stepped(t, p), Ck.full(t)), step(t, 1n+j, p, low, fit, b))),
        A.le_trans(1n+j, 2n+j, 80n, A.le_succ(1n+j), fit))

# A craft ends only when nothing is left.
def rest_none(+t: M.Timing, r: Nat, +p: U32, +low: T.Under(p, Ck.full(t)), +e: M.No(U32.is_lt(Ck.stepped(t, p), Ck.full(t))), h: Rest(t, r, p)) -> {{r == 0n : Nat}}:
  match r:
    case 0n:
      {{==}}
    case 1n++j:
      (+b, +fit) = h
      Empty.absurd({{1n+j == 0n : Nat}}, A.true_false(Equal.trans(Bool, True{{}}, U32.is_lt(Ck.stepped(t, p), Ck.full(t)), False{{}}, Equal.sym(Bool, U32.is_lt(Ck.stepped(t, p), Ck.full(t)), True{{}}, T.second(T.Below(Ck.stepped(t, p), Ck.at(brims(t), j)), T.Under(Ck.stepped(t, p), Ck.full(t)), step(t, j, p, low, fit, b))), e)))

# And then there are 80 again.
def rest_new(+t: M.Timing, +p: U32, +low: T.Under(p, Ck.full(t)), +e: M.No(U32.is_lt(Ck.stepped(t, p), Ck.full(t)))) -> Rest(t, 80n, Ck.cut((Ck.stepped(t, p) - Ck.full(t) : U32))):
  +x = {{(Ck.stepped(t, p) - Ck.full(t) : U32) : U32}}
  ((%fresh_is(t) : T.Below(Ck.cut(x), _); T.below_trans(Ck.cut(x), x, Ck.brim(t, 40n), Ck.cut_le(x), Ck.wrapped(t, p, low, e))), {{==}})

def rest_most(+t: M.Timing, r: Nat, +p: U32, h: Rest(t, r, p)) -> T.Le(r, 80n):
  match r:
    case 0n:
      {{==}}
    case 1n++j:
      (b, fit) = h
      fit
''')
