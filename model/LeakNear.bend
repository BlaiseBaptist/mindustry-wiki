import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./LeakLists.bend as LL
import ./LeakMate.bend as J
import ./LeakStep.bend as LS
import ./LeakVisit.bend as V
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Slope.bend as Sl

# From the tiles to what LeakStep asks of the parts: a block that doesn't touch block x never hands
# it anything, and no unloader but k has it in its list. In placement order (Chain.site_parts).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def not_no(b: Bool, +h: No(b)) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(False{}), A.true_false(h))
    case False{}:
      {==}

def no_of(b: Bool, +h: Yes(Bool.not(b))) -> No(b):
  match b:
    case True{}:
      Empty.absurd(No(True{}), M.clash(h))
    case False{}:
      {==}

def lt_no(+a: Nat, +b: Nat, +h: Yes(Nat.is_lt(a, b)), c: Bool, +e: {Nat.is_eq(b, a) == c : Bool}) -> No(c):
  match c:
    case True{}:
      Empty.absurd(No(True{}), A.true_false((%A.lt_irrefl(a) : {True{} == _ : Bool}
        %M.nat_sound(b, a, e) : {True{} == Nat.is_lt(a, _) : Bool}
        Equal.sym(Bool, Nat.is_lt(a, b), True{}, h))))
    case False{}:
      {==}

def lt_no2(+a: Nat, +b: Nat, +h: Yes(Nat.is_lt(a, b)), c: Bool, +e: {Nat.is_eq(a, b) == c : Bool}) -> No(c):
  match c:
    case True{}:
      Empty.absurd(No(True{}), A.true_false((%A.lt_irrefl(b) : {True{} == _ : Bool}
        %M.nat_sound(a, b, e) : {True{} == Nat.is_lt(_, b) : Bool}
        Equal.sym(Bool, Nat.is_lt(a, b), True{}, h))))
    case False{}:
      {==}

# ---- The list of a block's neighbours ----

def past(m: Maybe<&2, Game.Rot>, +k: Nat, +ws: +List<B.Way>, +x: Nat, +h: Yes(Nat.is_lt(x, k)), +r: Yes(V.avoid(ws, x))) -> Yes(V.avoid(B.way_if(m, k, ws), x)):
  match m:
    case None{}:
      r
    case Some{d}:
      Pl.and_i(Bool.not(Nat.is_eq(k, x)), V.avoid(ws, x), not_no(Nat.is_eq(k, x), lt_no(x, k, h, Nat.is_eq(k, x), {==})), r)

def near_past(qs: +List<B.Tile>, +k: Nat, +p: B.Tile, +x: Nat, +h: Yes(Nat.is_lt(x, k))) -> Yes(V.avoid(B.near(qs, k, p), x)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      past(B.touching(p, q), k, B.near(r, 1n+k, p), x, h, near_past(r, 1n+k, p, x, A.lt_trans(x, k, 1n+k, h, A.lt_succ(k))))

def before(m: Maybe<&2, Game.Rot>, +k: Nat, +ws: +List<B.Way>, +x: Nat, +h: Yes(Nat.is_lt(k, x)), +r: Yes(V.avoid(ws, x))) -> Yes(V.avoid(B.way_if(m, k, ws), x)):
  match m:
    case None{}:
      r
    case Some{d}:
      Pl.and_i(Bool.not(Nat.is_eq(k, x)), V.avoid(ws, x), not_no(Nat.is_eq(k, x), lt_no2(k, x, h, Nat.is_eq(k, x), {==})), r)

# A block off the tile p isn't in p's list.
def near_off(qs: +List<B.Tile>, +k: Nat, m: Nat, +p: B.Tile, +tx: B.Tile, +e: W.TileAt(qs, m, tx), +n: {B.touching(p, tx) == None{} : Maybe<&2, Game.Rot>}) -> Yes(V.avoid(B.near(qs, k, p), Nat.add(m, k))):
  match qs m:
    case Nil{} m:
      W.get_nil(m, tx, Yes(V.avoid(Nil{}, Nat.add(m, k))), e)
    case Con{+q, +r} 0n:
      %Equal.sym(B.Tile, q, tx, W.tile_same(q, tx, e)) : Yes(V.avoid(B.way_if(B.touching(p, _), k, B.near(r, 1n+k, p)), k))
      %Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, tx), None{}, n) : Yes(V.avoid(B.way_if(_, k, B.near(r, 1n+k, p)), k))
      near_past(r, 1n+k, p, k, A.lt_succ(k))
    case Con{+q, +r} 1n++j:
      before(B.touching(p, q), k, B.near(r, 1n+k, p), 1n+Nat.add(j, k), A.le_lt_trans(k, Nat.add(j, k), 1n+Nat.add(j, k), A.le_add_l(j, k), A.lt_succ(Nat.add(j, k))), (%A.add_succ(j, k) : Yes(V.avoid(B.near(r, 1n+k, p), _))
        near_off(r, {1n+k : Nat}, j, p, tx, e, n)))

