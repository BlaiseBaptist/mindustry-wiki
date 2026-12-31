import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorStill.bend as F
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./PulvDry.bend as Z

# WHICH TILES HAND NOTHING TO A PLACE (part_one). FloorSite asks that no carrying
# block touches it. Here a belt may touch it that points elsewhere, and a bridge
# or phase conveyor that is linked elsewhere. Written from dryPart.src with pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def is_belt(b: G.Block) -> Bool:
  match b:
    case G.Conveyor{}:
      True{}
    case G.Titanium{}:
      True{}
    case G.Armored{}:
      True{}
    case o:
      False{}

def is_span(b: G.Block) -> Bool:
  match b:
    case G.Bridge{}:
      True{}
    case G.Phase{}:
      True{}
    case o:
      False{}

def some_way(w: Maybe<&2, B.Way>) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{v}:
      True{}

def rot_is(m: Maybe<&2, Game.Rot>, +r: Game.Rot) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{d}:
      P.same_rot(d, r)

# The belt t doesn't point at tk.
def points_off(+t: G.Tile, +tk: G.Tile) -> Bool:
  Bool.and(is_belt(G.block_of(t)), Bool.not(rot_is(G.touching(t, tk), G.rot_of(t))))

# t is linked to somewhere.
def linked(+t: G.Tile, +ps: +List<G.Tile>) -> Bool:
  Bool.and(is_span(G.block_of(t)), some_way(G.link_way(ps, t)))

# The tile t hands nothing to place k, where tk stands.
def one(+t: G.Tile, +ps: +List<G.Tile>, +k: Nat, +tk: G.Tile) -> Bool:
  Bool.and(V.way_ok(G.link_way(ps, t), k), Bool.or(V.off_tile(t, tk), Bool.or(points_off(t, tk), linked(t, ps))))

# ---- Ways to other places or in other directions ----

type Aim is Data:
  Aim{k: Nat, rot: Game.Rot}

def other(+e: Aim, +j: Nat, +d: Game.Rot) -> Bool:
  match e:
    case Aim{k, r}:
      Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, r)))

def poor(+e: Z.Zone, +j: Nat, d: Game.Rot) -> Bool:
  Z.poor(e, j)

def other_ways(ws: +List<B.Way>, +e: Aim) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{+to, +dir}, r}:
      Bool.and(other(e, to, dir), other_ways(r, e))

def other_ok(w: Maybe<&2, B.Way>, +e: Aim) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{B.Way{+j, +d}}:
      other(e, j, d)

