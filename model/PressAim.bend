import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorKind.bend as K
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as S
import ./FloorStill.bend as F
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P

# A machine beside a belt that doesn't point at it gets nothing from that belt. So the
# machines that may work are at most those that a carrying block other than a belt touches
# or a belt points at. FloorSite has it without the direction; this file is written from it
# by explore/graphite/proof/aim.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Ways that lead to k only in other directions than rot ----

def aside_way(w: B.Way, +k: Nat, +rot: Game.Rot) -> Bool:
  match w:
    case B.Way{j, d}:
      Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)))

def aside(ws: +List<B.Way>, +k: Nat, +rot: Game.Rot) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{w, r}:
      Bool.and(aside_way(w, k, rot), aside(r, k, rot))

def aside_at(w: Maybe<&2, B.Way>, +k: Nat, +rot: Game.Rot) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      aside_way(v, k, rot)

def nth_by(ws: +List<B.Way>, n: Nat, +k: Nat, +rot: Game.Rot, +y: Yes(aside(ws, k, rot))) -> Yes(aside_at(B.nth(ws, n), k, rot)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      R.and_l(aside_way(B.Way{j, d}, k, rot), True{}, y)
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_l(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y)
        case 1n+p:
          nth_by(B.Way{j2, d2} <> r, p, k, rot, R.and_r(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y))

def drop_by(ws: +List<B.Way>, n: Nat, +k: Nat, +rot: Game.Rot, +y: Yes(aside(ws, k, rot))) -> Yes(aside(B.drop(ws, n), k, rot)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      {==}
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_r(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y)
        case 1n++p:
          R.and_i(aside_way(B.Way{j, d}, k, rot), aside(B.drop(B.Way{j2, d2} <> r, p), k, rot), R.and_l(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y),
            drop_by(B.Way{j2, d2} <> r, p, k, rot, R.and_r(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y)))

def cons_by(w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +k: Nat, +rot: Game.Rot, a: Yes(aside_at(w, k, rot)), +y: Yes(aside(ws, k, rot))) -> Yes(aside(B.cons_way(w, ws), k, rot)):
  match w:
    case None{}:
      y
    case Some{+v}:
      R.and_i(aside_way(v, k, rot), aside(ws, k, rot), a, y)

def permute_by(cs: +List<Nat>, +ws: +List<B.Way>, +k: Nat, +rot: Game.Rot, +y: Yes(aside(ws, k, rot))) -> Yes(aside(B.permute(cs, ws), k, rot)):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      cons_by(B.nth(ws, c), B.permute(r, B.drop(ws, c)), k, rot, nth_by(ws, c, k, rot, y), permute_by(r, B.drop(ws, c), k, rot, drop_by(ws, c, k, rot, y)))

def bare_or(b: Bool, y: Yes(Bool.or(b, False{}))) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      y

# The way that is entered last wins, if it goes the way the belt points.
def pick_set(f: B.Four, d: Game.Rot, rot: Game.Rot, +j: Nat, +k: Nat, a: Yes(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)))), y: Yes(F.off(k, B.pick4(f, rot)))) -> Yes(F.off(k, B.pick4(B.set4(f, d, j), rot))):
  match f d rot:
    case B.Four{e, n, w, s} Game.East{} Game.East{}:
      bare_or(F.off(k, Some{j}), a)
    case B.Four{e, n, w, s} Game.East{} Game.North{}:
      y
    case B.Four{e, n, w, s} Game.East{} Game.West{}:
      y
    case B.Four{e, n, w, s} Game.East{} Game.South{}:
      y
    case B.Four{e, n, w, s} Game.North{} Game.East{}:
      y
    case B.Four{e, n, w, s} Game.North{} Game.North{}:
      bare_or(F.off(k, Some{j}), a)
    case B.Four{e, n, w, s} Game.North{} Game.West{}:
      y
    case B.Four{e, n, w, s} Game.North{} Game.South{}:
      y
    case B.Four{e, n, w, s} Game.West{} Game.East{}:
      y
    case B.Four{e, n, w, s} Game.West{} Game.North{}:
      y
    case B.Four{e, n, w, s} Game.West{} Game.West{}:
      bare_or(F.off(k, Some{j}), a)
    case B.Four{e, n, w, s} Game.West{} Game.South{}:
      y
    case B.Four{e, n, w, s} Game.South{} Game.East{}:
      y
    case B.Four{e, n, w, s} Game.South{} Game.North{}:
      y
    case B.Four{e, n, w, s} Game.South{} Game.West{}:
      y
    case B.Four{e, n, w, s} Game.South{} Game.South{}:
      bare_or(F.off(k, Some{j}), a)

