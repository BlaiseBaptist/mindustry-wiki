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
import ./SizesWay.bend as W

# The list of blocks that an item goes through is a way on the board.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def one_of(-a: Data, -b: Data, h: M.Both(a, b)) -> a:
  (x, y) = h
  x

# ---- What a step says about the roles ----

# Block t has a link that holds, to block j.
def Sent(+t: B.Tile, +ts: +List<B.Tile>, +j: Nat) -> Type:
  &d:Game.Rot -> {B.link_way(ts, t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}

def Sided(+m: Maybe<&2, Game.Rot>) -> Type:
  &d:Game.Rot -> {m == Some{d} : Maybe<&2, Game.Rot>}

def Turn(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +raw: Bool) -> Type:
  &d:Game.Rot -> Yes(K.beside(raw, R.role_of(t, ts), d, R.role_of(u, ts))) & {B.touching(t, u) == Some{d} : Maybe<&2, Game.Rot>}

def Hands(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +j: Nat) -> Type:
  Turn(t, u, ts, raw) | (Sent(t, ts, j))

def side_turn(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +i: Nat, +in: Game.Rot, +d: Game.Rot, +e: {B.touching(t, u) == Some{d} : Maybe<&2, Game.Rot>}, h: Yes((C.gives(t, ts, i, in, d, item) && C.takes(u, ts, d, B.is_belt(B.block_of(t)), item)) || C.draws(B.block_of(t), u, item))) -> Turn(t, u, ts, H.raw(item)):
  +g = {C.gives(t, ts, i, in, d, item) : Bool}
  +k = {C.takes(u, ts, d, B.is_belt(B.block_of(t)), item) : Bool}
  S.either(g && k, C.draws(B.block_of(t), u, item), Turn(t, u, ts, H.raw(item)), h,
    +y => (d, (R.pair_go(H.raw(item), R.role_of(t, ts), d, R.role_of(u, ts), R.gives_role(t, ts, i, in, d, item, Pl.and_l(g, k, y)), R.takes_role(u, ts, d, B.is_belt(B.block_of(t)), item, Pl.and_r(g, k, y))), e)),
    y => (d, (R.draws_role(t, u, ts, H.raw(item), d, item, y), e)))

def side_hands(m: Maybe<&2, Game.Rot>, a: C.Stop, +t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +j: Nat, +b: C.Stop, +e: {B.touching(t, u) == m : Maybe<&2, Game.Rot>}, h: Yes(C.by_side(m, t, u, ts, item, a, j, b))) -> Turn(t, u, ts, H.raw(item)):
  match m a:
    case None{} C.Stop{+i, +in, +n}:
      Empty.absurd(Turn(t, u, ts, H.raw(item)), A.false_true(h))
    case Some{+d} C.Stop{+i, +in, +n}:
      side_turn(t, u, ts, item, i, in, d, e, Pl.and_r(C.same_stop(C.arrive(B.block_of(u), j, d, n), b) && C.shallow(b), (C.gives(t, ts, i, in, d, item) && C.takes(u, ts, d, B.is_belt(B.block_of(t)), item)) || C.draws(B.block_of(t), u, item), h))

def link_hands(m: Maybe<&2, B.Way>, b: C.Stop, +t: B.Tile, +ts: +List<B.Tile>, +e: {B.link_way(ts, t) == m : Maybe<&2, B.Way>}, h: Yes(C.by_link(m, b))) -> Sent(t, ts, C.at_of(b)):
  match m b:
    case None{} C.Stop{+j, +x, +n}:
      Empty.absurd(Sent(t, ts, j), A.false_true(h))
    case Some{B.Way{+k, +d}} C.Stop{+j, +x, +n}:
      (d, (%PF.same_nat(k, j, Pl.and_l(Nat.is_eq(k, j), P.same_rot(Game.East{}, x) && Nat.is_eq(0n, n), h)) : {B.link_way(ts, t) == Some{B.Way{_, d}} : Maybe<&2, B.Way>} e))

def some_turn(m: Maybe<&2, Game.Rot>, h: Yes(Fw.touched(m))) -> Sided(m):
  match m:
    case None{}:
      Empty.absurd(Sided(None{}), A.false_true(h))
    case Some{+d}:
      (d, {==})

def stack_turn(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +s: Yes(B.stack_block(B.block_of(t))), +l: Yes(R.live(R.role_of(u, ts))), h: Sided(B.touching(t, u))) -> Turn(t, u, ts, raw):
  (+d, e) = h
  (d, ((%Equal.sym(K.Role, R.role_of(t, ts), K.Any{}, R.tray_role(t, ts, s)) : Yes(K.beside(raw, _, d, R.role_of(u, ts))) R.full_any(raw, d, R.role_of(u, ts), l)), e))

def stack_hands(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +raw: Bool, +l: Yes(R.live(R.role_of(u, ts))), h: Yes(B.stack_block(B.block_of(t))) & Yes(Fw.touched(B.touching(t, u)))) -> Turn(t, u, ts, raw):
  (+s, y) = h
  stack_turn(t, u, ts, raw, s, l, some_turn(B.touching(t, u), y))

def hands(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +item: M.Item, +a: C.Stop, +b: C.Stop, +eu: Fw.TileAt(ts, C.at_of(b), u), +l: Yes(R.live(R.role_of(u, ts))), +h: Yes(C.hopped(t, u, ts, item, a, C.at_of(b), b))) -> Hands(t, u, ts, H.raw(item), C.at_of(b)):
  +j = {C.at_of(b) : Nat}
  +x = {C.by_side(B.touching(t, u), t, u, ts, item, a, j, b) : Bool}
  +y = {C.by_link(B.link_way(ts, t), b) : Bool}
  +z = {C.by_stack(t, ts, j, b) : Bool}
  S.either(x, y || z, Hands(t, u, ts, H.raw(item), j), h, w => Inl{side_hands(B.touching(t, u), a, t, u, ts, item, j, b, {==}, w)},
    w => S.either(y, z, Hands(t, u, ts, H.raw(item), j), w, k => Inr{link_hands(B.link_way(ts, t), b, t, ts, {==}, k)}, k => Inl{stack_hands(t, u, ts, H.raw(item), l, Fw.stack_how(t, u, ts, j, b, eu, k))}))

# ---- One step between two blocks of the print ----

# A link starts and ends at bridges, which are no smelters and no nodes.
def span_loose(b: B.Block, h: Yes(C.is_span(b))) -> Yes(Bool.not(PF.smelts(b)) && Bool.not(B.is_node(b))):
  match b:
    case B.Smelter{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Smelter{})) && Bool.not(B.is_node(B.Smelter{}))), A.false_true(h))
    case B.Node{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Node{})) && Bool.not(B.is_node(B.Node{}))), A.false_true(h))
    case B.Conveyor{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Conveyor{})) && Bool.not(B.is_node(B.Conveyor{}))), A.false_true(h))
    case B.Titanium{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Titanium{})) && Bool.not(B.is_node(B.Titanium{}))), A.false_true(h))
    case B.Armored{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Armored{})) && Bool.not(B.is_node(B.Armored{}))), A.false_true(h))
    case B.Plastanium{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Plastanium{})) && Bool.not(B.is_node(B.Plastanium{}))), A.false_true(h))
    case B.Junction{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Junction{})) && Bool.not(B.is_node(B.Junction{}))), A.false_true(h))
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Sorter{})) && Bool.not(B.is_node(B.Sorter{}))), A.false_true(h))
    case B.Inverted{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Inverted{})) && Bool.not(B.is_node(B.Inverted{}))), A.false_true(h))
    case B.Router{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Router{})) && Bool.not(B.is_node(B.Router{}))), A.false_true(h))
    case B.Distributor{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Distributor{})) && Bool.not(B.is_node(B.Distributor{}))), A.false_true(h))
    case B.Overflow{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Overflow{})) && Bool.not(B.is_node(B.Overflow{}))), A.false_true(h))
    case B.Underflow{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Underflow{})) && Bool.not(B.is_node(B.Underflow{}))), A.false_true(h))
    case B.Unloader{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Unloader{})) && Bool.not(B.is_node(B.Unloader{}))), A.false_true(h))
    case B.Driver{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Driver{})) && Bool.not(B.is_node(B.Driver{}))), A.false_true(h))
    case B.Void{}:
      Empty.absurd(Yes(Bool.not(PF.smelts(B.Void{})) && Bool.not(B.is_node(B.Void{}))), A.false_true(h))

