import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# What rounding to a 32-bit float leaves at least and at most, for sums below
# 2^31. (Timing.rounded_under does the second below 2^30.)
#
# reaches(m, t): whatever is at least m is at least t after rounding.
# keeps(m, t): whatever is at most m is at most t after rounding.
# Both are finite checks on two numbers, no search, so a table of a craft's
# steps can be checked one step at a time. Any maker can use it.
#
# Written by explore/graphite/proof/round.py.

# ---- One power of two ----

def firm(r: T.Rung) -> Bool:
  match r:
    case T.Rung{+half, k, lo, hi}:
      U32.is_eq(U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}) &&
        (Bool.not(T.tall32(half)) && (Bool.not(T.tall32((half - 1 : U32))) && U32.is_le((half - 1 : U32), half)))

# The smallest value on a rung that is at least m.
def foot(+m: U32, +lo: U32) -> U32:
  M.pick(U32.is_le(m, lo), lo, m)

# What rounding down does to values from m on, on this rung.
def lifts(r: T.Rung, +m: U32, +t: U32) -> Bool:
  match r:
    case T.Rung{+half, k, +lo, hi}:
      U32.is_le(hi, m) || (Bool.not(T.tall32(foot(m, lo))) &&
        U32.is_le(t, ((foot(m, lo) + (half - 1 : U32) : U32) .&. U32{T.high(32n, k)} : U32)))

def foot_le(b: Bool, +s: U32, +lo: U32, +m: U32, a: T.Below(lo, s), c: T.Below(m, s)) -> T.Below(M.pick(b, lo, m), s):
  match b:
    case True{}:
      a
    case False{}:
      c

def hi_out(+s: U32, +m: U32, +hi: U32, +up: T.Under(s, hi), +le: T.Below(m, s), b: Bool, e: {U32.is_le(hi, m) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), T.apart(T.val(m), T.val(s), A.le_trans(1n+T.val(s), T.val(hi), T.val(m), T.lt_val(s, hi, up), T.le_val(hi, m, e)) , T.le_val(m, s, le)))

# From m on, rounding stays at or above what m + half - 1 is cut to.
def cut_low(+s: U32, +half: U32, +k: Nat, +even: Bool, +m: U32, +ts: M.No(T.tall32(s)), +tm: M.No(T.tall32(m)),
  +e2: {U32.not(((half + half : U32) - 1 : U32)) == U32{T.high(32n, k)} : U32},
  +th: M.No(T.tall32(half)), +tp: M.No(T.tall32((half - 1 : U32))), +le: T.Below((half - 1 : U32), half), +h: T.Below(m, s)) ->
    T.Le(T.val(((m + (half - 1 : U32) : U32) .&. U32{T.high(32n, k)} : U32)),
      T.val((((s + M.tie(half, even) : U32)) .&. U32.not(((half + half : U32) - 1 : U32)) : U32))):
  +t = {M.tie(half, even) : U32}
  +d = {(half - 1 : U32) : U32}
  %Equal.sym(U32, U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}, e2) :
    T.Le(T.val(((m + d : U32) .&. U32{T.high(32n, k)} : U32)), T.val(((s + t : U32) .&. _ : U32)))
  +u = T.add_most(m, d, tm, tp)
  +v = T.add_least(s, t, ts, T.tie_short(even, half, tp, th))
  T.mask_mono_val(k, (m + d : U32), (s + t : U32),
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.V{1n}}, T.Claim{T.V{2n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{5n}}],
      [T.val((m + d : U32)), T.val((s + t : U32)), T.val(m), T.val(d), T.val(s), T.val(t)],
      (u, (v, (T.le_val(m, s, h), (T.le_val(d, t, T.tie_big(even, half, le)), Unit{})))), {==}))

