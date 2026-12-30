#!/usr/bin/env python3
"""Writes model/KilnClock.bend: the craft clock of a kiln under both timings. Run from anywhere."""
import os
G = 17895698; ONE = 1 << 29
def rung(s):
    lo, h = 1 << 24, 1
    if s < lo: return None
    while s >= 2 * lo: lo *= 2; h *= 2
    return h
def cut(s, up):
    h = rung(s)
    return s if h is None else (s + (h if up else h - 1)) & ~(2 * h - 1)
LO = [0]; HI = [G]
for _ in range(29): LO.append(cut(LO[-1] + G, False)); HI.append(cut(HI[-1] + G, True))
HI[29] = ONE - 1      # a craft that goes on is below the end
R = [(1 << i, i + 1, 1 << (24 + i), 1 << (25 + i)) for i in range(6)]
RS = ['T.Rung{%d, %dn, %d, %d}' % r for r in R]
def table(name, xs, comment):
    return '# %s\ndef %s(cc: Nat) -> U32:\n  match cc:\n%s\n    case 30n+k:\n      0\n' % (comment, name, '\n'.join('    case %dn:\n      %d' % (k, xs[29 - k]) for k in range(30)))
rungs = ''
for i in range(5, -1, -1):
    h, k, lo, hi = R[i]; rest = '[%s]' % ', '.join(RS[i:]); tail = '[%s]' % ', '.join(RS[i + 1:])
    nxt = ('''      Empty.absurd(T.Below(T_, M.rounded.go(1n, s, 64, U32.is_lt(s, 2147483648))), M.clash(Equal.trans(Bool, False{}, U32.is_lt(s, 1073741824), True{},
        Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, e), top)))''' if i == 5 else
           '''      foot%d(U32.is_lt(s, %d), s, t, T_, {==}, e, le, top, M.right(foot_ok(%s, t, T_), all_foot(%s, t, T_), ok))''' % (i + 2, R[i + 1][3], RS[i], tail))
    rungs += f'''
def foot{i + 1}(b: Bool, +s: U32, +t: U32, +T_: U32, +e: {{U32.is_lt(s, {hi}) == b : Bool}}, +no: M.No(U32.is_lt(s, {lo})), +le: T.Below(t, s), +top: T.Under(s, 1073741824),
  +ok: M.Yes(all_foot({rest}, t, T_))) -> T.Below(T_, M.rounded.go({7 - i}n, s, {h}, b)):
  match b:
    case True{{}}:
      foot_in({h}, {k}n, {lo}, {hi}, s, t, T_, {{==}}, M.left(foot_ok({RS[i]}, t, T_), all_foot({tail}, t, T_), ok), le, e, no)
    case False{{}}:
{nxt}
'''
on = '\n'.join('    case %dn:\n      (({==}, {==}), ({==}, {==}))' % k for k in range(1, 30))
def dead(k, goal): return '    case %dn:\n      Empty.absurd(%s, %s)' % (k, goal, 'x')
text = f'''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The craft clock of a kiln: 30 ticks, 17895698 / 2^29 of a craft a tick in 32-bit
# floats. Written by explore/metaglass/gen/clock.py.
#
# With cc = 29 .. 0 the progress lies between lo(cc) and hi(cc). From there a
# craft can't end before cc is 1, and it ends at cc = 0 at the latest: a craft
# never takes more than 30 ticks and now and then 29.

def Le(a: Nat, b: Nat) -> Data:
  T.Le(a, b)

# ---- Rounding from below ----
# Timing.rounds bounds M.rounded from above. Here the other side: what is at
# least t rounds to at least T_.

def higher(+a: U32, +b: U32) -> U32:
  M.pick(U32.is_le(a, b), b, a)

def higher_le.if(b: Bool, -x: U32, -y: U32, -s: U32, hx: T.Below(x, s), hy: T.Below(y, s)) -> T.Below(M.pick(b, y, x), s):
  match b:
    case True{{}}:
      hy
    case False{{}}:
      hx

def higher_le(+x: U32, +y: U32, -s: U32, hx: T.Below(x, s), hy: T.Below(y, s)) -> T.Below(higher(x, y), s):
  higher_le.if(U32.is_le(x, y), x, y, s, hx, hy)

# What rounding does on this power of two to values from t on is at least T_.
def foot_ok(r: T.Rung, +t: U32, +T_: U32) -> Bool:
  match r:
    case T.Rung{{+half, k, +lo, +hi}}:
      U32.is_le(hi, t) || (Bool.not(T.tall32(higher(lo, t))) && U32.is_le(T_, ((higher(lo, t) + (half - 1 : U32) : U32) .&. U32{{T.high(32n, k)}} : U32)))

def all_foot(rs: +List<T.Rung>, +t: U32, +T_: U32) -> Bool:
  match rs:
    case Nil{{}}:
      True{{}}
    case Con{{r, rest}}:
      foot_ok(r, t, T_) && all_foot(rest, t, T_)

def footed(+t: U32, +T_: U32) -> Bool:
  (U32.is_le(16777216, t) || U32.is_le(T_, t)) && all_foot(T.rungs(), t, T_)

def not_under(+s: U32, +t: U32, +hi: U32, +le: T.Below(t, s), +up: T.Under(s, hi), b: Bool, e: {{U32.is_le(hi, t) == b : Bool}}) -> M.No(b):
  match b:
    case False{{}}:
      {{==}}
    case True{{}}:
      Empty.absurd(M.No(True{{}}), T.apart(T.val(hi), T.val(s), T.lt_val(s, hi, up), A.le_trans(T.val(hi), T.val(t), T.val(s), T.le_val(hi, t, e), T.le_val(t, s, le))))

def foot_mask(+s: U32, +f: U32, +half: U32, +k: Nat, +even: Bool, +ts: M.No(T.tall32(s)), +tf: M.No(T.tall32(f)),
  +e2: {{U32.not(((half + half : U32) - 1 : U32)) == U32{{T.high(32n, k)}} : U32}},
  +th: M.No(T.tall32(half)), +tp: M.No(T.tall32((half - 1 : U32))), +le: T.Below((half - 1 : U32), half), +h: T.Below(f, s)) ->
    Le(T.val(((f + (half - 1 : U32) : U32) .&. U32{{T.high(32n, k)}} : U32)), T.val((((s + M.tie(half, even) : U32)) .&. U32.not(((half + half : U32) - 1 : U32)) : U32))):
  +t = {{M.tie(half, even) : U32}}
  %Equal.sym(U32, U32.not(((half + half : U32) - 1 : U32)), U32{{T.high(32n, k)}}, e2) :
    Le(T.val(((f + (half - 1 : U32) : U32) .&. U32{{T.high(32n, k)}} : U32)), T.val(((s + t : U32) .&. _ : U32)))
  +u = T.add_least(s, t, ts, T.tie_short(even, half, tp, th))
  +v = T.add_most(f, (half - 1 : U32), tf, tp)
  T.mask_mono_val(k, (f + (half - 1 : U32) : U32), (s + t : U32),
    T.lin(T.Claim{{T.V{{0n}}, T.V{{1n}}}}, [T.Claim{{T.V{{0n}}, T.Plus{{T.V{{2n}}, T.V{{3n}}}}}}, T.Claim{{T.Plus{{T.V{{4n}}, T.V{{5n}}}}, T.V{{1n}}}}, T.Claim{{T.V{{2n}}, T.V{{4n}}}}, T.Claim{{T.V{{3n}}, T.V{{5n}}}}],
      [T.val((f + (half - 1 : U32) : U32)), T.val((s + t : U32)), T.val(f), T.val((half - 1 : U32)), T.val(s), T.val(t)],
      (v, (u, (T.le_val(f, s, h), (T.le_val((half - 1 : U32), t, T.tie_big(even, half, le)), Unit{{}})))), {{==}}))

def foot_in(+half: U32, +k: Nat, +lo: U32, +hi: U32, +s: U32, +t: U32, +T_: U32, +ok: M.Yes(T.sturdy(T.Rung{{half, k, lo, hi}})),
  +cap: M.Yes(foot_ok(T.Rung{{half, k, lo, hi}}, t, T_)), +le: T.Below(t, s), +up: T.Under(s, hi), +no: M.No(U32.is_lt(s, lo))) -> T.Below(T_, M.nearest(s, half)):
  +c1 = {{U32.is_eq(((half - 1 : U32) + half : U32), ((half + half : U32) - 1 : U32)) : Bool}}
  +c2 = {{U32.is_eq(U32.not(((half + half : U32) - 1 : U32)), U32{{T.high(32n, k)}}) : Bool}}
  +c3 = {{Bool.not(T.tall32(half)) : Bool}}
  +c4 = {{Bool.not(T.tall32((half - 1 : U32))) : Bool}}
  +c5 = {{U32.is_le((half - 1 : U32), half) : Bool}}
  +c6 = {{Bool.not(T.tall32(hi)) : Bool}}
  +c7 = {{U32.is_le(half, 32) : Bool}}
  +r1 = {{M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && c7)))), ok) : M.Yes(c2 && (c3 && (c4 && (c5 && (c6 && c7)))))}}
  +r2 = {{M.right(c2, c3 && (c4 && (c5 && (c6 && c7))), r1) : M.Yes(c3 && (c4 && (c5 && (c6 && c7))))}}
  +r3 = {{M.right(c3, c4 && (c5 && (c6 && c7)), r2) : M.Yes(c4 && (c5 && (c6 && c7)))}}
  +r4 = {{M.right(c4, c5 && (c6 && c7), r3) : M.Yes(c5 && (c6 && c7))}}
  +r5 = {{M.right(c5, c6 && c7, r4) : M.Yes(c6 && c7)}}
  +th = T.not_no(T.tall32(half), M.left(c3, c4 && (c5 && (c6 && c7)), r2))
  +tp = T.not_no(T.tall32((half - 1 : U32)), M.left(c4, c5 && (c6 && c7), r3))
  +lh = {{M.left(c5, c6 && c7, r4) : T.Below((half - 1 : U32), half)}}
  +ti = T.not_no(T.tall32(hi), M.left(c6, c7, r5))
  +ts = T.small(s, hi, T.lt_le(s, hi, up), ti)
  +f = {{higher(lo, t) : U32}}
  +mk = {{((f + (half - 1 : U32) : U32) .&. U32{{T.high(32n, k)}} : U32) : U32}}
  +cp = {{T.or_right(U32.is_le(hi, t), Bool.not(T.tall32(f)) && U32.is_le(T_, mk), cap, not_under(s, t, hi, le, up, U32.is_le(hi, t), {{==}})) : M.Yes(Bool.not(T.tall32(f)) && U32.is_le(T_, mk))}}
  +tf = T.not_no(T.tall32(f), M.left(Bool.not(T.tall32(f)), U32.is_le(T_, mk), cp))
  +cT = {{M.right(Bool.not(T.tall32(f)), U32.is_le(T_, mk), cp) : T.Below(T_, mk)}}
  +even = {{U32.is_zero((s .&. (half + half : U32) : U32)) : Bool}}
  T.val_le(T_, M.nearest(s, half), A.le_trans(T.val(T_), T.val(mk), T.val(M.nearest(s, half)), T.le_val(T_, mk, cT),
    foot_mask(s, f, half, k, even, ts, tf, M.u32_sound(U32.not(((half + half : U32) - 1 : U32)), U32{{T.high(32n, k)}},
      M.left(c2, c3 && (c4 && (c5 && (c6 && c7))), r1)), th, tp, lh, higher_le(lo, t, s, T.val_le(lo, s, T.nlt_val(s, lo, no)), le))))
{rungs}
def foot0(b: Bool, +s: U32, +t: U32, +T_: U32, +e: {{U32.is_lt(s, 16777216) == b : Bool}}, +le: T.Below(t, s), +top: T.Under(s, 1073741824), +ok: M.Yes(footed(t, T_))) ->
    T.Below(T_, M.rounded.if(s, b)):
  match b:
    case True{{}}:
      T.below_trans(T_, t, s, T.or_right(U32.is_le(16777216, t), U32.is_le(T_, t), M.left(U32.is_le(16777216, t) || U32.is_le(T_, t), all_foot(T.rungs(), t, T_), ok),
        not_under(s, t, 16777216, le, e, U32.is_le(16777216, t), {{==}})), le)
    case False{{}}:
      foot1(U32.is_lt(s, 33554432), s, t, T_, {{==}}, e, le, top, M.right(U32.is_le(16777216, t) || U32.is_le(T_, t), all_foot(T.rungs(), t, T_), ok))

# What is at least t and below 2^30 rounds to at least T_: a finite check.
def lifts(+s: U32, +t: U32, +T_: U32, +le: T.Below(t, s), +top: T.Under(s, 1073741824), +ok: M.Yes(footed(t, T_))) -> T.Below(T_, M.rounded(s)):
  foot0(U32.is_lt(s, 16777216), s, t, T_, {{==}}, le, top, ok)

# ---- The progress with cc steps to go ----

{table('lo', LO, 'The least progress: from 0, every tie rounded down.')}
{table('hi', HI, 'The most progress: from one step, every tie rounded up.')}
{table('nom', list(range(30)), 'The progress under Nominal timing, in ticks.')}
def gain_of(t: M.Timing) -> U32:
  match t:
    case M.Float{{}}:
      {G}
    case M.Nominal{{}}:
      1

def full_of(t: M.Timing) -> U32:
  match t:
    case M.Float{{}}:
      M.one()
    case M.Nominal{{}}:
      30

def step_of(+t: M.Timing, +pr: U32) -> U32:
  M.rounded((pr + gain_of(t) : U32))

# cc full steps, or one less, are left before the step that ends the craft.
def Clk(t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  match t:
    case M.Float{{}}:
      M.Both(Le(cc, 29n), M.Both(T.Below(lo(cc), pr), T.Below(pr, hi(cc))))
    case M.Nominal{{}}:
      M.Both(Le(cc, 29n), {{pr == nom(cc) : U32}})
'''
if __name__ == '__main__':
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'model', 'KilnClock.bend')
    more = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'clock_end.bend')).read()
    def cs(r, f): return '\n'.join('    case %dn:\n      %s' % (k, f(k)) for k in r)
    more = more.replace('@EDGES', cs(range(29), lambda k: '({==}, ({==}, ({==}, ({==}, {==}))))'))
    more = more.replace('@NOM', cs(range(1, 30), lambda k: '(({==}, {==}), {==})'))
    more = more.replace('@MID', cs(range(28), lambda k: '{==}'))
    more = more.replace('@OVER', cs(range(1, 30), lambda k: 'Empty.absurd(Over(M.Nominal{}, %dn, nom(%dn)), A.true_false(e))' % (k, k)))
    open(out, 'w').write(text + '\n' + more)