def no_pick(rot: Game.Rot, +k: Nat) -> Yes(F.off(k, B.pick4(B.four(Nil{}), rot))):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def pick_by(ws: +List<B.Way>, +k: Nat, +rot: Game.Rot, +y: Yes(aside(ws, k, rot))) -> Yes(F.off(k, B.pick4(B.four(ws), rot))):
  match ws:
    case Nil{}:
      no_pick(rot, k)
    case Con{B.Way{+j, +d}, +r}:
      pick_set(B.four(r), d, rot, j, k, R.and_l(aside_way(B.Way{j, d}, k, rot), aside(r, k, rot), y), pick_by(r, k, rot, R.and_r(aside_way(B.Way{j, d}, k, rot), aside(r, k, rot), y)))

# ---- Tiles ----

# p touches q on the side p points to.
def aims_side(s: Maybe<&2, Game.Rot>, +rot: Game.Rot) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{d}:
      P.same_rot(d, rot)

def aims(p: G.Tile, q: G.Tile, +rot: Game.Rot) -> Bool:
  aims_side(G.touching(p, q), rot)

def spares(p: G.Tile, q: Maybe<&2, G.Tile>, +rot: Game.Rot) -> Bool:
  match q:
    case None{}:
      True{}
    case Some{t}:
      Bool.not(aims(p, t, rot))

def way_by(side: Maybe<&2, Game.Rot>, +j: Nat, +rest: +List<B.Way>, +k: Nat, +rot: Game.Rot, a: Yes(Bool.or(Bool.not(aims_side(side, rot)), F.off(k, Some{j}))), +y: Yes(aside(rest, k, rot))) -> Yes(aside(B.way_if(side, j, rest), k, rot)):
  match side:
    case None{}:
      y
    case Some{+d}:
      R.and_i(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot))), aside(rest, k, rot),
        T.either(Bool.not(P.same_rot(d, rot)), F.off(k, Some{j}), Yes(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)))), a,
          u => T.or_r(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)), u), v => T.or_l(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)), v)), y)

