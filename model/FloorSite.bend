import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorKind.bend as K
import ./FloorRoom.bend as R
import ./FloorStill.bend as F
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./FloorNeed.bend as N
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# From the plant (FloorNeed) to the blocks that are placed: a machine that no
# carrying block touches, in the print or outside, is one that nothing hands to.
# So the machines that may work are at most those beside a carrying block.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Blocks ----

def is_fac(b: G.Block) -> Bool:
  match b:
    case G.Factory{mk}:
      True{}
    case o:
      False{}

def tile_fac(t: G.Tile) -> Bool:
  is_fac(G.block_of(t))

# p doesn't touch q.
def misses(p: G.Tile, q: G.Tile) -> Bool:
  Bool.not(B.is_side(G.touching(p, q)))

def misses_at(p: G.Tile, q: Maybe<&2, G.Tile>) -> Bool:
  match q:
    case None{}:
      True{}
    case Some{t}:
      misses(p, t)

# q carries nothing, or doesn't touch t.
def off_tile(+q: G.Tile, +t: G.Tile) -> Bool:
  Bool.or(Bool.not(L.is_port(G.block_of(q))), misses(q, t))

# No carrying block among qs touches t.
def clear(qs: +List<G.Tile>, +t: G.Tile) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      Bool.and(off_tile(q, t), clear(r, t))

# ---- Neighbours ----

def way_ok(w: Maybe<&2, B.Way>, +k: Nat) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{B.Way{j, d}}:
      F.off(k, Some{j})

def way_off(side: Maybe<&2, Game.Rot>, +j: Nat, +rest: +List<B.Way>, +k: Nat, a: Yes(Bool.or(Bool.not(B.is_side(side)), F.off(k, Some{j}))), +y: Yes(F.off_ways(rest, k))) -> Yes(F.off_ways(B.way_if(side, j, rest), k)):
  match side:
    case None{}:
      y
    case Some{d}:
      R.and_i(F.off(k, Some{j}), F.off_ways(rest, k), a, y)

# j is past k.
def later(+j: Nat, +k: Nat, +l: Yes(Nat.is_lt(k, j))) -> Yes(F.off(k, Some{j})):
  T.not_i(Nat.is_eq(j, k), e => A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(k, k), True{}, Equal.sym(Bool, Nat.is_lt(k, k), False{}, A.lt_irrefl(k)),
    (%A.eq_of_is_eq(j, k, e) : Yes(Nat.is_lt(k, _)); l))))

# j is before k.
def sooner(+i: Nat, +j: Nat) -> Yes(F.off(1n+Nat.add(i, j), Some{j})):
  +k = {1n+Nat.add(i, j) : Nat}
  T.not_i(Nat.is_eq(j, k), e => A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(j, j), True{}, Equal.sym(Bool, Nat.is_lt(j, j), False{}, A.lt_irrefl(j)),
    (%Equal.sym(Nat, j, k, A.eq_of_is_eq(j, k, e)) : Yes(Nat.is_lt(j, _)); A.le_lt_trans(j, Nat.add(i, j), k, A.le_add_l(i, j), A.lt_succ(Nat.add(i, j)))))))

def near_past(qs: +List<G.Tile>, +j: Nat, +p: G.Tile, +k: Nat, +l: Yes(Nat.is_lt(k, j))) -> Yes(F.off_ways(G.near(qs, j, p), k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      way_off(G.touching(p, q), j, G.near(r, 1n+j, p), k, T.or_r(misses(p, q), F.off(k, Some{j}), later(j, k, l)),
        near_past(r, 1n+j, p, k, A.lt_trans(k, j, 1n+j, l, A.lt_succ(j))))

def near_off(qs: +List<G.Tile>, +j: Nat, k2: Nat, +p: G.Tile, +u: Yes(misses_at(p, List.get(&2, G.Tile, qs, k2)))) -> Yes(F.off_ways(G.near(qs, j, p), Nat.add(k2, j))):
  match qs k2:
    case Nil{} k2:
      {==}
    case Con{+q, +r} 0n:
      way_off(G.touching(p, q), j, G.near(r, 1n+j, p), j, T.or_l(misses(p, q), F.off(j, Some{j}), u), near_past(r, 1n+j, p, j, A.lt_succ(j)))
    case Con{+q, +r} 1n++i:
      way_off(G.touching(p, q), j, G.near(r, 1n+j, p), 1n+Nat.add(i, j), T.or_r(misses(p, q), F.off(1n+Nat.add(i, j), Some{j}), sooner(i, j)),
        (%A.add_succ(i, j) : Yes(F.off_ways(G.near(r, 1n+j, p), _)); near_off(r, 1n+j, i, p, u)))

def nth_off(ws: +List<B.Way>, n: Nat, +k: Nat, +y: Yes(F.off_ways(ws, k))) -> Yes(way_ok(B.nth(ws, n), k)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      R.and_l(F.off(k, Some{j}), True{}, y)
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_l(F.off(k, Some{j}), F.off_ways(B.Way{j2, d2} <> r, k), y)
        case 1n+p:
          nth_off(B.Way{j2, d2} <> r, p, k, R.and_r(F.off(k, Some{j}), F.off_ways(B.Way{j2, d2} <> r, k), y))

def drop_off(ws: +List<B.Way>, n: Nat, +k: Nat, +y: Yes(F.off_ways(ws, k))) -> Yes(F.off_ways(B.drop(ws, n), k)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      {==}
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_r(F.off(k, Some{j}), F.off_ways(B.Way{j2, d2} <> r, k), y)
        case 1n++p:
          R.and_i(F.off(k, Some{j}), F.off_ways(B.drop(B.Way{j2, d2} <> r, p), k), R.and_l(F.off(k, Some{j}), F.off_ways(B.Way{j2, d2} <> r, k), y),
            drop_off(B.Way{j2, d2} <> r, p, k, R.and_r(F.off(k, Some{j}), F.off_ways(B.Way{j2, d2} <> r, k), y)))

def cons_off(w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +k: Nat, a: Yes(way_ok(w, k)), +y: Yes(F.off_ways(ws, k))) -> Yes(F.off_ways(B.cons_way(w, ws), k)):
  match w:
    case None{}:
      y
    case Some{B.Way{+j, d}}:
      R.and_i(F.off(k, Some{j}), F.off_ways(ws, k), a, y)

def permute_off(cs: +List<Nat>, +ws: +List<B.Way>, +k: Nat, +y: Yes(F.off_ways(ws, k))) -> Yes(F.off_ways(B.permute(cs, ws), k)):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      cons_off(B.nth(ws, c), B.permute(r, B.drop(ws, c)), k, nth_off(ws, c, k, y), permute_off(r, B.drop(ws, c), k, drop_off(ws, c, k, y)))

def set4_off(f: B.Four, d: Game.Rot, +j: Nat, +k: Nat, +a: Yes(F.off(k, Some{j})), +y: Yes(F.off_four(f, k))) -> Yes(F.off_four(B.set4(f, d, j), k)):
  match f d:
    case B.Four{+e, +n, +w, +s} Game.East{}:
      +x = {Bool.and(F.off(k, e), F.off(k, n)) : Bool}
      +z = {Bool.and(F.off(k, w), F.off(k, s)) : Bool}
      R.and_i(Bool.and(F.off(k, Some{j}), F.off(k, n)), z, R.and_i(F.off(k, Some{j}), F.off(k, n), a, R.and_r(F.off(k, e), F.off(k, n), R.and_l(x, z, y))), R.and_r(x, z, y))
    case B.Four{+e, +n, +w, +s} Game.North{}:
      +x = {Bool.and(F.off(k, e), F.off(k, n)) : Bool}
      +z = {Bool.and(F.off(k, w), F.off(k, s)) : Bool}
      R.and_i(Bool.and(F.off(k, e), F.off(k, Some{j})), z, R.and_i(F.off(k, e), F.off(k, Some{j}), R.and_l(F.off(k, e), F.off(k, n), R.and_l(x, z, y)), a), R.and_r(x, z, y))
    case B.Four{+e, +n, +w, +s} Game.West{}:
      +x = {Bool.and(F.off(k, e), F.off(k, n)) : Bool}
      +z = {Bool.and(F.off(k, w), F.off(k, s)) : Bool}
      R.and_i(x, Bool.and(F.off(k, Some{j}), F.off(k, s)), R.and_l(x, z, y), R.and_i(F.off(k, Some{j}), F.off(k, s), a, R.and_r(F.off(k, w), F.off(k, s), R.and_r(x, z, y))))
    case B.Four{+e, +n, +w, +s} Game.South{}:
      +x = {Bool.and(F.off(k, e), F.off(k, n)) : Bool}
      +z = {Bool.and(F.off(k, w), F.off(k, s)) : Bool}
      R.and_i(x, Bool.and(F.off(k, w), F.off(k, Some{j})), R.and_l(x, z, y), R.and_i(F.off(k, w), F.off(k, Some{j}), R.and_l(F.off(k, w), F.off(k, s), R.and_r(x, z, y)), a))

def four_off(ws: +List<B.Way>, +k: Nat, +y: Yes(F.off_ways(ws, k))) -> Yes(F.off_four(B.four(ws), k)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, +r}:
      set4_off(B.four(r), d, j, k, R.and_l(F.off(k, Some{j}), F.off_ways(r, k), y), four_off(r, k, R.and_r(F.off(k, Some{j}), F.off_ways(r, k), y)))

# ---- Finding a building ----

# The building found isn't the one numbered k, or is a machine.
def spot_ok(s: Maybe<&2, G.Spot>, +k: Nat) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{G.Spot{j, q}}:
      Bool.or(F.off(k, Some{j}), tile_fac(q))

def fac_at(m: Maybe<&2, G.Tile>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{t}:
      tile_fac(t)

def hit_ok(yes: Bool, +j: Nat, +t: G.Tile, f: Unit -> Maybe<&2, G.Spot>, +k: Nat, a: Yes(Bool.or(F.off(k, Some{j}), tile_fac(t))), b: Yes(spot_ok(f(Unit{}), k))) -> Yes(spot_ok(G.hit(yes, j, t, f), k)):
  match yes:
    case True{}:
      a
    case False{}:
      b

def find_past(ts: +List<G.Tile>, +j: Nat, +x: Nat, +y: Nat, +k: Nat, +l: Yes(Nat.is_lt(k, j))) -> Yes(spot_ok(G.find(ts, j, x, y), k)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      hit_ok(G.covers(t, x, y), j, t, u => G.find(r, 1n+j, x, y), k, T.or_l(F.off(k, Some{j}), tile_fac(t), later(j, k, l)),
        find_past(r, 1n+j, x, y, k, A.lt_trans(k, j, 1n+j, l, A.lt_succ(j))))

def find_ok(ts: +List<G.Tile>, +j: Nat, k2: Nat, +x: Nat, +y: Nat, +u: Yes(fac_at(List.get(&2, G.Tile, ts, k2)))) -> Yes(spot_ok(G.find(ts, j, x, y), Nat.add(k2, j))):
  match ts k2:
    case Nil{} k2:
      {==}
    case Con{+t, +r} 0n:
      hit_ok(G.covers(t, x, y), j, t, z => G.find(r, 1n+j, x, y), j, T.or_r(F.off(j, Some{j}), tile_fac(t), u), find_past(r, 1n+j, x, y, j, A.lt_succ(j)))
    case Con{+t, +r} 1n++i:
      hit_ok(G.covers(t, x, y), j, t, z => G.find(r, 1n+j, x, y), 1n+Nat.add(i, j), T.or_l(F.off(1n+Nat.add(i, j), Some{j}), tile_fac(t), sooner(i, j)),
        (%A.add_succ(i, j) : Yes(spot_ok(G.find(r, 1n+j, x, y), _)); find_ok(r, 1n+j, i, x, y, u)))

# ---- Links ----

def span_fac(a: G.Block, b: G.Block, y: Yes(is_fac(b))) -> Yes(Bool.not(G.same_span(a, b))):
  match a:
    case G.Factory{mk}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      match b:
        case G.Factory{mk}:
          {==}
        case G.Node{}:
          {==}
        case G.Large{}:
          {==}
        case G.Conveyor{}:
          {==}
        case G.Titanium{}:
          {==}
        case G.Armored{}:
          {==}
        case G.Plastanium{}:
          {==}
        case G.Junction{}:
          {==}
        case G.Bridge{}:
          Empty.absurd(Yes(False{}), M.clash(y))
        case G.Phase{}:
          {==}
        case G.Sorter{}:
          {==}
        case G.Inverted{}:
          {==}
        case G.Router{}:
          {==}
        case G.Distributor{}:
          {==}
        case G.Overflow{}:
          {==}
        case G.Underflow{}:
          {==}
        case G.Unloader{}:
          {==}
        case G.Driver{}:
          {==}
        case G.Void{}:
          {==}
    case G.Phase{}:
      match b:
        case G.Factory{mk}:
          {==}
        case G.Node{}:
          {==}
        case G.Large{}:
          {==}
        case G.Conveyor{}:
          {==}
        case G.Titanium{}:
          {==}
        case G.Armored{}:
          {==}
        case G.Plastanium{}:
          {==}
        case G.Junction{}:
          {==}
        case G.Bridge{}:
          {==}
        case G.Phase{}:
          Empty.absurd(Yes(False{}), M.clash(y))
        case G.Sorter{}:
          {==}
        case G.Inverted{}:
          {==}
        case G.Router{}:
          {==}
        case G.Distributor{}:
          {==}
        case G.Overflow{}:
          {==}
        case G.Underflow{}:
          {==}
        case G.Unloader{}:
          {==}
        case G.Driver{}:
          {==}
        case G.Void{}:
          {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def not_both(-c: Type, a: Bool, y: Yes(a), n: Yes(Bool.not(a))) -> c:
  match a:
    case True{}:
      Empty.absurd(c, M.clash(n))
    case False{}:
      Empty.absurd(c, M.clash(y))

def way_or_ok(yes: Bool, +j: Nat, +d: Game.Rot, +k: Nat, a: Yes(Bool.or(Bool.not(yes), F.off(k, Some{j})))) -> Yes(way_ok(B.way_or(yes, B.Way{j, d}), k)):
  match yes:
    case True{}:
      a
    case False{}:
      {==}

def not_and(a: Bool, b: Bool, n: Yes(Bool.not(a))) -> Yes(Bool.not(Bool.and(a, b))):
  match a:
    case True{}:
      Empty.absurd(Yes(Bool.not(b)), M.clash(n))
    case False{}:
      {==}

def link_hit_ok(s: Maybe<&2, G.Spot>, +b: G.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +k: Nat, +o: Yes(spot_ok(s, k))) -> Yes(way_ok(G.link_hit(s, b, x, y, tx, ty), k)):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+j, G.Tile{+qb, +qx, +qy, qrot, qitem, +qto, qlinks}}}:
      +more = {Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) &&
        ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), G.reach(b)) &&
        (Nat.is_le(B.dist(y, ty), G.reach(b)) && Bool.not(B.points_at(qto, x, y)))))) : Bool}
      +yes = {Bool.and(G.same_span(b, qb), more) : Bool}
      way_or_ok(yes, j, B.link_dir(x, y, tx, ty), k,
        T.either(F.off(k, Some{j}), is_fac(qb), Yes(Bool.or(Bool.not(yes), F.off(k, Some{j}))), o,
          a => T.or_r(Bool.not(yes), F.off(k, Some{j}), a),
          c => T.or_l(Bool.not(yes), F.off(k, Some{j}), not_and(G.same_span(b, qb), more, span_fac(b, qb, c)))))

