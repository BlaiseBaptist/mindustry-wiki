import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastBalance.bend as Bl
import ./PlastCash.bend as Ca
import ./PlastClock.bend as C
import ./PlastHeld.bend as H
import ./PlastOne.bend as P
import ./PlastPair.bend as Q
import ./PlastRow.bend as R
import ./PlastSums.bend as S
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./Timing.bend as T
import ./PlastDuo.bend as W
import ./PlastSeat.bend as V
import ./PlastPour.bend as Po
import ./PlastRound.bend as Lo
import ./PlastWays.bend as Y
import ./PressTurns.bend as PT

# A whole tick of the print of PlastPair, from the evening to the next evening.
# Written by explore/plast/proof/pre.py from eve.src.

# ---- At most five wait ----

def Capped(+lv: Nat) -> Type:
  &lv2:Nat -> {Nat.min(lv, 5n) == lv2 : Nat} & (({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat}))

def cap_five(q: Nat) -> {Nat.min(5n+q, 5n) == 5n : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+x:
      {==}

def cap_at(lv: Nat) -> Capped(lv):
  match lv:
    case 0n:
      (0n, ({==}, Inl{({==}, {==})}))
    case 1n:
      (1n, ({==}, Inl{({==}, {==})}))
    case 2n:
      (2n, ({==}, Inl{({==}, {==})}))
    case 3n:
      (3n, ({==}, Inl{({==}, {==})}))
    case 4n:
      (4n, ({==}, Inl{({==}, {==})}))
    case 5n++q:
      (5n, (cap_five(q), Inr{(q, ({==}, {==}))}))

# What the supply still owes: nothing to a full inlet.
def kept(full: Bool, +h: Nat) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      h

# ---- The sums after the feed ----

def FedBal(+yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +lv: Nat, +n: Nat, +y: Nat) -> Type:
  &i3:Nat -> M.Both(Bl.Bal(k, h, lv, a0, a1, la, lb, n, Nat.add(d, x), i3, 1n, 1n), T.Le(y, Nat.add(8n, i3)))

def seven_eight(+y: Nat, +i: Nat, +h: T.Le(y, Nat.add(7n, i))) -> T.Le(y, Nat.add(8n, i)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.V{1n}}}], [y, i], (h, Unit{}), {==})

def seven_next(+y: Nat, +i: Nat, +h: T.Le(y, Nat.add(7n, 1n+i))) -> T.Le(y, Nat.add(8n, i)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.Plus{T.K{1n}, T.V{1n}}}}], [y, i], (h, Unit{}), {==})

# Nothing waits, and nothing came.
def day_dry(yes: Bool, l: Nat, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +hh: T.Le(h, Nat.mul(30n, k)), +z: {Nat.add(M.ones(yes), l) == 0n : Nat}, +owe: S.Owing(M.ones(yes), k, x, g, h),
  old: Bl.Bal(k, g, l, a0, a1, la, lb, n, d, 0n, 0n, 0n)) -> Bl.Bal(k, h, 0n, a0, a1, la, lb, n, Nat.add(d, x), 0n, 1n, 1n):
  match yes l:
    case False{} 0n:
      Bl.day_none(k, g, h, x, a0, a1, la, lb, n, d, 0n, hx, hh, owe, old)
    case False{} 1n+l2:
      Empty.absurd(Bl.Bal(k, h, 0n, a0, a1, la, lb, n, Nat.add(d, x), 0n, 1n, 1n), A.succ_zero(l2, z))
    case True{} l:
      Empty.absurd(Bl.Bal(k, h, 0n, a0, a1, la, lb, n, Nat.add(d, x), 0n, 1n, 1n), A.succ_zero(l, z))

