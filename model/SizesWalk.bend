import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as Fw
import ./Game.bend as Game
import ./Handover.bend as H
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesCells.bend as Ce
import ./SizesFlood.bend as Fl
import ./SizesGeo.bend as G
import ./SizesHop.bend as Hp
import ./SizesKind.bend as K
import ./SizesLine.bend as Li
import ./SizesLink.bend as Lk
import ./SizesPass.bend as Pa
import ./SizesRole.bend as R
import ./SizesSide.bend as Sd
import ./SizesScan.bend as Sc
import ./SizesStep.bend as St
import ./SizesFar.bend as Fa
import ./SizesRoute.bend as Ro
import ./SizesTrip.bend as Tr
import ./SizesWay.bend as W

# From each block of a list there is a way on the board to where the list ends.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What holds at a block of the list ----

# It is the print's own, no node, and from its cell there is a way to z.
def Own(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +raw: Bool, +z: S.Cell, +k: Nat, +t: B.Tile) -> Type:
  Fw.TileAt(B.shift(tiles), k, t) & (Yes(Bool.not(PF.nd(t))) & (@c:S.Cell -> @x:Hp.Rep(tiles, t, c) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, z)))

# It is a bridge outside, and from each own bridge that links to it there is a way to z.
def Out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +raw: Bool, +z: S.Cell, +k: Nat, +t: B.Tile) -> Type:
  Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)) & (Yes(C.is_span(B.block_of(t))) & (@i:Nat -> @x:B.Tile -> @ex:Fw.TileAt(B.shift(tiles), i, x) -> @c:S.Cell -> @xc:Hp.Rep(tiles, x, c) -> @h:Tr.Sent(x, PF.ground(tiles, ins, os), k) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, z)))

def Reach(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +raw: Bool, +z: S.Cell, +k: Nat, +t: B.Tile) -> Type:
  Own(tiles, ins, os, nd, raw, z, k, t) | Out(tiles, ins, os, nd, raw, z, k, t)

# ---- An outside bridge hands on along its link only ----

def some_way(m: Maybe<&2, B.Way>, h: Yes(Bool.not(C.no_way(m)))) -> &j:Nat -> (&d:Game.Rot -> {m == Some{B.Way{j, d}} : Maybe<&2, B.Way>}):
  match m:
    case None{}:
      Empty.absurd(&j:Nat -> (&d:Game.Rot -> {None{} == Some{B.Way{j, d}} : Maybe<&2, B.Way>}), A.false_true(h))
    case Some{B.Way{+j, +d}}:
      (j, (d, {==}))

def Went(+t: B.Tile, +ts: +List<B.Tile>) -> Type:
  &j:Nat -> (&d:Game.Rot -> {B.link_way(ts, t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>})

def link_no_go(+t: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +d: Game.Rot, +r: K.Role, +s: Yes(C.is_span(B.block_of(t))), +h: Yes(K.beside(raw, R.role_of(t, ts), d, r)), w: Went(t, ts)) -> Empty:
  (+j, w1) = w
  (+e, q) = w1
  A.false_true((%R.link_role(t, ts, j, e, s, q) : Yes(K.beside(raw, _, d, r)) h))

def out_side(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +al: C.All(tiles, ins, os), +raw: Bool, +k: Nat, +t: B.Tile, +et: Fw.TileAt(PF.ground(tiles, ins, os), k, t), +ge: Yes(Nat.is_le(B.tlen(B.shift(tiles)), k)), +s: Yes(C.is_span(B.block_of(t))), +u: B.Tile, h: Tr.Turn(t, u, PF.ground(tiles, ins, os), raw)) -> Empty:
  (+d, h1) = h
  (+y, q) = h1
  link_no_go(t, PF.ground(tiles, ins, os), raw, d, R.role_of(u, PF.ground(tiles, ins, os)), s, y, some_way(B.link_way(PF.ground(tiles, ins, os), t), C.link_sure(t, PF.ground(tiles, ins, os), C.is_span(B.block_of(t)), {==}, s, C.linked_out(tiles, ins, os, al, k, t, et, ge))))

# ---- A block of the print doesn't touch an outside bridge ----

def late(+k: Nat, +n: Nat, +l: Yes(Nat.is_lt(k, n)), +g: Yes(Nat.is_le(n, k))) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(k, k), True{}, Equal.sym(Bool, Nat.is_lt(k, k), False{}, A.lt_irrefl(k)), A.lt_le_trans(k, n, k, l, g)))

def own_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +al: C.All(tiles, ins, os), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +j: Nat, +u: B.Tile, +f: Fw.TileAt(PF.ground(tiles, ins, os), j, u), +ge: Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +s: Yes(C.is_span(B.block_of(u))), h: Tr.Turn(t, u, PF.ground(tiles, ins, os), raw)) -> Empty:
  (+d, h1) = h
  (y, +q) = h1
  late(j, B.tlen(B.shift(tiles)), C.at_short(B.shift(tiles), j, u, Fw.inner(tiles, ins, os, Fa.inlets_ok_of(tiles, ins, os, al), k, t, e, j, u,
    PF.or_l(Fw.touched(B.touching(t, u)), Fw.touched(B.touching(u, t)), (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(t, u), Some{d}, q) : Yes(Fw.touched(_)) {==})), f,
    PF.or_r(Nat.is_lt(j, List.length(&2, B.Tile, B.shift(tiles))), C.is_span(B.block_of(u)), s))), ge)