def off_at(+ts: +List<B.Tile>, +x: Nat, +p: B.Tile, +tx: B.Tile, +e: W.TileAt(ts, x, tx), +n: {B.touching(p, tx) == None{} : Maybe<&2, Game.Rot>}) -> Yes(V.avoid(B.near(ts, 0n, p), x)):
  %A.add_zero(x) : Yes(V.avoid(B.near(ts, 0n, p), _))
  near_off(ts, 0n, x, p, tx, e, n)

# ---- By sides ----

def four_away(f: B.Four, +x: Nat) -> Bool:
  match f:
    case B.Four{e, n, w, s}:
      V.away(e, x) && (V.away(n, x) && (V.away(w, x) && V.away(s, x)))

def set_away(f: B.Four, d: Game.Rot, +k: Nat, +x: Nat, +h: Yes(Bool.not(Nat.is_eq(k, x))), +g: Yes(four_away(f, x))) -> Yes(four_away(B.set4(f, d, k), x)):
  match f d:
    case B.Four{+e, +n, +w, +s} Game.East{}:
      Pl.and_i(Bool.not(Nat.is_eq(k, x)), V.away(n, x) && (V.away(w, x) && V.away(s, x)), h, Pl.and_i(V.away(n, x), V.away(w, x) && V.away(s, x), M.left(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g)), Pl.and_i(V.away(w, x), V.away(s, x), M.left(V.away(w, x), V.away(s, x), M.right(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g))), M.right(V.away(w, x), V.away(s, x), M.right(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g))))))
    case B.Four{+e, +n, +w, +s} Game.North{}:
      Pl.and_i(V.away(e, x), Bool.not(Nat.is_eq(k, x)) && (V.away(w, x) && V.away(s, x)), M.left(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g), Pl.and_i(Bool.not(Nat.is_eq(k, x)), V.away(w, x) && V.away(s, x), h, Pl.and_i(V.away(w, x), V.away(s, x), M.left(V.away(w, x), V.away(s, x), M.right(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g))), M.right(V.away(w, x), V.away(s, x), M.right(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g))))))
    case B.Four{+e, +n, +w, +s} Game.West{}:
      Pl.and_i(V.away(e, x), V.away(n, x) && (Bool.not(Nat.is_eq(k, x)) && V.away(s, x)), M.left(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g), Pl.and_i(V.away(n, x), Bool.not(Nat.is_eq(k, x)) && V.away(s, x), M.left(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g)), Pl.and_i(Bool.not(Nat.is_eq(k, x)), V.away(s, x), h, M.right(V.away(w, x), V.away(s, x), M.right(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g))))))
    case B.Four{+e, +n, +w, +s} Game.South{}:
      Pl.and_i(V.away(e, x), V.away(n, x) && (V.away(w, x) && Bool.not(Nat.is_eq(k, x))), M.left(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g), Pl.and_i(V.away(n, x), V.away(w, x) && Bool.not(Nat.is_eq(k, x)), M.left(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g)), Pl.and_i(V.away(w, x), Bool.not(Nat.is_eq(k, x)), M.left(V.away(w, x), V.away(s, x), M.right(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g))), h)))

def four_off(ws: +List<B.Way>, +x: Nat, +h: Yes(V.avoid(ws, x))) -> Yes(four_away(B.four(ws), x)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +d}, +r}:
      set_away(B.four(r), d, k, x, M.left(Bool.not(Nat.is_eq(k, x)), V.avoid(r, x), h), four_off(r, x, M.right(Bool.not(Nat.is_eq(k, x)), V.avoid(r, x), h)))

def pick_away(f: B.Four, d: Game.Rot, +x: Nat, +g: Yes(four_away(f, x))) -> Yes(V.away(B.pick4(f, d), x)):
  match f d:
    case B.Four{+e, +n, +w, +s} Game.East{}:
      M.left(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g)
    case B.Four{+e, +n, +w, +s} Game.North{}:
      M.left(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g))
    case B.Four{+e, +n, +w, +s} Game.West{}:
      M.left(V.away(w, x), V.away(s, x), M.right(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g)))
    case B.Four{+e, +n, +w, +s} Game.South{}:
      M.right(V.away(w, x), V.away(s, x), M.right(V.away(n, x), V.away(w, x) && V.away(s, x), M.right(V.away(e, x), V.away(n, x) && (V.away(w, x) && V.away(s, x)), g)))