def fed_bal(some: Bool, i2: Nat, +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat, +lv: Nat, +n: Nat, +y: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), low: @+e:{lv == 0n : Nat} -> T.Le(h, Nat.mul(30n, k)), tried: Po.Tried(some, i2, lv), ph: Po.Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, n, y, i2)) -> FedBal(yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, n, y):
  match some i2:
    case True{} +i2:
      (i2, ph)
    case False{} 0n:
      ((its_, same_), (old_, near_)) = ph
      +zero = {tried : {lv == 0n : Nat}}
      +its = {its_ : {Nat.add(M.ones(yes), l) == lv : Nat}}
      +same = {same_ : {0n == i : Nat}}
      +old = {old_ : Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, 0n, 0n)}
      +near = {near_ : T.Le(y, Nat.add(7n, i))}
      (0n, ((%Equal.sym(Nat, lv, 0n, zero) : Bl.Bal(k, h, _, a0, a1, la, lb, n, Nat.add(d, x), 0n, 1n, 1n)
        day_dry(yes, l, k, g, h, x, a0, a1, la, lb, n, d, hx, low(zero), Equal.trans(Nat, Nat.add(M.ones(yes), l), lv, 0n, its, zero), owe, (%Equal.sym(Nat, 0n, i, same) : Bl.Bal(k, g, l, a0, a1, la, lb, n, d, _, 0n, 0n); old))),
          seven_eight(y, 0n, (%Equal.sym(Nat, 0n, i, same) : T.Le(y, Nat.add(7n, _)); near))))
    case False{} 1n++i3:
      ((its_, same_), (old_, near_)) = ph
      +its = {its_ : {Nat.add(M.ones(yes), l) == lv : Nat}}
      +same = {same_ : {1n+i3 == i : Nat}}
      +old = {old_ : Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, 0n, 0n)}
      +near = {near_ : T.Le(y, Nat.add(7n, i))}
      (i3, ((%its : Bl.Bal(k, h, _, a0, a1, la, lb, n, Nat.add(d, x), i3, 1n, 1n)
        Bl.day_full(yes, l, k, g, h, x, a0, a1, la, lb, n, d, i3, hx, owe, (%Equal.sym(Nat, 1n+i3, i, same) : Bl.Bal(k, g, l, a0, a1, la, lb, n, d, _, 0n, 0n); old))),
          seven_next(y, i3, (%Equal.sym(Nat, 1n+i3, i, same) : T.Le(y, Nat.add(7n, _)); near))))

def fit_bal(+k: Nat, +h: Nat, +lv: Nat, +lv2: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, bal: Bl.Bal(k, h, lv, a0, a1, la, lb, n, d, i, 1n, 1n), or: (({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat}))) -> Bl.Bal(k, kept(Nat.is_le(5n, lv2), h), lv2, a0, a1, la, lb, n, d, i, 1n, 1n):
  match or:
    case Inl{both}:
      (+same, no) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : Bl.Bal(k, kept(_, h), lv2, a0, a1, la, lb, n, d, i, 1n, 1n)
      (%same : Bl.Bal(k, h, _, a0, a1, la, lb, n, d, i, 1n, 1n); bal)
    case Inr{more}:
      (+q, both) = more
      (+big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : Bl.Bal(k, kept(Nat.is_le(5n, _), h), _, a0, a1, la, lb, n, d, i, 1n, 1n)
      Bl.owed_five(k, 0n, h, q, a0, a1, la, lb, n, d, i, 1n, 1n, (%big : Bl.Bal(k, h, _, a0, a1, la, lb, n, d, i, 1n, 1n); bal))

# ---- Whoever is awake has its turn ----

def awake_one(+i: Nat, +todo: +List<Nat>, +f: Nat, h: PT.Turn(i, todo, Nil{}, 0n, f)) -> {f == 1n : Nat}:
  (a, b) = h
  %b : {_ == 1n : Nat}
  %A.add_zero(L.count(todo, i)) : {_ == 1n : Nat}
  a

def none_two(c: Nat, +e: {Nat.add(c, 1n) == 1n : Nat}) -> {c == 0n : Nat}:
  match c:
    case 0n:
      {==}
    case 1n:
      Empty.absurd({1n == 0n : Nat}, A.true_false(Equal.cong(Nat, Bool, w => Bool.not(Nat.is_le(w, 1n)), 2n, 1n, e)))
    case 2n+x:
      Empty.absurd({2n+x == 0n : Nat}, A.true_false(Equal.cong(Nat, Bool, w => Bool.not(Nat.is_le(w, 1n)), 2n+Nat.add(x, 1n), 1n, e)))

def asleep_none(+i: Nat, +todo: +List<Nat>, +f: Nat, h: PT.Turn(i, todo, Nil{}, 60n, f)) -> {f == 0n : Nat}:
  (a, b) = h
  %b : {_ == 0n : Nat}
  none_two(L.count(todo, i), a)

def nine_flags(+x5: Nat, +x6: Nat, +x7: Nat, +y0: Nat, +y1: Nat, +y2: Nat, +y3: Nat, +y4: Nat, +y5: Nat, +y6: Nat, +y7: Nat, +y8: Nat, +todo: +List<Nat>, h: U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, y2, y3, y4, y5, y6, y7, y8], todo, Nil{})) -> M.Both(M.Both({y0 == 1n : Nat}, {y1 == 1n : Nat}), M.Both({y2 == 0n : Nat}, M.Both({y3 == 0n : Nat}, {y4 == 0n : Nat}))):
  ((s0, (s1, (s2, (s3, (s4, more))))), low) = h
  ((awake_one(0n, todo, y0, s0), awake_one(1n, todo, y1, s1)), (asleep_none(2n, todo, y2, s2), (asleep_none(3n, todo, y3, s3), asleep_none(4n, todo, y4, s4))))