def other_nth(ws: +List<B.Way>, n: Nat, +e: Aim, +y: Yes(other_ways(ws, e))) -> Yes(other_ok(B.nth(ws, n), e)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      R.and_l(other(e, j, d), True{}, y)
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_l(other(e, j, d), other_ways(B.Way{j2, d2} <> r, e), y)
        case 1n+p:
          other_nth(B.Way{j2, d2} <> r, p, e, R.and_r(other(e, j, d), other_ways(B.Way{j2, d2} <> r, e), y))

def other_drop(ws: +List<B.Way>, n: Nat, +e: Aim, +y: Yes(other_ways(ws, e))) -> Yes(other_ways(B.drop(ws, n), e)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      {==}
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_r(other(e, j, d), other_ways(B.Way{j2, d2} <> r, e), y)
        case 1n++p:
          R.and_i(other(e, j, d), other_ways(B.drop(B.Way{j2, d2} <> r, p), e), R.and_l(other(e, j, d), other_ways(B.Way{j2, d2} <> r, e), y),
            other_drop(B.Way{j2, d2} <> r, p, e, R.and_r(other(e, j, d), other_ways(B.Way{j2, d2} <> r, e), y)))

def other_cons(w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +e: Aim, a: Yes(other_ok(w, e)), +y: Yes(other_ways(ws, e))) -> Yes(other_ways(B.cons_way(w, ws), e)):
  match w:
    case None{}:
      y
    case Some{B.Way{+j, +d}}:
      R.and_i(other(e, j, d), other_ways(ws, e), a, y)

def other_permute(cs: +List<Nat>, +ws: +List<B.Way>, +e: Aim, +y: Yes(other_ways(ws, e))) -> Yes(other_ways(B.permute(cs, ws), e)):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      other_cons(B.nth(ws, c), B.permute(r, B.drop(ws, c)), e, other_nth(ws, c, e, y), other_permute(r, B.drop(ws, c), e, other_drop(ws, c, e, y)))

def poor_ways(ws: +List<B.Way>, +e: Z.Zone) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{+to, +dir}, r}:
      Bool.and(poor(e, to, dir), poor_ways(r, e))

def poor_ok(w: Maybe<&2, B.Way>, +e: Z.Zone) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{B.Way{+j, +d}}:
      poor(e, j, d)

def poor_nth(ws: +List<B.Way>, n: Nat, +e: Z.Zone, +y: Yes(poor_ways(ws, e))) -> Yes(poor_ok(B.nth(ws, n), e)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      R.and_l(poor(e, j, d), True{}, y)
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_l(poor(e, j, d), poor_ways(B.Way{j2, d2} <> r, e), y)
        case 1n+p:
          poor_nth(B.Way{j2, d2} <> r, p, e, R.and_r(poor(e, j, d), poor_ways(B.Way{j2, d2} <> r, e), y))

def poor_drop(ws: +List<B.Way>, n: Nat, +e: Z.Zone, +y: Yes(poor_ways(ws, e))) -> Yes(poor_ways(B.drop(ws, n), e)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      {==}
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_r(poor(e, j, d), poor_ways(B.Way{j2, d2} <> r, e), y)
        case 1n++p:
          R.and_i(poor(e, j, d), poor_ways(B.drop(B.Way{j2, d2} <> r, p), e), R.and_l(poor(e, j, d), poor_ways(B.Way{j2, d2} <> r, e), y),
            poor_drop(B.Way{j2, d2} <> r, p, e, R.and_r(poor(e, j, d), poor_ways(B.Way{j2, d2} <> r, e), y)))

def poor_cons(w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +e: Z.Zone, a: Yes(poor_ok(w, e)), +y: Yes(poor_ways(ws, e))) -> Yes(poor_ways(B.cons_way(w, ws), e)):
  match w:
    case None{}:
      y
    case Some{B.Way{+j, +d}}:
      R.and_i(poor(e, j, d), poor_ways(ws, e), a, y)

def poor_permute(cs: +List<Nat>, +ws: +List<B.Way>, +e: Z.Zone, +y: Yes(poor_ways(ws, e))) -> Yes(poor_ways(B.permute(cs, ws), e)):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      poor_cons(B.nth(ws, c), B.permute(r, B.drop(ws, c)), e, poor_nth(ws, c, e, y), poor_permute(r, B.drop(ws, c), e, poor_drop(ws, c, e, y)))

# ---- A belt that points elsewhere ----

def aim_way(side: Maybe<&2, Game.Rot>, +j: Nat, +rest: +List<B.Way>, +k: Nat, +rot: Game.Rot, a: Yes(Bool.or(Bool.not(rot_is(side, rot)), F.off(k, Some{j}))), +y: Yes(other_ways(rest, Aim{k, rot}))) -> Yes(other_ways(B.way_if(side, j, rest), Aim{k, rot})):
  match side:
    case None{}:
      y
    case Some{+d}:
      R.and_i(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot))), other_ways(rest, Aim{k, rot}),
        T.either(Bool.not(P.same_rot(d, rot)), F.off(k, Some{j}), Yes(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)))), a,
          z => T.or_r(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)), z), z => T.or_l(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)), z)), y)

def aim_past(qs: +List<G.Tile>, +j: Nat, +p: G.Tile, +k: Nat, +rot: Game.Rot, +l: Yes(Nat.is_lt(k, j))) -> Yes(other_ways(G.near(qs, j, p), Aim{k, rot})):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      aim_way(G.touching(p, q), j, G.near(r, 1n+j, p), k, rot, T.or_r(Bool.not(rot_is(G.touching(p, q), rot)), F.off(k, Some{j}), V.later(j, k, l)),
        aim_past(r, 1n+j, p, k, rot, A.lt_trans(k, j, 1n+j, l, A.lt_succ(j))))

def aim_at(+p: G.Tile, q: Maybe<&2, G.Tile>, +rot: Game.Rot) -> Bool:
  match q:
    case None{}:
      True{}
    case Some{+t}:
      Bool.not(rot_is(G.touching(p, t), rot))