# ---- One step back ----

def join_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +z: S.Cell, +c: S.Cell, +u: B.Tile, w: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), b, z), +b: S.Cell, +y: Hp.Rep(tiles, u, b)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, z):
  Pa.way_join(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b, z, w(b)(y), f(b)(y))

def join_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +z: S.Cell, +c: S.Cell, +u: B.Tile, w: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), b, z), h: Hp.At(tiles, u)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, z):
  (+b, y) = h
  join_go(tiles, ins, os, nd, ok, raw, z, c, u, w, f, b, y)

def own_turn_1(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +z: S.Cell, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +j: Nat, +u: B.Tile, +g: Fw.TileAt(B.shift(tiles), j, u), +n: Yes(Bool.not(PF.nd(u))), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), b, z), +d: Game.Rot, +s: Yes(K.beside(raw, R.role_of(t, PF.ground(tiles, ins, os)), d, R.role_of(u, PF.ground(tiles, ins, os)))), +q: {B.touching(t, u) == Some{d} : Maybe<&2, Game.Rot>}) -> Own(tiles, ins, os, nd, raw, z, k, t):
  (e, (Fa.no_nd(t, PF.ground(tiles, ins, os), raw, d, R.role_of(u, PF.ground(tiles, ins, os)), s), +c => +x => join_at(tiles, ins, os, nd, ok, raw, z, c, u, +b => +y => Tr.own_step(tiles, ins, os, nd, ok, raw, k, t, e, c, x, j, u, g, b, y, Inl{(d, (s, q))}), f, Hp.rep_of(tiles, ins, os, nd, ok, j, u, g, n))))

def own_turn(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +z: S.Cell, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +j: Nat, +u: B.Tile, +g: Fw.TileAt(B.shift(tiles), j, u), +n: Yes(Bool.not(PF.nd(u))), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), b, z), h: Tr.Turn(t, u, PF.ground(tiles, ins, os), raw)) -> Own(tiles, ins, os, nd, raw, z, k, t):
  (+d, h1) = h
  (s, q) = h1
  own_turn_1(tiles, ins, os, nd, ok, raw, z, k, t, e, j, u, g, n, f, d, s, q)

def own_sent_1(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +z: S.Cell, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +j: Nat, +u: B.Tile, +g: Fw.TileAt(B.shift(tiles), j, u), +n: Yes(Bool.not(PF.nd(u))), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), b, z), +d: Game.Rot, +q: {B.link_way(PF.ground(tiles, ins, os), t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Own(tiles, ins, os, nd, raw, z, k, t):
  (e, (Fa.span_no_nd(B.block_of(t), Fw.way_span(PF.ground(tiles, ins, os), t, j, d, q)), +c => +x => join_at(tiles, ins, os, nd, ok, raw, z, c, u, +b => +y => Tr.own_step(tiles, ins, os, nd, ok, raw, k, t, e, c, x, j, u, g, b, y, Inr{(d, q)}), f, Hp.rep_of(tiles, ins, os, nd, ok, j, u, g, n))))

def own_sent(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +z: S.Cell, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +j: Nat, +u: B.Tile, +g: Fw.TileAt(B.shift(tiles), j, u), +n: Yes(Bool.not(PF.nd(u))), f: @b:S.Cell -> @y:Hp.Rep(tiles, u, b) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), b, z), h: Tr.Sent(t, PF.ground(tiles, ins, os), j)) -> Own(tiles, ins, os, nd, raw, z, k, t):
  (+d, q) = h
  own_sent_1(tiles, ins, os, nd, ok, raw, z, k, t, e, j, u, g, n, f, d, q)

def own_far_1(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +z: S.Cell, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +j: Nat, +u: B.Tile, f: @i:Nat -> @x:B.Tile -> @ex:Fw.TileAt(B.shift(tiles), i, x) -> @c:S.Cell -> @xc:Hp.Rep(tiles, x, c) -> @h:Tr.Sent(x, PF.ground(tiles, ins, os), j) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, z), +d: Game.Rot, +q: {B.link_way(PF.ground(tiles, ins, os), t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> Own(tiles, ins, os, nd, raw, z, k, t):
  (e, (Fa.span_no_nd(B.block_of(t), Fw.way_span(PF.ground(tiles, ins, os), t, j, d, q)), +c => +x => f(k)(t)(e)(c)(x)((d, q))))

def own_far(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +z: S.Cell, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +j: Nat, +u: B.Tile, f: @i:Nat -> @x:B.Tile -> @ex:Fw.TileAt(B.shift(tiles), i, x) -> @c:S.Cell -> @xc:Hp.Rep(tiles, x, c) -> @h:Tr.Sent(x, PF.ground(tiles, ins, os), j) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, z), h: Tr.Sent(t, PF.ground(tiles, ins, os), j)) -> Own(tiles, ins, os, nd, raw, z, k, t):
  (+d, q) = h
  own_far_1(tiles, ins, os, nd, ok, raw, z, k, t, e, j, u, f, d, q)
