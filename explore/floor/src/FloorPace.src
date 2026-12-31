import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorMore.bend as F
import ./FloorRoom.bend as R
import ./FloorSlow.bend as Z
import ./FloorSums.bend as U
import ./FloorTouch.bend as T
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# HOW FAR A MACHINE BESIDE A HUNGRY UNLOADER GETS: no further than 8 ticks of a craft
# while the unloader has not moved anything. n: the turns the unloader had so far (from
# the sixth on it is due each time). tk: its turns still to come in this tick. cj: the
# machine's turns so far in this tick. rk: 1 if another unloader may take one item before
# the first is due again. s: what the machine holds. p: its progress.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def early(+n: Nat, +a: Nat, +p: U32) -> Bool:
  Bool.and(Nat.is_le(n, 5n), FF.among(Nat.add(n, a), p))

# Either it had nothing at the unloader's last turn, or it holds enough for the next.
def late(+n: Nat, +a: Nat, +rk: Nat, +s: Nat, +p: U32) -> Bool:
  Bool.and(Nat.is_lt(5n, n), Bool.or(FF.among(7n, p), Bool.and(Nat.is_le(1n+rk, s), FF.among(Nat.add(7n, a), p))))

def pace(+n: Nat, +a: Nat, +rk: Nat, +s: Nat, +p: U32) -> Bool:
  Bool.or(early(n, a, p), late(n, a, rk, s, p))

def among_le(+a: Nat, +b: Nat, +p: U32, +l: Le(a, b), +y: Yes(FF.among(a, p))) -> Yes(FF.among(b, p)):
  %Equal.trans(Nat, Nat.add(Nat.sub(b, a), a), Nat.add(a, Nat.sub(b, a)), b, A.add_comm(Nat.sub(b, a), a), A.add_sub_of_le(a, b, l)) : Yes(FF.among(_, p))
  Z.among_up(Nat.sub(b, a), a, p, y)

