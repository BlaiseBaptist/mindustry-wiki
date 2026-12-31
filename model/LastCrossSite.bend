import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Crossed.bend as Cr
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastBoarded.bend as BO
import ./LastCheck.bend as V
import ./LastFire.bend as F
import ./LastFits.bend as Fi
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastRim.bend as D
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as Y
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate

# The laws on the site of a strip for a print that may have a crossed inlet. Written by explore/columns/lift.py from LastPlaced,
# LastWalk, LastFits and LastBoarded: they asked for Chain.All (World, and each bridge outside has a link that holds); here
# World is enough.

# ---- The premise ----

def Laid(+v: E.Env) -> Data:
  M.Both(C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)), M.Yes(Z.all_here(B.shift(E.tiles_of(v)), E.frame(v), E.left(v), E.low(v))))

def laid_all(+v: E.Env, h: Laid(v)) -> C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)):
  (a, b) = h
  a

def laid_here(+v: E.Env, h: Laid(v)) -> M.Yes(Z.all_here(B.shift(E.tiles_of(v)), E.frame(v), E.left(v), E.low(v))):
  (a, b) = h
  b

# ---- Own blocks and inlets (LastPlaced) ----

def own_found(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: M.Yes(Nat.is_lt(k, E.own(v))), +nv: {C.is_void(B.block_of(t)) == False{} : Bool}) -> Z.Found(v, k, t):
  Z.own_place(v, k, t, e, lt, nv, Z.here_at(B.shift(E.tiles_of(v)), k, t, E.frame(v), E.left(v), E.low(v), Y.own_at(v, k, t, e, lt), laid_here(v, la)))

def dock(+v: E.Env, +la: Laid(v), +x: Nat, +y: Nat, +s: Game.Rot, h: C.Port(B.shift(E.tiles_of(v)), B.bounds(E.tiles_of(v)), x, y, s)) -> Z.Docked(v, x, y, s):
  (+i, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (+c, h4) = h3
  (+p, o) = h4
  +eg = {C.at_left(B.shift(E.tiles_of(v)), i, Y.rest_of(v), t, e) : C.At(E.site(v), i, t)}
  +lt = {C.at_short(B.shift(E.tiles_of(v)), i, t, e) : M.Yes(Nat.is_lt(i, E.own(v)))}
  Z.dock_found(v, x, y, s, i, t, lt, p, c, o, C.found_at(E.site(v), i, t, C.port_cell(x, y), eg, c, C.world_apart(E.tiles_of(v), E.ins_of(v), E.outs_of(v), laid_all(v, la))), own_found(v, la, i, t, eg, lt, Z.port_no_void(B.block_of(t), p)))

def dock_in(+v: E.Env, +la: Laid(v), +n: Nat, +p: P.Inlet, +e: C.InAt(E.ins_of(v), n, p)) -> Z.Docked(v, C.in_x(p), C.in_y(p), C.in_side(p)):
  dock(v, la, C.in_x(p), C.in_y(p), C.in_side(p), C.in_port(E.ins_of(v), n, E.tiles_of(v), B.bounds(E.tiles_of(v)), p, e, C.world_ins(E.tiles_of(v), E.ins_of(v), E.outs_of(v), laid_all(v, la))))

# ---- A bridge outside (LastWalk.Outer without its link: the block at the inlet is a bridge) ----

def Outer(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat) -> Data:
  M.Both(C.At(E.site(v), k, t), M.Both({Nat.is_lt(k, E.own(v)) == False{} : Bool}, M.Both(M.Yes(C.is_span(b)), M.Both({C.far_tile(b, x, y, s) == t : B.Tile}, M.Both(M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)), M.Both({C.find_at(E.site(v), C.port_cell(x, y), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>}, M.Both(E.Seated(v, l, u, z, q), M.Both(M.Yes(C.over_link(u, C.port_cell(x, y))), M.Yes(C.is_span(B.block_of(u)))))))))))

