import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# Rounding to 24 bits keeps the order: of two sums below 2^31 the larger never rounds lower (rounded_mono). With this
# one law the craft clock of every maker follows from its first progress. Timing.capped and KilnClock.footed say the
# same against fixed numbers.

# ---- One power of two ----

# The facts about steps of 2 half, all closed computations. hi: where the next power starts.
def Step(+half: U32, +k: Nat) -> Data:
  M.Both({U32.not(((half + half : U32) - 1 : U32)) == U32{T.high(32n, k)} : U32}, M.Both(M.No(T.tall32(half)), M.Both(M.No(T.tall32((half - 1 : U32))), T.Below((half - 1 : U32), half))))

# x + (half - 1) or x + half, cut to a multiple of 2 half.
def cut(+k: Nat, +x: U32, +h: U32) -> U32:
  ((x + h : U32) .&. U32{T.high(32n, k)} : U32)

def near_top(+s: U32, +half: U32, +k: Nat, +ts: M.No(T.tall32(s)), +h: Step(half, k)) -> T.Le(T.val(M.nearest(s, half)), T.val(cut(k, s, half))):
  (+e, +r) = h
  (+th, +r2) = r
  (+tp, +le) = r2
  T.near_hi(s, half, k, U32.is_zero((s .&. (half + half : U32) : U32)), s, ts, ts, e, th, tp, le, T.val_le(s, s, A.le_refl(T.val(s))))

def cut_mono(+k: Nat, +a: U32, +b: U32, +g: U32, +h: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +tg: M.No(T.tall32(g)), +th: M.No(T.tall32(h)),
  +le: T.Le(Nat.add(T.val(a), T.val(g)), Nat.add(T.val(b), T.val(h)))) -> T.Le(T.val(cut(k, a, g)), T.val(cut(k, b, h))):
  T.mask_mono_val(k, (a + g : U32), (b + h : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.V{1n}}],
    [T.val((a + g : U32)), T.val((b + h : U32)), Nat.add(T.val(a), T.val(g)), Nat.add(T.val(b), T.val(h))], (T.add_most(a, g, ta, tg), (le, (T.add_least(b, h, tb, th), Unit{}))), {==}))

# From below: s and more round to at least the cut of s + half - 1.
def near_low(+s: U32, +half: U32, +k: Nat, +ts: M.No(T.tall32(s)), +h: Step(half, k)) -> T.Le(T.val(cut(k, s, (half - 1 : U32))), T.val(M.nearest(s, half))):
  (+e, +r) = h
  (+th, +r2) = r
  (+tp, +le) = r2
  +even = {U32.is_zero((s .&. (half + half : U32) : U32)) : Bool}
  %Equal.sym(U32, U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}, e) :
    T.Le(T.val(cut(k, s, (half - 1 : U32))), T.val(((s + M.tie(half, even) : U32) .&. _ : U32)))
  cut_mono(k, s, s, (half - 1 : U32), M.tie(half, even), ts, ts, tp, T.tie_short(even, half, tp, th),
    A.add_le_add_l(T.val(s), T.val((half - 1 : U32)), T.val(M.tie(half, even)), T.le_val((half - 1 : U32), M.tie(half, even), T.tie_big(even, half, le))))

# Two different numbers on the same steps: a + half is at most b + (half - 1).
def near_lt(+a: U32, +b: U32, +half: U32, +k: Nat, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +h: Step(half, k), +lt: T.Under(a, b)) ->
    T.Le(T.val(M.nearest(a, half)), T.val(M.nearest(b, half))):
  (+e, +r) = h
  (+th, +r2) = r
  (+tp, +le) = r2
  +one = {T.one_least() : T.Le(T.val(1), 1n)}
  +s1 = {A.le_trans(T.val(half), Nat.add(T.val((half - 1 : U32)), T.val(1)), Nat.add(T.val((half - 1 : U32)), 1n), T.sub_one(half), A.add_le_add_l(T.val((half - 1 : U32)), T.val(1), 1n, one)) : T.Le(T.val(half), Nat.add(T.val((half - 1 : U32)), 1n))}
  +m = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.K{1n}}}],
    [T.val(a), T.val(b), T.val(half), T.val((half - 1 : U32))], (T.lt_val(a, b, lt), (s1, Unit{})), {==}) : T.Le(Nat.add(T.val(a), T.val(half)), Nat.add(T.val(b), T.val((half - 1 : U32))))}
  A.le_trans(T.val(M.nearest(a, half)), T.val(cut(k, a, half)), T.val(M.nearest(b, half)), near_top(a, half, k, ta, h),
    A.le_trans(T.val(cut(k, a, half)), T.val(cut(k, b, (half - 1 : U32))), T.val(M.nearest(b, half)), cut_mono(k, a, b, half, (half - 1 : U32), ta, tb, th, tp, m), near_low(b, half, k, tb, h)))

