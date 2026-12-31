import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Arrive.bend as Arr
import ./GenDrift.bend as Gd
import ./Machine.bend as M
import ./Timing.bend as T

# An inlet gives what waits, one item after another, until nothing waits or the
# print takes no more. P(e, k, w): what holds after k items. As Arrive.fill_is,
# but at the end it says what the print answered, not how its belt looks.

# When nothing more comes, the rest of the rounds change nothing.
def fill_same(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, +level: Nat,
  +k: Nat, +w: G.Work, +e: {G.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) == None{} : Maybe<&2, G.Work>}) ->
    {G.fill.go(n, parts, t, entry, dir, back, unit, item, G.Fill{level, k, w}) == G.Fill{level, k, w} : G.Fill}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      %Equal.sym(Maybe<&2, G.Work>, G.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), None{}, e) :
        {G.fill.go(m, parts, t, entry, dir, back, unit, item, G.fed(_, level, unit, k, w)) == G.Fill{level, k, w} : G.Fill}
      fill_same(m, parts, t, entry, dir, back, unit, item, level, k, w, e)

def Took(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Gd.Site, +e: E, +k: Nat, +got: Maybe<&2, G.Work>) -> Data:
  Either<&2, &2, {got == None{} : Maybe<&2, G.Work>}, Sigma<&2, &2, G.Work, +v => M.Both({got == Some{v} : Maybe<&2, G.Work>}, P(e, 1n+k, v))>>

def Filled(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Gd.Site, +e: E, +unit: Nat, +total: Nat, f: G.Fill) -> Data:
  match f:
    case G.Fill{+rest, +k, +w}:
      M.Both(P(e, k, w), M.Both({Nat.add(rest, Nat.mul(k, unit)) == total : Nat}, Either<&2, &2, T.Le(1n+rest, unit), {G.give(Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w) == None{} : Maybe<&2, G.Work>}>))

def round(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Gd.Site, +m: Nat, +e: E, +unit: Nat, +total: Nat, +level: Nat, +k: Nat, +w: G.Work, +i: P(e, k, w), +sum: {Nat.add(level, Nat.mul(k, unit)) == total : Nat},
  ripe: Bool, +er: {Nat.is_le(unit, level) == ripe : Bool}, got: Took(~E, ~P, ~at, e, k, G.give(Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w)),
  next: @+lv:Nat -> @+v:G.Work -> @+i2:P(e, 1n+k, v) -> @+s2:{Nat.add(lv, Nat.mul(1n+k, unit)) == total : Nat} -> Filled(~E, ~P, ~at, e, unit, total, G.fill.go(m, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), G.Fill{lv, 1n+k, v}))) ->
    Filled(~E, ~P, ~at, e, unit, total, G.fill.go(m, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), G.fed(G.ripe_give(ripe, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w), level, unit, k, w))):
  match ripe:
    case False{}:
      %Equal.sym(G.Fill, G.fill.go(m, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), G.Fill{level, k, w}), G.Fill{level, k, w}, fill_same(m, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), level, k, w,
          (%Equal.sym(Bool, Nat.is_le(unit, level), False{}, er) : {G.ripe_give(_, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w) == None{} : Maybe<&2, G.Work>}
            {==}))) : Filled(~E, ~P, ~at, e, unit, total, _)
      (i, (sum, Inl{A.succ_le_of_lt(level, unit, A.lt_of_le_false(unit, level, er))}))
    case True{}:
      match got:
        case Inl{+nn}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w), None{}, nn) : Filled(~E, ~P, ~at, e, unit, total, G.fill.go(m, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), G.fed(_, level, unit, k, w)))
          %Equal.sym(G.Fill, G.fill.go(m, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), G.Fill{level, k, w}), G.Fill{level, k, w}, fill_same(m, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), level, k, w,
              (%Equal.sym(Bool, Nat.is_le(unit, level), True{}, er) : {G.ripe_give(_, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w) == None{} : Maybe<&2, G.Work>}
                nn))) : Filled(~E, ~P, ~at, e, unit, total, _)
          (i, (sum, Inr{nn}))
        case Inr{x}:
          (+v, z) = x
          (some, i2) = z
          %Equal.sym(Maybe<&2, G.Work>, G.give(Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w), Some{v}, some) : Filled(~E, ~P, ~at, e, unit, total, G.fill.go(m, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), G.fed(_, level, unit, k, w)))
          next(Nat.sub(level, unit), v, i2, Arr.paid(level, unit, Nat.mul(k, unit), total, er, sum))

law fill_is:
  for ~E: Data
  for ~P: E -> Nat -> G.Work -> Data
  for ~at: E -> Gd.Site
  for ~enter: @+e:E -> @+k:Nat -> @+w:G.Work -> @+h:P(e, k, w) -> M.Both(T.Le(k, 3n), Took(~E, ~P, ~at, e, k, G.give(Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w)))
  for n: Nat
  for +e: E
  for +unit: Nat
  for +total: Nat
  for +level: Nat
  for +k: Nat
  for +w: G.Work
  for +i: P(e, k, w)
  for +sum: {Nat.add(level, Nat.mul(k, unit)) == total : Nat}
  for +more: T.Le(4n, Nat.add(n, k))
  Filled(~E, ~P, ~at, e, unit, total, G.fill.go(n, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), G.Fill{level, k, w}))

def fill_is(E, P, at, enter, n, e, unit, total, level, k, w, i, sum, more):
  match n:
    case 0n:
      Empty.absurd(Filled(~E, ~P, ~at, e, unit, total, G.fill.go(0n, Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.me_of(at(e)), unit, Gd.item_of(at(e)), G.Fill{level, k, w})), A.false_true(A.le_trans(4n, k, 3n, more, M.fst(T.Le(k, 3n), Took(~E, ~P, ~at, e, k, G.give(Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w)), enter(e, k, w, i)))))
    case 1n++m:
      round(~E, ~P, ~at, m, e, unit, total, level, k, w, i, sum, Nat.is_le(unit, level), {==}, M.snd(T.Le(k, 3n), Took(~E, ~P, ~at, e, k, G.give(Gd.parts_of(at(e)), Gd.tick_of(at(e)), Gd.front_of(at(e)), Gd.rot_of(at(e)), Gd.giver(at(e)), Gd.item_of(at(e)), w)), enter(e, k, w, i)),
        +lv => +v => +i2 => +s2 => fill_is(~E, ~P, ~at, ~enter, m, e, unit, total, lv, 1n+k, v, i2, s2,
          (%Equal.sym(Nat, Nat.add(m, 1n+k), 1n+Nat.add(m, k), A.add_succ(m, k)) : T.Le(4n, _)
            more)))