def link_ok(+ps: +List<G.Tile>, t: G.Tile, +k: Nat, +u: Yes(fac_at(List.get(&2, G.Tile, ps, k)))) -> Yes(way_ok(G.link_way(ps, t), k)):
  match t:
    case G.Tile{+b, +x, +y, rot, item, to, links}:
      match to:
        case None{}:
          {==}
        case Some{Game.Link{+tx, +ty}}:
          link_hit_ok(G.find(ps, 0n, tx, ty), b, x, y, tx, ty, k, (%A.add_zero(k) : Yes(spot_ok(G.find(ps, 0n, tx, ty), _)); find_ok(ps, 0n, k, tx, ty, u)))

def off_link_ok(to: Maybe<&2, B.Way>, +ws: +List<B.Way>, +k: Nat, a: Yes(way_ok(to, k)), y: Yes(F.off_ways(ws, k))) -> Yes(F.off_link(to, ws, k)):
  match to:
    case None{}:
      y
    case Some{B.Way{j, d}}:
      a

# ---- The parts ----

def oven_ok(tm: M.Timing, +mk: G.Maker, +on: Bool, +ws: +List<B.Way>, +k: Nat) -> Yes(F.avoids(G.oven(tm, mk, on, ws), k)):
  match tm:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def lifter_ok(tm: M.Timing, +it: Maybe<&2, Nat>, +r: G.Recipe, +k: Nat) -> Yes(F.avoids(G.lifter_part(tm, it, r), k)):
  match tm:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part_ok(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: Nat,
  +u: Yes(fac_at(List.get(&2, G.Tile, ps, k))), +y: Yes(Bool.or(Bool.not(L.is_port(b)), F.off_ways(ws, k)))) -> Yes(F.avoids(G.part_of(b, rot, it, t, r, tm, ps, i, on, ws), k)):
  match b:
    case G.Factory{+mk}:
      oven_ok(tm, mk, on, ws, k)
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      F.off_pick(B.four(ws), rot, k, four_off(ws, k, y))
    case G.Titanium{}:
      F.off_pick(B.four(ws), rot, k, four_off(ws, k, y))
    case G.Armored{}:
      F.off_pick(B.four(ws), rot, k, four_off(ws, k, y))
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      four_off(ws, k, y)
    case G.Bridge{}:
      off_link_ok(G.link_way(ps, t), ws, k, link_ok(ps, t, k, u), y)
    case G.Phase{}:
      off_link_ok(G.link_way(ps, t), ws, k, link_ok(ps, t, k, u), y)
    case G.Sorter{}:
      four_off(ws, k, y)
    case G.Inverted{}:
      four_off(ws, k, y)
    case G.Router{}:
      y
    case G.Distributor{}:
      y
    case G.Overflow{}:
      four_off(ws, k, y)
    case G.Underflow{}:
      four_off(ws, k, y)
    case G.Unloader{}:
      lifter_ok(tm, it, r, k)
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