def o_at(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> C.At(E.site(v), k, t):
  (a0, r0) = h
  a0

def o_lt(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> {Nat.is_lt(k, E.own(v)) == False{} : Bool}:
  (a0, r0) = h
  (a1, r1) = r0
  a1

def o_sp(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> M.Yes(C.is_span(b)):
  (a0, r0) = h
  (a1, r1) = r0
  (a2, r2) = r1
  a2

def o_is(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> {C.far_tile(b, x, y, s) == t : B.Tile}:
  (a0, r0) = h
  (a1, r1) = r0
  (a2, r2) = r1
  (a3, r3) = r2
  a3

def o_eye(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)):
  (a0, r0) = h
  (a1, r1) = r0
  (a2, r2) = r1
  (a3, r3) = r2
  (a4, r4) = r3
  a4

def o_home(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> {C.find_at(E.site(v), C.port_cell(x, y), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>}:
  (a0, r0) = h
  (a1, r1) = r0
  (a2, r2) = r1
  (a3, r3) = r2
  (a4, r4) = r3
  (a5, r5) = r4
  a5

def o_seat(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> E.Seated(v, l, u, z, q):
  (a0, r0) = h
  (a1, r1) = r0
  (a2, r2) = r1
  (a3, r3) = r2
  (a4, r4) = r3
  (a5, r5) = r4
  (a6, r6) = r5
  a6

def o_over(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> M.Yes(C.over_link(u, C.port_cell(x, y))):
  (a0, r0) = h
  (a1, r1) = r0
  (a2, r2) = r1
  (a3, r3) = r2
  (a4, r4) = r3
  (a5, r5) = r4
  (a6, r6) = r5
  (a7, r7) = r6
  a7

def o_span(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> M.Yes(C.is_span(B.block_of(u))):
  (a0, r0) = h
  (a1, r1) = r0
  (a2, r2) = r1
  (a3, r3) = r2
  (a4, r4) = r3
  (a5, r5) = r4
  (a6, r6) = r5
  (a7, r7) = r6
  r7

def o_goal(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), C.port_cell(x, y)) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}:
  X.stands_on(u, E.frame(v), E.left(v), E.low(v), 4n+x, 4n+y, X.span_size(B.block_of(u), o_span(v, k, t, b, x, y, s, l, u, z, q, h)), o_over(v, k, t, b, x, y, s, l, u, z, q, h))

# ---- What stands at the inlet of a bridge outside is a bridge ----

def beam_belt(a: Bool, +c: B.Block, +nc: {C.is_span(c) == False{} : Bool}, +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), +h: {C.ext(B.belt_entry(a, c), x, y, s) == Some{t} : Maybe<&2, B.Tile>}) -> Empty:
  match a:
    case True{}:
      C.no_some(t, h)
    case False{}:
      Z.no_span(t, c, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(c, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), nc, sp)

def beam_host(u: B.Tile, -k: Nat, +rate: Rate.Rate, +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), +h: {C.ext(B.entry_kind(Some{B.Spot{k, u}}, s, rate), x, y, s) == Some{t} : Maybe<&2, B.Tile>}) -> M.Yes(C.is_span(B.block_of(u))):
  match u:
    case B.Tile{b, qx, qy, +rot, set, to, ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Node{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Conveyor{}:
          Empty.absurd(M.Yes(False{}), beam_belt(P.same_rot(rot, B.back(s)), B.Conveyor{}, {==}, x, y, s, t, sp, h))
        case B.Titanium{}:
          Empty.absurd(M.Yes(False{}), beam_belt(P.same_rot(rot, B.back(s)), B.Titanium{}, {==}, x, y, s, t, sp, h))
        case B.Armored{}:
          Empty.absurd(M.Yes(False{}), beam_belt(P.same_rot(rot, B.back(s)), B.Armored{}, {==}, x, y, s, t, sp, h))
        case B.Plastanium{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Junction{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Inverted{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Router{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Distributor{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Overflow{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Underflow{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Unloader{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Driver{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))
        case B.Void{}:
          Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))

def tile_in(m: Maybe<&2, B.Spot>, d: B.Tile) -> B.Tile:
  match m:
    case None{}:
      d
    case Some{B.Spot{k, t}}:
      t

def host_go(p: P.Inlet, +us: +List<B.Tile>, +k: Nat, +u: B.Tile, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), +f: {C.find_at(us, C.port_cell(C.in_x(p), C.in_y(p)), 0n) == Some{B.Spot{k, u}} : Maybe<&2, B.Spot>}, +h: {C.ext_in(us, p) == Some{t} : Maybe<&2, B.Tile>}) -> M.Yes(C.is_span(B.block_of(u))):
  match p:
    case P.Inlet{+x, +y, +s, i, +rate}:
      beam_host(u, k, rate, x, y, s, t, sp, (%f : {C.ext(B.entry_kind(_, s, rate), x, y, s) == Some{t} : Maybe<&2, B.Tile>}
        h))

# The same with the block that the site has there.
def host_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +p: P.Inlet, +l: Nat, +u: B.Tile, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), +h: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>}, +f: {C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>},
    st: C.Stand(tiles, ins, outs, C.in_x(p), C.in_y(p), C.in_side(p))) -> M.Yes(C.is_span(B.block_of(u))):
  (+i, h1) = st
  (+w, h2) = h1
  (eu, h3) = h2
  (eg, h4) = h3
  (o, h5) = h4
  (lt, h6) = h5
  (lo, h7) = h6
  (fu, fg) = h7
  %Equal.cong(Maybe<&2, B.Spot>, B.Tile, m => tile_in(m, w), Some{B.Spot{i, w}}, Some{B.Spot{l, u}}, Equal.trans(Maybe<&2, B.Spot>, Some{B.Spot{i, w}}, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), Some{B.Spot{l, u}}, Equal.sym(Maybe<&2, B.Spot>, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), Some{B.Spot{i, w}}, fg), f)) : M.Yes(C.is_span(B.block_of(_)))
  host_go(p, B.shift(tiles), i, w, t, sp, fu, h)

# ---- Where a block is found (Z.place) ----

def Good(+v: E.Env, +k: Nat, +t: B.Tile, w: X.Spot) -> Data:
  match w:
    case X.Sit{+s, +p}:
      E.Seated(v, k, t, s, p)
    case X.Oven{+q, +c}:
      F.Fired(v, k, t, q, c)
    case X.Out{+b, +x, +y, +s, +l, +u, +z, +q}:
      Outer(v, k, t, b, x, y, s, l, u, z, q)

def Found(+v: E.Env, +k: Nat, +t: B.Tile) -> Type:
  &w:X.Spot -> Good(v, k, t, w)

def loose(+v: E.Env, +k: Nat, +t: B.Tile, z: X.Spot, +g: X.Good(v, k, t, z)) -> Found(v, k, t):
  match z:
    case X.Sit{+s, +p}:
      (X.Sit{s, p}, g)
    case X.Oven{+q, +c}:
      (X.Oven{q, c}, g)
    case X.Out{+b, +x, +y, +s, +l, +u, +y1, +q}:
      (X.Out{b, x, y, s, l, u, y1, q}, (X.o_at(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_lt(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_sp(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_is(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_eye(v, k, t, b, x, y, s, l, u, y1, q, g),
        (X.o_home(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_seat(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_over(v, k, t, b, x, y, s, l, u, y1, q, g), X.o_span(v, k, t, b, x, y, s, l, u, y1, q, g))))))))))

def loosen(+v: E.Env, +k: Nat, +t: B.Tile, f: Z.Found(v, k, t)) -> Found(v, k, t):
  (+z, g) = f
  loose(v, k, t, z, g)

def as_out(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>}, +wo: C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)),
    +b: B.Block, +sb: M.Yes(C.is_span(b)), +eq: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +g: E.Seated(v, l, u, z, q), +o: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))), +lo: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), C.in_x(p), C.in_y(p), C.in_side(p))),
    +fi: {C.find_at(E.site(v), C.port_cell(C.in_x(p), C.in_y(p)), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>}) -> Found(v, k, t):
  (X.Out{b, C.in_x(p), C.in_y(p), C.in_side(p), l, u, z, q}, (e, (lt, (sb, (eq, (lo, (fi, (g, (o,
    host_at(E.tiles_of(v), E.ins_of(v), E.outs_of(v), p, l, u, t, sp, ex, fi, C.stand_in(E.tiles_of(v), E.ins_of(v), E.outs_of(v), wo, n, p, ep)))))))))))