# The stock may fall by one if the risk does.
def enough(+rk: Nat, +rk2: Nat, +s: Nat, +s2: Nat, +l: Le(Nat.add(rk2, s), Nat.add(rk, s2)), +y: Le(1n+rk, s)) -> Le(1n+rk2, s2):
  +one = {U.V{0n} : U.Sum}
  U.by([1n, rk, rk2, s, s2], U.P{one, U.V{2n}}, U.V{4n}, U.P{U.P{one, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.V{3n}, U.P{U.V{1n}, U.V{4n}}}, {==}, A.add_le_add(1n+rk, s, Nat.add(rk2, s), Nat.add(rk, s2), y, l))

def le_or_lt(+a: Nat, +b: Nat, x: {Nat.is_le(a, b) == True{} : Bool} | {Nat.is_lt(b, a) == True{} : Bool}) -> Yes(Bool.or(Nat.is_le(a, b), Nat.is_lt(b, a))):
  match x:
    case Inl{e}:
      T.or_l(Nat.is_le(a, b), Nat.is_lt(b, a), e)
    case Inr{e}:
      T.or_r(Nat.is_le(a, b), Nat.is_lt(b, a), e)

def not_both(b: Bool, x: Yes(b), y: Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      M.clash(y)
    case False{}:
      M.clash(x)

def pace_on(+n: Nat, +a: Nat, +rk: Nat, +rk2: Nat, +s: Nat, +s2: Nat, +p: U32, +l: Le(Nat.add(rk2, s), Nat.add(rk, s2)), +y: Yes(pace(n, a, rk, s, p))) -> Yes(pace(n, a, rk2, s2, p)):
  +g = {Nat.is_lt(5n, n) : Bool}
  +c = {FF.among(7n, p) : Bool}
  +d = {FF.among(Nat.add(7n, a), p) : Bool}
  +e = {Nat.is_le(1n+rk, s) : Bool}
  +f = {Nat.is_le(1n+rk2, s2) : Bool}
  T.either(early(n, a, p), late(n, a, rk, s, p), Yes(pace(n, a, rk2, s2, p)), y, z => T.or_l(early(n, a, p), late(n, a, rk2, s2, p), z),
    +z => T.or_r(early(n, a, p), late(n, a, rk2, s2, p), R.and_i(g, Bool.or(c, Bool.and(f, d)), R.and_l(g, Bool.or(c, Bool.and(e, d)), z),
      T.either(c, Bool.and(e, d), Yes(Bool.or(c, Bool.and(f, d))), R.and_r(g, Bool.or(c, Bool.and(e, d)), z), q => T.or_l(c, Bool.and(f, d), q),
        +q => T.or_r(c, Bool.and(f, d), R.and_i(f, d, enough(rk, rk2, s, s2, l, R.and_l(e, d, q)), R.and_r(e, d, q)))))))

# ---- The unloader's own turn ----

def five_or(+n: Nat, +a: Nat, +la: Le(a, 1n), +rk2: Nat, +s2: Nat, +p: U32, +l: Le(n, 5n), +y: Yes(FF.among(Nat.add(n, 1n+a), p))) -> Yes(pace(1n+n, a, rk2, s2, p)):
  T.either(Nat.is_le(1n+n, 5n), Nat.is_lt(5n, 1n+n), Yes(pace(1n+n, a, rk2, s2, p)), le_or_lt(1n+n, 5n, A.le_or_gt(1n+n, 5n)),
    z => T.or_l(early(1n+n, a, p), late(1n+n, a, rk2, s2, p), R.and_i(Nat.is_le(1n+n, 5n), FF.among(1n+Nat.add(n, a), p), z, (%A.add_succ(n, a) : Yes(FF.among(_, p)); y))),
    z => T.or_r(early(1n+n, a, p), late(1n+n, a, rk2, s2, p), R.and_i(Nat.is_lt(5n, 1n+n), Bool.or(FF.among(7n, p), Bool.and(Nat.is_le(1n+rk2, s2), FF.among(Nat.add(7n, a), p))), z,
      T.or_l(FF.among(7n, p), Bool.and(Nat.is_le(1n+rk2, s2), FF.among(Nat.add(7n, a), p)), among_le(Nat.add(n, 1n+a), 7n, p, A.add_le_add(n, 5n, 1n+a, 2n, l, la), y)))))

# It was not due yet, or found nothing.
def pace_off(+n: Nat, +a: Nat, +la: Le(a, 1n), +rk: Nat, +rk2: Nat, +s: Nat, +p: U32, +o: Yes(Bool.or(Bool.not(Nat.is_le(5n, n)), Nat.is_eq(s, 0n))), +y: Yes(pace(n, 1n+a, rk, s, p))) -> Yes(pace(1n+n, a, rk2, s, p)):
  +g = {Nat.is_lt(5n, n) : Bool}
  +c = {FF.among(7n, p) : Bool}
  +d = {FF.among(Nat.add(7n, 1n+a), p) : Bool}
  +e = {Nat.is_le(1n+rk, s) : Bool}
  +w = {Bool.or(c, Bool.and(Nat.is_le(1n+rk2, s), FF.among(Nat.add(7n, a), p))) : Bool}
  T.either(early(n, 1n+a, p), late(n, 1n+a, rk, s, p), Yes(pace(1n+n, a, rk2, s, p)), y,
    +z => five_or(n, a, la, rk2, s, p, R.and_l(Nat.is_le(n, 5n), FF.among(Nat.add(n, 1n+a), p), z), R.and_r(Nat.is_le(n, 5n), FF.among(Nat.add(n, 1n+a), p), z)),
    +z => T.or_r(early(1n+n, a, p), late(1n+n, a, rk2, s, p), R.and_i(Nat.is_lt(5n, 1n+n), w, A.lt_le_trans(5n, n, 1n+n, R.and_l(g, Bool.or(c, Bool.and(e, d)), z), A.le_succ(n)),
      T.either(c, Bool.and(e, d), Yes(w), R.and_r(g, Bool.or(c, Bool.and(e, d)), z), q => T.or_l(c, Bool.and(Nat.is_le(1n+rk2, s), FF.among(Nat.add(7n, a), p)), q),
        q => Empty.absurd(Yes(w), T.either(Bool.not(Nat.is_le(5n, n)), Nat.is_eq(s, 0n), Empty, o, h => not_both(Nat.is_le(5n, n), A.lt_le(5n, n, R.and_l(g, Bool.or(c, Bool.and(e, d)), z)), h),
          h => A.lt_not_le(rk, s, R.and_l(e, d, q), (%Equal.sym(Nat, s, 0n, A.eq_of_is_eq(s, 0n, h)) : Le(_, rk); A.zero_le(rk)))))))))