# Below hi it stays at or below hi, if hi - 1 does; from lo on at or above lo, if lo does.
def near_under(+a: U32, +half: U32, +k: Nat, +hi: U32, +ta: M.No(T.tall32(a)), +t1: M.No(T.tall32((hi - 1 : U32))), +h: Step(half, k), +up: T.Under(a, hi), +top: T.Below(cut(k, (hi - 1 : U32), half), hi)) -> T.Below(M.nearest(a, half), hi):
  (+e, +r) = h
  (+th, +r2) = r
  T.val_le(M.nearest(a, half), hi, A.le_trans(T.val(M.nearest(a, half)), T.val(cut(k, a, half)), T.val(hi), near_top(a, half, k, ta, h),
    A.le_trans(T.val(cut(k, a, half)), T.val(cut(k, (hi - 1 : U32), half)), T.val(hi), cut_mono(k, a, (hi - 1 : U32), half, half, ta, t1, th, th,
      A.add_le_add_r(T.val(a), T.val((hi - 1 : U32)), T.val(half), T.le_val(a, (hi - 1 : U32), T.lt_down(a, hi, up)))), T.le_val(cut(k, (hi - 1 : U32), half), hi, top))))

def near_over(+b: U32, +half: U32, +k: Nat, +lo: U32, +tb: M.No(T.tall32(b)), +tl: M.No(T.tall32(lo)), +h: Step(half, k), +dn: T.Below(lo, b), +low: T.Below(lo, cut(k, lo, (half - 1 : U32)))) -> T.Below(lo, M.nearest(b, half)):
  (+e, +r) = h
  (+th, +r2) = r
  (+tp, +le) = r2
  T.val_le(lo, M.nearest(b, half), A.le_trans(T.val(lo), T.val(cut(k, lo, (half - 1 : U32))), T.val(M.nearest(b, half)), T.le_val(lo, cut(k, lo, (half - 1 : U32)), low),
    A.le_trans(T.val(cut(k, lo, (half - 1 : U32))), T.val(cut(k, b, (half - 1 : U32))), T.val(M.nearest(b, half)), cut_mono(k, lo, b, (half - 1 : U32), (half - 1 : U32), tl, tb, tp, tp,
      A.add_le_add_r(T.val(lo), T.val(b), T.val((half - 1 : U32)), T.le_val(lo, b, dn))), near_low(b, half, k, tb, h))))

# ---- Equal or less ----

def not_less(+a: U32, +b: U32, no: M.No(U32.is_lt(a, b))) -> T.Below(b, a):
  T.val_le(b, a, T.nlt_val(a, b, no))

def crossed(-P: Data, +a: U32, +b: U32, +hi: U32, +le: T.Below(a, b), +up: T.Under(b, hi), +no: M.No(U32.is_lt(a, hi))) -> P:
  Empty.absurd(P, T.apart(T.val(hi), T.val(b), T.lt_val(b, hi, up), A.le_trans(T.val(hi), T.val(a), T.val(b), T.nlt_val(a, hi, no), T.le_val(a, b, le))))

# ---- All powers of two ----

def step8() -> Step(128, 8n):
  ({==}, ({==}, ({==}, {==})))

def step7() -> Step(64, 7n):
  ({==}, ({==}, ({==}, {==})))