def near_past(qs: +List<G.Tile>, +j: Nat, +p: G.Tile, +k: Nat, +rot: Game.Rot, +l: Yes(Nat.is_lt(k, j))) -> Yes(aside(G.near(qs, j, p), k, rot)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      way_by(G.touching(p, q), j, G.near(r, 1n+j, p), k, rot, T.or_r(Bool.not(aims(p, q, rot)), F.off(k, Some{j}), S.later(j, k, l)),
        near_past(r, 1n+j, p, k, rot, A.lt_trans(k, j, 1n+j, l, A.lt_succ(j))))

def near_by(qs: +List<G.Tile>, +j: Nat, k2: Nat, +p: G.Tile, +rot: Game.Rot, +u: Yes(spares(p, List.get(&2, G.Tile, qs, k2), rot))) -> Yes(aside(G.near(qs, j, p), Nat.add(k2, j), rot)):
  match qs k2:
    case Nil{} k2:
      {==}
    case Con{+q, +r} 0n:
      way_by(G.touching(p, q), j, G.near(r, 1n+j, p), j, rot, T.or_l(Bool.not(aims(p, q, rot)), F.off(j, Some{j}), u), near_past(r, 1n+j, p, j, rot, A.lt_succ(j)))
    case Con{+q, +r} 1n++i:
      way_by(G.touching(p, q), j, G.near(r, 1n+j, p), 1n+Nat.add(i, j), rot, T.or_r(Bool.not(aims(p, q, rot)), F.off(1n+Nat.add(i, j), Some{j}), S.sooner(i, j)),
        (%A.add_succ(i, j) : Yes(aside(G.near(r, 1n+j, p), _, rot)); near_by(r, 1n+j, i, p, rot, u)))

# q hands nothing to t: it carries nothing, or doesn't touch t, or is a belt that points elsewhere.
def passes_by(+q: G.Tile, +t: G.Tile) -> Bool:
  Bool.and(G.is_belt(G.block_of(q)), Bool.not(aims(q, t, G.rot_of(q))))

def off_tile(+q: G.Tile, +t: G.Tile) -> Bool:
  Bool.or(Bool.not(L.is_port(G.block_of(q))), Bool.or(S.misses(q, t), passes_by(q, t)))

def clear(qs: +List<G.Tile>, +t: G.Tile) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      Bool.and(off_tile(q, t), clear(r, t))

# ---- The parts and cells ----

# What the ways of a block come to.
def tame(+b: G.Block, +rot: Game.Rot, +ws: +List<B.Way>, +k: Nat) -> Bool:
  Bool.or(Bool.not(L.is_port(b)), Bool.or(F.off_ways(ws, k), Bool.and(G.is_belt(b), F.off(k, B.pick4(B.four(ws), rot)))))

def ways_ok(+t: G.Tile, +q: G.Tile, +cs: +List<Nat>, +ps: +List<G.Tile>, +k: Nat, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +o: Yes(off_tile(t, q))) ->
    Yes(tame(G.block_of(t), G.rot_of(t), B.permute(cs, G.near(ps, 0n, t)), k)):
  +n = {Bool.not(L.is_port(G.block_of(t))) : Bool}
  +rot = {G.rot_of(t) : Game.Rot}
  +ws = {B.permute(cs, G.near(ps, 0n, t)) : +List<B.Way>}
  +g = {F.off_ways(ws, k) : Bool}
  +h = {Bool.and(G.is_belt(G.block_of(t)), F.off(k, B.pick4(B.four(ws), rot))) : Bool}
  T.either(n, Bool.or(S.misses(t, q), passes_by(t, q)), Yes(Bool.or(n, Bool.or(g, h))), o,
    a => T.or_l(n, Bool.or(g, h), a),
    b => T.or_r(n, Bool.or(g, h), T.either(S.misses(t, q), passes_by(t, q), Yes(Bool.or(g, h)), b,
      +c => T.or_l(g, h, S.permute_off(cs, G.near(ps, 0n, t), k,
        (%A.add_zero(k) : Yes(F.off_ways(G.near(ps, 0n, t), _)); S.near_off(ps, 0n, k, t, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{q}, e) : Yes(S.misses_at(t, _)); c))))),
      +c => T.or_r(g, h, R.and_i(G.is_belt(G.block_of(t)), F.off(k, B.pick4(B.four(ws), rot)), R.and_l(G.is_belt(G.block_of(t)), Bool.not(aims(t, q, rot)), c),
        pick_by(ws, k, rot, permute_by(cs, G.near(ps, 0n, t), k, rot,
          (%A.add_zero(k) : Yes(aside(G.near(ps, 0n, t), _, rot)); near_by(ps, 0n, k, t, rot, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{q}, e) : Yes(spares(t, _, rot));
            R.and_r(G.is_belt(G.block_of(t)), Bool.not(aims(t, q, rot)), c)))))))))))

def belt_ok(+rot: Game.Rot, +ws: +List<B.Way>, +k: Nat, +y: Yes(Bool.or(F.off_ways(ws, k), F.off(k, B.pick4(B.four(ws), rot))))) -> Yes(F.off(k, B.pick4(B.four(ws), rot))):
  T.either(F.off_ways(ws, k), F.off(k, B.pick4(B.four(ws), rot)), Yes(F.off(k, B.pick4(B.four(ws), rot))), y,
    +a => F.off_pick(B.four(ws), rot, k, S.four_off(ws, k, a)), b => b)