# What the ways of a block come to: all but a carrying block's may lead to k.
def ways_ok(+t: G.Tile, +q: G.Tile, +cs: +List<Nat>, +ps: +List<G.Tile>, +k: Nat, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +o: Yes(off_tile(t, q))) ->
    Yes(Bool.or(Bool.not(L.is_port(G.block_of(t))), F.off_ways(B.permute(cs, G.near(ps, 0n, t)), k))):
  +g = {F.off_ways(B.permute(cs, G.near(ps, 0n, t)), k) : Bool}
  T.either(Bool.not(L.is_port(G.block_of(t))), misses(t, q), Yes(Bool.or(Bool.not(L.is_port(G.block_of(t))), g)), o,
    a => T.or_l(Bool.not(L.is_port(G.block_of(t))), g, a),
    +c => T.or_r(Bool.not(L.is_port(G.block_of(t))), g, permute_off(cs, G.near(ps, 0n, t), k,
      (%A.add_zero(k) : Yes(F.off_ways(G.near(ps, 0n, t), _)); near_off(ps, 0n, k, t, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{q}, e) : Yes(misses_at(t, _)); c))))))

def at_fac(+ps: +List<G.Tile>, +k: Nat, +q: G.Tile, e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, f: Yes(tile_fac(q))) -> Yes(fac_at(List.get(&2, G.Tile, ps, k))):
  %Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{q}, e) : Yes(fac_at(_))
  f

