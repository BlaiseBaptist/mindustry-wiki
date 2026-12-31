import Base
import ./Arith.bend as A
import ./Drift.bend as D
import ./Machine.bend as M
import ./PressRound.bend as Rd
import ./Timing.bend as T

# Items that came onto a belt from the side, at its middle: they never fall back
# behind the middle, whatever the rounding does. Written by
# explore/graphite/proof/pre.py from side.src.

def Past(+p: U32) -> Data:
  M.Both(T.Below(p, M.one()), T.Below(M.middle(), p))

def past_in(+p: U32, h: Past(p)) -> T.Below(p, M.one()):
  (a, b) = h
  a

def past_half(+p: U32, h: Past(p)) -> T.Below(M.middle(), p):
  (a, b) = h
  b

def pick_past(b: Bool, +x: U32, +y: U32, hx: T.Below(M.middle(), x), hy: T.Below(M.middle(), y)) -> T.Below(M.middle(), M.pick(b, x, y)):
  match b:
    case True{}:
      hx
    case False{}:
      hy

def cut_past(+x: U32, +h: T.Below(M.middle(), x)) -> Past(M.within(M.lower(x, M.one()))):
  (D.cut_in(M.lower(x, M.one())), pick_past(U32.is_lt(M.one(), M.lower(x, M.one())), M.one(), M.lower(x, M.one()), {==}, pick_past(U32.is_lt(M.one(), x), M.one(), x, {==}, h)))

# For any numbers: the checker would unfold a literal's value bit by bit.
def on_top(+m: U32, +q: U32, +y: U32, +h: T.Below(m, q), +tq: M.No(T.tall32(q)), +ty: M.No(T.tall32(y))) -> T.Below(m, (q + y : U32)):
  T.val_le(m, (q + y : U32), A.le_trans(T.val(m), T.val(q), T.val((q + y : U32)), T.le_val(m, q, h),
    A.le_trans(T.val(q), Nat.add(T.val(q), T.val(y)), T.val((q + y : U32)), A.le_add_r(T.val(q), T.val(y)), T.add_least(q, y, tq, ty))))

def lt_up(+a: U32, +b: U32, +c: U32, +x: T.Under(a, b), +y: T.Below(b, c)) -> T.Under(a, c):
  T.val_lt(a, c, A.le_trans(1n+T.val(a), T.val(b), T.val(c), T.lt_val(a, b, x), T.le_val(b, c, y)))

def nearer(+o: U32, +m: U32, +p: U32, +far: Nat, +h: T.Below(m, p), +mid: D.Near(o, m, far)) -> D.Near(o, p, far):
  A.le_trans(T.val(o), Nat.add(T.val(m), far), Nat.add(T.val(p), far), mid, A.add_le_add(T.val(m), T.val(p), far, far, T.le_val(m, p, h), A.le_refl(far)))

def sum_past(+q: U32, +y: U32, +hq: Past(q), +hy: T.Under(y, 536870912)) -> T.Below(M.middle(), M.rounded((q + y : U32))):
  Rd.rounded_over((q + y : U32), M.middle(), M.middle(),
    on_top(M.middle(), q, y, past_half(q, hq), T.small(q, M.one(), past_in(q, hq), D.k1()), T.small(y, 536870912, T.lt_le(y, 536870912, hy), D.k2())),
    lt_up((q + y : U32), 1073741824, 2147483648, T.push_top(q, y, past_in(q, hq), hy), {==}), {==})

def lead_past(+p: U32, +s: U32, +hp: Past(p), +hs: T.Under(s, 536870912)) -> Past(M.lead(p, s, M.one())):
  cut_past(M.rounded((p + s : U32)), sum_past(p, s, hp, hs))

def follow_past(+q: U32, +p: U32, +s: U32, +hq: Past(q), +hs: T.Under(s, 536870912)) -> Past(M.follow(q, p, s, M.one())):
  +y = {M.lower(M.above(M.above(p, M.gap()), q), s) : U32}
  cut_past(M.rounded((q + y : U32)), sum_past(q, y, hq, T.lt_of(y, s, 536870912, D.lower_right(M.above(M.above(p, M.gap()), q), s, U32.is_lt(s, M.above(M.above(p, M.gap()), q)), {==}), hs)))
