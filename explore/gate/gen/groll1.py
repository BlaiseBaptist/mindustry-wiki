from stock import L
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

def near_gain(+s: U32, +half: U32, +ts: M.No(T.tall32(s)), +th: M.No(T.tall32(half)), +tp: M.No(T.tall32((half - 1 : U32))), +lh: T.Below((half - 1 : U32), half), +h32: T.Le(T.val(half), 32n)) ->
    T.Le(T.val(M.nearest(s, half)), Nat.add(T.val(s), 32n)):
  +even = {U32.is_zero((s .&. (half + half : U32) : U32)) : Bool}
  +t = {M.tie(half, even) : U32}
  +a = {and_most((s + t : U32), U32.not(((half + half : U32) - 1 : U32))) : T.Le(T.val(M.nearest(s, half)), T.val((s + t : U32)))}
  +b = {T.add_most(s, t, ts, T.tie_short(even, half, tp, th)) : T.Le(T.val((s + t : U32)), Nat.add(T.val(s), T.val(t)))}
  +c = {T.le_val(t, half, T.tie_small(even, half, lh)) : T.Le(T.val(t), T.val(half))}
  '''+L('r <= s+32',[('r <= u','a'),('u <= s+t','b'),('t <= h','c'),('h <= 32','h32')],dict(r='T.val(M.nearest(s, half))',u='T.val((s + t : U32))',s='T.val(s)',t='T.val(t)',h='T.val(half)'))+'''

def Gains(+s: U32, r: U32) -> Data:
  T.Le(T.val(r), Nat.add(T.val(s), 32n))

def gain_past(+s: U32, +top: T.Under(s, 1073741824), +no: M.No(U32.is_lt(s, 1073741824)), -r: U32) -> Gains(s, r):
  Empty.absurd(Gains(s, r), A.false_true(Equal.trans(Bool, False{}, U32.is_lt(s, 1073741824), True{}, Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, no), top)))

'''
hs=[32,16,8,4,2,1]; his=[1073741824,536870912,268435456,134217728,67108864,33554432]
for i,(h,hi) in enumerate(zip(hs,his)):
    n=2+i
    nx=f'gain_past(s, top, e, M.rounded.go(1n, s, 64, U32.is_lt(s, 2147483648)))' if i==0 else f'gain_{hs[i-1]}(U32.is_lt(s, {his[i-1]}), s, {{==}}, ts, top)'
    o+=f'''def gain_{h}(b: Bool, +s: U32, +e: {{U32.is_lt(s, {hi}) == b : Bool}}, +ts: M.No(T.tall32(s)), +top: T.Under(s, 1073741824)) -> Gains(s, M.rounded.go({n}n, s, {h}, b)):
  match b:
    case True{{}}:
      near_gain(s, {h}, ts, {{==}}, {{==}}, {{==}}, {{==}})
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
open('/tmp/claude-0/s/650155330408/scratchpad/roll1.bend','w').write(o)