def aim_near(qs: +List<G.Tile>, +j: Nat, k2: Nat, +p: G.Tile, +rot: Game.Rot, +u: Yes(aim_at(p, List.get(&2, G.Tile, qs, k2), rot))) -> Yes(other_ways(G.near(qs, j, p), Aim{Nat.add(k2, j), rot})):
  match qs k2:
    case Nil{} k2:
      {==}
    case Con{+q, +r} 0n:
      aim_way(G.touching(p, q), j, G.near(r, 1n+j, p), j, rot, T.or_l(Bool.not(rot_is(G.touching(p, q), rot)), F.off(j, Some{j}), u), aim_past(r, 1n+j, p, j, rot, A.lt_succ(j)))
    case Con{+q, +r} 1n++i:
      aim_way(G.touching(p, q), j, G.near(r, 1n+j, p), 1n+Nat.add(i, j), rot, T.or_r(Bool.not(rot_is(G.touching(p, q), rot)), F.off(1n+Nat.add(i, j), Some{j}), V.sooner(i, j)),
        (%A.add_succ(i, j) : Yes(other_ways(G.near(r, 1n+j, p), Aim{_, rot})); aim_near(r, 1n+j, i, p, rot, u)))

def pick_set(f: B.Four, d: Game.Rot, +j: Nat, rot: Game.Rot, +k: Nat, a: Yes(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)))), y: Yes(F.off(k, B.pick4(f, rot)))) -> Yes(F.off(k, B.pick4(B.set4(f, d, j), rot))):
  match f d rot:
    case B.Four{+e, +n, +w, +s} Game.East{} Game.East{}:
      F.only_off(F.off(k, Some{j}), a)
    case B.Four{+e, +n, +w, +s} Game.North{} Game.North{}:
      F.only_off(F.off(k, Some{j}), a)
    case B.Four{+e, +n, +w, +s} Game.West{} Game.West{}:
      F.only_off(F.off(k, Some{j}), a)
    case B.Four{+e, +n, +w, +s} Game.South{} Game.South{}:
      F.only_off(F.off(k, Some{j}), a)
    case B.Four{+e, +n, +w, +s} Game.East{} Game.North{}:
      y
    case B.Four{+e, +n, +w, +s} Game.East{} Game.West{}:
      y
    case B.Four{+e, +n, +w, +s} Game.East{} Game.South{}:
      y
    case B.Four{+e, +n, +w, +s} Game.North{} Game.East{}:
      y
    case B.Four{+e, +n, +w, +s} Game.North{} Game.West{}:
      y
    case B.Four{+e, +n, +w, +s} Game.North{} Game.South{}:
      y
    case B.Four{+e, +n, +w, +s} Game.West{} Game.East{}:
      y
    case B.Four{+e, +n, +w, +s} Game.West{} Game.North{}:
      y
    case B.Four{+e, +n, +w, +s} Game.West{} Game.South{}:
      y
    case B.Four{+e, +n, +w, +s} Game.South{} Game.East{}:
      y
    case B.Four{+e, +n, +w, +s} Game.South{} Game.North{}:
      y
    case B.Four{+e, +n, +w, +s} Game.South{} Game.West{}:
      y

def pick_none(rot: Game.Rot, +k: Nat) -> Yes(F.off(k, B.pick4(B.Four{None{}, None{}, None{}, None{}}, rot))):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def pick_off(ws: +List<B.Way>, +rot: Game.Rot, +k: Nat, +y: Yes(other_ways(ws, Aim{k, rot}))) -> Yes(F.off(k, B.pick4(B.four(ws), rot))):
  match ws:
    case Nil{}:
      pick_none(rot, k)
    case Con{B.Way{+j, +d}, +r}:
      +a = {Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot))) : Bool}
      pick_set(B.four(r), d, j, rot, k, R.and_l(a, other_ways(r, Aim{k, rot}), y), pick_off(r, rot, k, R.and_r(a, other_ways(r, Aim{k, rot}), y)))

# ---- The part of such a tile ----

# The ways of t's part.
def ways_of(+t: G.Tile, +ps: +List<G.Tile>, +os: +List<B.Row>, +i: Nat) -> +List<B.Way>:
  B.permute(B.row_at(os, i), G.near(ps, 0n, t))

def ways_off(+t: G.Tile, +q: G.Tile, +os: +List<B.Row>, +i: Nat, +ps: +List<G.Tile>, +k: Nat, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +u: Yes(V.misses(t, q))) -> Yes(F.off_ways(ways_of(t, ps, os, i), k)):
  V.permute_off(B.row_at(os, i), G.near(ps, 0n, t), k, (%A.add_zero(k) : Yes(F.off_ways(G.near(ps, 0n, t), _));
    V.near_off(ps, 0n, k, t, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{q}, e) : Yes(V.misses_at(t, _)); u))))