# 1073741824 and more stays there.
def over7(c: Bool, +b: U32, +tb: M.No(T.tall32(b)), +dn: T.Below(1073741824, b), +e: {U32.is_lt(b, 2147483648) == c : Bool}) -> T.Below(1073741824, M.rounded.go(1n, b, 64, c)):
  match c:
    case True{}:
      near_over(b, 64, 7n, 1073741824, tb, {==}, step7(), dn, {==})
    case False{}:
      near_over(b, 128, 8n, 1073741824, tb, {==}, step8(), dn, {==})

def step6() -> Step(32, 6n):
  ({==}, ({==}, ({==}, {==})))

# 536870912 and more stays there.
def over6(c: Bool, +b: U32, +tb: M.No(T.tall32(b)), +dn: T.Below(536870912, b), +e: {U32.is_lt(b, 1073741824) == c : Bool}) -> T.Below(536870912, M.rounded.go(2n, b, 32, c)):
  match c:
    case True{}:
      near_over(b, 32, 6n, 536870912, tb, {==}, step6(), dn, {==})
    case False{}:
      T.below_trans(536870912, 1073741824, M.rounded.go(1n, b, 64, U32.is_lt(b, 2147483648)), {==}, over7(U32.is_lt(b, 2147483648), b, tb, not_less(b, 1073741824, e), {==}))

def step5() -> Step(16, 5n):
  ({==}, ({==}, ({==}, {==})))

# 268435456 and more stays there.
def over5(c: Bool, +b: U32, +tb: M.No(T.tall32(b)), +dn: T.Below(268435456, b), +e: {U32.is_lt(b, 536870912) == c : Bool}) -> T.Below(268435456, M.rounded.go(3n, b, 16, c)):
  match c:
    case True{}:
      near_over(b, 16, 5n, 268435456, tb, {==}, step5(), dn, {==})
    case False{}:
      T.below_trans(268435456, 536870912, M.rounded.go(2n, b, 32, U32.is_lt(b, 1073741824)), {==}, over6(U32.is_lt(b, 1073741824), b, tb, not_less(b, 536870912, e), {==}))

def step4() -> Step(8, 4n):
  ({==}, ({==}, ({==}, {==})))

# 134217728 and more stays there.
def over4(c: Bool, +b: U32, +tb: M.No(T.tall32(b)), +dn: T.Below(134217728, b), +e: {U32.is_lt(b, 268435456) == c : Bool}) -> T.Below(134217728, M.rounded.go(4n, b, 8, c)):
  match c:
    case True{}:
      near_over(b, 8, 4n, 134217728, tb, {==}, step4(), dn, {==})
    case False{}:
      T.below_trans(134217728, 268435456, M.rounded.go(3n, b, 16, U32.is_lt(b, 536870912)), {==}, over5(U32.is_lt(b, 536870912), b, tb, not_less(b, 268435456, e), {==}))

def step3() -> Step(4, 3n):
  ({==}, ({==}, ({==}, {==})))

# 67108864 and more stays there.
def over3(c: Bool, +b: U32, +tb: M.No(T.tall32(b)), +dn: T.Below(67108864, b), +e: {U32.is_lt(b, 134217728) == c : Bool}) -> T.Below(67108864, M.rounded.go(5n, b, 4, c)):
  match c:
    case True{}:
      near_over(b, 4, 3n, 67108864, tb, {==}, step3(), dn, {==})
    case False{}:
      T.below_trans(67108864, 134217728, M.rounded.go(4n, b, 8, U32.is_lt(b, 268435456)), {==}, over4(U32.is_lt(b, 268435456), b, tb, not_less(b, 134217728, e), {==}))

def step2() -> Step(2, 2n):
  ({==}, ({==}, ({==}, {==})))

# 33554432 and more stays there.
def over2(c: Bool, +b: U32, +tb: M.No(T.tall32(b)), +dn: T.Below(33554432, b), +e: {U32.is_lt(b, 67108864) == c : Bool}) -> T.Below(33554432, M.rounded.go(6n, b, 2, c)):
  match c:
    case True{}:
      near_over(b, 2, 2n, 33554432, tb, {==}, step2(), dn, {==})
    case False{}:
      T.below_trans(33554432, 67108864, M.rounded.go(5n, b, 4, U32.is_lt(b, 134217728)), {==}, over3(U32.is_lt(b, 134217728), b, tb, not_less(b, 67108864, e), {==}))

