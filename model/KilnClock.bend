import Base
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
    case True{}:
      hy
    case False{}:
      hx

def higher_le(+x: U32, +y: U32, -s: U32, hx: T.Below(x, s), hy: T.Below(y, s)) -> T.Below(higher(x, y), s):
  higher_le.if(U32.is_le(x, y), x, y, s, hx, hy)

# What rounding does on this power of two to values from t on is at least T_.
def foot_ok(r: T.Rung, +t: U32, +T_: U32) -> Bool:
  match r:
    case T.Rung{+half, k, +lo, +hi}:
      U32.is_le(hi, t) || (Bool.not(T.tall32(higher(lo, t))) && U32.is_le(T_, ((higher(lo, t) + (half - 1 : U32) : U32) .&. U32{T.high(32n, k)} : U32)))

def all_foot(rs: +List<T.Rung>, +t: U32, +T_: U32) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      foot_ok(r, t, T_) && all_foot(rest, t, T_)

def footed(+t: U32, +T_: U32) -> Bool:
  (U32.is_le(16777216, t) || U32.is_le(T_, t)) && all_foot(T.rungs(), t, T_)

def not_under(+s: U32, +t: U32, +hi: U32, +le: T.Below(t, s), +up: T.Under(s, hi), b: Bool, e: {U32.is_le(hi, t) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), T.apart(T.val(hi), T.val(s), T.lt_val(s, hi, up), A.le_trans(T.val(hi), T.val(t), T.val(s), T.le_val(hi, t, e), T.le_val(t, s, le))))

def foot_mask(+s: U32, +f: U32, +half: U32, +k: Nat, +even: Bool, +ts: M.No(T.tall32(s)), +tf: M.No(T.tall32(f)),
  +e2: {U32.not(((half + half : U32) - 1 : U32)) == U32{T.high(32n, k)} : U32},
  +th: M.No(T.tall32(half)), +tp: M.No(T.tall32((half - 1 : U32))), +le: T.Below((half - 1 : U32), half), +h: T.Below(f, s)) ->
    Le(T.val(((f + (half - 1 : U32) : U32) .&. U32{T.high(32n, k)} : U32)), T.val((((s + M.tie(half, even) : U32)) .&. U32.not(((half + half : U32) - 1 : U32)) : U32))):
  +t = {M.tie(half, even) : U32}
  %Equal.sym(U32, U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}, e2) :
    Le(T.val(((f + (half - 1 : U32) : U32) .&. U32{T.high(32n, k)} : U32)), T.val(((s + t : U32) .&. _ : U32)))
  +u = T.add_least(s, t, ts, T.tie_short(even, half, tp, th))
  +v = T.add_most(f, (half - 1 : U32), tf, tp)
  T.mask_mono_val(k, (f + (half - 1 : U32) : U32), (s + t : U32),
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.V{1n}}, T.Claim{T.V{2n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{5n}}],
      [T.val((f + (half - 1 : U32) : U32)), T.val((s + t : U32)), T.val(f), T.val((half - 1 : U32)), T.val(s), T.val(t)],
      (v, (u, (T.le_val(f, s, h), (T.le_val((half - 1 : U32), t, T.tie_big(even, half, le)), Unit{})))), {==}))