def aim_off(+t: G.Tile, +q: G.Tile, +os: +List<B.Row>, +i: Nat, +ps: +List<G.Tile>, +k: Nat, +rot: Game.Rot, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +u: Yes(Bool.not(rot_is(G.touching(t, q), rot)))) -> Yes(F.off(k, B.pick4(B.four(ways_of(t, ps, os, i)), rot))):
  pick_off(ways_of(t, ps, os, i), rot, k, other_permute(B.row_at(os, i), G.near(ps, 0n, t), Aim{k, rot}, (%A.add_zero(k) : Yes(other_ways(G.near(ps, 0n, t), Aim{_, rot}));
    aim_near(ps, 0n, k, t, rot, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{q}, e) : Yes(aim_at(t, _, rot)); u)))))

# No carrying block, or none of its ways goes to k.
def part_ways(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: Nat,
  +l: Yes(V.way_ok(G.link_way(ps, t), k)), +y: Yes(Bool.or(Bool.not(L.is_port(b)), F.off_ways(ws, k)))) -> Yes(F.avoids(G.part_of(b, rot, it, t, r, tm, ps, i, on, ws), k)):
  match b:
    case G.Factory{+mk}:
      V.oven_ok(tm, mk, on, ws, k)
    case G.Unloader{}:
      V.lifter_ok(tm, it, r, k)
    case G.Conveyor{}:
      F.off_pick(B.four(ws), rot, k, V.four_off(ws, k, y))
    case G.Titanium{}:
      F.off_pick(B.four(ws), rot, k, V.four_off(ws, k, y))
    case G.Armored{}:
      F.off_pick(B.four(ws), rot, k, V.four_off(ws, k, y))
    case G.Junction{}:
      V.four_off(ws, k, y)
    case G.Sorter{}:
      V.four_off(ws, k, y)
    case G.Inverted{}:
      V.four_off(ws, k, y)
    case G.Overflow{}:
      V.four_off(ws, k, y)
    case G.Underflow{}:
      V.four_off(ws, k, y)
    case G.Bridge{}:
      V.off_link_ok(G.link_way(ps, t), ws, k, l, y)
    case G.Phase{}:
      V.off_link_ok(G.link_way(ps, t), ws, k, l, y)
    case G.Router{}:
      y
    case G.Distributor{}:
      y
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