def as_dock(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>}, +wo: C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)),
    +b: B.Block, +sb: M.Yes(C.is_span(b)), +eq: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, h: Z.Docked(v, C.in_x(p), C.in_y(p), C.in_side(p))) -> Found(v, k, t):
  (+l, a) = h
  (+u, c) = a
  (+z, d) = c
  (+q, f) = d
  (g, j) = f
  (o, m) = j
  (lo, fi) = m
  as_out(v, k, t, e, lt, sp, n, p, ep, ex, wo, b, sb, eq, l, u, z, q, g, o, lo, fi)

def as_ext(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>},
    +b: B.Block, +sb: M.Yes(C.is_span(b)), +eq: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}) -> Found(v, k, t):
  as_dock(v, k, t, e, lt, sp, n, p, ep, ex, laid_all(v, la), b, sb, eq, dock_in(v, la, n, p, ep))

def by_ext(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>}, x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Found(v, k, t):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (kb, eq) = z1
      Empty.absurd(Found(v, k, t), Z.no_span(t, b, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}), B.back(C.in_side(p)), None{}, eq, C.belt_no_span(b, kb), sp))
    case Inr{z}:
      (+b, z1) = z
      (kb, eq) = z1
      as_ext(v, la, k, t, e, lt, sp, n, p, ep, ex, b, kb, eq)

def by_led(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>}) -> Found(v, k, t):
  by_ext(v, la, k, t, e, lt, sp, n, p, ep, ex, C.ext_ways(p, B.shift(E.tiles_of(v)), t, ex))