def whole(a: Bool, +g: Bool, y: Yes(Bool.or(a, Bool.or(g, False{})))) -> Yes(Bool.or(a, g)):
  match a:
    case True{}:
      {==}
    case False{}:
      bare_or(g, y)

def part_ok(+b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: Nat,
  +u: Yes(S.fac_at(List.get(&2, G.Tile, ps, k))), +y: Yes(tame(b, rot, ws, k))) -> Yes(F.avoids(G.part_of(b, rot, it, t, r, tm, ps, i, on, ws), k)):
  match b:
    case G.Factory{+mk}:
      S.oven_ok(tm, mk, on, ws, k)
    case G.Node{}:
      S.part_ok(G.Node{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Node{})), F.off_ways(ws, k), y))
    case G.Large{}:
      S.part_ok(G.Large{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Large{})), F.off_ways(ws, k), y))
    case G.Conveyor{}:
      belt_ok(rot, ws, k, y)
    case G.Titanium{}:
      belt_ok(rot, ws, k, y)
    case G.Armored{}:
      belt_ok(rot, ws, k, y)
    case G.Plastanium{}:
      S.part_ok(G.Plastanium{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Plastanium{})), F.off_ways(ws, k), y))
    case G.Junction{}:
      S.part_ok(G.Junction{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Junction{})), F.off_ways(ws, k), y))
    case G.Bridge{}:
      S.part_ok(G.Bridge{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Bridge{})), F.off_ways(ws, k), y))
    case G.Phase{}:
      S.part_ok(G.Phase{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Phase{})), F.off_ways(ws, k), y))
    case G.Sorter{}:
      S.part_ok(G.Sorter{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Sorter{})), F.off_ways(ws, k), y))
    case G.Inverted{}:
      S.part_ok(G.Inverted{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Inverted{})), F.off_ways(ws, k), y))
    case G.Router{}:
      S.part_ok(G.Router{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Router{})), F.off_ways(ws, k), y))
    case G.Distributor{}:
      S.part_ok(G.Distributor{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Distributor{})), F.off_ways(ws, k), y))
    case G.Overflow{}:
      S.part_ok(G.Overflow{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Overflow{})), F.off_ways(ws, k), y))
    case G.Underflow{}:
      S.part_ok(G.Underflow{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Underflow{})), F.off_ways(ws, k), y))
    case G.Unloader{}:
      S.part_ok(G.Unloader{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Unloader{})), F.off_ways(ws, k), y))
    case G.Driver{}:
      S.part_ok(G.Driver{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Driver{})), F.off_ways(ws, k), y))
    case G.Void{}:
      S.part_ok(G.Void{}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.Void{})), F.off_ways(ws, k), y))

