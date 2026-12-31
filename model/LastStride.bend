import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastEnds.bend as N
import ./LastFire.bend as F
import ./LastGive.bend as I
import ./LastHop.bend as J
import ./LastPlace.bend as G
import ./LastSeat.bend as S
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./TrayFree.bend as TF
import ./TrayTake.bend as TT

# Any step of a trail (ChainLoad.hopped) between two places that a trail can stand on is a walk on the strip.

# ---- To the bridge outside ----

def rest_of(+v: E.Env) -> +List<B.Tile>:
  +tiles = {E.tiles_of(v) : +List<B.Tile>}
  +ins = {E.ins_of(v) : +List<P.Inlet>}
  +outs = {E.outs_of(v) : +List<P.Outlet>}
  List.append(&2, B.Tile, C.extras(tiles, ins), List.append(&2, B.Tile, C.drawn_out(tiles, outs), List.append(&2, B.Tile, B.backs(C.back_leads(tiles, ins)), C.sinks(tiles, outs))))

def own_at(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: M.Yes(Nat.is_lt(k, E.own(v)))) -> C.At(B.shift(E.tiles_of(v)), k, t):
  C.low_at(B.shift(E.tiles_of(v)), k, rest_of(v), t, e, lt)

# No block of the print touches it.
def no_touch(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: M.Yes(Nat.is_lt(k, E.own(v))), +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +sp: M.Yes(C.is_span(b)), +eye: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)), +d: Game.Rot,
    +h: M.Yes(H.on_side(B.touching(t, C.far_tile(b, x, y, s)), d))) -> Empty:
  +c = {C.rears(s, C.G2{}, x, y, d, t, b, B.back(s), Some{C.port_cell(x, y)}, X.span_size(b, sp), h) : M.Yes(C.over_link(t, C.step_link(C.spot_out(x, y, s, C.G2{}), B.back(d))))}
  M.clash(M.right(P.same_rot(d, s), C.is_g1(C.G2{}), C.rim(B.bounds(E.tiles_of(v)), s, C.G2{}, d, x, y, eye, C.boxed(E.tiles_of(v), k, t, C.step_link(C.spot_out(x, y, s, C.G2{}), B.back(d)), own_at(v, k, t, e, lt), c))))

def no_touch_out(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: M.Yes(Nat.is_lt(k, E.own(v))), +j: Nat, +w: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X.Outer(v, j, w, b, x, y, s, l, u, z, q), +d: Game.Rot,
    +h: M.Yes(H.on_side(B.touching(t, w), d))) -> Empty:
  no_touch(v, k, t, e, lt, b, x, y, s, X.o_sp(v, j, w, b, x, y, s, l, u, z, q, hq), X.o_eye(v, j, w, b, x, y, s, l, u, z, q, hq), d, (%Equal.sym(B.Tile, C.far_tile(b, x, y, s), w, X.o_is(v, j, w, b, x, y, s, l, u, z, q, hq)) : M.Yes(H.on_side(B.touching(t, _), d))
    h))

def no_side_out(m: Maybe<&2, Game.Rot>, +v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: M.Yes(Nat.is_lt(k, E.own(v))), +j: Nat, +w: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X.Outer(v, j, w, b, x, y, s, l, u, z, q),
    +em: {B.touching(t, w) == m : Maybe<&2, Game.Rot>}, +ts: +List<B.Tile>, +it: M.Item, +a: C.Stop, +c: C.Stop, +h: M.Yes(CL.by_side(m, t, w, ts, it, a, j, c))) -> Empty:
  match m:
    case None{}:
      M.clash(h)
    case Some{+o}:
      no_touch_out(v, k, t, e, lt, j, w, b, x, y, s, l, u, z, q, hq, o, (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(t, w), Some{o}, em) : M.Yes(H.on_side(_, o))
        H.same_rot_self(o)))