def nine_by(+x5: Nat, +x6: Nat, +x7: Nat, +y0: Nat, +y1: Nat, +y2: Nat, +y3: Nat, +y4: Nat, +y5: Nat, +y6: Nat, +y7: Nat, +y8: Nat, +todo: +List<Nat>, z: M.Both(M.Both({y0 == 1n : Nat}, {y1 == 1n : Nat}), M.Both({y2 == 0n : Nat}, M.Both({y3 == 0n : Nat}, {y4 == 0n : Nat}))), all: U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, y2, y3, y4, y5, y6, y7, y8], todo, Nil{})) -> U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [1n, 1n, 0n, 0n, 0n, y5, y6, y7, y8], todo, Nil{}):
  ((z0, z1), (z2, (z3, z4))) = z
  (%z0 : U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [_, 1n, 0n, 0n, 0n, y5, y6, y7, y8], todo, Nil{})
    (%z1 : U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, _, 0n, 0n, 0n, y5, y6, y7, y8], todo, Nil{})
      (%z2 : U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, _, 0n, 0n, y5, y6, y7, y8], todo, Nil{})
        (%z3 : U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, y2, _, 0n, y5, y6, y7, y8], todo, Nil{})
          (%z4 : U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, y2, y3, _, y5, y6, y7, y8], todo, Nil{})
            all)))))

def nine_set(+x5: Nat, +x6: Nat, +x7: Nat, +y0: Nat, +y1: Nat, +y2: Nat, +y3: Nat, +y4: Nat, +y5: Nat, +y6: Nat, +y7: Nat, +y8: Nat, +todo: +List<Nat>, +all: U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, y2, y3, y4, y5, y6, y7, y8], todo, Nil{})) -> U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [1n, 1n, 0n, 0n, 0n, y5, y6, y7, y8], todo, Nil{}):
  nine_by(x5, x6, x7, y0, y1, y2, y3, y4, y5, y6, y7, y8, todo, nine_flags(x5, x6, x7, y0, y1, y2, y3, y4, y5, y6, y7, y8, todo, all), all)

def turn5(+x5: Nat, +x6: Nat, +x7: Nat, +y0: Nat, +y1: Nat, +y2: Nat, +y3: Nat, +y4: Nat, +y5: Nat, +y6: Nat, +y7: Nat, +y8: Nat, +todo: +List<Nat>, h: U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, y2, y3, y4, y5, y6, y7, y8], todo, Nil{})) -> PT.Turn(5n, todo, Nil{}, x5, y5):
  ((s0, (s1, (s2, (s3, (s4, (s5, more)))))), low) = h
  s5

def turn6(+x5: Nat, +x6: Nat, +x7: Nat, +y0: Nat, +y1: Nat, +y2: Nat, +y3: Nat, +y4: Nat, +y5: Nat, +y6: Nat, +y7: Nat, +y8: Nat, +todo: +List<Nat>, h: U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, y2, y3, y4, y5, y6, y7, y8], todo, Nil{})) -> PT.Turn(6n, todo, Nil{}, x6, y6):
  ((s0, (s1, (s2, (s3, (s4, (s5, (s6, more))))))), low) = h
  s6