def foot_in(+half: U32, +k: Nat, +lo: U32, +hi: U32, +s: U32, +t: U32, +T_: U32, +ok: M.Yes(T.sturdy(T.Rung{half, k, lo, hi})),
  +cap: M.Yes(foot_ok(T.Rung{half, k, lo, hi}, t, T_)), +le: T.Below(t, s), +up: T.Under(s, hi), +no: M.No(U32.is_lt(s, lo))) -> T.Below(T_, M.nearest(s, half)):
  +c1 = {U32.is_eq(((half - 1 : U32) + half : U32), ((half + half : U32) - 1 : U32)) : Bool}
  +c2 = {U32.is_eq(U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}) : Bool}
  +c3 = {Bool.not(T.tall32(half)) : Bool}
  +c4 = {Bool.not(T.tall32((half - 1 : U32))) : Bool}
  +c5 = {U32.is_le((half - 1 : U32), half) : Bool}
  +c6 = {Bool.not(T.tall32(hi)) : Bool}
  +c7 = {U32.is_le(half, 32) : Bool}
  +r1 = {M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && c7)))), ok) : M.Yes(c2 && (c3 && (c4 && (c5 && (c6 && c7)))))}
  +r2 = {M.right(c2, c3 && (c4 && (c5 && (c6 && c7))), r1) : M.Yes(c3 && (c4 && (c5 && (c6 && c7))))}
  +r3 = {M.right(c3, c4 && (c5 && (c6 && c7)), r2) : M.Yes(c4 && (c5 && (c6 && c7)))}
  +r4 = {M.right(c4, c5 && (c6 && c7), r3) : M.Yes(c5 && (c6 && c7))}
  +r5 = {M.right(c5, c6 && c7, r4) : M.Yes(c6 && c7)}
  +th = T.not_no(T.tall32(half), M.left(c3, c4 && (c5 && (c6 && c7)), r2))
  +tp = T.not_no(T.tall32((half - 1 : U32)), M.left(c4, c5 && (c6 && c7), r3))
  +lh = {M.left(c5, c6 && c7, r4) : T.Below((half - 1 : U32), half)}
  +ti = T.not_no(T.tall32(hi), M.left(c6, c7, r5))
  +ts = T.small(s, hi, T.lt_le(s, hi, up), ti)
  +f = {higher(lo, t) : U32}
  +mk = {((f + (half - 1 : U32) : U32) .&. U32{T.high(32n, k)} : U32) : U32}
  +cp = {T.or_right(U32.is_le(hi, t), Bool.not(T.tall32(f)) && U32.is_le(T_, mk), cap, not_under(s, t, hi, le, up, U32.is_le(hi, t), {==})) : M.Yes(Bool.not(T.tall32(f)) && U32.is_le(T_, mk))}
  +tf = T.not_no(T.tall32(f), M.left(Bool.not(T.tall32(f)), U32.is_le(T_, mk), cp))
  +cT = {M.right(Bool.not(T.tall32(f)), U32.is_le(T_, mk), cp) : T.Below(T_, mk)}
  +even = {U32.is_zero((s .&. (half + half : U32) : U32)) : Bool}
  T.val_le(T_, M.nearest(s, half), A.le_trans(T.val(T_), T.val(mk), T.val(M.nearest(s, half)), T.le_val(T_, mk, cT),
    foot_mask(s, f, half, k, even, ts, tf, M.u32_sound(U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)},
      M.left(c2, c3 && (c4 && (c5 && (c6 && c7))), r1)), th, tp, lh, higher_le(lo, t, s, T.val_le(lo, s, T.nlt_val(s, lo, no)), le))))

def foot6(b: Bool, +s: U32, +t: U32, +T_: U32, +e: {U32.is_lt(s, 1073741824) == b : Bool}, +no: M.No(U32.is_lt(s, 536870912)), +le: T.Below(t, s), +top: T.Under(s, 1073741824),
  +ok: M.Yes(all_foot([T.Rung{32, 6n, 536870912, 1073741824}], t, T_))) -> T.Below(T_, M.rounded.go(2n, s, 32, b)):
  match b:
    case True{}:
      foot_in(32, 6n, 536870912, 1073741824, s, t, T_, {==}, M.left(foot_ok(T.Rung{32, 6n, 536870912, 1073741824}, t, T_), all_foot([], t, T_), ok), le, e, no)
    case False{}:
      Empty.absurd(T.Below(T_, M.rounded.go(1n, s, 64, U32.is_lt(s, 2147483648))), M.clash(Equal.trans(Bool, False{}, U32.is_lt(s, 1073741824), True{},
        Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, e), top)))