def bare_four(+v: B.Valve, +it: Maybe<&2, M.Item>, f: B.Four, +x: Nat, +g: Yes(four_away(f, x))) -> Yes(V.bare(B.Gate{v, it, f}, x)):
  match f:
    case B.Four{e, n, w, s}:
      g

def side_two(c: Bool, +j: Nat, +ts: +List<B.Tile>, +p: B.Tile, +d: Game.Rot, +x: Nat, +tx: B.Tile, +e: W.TileAt(ts, x, tx), +s: Yes(H.touches(List.get(&2, B.Tile, ts, j), p, d)), +n: No(H.on_side(B.touching(p, tx), d)), +ec: {Nat.is_eq(j, x) == c : Bool}) -> Yes(Bool.not(c)):
  match c:
    case True{}:
      Empty.absurd(Yes(False{}), A.true_false((%n : {True{} == _ : Bool}
        Equal.sym(Bool, H.on_side(B.touching(p, tx), d), True{}, (%e : Yes(H.touches(_, p, d))
          %M.nat_sound(j, x, ec) : Yes(H.touches(List.get(&2, B.Tile, ts, _), p, d))
          s)))))
    case False{}:
      {==}

# What a block faces isn't x, unless it touches x on that side.
def side_away(m: Maybe<&2, Nat>, +ts: +List<B.Tile>, +p: B.Tile, +d: Game.Rot, +x: Nat, +tx: B.Tile, +e: W.TileAt(ts, x, tx), +s: Yes(H.side_ok(m, d, ts, p)), +n: No(H.on_side(B.touching(p, tx), d))) -> Yes(V.away(m, x)):
  match m:
    case None{}:
      {==}
    case Some{+j}:
      side_two(Nat.is_eq(j, x), j, ts, p, d, x, tx, e, s, n, {==})

def front_away(+ts: +List<B.Tile>, +p: B.Tile, +x: Nat, +tx: B.Tile, +e: W.TileAt(ts, x, tx), +n: No(H.on_side(B.touching(p, tx), B.rot_of(p)))) -> Yes(V.away(C.ahead_of(ts, p), x)):
  side_away(C.ahead_of(ts, p), ts, p, B.rot_of(p), x, tx, e, C.near_side(ts, p, B.rot_of(p)), n)

# ---- One part ----

# A bridge's link doesn't lead to x.
def unlinked(m: Maybe<&2, B.Way>, +x: Nat) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{B.Way{k, d}}:
      Bool.not(Nat.is_eq(k, x))

def ends_off(m: Maybe<&2, B.Way>, +ws: +List<B.Way>, +x: Nat, +h: Yes(V.avoid(ws, x)), +u: Yes(unlinked(m, x))) -> Yes(V.ends(True{}, m, ws, x)):
  match m:
    case None{}:
      h
    case Some{B.Way{k, d}}:
      u

def clear_off(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +x: Nat, +P: +List<B.Part>, +h: Yes(V.avoid(ws, x)), +u: Yes(unlinked(B.link_way(ts, t), x))) ->
    Yes(LS.clear(True{}, Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)}, x, P)):
  match b:
    case B.Smelter{}:
      PF.or_l(V.avoid(ws, x), V.spurns(List.get(&2, B.Part, P, x), M.Silicon{}), h)
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      pick_away(B.four(ws), rot, x, four_off(ws, x, h))
    case B.Titanium{}:
      pick_away(B.four(ws), rot, x, four_off(ws, x, h))
    case B.Armored{}:
      pick_away(B.four(ws), rot, x, four_off(ws, x, h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      bare_four(B.Over{}, None{}, B.four(ws), x, four_off(ws, x, h))
    case B.Bridge{}:
      ends_off(B.link_way(ts, t), ws, x, h, u)
    case B.Phase{}:
      ends_off(B.link_way(ts, t), ws, x, h, u)
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      h
    case B.Distributor{}:
      h
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def bare_off(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +x: Nat, +h: Yes(V.avoid(ws, x))) -> Yes(V.bare(B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws), x)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      bare_four(B.Sort{}, it, B.four(ws), x, four_off(ws, x, h))
    case B.Inverted{}:
      bare_four(B.Invert{}, it, B.four(ws), x, four_off(ws, x, h))
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      bare_four(B.Over{}, it, B.four(ws), x, four_off(ws, x, h))
    case B.Underflow{}:
      bare_four(B.Under{}, it, B.four(ws), x, four_off(ws, x, h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

