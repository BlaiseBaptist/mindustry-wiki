s='''import Base
import ./Arith.bend as A
import ./AutoSpot.bend as Sp
import ./Drift.bend as D
import ./Enter.bend as En
import ./Machine.bend as M
import ./Timing.bend as T

# An item goes on a belt from behind or at the middle, and what a belt that
# lets none in says of its last item. a: the item is through after 1 + a updates.

def far_off(+o: U32, +v: Nat, +a: Nat, +it: M.Item, +y: U32, +f: Nat, +near: D.Near(o, y, Nat.mul(1n+a, v)), +ty: T.Below(y, M.one()), +h: T.Le(1n+a, f)) -> D.Item(o, v, it, it, y, f):
  ({==}, (ty, A.le_trans(T.val(o), Nat.add(T.val(y), Nat.mul(1n+a, v)), Nat.add(T.val(y), Nat.mul(f, v)), near,
    A.add_le_add_l(T.val(y), Nat.mul(1n+a, v), Nat.mul(f, v), A.mul_le_mul_r(1n+a, f, v, h)))))

def low_le(+p: U32, +q: U32) -> T.Le(T.val(M.lower(p, q)), T.val(p)):
  low_le.at(U32.is_lt(q, p), p, q, {==})

def low_le.at(b: Bool, +p: U32, +q: U32, +e: {U32.is_lt(q, p) == b : Bool}) -> T.Le(T.val(M.pick(b, q, p)), T.val(p)):
  match b:
    case True{}:
      A.le_trans(T.val(q), 1n+T.val(q), T.val(p), A.le_succ(T.val(q)), T.lt_val(q, p, e))
    case False{}:
      A.le_refl(T.val(p))
'''
open('model/AutoEntry.bend','w').write(s)