def few_wait(+xs: +List<Nat>, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, +g7: Nat, +g8: Nat, +l0: T.Le(g0, 1n), +l1: T.Le(g1, 1n), +l2: T.Le(g2, 1n), +l3: T.Le(g3, 1n), +l4: T.Le(g4, 1n), +l5: T.Le(g5, 1n), +l6: T.Le(g6, 1n), +l7: T.Le(g7, 1n), +l8: T.Le(g8, 1n),
  +h: T.Le(M.len(xs), Nat.add(g8, Nat.add(g7, Nat.add(g6, Nat.add(g5, Nat.add(g4, Nat.add(g3, Nat.add(g2, Nat.add(g1, Nat.add(g0, 0n))))))))))) -> T.Le(Nat.add(Nat.add(M.len(xs), 2n), 2n), 36n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{2n}}, T.K{2n}}, T.K{36n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.K{0n}}}}}}}}}}}, T.Claim{T.V{9n}, T.K{1n}}, T.Claim{T.V{8n}, T.K{1n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{6n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [M.len(xs), g8, g7, g6, g5, g4, g3, g2, g1, g0], (h, (l0, (l1, (l2, (l3, (l4, (l5, (l6, (l7, (l8, Unit{})))))))))), {==})

def once_at(+i: Nat, +xs: +List<Nat>, +n: Nat, +f: Nat, h: PT.Turn(i, xs, Nil{}, n, f)) -> T.Le(L.count(xs, i), 1n):
  (a, b) = h
  PT.most(i, xs, Nil{}, n, a)

# Nine blocks, each once at most.
def few_all(+x5: Nat, +x6: Nat, +x7: Nat, +y0: Nat, +y1: Nat, +y2: Nat, +y3: Nat, +y4: Nat, +y5: Nat, +y6: Nat, +y7: Nat, +y8: Nat, +todo: +List<Nat>, h: U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, y2, y3, y4, y5, y6, y7, y8], todo, Nil{})) -> W.Fuel(M.len(todo), 2n, 1n, 36n):
  ((s0, (s1, (s2, (s3, (s4, (s5, (s6, (s7, (s8, nil))))))))), (low, none)) = h
  few_wait(todo, L.count(todo, 0n), L.count(todo, 1n), L.count(todo, 2n), L.count(todo, 3n), L.count(todo, 4n), L.count(todo, 5n), L.count(todo, 6n), L.count(todo, 7n), L.count(todo, 8n),
    once_at(0n, todo, 0n, y0, s0), once_at(1n, todo, 0n, y1, s1), once_at(2n, todo, 60n, y2, s2), once_at(3n, todo, 60n, y3, s3), once_at(4n, todo, 60n, y4, s4), once_at(5n, todo, x5, y5, s5), once_at(6n, todo, x6, y6, s6), once_at(7n, todo, x7, y7, s7), once_at(8n, todo, 0n, y8, s8),
    U.len_total(todo, 9n, low))

# ---- The belts' turns are to come ----

def eight_in(+y: Nat, +i: Nat, +h: T.Le(y, Nat.add(8n, i))) -> T.Le(y, Nat.add(7n, Nat.add(i, 1n))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{7n}, T.Plus{T.V{1n}, T.K{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.V{1n}}}], [y, i], (h, Unit{}), {==})

def in_flag(r: P.Ride, +o1: U32, +v5: Nat, +low5: U32, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +i: Nat, turn: PT.Turn(5n, todo, Nil{}, R.nap_of(r, n5), f5), +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)), +near: T.Le(D.rear(e5), Nat.add(8n, i))) -> W.Inward(o1, v5, r, low5, i, e5, f5):
  match r:
    case P.R0{}:
      (row, (flat, Y.bare_rear(e5, o1, v5, 5n, Nat.add(7n, Nat.add(i, f5)), row)))
    case P.R1{p}:
      (row, (flat, (%Equal.sym(Nat, f5, 1n, awake_one(5n, todo, f5, turn)) : T.Le(D.rear(e5), Nat.add(7n, Nat.add(i, _))); eight_in(D.rear(e5), i, near))))
    case P.R2{p, q}:
      (row, (flat, (%Equal.sym(Nat, f5, 1n, awake_one(5n, todo, f5, turn)) : T.Le(D.rear(e5), Nat.add(7n, Nat.add(i, _))); eight_in(D.rear(e5), i, near))))
    case P.R3{p, q, z}:
      (row, (flat, (%Equal.sym(Nat, f5, 1n, awake_one(5n, todo, f5, turn)) : T.Le(D.rear(e5), Nat.add(7n, Nat.add(i, _))); eight_in(D.rear(e5), i, near))))

