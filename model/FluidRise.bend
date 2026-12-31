import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# Rounding to 24 bits adds at most 32 (Timing.round_loses: it takes off at most 32).

def bit_and(a: Bool, b: Bool) -> T.Le(M.ones(Bool.and(a, b)), M.ones(a)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

def and_word(n: Nat, x: Word(n), m: Word(n)) -> T.Le(T.num(n, Word.and(n, x, m)), T.num(n, x)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      match x m:
        case WCon{+a, +s} WCon{+b, +t}:
          A.add_le_add(M.ones(Bool.and(a, b)), M.ones(a), Nat.mul(2n, T.num(p, Word.and(p, s, t))), Nat.mul(2n, T.num(p, s)), bit_and(a, b),
            A.mul_le_mul_l(2n, T.num(p, Word.and(p, s, t)), T.num(p, s), and_word(p, s, t)))

def and_val(x: U32, m: U32) -> T.Le(T.val((x .&. m : U32)), T.val(x)):
  match x m:
    case U32{w} U32{v}:
      and_word(32n, w, v)

def near_up(+half: U32, +k: Nat, +s: U32, +top: T.Under(s, 1073741824), +th: M.No(T.tall32(half)), +tp: M.No(T.tall32((half - 1 : U32))), +lh: T.Below((half - 1 : U32), half), +em: {U32.not(((half + half : U32) - 1 : U32)) == U32{T.high(32n, k)} : U32}, +le: T.Le(T.val(half), 32n)) -> T.Le(T.val(M.nearest(s, half)), Nat.add(T.val(s), 32n)):
  +ts = {T.small(s, 1073741824, T.lt_le(s, 1073741824, top), {==}) : M.No(T.tall32(s))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{32n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{32n}}], [T.val(M.nearest(s, half)), T.val(s), T.val(((s + half : U32) .&. U32{T.high(32n, k)} : U32)), T.val((s + half : U32)), T.val(half)], (T.near_hi(s, half, k, U32.is_zero((s .&. (half + half : U32) : U32)), s, ts, ts, em, th, tp, lh, T.val_le(s, s, A.le_refl(T.val(s)))), (and_val((s + half : U32), U32{T.high(32n, k)}), (T.add_most(s, half, ts, th), (le, Unit{})))), {==})

def past(+s: U32, +top: T.Under(s, 1073741824), no: M.No(U32.is_lt(s, 1073741824)), -r: U32) -> T.Le(T.val(r), Nat.add(T.val(s), 32n)):
  Empty.absurd(T.Le(T.val(r), Nat.add(T.val(s), 32n)), M.clash(Equal.trans(Bool, False{}, U32.is_lt(s, 1073741824), True{}, Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, no), top)))

def half_le(+h: U32, +e: T.Below(h, 32)) -> T.Le(T.val(h), 32n):
  A.le_trans(T.val(h), T.val(32), 32n, T.le_val(h, 32, e), T.least_32())

def up6(b: Bool, +s: U32, +e: {U32.is_lt(s, 1073741824) == b : Bool}, +top: T.Under(s, 1073741824)) -> T.Le(T.val(M.rounded.go(2n, s, 32, b)), Nat.add(T.val(s), 32n)):
  match b:
    case True{}:
      near_up(32, 6n, s, top, {==}, {==}, {==}, M.u32_sound(U32.not(((32 + 32 : U32) - 1 : U32)), U32{T.high(32n, 6n)}, {==}), half_le(32, {==}))
    case False{}:
      past(s, top, e, M.rounded.go(1n, s, 64, U32.is_lt(s, 2147483648)))

def up5(b: Bool, +s: U32, +e: {U32.is_lt(s, 536870912) == b : Bool}, +top: T.Under(s, 1073741824)) -> T.Le(T.val(M.rounded.go(3n, s, 16, b)), Nat.add(T.val(s), 32n)):
  match b:
    case True{}:
      near_up(16, 5n, s, top, {==}, {==}, {==}, M.u32_sound(U32.not(((16 + 16 : U32) - 1 : U32)), U32{T.high(32n, 5n)}, {==}), half_le(16, {==}))
    case False{}:
      up6(U32.is_lt(s, 1073741824), s, {==}, top)

def up4(b: Bool, +s: U32, +e: {U32.is_lt(s, 268435456) == b : Bool}, +top: T.Under(s, 1073741824)) -> T.Le(T.val(M.rounded.go(4n, s, 8, b)), Nat.add(T.val(s), 32n)):
  match b:
    case True{}:
      near_up(8, 4n, s, top, {==}, {==}, {==}, M.u32_sound(U32.not(((8 + 8 : U32) - 1 : U32)), U32{T.high(32n, 4n)}, {==}), half_le(8, {==}))
    case False{}:
      up5(U32.is_lt(s, 536870912), s, {==}, top)

def up3(b: Bool, +s: U32, +e: {U32.is_lt(s, 134217728) == b : Bool}, +top: T.Under(s, 1073741824)) -> T.Le(T.val(M.rounded.go(5n, s, 4, b)), Nat.add(T.val(s), 32n)):
  match b:
    case True{}:
      near_up(4, 3n, s, top, {==}, {==}, {==}, M.u32_sound(U32.not(((4 + 4 : U32) - 1 : U32)), U32{T.high(32n, 3n)}, {==}), half_le(4, {==}))
    case False{}:
      up4(U32.is_lt(s, 268435456), s, {==}, top)

def up2(b: Bool, +s: U32, +e: {U32.is_lt(s, 67108864) == b : Bool}, +top: T.Under(s, 1073741824)) -> T.Le(T.val(M.rounded.go(6n, s, 2, b)), Nat.add(T.val(s), 32n)):
  match b:
    case True{}:
      near_up(2, 2n, s, top, {==}, {==}, {==}, M.u32_sound(U32.not(((2 + 2 : U32) - 1 : U32)), U32{T.high(32n, 2n)}, {==}), half_le(2, {==}))
    case False{}:
      up3(U32.is_lt(s, 134217728), s, {==}, top)

def up1(b: Bool, +s: U32, +e: {U32.is_lt(s, 33554432) == b : Bool}, +top: T.Under(s, 1073741824)) -> T.Le(T.val(M.rounded.go(7n, s, 1, b)), Nat.add(T.val(s), 32n)):
  match b:
    case True{}:
      near_up(1, 1n, s, top, {==}, {==}, {==}, M.u32_sound(U32.not(((1 + 1 : U32) - 1 : U32)), U32{T.high(32n, 1n)}, {==}), half_le(1, {==}))
    case False{}:
      up2(U32.is_lt(s, 67108864), s, {==}, top)

def up0(b: Bool, +s: U32, +top: T.Under(s, 1073741824)) -> T.Le(T.val(M.rounded.if(s, b)), Nat.add(T.val(s), 32n)):
  match b:
    case True{}:
      A.le_add_r(T.val(s), 32n)
    case False{}:
      up1(U32.is_lt(s, 33554432), s, {==}, top)

def round_adds(+s: U32, +top: T.Under(s, 1073741824)) -> T.Le(T.val(M.rounded(s)), Nat.add(T.val(s), 32n)):
  up0(U32.is_lt(s, 16777216), s, top)