def by_sort(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), h: Cr.Sort(E.tiles_of(v), E.ins_of(v), E.outs_of(v), k, t)) -> Found(v, k, t):
  match h:
    case Inl{+a}:
      loosen(v, k, t, Z.own_not(v, k, t, lt, (a, C.at_short(B.shift(E.tiles_of(v)), k, t, a))))
    case Inr{(ge, Inl{(lo, (+n, (+p, (+ep, ex))))})}:
      by_led(v, la, k, t, e, lt, sp, n, p, ep, ex)
    case Inr{(ge, Inr{Inl{Inl{a}}})}:
      loosen(v, k, t, Z.from_drain(v, k, t, sp, a))
    case Inr{(ge, Inr{Inl{Inr{a}}})}:
      loosen(v, k, t, Z.from_void(v, k, t, sp, a))
    case Inr{(ge, Inr{Inr{(hi, a)}})}:
      loosen(v, k, t, Z.from_supply(v, k, t, sp, a))

def pick(b: Bool, +v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == b : Bool}, +sp: M.Yes(b || C.is_span(B.block_of(t))), +nv: {C.is_void(B.block_of(t)) == False{} : Bool}) -> Found(v, k, t):
  match b:
    case True{}:
      loosen(v, k, t, own_found(v, la, k, t, e, lt, nv))
    case False{}:
      by_sort(v, la, k, t, e, lt, sp, Cr.kind(E.tiles_of(v), E.ins_of(v), E.outs_of(v), laid_all(v, la), k, t, e))

def place(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +st: M.Yes(Nat.is_lt(k, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), k))), +nv: {C.is_void(B.block_of(t)) == False{} : Bool}) -> Found(v, k, t):
  pick(Nat.is_lt(k, E.own(v)), v, la, k, t, e, {==}, (%e : M.Yes(Nat.is_lt(k, E.own(v)) || C.span_at(_))
    st), nv)

# ---- The view of the print fits the board that the trees start from (LastFits, LastBoarded) ----

def aim_out(+v: E.Env, +ks: +List<K.K>, +a: Fi.Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +k: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +ou: Outer(v, k, B.Tile{qb, tx, ty, qr, qi, qt, ql}, b, x, y, s, l, u, z, q),
    +st: M.Yes(Fi.straight(Fi.px(E.left(v), a), Fi.py(E.low(v), a), tx, ty)), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h))) -> Fi.Aim(v, ks, a, k, tx, ty):
  +t = {B.Tile{qb, tx, ty, qr, qi, qt, ql} : B.Tile}
  +g = {E.frame(v) : G.Frame}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +e = {G.at_of(q) : G.Cell}
  +no = {G.number_of(G.cells_of(g), e) : Nat}
  +se = {o_seat(v, k, t, b, x, y, s, l, u, z, q, ou) : E.Seated(v, l, u, z, q)}
  +si = {E.s_sits(v, l, u, z, q, se) : T.Sits(u, lx, ly, e)}
  +su = {o_span(v, k, t, b, x, y, s, l, u, z, q, ou) : M.Yes(C.is_span(B.block_of(u)))}
  +eq = {o_is(v, k, t, b, x, y, s, l, u, z, q, ou) : {C.far_tile(b, x, y, s) == t : B.Tile}}
  +sj = {Fi.join_at(G.seats_of(g), q, ks, g, a, w, h, E.s_in(v, l, u, z, q, se), Fi.span_one(B.block_of(u), su, G.size_of(q), E.s_size(v, l, u, z, q, se)), al) : M.Yes(Fi.seat_joins(ks, g, a, e, w, h))}
  +n0 = {(%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), k), Some{t}, o_at(v, k, t, b, x, y, s, l, u, z, q, ou)) : {W.no_of(G.cells_of(g), lx, ly, W.spot_of(_, Nat.is_lt(k, E.own(v)))) == no : Nat}
    %Equal.sym(Bool, Nat.is_lt(k, E.own(v)), False{}, o_lt(v, k, t, b, x, y, s, l, u, z, q, ou)) : {W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{t}, _)) == no : Nat}
    %eq : {W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{_}, False{})) == no : Nat}
    %Equal.sym(Game.Link, W.spot_of(Some{C.far_tile(b, x, y, s)}, False{}), C.port_cell(x, y), Y.far_spot(b, C.spot_out(x, y, s, C.G2{}), B.back(s), C.port_cell(x, y))) : {W.no_of(G.cells_of(g), lx, ly, _) == no : Nat}
    Equal.trans(Nat, W.no_of(G.cells_of(g), lx, ly, C.port_cell(x, y)), T.num_of(u, g, lx, ly), no, o_goal(v, k, t, b, x, y, s, l, u, z, q, ou), T.num_sits(u, g, lx, ly, e, si))) :
      {W.no_of(G.cells_of(g), lx, ly, W.spot_of(List.get(&2, B.Tile, E.site(v), k), Nat.is_lt(k, E.own(v)))) == no : Nat}}
  Fi.aim_far(e, v, ks, a, w, h, bx, k, no, qb, tx, ty, qr, qi, qt, ql, b, x, y, s, eq, Fi.over_one(u, lx, ly, e, x, y, si, X.span_size(B.block_of(u), su), o_over(v, k, t, b, x, y, s, l, u, z, q, ou)), o_eye(v, k, t, b, x, y, s, l, u, z, q, ou), n0, st,
    Fi.out_pick(s, ks, G.turn_of(g), a, e, no, w, h, M.right(Fi.joins(ks, G.turn_of(g), a, Fi.here(e), no), (Fi.joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.East{}) && Fi.joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.North{})) && (Fi.joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.West{}) && Fi.joins_out(ks, G.turn_of(g), a, e, no, w, h, Game.South{})), sj)))