# q: the machine at place k.
def parts_ok(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +k: Nat, +q: G.Tile,
  +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +f: Yes(tile_fac(q)), +c: Yes(clear(qs, q))) -> Yes(F.lone(G.parts(qs, i, r, ps, tm, on, os), k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      R.and_i(F.avoids(G.part_of(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ws), k), F.lone(G.parts(rest, 1n+i, r, ps, tm, on, os), k),
        part_ok(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ws, k, at_fac(ps, k, q, e, f), ways_ok(t, q, B.row_at(os, i), ps, k, e, R.and_l(off_tile(t, q), clear(rest, q), c))),
        parts_ok(rest, 1n+i, r, ps, tm, on, os, k, q, e, f, R.and_r(off_tile(t, q), clear(rest, q), c)))

# ---- Plastanium conveyors ----

def tray_port(b: G.Block, y: Yes(G.stack_block(b))) -> Yes(L.is_port(b)):
  match b:
    case G.Factory{mk}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case G.Node{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case G.Large{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      Empty.absurd(Yes(False{}), M.clash(y))

def tray_at_port(t: G.Tile, y: Yes(G.tray_tile(Some{t}))) -> Yes(L.is_port(G.block_of(t))):
  match t:
    case G.Tile{b, x, y1, rot, item, to, links}:
      tray_port(b, y)

def ring_ok(qs: +List<G.Tile>, j: Nat, +i: Nat, +ps: +List<G.Tile>, +os: +List<B.Row>, +k: Nat, +q: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +c: Yes(clear(qs, q)),
  +y: Yes(G.tray_tile(List.get(&2, G.Tile, qs, j)))) -> Yes(F.off_ways(B.ring_at(G.rings(qs, i, ps, os), j), k)):
  match qs j:
    case Nil{} j:
      {==}
    case Con{+t, +r} 0n:
      T.or_no(Bool.not(L.is_port(G.block_of(t))), F.off_ways(B.permute(B.row_at(os, i), G.near(ps, 0n, t)), k),
        ways_ok(t, q, B.row_at(os, i), ps, k, e, R.and_l(off_tile(t, q), clear(r, q), c)), T.twice_not(L.is_port(G.block_of(t)), tray_at_port(t, y)))
    case Con{+t, +r} 1n+p:
      ring_ok(r, p, 1n+i, ps, os, k, q, e, R.and_r(off_tile(t, q), clear(r, q), c), y)

def stacked_ok(tray: Bool, +p: G.Part, +dock: B.Dock, +rot: Game.Rot, +ws: +List<B.Way>, +k: Nat, a: Yes(F.avoids(p, k)), f: Yes(tray) -> Yes(F.off_ways(ws, k))) ->
    Yes(F.avoids(G.stacked(tray, p, dock, B.pick4(B.four(ws), rot), ws), k)):
  match tray:
    case True{}:
      +o = {f({==}) : Yes(F.off_ways(ws, k))}
      R.and_i(F.off(k, B.pick4(B.four(ws), rot)), F.off_ways(ws, k), F.off_pick(B.four(ws), rot, k, four_off(ws, k, o)), o)
    case False{}:
      a

def stacks_ok(xs: +List<G.Part>, +i: Nat, +ps: +List<G.Tile>, +os: +List<B.Row>, +ds: +List<B.Dock>, +k: Nat, +q: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +c: Yes(clear(ps, q)),
  +y: Yes(F.lone(xs, k))) -> Yes(F.lone(G.stacks(xs, i, ps, G.rings(ps, 0n, ps, os), ds), k)):
  match xs:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +ws = {B.ring_at(G.rings(ps, 0n, ps, os), i) : +List<B.Way>}
      +tray = {G.is_tray(ps, Some{i}) : Bool}
      R.and_i(F.avoids(G.stacked(tray, p, B.dock_at(ds, Some{i}), B.pick4(B.four(ws), G.rot_at(ps, Some{i})), ws), k), F.lone(G.stacks(r, 1n+i, ps, G.rings(ps, 0n, ps, os), ds), k),
        stacked_ok(tray, p, B.dock_at(ds, Some{i}), G.rot_at(ps, Some{i}), ws, k, R.and_l(F.avoids(p, k), F.lone(r, k), y), z => ring_ok(ps, i, 0n, ps, os, k, q, e, c, z)),
        stacks_ok(r, 1n+i, ps, os, ds, k, q, e, c, R.and_r(F.avoids(p, k), F.lone(r, k), y)))

def trays_ok(any: Bool, +xs: +List<G.Part>, +ps: +List<G.Tile>, +os: +List<B.Row>, +k: Nat, +q: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +c: Yes(clear(ps, q)), +y: Yes(F.lone(xs, k))) ->
    Yes(F.lone(G.trays(any, xs, ps, os), k)):
  match any:
    case False{}:
      y
    case True{}:
      stacks_ok(xs, 0n, ps, os, B.docks_of(G.docks(ps, os)), k, q, e, c, y)

# ---- What the inlets hand to ----

def no_fac(ts: +List<G.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(Bool.not(tile_fac(t)), no_fac(r))

def app(a: +List<G.Tile>, b: +List<G.Tile>) -> +List<G.Tile>:
  List.append(&2, G.Tile, a, b)

def no_fac_app(a: +List<G.Tile>, +b: +List<G.Tile>, +x: Yes(no_fac(a)), +y: Yes(no_fac(b))) -> Yes(no_fac(app(a, b))):
  match a:
    case Nil{}:
      y
    case Con{+t, +r}:
      R.and_i(Bool.not(tile_fac(t)), no_fac(app(r, b)), R.and_l(Bool.not(tile_fac(t)), no_fac(r), x), no_fac_app(r, b, R.and_r(Bool.not(tile_fac(t)), no_fac(r), x), y))

def some_fac(m: Maybe<&2, G.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      tile_fac(t)

def none_there(ts: +List<G.Tile>, k: Nat, +y: Yes(no_fac(ts)), +f: Yes(some_fac(List.get(&2, G.Tile, ts, k)))) -> Empty:
  match ts k:
    case Nil{} k:
      M.clash(f)
    case Con{+t, +r} 0n:
      not_both(Empty, tile_fac(t), f, R.and_l(Bool.not(tile_fac(t)), no_fac(r), y))
    case Con{+t, +r} 1n+j:
      none_there(r, j, R.and_r(Bool.not(tile_fac(t)), no_fac(r), y), f)

# The machines stand among the first blocks, ts.
def app_lt(ts: +List<G.Tile>, +ex: +List<G.Tile>, k: Nat, +y: Yes(no_fac(ex)), +f: Yes(some_fac(List.get(&2, G.Tile, app(ts, ex), k)))) -> Yes(Nat.is_lt(k, G.tlen(ts))):
  match ts k:
    case Nil{} k:
      Empty.absurd(Yes(Nat.is_lt(k, 0n)), none_there(ex, k, y, f))
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+j:
      app_lt(r, ex, j, y, f)

def app_get(ts: +List<G.Tile>, +ex: +List<G.Tile>, k: Nat, f: Yes(some_fac(List.get(&2, G.Tile, app(ts, ex), k)))) -> Yes(fac_at(List.get(&2, G.Tile, ts, k))):
  match ts k:
    case Nil{} k:
      {==}
    case Con{t, r} 0n:
      f
    case Con{t, r} 1n+j:
      app_get(r, ex, j, f)

def entry_of(l: G.Lead) -> Maybe<&2, Nat>:
  match l:
    case G.Lead{item, entry, at, dir, rate}:
      entry

def leads_off(ls: +List<G.Lead>, +k: Nat) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, r}:
      Bool.and(F.off(k, entry_of(l)), leads_off(r, k))

def lead_of(l: G.Led) -> G.Lead:
  match l:
    case G.Led{extra, lead, own}:
      lead

def extra_led(l: G.Led) -> Maybe<&2, G.Tile>:
  match l:
    case G.Led{extra, lead, own}:
      extra

def led_any(e: G.Entry, +s: Maybe<&2, G.Spot>, +k0: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +k: Nat, +a: Yes(F.off(k, G.spot_index(s))), +l: Yes(Nat.is_lt(k, k0))) ->
    Yes(F.off(k, entry_of(lead_of(G.led(e, s, k0, x, y, from, item, rate))))):
  match e:
    case G.Direct{}:
      a
    case G.Pushed{b}:
      later(k0, k, l)
    case G.Beamed{+b}:
      later(k0, k, l)

def led_ok(s: Maybe<&2, G.Spot>, +k0: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +k: Nat, +a: Yes(spot_ok(s, k)), +l: Yes(Nat.is_lt(k, k0))) ->
    Yes(F.off(k, entry_of(lead_of(G.led(G.entry_kind(s, from, rate), s, k0, x, y, from, item, rate))))):
  match s:
    case None{}:
      later(k0, k, l)
    case Some{G.Spot{+j, G.Tile{qb, +qx, +qy, +rot, +it, +to, +links}}}:
      match qb:
        case G.Factory{+mk}:
          later(k0, k, l)
        case G.Node{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Node{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Node{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Large{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Large{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Large{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Conveyor{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Conveyor{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Conveyor{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Titanium{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Titanium{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Titanium{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Armored{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Armored{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Armored{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Plastanium{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Plastanium{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Plastanium{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Junction{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Junction{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Junction{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Bridge{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Bridge{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Bridge{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Phase{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Phase{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Phase{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Sorter{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Sorter{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Sorter{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Inverted{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Inverted{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Inverted{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Router{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Router{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Router{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Distributor{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Distributor{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Distributor{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Overflow{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Overflow{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Overflow{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Underflow{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Underflow{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Underflow{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Unloader{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Unloader{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Unloader{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Driver{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Driver{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Driver{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)
        case G.Void{}:
          led_any(G.entry_kind(Some{G.Spot{j, G.Tile{G.Void{}, qx, qy, rot, it, to, links}}}, from, rate), Some{G.Spot{j, G.Tile{G.Void{}, qx, qy, rot, it, to, links}}}, k0, x, y, from, item, rate, k, F.only_off(F.off(k, Some{j}), a), l)

def next_lt(l: G.Led, +k0: Nat, +k: Nat, +y: Yes(Nat.is_lt(k, k0))) -> Yes(Nat.is_lt(k, G.next(l, k0))):
  match l:
    case G.Led{None{}, lead, own}:
      y
    case G.Led{Some{t}, lead, own}:
      A.lt_trans(k, k0, 1n+k0, y, A.lt_succ(k0))

def join_off(l: G.Led, k0: Nat, rest: G.Leads, +k: Nat, a: Yes(F.off(k, entry_of(lead_of(l)))), b: Yes(leads_off(G.leads_of(rest), k))) -> Yes(leads_off(G.leads_of(G.join(l, k0, rest)), k)):
  match l rest:
    case G.Led{extra, +lead, own} G.Leads{es, +ls, gs}:
      R.and_i(F.off(k, entry_of(lead)), leads_off(ls, k), a, b)

def leads_ok(ins: +List<G.Inlet>, +ts: +List<G.Tile>, +k0: Nat, +k: Nat, +u: Yes(fac_at(List.get(&2, G.Tile, ts, k))), +l: Yes(Nat.is_lt(k, k0))) -> Yes(leads_off(G.leads_of(G.leads(ins, ts, k0)), k)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +sp = {G.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, G.Spot>}
      +d = {G.led(G.entry_kind(sp, from, rate), sp, k0, 4n+x, 4n+y, from, item, rate) : G.Led}
      join_off(d, k0, G.leads(rest, ts, G.next(d, k0)), k,
        led_ok(sp, k0, 4n+x, 4n+y, from, item, rate, k, (%A.add_zero(k) : Yes(spot_ok(sp, _)); find_ok(ts, 0n, k, 4n+x, 4n+y, u)), l),
        leads_ok(rest, ts, G.next(d, k0), k, u, next_lt(d, k0, k, l)))

def keep_off(yes: Bool, +l: G.Lead, +rest: +List<G.Lead>, +k: Nat, a: Yes(F.off(k, entry_of(l))), +b: Yes(leads_off(rest, k))) -> Yes(leads_off(G.keep(yes, l, rest), k)):
  match yes:
    case True{}:
      R.and_i(F.off(k, entry_of(l)), leads_off(rest, k), a, b)
    case False{}:
      b

def group_off(ls: +List<G.Lead>, +item: Nat, +want: Bool, +k: Nat, +h: Yes(leads_off(ls, k))) -> Yes(leads_off(G.group(ls, item, want), k)):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      keep_off(Bool.not(Bool.xor(Nat.is_eq(G.lead_item(l), item), want)), l, G.group(r, item, want), k, R.and_l(F.off(k, entry_of(l)), leads_off(r, k), h),
        group_off(r, item, want, k, R.and_r(F.off(k, entry_of(l)), leads_off(r, k), h)))

def both_off(a: +List<G.Lead>, +b: +List<G.Lead>, +k: Nat, +x: Yes(leads_off(a, k)), +y: Yes(leads_off(b, k))) -> Yes(leads_off(List.append(&2, G.Lead, a, b), k)):
  match a:
    case Nil{}:
      y
    case Con{+l, +r}:
      R.and_i(F.off(k, entry_of(l)), leads_off(List.append(&2, G.Lead, r, b), k), R.and_l(F.off(k, entry_of(l)), leads_off(r, k), x), both_off(r, b, k, R.and_r(F.off(k, entry_of(l)), leads_off(r, k), x), y))

def feeds_ok(ls: +List<G.Lead>, +j: Nat, +k: Nat, +h: Yes(leads_off(ls, k))) -> Yes(F.off_feeds(G.feeds_of(ls, j), k)):
  match ls:
    case Nil{}:
      {==}
    case Con{G.Lead{item, +entry, at, dir, rate}, +r}:
      R.and_i(F.off(k, entry), F.off_feeds(G.feeds_of(r, 1n+j), k), R.and_l(F.off(k, entry), leads_off(r, k), h), feeds_ok(r, 1n+j, k, R.and_r(F.off(k, entry), leads_off(r, k), h)))

# ---- No machine stands outside ----

def outside_fac(b: G.Block, at: Game.Link, rot: Game.Rot, to: Maybe<&2, Game.Link>, y: Yes(Bool.not(is_fac(b)))) -> Yes(Bool.not(tile_fac(G.outside(b, at, rot, to)))):
  match at:
    case Game.Link{x, y1}:
      y

def entry_fac(e: G.Entry) -> Bool:
  match e:
    case G.Direct{}:
      True{}
    case G.Pushed{b}:
      Bool.not(is_fac(b))
    case G.Beamed{b}:
      Bool.not(is_fac(b))

def belt_entry_ok(al: Bool, b: G.Block, y: Yes(Bool.not(is_fac(b)))) -> Yes(entry_fac(G.belt_entry(al, b))):
  match al:
    case True{}:
      {==}
    case False{}:
      y

def bridge_entry_ok(al: Bool, b: G.Block, y: Yes(Bool.not(is_fac(b)))) -> Yes(entry_fac(G.bridge_entry(al, b))):
  match al:
    case True{}:
      y
    case False{}:
      {==}

def entry_of_ok(b: G.Block, +al: Bool, +bare: Bool, +fast: Bool) -> Yes(entry_fac(G.entry_of(b, al, bare, fast))):
  match b:
    case G.Factory{mk}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      belt_entry_ok(al, G.Conveyor{}, {==})
    case G.Titanium{}:
      belt_entry_ok(al, G.Titanium{}, {==})
    case G.Armored{}:
      belt_entry_ok(al, G.Armored{}, {==})
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      bridge_entry_ok(bare, G.Bridge{}, {==})
    case G.Phase{}:
      bridge_entry_ok(bare || fast, G.Phase{}, {==})
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def entry_kind_ok(s: Maybe<&2, G.Spot>, +from: Game.Rot, +rate: Rate.Rate) -> Yes(entry_fac(G.entry_kind(s, from, rate))):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{k, G.Tile{b, x, y, rot, item, to, links}}}:
      entry_of_ok(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate))

def may_fac(m: Maybe<&2, G.Tile>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{t}:
      Bool.not(tile_fac(t))

def led_fac(e: G.Entry, +s: Maybe<&2, G.Spot>, +k0: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +o: Yes(entry_fac(e))) -> Yes(may_fac(extra_led(G.led(e, s, k0, x, y, from, item, rate)))):
  match e:
    case G.Direct{}:
      {==}
    case G.Pushed{b}:
      outside_fac(b, B.ahead(x, y, from, 1n), B.back(from), None{}, o)
    case G.Beamed{+b}:
      outside_fac(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}, o)

def cons_fac(m: Maybe<&2, G.Tile>, +ts: +List<G.Tile>, a: Yes(may_fac(m)), +b: Yes(no_fac(ts))) -> Yes(no_fac(G.cons_tile(m, ts))):
  match m:
    case None{}:
      b
    case Some{+t}:
      R.and_i(Bool.not(tile_fac(t)), no_fac(ts), a, b)

def join_fac(l: G.Led, k0: Nat, rest: G.Leads, a: Yes(may_fac(extra_led(l))), b: Yes(no_fac(G.extra_of(rest)))) -> Yes(no_fac(G.extra_of(G.join(l, k0, rest)))):
  match l rest:
    case G.Led{extra, lead, own} G.Leads{+es, ls, gs}:
      cons_fac(extra, es, a, b)

def leads_fac(ins: +List<G.Inlet>, +ts: +List<G.Tile>, +k0: Nat) -> Yes(no_fac(G.extra_of(G.leads(ins, ts, k0)))):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +sp = {G.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, G.Spot>}
      +d = {G.led(G.entry_kind(sp, from, rate), sp, k0, 4n+x, 4n+y, from, item, rate) : G.Led}
      join_fac(d, k0, G.leads(rest, ts, G.next(d, k0)), led_fac(G.entry_kind(sp, from, rate), sp, k0, 4n+x, 4n+y, from, item, rate, entry_kind_ok(sp, from, rate)), leads_fac(rest, ts, G.next(d, k0)))

def drain_fac(direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, rest: G.Drains, +a: Yes(no_fac(G.drain_extra(rest))), +b: Yes(no_fac(G.voids_of(rest)))) ->
    M.Both(Yes(no_fac(G.drain_extra(G.drain(direct, x, y, dir, rest)))), Yes(no_fac(G.voids_of(G.drain(direct, x, y, dir, rest))))):
  match direct rest:
    case True{} G.Drains{+es, +vs}:
      (a, R.and_i(Bool.not(tile_fac(G.outside(G.Void{}, B.ahead(x, y, dir, 1n), dir, None{}))), no_fac(vs), outside_fac(G.Void{}, B.ahead(x, y, dir, 1n), dir, None{}, {==}), b))
    case False{} G.Drains{+es, +vs}:
      (R.and_i(Bool.not(tile_fac(G.outside(G.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{}))), no_fac(es), outside_fac(G.Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{}, {==}), a),
        R.and_i(Bool.not(tile_fac(G.outside(G.Void{}, B.ahead(x, y, dir, 2n), dir, None{}))), no_fac(vs), outside_fac(G.Void{}, B.ahead(x, y, dir, 2n), dir, None{}, {==}), b))

def drains_fac(outs: +List<P.Outlet>, +ts: +List<G.Tile>) -> M.Both(Yes(no_fac(G.drain_extra(G.drains(outs, ts)))), Yes(no_fac(G.voids_of(G.drains(outs, ts))))):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      +z = {drains_fac(rest, ts) : M.Both(Yes(no_fac(G.drain_extra(G.drains(rest, ts)))), Yes(no_fac(G.voids_of(G.drains(rest, ts)))))}
      drain_fac(G.faces_out(G.find(ts, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, G.drains(rest, ts),
        M.fst(Yes(no_fac(G.drain_extra(G.drains(rest, ts)))), Yes(no_fac(G.voids_of(G.drains(rest, ts)))), z), M.snd(Yes(no_fac(G.drain_extra(G.drains(rest, ts)))), Yes(no_fac(G.voids_of(G.drains(rest, ts)))), z))

def backs_fac(ls: +List<G.Lead>) -> Yes(no_fac(G.backs(ls))):
  match ls:
    case Nil{}:
      {==}
    case Con{G.Lead{item, entry, +at, +dir, rate}, +r}:
      R.and_i(Bool.not(tile_fac(G.outside(G.Conveyor{}, at, dir, None{}))), no_fac(G.backs(r)), outside_fac(G.Conveyor{}, at, dir, None{}, {==}), backs_fac(r))

# ---- The cells at the start ----

# A machine that makes g, doesn't need it, needs something and has a craft that shows.
def proper(+mk: G.Maker, +g: Nat, +n: Nat) -> Bool:
  Bool.and(Nat.is_eq(G.makes_of(mk), g), F.waits(G.Craft{mk, G.zeros0(n), 0, 0n}, g))

def fac_proper(b: G.Block, +g: Nat, +n: Nat) -> Bool:
  match b:
    case G.Factory{mk}:
      proper(mk, g, n)
    case o:
      True{}

def all_proper(ts: +List<G.Tile>, +g: Nat, +n: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(fac_proper(G.block_of(t), g, n), all_proper(r, g, n))

def partners_off(ws: +List<B.Way>, +used: +List<Nat>, +k: Nat, +y: Yes(F.off_ways(ws, k))) -> Yes(F.off_partners(B.partners(ws, used), k)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, dir}, +r}:
      R.and_i(F.off(k, Some{to}), F.off_partners(B.partners(r, P.tail0(used)), k), R.and_l(F.off(k, Some{to}), F.off_ways(r, k), y), partners_off(r, P.tail0(used), k, R.and_r(F.off(k, Some{to}), F.off_ways(r, k), y)))

def ranks_off(xs: +List<B.Partner>, +all: +List<B.Partner>, +k: Nat, +y: Yes(F.off_partners(xs, k))) -> Yes(F.off_partners(B.ranks.go(xs, all), k)):
  match xs:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, dir, used}, +r}:
      R.and_i(F.off(k, Some{to}), F.off_partners(B.ranks.go(r, all), k), R.and_l(F.off(k, Some{to}), F.off_partners(r, k), y), ranks_off(r, all, k, R.and_r(F.off(k, Some{to}), F.off_partners(r, k), y)))

def flips_fine(rot: Game.Rot, +k: Nat, +g: Nat) -> Yes(F.fine(G.flips_of(rot), k, g)):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def flips_bare(rot: Game.Rot) -> Yes(K.bare(G.flips_of(rot))):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def fresh_fine(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +used: +List<Nat>, +k: Nat, +g: Nat, +n: Nat, +h: Yes(fac_proper(b, g, n)), +y: Yes(Bool.or(Bool.not(L.is_port(b)), F.off_ways(ws, k)))) ->
    Yes(F.fine(G.fresh(b, rot, r, ws, used), k, g)):
  match b:
    case G.Factory{+mk}:
      R.and_l(Nat.is_eq(G.makes_of(mk), g), F.waits(G.Craft{mk, G.zeros0(n), 0, 0n}, g), h)
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      flips_fine(rot, k, g)
    case G.Inverted{}:
      flips_fine(rot, k, g)
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      flips_fine(rot, k, g)
    case G.Underflow{}:
      flips_fine(rot, k, g)
    case G.Unloader{}:
      ranks_off(B.partners(ws, used), B.partners(ws, used), k, partners_off(ws, used, k, y))
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def fresh_bare(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +used: +List<Nat>, y: Yes(Bool.not(is_fac(b)))) -> Yes(K.bare(G.fresh(b, rot, r, ws, used))):
  match b:
    case G.Factory{mk}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      flips_bare(rot)
    case G.Inverted{}:
      flips_bare(rot)
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      flips_bare(rot)
    case G.Underflow{}:
      flips_bare(rot)
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def fresh_waits(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +used: +List<Nat>, +g: Nat, +h: Yes(fac_proper(b, g, G.kinds_of(r))), y: Yes(is_fac(b))) -> Yes(F.waits(G.fresh(b, rot, r, ws, used), g)):
  match b:
    case G.Factory{+mk}:
      R.and_r(Nat.is_eq(G.makes_of(mk), g), F.waits(G.Craft{mk, G.zeros0(G.kinds_of(r)), 0, 0n}, g), h)
    case G.Node{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Node{}, rot, r, ws, used), g)), M.clash(y))
    case G.Large{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Large{}, rot, r, ws, used), g)), M.clash(y))
    case G.Conveyor{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Conveyor{}, rot, r, ws, used), g)), M.clash(y))
    case G.Titanium{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Titanium{}, rot, r, ws, used), g)), M.clash(y))
    case G.Armored{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Armored{}, rot, r, ws, used), g)), M.clash(y))
    case G.Plastanium{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Plastanium{}, rot, r, ws, used), g)), M.clash(y))
    case G.Junction{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Junction{}, rot, r, ws, used), g)), M.clash(y))
    case G.Bridge{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Bridge{}, rot, r, ws, used), g)), M.clash(y))
    case G.Phase{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Phase{}, rot, r, ws, used), g)), M.clash(y))
    case G.Sorter{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Sorter{}, rot, r, ws, used), g)), M.clash(y))
    case G.Inverted{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Inverted{}, rot, r, ws, used), g)), M.clash(y))
    case G.Router{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Router{}, rot, r, ws, used), g)), M.clash(y))
    case G.Distributor{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Distributor{}, rot, r, ws, used), g)), M.clash(y))
    case G.Overflow{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Overflow{}, rot, r, ws, used), g)), M.clash(y))
    case G.Underflow{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Underflow{}, rot, r, ws, used), g)), M.clash(y))
    case G.Unloader{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Unloader{}, rot, r, ws, used), g)), M.clash(y))
    case G.Driver{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Driver{}, rot, r, ws, used), g)), M.clash(y))
    case G.Void{}:
      Empty.absurd(Yes(F.waits(G.fresh(G.Void{}, rot, r, ws, used), g)), M.clash(y))

def cells_fine(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +k: Nat, +g: Nat, +q: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>},
  +c: Yes(clear(qs, q)), +h: Yes(all_proper(qs, g, G.kinds_of(r)))) -> Yes(F.all_fine(G.cells(qs, i, r, ps, os, us), k, g)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      +n = {G.kinds_of(r) : Nat}
      R.and_i(F.fine(G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i)), k, g), F.all_fine(G.cells(rest, 1n+i, r, ps, os, us), k, g),
        fresh_fine(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), k, g, n, R.and_l(fac_proper(G.block_of(t), g, n), all_proper(rest, g, n), h),
          ways_ok(t, q, B.row_at(os, i), ps, k, e, R.and_l(off_tile(t, q), clear(rest, q), c))),
        cells_fine(rest, 1n+i, r, ps, os, us, k, g, q, e, R.and_r(off_tile(t, q), clear(rest, q), c), R.and_r(fac_proper(G.block_of(t), g, n), all_proper(rest, g, n), h)))