def fresh_fine(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +used: +List<Nat>, +k: Nat, +g: Nat, +n: Nat, +h: Yes(S.fac_proper(b, g, n)), +y: Yes(tame(b, rot, ws, k))) ->
    Yes(F.fine(G.fresh(b, rot, r, ws, used), k, g)):
  match b:
    case G.Factory{+mk}:
      S.fresh_fine(G.Factory{mk}, rot, r, ws, used, k, g, n, h, {==})
    case G.Node{}:
      S.fresh_fine(G.Node{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Node{})), F.off_ways(ws, k), y))
    case G.Large{}:
      S.fresh_fine(G.Large{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Large{})), F.off_ways(ws, k), y))
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      S.fresh_fine(G.Plastanium{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Plastanium{})), F.off_ways(ws, k), y))
    case G.Junction{}:
      S.fresh_fine(G.Junction{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Junction{})), F.off_ways(ws, k), y))
    case G.Bridge{}:
      S.fresh_fine(G.Bridge{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Bridge{})), F.off_ways(ws, k), y))
    case G.Phase{}:
      S.fresh_fine(G.Phase{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Phase{})), F.off_ways(ws, k), y))
    case G.Sorter{}:
      S.fresh_fine(G.Sorter{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Sorter{})), F.off_ways(ws, k), y))
    case G.Inverted{}:
      S.fresh_fine(G.Inverted{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Inverted{})), F.off_ways(ws, k), y))
    case G.Router{}:
      S.fresh_fine(G.Router{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Router{})), F.off_ways(ws, k), y))
    case G.Distributor{}:
      S.fresh_fine(G.Distributor{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Distributor{})), F.off_ways(ws, k), y))
    case G.Overflow{}:
      S.fresh_fine(G.Overflow{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Overflow{})), F.off_ways(ws, k), y))
    case G.Underflow{}:
      S.fresh_fine(G.Underflow{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Underflow{})), F.off_ways(ws, k), y))
    case G.Unloader{}:
      S.fresh_fine(G.Unloader{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Unloader{})), F.off_ways(ws, k), y))
    case G.Driver{}:
      S.fresh_fine(G.Driver{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Driver{})), F.off_ways(ws, k), y))
    case G.Void{}:
      S.fresh_fine(G.Void{}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.Void{})), F.off_ways(ws, k), y))