def on_rung(+half: U32, +k: Nat, +lo: U32, +hi: U32, +s: U32, +m: U32, +t: U32, +ok: M.Yes(firm(T.Rung{half, k, lo, hi})),
  +cap: M.Yes(lifts(T.Rung{half, k, lo, hi}, m, t)), +le: T.Below(m, s), +ts: M.No(T.tall32(s)), +up: T.Under(s, hi), +no: M.No(U32.is_lt(s, lo))) ->
    T.Below(t, M.nearest(s, half)):
  +c1 = {U32.is_eq(U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}) : Bool}
  +c2 = {Bool.not(T.tall32(half)) : Bool}
  +c3 = {Bool.not(T.tall32((half - 1 : U32))) : Bool}
  +c4 = {U32.is_le((half - 1 : U32), half) : Bool}
  +r1 = {M.right(c1, c2 && (c3 && c4), ok) : M.Yes(c2 && (c3 && c4))}
  +r2 = {M.right(c2, c3 && c4, r1) : M.Yes(c3 && c4)}
  +th = T.not_no(T.tall32(half), M.left(c2, c3 && c4, r1))
  +tp = T.not_no(T.tall32((half - 1 : U32)), M.left(c3, c4, r2))
  +f = {foot(m, lo) : U32}
  +cut = {((f + (half - 1 : U32) : U32) .&. U32{T.high(32n, k)} : U32) : U32}
  +cp = {T.or_right(U32.is_le(hi, m), Bool.not(T.tall32(f)) && U32.is_le(t, cut), cap, hi_out(s, m, hi, up, le, U32.is_le(hi, m), {==})) :
    M.Yes(Bool.not(T.tall32(f)) && U32.is_le(t, cut))}
  +even = {U32.is_zero((s .&. (half + half : U32) : U32)) : Bool}
  T.val_le(t, M.nearest(s, half), A.le_trans(T.val(t), T.val(cut), T.val(M.nearest(s, half)),
    T.le_val(t, cut, M.right(Bool.not(T.tall32(f)), U32.is_le(t, cut), cp)),
    cut_low(s, half, k, even, f, ts, T.not_no(T.tall32(f), M.left(Bool.not(T.tall32(f)), U32.is_le(t, cut), cp)),
      M.u32_sound(U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}, M.left(c1, c2 && (c3 && c4), ok)),
      th, tp, M.right(c3, c4, r2), foot_le(U32.is_le(m, lo), s, lo, m, T.val_le(lo, s, T.nlt_val(s, lo, no)), le))))

# ---- rounded, whole ----

def all_lift(rs: +List<T.Rung>, +m: U32, +t: U32) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      lifts(r, m, t) && all_lift(rest, m, t)