def cells_waits(qs: +List<G.Tile>, j: Nat, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +g: Nat, +h: Yes(all_proper(qs, g, G.kinds_of(r))), +f: Yes(some_fac(List.get(&2, G.Tile, qs, j)))) ->
    Yes(F.waits_at(List.get(&2, G.Cell, G.cells(qs, i, r, ps, os, us), j), g)):
  match qs j:
    case Nil{} j:
      f
    case Con{+t, +rest} 0n:
      fresh_waits(G.block_of(t), G.rot_of(t), r, B.permute(B.row_at(os, i), G.near(ps, 0n, t)), B.row_at(us, i), g, R.and_l(fac_proper(G.block_of(t), g, G.kinds_of(r)), all_proper(rest, g, G.kinds_of(r)), h), f)
    case Con{+t, +rest} 1n+p:
      cells_waits(rest, p, 1n+i, r, ps, os, us, g, R.and_r(fac_proper(G.block_of(t), g, G.kinds_of(r)), all_proper(rest, g, G.kinds_of(r)), h), f)

def cells_bare(qs: +List<G.Tile>, j: Nat, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +f: Yes(Bool.not(some_fac(List.get(&2, G.Tile, qs, j))))) ->
    Yes(K.bare_at(List.get(&2, G.Cell, G.cells(qs, i, r, ps, os, us), j))):
  match qs j:
    case Nil{} j:
      {==}
    case Con{+t, +rest} 0n:
      fresh_bare(G.block_of(t), G.rot_of(t), r, B.permute(B.row_at(os, i), G.near(ps, 0n, t)), B.row_at(us, i), f)
    case Con{+t, +rest} 1n+p:
      cells_bare(rest, p, 1n+i, r, ps, os, us, f)