# A tray (plastanium) is no belt that hands on in one direction only.
def tray_strict(b: G.Block, +rot: Game.Rot, +ws: +List<B.Way>, +k: Nat, t: Yes(G.stack_block(b)), y: Yes(tame(b, rot, ws, k))) -> Yes(F.off_ways(ws, k)):
  match b:
    case G.Factory{mk}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Node{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Large{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Conveyor{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Titanium{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Armored{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Plastanium{}:
      bare_or(F.off_ways(ws, k), y)
    case G.Junction{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Bridge{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Phase{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Sorter{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Inverted{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Router{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Distributor{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Overflow{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Underflow{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Unloader{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Driver{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))
    case G.Void{}:
      Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))

def tray_at(t: G.Tile, +rot: Game.Rot, +ws: +List<B.Way>, +k: Nat, y: Yes(G.tray_tile(Some{t})), h: Yes(tame(G.block_of(t), rot, ws, k))) -> Yes(F.off_ways(ws, k)):
  match t:
    case G.Tile{b, x, y1, r1, item, to, links}:
      tray_strict(b, rot, ws, k, y, h)

def parts_ok(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +k: Nat, +q: G.Tile,
  +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +f: Yes(S.tile_fac(q)), +c: Yes(clear(qs, q))) -> Yes(F.lone(G.parts(qs, i, r, ps, tm, on, os), k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      R.and_i(F.avoids(G.part_of(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ws), k), F.lone(G.parts(rest, 1n+i, r, ps, tm, on, os), k),
        part_ok(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ws, k, S.at_fac(ps, k, q, e, f), ways_ok(t, q, B.row_at(os, i), ps, k, e, R.and_l(off_tile(t, q), clear(rest, q), c))),
        parts_ok(rest, 1n+i, r, ps, tm, on, os, k, q, e, f, R.and_r(off_tile(t, q), clear(rest, q), c)))

def ring_ok(qs: +List<G.Tile>, j: Nat, +i: Nat, +ps: +List<G.Tile>, +os: +List<B.Row>, +k: Nat, +q: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +c: Yes(clear(qs, q)),
  +y: Yes(G.tray_tile(List.get(&2, G.Tile, qs, j)))) -> Yes(F.off_ways(B.ring_at(G.rings(qs, i, ps, os), j), k)):
  match qs j:
    case Nil{} j:
      {==}
    case Con{+t, +r} 0n:
      tray_at(t, G.rot_of(t), B.permute(B.row_at(os, i), G.near(ps, 0n, t)), k, y, ways_ok(t, q, B.row_at(os, i), ps, k, e, R.and_l(off_tile(t, q), clear(r, q), c)))
    case Con{+t, +r} 1n+p:
      ring_ok(r, p, 1n+i, ps, os, k, q, e, R.and_r(off_tile(t, q), clear(r, q), c), y)

def stacks_ok(xs: +List<G.Part>, +i: Nat, +ps: +List<G.Tile>, +os: +List<B.Row>, +ds: +List<B.Dock>, +k: Nat, +q: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +c: Yes(clear(ps, q)),
  +y: Yes(F.lone(xs, k))) -> Yes(F.lone(G.stacks(xs, i, ps, G.rings(ps, 0n, ps, os), ds), k)):
  match xs:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +ws = {B.ring_at(G.rings(ps, 0n, ps, os), i) : +List<B.Way>}
      +tray = {G.is_tray(ps, Some{i}) : Bool}
      R.and_i(F.avoids(G.stacked(tray, p, B.dock_at(ds, Some{i}), B.pick4(B.four(ws), G.rot_at(ps, Some{i})), ws), k), F.lone(G.stacks(r, 1n+i, ps, G.rings(ps, 0n, ps, os), ds), k),
        S.stacked_ok(tray, p, B.dock_at(ds, Some{i}), G.rot_at(ps, Some{i}), ws, k, R.and_l(F.avoids(p, k), F.lone(r, k), y), z => ring_ok(ps, i, 0n, ps, os, k, q, e, c, z)),
        stacks_ok(r, 1n+i, ps, os, ds, k, q, e, c, R.and_r(F.avoids(p, k), F.lone(r, k), y)))

def trays_ok(any: Bool, +xs: +List<G.Part>, +ps: +List<G.Tile>, +os: +List<B.Row>, +k: Nat, +q: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +c: Yes(clear(ps, q)), +y: Yes(F.lone(xs, k))) ->
    Yes(F.lone(G.trays(any, xs, ps, os), k)):
  match any:
    case False{}:
      y
    case True{}:
      stacks_ok(xs, 0n, ps, os, B.docks_of(G.docks(ps, os)), k, q, e, c, y)

def cells_fine(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +k: Nat, +g: Nat, +q: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>},
  +c: Yes(clear(qs, q)), +h: Yes(S.all_proper(qs, g, G.kinds_of(r)))) -> Yes(F.all_fine(G.cells(qs, i, r, ps, os, us), k, g)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      +n = {G.kinds_of(r) : Nat}
      R.and_i(F.fine(G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i)), k, g), F.all_fine(G.cells(rest, 1n+i, r, ps, os, us), k, g),
        fresh_fine(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), k, g, n, R.and_l(S.fac_proper(G.block_of(t), g, n), S.all_proper(rest, g, n), h),
          ways_ok(t, q, B.row_at(os, i), ps, k, e, R.and_l(off_tile(t, q), clear(rest, q), c))),
        cells_fine(rest, 1n+i, r, ps, os, us, k, g, q, e, R.and_r(off_tile(t, q), clear(rest, q), c), R.and_r(S.fac_proper(G.block_of(t), g, n), S.all_proper(rest, g, n), h)))

# ---- The count ----

# The machines among qs that some block of ps hands to.
def fed_one(+t: G.Tile, +ps: +List<G.Tile>) -> Bool:
  Bool.and(S.tile_fac(t), Bool.not(clear(ps, t)))

def fed(qs: +List<G.Tile>, +ps: +List<G.Tile>) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(R.bit(fed_one(t, ps)), fed(r, ps))

def judge(fc: Bool, cl: Bool, +r: G.Recipe, +ins: +List<G.Inlet>, +ts: +List<G.Tile>, +ex: +List<G.Tile>, +z: Nat, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +us: +List<B.Row>, +k: Nat, +t: G.Tile, +g: Nat,
  +ef: {S.tile_fac(t) == fc : Bool}, +ec: {clear(S.app(ts, ex), t) == cl : Bool}, +e: {List.get(&2, G.Tile, S.app(ts, ex), k) == Some{t} : Maybe<&2, G.Tile>}, +y: Yes(S.no_fac(ex)), +h: Yes(S.all_proper(S.app(ts, ex), g, G.kinds_of(r)))) ->
    Yes(Bool.or(K.clean(G.cells(S.app(ts, ex), 0n, r, S.app(ts, ex), os, us), k),
      Bool.or(W.lonely(G.Plant{S.plant_parts(r, S.app(ts, ex), tm, on, os), S.feeds_at(ins, ts, z), 0n}, G.cells(S.app(ts, ex), 0n, r, S.app(ts, ex), os, us), k, g), Bool.and(fc, Bool.not(cl))))):
  match fc cl:
    case False{} cl:
      +ps = {S.app(ts, ex) : +List<G.Tile>}
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      T.or_l(K.clean(cs, k), Bool.or(W.lonely(G.Plant{S.plant_parts(r, ps, tm, on, os), S.feeds_at(ins, ts, z), 0n}, cs, k, g), False{}),
        S.cells_bare(ps, k, 0n, r, ps, os, us, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{t}, e) : Yes(Bool.not(S.some_fac(_)));
          (%Equal.sym(Bool, S.tile_fac(t), False{}, ef) : Yes(Bool.not(_)); {==}))))
    case True{} True{}:
      +ps = {S.app(ts, ex) : +List<G.Tile>}
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      +f = {(%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{t}, e) : Yes(S.some_fac(_)); ef) : Yes(S.some_fac(List.get(&2, G.Tile, ps, k)))}
      T.or_r(K.clean(cs, k), Bool.or(W.lonely(G.Plant{S.plant_parts(r, ps, tm, on, os), S.feeds_at(ins, ts, z), 0n}, cs, k, g), False{}),
        T.or_l(W.lonely(G.Plant{S.plant_parts(r, ps, tm, on, os), S.feeds_at(ins, ts, z), 0n}, cs, k, g), False{},
          S.all_off(ps, S.plant_parts(r, ps, tm, on, os), S.feeds_at(ins, ts, z), cs, k, g,
            trays_ok(G.has_tray(ps), G.parts(ps, 0n, r, ps, tm, on, os), ps, os, k, t, e, ec, parts_ok(ps, 0n, r, ps, tm, on, os, k, t, e, ef, ec)),
            S.feeds_at_ok(ins, ts, ex, z, k, y, f), cells_fine(ps, 0n, r, ps, os, us, k, g, t, e, ec, h), S.cells_waits(ps, k, 0n, r, ps, os, us, g, h, f))))
    case True{} False{}:
      +ps = {S.app(ts, ex) : +List<G.Tile>}
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      T.or_r(K.clean(cs, k), Bool.or(W.lonely(G.Plant{S.plant_parts(r, ps, tm, on, os), S.feeds_at(ins, ts, z), 0n}, cs, k, g), True{}),
        T.or_r(W.lonely(G.Plant{S.plant_parts(r, ps, tm, on, os), S.feeds_at(ins, ts, z), 0n}, cs, k, g), True{}, {==}))

def count_le(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ins: +List<G.Inlet>, +ts: +List<G.Tile>, +ex: +List<G.Tile>, +z: Nat, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>, +us: +List<B.Row>, +g: Nat,
  +e: {S.tdrop(i, S.app(ts, ex)) == qs : +List<G.Tile>}, +y: Yes(S.no_fac(ex)), +h: Yes(S.all_proper(S.app(ts, ex), g, G.kinds_of(r)))) ->
    Yes(Nat.is_le(W.busy(G.cells(qs, i, r, S.app(ts, ex), os, us), G.Plant{S.plant_parts(r, S.app(ts, ex), tm, on, os), S.feeds_at(ins, ts, z), 0n}, G.cells(S.app(ts, ex), 0n, r, S.app(ts, ex), os, us), i, g), fed(qs, S.app(ts, ex)))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ps = {S.app(ts, ex) : +List<G.Tile>}
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      +m = {G.Plant{S.plant_parts(r, ps, tm, on, os), S.feeds_at(ins, ts, z), 0n} : G.Plant}
      A.add_le_add(W.one(W.mark(m, cs, i, g)), R.bit(fed_one(t, ps)), W.busy(G.cells(rest, 1n+i, r, ps, os, us), m, cs, 1n+i, g), fed(rest, ps),
        S.one_mark(K.clean(cs, i), W.lonely(m, cs, i, g), fed_one(t, ps), judge(S.tile_fac(t), clear(ps, t), r, ins, ts, ex, z, tm, on, os, us, i, t, g, {==}, {==}, S.tdrop_get(i, ps, t, rest, e), y, h)),
        count_le(rest, 1n+i, r, ins, ts, ex, z, tm, on, os, us, g, S.tdrop_next(i, ps, t, rest, e), y, h))

def fed_none(qs: +List<G.Tile>, +ps: +List<G.Tile>, +y: Yes(S.no_fac(qs))) -> {fed(qs, ps) == 0n : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, fed(r, ps), 0n, fed_none(r, ps, R.and_r(Bool.not(S.tile_fac(t)), S.no_fac(r), y))) : {Nat.add(R.bit(fed_one(t, ps)), _) == 0n : Nat}
      S.bit_none(S.tile_fac(t), Bool.not(clear(ps, t)), R.and_l(Bool.not(S.tile_fac(t)), S.no_fac(r), y))

def fed_app(a: +List<G.Tile>, +b: +List<G.Tile>, +ps: +List<G.Tile>, +y: Yes(S.no_fac(b))) -> {fed(S.app(a, b), ps) == fed(a, ps) : Nat}:
  match a:
    case Nil{}:
      fed_none(b, ps, y)
    case Con{+t, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(R.bit(fed_one(t, ps)), z), fed(S.app(r, b), ps), fed(r, ps), fed_app(r, b, ps, y))

# The machines of a design that a carrying block hands to, in the print or outside.
def handed(d: G.Design) -> Nat:
  match d:
    case G.Design{G.Layout{w, h, tiles}, +ins, +outs, grid}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      fed(ts, S.app(ts, S.around(ins, outs, ts)))

# THE MACHINES THAT MAY WORK ARE HANDED TO. r: any recipe whose
# machines are proper; d: any design with machines of that recipe; tm, l: any
# timing and luck.
law busy_handed:
  for +r: G.Recipe
  for d: G.Design
  for +tm: M.Timing
  for l: B.Luck
  for +one: Yes(S.one_step(r))
  for +k: Yes(L.all_known(G.tiles_of(d), r))
  Yes(Nat.is_le(N.busy_of(L.start(G.Job{r, d, tm, l}), G.goal_of(r)), handed(d)))

def busy_handed(r, d, tm, l, one, k):
  match d l:
    case G.Design{G.Layout{w, h, +tiles}, +ins, +outs, +grid} B.Luck{+os, +us}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ex = {S.around(ins, outs, ts) : +List<G.Tile>}
      +ps = {S.app(ts, ex) : +List<G.Tile>}
      +y = {S.around_fac(ins, outs, ts) : Yes(S.no_fac(ex))}
      +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
      +z = {Nat.add(G.tlen(ts), Nat.add(G.tlen(G.extra_of(ld)), G.tlen(G.drain_extra(G.drains(outs, ts))))) : Nat}
      %fed_app(ts, ex, ps, y) : Yes(Nat.is_le(N.busy_of(L.start(G.Job{r, G.Design{G.Layout{w, h, tiles}, ins, outs, grid}, tm, B.Luck{os, us}}), G.goal_of(r)), _))
      count_le(ps, 0n, r, ins, ts, ex, z, tm, G.power(ps, G.grid_nodes(grid, ts), G.grid_of(ld)), os, us, G.goal_of(r), {==}, y,
        S.proper_app(ts, ex, G.goal_of(r), G.kinds_of(r), S.known_all(tiles, r, k, one), y))