def no_stack_out(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: M.Yes(Nat.is_lt(k, E.own(v))), +j: Nat, +w: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X.Outer(v, j, w, b, x, y, s, l, u, z, q),
    +r: Game.Rot, +m: Nat, +h: M.Yes(C.by_stack(t, E.site(v), j, C.Stop{j, r, m}))) -> Empty:
  no_touch_out(v, k, t, e, lt, j, w, b, x, y, s, l, u, z, q, hq, B.rot_of(t), C.stack_touch(C.ahead_of(E.site(v), t), t, w, E.site(v), j, X.o_at(v, j, w, b, x, y, s, l, u, z, q, hq), C.near_side(E.site(v), t, B.rot_of(t)),
    M.right(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(E.site(v), t), j), M.left(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(E.site(v), t), j), C.same_stop(C.Stop{j, Game.East{}, 0n}, C.Stop{j, r, m}), h))))

def far_spot(b: B.Block, l: Game.Link, +s: Game.Rot, +m: Game.Link) -> {W.spot_of(Some{B.outside(b, l, s, Some{m})}, False{}) == m : Game.Link}:
  match l:
    case Game.Link{x, y}:
      {==}

def goal_out(+v: E.Env, +j: Nat, +w: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: X.Outer(v, j, w, b, x, y, s, l, u, z, q)) -> {J.goal_no(v, j) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}:
  %X.o_goal(v, j, w, b, x, y, s, l, u, z, q, h) : {J.goal_no(v, j) == _ : Nat}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), j), Some{w}, X.o_at(v, j, w, b, x, y, s, l, u, z, q, h)) : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(_, Nat.is_lt(j, E.own(v)))) == W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), C.port_cell(x, y)) : Nat}
  %Equal.sym(Bool, Nat.is_lt(j, E.own(v)), False{}, X.o_lt(v, j, w, b, x, y, s, l, u, z, q, h)) : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(Some{w}, _)) == W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), C.port_cell(x, y)) : Nat}
  %X.o_is(v, j, w, b, x, y, s, l, u, z, q, h) : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(Some{_}, False{})) == W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), C.port_cell(x, y)) : Nat}
  %Equal.sym(Game.Link, W.spot_of(Some{C.far_tile(b, x, y, s)}, False{}), C.port_cell(x, y), far_spot(b, C.spot_out(x, y, s, C.G2{}), B.back(s), C.port_cell(x, y))) : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), _) == W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), C.port_cell(x, y)) : Nat}
  {==}

# An own bridge can link to it: the item comes to the inlet's place.
def to_out(+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s0: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s0, p), +j: Nat, +w: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X.Outer(v, j, w, b, x, y, s, l, u, z, q),
    +d: Game.Rot, +n: Nat, +r: Game.Rot, +m: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +e: M.Yes(CL.hopped(t, w, E.site(v), W.item_of(i), C.Stop{k, d, n}, j, C.Stop{j, r, m}))) -> E.carry(v, i, E.at(v, t, d, n), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}):
  +ts = {E.site(v) : +List<B.Tile>}
  +a = {CL.by_side(B.touching(t, w), t, w, ts, W.item_of(i), C.Stop{k, d, n}, j, C.Stop{j, r, m}) : Bool}
  +f = {C.by_link(B.link_way(ts, t), C.Stop{j, r, m}) : Bool}
  +c = {C.by_stack(t, ts, j, C.Stop{j, r, m}) : Bool}
  +et = {E.s_at(v, k, t, s0, p, h) : C.At(E.site(v), k, t)}
  +lt = {E.s_lt(v, k, t, s0, p, h) : M.Yes(Nat.is_lt(k, E.own(v)))}
  C.or_do(a, f || c, E.carry(v, i, E.at(v, t, d, n), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}), e,
    +g => Empty.absurd(E.carry(v, i, E.at(v, t, d, n), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}), no_side_out(B.touching(t, w), v, k, t, et, lt, j, w, b, x, y, s, l, u, z, q, hq, {==}, ts, W.item_of(i), C.Stop{k, d, n}, C.Stop{j, r, m}, g)),
    +g => C.or_do(f, c, E.carry(v, i, E.at(v, t, d, n), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}), g,
      +c1 => J.linked(B.link_way(ts, t), v, fa, i, k, t, s0, p, h, l, u, z, q, X.o_seat(v, j, w, b, x, y, s, l, u, z, q, hq), d, n, j, r, m, po, {==}, c1, X.o_span(v, j, w, b, x, y, s, l, u, z, q, hq), goal_out(v, j, w, b, x, y, s, l, u, z, q, hq)),
      +c1 => Empty.absurd(E.carry(v, i, E.at(v, t, d, n), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}), no_stack_out(v, k, t, et, lt, j, w, b, x, y, s, l, u, z, q, hq, r, m, c1))))