# A belt whose front isn't k.
def part_belt(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: Nat, a: Yes(is_belt(b)), +y: Yes(F.off(k, B.pick4(B.four(ws), rot)))) -> Yes(F.avoids(G.part_of(b, rot, it, t, r, tm, ps, i, on, ws), k)):
  match b:
    case G.Conveyor{}:
      y
    case G.Titanium{}:
      y
    case G.Armored{}:
      y
    case G.Factory{+mk}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Factory{mk}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Unloader{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Unloader{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Junction{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Junction{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Sorter{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Sorter{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Inverted{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Inverted{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Overflow{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Overflow{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Underflow{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Underflow{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Bridge{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Bridge{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Phase{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Phase{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Router{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Router{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Distributor{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Distributor{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Node{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Node{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Large{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Large{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Plastanium{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Plastanium{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Driver{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Driver{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Void{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Void{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))

def over_link(w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +k: Nat, s: Yes(some_way(w)), l: Yes(V.way_ok(w, k))) -> Yes(F.off_link(w, ws, k)):
  match w:
    case None{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(s))
    case Some{B.Way{j, d}}:
      l

# A bridge or phase conveyor with a link.
def part_span(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: Nat, a: Yes(is_span(b)), +s: Yes(some_way(G.link_way(ps, t))), +l: Yes(V.way_ok(G.link_way(ps, t), k))) -> Yes(F.avoids(G.part_of(b, rot, it, t, r, tm, ps, i, on, ws), k)):
  match b:
    case G.Bridge{}:
      over_link(G.link_way(ps, t), ws, k, s, l)
    case G.Phase{}:
      over_link(G.link_way(ps, t), ws, k, s, l)
    case G.Factory{+mk}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Factory{mk}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Unloader{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Unloader{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Junction{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Junction{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Sorter{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Sorter{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Inverted{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Inverted{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Overflow{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Overflow{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Underflow{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Underflow{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Conveyor{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Conveyor{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Titanium{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Titanium{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Armored{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Armored{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Router{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Router{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Distributor{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Distributor{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Node{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Node{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Large{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Large{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Plastanium{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Plastanium{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Driver{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Driver{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))
    case G.Void{}:
      Empty.absurd(Yes(F.avoids(G.part_of(G.Void{}, rot, it, t, r, tm, ps, i, on, ws), k)), M.clash(a))

# The part of t at i, before plastanium conveyors are put in.
def plain(+t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat) -> G.Part:
  G.part_of(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ways_of(t, ps, os, i))

def port_ways(+t: G.Tile, +tk: G.Tile, +os: +List<B.Row>, +i: Nat, +ps: +List<G.Tile>, +k: Nat, +e: {List.get(&2, G.Tile, ps, k) == Some{tk} : Maybe<&2, G.Tile>}, +z: Yes(V.off_tile(t, tk))) -> Yes(Bool.or(Bool.not(L.is_port(G.block_of(t))), F.off_ways(ways_of(t, ps, os, i), k))):
  +np = {Bool.not(L.is_port(G.block_of(t))) : Bool}
  T.either(np, V.misses(t, tk), Yes(Bool.or(np, F.off_ways(ways_of(t, ps, os, i), k))), z,
    a => T.or_l(np, F.off_ways(ways_of(t, ps, os, i), k), a),
    a => T.or_r(np, F.off_ways(ways_of(t, ps, os, i), k), ways_off(t, tk, os, i, ps, k, e, a)))

def plain_one(+t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat, +k: Nat, +tk: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{tk} : Maybe<&2, G.Tile>}, +o: Yes(one(t, ps, k, tk))) -> Yes(F.avoids(plain(t, r, tm, ps, on, os, i), k)):
  +b = {G.block_of(t) : G.Block}
  +ws = {ways_of(t, ps, os, i) : +List<B.Way>}
  +c1 = {V.way_ok(G.link_way(ps, t), k) : Bool}
  +c2 = {Bool.or(V.off_tile(t, tk), Bool.or(points_off(t, tk), linked(t, ps))) : Bool}
  +l = {R.and_l(c1, c2, o) : Yes(c1)}
  +goal = {F.avoids(plain(t, r, tm, ps, on, os, i), k) : Bool}
  T.either(V.off_tile(t, tk), Bool.or(points_off(t, tk), linked(t, ps)), Yes(goal), R.and_r(c1, c2, o),
    z => part_ways(b, G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ws, k, l, port_ways(t, tk, os, i, ps, k, e, z)),
    z => T.either(points_off(t, tk), linked(t, ps), Yes(goal), z,
      +a => part_belt(b, G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ws, k, R.and_l(is_belt(b), Bool.not(rot_is(G.touching(t, tk), G.rot_of(t))), a),
        aim_off(t, tk, os, i, ps, k, G.rot_of(t), e, R.and_r(is_belt(b), Bool.not(rot_is(G.touching(t, tk), G.rot_of(t))), a))),
      +a => part_span(b, G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ws, k, R.and_l(is_span(b), some_way(G.link_way(ps, t)), a), R.and_r(is_span(b), some_way(G.link_way(ps, t)), a), l)))

# ---- Every part of the site ----

# The part of the tile t at i. any: there is a plastanium conveyor.
def full(+any: Bool, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat) -> G.Part:
  G.stacked(Bool.and(any, G.tray_tile(Some{t})), plain(t, r, tm, ps, on, os, i), B.dock_at(B.docks_of(G.docks(ps, os)), Some{i}), B.pick4(B.four(ways_of(t, ps, os, i)), G.rot_get(Some{t})), ways_of(t, ps, os, i))

def full_at(m: Maybe<&2, G.Tile>, +any: Bool, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat) -> Maybe<&2, G.Part>:
  match m:
    case None{}:
      None{}
    case Some{+t}:
      Some{full(any, t, r, tm, ps, on, os, i)}

def plain_at(m: Maybe<&2, G.Tile>, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat) -> Maybe<&2, G.Part>:
  match m:
    case None{}:
      None{}
    case Some{+t}:
      Some{plain(t, r, tm, ps, on, os, i)}

def parts_get(qs: +List<G.Tile>, j: Nat, +i: Nat, +n: Nat, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +s: {Nat.add(j, i) == n : Nat}) ->
    {List.get(&2, G.Part, G.parts(qs, i, r, ps, tm, on, os), j) == plain_at(List.get(&2, G.Tile, qs, j), r, tm, ps, on, os, n) : Maybe<&2, G.Part>}:
  match qs j:
    case Nil{} j:
      {==}
    case Con{+t, +rest} 0n:
      %s : {List.get(&2, G.Part, G.parts(t <> rest, i, r, ps, tm, on, os), 0n) == plain_at(Some{t}, r, tm, ps, on, os, _) : Maybe<&2, G.Part>}
      {==}
    case Con{+t, +rest} 1n++p:
      parts_get(rest, p, 1n+i, n, r, tm, ps, on, os, Equal.trans(Nat, Nat.add(p, 1n+i), 1n+Nat.add(p, i), n, A.add_succ(p, i), s))

def stack_at(m: Maybe<&2, G.Part>, +i: Nat, +ps: +List<G.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>) -> Maybe<&2, G.Part>:
  match m:
    case None{}:
      None{}
    case Some{p}:
      Some{G.stacked(G.is_tray(ps, Some{i}), p, B.dock_at(ds, Some{i}), B.pick4(B.four(B.ring_at(rs, i)), G.rot_at(ps, Some{i})), B.ring_at(rs, i))}

def stacks_get(xs: +List<G.Part>, j: Nat, +i: Nat, +n: Nat, +ps: +List<G.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>, +s: {Nat.add(j, i) == n : Nat}) ->
    {List.get(&2, G.Part, G.stacks(xs, i, ps, rs, ds), j) == stack_at(List.get(&2, G.Part, xs, j), n, ps, rs, ds) : Maybe<&2, G.Part>}:
  match xs j:
    case Nil{} j:
      {==}
    case Con{+p, +r} 0n:
      %s : {List.get(&2, G.Part, G.stacks(p <> r, i, ps, rs, ds), 0n) == stack_at(Some{p}, _, ps, rs, ds) : Maybe<&2, G.Part>}
      {==}
    case Con{+p, +r} 1n++q:
      stacks_get(r, q, 1n+i, n, ps, rs, ds, Equal.trans(Nat, Nat.add(q, 1n+i), 1n+Nat.add(q, i), n, A.add_succ(q, i), s))

def ring_of(m: Maybe<&2, G.Tile>, +ps: +List<G.Tile>, +os: +List<B.Row>, +i: Nat) -> +List<B.Way>:
  match m:
    case None{}:
      Nil{}
    case Some{+t}:
      ways_of(t, ps, os, i)

def rings_get(qs: +List<G.Tile>, j: Nat, +i: Nat, +n: Nat, +ps: +List<G.Tile>, +os: +List<B.Row>, +s: {Nat.add(j, i) == n : Nat}) -> {B.ring_at(G.rings(qs, i, ps, os), j) == ring_of(List.get(&2, G.Tile, qs, j), ps, os, n) : +List<B.Way>}:
  match qs j:
    case Nil{} j:
      {==}
    case Con{+t, +r} 0n:
      %s : {B.ring_at(G.rings(t <> r, i, ps, os), 0n) == ring_of(Some{t}, ps, os, _) : +List<B.Way>}
      {==}
    case Con{+t, +r} 1n++q:
      rings_get(r, q, 1n+i, n, ps, os, Equal.trans(Nat, Nat.add(q, 1n+i), 1n+Nat.add(q, i), n, A.add_succ(q, i), s))

def tray_get(m: Maybe<&2, G.Tile>, +ps: +List<G.Tile>, +rs: +List<B.Ring>, +r: G.Recipe, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat, +e: {List.get(&2, G.Tile, ps, i) == m : Maybe<&2, G.Tile>}, +f: {B.ring_at(rs, i) == ring_of(m, ps, os, i) : +List<B.Way>}) ->
    {stack_at(plain_at(m, r, tm, ps, on, os, i), i, ps, rs, B.docks_of(G.docks(ps, os))) == full_at(m, True{}, r, tm, ps, on, os, i) : Maybe<&2, G.Part>}:
  match m:
    case None{}:
      {==}
    case Some{+t}:
      +d = {B.dock_at(B.docks_of(G.docks(ps, os)), Some{i}) : B.Dock}
      +p = {plain(t, r, tm, ps, on, os, i) : G.Part}
      %Equal.sym(+List<B.Way>, B.ring_at(rs, i), ways_of(t, ps, os, i), f) : {Some{G.stacked(G.is_tray(ps, Some{i}), p, d, B.pick4(B.four(_), G.rot_at(ps, Some{i})), _)} == full_at(Some{t}, True{}, r, tm, ps, on, os, i) : Maybe<&2, G.Part>}
      %Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, i), Some{t}, e) : {Some{G.stacked(G.tray_tile(_), p, d, B.pick4(B.four(ways_of(t, ps, os, i)), G.rot_get(_)), ways_of(t, ps, os, i))} == full_at(Some{t}, True{}, r, tm, ps, on, os, i) : Maybe<&2, G.Part>}
      {==}

def no_tray(m: Maybe<&2, G.Tile>, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat) -> {plain_at(m, r, tm, ps, on, os, i) == full_at(m, False{}, r, tm, ps, on, os, i) : Maybe<&2, G.Part>}:
  match m:
    case None{}:
      {==}
    case Some{+t}:
      {==}

def trays_get(any: Bool, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat) ->
    {List.get(&2, G.Part, G.trays(any, G.parts(ps, 0n, r, ps, tm, on, os), ps, os), i) == full_at(List.get(&2, G.Tile, ps, i), any, r, tm, ps, on, os, i) : Maybe<&2, G.Part>}:
  match any:
    case False{}:
      Equal.trans(Maybe<&2, G.Part>, List.get(&2, G.Part, G.parts(ps, 0n, r, ps, tm, on, os), i), plain_at(List.get(&2, G.Tile, ps, i), r, tm, ps, on, os, i), full_at(List.get(&2, G.Tile, ps, i), False{}, r, tm, ps, on, os, i),
        parts_get(ps, i, 0n, i, r, tm, ps, on, os, A.add_zero(i)), no_tray(List.get(&2, G.Tile, ps, i), r, tm, ps, on, os, i))
    case True{}:
      +rs = {G.rings(ps, 0n, ps, os) : +List<B.Ring>}
      +ds = {B.docks_of(G.docks(ps, os)) : +List<B.Dock>}
      +xs = {G.parts(ps, 0n, r, ps, tm, on, os) : +List<G.Part>}
      +m = {List.get(&2, G.Tile, ps, i) : Maybe<&2, G.Tile>}
      Equal.trans(Maybe<&2, G.Part>, List.get(&2, G.Part, G.stacks(xs, 0n, ps, rs, ds), i), stack_at(List.get(&2, G.Part, xs, i), i, ps, rs, ds), full_at(m, True{}, r, tm, ps, on, os, i), stacks_get(xs, i, 0n, i, ps, rs, ds, A.add_zero(i)),
        (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, xs, i), plain_at(m, r, tm, ps, on, os, i), parts_get(ps, i, 0n, i, r, tm, ps, on, os, A.add_zero(i))) : {stack_at(_, i, ps, rs, ds) == full_at(m, True{}, r, tm, ps, on, os, i) : Maybe<&2, G.Part>};
          tray_get(m, ps, rs, r, tm, on, os, i, {==}, rings_get(ps, i, 0n, i, ps, os, A.add_zero(i)))))

# THE PART AT EACH PLACE.
law part_get:
  for +r: G.Recipe
  for +ps: +List<G.Tile>
  for +tm: M.Timing
  for +on: +List<Bool>
  for +os: +List<B.Row>
  for +i: Nat
  {List.get(&2, G.Part, V.plant_parts(r, ps, tm, on, os), i) == full_at(List.get(&2, G.Tile, ps, i), G.has_tray(ps), r, tm, ps, on, os, i) : Maybe<&2, G.Part>}

def part_get(r, ps, tm, on, os, i):
  trays_get(G.has_tray(ps), r, ps, tm, on, os, i)

# ---- What it hands to ----

def tray_other(b: G.Block, y: Yes(G.stack_block(b))) -> Yes(Bool.and(L.is_port(b), Bool.and(Bool.not(is_belt(b)), Bool.not(is_span(b))))):
  match b:
    case G.Plastanium{}:
      {==}
    case G.Factory{+mk}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Factory{mk}), Bool.and(Bool.not(is_belt(G.Factory{mk})), Bool.not(is_span(G.Factory{mk}))))), M.clash(y))
    case G.Unloader{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Unloader{}), Bool.and(Bool.not(is_belt(G.Unloader{})), Bool.not(is_span(G.Unloader{}))))), M.clash(y))
    case G.Junction{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Junction{}), Bool.and(Bool.not(is_belt(G.Junction{})), Bool.not(is_span(G.Junction{}))))), M.clash(y))
    case G.Sorter{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Sorter{}), Bool.and(Bool.not(is_belt(G.Sorter{})), Bool.not(is_span(G.Sorter{}))))), M.clash(y))
    case G.Inverted{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Inverted{}), Bool.and(Bool.not(is_belt(G.Inverted{})), Bool.not(is_span(G.Inverted{}))))), M.clash(y))
    case G.Overflow{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Overflow{}), Bool.and(Bool.not(is_belt(G.Overflow{})), Bool.not(is_span(G.Overflow{}))))), M.clash(y))
    case G.Underflow{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Underflow{}), Bool.and(Bool.not(is_belt(G.Underflow{})), Bool.not(is_span(G.Underflow{}))))), M.clash(y))
    case G.Bridge{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Bridge{}), Bool.and(Bool.not(is_belt(G.Bridge{})), Bool.not(is_span(G.Bridge{}))))), M.clash(y))
    case G.Phase{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Phase{}), Bool.and(Bool.not(is_belt(G.Phase{})), Bool.not(is_span(G.Phase{}))))), M.clash(y))
    case G.Conveyor{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Conveyor{}), Bool.and(Bool.not(is_belt(G.Conveyor{})), Bool.not(is_span(G.Conveyor{}))))), M.clash(y))
    case G.Titanium{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Titanium{}), Bool.and(Bool.not(is_belt(G.Titanium{})), Bool.not(is_span(G.Titanium{}))))), M.clash(y))
    case G.Armored{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Armored{}), Bool.and(Bool.not(is_belt(G.Armored{})), Bool.not(is_span(G.Armored{}))))), M.clash(y))
    case G.Router{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Router{}), Bool.and(Bool.not(is_belt(G.Router{})), Bool.not(is_span(G.Router{}))))), M.clash(y))
    case G.Distributor{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Distributor{}), Bool.and(Bool.not(is_belt(G.Distributor{})), Bool.not(is_span(G.Distributor{}))))), M.clash(y))
    case G.Node{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Node{}), Bool.and(Bool.not(is_belt(G.Node{})), Bool.not(is_span(G.Node{}))))), M.clash(y))
    case G.Large{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Large{}), Bool.and(Bool.not(is_belt(G.Large{})), Bool.not(is_span(G.Large{}))))), M.clash(y))
    case G.Driver{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Driver{}), Bool.and(Bool.not(is_belt(G.Driver{})), Bool.not(is_span(G.Driver{}))))), M.clash(y))
    case G.Void{}:
      Empty.absurd(Yes(Bool.and(L.is_port(G.Void{}), Bool.and(Bool.not(is_belt(G.Void{})), Bool.not(is_span(G.Void{}))))), M.clash(y))