def step1() -> Step(1, 1n):
  ({==}, ({==}, ({==}, {==})))

# 16777216 and more stays there.
def over1(c: Bool, +b: U32, +tb: M.No(T.tall32(b)), +dn: T.Below(16777216, b), +e: {U32.is_lt(b, 33554432) == c : Bool}) -> T.Below(16777216, M.rounded.go(7n, b, 1, c)):
  match c:
    case True{}:
      near_over(b, 1, 1n, 16777216, tb, {==}, step1(), dn, {==})
    case False{}:
      T.below_trans(16777216, 33554432, M.rounded.go(6n, b, 2, U32.is_lt(b, 67108864)), {==}, over2(U32.is_lt(b, 67108864), b, tb, not_less(b, 33554432, e), {==}))

def both7(c: Bool, d: Bool, +a: U32, +b: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +lt: T.Under(a, b), +e: {U32.is_lt(a, 2147483648) == c : Bool}, +f: {U32.is_lt(b, 2147483648) == d : Bool}) -> T.Below(M.rounded.go(1n, a, 64, c), M.rounded.go(1n, b, 64, d)):
  match c d:
    case True{} True{}:
      T.val_le(M.nearest(a, 64), M.nearest(b, 64), near_lt(a, b, 64, 7n, ta, tb, step7(), lt))
    case False{} True{}:
      crossed(T.Below(M.rounded.go(1n, a, 64, False{}), M.rounded.go(1n, b, 64, True{})), a, b, 2147483648, T.lt_le(a, b, lt), f, e)
    case True{} False{}:
      Empty.absurd(T.Below(M.nearest(a, 64), M.nearest(b, 128)), A.true_false(T.small(2147483648, b, not_less(b, 2147483648, f), tb)))
    case False{} False{}:
      T.val_le(M.nearest(a, 128), M.nearest(b, 128), near_lt(a, b, 128, 8n, ta, tb, step8(), lt))

def both6(c: Bool, d: Bool, +a: U32, +b: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +lt: T.Under(a, b), +e: {U32.is_lt(a, 1073741824) == c : Bool}, +f: {U32.is_lt(b, 1073741824) == d : Bool}) -> T.Below(M.rounded.go(2n, a, 32, c), M.rounded.go(2n, b, 32, d)):
  match c d:
    case True{} True{}:
      T.val_le(M.nearest(a, 32), M.nearest(b, 32), near_lt(a, b, 32, 6n, ta, tb, step6(), lt))
    case False{} True{}:
      crossed(T.Below(M.rounded.go(2n, a, 32, False{}), M.rounded.go(2n, b, 32, True{})), a, b, 1073741824, T.lt_le(a, b, lt), f, e)
    case True{} False{}:
      T.below_trans(M.nearest(a, 32), 1073741824, M.rounded.go(1n, b, 64, U32.is_lt(b, 2147483648)), near_under(a, 32, 6n, 1073741824, ta, {==}, step6(), e, {==}), over7(U32.is_lt(b, 2147483648), b, tb, not_less(b, 1073741824, f), {==}))
    case False{} False{}:
      both7(U32.is_lt(a, 2147483648), U32.is_lt(b, 2147483648), a, b, ta, tb, lt, {==}, {==})

def both5(c: Bool, d: Bool, +a: U32, +b: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +lt: T.Under(a, b), +e: {U32.is_lt(a, 536870912) == c : Bool}, +f: {U32.is_lt(b, 536870912) == d : Bool}) -> T.Below(M.rounded.go(3n, a, 16, c), M.rounded.go(3n, b, 16, d)):
  match c d:
    case True{} True{}:
      T.val_le(M.nearest(a, 16), M.nearest(b, 16), near_lt(a, b, 16, 5n, ta, tb, step5(), lt))
    case False{} True{}:
      crossed(T.Below(M.rounded.go(3n, a, 16, False{}), M.rounded.go(3n, b, 16, True{})), a, b, 536870912, T.lt_le(a, b, lt), f, e)
    case True{} False{}:
      T.below_trans(M.nearest(a, 16), 536870912, M.rounded.go(2n, b, 32, U32.is_lt(b, 1073741824)), near_under(a, 16, 5n, 536870912, ta, {==}, step5(), e, {==}), over6(U32.is_lt(b, 1073741824), b, tb, not_less(b, 536870912, f), {==}))
    case False{} False{}:
      both6(U32.is_lt(a, 1073741824), U32.is_lt(b, 1073741824), a, b, ta, tb, lt, {==}, {==})