# ---- The count ----

# The machines among qs that some carrying block of ps touches.
def fed_one(+t: G.Tile, +ps: +List<G.Tile>) -> Bool:
  Bool.and(tile_fac(t), Bool.not(clear(ps, t)))

def fed(qs: +List<G.Tile>, +ps: +List<G.Tile>) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(R.bit(fed_one(t, ps)), fed(r, ps))

def tdrop(k: Nat, ts: +List<G.Tile>) -> +List<G.Tile>:
  match k ts:
    case 0n ts:
      ts
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{t, r}:
      tdrop(p, r)

def tdrop_get(k: Nat, ts: +List<G.Tile>, +t: G.Tile, +r: +List<G.Tile>, e: {tdrop(k, ts) == t <> r : +List<G.Tile>}) -> {List.get(&2, G.Tile, ts, k) == Some{t} : Maybe<&2, G.Tile>}:
  match k ts:
    case 0n Nil{}:
      Equal.cong(+List<G.Tile>, Maybe<&2, G.Tile>, z => List.get(&2, G.Tile, z, 0n), Nil{}, t <> r, e)
    case 0n Con{d, q}:
      Equal.cong(+List<G.Tile>, Maybe<&2, G.Tile>, z => List.get(&2, G.Tile, z, 0n), d <> q, t <> r, e)
    case 1n+p Nil{}:
      Equal.cong(+List<G.Tile>, Maybe<&2, G.Tile>, z => List.get(&2, G.Tile, z, 0n), Nil{}, t <> r, e)
    case 1n+p Con{d, q}:
      tdrop_get(p, q, t, r, e)

def ttail(ts: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      r

def tdrop_tail(k: Nat, ts: +List<G.Tile>) -> {tdrop(1n+k, ts) == ttail(tdrop(k, ts)) : +List<G.Tile>}:
  match k ts:
    case 0n Nil{}:
      {==}
    case 0n Con{t, r}:
      {==}
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{t, r}:
      tdrop_tail(p, r)

# What is known of a site: every machine that nothing touches is Lone.
def one_mark(none: Bool, lone: Bool, +c: Bool, y: Yes(Bool.or(none, Bool.or(lone, c)))) -> Yes(Nat.is_le(W.one(W.pick_mark(none, lone)), R.bit(c))):
  match none lone:
    case True{} lone:
      A.zero_le(R.bit(c))
    case False{} True{}:
      A.zero_le(R.bit(c))
    case False{} False{}:
      %Equal.sym(Bool, c, True{}, y) : Yes(Nat.is_le(1n, R.bit(_)))
      {==}

def all_off(ps: +List<G.Tile>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +cs: +List<G.Cell>, +k: Nat, +g: Nat, +a: Yes(F.lone(parts, k)), +b: Yes(F.off_feeds(feeds, k)), +c: Yes(F.all_fine(cs, k, g)), +d: Yes(F.waits_at(List.get(&2, G.Cell, cs, k), g))) ->
    Yes(W.lonely(G.Plant{parts, feeds, 0n}, cs, k, g)):
  R.and_i(Bool.and(F.lone(parts, k), F.off_feeds(feeds, k)), F.good(cs, k, g), R.and_i(F.lone(parts, k), F.off_feeds(feeds, k), a, b),
    R.and_i(F.all_fine(cs, k, g), F.waits_at(List.get(&2, G.Cell, cs, k), g), c, d))

# The feeds of the site, which stand from place z on.
def feeds_at(+ins: +List<G.Inlet>, +ts: +List<G.Tile>, +z: Nat) -> +List<G.Feed>:
  G.feeds_of(G.grouped(G.leads_of(G.leads(ins, ts, G.tlen(ts)))), z)

def feeds_at_ok(+ins: +List<G.Inlet>, +ts: +List<G.Tile>, +ex: +List<G.Tile>, +z: Nat, +k: Nat, +y: Yes(no_fac(ex)), +f: Yes(some_fac(List.get(&2, G.Tile, app(ts, ex), k)))) -> Yes(F.off_feeds(feeds_at(ins, ts, z), k)):
  +ls = {G.leads_of(G.leads(ins, ts, G.tlen(ts))) : +List<G.Lead>}
  +o = {leads_ok(ins, ts, G.tlen(ts), k, app_get(ts, ex, k, f), app_lt(ts, ex, k, y, f)) : Yes(leads_off(ls, k))}
  feeds_ok(G.grouped(ls), z, k, both_off(G.group(ls, G.first_item(ls), True{}), G.group(ls, G.first_item(ls), False{}), k, group_off(ls, G.first_item(ls), True{}, k, o), group_off(ls, G.first_item(ls), False{}, k, o)))

def plant_parts(+r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>) -> +List<G.Part>:
  G.trays(G.has_tray(ps), G.parts(ps, 0n, r, ps, tm, on, os), ps, os)

def judge(fc: Bool, cl: Bool, +r: G.Recipe, +ins: +List<G.Inlet>, +ts: +List<G.Tile>, +ex: +List<G.Tile>, +z: Nat, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +us: +List<B.Row>, +k: Nat, +t: G.Tile, +g: Nat,
  +ef: {tile_fac(t) == fc : Bool}, +ec: {clear(app(ts, ex), t) == cl : Bool}, +e: {List.get(&2, G.Tile, app(ts, ex), k) == Some{t} : Maybe<&2, G.Tile>}, +y: Yes(no_fac(ex)), +h: Yes(all_proper(app(ts, ex), g, G.kinds_of(r)))) ->
    Yes(Bool.or(K.clean(G.cells(app(ts, ex), 0n, r, app(ts, ex), os, us), k),
      Bool.or(W.lonely(G.Plant{plant_parts(r, app(ts, ex), tm, on, os), feeds_at(ins, ts, z), 0n}, G.cells(app(ts, ex), 0n, r, app(ts, ex), os, us), k, g), Bool.and(fc, Bool.not(cl))))):
  match fc cl:
    case False{} cl:
      +ps = {app(ts, ex) : +List<G.Tile>}
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      T.or_l(K.clean(cs, k), Bool.or(W.lonely(G.Plant{plant_parts(r, ps, tm, on, os), feeds_at(ins, ts, z), 0n}, cs, k, g), False{}),
        cells_bare(ps, k, 0n, r, ps, os, us, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{t}, e) : Yes(Bool.not(some_fac(_)));
          (%Equal.sym(Bool, tile_fac(t), False{}, ef) : Yes(Bool.not(_)); {==}))))
    case True{} True{}:
      +ps = {app(ts, ex) : +List<G.Tile>}
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      +f = {(%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{t}, e) : Yes(some_fac(_)); ef) : Yes(some_fac(List.get(&2, G.Tile, ps, k)))}
      T.or_r(K.clean(cs, k), Bool.or(W.lonely(G.Plant{plant_parts(r, ps, tm, on, os), feeds_at(ins, ts, z), 0n}, cs, k, g), False{}),
        T.or_l(W.lonely(G.Plant{plant_parts(r, ps, tm, on, os), feeds_at(ins, ts, z), 0n}, cs, k, g), False{},
          all_off(ps, plant_parts(r, ps, tm, on, os), feeds_at(ins, ts, z), cs, k, g,
            trays_ok(G.has_tray(ps), G.parts(ps, 0n, r, ps, tm, on, os), ps, os, k, t, e, ec, parts_ok(ps, 0n, r, ps, tm, on, os, k, t, e, ef, ec)),
            feeds_at_ok(ins, ts, ex, z, k, y, f), cells_fine(ps, 0n, r, ps, os, us, k, g, t, e, ec, h), cells_waits(ps, k, 0n, r, ps, os, us, g, h, f))))
    case True{} False{}:
      +ps = {app(ts, ex) : +List<G.Tile>}
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      T.or_r(K.clean(cs, k), Bool.or(W.lonely(G.Plant{plant_parts(r, ps, tm, on, os), feeds_at(ins, ts, z), 0n}, cs, k, g), True{}),
        T.or_r(W.lonely(G.Plant{plant_parts(r, ps, tm, on, os), feeds_at(ins, ts, z), 0n}, cs, k, g), True{}, {==}))