def tray_misses(p: Bool, b: Bool, s: Bool, +m: Bool, +x: Bool, +w: Bool, o: Yes(Bool.and(p, Bool.and(Bool.not(b), Bool.not(s)))), y: Yes(Bool.or(Bool.or(Bool.not(p), m), Bool.or(Bool.and(b, x), Bool.and(s, w))))) -> Yes(m):
  match p b s:
    case True{} False{} False{}:
      F.only_off(m, y)
    case True{} True{} s:
      Empty.absurd(Yes(m), M.clash(o))
    case True{} False{} True{}:
      Empty.absurd(Yes(m), M.clash(o))
    case False{} b s:
      Empty.absurd(Yes(m), M.clash(o))

def tray_of(t: G.Tile, y: Yes(G.tray_tile(Some{t}))) -> Yes(G.stack_block(G.block_of(t))):
  match t:
    case G.Tile{b, x, y1, rot, item, to, links}:
      y

def tray_one(+t: G.Tile, +os: +List<B.Row>, +ps: +List<G.Tile>, +i: Nat, +k: Nat, +tk: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{tk} : Maybe<&2, G.Tile>}, +o: Yes(one(t, ps, k, tk)), y: Yes(G.tray_tile(Some{t}))) -> Yes(F.off_ways(ways_of(t, ps, os, i), k)):
  +b = {G.block_of(t) : G.Block}
  ways_off(t, tk, os, i, ps, k, e, tray_misses(L.is_port(b), is_belt(b), is_span(b), V.misses(t, tk), Bool.not(rot_is(G.touching(t, tk), G.rot_of(t))), some_way(G.link_way(ps, t)), tray_other(b, tray_of(t, y)),
    R.and_r(V.way_ok(G.link_way(ps, t), k), Bool.or(V.off_tile(t, tk), Bool.or(points_off(t, tk), linked(t, ps))), o)))

# THE TILE t AT i HANDS NOTHING TO k.
def part_one(+any: Bool, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat, +k: Nat, +tk: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{tk} : Maybe<&2, G.Tile>}, +o: Yes(one(t, ps, k, tk))) -> Yes(F.avoids(full(any, t, r, tm, ps, on, os, i), k)):
  V.stacked_ok(Bool.and(any, G.tray_tile(Some{t})), plain(t, r, tm, ps, on, os, i), B.dock_at(B.docks_of(G.docks(ps, os)), Some{i}), G.rot_get(Some{t}), ways_of(t, ps, os, i), k,
    plain_one(t, r, tm, ps, on, os, i, k, tk, e, o), y => tray_one(t, os, ps, i, k, tk, e, o, R.and_r(any, G.tray_tile(Some{t}), y)))