def foot5(b: Bool, +s: U32, +t: U32, +T_: U32, +e: {U32.is_lt(s, 536870912) == b : Bool}, +no: M.No(U32.is_lt(s, 268435456)), +le: T.Below(t, s), +top: T.Under(s, 1073741824),
  +ok: M.Yes(all_foot([T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_))) -> T.Below(T_, M.rounded.go(3n, s, 16, b)):
  match b:
    case True{}:
      foot_in(16, 5n, 268435456, 536870912, s, t, T_, {==}, M.left(foot_ok(T.Rung{16, 5n, 268435456, 536870912}, t, T_), all_foot([T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok), le, e, no)
    case False{}:
      foot6(U32.is_lt(s, 1073741824), s, t, T_, {==}, e, le, top, M.right(foot_ok(T.Rung{16, 5n, 268435456, 536870912}, t, T_), all_foot([T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok))

def foot4(b: Bool, +s: U32, +t: U32, +T_: U32, +e: {U32.is_lt(s, 268435456) == b : Bool}, +no: M.No(U32.is_lt(s, 134217728)), +le: T.Below(t, s), +top: T.Under(s, 1073741824),
  +ok: M.Yes(all_foot([T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_))) -> T.Below(T_, M.rounded.go(4n, s, 8, b)):
  match b:
    case True{}:
      foot_in(8, 4n, 134217728, 268435456, s, t, T_, {==}, M.left(foot_ok(T.Rung{8, 4n, 134217728, 268435456}, t, T_), all_foot([T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok), le, e, no)
    case False{}:
      foot5(U32.is_lt(s, 536870912), s, t, T_, {==}, e, le, top, M.right(foot_ok(T.Rung{8, 4n, 134217728, 268435456}, t, T_), all_foot([T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok))

def foot3(b: Bool, +s: U32, +t: U32, +T_: U32, +e: {U32.is_lt(s, 134217728) == b : Bool}, +no: M.No(U32.is_lt(s, 67108864)), +le: T.Below(t, s), +top: T.Under(s, 1073741824),
  +ok: M.Yes(all_foot([T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_))) -> T.Below(T_, M.rounded.go(5n, s, 4, b)):
  match b:
    case True{}:
      foot_in(4, 3n, 67108864, 134217728, s, t, T_, {==}, M.left(foot_ok(T.Rung{4, 3n, 67108864, 134217728}, t, T_), all_foot([T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok), le, e, no)
    case False{}:
      foot4(U32.is_lt(s, 268435456), s, t, T_, {==}, e, le, top, M.right(foot_ok(T.Rung{4, 3n, 67108864, 134217728}, t, T_), all_foot([T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok))

def foot2(b: Bool, +s: U32, +t: U32, +T_: U32, +e: {U32.is_lt(s, 67108864) == b : Bool}, +no: M.No(U32.is_lt(s, 33554432)), +le: T.Below(t, s), +top: T.Under(s, 1073741824),
  +ok: M.Yes(all_foot([T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_))) -> T.Below(T_, M.rounded.go(6n, s, 2, b)):
  match b:
    case True{}:
      foot_in(2, 2n, 33554432, 67108864, s, t, T_, {==}, M.left(foot_ok(T.Rung{2, 2n, 33554432, 67108864}, t, T_), all_foot([T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok), le, e, no)
    case False{}:
      foot3(U32.is_lt(s, 134217728), s, t, T_, {==}, e, le, top, M.right(foot_ok(T.Rung{2, 2n, 33554432, 67108864}, t, T_), all_foot([T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok))

def foot1(b: Bool, +s: U32, +t: U32, +T_: U32, +e: {U32.is_lt(s, 33554432) == b : Bool}, +no: M.No(U32.is_lt(s, 16777216)), +le: T.Below(t, s), +top: T.Under(s, 1073741824),
  +ok: M.Yes(all_foot([T.Rung{1, 1n, 16777216, 33554432}, T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_))) -> T.Below(T_, M.rounded.go(7n, s, 1, b)):
  match b:
    case True{}:
      foot_in(1, 1n, 16777216, 33554432, s, t, T_, {==}, M.left(foot_ok(T.Rung{1, 1n, 16777216, 33554432}, t, T_), all_foot([T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok), le, e, no)
    case False{}:
      foot2(U32.is_lt(s, 67108864), s, t, T_, {==}, e, le, top, M.right(foot_ok(T.Rung{1, 1n, 16777216, 33554432}, t, T_), all_foot([T.Rung{2, 2n, 33554432, 67108864}, T.Rung{4, 3n, 67108864, 134217728}, T.Rung{8, 4n, 134217728, 268435456}, T.Rung{16, 5n, 268435456, 536870912}, T.Rung{32, 6n, 536870912, 1073741824}], t, T_), ok))

def foot0(b: Bool, +s: U32, +t: U32, +T_: U32, +e: {U32.is_lt(s, 16777216) == b : Bool}, +le: T.Below(t, s), +top: T.Under(s, 1073741824), +ok: M.Yes(footed(t, T_))) ->
    T.Below(T_, M.rounded.if(s, b)):
  match b:
    case True{}:
      T.below_trans(T_, t, s, T.or_right(U32.is_le(16777216, t), U32.is_le(T_, t), M.left(U32.is_le(16777216, t) || U32.is_le(T_, t), all_foot(T.rungs(), t, T_), ok),
        not_under(s, t, 16777216, le, e, U32.is_le(16777216, t), {==})), le)
    case False{}:
      foot1(U32.is_lt(s, 33554432), s, t, T_, {==}, e, le, top, M.right(U32.is_le(16777216, t) || U32.is_le(T_, t), all_foot(T.rungs(), t, T_), ok))

# What is at least t and below 2^30 rounds to at least T_: a finite check.
def lifts(+s: U32, +t: U32, +T_: U32, +le: T.Below(t, s), +top: T.Under(s, 1073741824), +ok: M.Yes(footed(t, T_))) -> T.Below(T_, M.rounded(s)):
  foot0(U32.is_lt(s, 16777216), s, t, T_, {==}, le, top, ok)

# ---- The progress with cc steps to go ----

# The least progress: from 0, every tie rounded down.
def lo(cc: Nat) -> U32:
  match cc:
    case 0n:
      518975424
    case 1n:
      501079712
    case 2n:
      483184000
    case 3n:
      465288288
    case 4n:
      447392576
    case 5n:
      429496864
    case 6n:
      411601152
    case 7n:
      393705440
    case 8n:
      375809728
    case 9n:
      357914016
    case 10n:
      340018304
    case 11n:
      322122592
    case 12n:
      304226880
    case 13n:
      286331168
    case 14n:
      268435456
    case 15n:
      250539760
    case 16n:
      232644064
    case 17n:
      214748368
    case 18n:
      196852672
    case 19n:
      178956976
    case 20n:
      161061280
    case 21n:
      143165584
    case 22n:
      125269880
    case 23n:
      107374184
    case 24n:
      89478488
    case 25n:
      71582792
    case 26n:
      53687092
    case 27n:
      35791396
    case 28n:
      17895698
    case 29n:
      0
    case 30n+k:
      0

# The most progress: from one step, every tie rounded up.
def hi(cc: Nat) -> U32:
  match cc:
    case 0n:
      536870911
    case 1n:
      518975424
    case 2n:
      501079712
    case 3n:
      483184000
    case 4n:
      465288288
    case 5n:
      447392576
    case 6n:
      429496864
    case 7n:
      411601152
    case 8n:
      393705440
    case 9n:
      375809728
    case 10n:
      357914016
    case 11n:
      340018304
    case 12n:
      322122592
    case 13n:
      304226880
    case 14n:
      286331168
    case 15n:
      268435456
    case 16n:
      250539760
    case 17n:
      232644064
    case 18n:
      214748368
    case 19n:
      196852672
    case 20n:
      178956976
    case 21n:
      161061280
    case 22n:
      143165584
    case 23n:
      125269880
    case 24n:
      107374184
    case 25n:
      89478488
    case 26n:
      71582792
    case 27n:
      53687096
    case 28n:
      35791396
    case 29n:
      17895698
    case 30n+k:
      0

# The progress under Nominal timing, in ticks.
def nom(cc: Nat) -> U32:
  match cc:
    case 0n:
      29
    case 1n:
      28
    case 2n:
      27
    case 3n:
      26
    case 4n:
      25
    case 5n:
      24
    case 6n:
      23
    case 7n:
      22
    case 8n:
      21
    case 9n:
      20
    case 10n:
      19
    case 11n:
      18
    case 12n:
      17
    case 13n:
      16
    case 14n:
      15
    case 15n:
      14
    case 16n:
      13
    case 17n:
      12
    case 18n:
      11
    case 19n:
      10
    case 20n:
      9
    case 21n:
      8
    case 22n:
      7
    case 23n:
      6
    case 24n:
      5
    case 25n:
      4
    case 26n:
      3
    case 27n:
      2
    case 28n:
      1
    case 29n:
      0
    case 30n+k:
      0

def gain_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      17895698
    case M.Nominal{}:
      1

def full_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      M.one()
    case M.Nominal{}:
      30

def step_of(+t: M.Timing, +pr: U32) -> U32:
  M.rounded((pr + gain_of(t) : U32))

# cc full steps, or one less, are left before the step that ends the craft.
def Clk(t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  match t:
    case M.Float{}:
      M.Both(Le(cc, 29n), M.Both(T.Below(lo(cc), pr), T.Below(pr, hi(cc))))
    case M.Nominal{}:
      M.Both(Le(cc, 29n), {pr == nom(cc) : U32})

# ---- One step of the clock ----

# Where the rounding above ends: hi, but for the last step, which can end the craft early.
def top(cc: Nat) -> U32:
  match cc:
    case 0n:
      536871104
    case 1n+k:
      hi(1n+k)

# One step from cc + 1 to cc, all closed computations.
def Edge(+cc: Nat) -> Data:
  M.Both(M.Yes(footed((lo(1n+cc) + 17895698 : U32), lo(cc))), M.Both(M.Yes(T.capped((hi(1n+cc) + 17895698 : U32), top(cc))),
    M.Both(M.Yes(Bool.not(T.tall32(hi(1n+cc)))), M.Both(M.Yes(U32.is_lt((hi(1n+cc) + 17895698 : U32), 1073741824)), T.Below(lo(cc), M.one())))))

def edges(cc: Nat, +le: Le(1n+cc, 29n)) -> Edge(cc):
  match cc:
    case 0n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 1n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 2n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 3n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 4n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 5n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 6n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 7n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 8n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 9n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 10n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 11n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 12n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 13n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 14n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 15n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 16n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 17n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 18n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 19n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 20n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 21n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 22n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 23n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 24n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 25n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 26n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 27n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 28n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 29n+j:
      Empty.absurd(Edge(29n+j), M.clash(le))

def add_mono(+a: U32, +b: U32, +c: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +tc: M.No(T.tall32(c)), +h: T.Below(a, b)) -> T.Below((a + c : U32), (b + c : U32)):
  T.val_le((a + c : U32), (b + c : U32), A.le_trans(T.val((a + c : U32)), Nat.add(T.val(b), T.val(c)), T.val((b + c : U32)),
    A.le_trans(T.val((a + c : U32)), Nat.add(T.val(a), T.val(c)), Nat.add(T.val(b), T.val(c)), T.add_most(a, c, ta, tc),
      A.add_le_add_r(T.val(a), T.val(b), T.val(c), T.le_val(a, b, h))), T.add_least(b, c, tb, tc)))

def under_of(+a: U32, +b: U32, +c: U32, +h: T.Below(a, b), +u: T.Under(b, c)) -> T.Under(a, c):
  T.val_lt(a, c, A.le_trans(1n+T.val(a), 1n+T.val(b), T.val(c), T.le_val(a, b, h), T.lt_val(b, c, u)))

# The bounds after a step, before anything is cut off.
def Step(+cc: Nat, +pr: U32) -> Data:
  M.Both(T.Below(lo(cc), M.rounded((pr + 17895698 : U32))), T.Below(M.rounded((pr + 17895698 : U32)), top(cc)))

def gain_short() -> M.No(T.tall32(17895698)):
  {==}

# From between a and b one step leads between A_ and B_, given the closed checks.
def moves(+a: U32, +b: U32, +A_: U32, +B_: U32, +pr: U32, +l: T.Below(a, pr), +h: T.Below(pr, b), +e1: M.Yes(footed((a + 17895698 : U32), A_)),
  +e2: M.Yes(T.capped((b + 17895698 : U32), B_)), +e3: M.Yes(Bool.not(T.tall32(b))), +e4: M.Yes(U32.is_lt((b + 17895698 : U32), 1073741824))) ->
    M.Both(T.Below(A_, M.rounded((pr + 17895698 : U32))), T.Below(M.rounded((pr + 17895698 : U32)), B_)):
  +th = {T.not_no(T.tall32(b), e3) : M.No(T.tall32(b))}
  +tp = {T.small(pr, b, h, th) : M.No(T.tall32(pr))}
  +tl = {T.small(a, pr, l, tp) : M.No(T.tall32(a))}
  +up = {add_mono(pr, b, 17895698, tp, th, gain_short(), h) : T.Below((pr + 17895698 : U32), (b + 17895698 : U32))}
  +un = {under_of((pr + 17895698 : U32), (b + 17895698 : U32), 1073741824, up, e4) : T.Under((pr + 17895698 : U32), 1073741824)}
  +rr = {T.rounds((pr + 17895698 : U32), (b + 17895698 : U32), B_, up, un, e2) : T.Rounds((pr + 17895698 : U32), M.rounded((pr + 17895698 : U32)), B_)}
  (lifts((pr + 17895698 : U32), (a + 17895698 : U32), A_, add_mono(a, pr, 17895698, tl, tp, gain_short(), l), un, e1),
    T.val_le(M.rounded((pr + 17895698 : U32)), B_, T.second(Le(T.val((pr + 17895698 : U32)), Nat.add(T.val(M.rounded((pr + 17895698 : U32))), T.val(32))),
      Le(T.val(M.rounded((pr + 17895698 : U32))), T.val(B_)), rr)))

def goes(+cc: Nat, +pr: U32, +l: T.Below(lo(1n+cc), pr), +h: T.Below(pr, hi(1n+cc)), +ed: Edge(cc)) -> Step(cc, pr):
  (+e1, +w1) = ed
  (+e2, +w2) = w1
  (+e3, +w3) = w2
  (+e4, +e5) = w3
  moves(lo(1n+cc), hi(1n+cc), lo(cc), top(cc), pr, l, h, e1, e2, e3, e4)

# The last step always ends the craft, and what is left over is less than a step.
def Last(+pr: U32) -> Data:
  M.Both(T.Below(M.one(), M.rounded((pr + 17895698 : U32))), T.Below(M.rounded((pr + 17895698 : U32)), 554766610))

def last_step(+pr: U32, +l: T.Below(lo(0n), pr), +h: T.Below(pr, hi(0n))) -> Last(pr):
  moves(lo(0n), hi(0n), M.one(), 554766610, pr, l, h, {==}, {==}, {==}, {==})

# A step that doesn't end the craft, and one that does.
def On(+t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  M.Both(Clk(t, A.pred(cc), M.within(step_of(t, pr))), Le(1n, cc))

def Over(+t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  M.Both(Clk(t, 29n, M.within((step_of(t, pr) - full_of(t) : U32))), Le(cc, 1n))

def not_both(+a: U32, +b: U32, +x: T.Under(a, b), +y: T.Below(b, a)) -> Empty:
  T.apart(T.val(b), T.val(a), T.lt_val(a, b, x), T.le_val(b, a, y))

def within_ge(+x: U32, +l: U32, +h1: T.Below(l, x), +h2: T.Below(l, M.one())) -> T.Below(l, M.within(x)):
  T.pick_le(U32.is_lt(M.one(), x), l, M.one(), x, h2, h1)

def under_pred(+x: U32, +m: U32, +u: T.Under(x, m)) -> T.Below(x, (m - 1 : U32)):
  T.val_le(x, (m - 1 : U32), T.pred_le(T.val(x), T.val(m), T.val((m - 1 : U32)), T.val(1), T.lt_val(x, m, u), T.sub_one(m), T.one_least()))

def within_top(cc: Nat, +x: U32, +h: T.Below(x, top(cc)), +u: T.Under(x, M.one())) -> T.Below(M.within(x), hi(cc)):
  match cc:
    case 0n:
      T.below_trans(M.within(x), x, 536870911, T.within_le(x), under_pred(x, M.one(), u))
    case 1n+(+k):
      T.below_trans(M.within(x), x, hi(1n+k), T.within_le(x), h)

def on_at(+k: Nat, +pr: U32, +le: Le(1n+k, 29n), +ed: Edge(k), +st: Step(k, pr), +e: M.Yes(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> On(M.Float{}, 1n+k, pr):
  (+e1, +w1) = ed
  (+e2, +w2) = w1
  (+e3, +w3) = w2
  (+e4, +e5) = w3
  (+s1, +s2) = st
  ((A.le_trans(k, 1n+k, 29n, A.le_succ(k), le), (within_ge(step_of(M.Float{}, pr), lo(k), s1, e5), within_top(k, step_of(M.Float{}, pr), s2, e))), A.zero_le(k))

def float_on(cc: Nat, +pr: U32, +clk: Clk(M.Float{}, cc, pr), +e: M.Yes(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> On(M.Float{}, cc, pr):
  match cc:
    case 0n:
      (+le, +w) = clk
      (+l, +h) = w
      Empty.absurd(On(M.Float{}, 0n, pr), not_both(step_of(M.Float{}, pr), M.one(), e,
        T.first(T.Below(M.one(), M.rounded((pr + 17895698 : U32))), T.Below(M.rounded((pr + 17895698 : U32)), 554766610), last_step(pr, l, h))))
    case 1n+(+k):
      (+le, +w) = clk
      (+l, +h) = w
      on_at(k, pr, le, edges(k, le), goes(k, pr, l, h, edges(k, le)), e)

# What is left of x after taking off m is at most w, when x is at most w + m.
def rest_small(+x: U32, +m: U32, +w: U32, +T_: U32, +ge: T.Below(m, x), +le: T.Below(x, T_), +tm: M.No(T.tall32(m)), +tw: M.No(T.tall32(w)), +ok: T.Below(T_, (w + m : U32))) ->
    T.Below((x - m : U32), w):
  T.val_le((x - m : U32), w,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.V{1n}, T.V{2n}}}],
      [T.val((x - m : U32)), T.val(w), T.val(m), T.val(x), T.val(T_), T.val((w + m : U32))],
      (T.sub_val(x, m, T.le_val(m, x, ge)), (T.le_val(x, T_, le), (T.le_val(T_, (w + m : U32), ok), (T.add_most(w, m, tw, tm), Unit{})))), {==}))

def nought() -> {T.val(0) == 0n : Nat}:
  {==}

def least(+z: U32, +x: U32, e: {T.val(z) == 0n : Nat}) -> T.Below(z, x):
  T.val_le(z, x, (%Equal.sym(Nat, T.val(z), 0n, e) : Le(_, T.val(x))
    A.zero_le(T.val(x))))

def zero_below(+x: U32) -> T.Below(0, x):
  least(0, x, nought())

def fresh_clock(+x: U32, +T_: U32, +ge: T.Below(M.one(), x), +le: T.Below(x, T_), +ok: T.Below(T_, (17895698 + M.one() : U32))) ->
    Clk(M.Float{}, 29n, M.within((x - M.one() : U32))):
  ({==}, (zero_below(M.within((x - M.one() : U32))),
    T.below_trans(M.within((x - M.one() : U32)), (x - M.one() : U32), 17895698, T.within_le((x - M.one() : U32)), rest_small(x, M.one(), 17895698, T_, ge, le, {==}, {==}, ok))))

# With two steps or more to go one step doesn't end the craft.
def mid(k: Nat, +le: Le(2n+k, 29n)) -> T.Under(top(1n+k), M.one()):
  match k:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n:
      {==}
    case 20n:
      {==}
    case 21n:
      {==}
    case 22n:
      {==}
    case 23n:
      {==}
    case 24n:
      {==}
    case 25n:
      {==}
    case 26n:
      {==}
    case 27n:
      {==}
    case 28n+j:
      Empty.absurd(T.Under(top(29n+j), M.one()), M.clash(le))

def over0(+pr: U32, +st: Last(pr)) -> Over(M.Float{}, 0n, pr):
  (+s1, +s2) = st
  (fresh_clock(step_of(M.Float{}, pr), 554766610, s1, s2, {==}), {==})

def over1(+pr: U32, +st: Step(0n, pr), +e: M.No(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> Over(M.Float{}, 1n, pr):
  (+s1, +s2) = st
  (fresh_clock(step_of(M.Float{}, pr), 536871104, T.val_le(M.one(), step_of(M.Float{}, pr), T.nlt_val(step_of(M.Float{}, pr), M.one(), e)), s2, {==}), {==})

def over2(+k: Nat, +pr: U32, +le: Le(2n+k, 29n), +st: Step(1n+k, pr), +e: M.No(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> Over(M.Float{}, 2n+k, pr):
  (+s1, +s2) = st
  Empty.absurd(Over(M.Float{}, 2n+k, pr), not_both(step_of(M.Float{}, pr), M.one(), under_of(step_of(M.Float{}, pr), top(1n+k), M.one(), s2, mid(k, le)),
    T.val_le(M.one(), step_of(M.Float{}, pr), T.nlt_val(step_of(M.Float{}, pr), M.one(), e))))

def float_over(cc: Nat, +pr: U32, +clk: Clk(M.Float{}, cc, pr), +e: M.No(U32.is_lt(step_of(M.Float{}, pr), M.one()))) -> Over(M.Float{}, cc, pr):
  match cc:
    case 0n:
      (+le, +w) = clk
      (+l, +h) = w
      over0(pr, last_step(pr, l, h))
    case 1n:
      (+le, +w) = clk
      (+l, +h) = w
      over1(pr, goes(0n, pr, l, h, edges(0n, le)), e)
    case 2n+(+k):
      (+le, +w) = clk
      (+l, +h) = w
      over2(k, pr, le, goes(1n+k, pr, l, h, edges(1n+k, le)), e)

def nom_on(cc: Nat, +le: Le(cc, 29n), +e: M.Yes(U32.is_lt(step_of(M.Nominal{}, nom(cc)), 30))) -> On(M.Nominal{}, cc, nom(cc)):
  match cc:
    case 0n:
      Empty.absurd(On(M.Nominal{}, 0n, nom(0n)), M.clash(e))
    case 1n:
      (({==}, {==}), {==})
    case 2n:
      (({==}, {==}), {==})
    case 3n:
      (({==}, {==}), {==})
    case 4n:
      (({==}, {==}), {==})
    case 5n:
      (({==}, {==}), {==})
    case 6n:
      (({==}, {==}), {==})
    case 7n:
      (({==}, {==}), {==})
    case 8n:
      (({==}, {==}), {==})
    case 9n:
      (({==}, {==}), {==})
    case 10n:
      (({==}, {==}), {==})
    case 11n:
      (({==}, {==}), {==})
    case 12n:
      (({==}, {==}), {==})
    case 13n:
      (({==}, {==}), {==})
    case 14n:
      (({==}, {==}), {==})
    case 15n:
      (({==}, {==}), {==})
    case 16n:
      (({==}, {==}), {==})
    case 17n:
      (({==}, {==}), {==})
    case 18n:
      (({==}, {==}), {==})
    case 19n:
      (({==}, {==}), {==})
    case 20n:
      (({==}, {==}), {==})
    case 21n:
      (({==}, {==}), {==})
    case 22n:
      (({==}, {==}), {==})
    case 23n:
      (({==}, {==}), {==})
    case 24n:
      (({==}, {==}), {==})
    case 25n:
      (({==}, {==}), {==})
    case 26n:
      (({==}, {==}), {==})
    case 27n:
      (({==}, {==}), {==})
    case 28n:
      (({==}, {==}), {==})
    case 29n:
      (({==}, {==}), {==})
    case 30n+j:
      Empty.absurd(On(M.Nominal{}, 30n+j, nom(30n+j)), M.clash(le))

def nom_over(cc: Nat, +le: Le(cc, 29n), +e: M.No(U32.is_lt(step_of(M.Nominal{}, nom(cc)), 30))) -> Over(M.Nominal{}, cc, nom(cc)):
  match cc:
    case 0n:
      (({==}, {==}), {==})
    case 1n:
      Empty.absurd(Over(M.Nominal{}, 1n, nom(1n)), A.true_false(e))
    case 2n:
      Empty.absurd(Over(M.Nominal{}, 2n, nom(2n)), A.true_false(e))
    case 3n:
      Empty.absurd(Over(M.Nominal{}, 3n, nom(3n)), A.true_false(e))
    case 4n:
      Empty.absurd(Over(M.Nominal{}, 4n, nom(4n)), A.true_false(e))
    case 5n:
      Empty.absurd(Over(M.Nominal{}, 5n, nom(5n)), A.true_false(e))
    case 6n:
      Empty.absurd(Over(M.Nominal{}, 6n, nom(6n)), A.true_false(e))
    case 7n:
      Empty.absurd(Over(M.Nominal{}, 7n, nom(7n)), A.true_false(e))
    case 8n:
      Empty.absurd(Over(M.Nominal{}, 8n, nom(8n)), A.true_false(e))
    case 9n:
      Empty.absurd(Over(M.Nominal{}, 9n, nom(9n)), A.true_false(e))
    case 10n:
      Empty.absurd(Over(M.Nominal{}, 10n, nom(10n)), A.true_false(e))
    case 11n:
      Empty.absurd(Over(M.Nominal{}, 11n, nom(11n)), A.true_false(e))
    case 12n:
      Empty.absurd(Over(M.Nominal{}, 12n, nom(12n)), A.true_false(e))
    case 13n:
      Empty.absurd(Over(M.Nominal{}, 13n, nom(13n)), A.true_false(e))
    case 14n:
      Empty.absurd(Over(M.Nominal{}, 14n, nom(14n)), A.true_false(e))
    case 15n:
      Empty.absurd(Over(M.Nominal{}, 15n, nom(15n)), A.true_false(e))
    case 16n:
      Empty.absurd(Over(M.Nominal{}, 16n, nom(16n)), A.true_false(e))
    case 17n:
      Empty.absurd(Over(M.Nominal{}, 17n, nom(17n)), A.true_false(e))
    case 18n:
      Empty.absurd(Over(M.Nominal{}, 18n, nom(18n)), A.true_false(e))
    case 19n:
      Empty.absurd(Over(M.Nominal{}, 19n, nom(19n)), A.true_false(e))
    case 20n:
      Empty.absurd(Over(M.Nominal{}, 20n, nom(20n)), A.true_false(e))
    case 21n:
      Empty.absurd(Over(M.Nominal{}, 21n, nom(21n)), A.true_false(e))
    case 22n:
      Empty.absurd(Over(M.Nominal{}, 22n, nom(22n)), A.true_false(e))
    case 23n:
      Empty.absurd(Over(M.Nominal{}, 23n, nom(23n)), A.true_false(e))
    case 24n:
      Empty.absurd(Over(M.Nominal{}, 24n, nom(24n)), A.true_false(e))
    case 25n:
      Empty.absurd(Over(M.Nominal{}, 25n, nom(25n)), A.true_false(e))
    case 26n:
      Empty.absurd(Over(M.Nominal{}, 26n, nom(26n)), A.true_false(e))
    case 27n:
      Empty.absurd(Over(M.Nominal{}, 27n, nom(27n)), A.true_false(e))
    case 28n:
      Empty.absurd(Over(M.Nominal{}, 28n, nom(28n)), A.true_false(e))
    case 29n:
      Empty.absurd(Over(M.Nominal{}, 29n, nom(29n)), A.true_false(e))
    case 30n+j:
      Empty.absurd(Over(M.Nominal{}, 30n+j, nom(30n+j)), M.clash(le))

def yes_at(-a: U32, -b: U32, eq: {a == b : U32}, e: M.Yes(U32.is_lt(step_of(M.Nominal{}, a), 30))) -> M.Yes(U32.is_lt(step_of(M.Nominal{}, b), 30)):
  %eq : M.Yes(U32.is_lt(step_of(M.Nominal{}, _), 30))
  e

def no_at(-a: U32, -b: U32, eq: {a == b : U32}, e: M.No(U32.is_lt(step_of(M.Nominal{}, a), 30))) -> M.No(U32.is_lt(step_of(M.Nominal{}, b), 30)):
  %eq : M.No(U32.is_lt(step_of(M.Nominal{}, _), 30))
  e

# A step of work that doesn't end the craft takes one off cc.
def clk_on(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr), +e: M.Yes(U32.is_lt(step_of(t, pr), full_of(t)))) -> On(t, cc, pr):
  match t:
    case M.Float{}:
      float_on(cc, pr, clk, e)
    case M.Nominal{}:
      (+le, +eq) = clk
      %Equal.sym(U32, pr, nom(cc), eq) : On(M.Nominal{}, cc, _)
      nom_on(cc, le, yes_at(pr, nom(cc), eq, e))

# A craft ends when cc is 0 or 1, and the next one starts at 29.
def clk_over(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr), +e: M.No(U32.is_lt(step_of(t, pr), full_of(t)))) -> Over(t, cc, pr):
  match t:
    case M.Float{}:
      float_over(cc, pr, clk, e)
    case M.Nominal{}:
      (+le, +eq) = clk
      %Equal.sym(U32, pr, nom(cc), eq) : Over(M.Nominal{}, cc, _)
      nom_over(cc, le, no_at(pr, nom(cc), eq, e))

def clk_le(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr)) -> Le(cc, 29n):
  match t:
    case M.Float{}:
      T.first(Le(cc, 29n), M.Both(T.Below(lo(cc), pr), T.Below(pr, hi(cc))), clk)
    case M.Nominal{}:
      T.first(Le(cc, 29n), {pr == nom(cc) : U32}, clk)

def clk0(t: M.Timing) -> Clk(t, 29n, 0):
  match t:
    case M.Float{}:
      ({==}, ({==}, {==}))
    case M.Nominal{}:
      ({==}, {==})