def tdrop_next(+k: Nat, +ts: +List<G.Tile>, +t: G.Tile, +r: +List<G.Tile>, e: {tdrop(k, ts) == t <> r : +List<G.Tile>}) -> {tdrop(1n+k, ts) == r : +List<G.Tile>}:
  Equal.trans(+List<G.Tile>, tdrop(1n+k, ts), ttail(tdrop(k, ts)), r, tdrop_tail(k, ts), Equal.cong(+List<G.Tile>, +List<G.Tile>, z => ttail(z), tdrop(k, ts), t <> r, e))

def count_le(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ins: +List<G.Inlet>, +ts: +List<G.Tile>, +ex: +List<G.Tile>, +z: Nat, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +us: +List<B.Row>, +g: Nat,
  +e: {tdrop(i, app(ts, ex)) == qs : +List<G.Tile>}, +y: Yes(no_fac(ex)), +h: Yes(all_proper(app(ts, ex), g, G.kinds_of(r)))) ->
    Yes(Nat.is_le(W.busy(G.cells(qs, i, r, app(ts, ex), os, us), G.Plant{plant_parts(r, app(ts, ex), tm, on, os), feeds_at(ins, ts, z), 0n}, G.cells(app(ts, ex), 0n, r, app(ts, ex), os, us), i, g), fed(qs, app(ts, ex)))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ps = {app(ts, ex) : +List<G.Tile>}
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      +m = {G.Plant{plant_parts(r, ps, tm, on, os), feeds_at(ins, ts, z), 0n} : G.Plant}
      A.add_le_add(W.one(W.mark(m, cs, i, g)), R.bit(fed_one(t, ps)), W.busy(G.cells(rest, 1n+i, r, ps, os, us), m, cs, 1n+i, g), fed(rest, ps),
        one_mark(K.clean(cs, i), W.lonely(m, cs, i, g), fed_one(t, ps), judge(tile_fac(t), clear(ps, t), r, ins, ts, ex, z, tm, on, os, us, i, t, g, {==}, {==}, tdrop_get(i, ps, t, rest, e), y, h)),
        count_le(rest, 1n+i, r, ins, ts, ex, z, tm, on, os, us, g, tdrop_next(i, ps, t, rest, e), y, h))

def bit_none(a: Bool, b: Bool, y: Yes(Bool.not(a))) -> {Nat.add(R.bit(Bool.and(a, b)), 0n) == 0n : Nat}:
  match a:
    case True{}:
      Empty.absurd({Nat.add(R.bit(b), 0n) == 0n : Nat}, M.clash(y))
    case False{}:
      {==}

def fed_none(qs: +List<G.Tile>, +ps: +List<G.Tile>, +y: Yes(no_fac(qs))) -> {fed(qs, ps) == 0n : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, fed(r, ps), 0n, fed_none(r, ps, R.and_r(Bool.not(tile_fac(t)), no_fac(r), y))) : {Nat.add(R.bit(fed_one(t, ps)), _) == 0n : Nat}
      bit_none(tile_fac(t), Bool.not(clear(ps, t)), R.and_l(Bool.not(tile_fac(t)), no_fac(r), y))

def fed_app(a: +List<G.Tile>, +b: +List<G.Tile>, +ps: +List<G.Tile>, +y: Yes(no_fac(b))) -> {fed(app(a, b), ps) == fed(a, ps) : Nat}:
  match a:
    case Nil{}:
      fed_none(b, ps, y)
    case Con{+t, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(R.bit(fed_one(t, ps)), z), fed(app(r, b), ps), fed(r, ps), fed_app(r, b, ps, y))

# ---- The recipe's machines ----

def makers_ok(ks: +List<G.Maker>, +g: Nat, +n: Nat) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{+k, r}:
      Bool.and(proper(k, g, n), makers_ok(r, g, n))

# Every machine of the recipe makes what is wanted, doesn't need it and needs
# something else. True for each recipe in GenRecipes, by {==}.
def one_step(+r: G.Recipe) -> Bool:
  makers_ok(G.makers_of(r), G.goal_of(r), G.kinds_of(r))

def nats_sound(xs: +List<Nat>, ys: +List<Nat>, +y: Yes(L.same_nats(xs, ys))) -> {xs == ys : +List<Nat>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{b, s}:
      Empty.absurd({Nil{} == b <> s : +List<Nat>}, M.clash(y))
    case Con{a, r} Nil{}:
      Empty.absurd({a <> r == Nil{} : +List<Nat>}, M.clash(y))
    case Con{+a, +r} Con{+b, +s}:
      %A.eq_of_is_eq(a, b, M.left(Nat.is_eq(a, b), L.same_nats(r, s), y)) : {a <> r == _ <> s : +List<Nat>}
      %nats_sound(r, s, M.right(Nat.is_eq(a, b), L.same_nats(r, s), y)) : {a <> r == a <> _ : +List<Nat>}
      {==}

def bool_sound(a: Bool, b: Bool, y: Yes(Bool.not(Bool.xor(a, b)))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(y))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(y))
    case False{} False{}:
      {==}

def maker_sound(a: G.Maker, b: G.Maker, +y: Yes(L.same_maker(a, b))) -> {a == b : G.Maker}:
  match a b:
    case G.Maker{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8, +a9, +a10, +a11} G.Maker{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7, +b8, +b9, +b10, +b11}:
      +c0 = {Bool.and(Nat.is_eq(a0, b0), Bool.and(Nat.is_eq(a1, b1), Bool.and(Nat.is_eq(a2, b2), Bool.and(Bool.not(Bool.xor(a3, b3)), Bool.and(Nat.is_eq(a4, b4), Bool.and(U32.is_eq(a5, b5), Bool.and(U32.is_eq(a6, b6), Bool.and(Nat.is_eq(a7, b7), Bool.and(Nat.is_eq(a8, b8), Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11)))))))))))) : Bool}
      +c1 = {Bool.and(Nat.is_eq(a1, b1), Bool.and(Nat.is_eq(a2, b2), Bool.and(Bool.not(Bool.xor(a3, b3)), Bool.and(Nat.is_eq(a4, b4), Bool.and(U32.is_eq(a5, b5), Bool.and(U32.is_eq(a6, b6), Bool.and(Nat.is_eq(a7, b7), Bool.and(Nat.is_eq(a8, b8), Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11))))))))))) : Bool}
      +c2 = {Bool.and(Nat.is_eq(a2, b2), Bool.and(Bool.not(Bool.xor(a3, b3)), Bool.and(Nat.is_eq(a4, b4), Bool.and(U32.is_eq(a5, b5), Bool.and(U32.is_eq(a6, b6), Bool.and(Nat.is_eq(a7, b7), Bool.and(Nat.is_eq(a8, b8), Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11)))))))))) : Bool}
      +c3 = {Bool.and(Bool.not(Bool.xor(a3, b3)), Bool.and(Nat.is_eq(a4, b4), Bool.and(U32.is_eq(a5, b5), Bool.and(U32.is_eq(a6, b6), Bool.and(Nat.is_eq(a7, b7), Bool.and(Nat.is_eq(a8, b8), Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11))))))))) : Bool}
      +c4 = {Bool.and(Nat.is_eq(a4, b4), Bool.and(U32.is_eq(a5, b5), Bool.and(U32.is_eq(a6, b6), Bool.and(Nat.is_eq(a7, b7), Bool.and(Nat.is_eq(a8, b8), Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11)))))))) : Bool}
      +c5 = {Bool.and(U32.is_eq(a5, b5), Bool.and(U32.is_eq(a6, b6), Bool.and(Nat.is_eq(a7, b7), Bool.and(Nat.is_eq(a8, b8), Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11))))))) : Bool}
      +c6 = {Bool.and(U32.is_eq(a6, b6), Bool.and(Nat.is_eq(a7, b7), Bool.and(Nat.is_eq(a8, b8), Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11)))))) : Bool}
      +c7 = {Bool.and(Nat.is_eq(a7, b7), Bool.and(Nat.is_eq(a8, b8), Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11))))) : Bool}
      +c8 = {Bool.and(Nat.is_eq(a8, b8), Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11)))) : Bool}
      +c9 = {Bool.and(L.same_nats(a9, b9), Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11))) : Bool}
      +c10 = {Bool.and(Nat.is_eq(a10, b10), Nat.is_eq(a11, b11)) : Bool}
      +c11 = {Nat.is_eq(a11, b11) : Bool}
      +z0 = {y : Yes(c0)}
      +z1 = {M.right(Nat.is_eq(a0, b0), c1, z0) : Yes(c1)}
      +z2 = {M.right(Nat.is_eq(a1, b1), c2, z1) : Yes(c2)}
      +z3 = {M.right(Nat.is_eq(a2, b2), c3, z2) : Yes(c3)}
      +z4 = {M.right(Bool.not(Bool.xor(a3, b3)), c4, z3) : Yes(c4)}
      +z5 = {M.right(Nat.is_eq(a4, b4), c5, z4) : Yes(c5)}
      +z6 = {M.right(U32.is_eq(a5, b5), c6, z5) : Yes(c6)}
      +z7 = {M.right(U32.is_eq(a6, b6), c7, z6) : Yes(c7)}
      +z8 = {M.right(Nat.is_eq(a7, b7), c8, z7) : Yes(c8)}
      +z9 = {M.right(Nat.is_eq(a8, b8), c9, z8) : Yes(c9)}
      +z10 = {M.right(L.same_nats(a9, b9), c10, z9) : Yes(c10)}
      +z11 = {M.right(Nat.is_eq(a10, b10), c11, z10) : Yes(c11)}
      %A.eq_of_is_eq(a0, b0, M.left(Nat.is_eq(a0, b0), c1, z0)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{_, b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11} : G.Maker}
      %A.eq_of_is_eq(a1, b1, M.left(Nat.is_eq(a1, b1), c2, z1)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, _, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11} : G.Maker}
      %A.eq_of_is_eq(a2, b2, M.left(Nat.is_eq(a2, b2), c3, z2)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, _, b3, b4, b5, b6, b7, b8, b9, b10, b11} : G.Maker}
      %bool_sound(a3, b3, M.left(Bool.not(Bool.xor(a3, b3)), c4, z3)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, a2, _, b4, b5, b6, b7, b8, b9, b10, b11} : G.Maker}
      %A.eq_of_is_eq(a4, b4, M.left(Nat.is_eq(a4, b4), c5, z4)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, a2, a3, _, b5, b6, b7, b8, b9, b10, b11} : G.Maker}
      %M.u32_sound(a5, b5, M.left(U32.is_eq(a5, b5), c6, z5)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, a2, a3, a4, _, b6, b7, b8, b9, b10, b11} : G.Maker}
      %M.u32_sound(a6, b6, M.left(U32.is_eq(a6, b6), c7, z6)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, a2, a3, a4, a5, _, b7, b8, b9, b10, b11} : G.Maker}
      %A.eq_of_is_eq(a7, b7, M.left(Nat.is_eq(a7, b7), c8, z7)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, a2, a3, a4, a5, a6, _, b8, b9, b10, b11} : G.Maker}
      %A.eq_of_is_eq(a8, b8, M.left(Nat.is_eq(a8, b8), c9, z8)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, _, b9, b10, b11} : G.Maker}
      %nats_sound(a9, b9, M.left(L.same_nats(a9, b9), c10, z9)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, _, b10, b11} : G.Maker}
      %A.eq_of_is_eq(a10, b10, M.left(Nat.is_eq(a10, b10), c11, z10)) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, _, b11} : G.Maker}
      %A.eq_of_is_eq(a11, b11, z11) : {G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11} == G.Maker{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, _} : G.Maker}
      {==}

