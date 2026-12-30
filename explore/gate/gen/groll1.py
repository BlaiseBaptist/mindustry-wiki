from stock import L
NEAR='''# What near_gain asks of half: 32 at most, and it adds like a number.
def Fit(+half: U32) -> Data:
  M.Both(M.No(T.tall32(half)), M.Both(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32))))

def v32() -> T.Le(T.val(32), 32n):
  {==}

def Gains(+s: U32, r: U32) -> Data:
  T.Le(T.val(r), Nat.add(T.val(s), 32n))

def near_gain(+s: U32, +half: U32, +ts: M.No(T.tall32(s)), +ok: Fit(half)) ->
    Gains(s, M.nearest(s, half)):
  +th = {D.fst(M.No(T.tall32(half)), M.Both(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32))), ok) : M.No(T.tall32(half))}
  +o1 = {D.snd(M.No(T.tall32(half)), M.Both(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32))), ok) : M.Both(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32)))}
  +tp = {D.fst(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32)), o1) : M.No(T.tall32((half - 1 : U32)))}
  +o2 = {D.snd(M.No(T.tall32((half - 1 : U32))), M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32)), o1) : M.Both(T.Below((half - 1 : U32), half), T.Below(half, 32))}
  +lh = {D.fst(T.Below((half - 1 : U32), half), T.Below(half, 32), o2) : T.Below((half - 1 : U32), half)}
  +h32 = {A.le_trans(T.val(half), T.val(32), 32n, T.le_val(half, 32, D.snd(T.Below((half - 1 : U32), half), T.Below(half, 32), o2)), v32()) : T.Le(T.val(half), 32n)}
  +even = {U32.is_zero((s .&. (half + half : U32) : U32)) : Bool}
  +t = {M.tie(half, even) : U32}
  +a = {and_most((s + t : U32), U32.not(((half + half : U32) - 1 : U32))) : T.Le(T.val(M.nearest(s, half)), T.val((s + t : U32)))}
  +b = {T.add_most(s, t, ts, T.tie_short(even, half, tp, th)) : T.Le(T.val((s + t : U32)), Nat.add(T.val(s), T.val(t)))}
  +c = {T.le_val(t, half, T.tie_small(even, half, lh)) : T.Le(T.val(t), T.val(half))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{32n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.K{32n}}], [T.val(M.nearest(s, half)), T.val(s), T.val((s + t : U32)), T.val(t), T.val(half)], (a, (b, (c, (h32, Unit{})))), {==})

'''
import sys
o='''
# ---- Rounding from above ----

# Masking makes nothing larger.
def and_word(n: Nat, +x: Word(n), +y: Word(n)) -> T.Le(T.num(n, Word.and(n, x, y)), T.num(n, x)):
  match n:
    case 0n:
      match x y:
        case WNil{} WNil{}:
          {==}
    case 1n++p:
      match x y:
        case WCon{+a, +s} WCon{+b, +t}:
          A.add_le_add(M.ones(Bool.and(a, b)), M.ones(a), Nat.mul(2n, T.num(p, Word.and(p, s, t))), Nat.mul(2n, T.num(p, s)), and_bit(a, b),
            A.mul_le_mul_l(2n, T.num(p, Word.and(p, s, t)), T.num(p, s), and_word(p, s, t)))

def and_most(x: U32, y: U32) -> T.Le(T.val((x .&. y : U32)), T.val(x)):
  match x y:
    case U32{+w} U32{+v}:
      and_word(32n, w, v)

'''+NEAR+'''def gain_past(+s: U32, +top: T.Under(s, 1073741824), +no: M.No(U32.is_lt(s, 1073741824)), -r: U32) -> Gains(s, r):
  Empty.absurd(Gains(s, r), A.false_true(Equal.trans(Bool, False{}, U32.is_lt(s, 1073741824), True{}, Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, no), top)))

'''
hs=[32,16,8,4,2,1]; his=[1073741824,536870912,268435456,134217728,67108864,33554432]
for i,(h,hi) in enumerate(zip(hs,his)):
    n=2+i
    nx=f'gain_past(s, top, e, M.rounded.go(1n, s, 64, U32.is_lt(s, 2147483648)))' if i==0 else f'gain_{hs[i-1]}(U32.is_lt(s, {his[i-1]}), s, {{==}}, ts, top)'
    o+=f'''def gain_{h}(b: Bool, +s: U32, +e: {{U32.is_lt(s, {hi}) == b : Bool}}, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.go({n}n, s, {h}, b)):
  match b:
    case True{{}}:
      near_gain(s, {h}, ts, ({{==}}, ({{==}}, ({{==}}, {{==}}))))
    case False{{}}:
      {nx}

'''
o+='''def gain_0(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.if(s, b)):
  match b:
    case True{}:
      A.le_add_r(T.val(s), 32n)
    case False{}:
      gain_1(U32.is_lt(s, 33554432), s, {==}, ts, top)

def k30() -> M.No(T.tall32(1073741824)):
  {==}

# Rounding adds at most 32.
def round_gains(+s: U32, +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded(s)):
  gain_0(U32.is_lt(s, 16777216), s, T.small(s, 1073741824, T.lt_le(s, 1073741824, top), k30()), top)
'''
HEAD='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Machine.bend as M
import ./Timing.bend as T

# A belt on its visit, once more: Drift.bend follows the deadlines of its items; here are
# the gaps between them, which an update never closes, and how far the newest one is at
# most. Written by explore/gate/gen/groll1.py to groll3.py.

# ---- Bits ----

def and_bit(a: Bool, b: Bool) -> T.Le(M.ones(Bool.and(a, b)), M.ones(a)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

'''
open('roll1.bend','w').write(HEAD+o)