def out_flag(u: P.Ride, +o1: U32, +v6: Nat, +low6: U32, +n6: Nat, +todo: +List<Nat>, +c: Nat, +ready: Bool, +e6: D.Due, +f6: Nat, turn: PT.Turn(6n, todo, Nil{}, R.nap_of(u, n6), f6), b: W.Belt6(o1, v6, u, low6, c, ready, e6, 1n)) -> W.Belt6(o1, v6, u, low6, c, ready, e6, f6):
  match u:
    case P.R0{}:
      (row_, (flat, near)) = b
      +row = {row_ : R.Row(o1, v6, 12n, P.R0{}, e6)}
      (row, (flat, Y.bare_rear(e6, o1, v6, 12n, Nat.add(17n, Nat.add(c, H.late(ready, f6))), row)))
    case P.R1{p}:
      (row, (flat, near)) = b
      (row, (flat, (%Equal.sym(Nat, f6, 1n, awake_one(6n, todo, f6, turn)) : H.Behind(ready, c, _, D.rear(e6)); near)))
    case P.R2{p, q}:
      (row, (flat, near)) = b
      (row, (flat, (%Equal.sym(Nat, f6, 1n, awake_one(6n, todo, f6, turn)) : H.Behind(ready, c, _, D.rear(e6)); near)))
    case P.R3{p, q, z}:
      (row, (flat, near)) = b
      (row, (flat, (%Equal.sym(Nat, f6, 1n, awake_one(6n, todo, f6, turn)) : H.Behind(ready, c, _, D.rear(e6)); near)))

# ---- From the evening to the next evening ----

def state_of(x: W.St, +done: +List<Nat>, +lv: Nat, +now: Nat) -> G.State:
  match x:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +sold}:
      G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, True{}, False{}}

def sold_of(x: W.St) -> Nat:
  match x:
    case W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}:
      sold

# h: what is owed, unless the inlet is full.
def Evening(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +now: Nat, +re: G.After) -> Type:
  &lv:Nat -> &x:W.St -> &y:W.Gh -> &done:+List<Nat> -> {re == G.After{state_of(x, done, lv, now), sold_of(x)} : G.After} & W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, kept(Nat.is_le(5n, lv), h), lv, base, was, ws, q0, q1, x, y, Nil{}, done)

def closed(x: W.St, y: W.Gh, +done: +List<Nat>, +lv: Nat, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +now: Nat, good: W.Good(t, B.warm_of(tk), o1, v5, v6, k, j, kept(Nat.is_le(5n, lv), h), lv, base, was, ws, q0, q1, x, y, Nil{}, done)) -> Evening(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, G.close(G.Pour{[lv], W.work(x, Nil{}, done)}, now, False{})):
  match x y:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +sold} W.Gh{+la, +wa, +lb, +wb, +d, +i, +e5, +c, +z, +ready, +e6, +f0, +f1, +f5, +f6, +h7, +f8}:
      (lv, (W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, (W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, (done, ({==}, good)))))

def after_turns(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +now: Nat, +lv: Nat, +w: G.Work, ended: Lo.Ended(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, kept(Nat.is_le(5n, lv), h), lv, base, was, ws, q0, q1, w)) -> Evening(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, G.close(G.Pour{[lv], w}, now, False{})):
  (+x, more1) = ended
  (+y, more2) = more1
  (+done, more3) = more2
  (its, good) = more3
  %Equal.sym(G.Work, w, W.work(x, Nil{}, done), its) : Evening(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, G.close(G.Pour{[lv], _}, now, False{}))
  closed(x, y, done, lv, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, good)