def aim_found(+v: E.Env, +ks: +List<K.K>, +a: Fi.Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +k: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +sp: M.Yes(C.is_span(qb)),
    +st: M.Yes(Fi.straight(Fi.px(E.left(v), a), Fi.py(E.low(v), a), tx, ty)), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)), wh: X.Spot, go: Good(v, k, B.Tile{qb, tx, ty, qr, qi, qt, ql}, wh)) -> Fi.Aim(v, ks, a, k, tx, ty):
  match wh:
    case X.Sit{+s, +p}:
      Fi.aim_sit(v, ks, a, w, h, k, qb, tx, ty, qr, qi, qt, ql, s, p, go, sp, st, al)
    case X.Oven{+q, +c}:
      Empty.absurd(Fi.Aim(v, ks, a, k, tx, ty), Fi.no_span_oven(qb, sp, F.f_is(v, k, B.Tile{qb, tx, ty, qr, qi, qt, ql}, q, c, go)))
    case X.Out{+b, +x, +y, +s, +l, +u, +z, +q}:
      aim_out(v, ks, a, w, h, bx, k, qb, tx, ty, qr, qi, qt, ql, b, x, y, s, l, u, z, q, go, st, al)

def aim_open(+v: E.Env, +ks: +List<K.K>, +a: Fi.Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +k: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +sp: M.Yes(C.is_span(qb)),
    +st: M.Yes(Fi.straight(Fi.px(E.left(v), a), Fi.py(E.low(v), a), tx, ty)), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)), f: Found(v, k, B.Tile{qb, tx, ty, qr, qi, qt, ql})) -> Fi.Aim(v, ks, a, k, tx, ty):
  (wh, go) = f
  aim_found(v, ks, a, w, h, bx, k, qb, tx, ty, qr, qi, qt, ql, sp, st, al, wh, go)

def aim_of(+v: E.Env, +ks: +List<K.K>, +a: Fi.Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Laid(v), +b: B.Block, +gx: Nat, +gy: Nat, +k: Nat, +qb: B.Block, +tx: Nat, +ty: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +at: C.At(E.site(v), k, B.Tile{qb, tx, ty, qr, qi, qt, ql}), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)),
    +r1: Bool, +r2: Bool, +c: M.Yes(B.same_span(b, qb) && (Nat.is_eq(tx, gx) && (Nat.is_eq(ty, gy) && (Fi.straight(Fi.px(E.left(v), a), Fi.py(E.low(v), a), gx, gy) && (r1 && r2)))))) -> Fi.Aim(v, ks, a, k, gx, gy):
  +ax = {Fi.px(E.left(v), a) : Nat}
  +ay = {Fi.py(E.low(v), a) : Nat}
  +l1 = {B.same_span(b, qb) : Bool}
  +l2 = {Nat.is_eq(tx, gx) : Bool}
  +l3 = {Nat.is_eq(ty, gy) : Bool}
  +l4 = {Fi.straight(ax, ay, gx, gy) : Bool}
  +m1 = {M.right(l1, l2 && (l3 && (l4 && (r1 && r2))), c) : M.Yes(l2 && (l3 && (l4 && (r1 && r2))))}
  +m2 = {M.right(l2, l3 && (l4 && (r1 && r2)), m1) : M.Yes(l3 && (l4 && (r1 && r2)))}
  +ex = {C.nat_true(tx, gx, M.left(l2, l3 && (l4 && (r1 && r2)), m1)) : {tx == gx : Nat}}
  +ey = {C.nat_true(ty, gy, M.left(l3, l4 && (r1 && r2), m2)) : {ty == gy : Nat}}
  +sp = {Fi.same_kind(b, qb, M.left(l1, l2 && (l3 && (l4 && (r1 && r2))), c)) : M.Yes(C.is_span(qb))}
  %ex : Fi.Aim(v, ks, a, k, _, gy)
  %ey : Fi.Aim(v, ks, a, k, tx, _)
  aim_open(v, ks, a, w, h, bx, k, qb, tx, ty, qr, qi, qt, ql, sp, (%Equal.sym(Nat, tx, gx, ex) : M.Yes(Fi.straight(ax, ay, _, ty))
    (%Equal.sym(Nat, ty, gy, ey) : M.Yes(Fi.straight(ax, ay, gx, _))
      M.left(l4, r1 && r2, M.right(l3, l4 && (r1 && r2), m2)))), al, place(v, la, k, B.Tile{qb, tx, ty, qr, qi, qt, ql}, at, C.or_r(Nat.is_lt(k, E.own(v)), C.span_at(List.get(&2, B.Tile, E.site(v), k)), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), k), Some{B.Tile{qb, tx, ty, qr, qi, qt, ql}}, at) : M.Yes(C.span_at(_))
        sp)), Fi.no_span_void(qb, sp)))