def other_loose(+tiles: +List<B.Tile>, t: B.Tile, h: Yes(C.is_span(B.block_of(t)))) -> Pa.Loose(tiles, t):
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      span_loose(b, h)

def link_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +c: S.Cell, +x: Hp.Rep(tiles, t, c), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), +d: Game.Rot, +w: {B.link_way(PF.ground(tiles, ins, os), t) == Some{B.Way{j, d}} : Maybe<&2, B.Way>}) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  +ts = {PF.ground(tiles, ins, os) : +List<B.Tile>}
  +fg = {Fw.up_tile(tiles, ins, os, j, u, f) : Fw.TileAt(ts, j, u)}
  +st = {Fw.way_span(ts, t, j, d, w) : Yes(C.is_span(B.block_of(t)))}
  +su = {(%fg : Yes(C.span_at(_)) C.link_target(ts, t, j, d, w)) : Yes(C.is_span(B.block_of(u)))}
  Lk.glide(tiles, ins, os, nd, ok, raw, k, t, e, other_loose(tiles, t, st), c, one_of(Yes(Hp.sits(t, S.base_x(tiles), S.base_y(tiles), c)), Yes((PF.sm(t) && S.has(S.drawing(tiles), c)) || (Bool.not(PF.sm(t)) && Bool.not(PF.nd(t)))), x), j, u, f, other_loose(tiles, u, su), b, one_of(Yes(Hp.sits(u, S.base_x(tiles), S.base_y(tiles), b)), Yes((PF.sm(u) && S.has(S.drawing(tiles), b)) || (Bool.not(PF.sm(u)) && Bool.not(PF.nd(u)))), y), d,
    R.link_role(t, ts, j, d, st, w), R.spans_role(u, ts, su), one_of(Li.Lined(Lk.at_x(t), Lk.at_y(t), Lk.at_x(u), Lk.at_y(u), d), Yes(B.points_at(Lk.to_of(t), Lk.at_x(u), Lk.at_y(u))), Lk.linked(ts, t, j, u, d, fg, w)))