def both4(c: Bool, d: Bool, +a: U32, +b: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +lt: T.Under(a, b), +e: {U32.is_lt(a, 268435456) == c : Bool}, +f: {U32.is_lt(b, 268435456) == d : Bool}) -> T.Below(M.rounded.go(4n, a, 8, c), M.rounded.go(4n, b, 8, d)):
  match c d:
    case True{} True{}:
      T.val_le(M.nearest(a, 8), M.nearest(b, 8), near_lt(a, b, 8, 4n, ta, tb, step4(), lt))
    case False{} True{}:
      crossed(T.Below(M.rounded.go(4n, a, 8, False{}), M.rounded.go(4n, b, 8, True{})), a, b, 268435456, T.lt_le(a, b, lt), f, e)
    case True{} False{}:
      T.below_trans(M.nearest(a, 8), 268435456, M.rounded.go(3n, b, 16, U32.is_lt(b, 536870912)), near_under(a, 8, 4n, 268435456, ta, {==}, step4(), e, {==}), over5(U32.is_lt(b, 536870912), b, tb, not_less(b, 268435456, f), {==}))
    case False{} False{}:
      both5(U32.is_lt(a, 536870912), U32.is_lt(b, 536870912), a, b, ta, tb, lt, {==}, {==})

def both3(c: Bool, d: Bool, +a: U32, +b: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +lt: T.Under(a, b), +e: {U32.is_lt(a, 134217728) == c : Bool}, +f: {U32.is_lt(b, 134217728) == d : Bool}) -> T.Below(M.rounded.go(5n, a, 4, c), M.rounded.go(5n, b, 4, d)):
  match c d:
    case True{} True{}:
      T.val_le(M.nearest(a, 4), M.nearest(b, 4), near_lt(a, b, 4, 3n, ta, tb, step3(), lt))
    case False{} True{}:
      crossed(T.Below(M.rounded.go(5n, a, 4, False{}), M.rounded.go(5n, b, 4, True{})), a, b, 134217728, T.lt_le(a, b, lt), f, e)
    case True{} False{}:
      T.below_trans(M.nearest(a, 4), 134217728, M.rounded.go(4n, b, 8, U32.is_lt(b, 268435456)), near_under(a, 4, 3n, 134217728, ta, {==}, step3(), e, {==}), over4(U32.is_lt(b, 268435456), b, tb, not_less(b, 134217728, f), {==}))
    case False{} False{}:
      both4(U32.is_lt(a, 268435456), U32.is_lt(b, 268435456), a, b, ta, tb, lt, {==}, {==})

def both2(c: Bool, d: Bool, +a: U32, +b: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +lt: T.Under(a, b), +e: {U32.is_lt(a, 67108864) == c : Bool}, +f: {U32.is_lt(b, 67108864) == d : Bool}) -> T.Below(M.rounded.go(6n, a, 2, c), M.rounded.go(6n, b, 2, d)):
  match c d:
    case True{} True{}:
      T.val_le(M.nearest(a, 2), M.nearest(b, 2), near_lt(a, b, 2, 2n, ta, tb, step2(), lt))
    case False{} True{}:
      crossed(T.Below(M.rounded.go(6n, a, 2, False{}), M.rounded.go(6n, b, 2, True{})), a, b, 67108864, T.lt_le(a, b, lt), f, e)
    case True{} False{}:
      T.below_trans(M.nearest(a, 2), 67108864, M.rounded.go(5n, b, 4, U32.is_lt(b, 134217728)), near_under(a, 2, 2n, 67108864, ta, {==}, step2(), e, {==}), over3(U32.is_lt(b, 134217728), b, tb, not_less(b, 67108864, f), {==}))
    case False{} False{}:
      both3(U32.is_lt(a, 134217728), U32.is_lt(b, 134217728), a, b, ta, tb, lt, {==}, {==})