def hit_kind(m: Maybe<&2, B.Spot>, +v: E.Env, +ks: +List<K.K>, +a: Fi.Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Laid(v), +pl: M.Yes(K.sub(Fi.plain(), ks)), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)), +b: B.Block, +gx: Nat, +gy: Nat, fo: PF.Found(E.site(v), m, gx, gy)) ->
    M.Yes(K.has(ks, W.link_kind(B.link_hit(m, b, Fi.px(E.left(v), a), Fi.py(E.low(v), a), gx, gy), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))):
  match m:
    case None{}:
      V.sub_has(Fi.plain(), ks, K.End{}, pl, {==})
    case Some{B.Spot{+k, B.Tile{+qb, +tx, +ty, +qr, +qi, +qt, +ql}}}:
      (+at, cv) = fo
      +ax = {Fi.px(E.left(v), a) : Nat}
      +ay = {Fi.py(E.low(v), a) : Nat}
      +r1 = {Nat.is_le(B.dist(ax, gx), B.reach(b)) : Bool}
      +r2 = {Nat.is_le(B.dist(ay, gy), B.reach(b)) && Bool.not(B.points_at(qt, ax, ay)) : Bool}
      Fi.way_kind(B.same_span(b, qb) && (Nat.is_eq(tx, gx) && (Nat.is_eq(ty, gy) && (Fi.straight(ax, ay, gx, gy) && (r1 && r2)))), v, ks, a, k, gx, gy, pl,
        c => aim_of(v, ks, a, w, h, bx, la, b, gx, gy, k, qb, tx, ty, qr, qi, qt, ql, at, al, r1, r2, c))

def bridge_kind(to: Maybe<&2, Game.Link>, +v: E.Env, +ks: +List<K.K>, +a: Fi.Spot, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Laid(v), +pl: M.Yes(K.sub(Fi.plain(), ks)), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), a, w, h)), +b: B.Block, +r: Game.Rot, +i: Maybe<&2, M.Item>, +ls: +List<Game.Link>) ->
    M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{b, Fi.px(E.left(v), a), Fi.py(E.low(v), a), r, i, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))):
  match to:
    case None{}:
      V.sub_has(Fi.plain(), ks, K.End{}, pl, {==})
    case Some{Game.Link{+gx, +gy}}:
      hit_kind(B.find(E.site(v), 0n, gx, gy), v, ks, a, w, h, bx, la, pl, al, b, gx, gy, PF.found(E.site(v), 0n, E.site(v), gx, gy, {==}))