# ---- From a smelter to where nothing of it goes ----

def oven_out(+v: E.Env, +k: Nat, +t: B.Tile, +q0: Nat, +c0: G.Cell, +h: F.Fired(v, k, t, q0, c0), +j: Nat, +w: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X.Outer(v, j, w, b, x, y, s, l, u, z, q),
    +it: M.Item, +d: Game.Rot, +n: Nat, +r: Game.Rot, +m: Nat, +e: M.Yes(CL.hopped(t, w, E.site(v), it, C.Stop{k, d, n}, j, C.Stop{j, r, m}))) -> Empty:
  +ts = {E.site(v) : +List<B.Tile>}
  C.or_do(CL.by_side(B.touching(t, w), t, w, ts, it, C.Stop{k, d, n}, j, C.Stop{j, r, m}), C.by_link(B.link_way(ts, t), C.Stop{j, r, m}) || C.by_stack(t, ts, j, C.Stop{j, r, m}), Empty, e,
    +g => no_side_out(B.touching(t, w), v, k, t, F.f_at(v, k, t, q0, c0, h), F.f_lt(v, k, t, q0, c0, h), j, w, b, x, y, s, l, u, z, q, hq, {==}, ts, it, C.Stop{k, d, n}, C.Stop{j, r, m}, g),
    +g => C.or_do(C.by_link(B.link_way(ts, t), C.Stop{j, r, m}), C.by_stack(t, ts, j, C.Stop{j, r, m}), Empty, g,
      +c => F.oven_span(B.block_of(t), F.f_is(v, k, t, q0, c0, h), C.link_owner(t, ts, C.Stop{j, r, m}, c)),
      +c => no_stack_out(v, k, t, F.f_at(v, k, t, q0, c0, h), F.f_lt(v, k, t, q0, c0, h), j, w, b, x, y, s, l, u, z, q, hq, r, m, c)))