def reaches(+m: U32, +t: U32) -> Bool:
  (U32.is_le(16777216, m) || U32.is_le(t, m)) && all_lift([T.Rung{1, 1n, 16777216, 33554432}, T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t)

def past(+s: U32, +t: U32, +top: T.Under(s, 2147483648), no: M.No(U32.is_lt(s, 2147483648)), -r: U32) -> T.Below(t, r):
  Empty.absurd(T.Below(t, r), M.clash(Equal.trans(Bool, False{}, U32.is_lt(s, 2147483648), True{},
    Equal.sym(Bool, U32.is_lt(s, 2147483648), False{}, no), top)))

def not_tall(+s: U32, +top: T.Under(s, 2147483648)) -> M.No(T.tall32(s)):
  T.small(s, 2147483647, T.lt_down(s, 2147483648, top), {==})

def rung7(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 2147483648) == b : Bool}, +no: M.No(U32.is_lt(s, 1073741824)), +le: T.Below(m, s),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_lift([T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(t, M.rounded.go(1n, s, 64, b)):
  match b:
    case True{}:
      on_rung(64, 7n, 1073741824, 2147483648, s, m, t, {==}, M.left(lifts(T.Rung{64, 7n, 1073741824, 2147483648}, m, t), all_lift([], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      past(s, t, top, e, M.rounded.go(0n, s, 128, U32.is_lt(s, 0)))

def rung6(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 1073741824) == b : Bool}, +no: M.No(U32.is_lt(s, 536870912)), +le: T.Below(m, s),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_lift([T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(t, M.rounded.go(2n, s, 32, b)):
  match b:
    case True{}:
      on_rung(32, 6n, 536870912, 1073741824, s, m, t, {==}, M.left(lifts(T.Rung{32, 6n, 536870912, 1073741824}, m, t), all_lift([T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      rung7(U32.is_lt(s, 2147483648), s, m, t, {==}, e, le, top, M.right(lifts(T.Rung{32, 6n, 536870912, 1073741824}, m, t), all_lift([T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def rung5(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 536870912) == b : Bool}, +no: M.No(U32.is_lt(s, 268435456)), +le: T.Below(m, s),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_lift([T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(t, M.rounded.go(3n, s, 16, b)):
  match b:
    case True{}:
      on_rung(16, 5n, 268435456, 536870912, s, m, t, {==}, M.left(lifts(T.Rung{16, 5n, 268435456, 536870912}, m, t), all_lift([T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      rung6(U32.is_lt(s, 1073741824), s, m, t, {==}, e, le, top, M.right(lifts(T.Rung{16, 5n, 268435456, 536870912}, m, t), all_lift([T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def rung4(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 268435456) == b : Bool}, +no: M.No(U32.is_lt(s, 134217728)), +le: T.Below(m, s),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_lift([T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(t, M.rounded.go(4n, s, 8, b)):
  match b:
    case True{}:
      on_rung(8, 4n, 134217728, 268435456, s, m, t, {==}, M.left(lifts(T.Rung{8, 4n, 134217728, 268435456}, m, t), all_lift([T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      rung5(U32.is_lt(s, 536870912), s, m, t, {==}, e, le, top, M.right(lifts(T.Rung{8, 4n, 134217728, 268435456}, m, t), all_lift([T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def rung3(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 134217728) == b : Bool}, +no: M.No(U32.is_lt(s, 67108864)), +le: T.Below(m, s),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_lift([T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(t, M.rounded.go(5n, s, 4, b)):
  match b:
    case True{}:
      on_rung(4, 3n, 67108864, 134217728, s, m, t, {==}, M.left(lifts(T.Rung{4, 3n, 67108864, 134217728}, m, t), all_lift([T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      rung4(U32.is_lt(s, 268435456), s, m, t, {==}, e, le, top, M.right(lifts(T.Rung{4, 3n, 67108864, 134217728}, m, t), all_lift([T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def rung2(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 67108864) == b : Bool}, +no: M.No(U32.is_lt(s, 33554432)), +le: T.Below(m, s),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_lift([T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(t, M.rounded.go(6n, s, 2, b)):
  match b:
    case True{}:
      on_rung(2, 2n, 33554432, 67108864, s, m, t, {==}, M.left(lifts(T.Rung{2, 2n, 33554432, 67108864}, m, t), all_lift([T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      rung3(U32.is_lt(s, 134217728), s, m, t, {==}, e, le, top, M.right(lifts(T.Rung{2, 2n, 33554432, 67108864}, m, t), all_lift([T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def rung1(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 33554432) == b : Bool}, +no: M.No(U32.is_lt(s, 16777216)), +le: T.Below(m, s),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_lift([T.Rung{1, 1n, 16777216, 33554432}, T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(t, M.rounded.go(7n, s, 1, b)):
  match b:
    case True{}:
      on_rung(1, 1n, 16777216, 33554432, s, m, t, {==}, M.left(lifts(T.Rung{1, 1n, 16777216, 33554432}, m, t), all_lift([T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      rung2(U32.is_lt(s, 67108864), s, m, t, {==}, e, le, top, M.right(lifts(T.Rung{1, 1n, 16777216, 33554432}, m, t), all_lift([T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def exact_out(+s: U32, +m: U32, +t: U32, +le: T.Below(m, s), +small: M.Yes(U32.is_lt(s, 16777216)), +ok: M.Yes(U32.is_le(16777216, m) || U32.is_le(t, m))) -> T.Below(t, s):
  T.below_trans(t, m, s, T.or_right(U32.is_le(16777216, m), U32.is_le(t, m), ok, hi_out(s, m, 16777216, small, le, U32.is_le(16777216, m), {==})), le)

def rung0(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 16777216) == b : Bool}, +le: T.Below(m, s),
  +top: T.Under(s, 2147483648), +ok: M.Yes(reaches(m, t))) -> T.Below(t, M.rounded.if(s, b)):
  match b:
    case True{}:
      exact_out(s, m, t, le, e, M.left(U32.is_le(16777216, m) || U32.is_le(t, m), all_lift([T.Rung{1, 1n, 16777216, 33554432}, T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))
    case False{}:
      rung1(U32.is_lt(s, 33554432), s, m, t, {==}, e, le, top, M.right(U32.is_le(16777216, m) || U32.is_le(t, m), all_lift([T.Rung{1, 1n, 16777216, 33554432}, T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

law rounded_over:
  for +s: U32
  for +m: U32
  for +t: U32
  for +le: T.Below(m, s)
  for +top: T.Under(s, 2147483648)
  for +ok: M.Yes(reaches(m, t))
  T.Below(t, M.rounded(s))

def rounded_over(s, m, t, le, top, ok):
  rung0(U32.is_lt(s, 16777216), s, m, t, {==}, le, top, ok)

# ---- From above ----

def tops(r: T.Rung, +m: U32, +t: U32) -> Bool:
  match r:
    case T.Rung{+half, k, lo, +hi}:
      U32.is_lt(m, lo) || (Bool.not(T.tall32(T.crest(m, hi))) &&
        U32.is_le(((T.crest(m, hi) + half : U32) .&. U32{T.high(32n, k)} : U32), t))

def under_rung(+half: U32, +k: Nat, +lo: U32, +hi: U32, +s: U32, +m: U32, +t: U32, +ok: M.Yes(firm(T.Rung{half, k, lo, hi})),
  +cap: M.Yes(tops(T.Rung{half, k, lo, hi}, m, t)), +le: T.Below(s, m), +ts: M.No(T.tall32(s)), +up: T.Under(s, hi), +no: M.No(U32.is_lt(s, lo))) ->
    T.Below(M.nearest(s, half), t):
  +c1 = {U32.is_eq(U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}) : Bool}
  +c2 = {Bool.not(T.tall32(half)) : Bool}
  +c3 = {Bool.not(T.tall32((half - 1 : U32))) : Bool}
  +c4 = {U32.is_le((half - 1 : U32), half) : Bool}
  +r1 = {M.right(c1, c2 && (c3 && c4), ok) : M.Yes(c2 && (c3 && c4))}
  +r2 = {M.right(c2, c3 && c4, r1) : M.Yes(c3 && c4)}
  +th = T.not_no(T.tall32(half), M.left(c2, c3 && c4, r1))
  +tp = T.not_no(T.tall32((half - 1 : U32)), M.left(c3, c4, r2))
  +f = {T.crest(m, hi) : U32}
  +cut = {((f + half : U32) .&. U32{T.high(32n, k)} : U32) : U32}
  +cp = {T.or_right(U32.is_lt(m, lo), Bool.not(T.tall32(f)) && U32.is_le(cut, t), cap, T.lo_out(s, m, lo, no, le, U32.is_lt(m, lo), {==})) :
    M.Yes(Bool.not(T.tall32(f)) && U32.is_le(cut, t))}
  +even = {U32.is_zero((s .&. (half + half : U32) : U32)) : Bool}
  T.val_le(M.nearest(s, half), t, A.le_trans(T.val(M.nearest(s, half)), T.val(cut), T.val(t),
    T.near_hi(s, half, k, even, f, ts, T.not_no(T.tall32(f), M.left(Bool.not(T.tall32(f)), U32.is_le(cut, t), cp)),
      M.u32_sound(U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}, M.left(c1, c2 && (c3 && c4), ok)),
      th, tp, M.right(c3, c4, r2), T.under_crest.if(U32.is_le(m, (hi - 1 : U32)), s, m, hi, le, up)),
    T.le_val(cut, t, M.right(Bool.not(T.tall32(f)), U32.is_le(cut, t), cp))))

def all_top(rs: +List<T.Rung>, +m: U32, +t: U32) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      tops(r, m, t) && all_top(rest, m, t)

def keeps(+m: U32, +t: U32) -> Bool:
  U32.is_le(T.crest(m, 16777216), t) && all_top([T.Rung{1, 1n, 16777216, 33554432}, T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t)

def past_up(+s: U32, +t: U32, +top: T.Under(s, 2147483648), no: M.No(U32.is_lt(s, 2147483648)), -r: U32) -> T.Below(r, t):
  Empty.absurd(T.Below(r, t), M.clash(Equal.trans(Bool, False{}, U32.is_lt(s, 2147483648), True{},
    Equal.sym(Bool, U32.is_lt(s, 2147483648), False{}, no), top)))

def up7(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 2147483648) == b : Bool}, +no: M.No(U32.is_lt(s, 1073741824)), +le: T.Below(s, m),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_top([T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(M.rounded.go(1n, s, 64, b), t):
  match b:
    case True{}:
      under_rung(64, 7n, 1073741824, 2147483648, s, m, t, {==}, M.left(tops(T.Rung{64, 7n, 1073741824, 2147483648}, m, t), all_top([], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      past_up(s, t, top, e, M.rounded.go(0n, s, 128, U32.is_lt(s, 0)))

def up6(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 1073741824) == b : Bool}, +no: M.No(U32.is_lt(s, 536870912)), +le: T.Below(s, m),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_top([T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(M.rounded.go(2n, s, 32, b), t):
  match b:
    case True{}:
      under_rung(32, 6n, 536870912, 1073741824, s, m, t, {==}, M.left(tops(T.Rung{32, 6n, 536870912, 1073741824}, m, t), all_top([T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      up7(U32.is_lt(s, 2147483648), s, m, t, {==}, e, le, top, M.right(tops(T.Rung{32, 6n, 536870912, 1073741824}, m, t), all_top([T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def up5(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 536870912) == b : Bool}, +no: M.No(U32.is_lt(s, 268435456)), +le: T.Below(s, m),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_top([T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(M.rounded.go(3n, s, 16, b), t):
  match b:
    case True{}:
      under_rung(16, 5n, 268435456, 536870912, s, m, t, {==}, M.left(tops(T.Rung{16, 5n, 268435456, 536870912}, m, t), all_top([T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      up6(U32.is_lt(s, 1073741824), s, m, t, {==}, e, le, top, M.right(tops(T.Rung{16, 5n, 268435456, 536870912}, m, t), all_top([T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def up4(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 268435456) == b : Bool}, +no: M.No(U32.is_lt(s, 134217728)), +le: T.Below(s, m),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_top([T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(M.rounded.go(4n, s, 8, b), t):
  match b:
    case True{}:
      under_rung(8, 4n, 134217728, 268435456, s, m, t, {==}, M.left(tops(T.Rung{8, 4n, 134217728, 268435456}, m, t), all_top([T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      up5(U32.is_lt(s, 536870912), s, m, t, {==}, e, le, top, M.right(tops(T.Rung{8, 4n, 134217728, 268435456}, m, t), all_top([T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def up3(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 134217728) == b : Bool}, +no: M.No(U32.is_lt(s, 67108864)), +le: T.Below(s, m),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_top([T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(M.rounded.go(5n, s, 4, b), t):
  match b:
    case True{}:
      under_rung(4, 3n, 67108864, 134217728, s, m, t, {==}, M.left(tops(T.Rung{4, 3n, 67108864, 134217728}, m, t), all_top([T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      up4(U32.is_lt(s, 268435456), s, m, t, {==}, e, le, top, M.right(tops(T.Rung{4, 3n, 67108864, 134217728}, m, t), all_top([T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def up2(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 67108864) == b : Bool}, +no: M.No(U32.is_lt(s, 33554432)), +le: T.Below(s, m),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_top([T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(M.rounded.go(6n, s, 2, b), t):
  match b:
    case True{}:
      under_rung(2, 2n, 33554432, 67108864, s, m, t, {==}, M.left(tops(T.Rung{2, 2n, 33554432, 67108864}, m, t), all_top([T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      up3(U32.is_lt(s, 134217728), s, m, t, {==}, e, le, top, M.right(tops(T.Rung{2, 2n, 33554432, 67108864}, m, t), all_top([T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def up1(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 33554432) == b : Bool}, +no: M.No(U32.is_lt(s, 16777216)), +le: T.Below(s, m),
  +top: T.Under(s, 2147483648), +ok: M.Yes(all_top([T.Rung{1, 1n, 16777216, 33554432}, T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t))) -> T.Below(M.rounded.go(7n, s, 1, b), t):
  match b:
    case True{}:
      under_rung(1, 1n, 16777216, 33554432, s, m, t, {==}, M.left(tops(T.Rung{1, 1n, 16777216, 33554432}, m, t), all_top([T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok), le, not_tall(s, top), e, no)
    case False{}:
      up2(U32.is_lt(s, 67108864), s, m, t, {==}, e, le, top, M.right(tops(T.Rung{1, 1n, 16777216, 33554432}, m, t), all_top([T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

def up0(b: Bool, +s: U32, +m: U32, +t: U32, +e: {U32.is_lt(s, 16777216) == b : Bool}, +le: T.Below(s, m),
  +top: T.Under(s, 2147483648), +ok: M.Yes(keeps(m, t))) -> T.Below(M.rounded.if(s, b), t):
  match b:
    case True{}:
      T.below_trans(s, T.crest(m, 16777216), t, T.under_crest.if(U32.is_le(m, (16777216 - 1 : U32)), s, m, 16777216, le, e),
        M.left(U32.is_le(T.crest(m, 16777216), t), all_top([T.Rung{1, 1n, 16777216, 33554432}, T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))
    case False{}:
      up1(U32.is_lt(s, 33554432), s, m, t, {==}, e, le, top, M.right(U32.is_le(T.crest(m, 16777216), t), all_top([T.Rung{1, 1n, 16777216, 33554432}, T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}, T.Rung{64, 7n, 1073741824, 2147483648}], m, t), ok))

law rounded_upto:
  for +s: U32
  for +m: U32
  for +t: U32
  for +le: T.Below(s, m)
  for +top: T.Under(s, 2147483648)
  for +ok: M.Yes(keeps(m, t))
  T.Below(M.rounded(s), t)

def rounded_upto(s, m, t, le, top, ok):
  up0(U32.is_lt(s, 16777216), s, m, t, {==}, le, top, ok)