def kind_has(b: B.Block, +v: E.Env, +ks: +List<K.K>, +i: Nat, +j: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Laid(v), +pl: M.Yes(K.sub(Fi.plain(), ks)), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), Fi.here(G.Cell{i, j}), w, h)), +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
    +c: M.Yes(M.inside(Nat.add(3n+E.left(v), i), x, B.size(b)) && M.inside(Nat.add(3n+E.low(v), j), y, B.size(b)))) -> M.Yes(K.has(ks, W.kind(B.Tile{b, x, y, r, it, to, ls}, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))):
  match b:
    case B.Smelter{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})
    case B.Node{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})
    case B.Conveyor{}:
      V.sub_has(Fi.plain(), ks, K.Belt{G.tn(G.turn_of(E.frame(v)), r)}, pl, Fi.has_belt(G.tn(G.turn_of(E.frame(v)), r)))
    case B.Titanium{}:
      V.sub_has(Fi.plain(), ks, K.Belt{G.tn(G.turn_of(E.frame(v)), r)}, pl, Fi.has_belt(G.tn(G.turn_of(E.frame(v)), r)))
    case B.Armored{}:
      V.sub_has(Fi.plain(), ks, K.Arm{G.tn(G.turn_of(E.frame(v)), r)}, pl, Fi.has_arm(G.tn(G.turn_of(E.frame(v)), r)))
    case B.Plastanium{}:
      V.sub_has(Fi.plain(), ks, W.tray_if(CL.loads_xy(B.docks_of(B.docks(E.site(v), Nil{})), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)), pl, Fi.has_tray(CL.loads_xy(B.docks_of(B.docks(E.site(v), Nil{})), E.site(v), x, y), G.tn(G.turn_of(E.frame(v)), r)))
    case B.Junction{}:
      V.sub_has(Fi.plain(), ks, K.Cross{}, pl, {==})
    case B.Bridge{}:
      +ex = {D.one_in(x, Nat.add(3n+E.left(v), i), M.left(M.inside(Nat.add(3n+E.left(v), i), x, 1n), M.inside(Nat.add(3n+E.low(v), j), y, 1n), c)) : {Nat.add(3n+E.left(v), i) == x : Nat}}
      +ey = {D.one_in(y, Nat.add(3n+E.low(v), j), M.right(M.inside(Nat.add(3n+E.left(v), i), x, 1n), M.inside(Nat.add(3n+E.low(v), j), y, 1n), c)) : {Nat.add(3n+E.low(v), j) == y : Nat}}
      %ex : M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{B.Bridge{}, _, y, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))
      %ey : M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{B.Bridge{}, Nat.add(3n+E.left(v), i), _, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))
      bridge_kind(to, v, ks, Fi.here(G.Cell{i, j}), w, h, bx, la, pl, al, B.Bridge{}, r, it, ls)
    case B.Phase{}:
      +ex = {D.one_in(x, Nat.add(3n+E.left(v), i), M.left(M.inside(Nat.add(3n+E.left(v), i), x, 1n), M.inside(Nat.add(3n+E.low(v), j), y, 1n), c)) : {Nat.add(3n+E.left(v), i) == x : Nat}}
      +ey = {D.one_in(y, Nat.add(3n+E.low(v), j), M.right(M.inside(Nat.add(3n+E.left(v), i), x, 1n), M.inside(Nat.add(3n+E.low(v), j), y, 1n), c)) : {Nat.add(3n+E.low(v), j) == y : Nat}}
      %ex : M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{B.Phase{}, _, y, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))
      %ey : M.Yes(K.has(ks, W.link_kind(B.link_way(E.site(v), B.Tile{B.Phase{}, Nat.add(3n+E.left(v), i), _, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))))
      bridge_kind(to, v, ks, Fi.here(G.Cell{i, j}), w, h, bx, la, pl, al, B.Phase{}, r, it, ls)
    case B.Sorter{}:
      V.sub_has(Fi.plain(), ks, K.Sort{B.same_set(it, M.Coal{}), B.same_set(it, M.Sand{}), B.same_set(it, M.Silicon{})}, pl, Fi.has_sort(B.same_set(it, M.Coal{}), B.same_set(it, M.Sand{}), B.same_set(it, M.Silicon{})))
    case B.Inverted{}:
      V.sub_has(Fi.plain(), ks, K.Sort{Bool.not(B.same_set(it, M.Coal{})), Bool.not(B.same_set(it, M.Sand{})), Bool.not(B.same_set(it, M.Silicon{}))}, pl, Fi.has_sort(Bool.not(B.same_set(it, M.Coal{})), Bool.not(B.same_set(it, M.Sand{})), Bool.not(B.same_set(it, M.Silicon{}))))
    case B.Router{}:
      V.sub_has(Fi.plain(), ks, K.Hub{}, pl, {==})
    case B.Distributor{}:
      V.sub_has(Fi.plain(), ks, K.Hub{}, pl, {==})
    case B.Overflow{}:
      V.sub_has(Fi.plain(), ks, K.Gate{}, pl, {==})
    case B.Underflow{}:
      V.sub_has(Fi.plain(), ks, K.Gate{}, pl, {==})
    case B.Unloader{}:
      V.sub_has(Fi.plain(), ks, K.Unl{H.lets(it, M.Coal{}), H.lets(it, M.Sand{}), H.lets(it, M.Silicon{})}, pl, Fi.has_unl(it))
    case B.Driver{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})
    case B.Void{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})