def after_fit(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d2: Nat, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +r: P.Ride, +low5: U32, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +lv2: Nat, +i3: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +j4: T.Le(j, 4n), +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +wos: M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), +ice: W.Chill(B.warm_of(tk), k, d2), +pay: Ca.Pay(t, k, base, la, lb, d2, Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was)), ws, q0, p0, 1n, q1, p1, 1n), +hold: M.Both(H.Held(Nat.add(m0, m1), ready, c, z, j, m0, 1n, m1, 1n), H.Slack(z, wa, wb, 1n, 1n)), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, 1n), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}), +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)),
  bal: Bl.Bal(k, kept(Nat.is_le(5n, lv2), h), lv2, a0, a1, la, lb, P.len(r), d2, i3, 1n, 1n), +near: T.Le(D.rear(e5), Nat.add(8n, i3))) -> Evening(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, G.close(G.Pour{[lv2], G.run(36n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  after_turns(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, lv2, G.run(36n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}),
    Lo.loop(36n, todo, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, 0n}, W.Gh{la, wa, lb, wb, d2, i3, e5, c, z, ready, e6, 1n, 1n, f5, f6, h7, f8}, t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, kept(Nat.is_le(5n, lv2), h), lv2, base, was, ws, q0, q1, Nil{}, fj, j4, fast, slow,
      (all, ((bal, (wos, (ice, pay))), (in_flag(r, o1, v5, low5, n5, todo, f5, e5, i3, turn5(R.nap_of(r, n5), R.nap_of(u, n6), n7, 1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8, todo, all), row, flat, near), (hold, out_flag(u, o1, v6, low6, n6, todo, c, ready, e6, f6, turn6(R.nap_of(r, n5), R.nap_of(u, n6), n7, 1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8, todo, all), belt))))),
      few_all(R.nap_of(r, n5), R.nap_of(u, n6), n7, 1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8, todo, all)))

# What is known of the inlet after the tick, whatever is in it.
def Known(+k: Nat, +h: Nat, +now: Nat, +re: G.After) -> Type:
  @+lv:Nat -> @+w:G.Work -> @+e:{re == G.close(G.Pour{[lv], w}, now, False{}) : G.After} -> T.Le(kept(Nat.is_le(5n, lv), h), Nat.mul(30n, Nat.mul(1n, k)))

def capped_same(+lv: Nat, +lv2: Nat, +w: G.Work, +now: Nat, +e: {Nat.min(lv, 5n) == lv2 : Nat}) -> {G.close(G.Pour{[Nat.min(lv, 5n)], w}, now, False{}) == G.close(G.Pour{[lv2], w}, now, False{}) : G.After}:
  %e : {G.close(G.Pour{[Nat.min(lv, 5n)], w}, now, False{}) == G.close(G.Pour{[_], w}, now, False{}) : G.After}
  {==}

def low_done(+k: Nat, +h: Nat, +h2: T.Le(h, Nat.mul(30n, Nat.mul(1n, k)))) -> T.Le(h, Nat.mul(30n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{30n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{30n, T.Times{1n, T.V{1n}}}}], [h, k], (h2, Unit{}), {==})

def low_at(+k: Nat, +h: Nat, +lv: Nat, +lv2: Nat, +its: {Nat.min(lv, 5n) == lv2 : Nat}, +most: T.Le(kept(Nat.is_le(5n, lv2), h), Nat.mul(30n, Nat.mul(1n, k))), +z: {lv == 0n : Nat}) -> T.Le(h, Nat.mul(30n, k)):
  +two = {Equal.trans(Nat, lv2, Nat.min(lv, 5n), 0n, Equal.sym(Nat, Nat.min(lv, 5n), lv2, its), (%Equal.sym(Nat, lv, 0n, z) : {Nat.min(_, 5n) == 0n : Nat}; {==})) : {lv2 == 0n : Nat}}
  low_done(k, h, (%two : T.Le(kept(Nat.is_le(5n, _), h), Nat.mul(30n, Nat.mul(1n, k))); most))

def after_fed(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +yes: Bool, +g: Nat, +x: Nat, +l: Nat, +d: Nat, +i: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +lv: Nat, +lv2: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +j4: T.Le(j, 4n), +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +wos: M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), +ice: W.Chill(B.warm_of(tk), k, Nat.add(d, x)), +pay: Ca.Pay(t, k, base, la, lb, Nat.add(d, x), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was)), ws, q0, p0, 1n, q1, p1, 1n), +hold: M.Both(H.Held(Nat.add(m0, m1), ready, c, z, j, m0, 1n, m1, 1n), H.Slack(z, wa, wb, 1n, 1n)), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, 1n), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}), +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)),
  fed: FedBal(yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5)), or: (({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat}))) -> Evening(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, G.close(G.Pour{[lv2], G.run(36n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (+i3, both) = fed
  (bal, near) = both
  after_fit(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, la, wa, lb, wb, Nat.add(d, x), c, z, ready, e6, r, low5, n5, todo, f5, e5, lv2, i3, fj, j4, fast, slow, wos, ice, pay, hold, belt, all, row, flat, fit_bal(k, h, lv, lv2, a0, a1, la, lb, P.len(r), Nat.add(d, x), i3, bal, or), near)

def after_cap(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +yes: Bool, +g: Nat, +x: Nat, +l: Nat, +d: Nat, +i: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +some: Bool, +lv: Nat, +i2: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +j4: T.Le(j, 4n), +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +wos: M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), +ice: W.Chill(B.warm_of(tk), k, Nat.add(d, x)), +pay: Ca.Pay(t, k, base, la, lb, Nat.add(d, x), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was)), ws, q0, p0, 1n, q1, p1, 1n), +hold: M.Both(H.Held(Nat.add(m0, m1), ready, c, z, j, m0, 1n, m1, 1n), H.Slack(z, wa, wb, 1n, 1n)), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, 1n), +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), +all: U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8], todo, Nil{}), +row: R.Row(o1, v5, 5n, r, e5), +flat: W.Flat(o1, v5, r, low5, D.rear(e5)),
  ph: Po.Phase(some, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), i2), tried: Po.Tried(some, i2, lv), hh: Known(k, h, now, G.close(G.Pour{[Nat.min(lv, 5n)], G.run(36n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}})}, now, False{})), fit: Capped(lv)) -> Evening(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, G.close(G.Pour{[Nat.min(lv, 5n)], G.run(36n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (+lv2, both) = fit
  (+its, or) = both
  +most = {hh(lv2, G.run(36n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}), capped_same(lv, lv2, G.run(36n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}), now, its)) : T.Le(kept(Nat.is_le(5n, lv2), h), Nat.mul(30n, Nat.mul(1n, k)))}
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : Evening(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, G.close(G.Pour{[_], G.run(36n, Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}})}, now, False{}))
  after_fed(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, la, wa, lb, wb, c, z, ready, e6, yes, g, x, l, d, i, r, low5, n5, todo, f5, e5, lv, lv2, fj, j4, fast, slow, wos, ice, pay, hold, belt, all, row, flat, fed_bal(some, i2, yes, k, g, h, x, l, a0, a1, la, lb, d, i, lv, P.len(r), D.rear(e5), hx, owe, e => low_at(k, h, lv, lv2, its, most, e), tried, ph), or)