def both1(c: Bool, d: Bool, +a: U32, +b: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +lt: T.Under(a, b), +e: {U32.is_lt(a, 33554432) == c : Bool}, +f: {U32.is_lt(b, 33554432) == d : Bool}) -> T.Below(M.rounded.go(7n, a, 1, c), M.rounded.go(7n, b, 1, d)):
  match c d:
    case True{} True{}:
      T.val_le(M.nearest(a, 1), M.nearest(b, 1), near_lt(a, b, 1, 1n, ta, tb, step1(), lt))
    case False{} True{}:
      crossed(T.Below(M.rounded.go(7n, a, 1, False{}), M.rounded.go(7n, b, 1, True{})), a, b, 33554432, T.lt_le(a, b, lt), f, e)
    case True{} False{}:
      T.below_trans(M.nearest(a, 1), 33554432, M.rounded.go(6n, b, 2, U32.is_lt(b, 67108864)), near_under(a, 1, 1n, 33554432, ta, {==}, step1(), e, {==}), over2(U32.is_lt(b, 67108864), b, tb, not_less(b, 33554432, f), {==}))
    case False{} False{}:
      both2(U32.is_lt(a, 67108864), U32.is_lt(b, 67108864), a, b, ta, tb, lt, {==}, {==})

def flat(c: Bool, d: Bool, +a: U32, +b: U32, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +lt: T.Under(a, b), +e: {U32.is_lt(a, 16777216) == c : Bool}, +f: {U32.is_lt(b, 16777216) == d : Bool}) -> T.Below(M.rounded.if(a, c), M.rounded.if(b, d)):
  match c d:
    case True{} True{}:
      T.lt_le(a, b, lt)
    case True{} False{}:
      T.below_trans(a, 16777216, M.rounded.go(7n, b, 1, U32.is_lt(b, 33554432)), T.lt_le(a, 16777216, e), over1(U32.is_lt(b, 33554432), b, tb, not_less(b, 16777216, f), {==}))
    case False{} True{}:
      crossed(T.Below(M.rounded.if(a, False{}), b), a, b, 16777216, T.lt_le(a, b, lt), f, e)
    case False{} False{}:
      both1(U32.is_lt(a, 33554432), U32.is_lt(b, 33554432), a, b, ta, tb, lt, {==}, {==})

def mono_if(c: Cmp, +a: U32, +b: U32, +tb: M.No(T.tall32(b)), +le: T.Below(a, b), +e: {U32.cmp(a, b) == c : Cmp}) -> T.Below(M.rounded(a), M.rounded(b)):
  match c:
    case LT{}:
      flat(U32.is_lt(a, 16777216), U32.is_lt(b, 16777216), a, b, T.small(a, b, le, tb), tb, (%Equal.sym(Cmp, U32.cmp(a, b), LT{}, e) : M.Yes(Cmp.is_lt(_))
        {==}), {==}, {==})
    case EQ{}:
      %M.u32_sound(a, b, (%Equal.sym(Cmp, U32.cmp(a, b), EQ{}, e) : M.Yes(Cmp.is_eq(_))
        {==})) : T.Below(M.rounded(a), M.rounded(_))
      T.val_le(M.rounded(a), M.rounded(a), A.le_refl(T.val(M.rounded(a))))
    case GT{}:
      Empty.absurd(T.Below(M.rounded(a), M.rounded(b)), M.clash((%e : M.Yes(Cmp.is_le(_))
        le)))

# Of two numbers below 2^31 the larger doesn't round lower.
law rounded_mono:
  for +a: U32
  for +b: U32
  for +tb: M.No(T.tall32(b))
  for +le: T.Below(a, b)
  T.Below(M.rounded(a), M.rounded(b))

def rounded_mono(a, b, tb, le):
  mono_if(U32.cmp(a, b), a, b, tb, le, {==})