def oven_takes(u: B.Tile, +ts: +List<B.Tile>, +o: Game.Rot, +belt: Bool, +it: M.Item, +h: {W.is_oven(B.block_of(u)) == True{} : Bool}, +e: M.Yes(CL.takes(u, ts, o, belt, it))) -> M.Yes(H.raw(it)):
  match u:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          e
        case B.Node{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Conveyor{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Titanium{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Armored{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Plastanium{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Junction{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Bridge{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Phase{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Sorter{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Inverted{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Router{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Distributor{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Overflow{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Underflow{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Unloader{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Driver{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))
        case B.Void{}:
          Empty.absurd(M.Yes(H.raw(it)), M.clash(h))

def not_both(i: M.Item, +a: M.Yes(M.same_item(i, M.Silicon{})), +b: M.Yes(H.raw(i))) -> Empty:
  match i:
    case M.Coal{}:
      M.clash(a)
    case M.Sand{}:
      M.clash(a)
    case M.Silicon{}:
      M.clash(b)

def oven_side(m: Maybe<&2, Game.Rot>, +t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +a: C.Stop, +ht: {W.is_oven(B.block_of(t)) == True{} : Bool}, +hu: {W.is_oven(B.block_of(u)) == True{} : Bool}, +e: M.Yes(CL.by_side(m, t, u, ts, it, C.Stop{k, d, n}, l, a))) -> Empty:
  match m:
    case None{}:
      M.clash(e)
    case Some{+o}:
      +g = {C.gives(t, ts, k, d, o, it) : Bool}
      +w = {CL.takes(u, ts, o, B.is_belt(B.block_of(t)), it) : Bool}
      C.or_do(g && w, C.draws(B.block_of(t), u, it), Empty, M.right(C.same_stop(C.arrive(B.block_of(u), l, o, n), a) && C.shallow(a), (g && w) || C.draws(B.block_of(t), u, it), e),
        +y => not_both(it, F.oven_gives(t, ts, k, d, o, it, ht, M.left(g, w, y)), oven_takes(u, ts, o, B.is_belt(B.block_of(t)), it, hu, M.right(g, w, y))),
        +y => F.oven_draws(u, B.block_of(t), it, hu, y))

def oven_oven(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +ht: {W.is_oven(B.block_of(t)) == True{} : Bool}, +hu: {W.is_oven(B.block_of(u)) == True{} : Bool}, +e: M.Yes(CL.hopped(t, u, ts, it, C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> Empty:
  C.or_do(CL.by_side(B.touching(t, u), t, u, ts, it, C.Stop{k, d, n}, l, C.Stop{l, r, m}), C.by_link(B.link_way(ts, t), C.Stop{l, r, m}) || C.by_stack(t, ts, l, C.Stop{l, r, m}), Empty, e,
    +g => oven_side(B.touching(t, u), t, u, ts, it, k, d, n, l, C.Stop{l, r, m}, ht, hu, g),
    +g => C.or_do(C.by_link(B.link_way(ts, t), C.Stop{l, r, m}), C.by_stack(t, ts, l, C.Stop{l, r, m}), Empty, g,
      +c => F.oven_span(B.block_of(t), ht, C.link_owner(t, ts, C.Stop{l, r, m}, c)),
      +c => F.oven_stack(B.block_of(t), ht, M.left(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(ts, t), l), M.left(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(ts, t), l), C.same_stop(C.Stop{l, Game.East{}, 0n}, C.Stop{l, r, m}), c)))))

# ---- A stack of silicon goes into a smelter ----

def tray_oven(u: B.Tile, +hu: {W.is_oven(B.block_of(u)) == True{} : Bool}, +h: M.Yes(B.tray_tile(Some{u}))) -> Empty:
  match u:
    case B.Tile{+b, x, y, r, i, to, ls}:
      F.oven_stack(b, hu, h)

def tray_here(m: Maybe<&2, Nat>, +ts: +List<B.Tile>, +l: Nat, +u: B.Tile, +e: C.At(ts, l, u), +hu: {W.is_oven(B.block_of(u)) == True{} : Bool}, +p: M.Yes(B.is_place(m, l)), +h: M.Yes(B.is_tray(ts, m))) -> Empty:
  match m:
    case None{}:
      M.clash(h)
    case Some{+j}:
      tray_oven(u, hu, (%e : M.Yes(B.tray_tile(_))
        (%C.nat_true(j, l, p) : M.Yes(B.tray_tile(List.get(&2, B.Tile, ts, _)))
          h)))

def plain(b: Bool, -r: Game.Rot, +e: {b == False{} : Bool}) -> M.Yes(K.ask(K.Packs{}, W.tray_if(b, r))):
  match b:
    case True{}:
      Empty.absurd(M.Yes(K.ask(K.Packs{}, W.tray_if(True{}, r))), M.clash(Equal.sym(Bool, True{}, False{}, e)))
    case False{}:
      {==}

def first(-X: Data, -Y: Data, h: X & Y) -> X:
  (a, b) = h
  a

def faces_no(+ts: +List<B.Tile>, +ap: M.Yes(B.apart(ts)), +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +et: C.At(ts, k, B.Tile{B.Plastanium{}, x, y, r, i, to, ls}), +l: Nat, +u: B.Tile, +e: C.At(ts, l, u), +hu: {W.is_oven(B.block_of(u)) == True{} : Bool},
    +p: M.Yes(B.is_place(C.ahead_of(ts, B.Tile{B.Plastanium{}, x, y, r, i, to, ls}), l)), +z: M.Yes(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y))) -> Empty:
  tray_here(C.ahead_of(ts, B.Tile{B.Plastanium{}, x, y, r, i, to, ls}), ts, l, u, e, hu, p, first(M.Yes(B.is_tray(ts, C.ahead_of(ts, B.Tile{B.Plastanium{}, x, y, r, i, to, ls}))), M.Yes(TF.unfaced(ts, B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, k)), TT.tray_takes(ts, ap, k, x, y, r, i, to, ls, et, Game.East{}, True{}, M.Coal{}, z)))

# A plastanium conveyor that faces a smelter doesn't load.
def packs(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ap: M.Yes(B.apart(ts)), +et: C.At(ts, k, t), +l: Nat, +u: B.Tile, +e: C.At(ts, l, u), +hu: {W.is_oven(B.block_of(u)) == True{} : Bool}, +sb: M.Yes(B.stack_block(B.block_of(t))), +p: M.Yes(B.is_place(C.ahead_of(ts, t), l))) ->
    M.Yes(K.ask(K.Packs{}, W.kind(t, k, g, lx, ly, ts, n))):
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Smelter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Node{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Node{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Conveyor{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Titanium{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Titanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Armored{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Armored{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Plastanium{}:
          plain(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), N.not_if(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), +z => faces_no(ts, ap, k, x, y, r, i, to, ls, et, l, u, e, hu, p, z)))
        case B.Junction{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Junction{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Bridge{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Bridge{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Phase{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Phase{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Sorter{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Sorter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Inverted{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Inverted{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Router{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Router{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Distributor{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Distributor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Overflow{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Overflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Underflow{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Underflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Unloader{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Unloader{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Driver{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Driver{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)
        case B.Void{}:
          S.false_yes(M.Yes(K.ask(K.Packs{}, W.kind(B.Tile{B.Void{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), sb)

def push_on(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +q: Nat, +d: Game.Rot, +n: Nat, +o: Game.Rot, +po: M.Yes(I.poised(B.block_of(t), d, n)), +ea: M.Yes(K.east(E.dir(v, t, d), n)), +pk: M.Yes(K.ask(K.Packs{}, E.kind(v, t, k))),
    x: S.Fired(G.js_of(p), E.foot(v), o, q)) -> E.carry(v, K.Sil{}, E.at(v, t, d, n), K.Oven{q}):
  (+j, (+mj, y)) = x
  R.and_on(K.Sil{}, E.foot(v), E.view(v), E.at(v, t, d, n), K.At{j, E.dir(v, t, d), n}, K.Oven{q}, E.to_tile(v, fa, K.Sil{}, k, t, s, p, h, d, n, po, j, mj),
    c => R.longer(K.Sil{}, E.foot(v), E.view(v), K.At{j, E.dir(v, t, d), n}, K.Oven{q}, (o, (y, (ea, R.asks(E.view(v), j, E.kind(v, t, k), K.Packs{}, R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, fa, k, t, s, p, h), mj), pk)))), c))

def push(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +y: M.Yes(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(E.site(v), t), l))) ->
    E.carry(v, K.Sil{}, E.at(v, t, d, n), K.Oven{q}):
  +sb = {M.left(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(E.site(v), t), l), y) : M.Yes(B.stack_block(B.block_of(t)))}
  +pl = {M.right(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(E.site(v), t), l), y) : M.Yes(B.is_place(C.ahead_of(E.site(v), t), l))}
  push_on(v, fa, k, t, s, p, h, q, d, n, G.tn(G.turn_of(E.frame(v)), B.rot_of(t)), po, F.rests_east(E.dir(v, t, d), d, n, J.tray_rests(t, d, n, G.tn(G.turn_of(E.frame(v)), d), sb, po)),
    packs(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), E.apart_of(v, fa), E.s_at(v, k, t, s, p, h), l, u, F.f_at(v, l, u, q, c, hq), F.f_is(v, l, u, q, c, hq), sb, pl),
    F.fire_met(v, fa, k, t, s, p, h, l, u, q, c, hq, B.rot_of(t), J.side_some(B.touching(t, u), B.rot_of(t), C.stack_touch(C.ahead_of(E.site(v), t), t, u, E.site(v), l, F.f_at(v, l, u, q, c, hq), C.near_side(E.site(v), t, B.rot_of(t)), pl))))

def sil_side(m: Maybe<&2, Game.Rot>, +t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +a: C.Stop, +hu: {W.is_oven(B.block_of(u)) == True{} : Bool}, +e: M.Yes(CL.by_side(m, t, u, ts, M.Silicon{}, C.Stop{k, d, n}, l, a))) -> Empty:
  match m:
    case None{}:
      M.clash(e)
    case Some{+o}:
      +g = {C.gives(t, ts, k, d, o, M.Silicon{}) : Bool}
      +w = {CL.takes(u, ts, o, B.is_belt(B.block_of(t)), M.Silicon{}) : Bool}
      C.or_do(g && w, C.draws(B.block_of(t), u, M.Silicon{}), Empty, M.right(C.same_stop(C.arrive(B.block_of(u), l, o, n), a) && C.shallow(a), (g && w) || C.draws(B.block_of(t), u, M.Silicon{}), e),
        +y => M.clash(oven_takes(u, ts, o, B.is_belt(B.block_of(t)), M.Silicon{}, hu, M.right(g, w, y))),
        +y => F.oven_draws(u, B.block_of(t), M.Silicon{}, hu, y))

def sil_into(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +r: Game.Rot, +m: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)),
    +x: M.Yes(CL.hopped(t, u, E.site(v), M.Silicon{}, C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> E.carry(v, K.Sil{}, E.at(v, t, d, n), K.Oven{q}):
  +ts = {E.site(v) : +List<B.Tile>}
  +a = {CL.by_side(B.touching(t, u), t, u, ts, M.Silicon{}, C.Stop{k, d, n}, l, C.Stop{l, r, m}) : Bool}
  +b = {C.by_link(B.link_way(ts, t), C.Stop{l, r, m}) : Bool}
  +w = {C.by_stack(t, ts, l, C.Stop{l, r, m}) : Bool}
  C.or_do(a, b || w, E.carry(v, K.Sil{}, E.at(v, t, d, n), K.Oven{q}), x,
    +y => Empty.absurd(E.carry(v, K.Sil{}, E.at(v, t, d, n), K.Oven{q}), sil_side(B.touching(t, u), t, u, ts, k, d, n, l, C.Stop{l, r, m}, F.f_is(v, l, u, q, c, hq), y)),
    +y => C.or_do(b, w, E.carry(v, K.Sil{}, E.at(v, t, d, n), K.Oven{q}), y,
      +g => Empty.absurd(E.carry(v, K.Sil{}, E.at(v, t, d, n), K.Oven{q}), F.oven_span(B.block_of(u), F.f_is(v, l, u, q, c, hq), J.aim_span(B.link_way(ts, t), t, u, ts, l, r, m, F.f_at(v, l, u, q, c, hq), {==}, g))),
      +g => push(v, fa, k, t, s, p, h, l, u, q, c, hq, d, n, po, M.left(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(ts, t), l), C.same_stop(C.Stop{l, Game.East{}, 0n}, C.Stop{l, r, m}), g))))

def any_into(i: K.Item, +v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: F.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +r: Game.Rot, +m: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))),
    +x: M.Yes(CL.hopped(t, u, E.site(v), W.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> E.carry(v, i, E.at(v, t, d, n), K.Oven{q}):
  match i:
    case K.Coal{}:
      F.hop_into(v, fa, K.Coal{}, k, t, s, p, h, l, u, q, c, hq, d, n, r, m, {==}, po, ct, x)
    case K.Sand{}:
      F.hop_into(v, fa, K.Sand{}, k, t, s, p, h, l, u, q, c, hq, d, n, r, m, {==}, po, ct, x)
    case K.Sil{}:
      sil_into(v, fa, k, t, s, p, h, l, u, q, c, hq, d, n, r, m, po, x)

# ---- Any step ----

def oven_zero(b: B.Block, +d: Game.Rot, +n: Nat, +h: {W.is_oven(b) == True{} : Bool}, +p: M.Yes(I.poised(b, d, n))) -> {0n == n : Nat}:
  X.snd({Game.East{} == d : Game.Rot}, {0n == n : Nat}, T.east_is(d, n, (%F.oven_block(b, h) : M.Yes(I.poised(_, d, n))
    p)))

def stride(+v: E.Env, +fa: E.Facts(v), +ov: X.Ovens(v), +i: K.Item, +k: Nat, +t: B.Tile, w: X.Spot, +g: X.Good(v, k, t, w), +l: Nat, +u: B.Tile, z: X.Spot, +gz: X.Good(v, l, u, z), +d: Game.Rot, +n: Nat, +r: Game.Rot, +m: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)),
    +ct: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))), +e: M.Yes(CL.hopped(t, u, E.site(v), W.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> E.carry(v, i, E.stop(v, C.Stop{k, d, n}), E.stop(v, C.Stop{l, r, m})):
  match w z:
    case X.Sit{+s, +p} X.Sit{+s2, +p2}:
      %Equal.sym(K.Stop, E.stop(v, C.Stop{k, d, n}), E.at(v, t, d, n), E.stop_at(v, k, t, s, p, g, d, n)) : E.carry(v, i, _, E.stop(v, C.Stop{l, r, m}))
      %Equal.sym(K.Stop, E.stop(v, C.Stop{l, r, m}), E.at(v, u, r, m), E.stop_at(v, l, u, s2, p2, gz, r, m)) : E.carry(v, i, E.at(v, t, d, n), _)
      J.hop_own(v, fa, i, k, t, s, p, g, l, u, s2, p2, gz, d, n, r, m, po, ct, cu, e)
    case X.Sit{+s, +p} X.Oven{+q, +c}:
      %Equal.sym(K.Stop, E.stop(v, C.Stop{k, d, n}), E.at(v, t, d, n), E.stop_at(v, k, t, s, p, g, d, n)) : E.carry(v, i, _, E.stop(v, C.Stop{l, r, m}))
      %Equal.sym(K.Stop, E.stop(v, C.Stop{l, r, m}), K.Oven{q}, X.stop_oven(v, ov, l, u, q, c, gz, r, m)) : E.carry(v, i, E.at(v, t, d, n), _)
      any_into(i, v, fa, k, t, s, p, g, l, u, q, c, gz, d, n, r, m, po, ct, e)
    case X.Sit{+s, +p} X.Out{+b, +x, +y, +o, +l0, +u0, +z0, +q0}:
      %Equal.sym(K.Stop, E.stop(v, C.Stop{k, d, n}), E.at(v, t, d, n), E.stop_at(v, k, t, s, p, g, d, n)) : E.carry(v, i, _, E.stop(v, C.Stop{l, r, m}))
      %Equal.sym(K.Stop, E.stop(v, C.Stop{l, r, m}), K.At{T.num_of(u0, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}, X.stop_out(v, l, u, b, x, y, o, l0, u0, z0, q0, gz, r, m, J.hop_poised(t, u, E.site(v), W.item_of(i), k, d, n, l, r, m, e))) : E.carry(v, i, E.at(v, t, d, n), _)
      to_out(v, fa, i, k, t, s, p, g, l, u, b, x, y, o, l0, u0, z0, q0, gz, d, n, r, m, po, e)
    case X.Oven{+q, +c} X.Sit{+s, +p}:
      %Equal.sym(K.Stop, E.stop(v, C.Stop{k, d, n}), K.Oven{q}, X.stop_oven(v, ov, k, t, q, c, g, d, n)) : E.carry(v, i, _, E.stop(v, C.Stop{l, r, m}))
      %Equal.sym(K.Stop, E.stop(v, C.Stop{l, r, m}), E.at(v, u, r, m), E.stop_at(v, l, u, s, p, gz, r, m)) : E.carry(v, i, K.Oven{q}, _)
      F.hop_out(v, fa, i, l, u, s, p, gz, k, t, q, c, g, r, m, d, cu, (%Equal.sym(Nat, 0n, n, oven_zero(B.block_of(t), d, n, F.f_is(v, k, t, q, c, g), po)) : M.Yes(CL.hopped(t, u, E.site(v), W.item_of(i), C.Stop{k, d, _}, l, C.Stop{l, r, m}))
        e))
    case X.Oven{+q, +c} X.Oven{+q2, +c2}:
      Empty.absurd(E.carry(v, i, E.stop(v, C.Stop{k, d, n}), E.stop(v, C.Stop{l, r, m})), oven_oven(t, u, E.site(v), W.item_of(i), k, d, n, l, r, m, F.f_is(v, k, t, q, c, g), F.f_is(v, l, u, q2, c2, gz), e))
    case X.Oven{+q, +c} X.Out{+b, +x, +y, +o, +l0, +u0, +z0, +q0}:
      Empty.absurd(E.carry(v, i, E.stop(v, C.Stop{k, d, n}), E.stop(v, C.Stop{l, r, m})), oven_out(v, k, t, q, c, g, l, u, b, x, y, o, l0, u0, z0, q0, gz, W.item_of(i), d, n, r, m, e))
    case X.Out{+b, +x, +y, +o, +l0, +u0, +z0, +q0} z:
      X.from_out(v, i, k, t, b, x, y, o, l0, u0, z0, q0, g, d, n, po, l, u, C.Stop{l, r, m}, e)