def link_step(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +c: S.Cell, +x: Hp.Rep(tiles, t, c), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), h: Sent(t, PF.ground(tiles, ins, os), j)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  (+d, w) = h
  link_go(tiles, ins, os, nd, ok, raw, k, t, e, c, x, j, u, f, b, y, d, w)

def turn_step(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +c: S.Cell, +x: Hp.Rep(tiles, t, c), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), h: Turn(t, u, PF.ground(tiles, ins, os), raw)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  (+d, h1) = h
  (+s, q) = h1
  Sd.side_way(tiles, ins, os, nd, ok, raw, k, t, e, c, x, j, u, f, b, y, d, s, q)

def own_step(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +nd: S.Cell, +ok: Hp.Ok(tiles, ins, os, nd), +raw: Bool, +k: Nat, +t: B.Tile, +e: Fw.TileAt(B.shift(tiles), k, t), +c: S.Cell, +x: Hp.Rep(tiles, t, c), +j: Nat, +u: B.Tile, +f: Fw.TileAt(B.shift(tiles), j, u), +b: S.Cell, +y: Hp.Rep(tiles, u, b), h: Hands(t, u, PF.ground(tiles, ins, os), raw, j)) -> W.Way(raw, Ce.board_of(tiles, PF.ground(tiles, ins, os), nd), c, b):
  match h:
    case Inl{z}:
      turn_step(tiles, ins, os, nd, ok, raw, k, t, e, c, x, j, u, f, b, y, z)
    case Inr{z}:
      link_step(tiles, ins, os, nd, ok, raw, k, t, e, c, x, j, u, f, b, y, z)
