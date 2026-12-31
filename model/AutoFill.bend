import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Timing.bend as T

# An inlet gives what waits, one item after another, until nothing waits or the
# print takes no more. P(e, k, w): what holds after k items. As Arrive.fill_is,
# but at the end it says what the print answered, not how its belt looks.

def Took(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Dr.Site, +e: E, +k: Nat, +got: Maybe<&2, B.Work>) -> Data:
  Either<&2, &2, {got == None{} : Maybe<&2, B.Work>}, Sigma<&2, &2, B.Work, +v => M.Both({got == Some{v} : Maybe<&2, B.Work>}, P(e, 1n+k, v))>>

def Filled(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Dr.Site, +e: E, +unit: Nat, +total: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{+rest, +k, +w}:
      M.Both(P(e, k, w), M.Both({Nat.add(rest, Nat.mul(k, unit)) == total : Nat}, Either<&2, &2, T.Le(1n+rest, unit), {B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w) == None{} : Maybe<&2, B.Work>}>))

def round(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Dr.Site, +m: Nat, +e: E, +unit: Nat, +total: Nat, +level: Nat, +k: Nat, +w: B.Work, +i: P(e, k, w), +sum: {Nat.add(level, Nat.mul(k, unit)) == total : Nat},
  ripe: Bool, +er: {Nat.is_le(unit, level) == ripe : Bool}, got: Took(~E, ~P, ~at, e, k, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w)),
  next: @+lv:Nat -> @+v:B.Work -> @+i2:P(e, 1n+k, v) -> @+s2:{Nat.add(lv, Nat.mul(1n+k, unit)) == total : Nat} -> Filled(~E, ~P, ~at, e, unit, total, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{lv, 1n+k, v}))) ->
    Filled(~E, ~P, ~at, e, unit, total, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.fed(B.ripe_give(ripe, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w), level, unit, k, w))):
  match ripe:
    case False{}:
      %Equal.sym(B.Fill, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{level, k, w}), B.Fill{level, k, w}, Arr.fill_same(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), level, k, w,
          (%Equal.sym(Bool, Nat.is_le(unit, level), False{}, er) : {B.ripe_give(_, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w) == None{} : Maybe<&2, B.Work>}
            {==}))) : Filled(~E, ~P, ~at, e, unit, total, _)
      (i, (sum, Inl{A.succ_le_of_lt(level, unit, A.lt_of_le_false(unit, level, er))}))
    case True{}:
      match got:
        case Inl{+nn}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w), None{}, nn) : Filled(~E, ~P, ~at, e, unit, total, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.fed(_, level, unit, k, w)))
          %Equal.sym(B.Fill, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{level, k, w}), B.Fill{level, k, w}, Arr.fill_same(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), level, k, w,
              (%Equal.sym(Bool, Nat.is_le(unit, level), True{}, er) : {B.ripe_give(_, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w) == None{} : Maybe<&2, B.Work>}
                nn))) : Filled(~E, ~P, ~at, e, unit, total, _)
          (i, (sum, Inr{nn}))
        case Inr{x}:
          (+v, z) = x
          (some, i2) = z
          %Equal.sym(Maybe<&2, B.Work>, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w), Some{v}, some) : Filled(~E, ~P, ~at, e, unit, total, B.fill.go(m, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.fed(_, level, unit, k, w)))
          next(Nat.sub(level, unit), v, i2, Arr.paid(level, unit, Nat.mul(k, unit), total, er, sum))

law fill_is:
  for ~E: Data
  for ~P: E -> Nat -> B.Work -> Data
  for ~at: E -> Dr.Site
  for ~enter: @+e:E -> @+k:Nat -> @+w:B.Work -> @+h:P(e, k, w) -> M.Both(T.Le(k, 3n), Took(~E, ~P, ~at, e, k, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w)))
  for n: Nat
  for +e: E
  for +unit: Nat
  for +total: Nat
  for +level: Nat
  for +k: Nat
  for +w: B.Work
  for +i: P(e, k, w)
  for +sum: {Nat.add(level, Nat.mul(k, unit)) == total : Nat}
  for +more: T.Le(4n, Nat.add(n, k))
  Filled(~E, ~P, ~at, e, unit, total, B.fill.go(n, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{level, k, w}))

def fill_is(E, P, at, enter, n, e, unit, total, level, k, w, i, sum, more):
  match n:
    case 0n:
      Empty.absurd(Filled(~E, ~P, ~at, e, unit, total, B.fill.go(0n, Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.me_of(at(e)), unit, Dr.item_of(at(e)), B.Fill{level, k, w})), A.false_true(A.le_trans(4n, k, 3n, more, M.fst(T.Le(k, 3n), Took(~E, ~P, ~at, e, k, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w)), enter(e, k, w, i)))))
    case 1n++m:
      round(~E, ~P, ~at, m, e, unit, total, level, k, w, i, sum, Nat.is_le(unit, level), {==}, M.snd(T.Le(k, 3n), Took(~E, ~P, ~at, e, k, B.give(Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e)), Dr.giver(at(e)), Dr.item_of(at(e)), w)), enter(e, k, w, i)),
        +lv => +v => +i2 => +s2 => fill_is(~E, ~P, ~at, ~enter, m, e, unit, total, lv, 1n+k, v, i2, s2,
          (%Equal.sym(Nat, Nat.add(m, 1n+k), 1n+Nat.add(m, k), A.add_succ(m, k)) : T.Le(4n, _)
            more)))