def cell_kind(m: Maybe<&2, B.Spot>, +v: E.Env, +ks: +List<K.K>, +i: Nat, +j: Nat, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Laid(v), +pl: M.Yes(K.sub(Fi.plain(), ks)), +al: M.Yes(Fi.all_join(G.seats_of(E.frame(v)), ks, E.frame(v), Fi.here(G.Cell{i, j}), w, h)),
    fo: PF.Found(E.site(v), m, Nat.add(3n+E.left(v), i), Nat.add(3n+E.low(v), j))) -> M.Yes(K.has(ks, W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))):
  match m:
    case None{}:
      V.sub_has(Fi.plain(), ks, K.Inert{}, pl, {==})
    case Some{B.Spot{+k, B.Tile{+b, +x, +y, +r, +it, +to, +ls}}}:
      (at, cv) = fo
      kind_has(b, v, ks, i, j, w, h, bx, la, pl, al, k, x, y, r, it, to, ls, cv)

def view_fits(ms: +List<K.Mask>, cs: +List<G.Cell>, +v: E.Env, +w: Nat, +h: Nat, +bx: {B.bounds(E.tiles_of(v)) == D.box(E.left(v), E.low(v), w, h) : B.Bounds}, +la: Laid(v), +wo: C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)), +y: M.Yes(Fi.cells_fine(ms, cs, E.frame(v), w, h))) ->
    V.Fits(W.view(cs, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v)), ms):
  match ms cs:
    case Nil{} Nil{}:
      Unit{}
    case Con{m, r} Nil{}:
      Empty.absurd(V.Fits(Nil{}, m <> r), M.clash(y))
    case Nil{} Con{c, q}:
      Empty.absurd(V.Fits(W.view(c <> q, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v)), Nil{}), M.clash(y))
    case Con{K.Mask{+ks, +e, +n, +a, +s}, +r} Con{G.Cell{+i, +j}, +q}:
      +g = {E.frame(v) : G.Frame}
      +u = {G.turn_of(g) : G.Turn}
      +c = {G.Cell{i, j} : G.Cell}
      +lx = {E.left(v) : Nat}
      +ly = {E.low(v) : Nat}
      +ti = {E.tiles_of(v) : +List<B.Tile>}
      +ip = {E.ins_of(v) : +List<P.Inlet>}
      +os = {E.outs_of(v) : +List<P.Outlet>}
      +k1 = {K.sub(Fi.plain(), ks) : Bool}
      +k2 = {Fi.all_join(G.seats_of(g), ks, g, Fi.here(c), w, h) : Bool}
      +p1 = {Fi.port_fine(e, w, h, c, G.un(u, Game.East{})) : Bool}
      +p2 = {Fi.port_fine(n, w, h, c, G.un(u, Game.North{})) : Bool}
      +p3 = {Fi.port_fine(a, w, h, c, G.un(u, Game.West{})) : Bool}
      +p4 = {Fi.port_fine(s, w, h, c, G.un(u, Game.South{})) : Bool}
      +mo = {Fi.cells_fine(r, q, g, w, h) : Bool}
      +hd = {M.left((k1 && k2) && ((p1 && p2) && (p3 && p4)), mo, y) : M.Yes((k1 && k2) && ((p1 && p2) && (p3 && p4)))}
      +hk = {M.left(k1 && k2, (p1 && p2) && (p3 && p4), hd) : M.Yes(k1 && k2)}
      +hp = {M.right(k1 && k2, (p1 && p2) && (p3 && p4), hd) : M.Yes((p1 && p2) && (p3 && p4))}
      (cell_kind(B.find(E.site(v), 0n, G.sx(lx, c), G.sy(ly, c)), v, ks, i, j, w, h, bx, la, M.left(k1, k2, hk), M.right(k1, k2, hk), PF.found(E.site(v), 0n, E.site(v), G.sx(lx, c), G.sy(ly, c), {==})),
        (BO.port_has(e, ti, ip, os, lx, ly, w, h, bx, wo, i, j, G.un(u, Game.East{}), M.left(p1, p2, M.left(p1 && p2, p3 && p4, hp))), (BO.port_has(n, ti, ip, os, lx, ly, w, h, bx, wo, i, j, G.un(u, Game.North{}), M.right(p1, p2, M.left(p1 && p2, p3 && p4, hp))),
          (BO.port_has(a, ti, ip, os, lx, ly, w, h, bx, wo, i, j, G.un(u, Game.West{}), M.left(p3, p4, M.right(p1 && p2, p3 && p4, hp))), (BO.port_has(s, ti, ip, os, lx, ly, w, h, bx, wo, i, j, G.un(u, Game.South{}), M.right(p3, p4, M.right(p1 && p2, p3 && p4, hp))),
            view_fits(r, q, v, w, h, bx, la, wo, M.right((k1 && k2) && ((p1 && p2) && (p3 && p4)), mo, y)))))))