def one_of_ok(ks: +List<G.Maker>, +k: G.Maker, +g: Nat, +n: Nat, +o: Yes(L.one_of(ks, k)), +h: Yes(makers_ok(ks, g, n))) -> Yes(proper(k, g, n)):
  match ks:
    case Nil{}:
      Empty.absurd(Yes(proper(k, g, n)), M.clash(o))
    case Con{+m, +r}:
      T.either(L.same_maker(k, m), L.one_of(r, k), Yes(proper(k, g, n)), o,
        a => (%Equal.sym(G.Maker, k, m, maker_sound(k, m, a)) : Yes(proper(_, g, n)); R.and_l(proper(m, g, n), makers_ok(r, g, n), h)),
        c => one_of_ok(r, k, g, n, c, R.and_r(proper(m, g, n), makers_ok(r, g, n), h)))

def known_ok(b: G.Block, +r: G.Recipe, +k: Yes(L.known(b, r)), +h: Yes(one_step(r))) -> Yes(fac_proper(b, G.goal_of(r), G.kinds_of(r))):
  match b:
    case G.Factory{+mk}:
      one_of_ok(G.makers_of(r), mk, G.goal_of(r), G.kinds_of(r), k, h)
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def known_all(ts: +List<G.Tile>, +r: G.Recipe, +k: Yes(L.all_known(ts, r)), +h: Yes(one_step(r))) -> Yes(all_proper(G.shift(ts), G.goal_of(r), G.kinds_of(r))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x, y, rot, +set, to, links}, +rest}:
      R.and_i(fac_proper(b, G.goal_of(r), G.kinds_of(r)), all_proper(G.shift(rest), G.goal_of(r), G.kinds_of(r)),
        known_ok(b, r, M.left(L.known(b, r), L.set_ok(set, r), M.left(L.known(b, r) && L.set_ok(set, r), L.all_known(rest, r), k)), h),
        known_all(rest, r, M.right(L.known(b, r) && L.set_ok(set, r), L.all_known(rest, r), k), h))

def not_fac_ok(b: G.Block, +g: Nat, +n: Nat, y: Yes(Bool.not(is_fac(b)))) -> Yes(fac_proper(b, g, n)):
  match b:
    case G.Factory{+mk}:
      Empty.absurd(Yes(fac_proper(G.Factory{mk}, g, n)), M.clash(y))
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def proper_none(b: +List<G.Tile>, +g: Nat, +n: Nat, +y: Yes(no_fac(b))) -> Yes(all_proper(b, g, n)):
  match b:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      R.and_i(fac_proper(G.block_of(t), g, n), all_proper(r, g, n), not_fac_ok(G.block_of(t), g, n, R.and_l(Bool.not(tile_fac(t)), no_fac(r), y)), proper_none(r, g, n, R.and_r(Bool.not(tile_fac(t)), no_fac(r), y)))

def proper_app(a: +List<G.Tile>, +b: +List<G.Tile>, +g: Nat, +n: Nat, +x: Yes(all_proper(a, g, n)), +y: Yes(no_fac(b))) -> Yes(all_proper(app(a, b), g, n)):
  match a:
    case Nil{}:
      proper_none(b, g, n, y)
    case Con{+t, +r}:
      R.and_i(fac_proper(G.block_of(t), g, n), all_proper(app(r, b), g, n), R.and_l(fac_proper(G.block_of(t), g, n), all_proper(r, g, n), x), proper_app(r, b, g, n, R.and_r(fac_proper(G.block_of(t), g, n), all_proper(r, g, n), x), y))

# ---- The site of a design ----

# What stands outside the print, in the order of GenBlocks.site.
def around(+ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +ts: +List<G.Tile>) -> +List<G.Tile>:
  +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
  +dr = {G.drains(outs, ts) : G.Drains}
  app(G.extra_of(ld), app(G.drain_extra(dr), app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr))))

def around_fac(+ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +ts: +List<G.Tile>) -> Yes(no_fac(around(ins, outs, ts))):
  +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
  +dr = {G.drains(outs, ts) : G.Drains}
  +bs = {G.backs(G.grouped(G.leads_of(ld))) : +List<G.Tile>}
  +z = {drains_fac(outs, ts) : M.Both(Yes(no_fac(G.drain_extra(dr))), Yes(no_fac(G.voids_of(dr))))}
  +a = {M.fst(Yes(no_fac(G.drain_extra(dr))), Yes(no_fac(G.voids_of(dr))), z) : Yes(no_fac(G.drain_extra(dr)))}
  +b = {M.snd(Yes(no_fac(G.drain_extra(dr))), Yes(no_fac(G.voids_of(dr))), z) : Yes(no_fac(G.voids_of(dr)))}
  no_fac_app(G.extra_of(ld), app(G.drain_extra(dr), app(bs, G.voids_of(dr))), leads_fac(ins, ts, G.tlen(ts)),
    no_fac_app(G.drain_extra(dr), app(bs, G.voids_of(dr)), a, no_fac_app(bs, G.voids_of(dr), backs_fac(G.grouped(G.leads_of(ld))), b)))

# The machines of a design that a carrying block touches, in the print or outside.
def touched(d: G.Design) -> Nat:
  match d:
    case G.Design{G.Layout{w, h, tiles}, +ins, +outs, grid}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      fed(ts, app(ts, around(ins, outs, ts)))

# THE MACHINES THAT MAY WORK STAND BESIDE A CARRYING BLOCK. r: any recipe whose
# machines are proper; d: any design with machines of that recipe; tm, l: any
# timing and luck.
law busy_touched:
  for +r: G.Recipe
  for d: G.Design
  for +tm: M.Timing
  for l: B.Luck
  for +one: Yes(one_step(r))
  for +k: Yes(L.all_known(G.tiles_of(d), r))
  Yes(Nat.is_le(N.busy_of(L.start(G.Job{r, d, tm, l}), G.goal_of(r)), touched(d)))

def busy_touched(r, d, tm, l, one, k):
  match d l:
    case G.Design{G.Layout{w, h, +tiles}, +ins, +outs, +grid} B.Luck{+os, +us}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ex = {around(ins, outs, ts) : +List<G.Tile>}
      +ps = {app(ts, ex) : +List<G.Tile>}
      +y = {around_fac(ins, outs, ts) : Yes(no_fac(ex))}
      +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
      +z = {Nat.add(G.tlen(ts), Nat.add(G.tlen(G.extra_of(ld)), G.tlen(G.drain_extra(G.drains(outs, ts))))) : Nat}
      %fed_app(ts, ex, ps, y) : Yes(Nat.is_le(N.busy_of(L.start(G.Job{r, G.Design{G.Layout{w, h, tiles}, ins, outs, grid}, tm, B.Luck{os, us}}), G.goal_of(r)), _))
      count_le(ps, 0n, r, ins, ts, ex, z, tm, G.power(ps, G.grid_nodes(grid, ts), G.grid_of(ld)), os, us, G.goal_of(r), {==}, y,
        proper_app(ts, ex, G.goal_of(r), G.kinds_of(r), known_all(tiles, r, k, one), y))