def after_feed(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +yes: Bool, +g: Nat, +x: Nat, +l: Nat, +d: Nat, +i: Nat, +w0: G.Work, +f: G.Fill, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +j4: T.Le(j, 4n), +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +wos: M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), +ice: W.Chill(B.warm_of(tk), k, Nat.add(d, x)), +pay: Ca.Pay(t, k, base, la, lb, Nat.add(d, x), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was)), ws, q0, p0, 1n, q1, p1, 1n), +hold: M.Both(H.Held(Nat.add(m0, m1), ready, c, z, j, m0, 1n, m1, 1n), H.Slack(z, wa, wb, 1n, 1n)), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, 1n), +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(yes), k, x, g, h), hh: Known(k, h, now, G.close(G.ran(Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, w0})), now, False{})), poured: Po.Poured(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, yes, k, g, h, x, l, a0, a1, la, lb, d, i, o1, v5, f)) -> Evening(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, G.close(G.ran(Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, w0})), now, False{})):
  (+some, u0) = poured
  (+lv, u1) = u0
  (+ct, u2) = u1
  (+r, u3) = u2
  (+low5, u4) = u3
  (+n5, u5) = u4
  (+todo, u6) = u5
  (+f5, u7) = u6
  (+e5, u8) = u7
  (+i2, u9) = u8
  (+its, both) = u9
  ((all, (row, flat)), (ph, tried)) = both
  %Equal.sym(G.Fill, f, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Nil{}, todo, 0n, False{}, False{}}}, its) : Evening(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, G.close(G.ran(Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, w0})), now, False{}))
  after_cap(t, oa, ob, tk, s5, s6, f7, al, o1, gp, v5, v6, k, j, h, base, was, ws, q0, q1, now, a0, m0, p0, t0, a1, m1, p1, t1, u, low6, n6, n7, f6, h7, f8, la, wa, lb, wb, c, z, ready, e6, yes, g, x, l, d, i, r, low5, n5, todo, f5, e5, some, lv, i2, fj, j4, fast, slow, wos, ice, pay, hold, belt, hx, owe, all, row, flat, ph, tried, (%its : Known(k, h, now, G.close(G.ran(Q.parts(t, oa, ob, s5, s6, f7, al), tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, w0})), now, False{})); hh), cap_at(lv))
