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
import ./LastStride.bend as Y
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P

# Every block of a trail has a place on the strip: a seat, a smelter, or outside an inlet.

def both(-b: Bool, +y: {b == True{} : Bool}, +n: {b == False{} : Bool}) -> Empty:
  M.clash(Equal.trans(Bool, False{}, b, True{}, Equal.sym(Bool, b, False{}, n), y))

# ---- Each own block is where the frame has a place for it ----

def on_cell(+x: Nat, +y: Nat, +lx: Nat, +ly: Nat, +c: G.Cell) -> Bool:
  Nat.is_eq(x, G.sx(lx, c)) && Nat.is_eq(y, G.sy(ly, c))

def some_seat(ps: +List<G.Seat>, +n: Nat, +x: Nat, +y: Nat, +lx: Nat, +ly: Nat) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{+p, r}:
      (Nat.is_eq(n, G.size_of(p)) && on_cell(x, y, lx, ly, G.at_of(p))) || some_seat(r, n, x, y, lx, ly)

def some_oven(os: +List<G.Cell>, +x: Nat, +y: Nat, +lx: Nat, +ly: Nat) -> Bool:
  match os:
    case Nil{}:
      False{}
    case Con{+c, r}:
      on_cell(x, y, lx, ly, c) || some_oven(r, x, y, lx, ly)

def here(t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat) -> Bool:
  match t:
    case B.Tile{+b, +x, +y, r, i, to, ls}:
      C.is_void(b) || ((W.is_oven(b) && some_oven(G.ovens_of(g), x, y, lx, ly)) || (Bool.not(W.is_oven(b)) && some_seat(G.seats_of(g), B.size(b), x, y, lx, ly)))

def all_here(ts: +List<B.Tile>, +g: G.Frame, +lx: Nat, +ly: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      here(t, g, lx, ly) && all_here(r, g, lx, ly)

def here_at(ts: +List<B.Tile>, k: Nat, +t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat, +e: C.At(ts, k, t), +h: M.Yes(all_here(ts, g, lx, ly))) -> M.Yes(here(t, g, lx, ly)):
  match ts k:
    case Nil{} 0n:
      Empty.absurd(M.Yes(here(t, g, lx, ly)), C.no_some(t, e))
    case Nil{} 1n+j:
      Empty.absurd(M.Yes(here(t, g, lx, ly)), C.no_some(t, e))
    case Con{+u, +r} 0n:
      %C.some_eq(u, t, e) : M.Yes(here(_, g, lx, ly))
      M.left(here(u, g, lx, ly), all_here(r, g, lx, ly), h)
    case Con{+u, +r} 1n++j:
      here_at(r, j, t, g, lx, ly, e, M.right(here(u, g, lx, ly), all_here(r, g, lx, ly), h))

def On(+x: Nat, +y: Nat, +lx: Nat, +ly: Nat, +c: G.Cell) -> Data:
  M.Both({x == G.sx(lx, c) : Nat}, {y == G.sy(ly, c) : Nat})

def on_true(+x: Nat, +y: Nat, +lx: Nat, +ly: Nat, +c: G.Cell, +h: M.Yes(on_cell(x, y, lx, ly, c))) -> On(x, y, lx, ly, c):
  (C.nat_true(x, G.sx(lx, c), M.left(Nat.is_eq(x, G.sx(lx, c)), Nat.is_eq(y, G.sy(ly, c)), h)), C.nat_true(y, G.sy(ly, c), M.right(Nat.is_eq(x, G.sx(lx, c)), Nat.is_eq(y, G.sy(ly, c)), h)))

def SeatOf(+ps: +List<G.Seat>, +n: Nat, +x: Nat, +y: Nat, +lx: Nat, +ly: Nat) -> Type:
  &s:Nat -> (&p:G.Seat -> M.Both({n == G.size_of(p) : Nat}, M.Both(On(x, y, lx, ly, G.at_of(p)), E.SeatNo(ps, s, p))))

def seat_more(+p: G.Seat, +r: +List<G.Seat>, +n: Nat, +x: Nat, +y: Nat, +lx: Nat, +ly: Nat, h: SeatOf(r, n, x, y, lx, ly)) -> SeatOf(p <> r, n, x, y, lx, ly):
  (s, a) = h
  (1n+s, a)

def seat_find(ps: +List<G.Seat>, +n: Nat, +x: Nat, +y: Nat, +lx: Nat, +ly: Nat, +h: M.Yes(some_seat(ps, n, x, y, lx, ly))) -> SeatOf(ps, n, x, y, lx, ly):
  match ps:
    case Nil{}:
      Empty.absurd(SeatOf(Nil{}, n, x, y, lx, ly), M.clash(h))
    case Con{+p, +r}:
      +a = {Nat.is_eq(n, G.size_of(p)) : Bool}
      +b = {on_cell(x, y, lx, ly, G.at_of(p)) : Bool}
      C.or_do(a && b, some_seat(r, n, x, y, lx, ly), SeatOf(p <> r, n, x, y, lx, ly), h,
        +z => (0n, (p, (C.nat_true(n, G.size_of(p), M.left(a, b, z)), (on_true(x, y, lx, ly, G.at_of(p), M.right(a, b, z)), {==})))),
        +z => seat_more(p, r, n, x, y, lx, ly, seat_find(r, n, x, y, lx, ly, z)))

def OvenOf(+os: +List<G.Cell>, +x: Nat, +y: Nat, +lx: Nat, +ly: Nat) -> Type:
  &q:Nat -> (&c:G.Cell -> M.Both(On(x, y, lx, ly, c), F.OvenNo(os, q, c)))

def oven_more(+c: G.Cell, +r: +List<G.Cell>, +x: Nat, +y: Nat, +lx: Nat, +ly: Nat, h: OvenOf(r, x, y, lx, ly)) -> OvenOf(c <> r, x, y, lx, ly):
  (s, a) = h
  (1n+s, a)

def oven_find(os: +List<G.Cell>, +x: Nat, +y: Nat, +lx: Nat, +ly: Nat, +h: M.Yes(some_oven(os, x, y, lx, ly))) -> OvenOf(os, x, y, lx, ly):
  match os:
    case Nil{}:
      Empty.absurd(OvenOf(Nil{}, x, y, lx, ly), M.clash(h))
    case Con{+c, +r}:
      C.or_do(on_cell(x, y, lx, ly, c), some_oven(r, x, y, lx, ly), OvenOf(c <> r, x, y, lx, ly), h,
        +z => (0n, (c, (on_true(x, y, lx, ly, c, z), {==}))), +z => oven_more(c, r, x, y, lx, ly, oven_find(r, x, y, lx, ly, z)))

# ---- The place of a block of the site ----

def Found(+v: E.Env, +k: Nat, +t: B.Tile) -> Type:
  &w:X.Spot -> X.Good(v, k, t, w)

def as_seat(+v: E.Env, +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(E.site(v), k, B.Tile{b, x, y, r, i, to, ls}), +lt: M.Yes(Nat.is_lt(k, E.own(v))), +nv: {C.is_void(b) == False{} : Bool}, +no: {W.is_oven(b) == False{} : Bool},
    h: SeatOf(G.seats_of(E.frame(v)), B.size(b), x, y, E.left(v), E.low(v))) -> Found(v, k, B.Tile{b, x, y, r, i, to, ls}):
  (+s, a) = h
  (+p, c) = a
  (n, d) = c
  (o, f) = d
  (X.Sit{s, p}, (e, (lt, (no, (nv, (o, (n, f)))))))

def as_oven(+v: E.Env, +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(E.site(v), k, B.Tile{b, x, y, r, i, to, ls}), +lt: M.Yes(Nat.is_lt(k, E.own(v))), +yo: {W.is_oven(b) == True{} : Bool},
    h: OvenOf(G.ovens_of(E.frame(v)), x, y, E.left(v), E.low(v))) -> Found(v, k, B.Tile{b, x, y, r, i, to, ls}):
  (+q, a) = h
  (+c, d) = a
  (o, f) = d
  (X.Oven{q, c}, (e, (lt, (yo, (o, f)))))

def off(b: Bool, +h: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{}:
      {==}

def own_place(+v: E.Env, +k: Nat, t: B.Tile, +e: C.At(E.site(v), k, t), +lt: M.Yes(Nat.is_lt(k, E.own(v))), +nv: {C.is_void(B.block_of(t)) == False{} : Bool}, +h: M.Yes(here(t, E.frame(v), E.left(v), E.low(v)))) -> Found(v, k, t):
  match t:
    case B.Tile{+b, +x, +y, +r, +i, +to, +ls}:
      +o = {some_oven(G.ovens_of(E.frame(v)), x, y, E.left(v), E.low(v)) : Bool}
      +s = {some_seat(G.seats_of(E.frame(v)), B.size(b), x, y, E.left(v), E.low(v)) : Bool}
      +g = {(%nv : M.Yes(_ || ((W.is_oven(b) && o) || (Bool.not(W.is_oven(b)) && s)))
        h) : M.Yes((W.is_oven(b) && o) || (Bool.not(W.is_oven(b)) && s))}
      C.or_do(W.is_oven(b) && o, Bool.not(W.is_oven(b)) && s, Found(v, k, B.Tile{b, x, y, r, i, to, ls}), g,
        +z => as_oven(v, k, b, x, y, r, i, to, ls, e, lt, M.left(W.is_oven(b), o, z), oven_find(G.ovens_of(E.frame(v)), x, y, E.left(v), E.low(v), M.right(W.is_oven(b), o, z))),
        +z => as_seat(v, k, b, x, y, r, i, to, ls, e, lt, nv, off(W.is_oven(b), M.left(Bool.not(W.is_oven(b)), s, z)), seat_find(G.seats_of(E.frame(v)), B.size(b), x, y, E.left(v), E.low(v), M.right(Bool.not(W.is_oven(b)), s, z))))

# What the walk needs of the print: its legal site with sound links outside, and a place for each block.
def Laid(+v: E.Env) -> Data:
  M.Both(C.All(E.tiles_of(v), E.ins_of(v), E.outs_of(v)), M.Yes(all_here(B.shift(E.tiles_of(v)), E.frame(v), E.left(v), E.low(v))))

def laid_all(+v: E.Env, h: Laid(v)) -> C.All(E.tiles_of(v), E.ins_of(v), E.outs_of(v)):
  (a, b) = h
  a

def laid_here(+v: E.Env, h: Laid(v)) -> M.Yes(all_here(B.shift(E.tiles_of(v)), E.frame(v), E.left(v), E.low(v))):
  (a, b) = h
  b

def own_found(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: M.Yes(Nat.is_lt(k, E.own(v))), +nv: {C.is_void(B.block_of(t)) == False{} : Bool}) -> Found(v, k, t):
  own_place(v, k, t, e, lt, nv, here_at(B.shift(E.tiles_of(v)), k, t, E.frame(v), E.left(v), E.low(v), Y.own_at(v, k, t, e, lt), laid_here(v, la)))

def port_no_void(b: B.Block, +h: M.Yes(B.is_port(b))) -> {C.is_void(b) == False{} : Bool}:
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
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      S.false_yes({True{} == False{} : Bool}, h)

def port_no_oven(b: B.Block, +h: M.Yes(B.is_port(b))) -> {W.is_oven(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      S.false_yes({True{} == False{} : Bool}, h)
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
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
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

# The port of an inlet or outlet and the seat of its block.
def Docked(+v: E.Env, +x: Nat, +y: Nat, +s: Game.Rot) -> Type:
  &l:Nat -> (&u:B.Tile -> (&z:Nat -> (&q:G.Seat -> M.Both(E.Seated(v, l, u, z, q), M.Both(M.Yes(C.over_link(u, C.port_cell(x, y))), M.Both(M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)), {C.find_at(E.site(v), C.port_cell(x, y), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>}))))))

def dock_it(+v: E.Env, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +lt: M.Yes(Nat.is_lt(l, E.own(v))), +pt: M.Yes(B.is_port(B.block_of(u))), +ov: M.Yes(C.over_link(u, C.port_cell(x, y))), +lo: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)), +fi: {C.find_at(E.site(v), C.port_cell(x, y), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>},
    w: X.Spot, g: X.Good(v, l, u, w)) -> Docked(v, x, y, s):
  match w:
    case X.Sit{+z, +q}:
      (l, (u, (z, (q, (g, (ov, (lo, fi)))))))
    case X.Oven{+q, +c}:
      Empty.absurd(Docked(v, x, y, s), both(W.is_oven(B.block_of(u)), F.f_is(v, l, u, q, c, g), port_no_oven(B.block_of(u), pt)))
    case X.Out{+b, +x1, +y1, +s1, +l1, +u1, +z1, +q1}:
      Empty.absurd(Docked(v, x, y, s), both(Nat.is_lt(l, E.own(v)), lt, X.o_lt(v, l, u, b, x1, y1, s1, l1, u1, z1, q1, g)))

def dock_found(+v: E.Env, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +lt: M.Yes(Nat.is_lt(l, E.own(v))), +pt: M.Yes(B.is_port(B.block_of(u))), +ov: M.Yes(C.over_link(u, C.port_cell(x, y))), +lo: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)), +fi: {C.find_at(E.site(v), C.port_cell(x, y), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>},
    f: Found(v, l, u)) -> Docked(v, x, y, s):
  (+w, g) = f
  dock_it(v, x, y, s, l, u, lt, pt, ov, lo, fi, w, g)

def dock(+v: E.Env, +la: Laid(v), +x: Nat, +y: Nat, +s: Game.Rot, h: C.Port(B.shift(E.tiles_of(v)), B.bounds(E.tiles_of(v)), x, y, s)) -> Docked(v, x, y, s):
  (+i, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (+c, h4) = h3
  (+p, o) = h4
  +eg = {C.at_left(B.shift(E.tiles_of(v)), i, Y.rest_of(v), t, e) : C.At(E.site(v), i, t)}
  +lt = {C.at_short(B.shift(E.tiles_of(v)), i, t, e) : M.Yes(Nat.is_lt(i, E.own(v)))}
  dock_found(v, x, y, s, i, t, lt, p, c, o, C.found_at(E.site(v), i, t, C.port_cell(x, y), eg, c, C.world_apart(E.tiles_of(v), E.ins_of(v), E.outs_of(v), C.world(E.tiles_of(v), E.ins_of(v), E.outs_of(v), laid_all(v, la)))), own_found(v, la, i, t, eg, lt, port_no_void(B.block_of(t), p)))

def dock_in(+v: E.Env, +la: Laid(v), +n: Nat, +p: P.Inlet, +e: C.InAt(E.ins_of(v), n, p)) -> Docked(v, C.in_x(p), C.in_y(p), C.in_side(p)):
  dock(v, la, C.in_x(p), C.in_y(p), C.in_side(p), C.in_port(E.ins_of(v), n, E.tiles_of(v), B.bounds(E.tiles_of(v)), p, e, C.world_ins(E.tiles_of(v), E.ins_of(v), E.outs_of(v), C.world(E.tiles_of(v), E.ins_of(v), E.outs_of(v), laid_all(v, la)))))

def dock_out(+v: E.Env, +la: Laid(v), +n: Nat, +p: P.Outlet, +e: C.OutAt(E.outs_of(v), n, p)) -> Docked(v, C.out_x(p), C.out_y(p), C.out_side(p)):
  dock(v, la, C.out_x(p), C.out_y(p), C.out_side(p), C.out_port(E.outs_of(v), n, E.tiles_of(v), B.bounds(E.tiles_of(v)), p, e, C.world_outs(E.tiles_of(v), E.ins_of(v), E.outs_of(v), C.world(E.tiles_of(v), E.ins_of(v), E.outs_of(v), laid_all(v, la)))))

# ---- Outside ----

def no_span(+q: B.Tile, +b: B.Block, +l: Game.Link, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +e: {B.outside(b, l, r, to) == q : B.Tile}, +n: {C.is_span(b) == False{} : Bool}, +h: M.Yes(C.is_span(B.block_of(q)))) -> Empty:
  M.clash((%n : M.Yes(_)
    (%C.outside_block(l, b, r, to) : M.Yes(C.is_span(_))
      (%Equal.sym(B.Tile, B.outside(b, l, r, to), q, e) : M.Yes(C.is_span(B.block_of(_)))
        h))))

def as_out(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +b: B.Block, +sb: M.Yes(C.is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +eq: {C.far_tile(b, x, y, s) == t : B.Tile}, h: Docked(v, x, y, s)) -> Found(v, k, t):
  (+l, a) = h
  (+u, c) = a
  (+z, d) = c
  (+q, f) = d
  (g, j) = f
  (o, m) = j
  (lo, fi) = m
  (X.Out{b, x, y, s, l, u, z, q}, (e, (lt, (sb, (eq, (lo, (fi, (g, (o,
    C.link_sure(t, E.site(v), C.is_span(B.block_of(t)), {==}, sp, C.linked_out(E.tiles_of(v), E.ins_of(v), E.outs_of(v), laid_all(v, la), k, t, e, A.le_of_lt_false(k, E.own(v), lt))))))))))))

def from_belt(+v: E.Env, +k: Nat, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), h: C.BeltIn(E.ins_of(v), t)) -> Found(v, k, t):
  (n, a) = h
  (+p, c) = a
  (e, d) = c
  (+b, f) = d
  (+k1, +eq) = f
  Empty.absurd(Found(v, k, t), no_span(t, b, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}), B.back(C.in_side(p)), None{}, eq, C.belt_no_span(b, k1), sp))

def from_span(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), h: C.SpanIn(E.ins_of(v), t)) -> Found(v, k, t):
  (+n, a) = h
  (+p, c) = a
  (+i, d) = c
  (+b, f) = d
  (+k1, eq) = f
  as_out(v, la, k, t, e, lt, sp, b, k1, C.in_x(p), C.in_y(p), C.in_side(p), eq, dock_in(v, la, n, p, i))

def from_drain(+v: E.Env, +k: Nat, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), h: C.BeltOut(E.outs_of(v), E.site(v), t)) -> Found(v, k, t):
  (n, a) = h
  (+p, c) = a
  (e, d) = c
  (+eq, f) = d
  Empty.absurd(Found(v, k, t), no_span(t, B.Conveyor{}, C.spot_out(C.out_x(p), C.out_y(p), C.out_side(p), C.G1{}), C.out_side(p), None{}, (%C.out_same(p) : {_ == t : B.Tile}
    eq), {==}, sp))

def from_supply(+v: E.Env, +k: Nat, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), h: C.Supply(E.ins_of(v), B.shift(E.tiles_of(v)), E.site(v), C.low(E.tiles_of(v), E.ins_of(v), E.outs_of(v)), t)) -> Found(v, k, t):
  (n, a) = h
  (+p, c) = a
  (e, d) = c
  (+eq, f) = d
  Empty.absurd(Found(v, k, t), no_span(t, B.Conveyor{}, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(B.shift(E.tiles_of(v)), p))), B.back(C.in_side(p)), None{}, eq, {==}, sp))

def from_void(+v: E.Env, +k: Nat, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), h: C.Voided(E.outs_of(v), t)) -> Found(v, k, t):
  (n, a) = h
  (+p, c) = a
  (+g, d) = c
  (e, eq) = d
  Empty.absurd(Found(v, k, t), no_span(t, B.Void{}, C.spot_out(C.out_x(p), C.out_y(p), C.out_side(p), g), C.out_side(p), None{}, Equal.trans(B.Tile, B.outside(B.Void{}, C.spot_out(C.out_x(p), C.out_y(p), C.out_side(p), g), C.out_side(p), None{}), C.void_tile(p, g), t, Equal.sym(B.Tile, C.void_tile(p, g), B.outside(B.Void{}, C.spot_out(C.out_x(p), C.out_y(p), C.out_side(p), g), C.out_side(p), None{}), C.void_same(p, g)), eq), {==}, sp))

def own_not(+v: E.Env, +k: Nat, +t: B.Tile, +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, h: C.At(B.shift(E.tiles_of(v)), k, t) & M.Yes(Nat.is_lt(k, B.tlen(B.shift(E.tiles_of(v)))))) -> Found(v, k, t):
  (a, b) = h
  Empty.absurd(Found(v, k, t), M.clash(Equal.trans(Bool, False{}, Nat.is_lt(k, E.own(v)), True{}, Equal.sym(Bool, Nat.is_lt(k, E.own(v)), False{}, lt), b)))

def by_role(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), h: C.Role(E.tiles_of(v), E.ins_of(v), E.outs_of(v), k, t)) -> Found(v, k, t):
  match h:
    case Inl{a}:
      own_not(v, k, t, lt, a)
    case Inr{Inl{(lo, Inl{a})}}:
      from_belt(v, k, t, sp, a)
    case Inr{Inl{(lo, Inr{Inl{a}})}}:
      from_span(v, la, k, t, e, lt, sp, a)
    case Inr{Inl{(lo, Inr{Inr{a}})}}:
      from_drain(v, k, t, sp, a)
    case Inr{Inr{Inl{(hi, a)}}}:
      from_supply(v, k, t, sp, a)
    case Inr{Inr{Inr{a}}}:
      from_void(v, k, t, sp, a)

def pick(b: Bool, +v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == b : Bool}, +sp: M.Yes(b || C.is_span(B.block_of(t))), +nv: {C.is_void(B.block_of(t)) == False{} : Bool}) -> Found(v, k, t):
  match b:
    case True{}:
      own_found(v, la, k, t, e, lt, nv)
    case False{}:
      by_role(v, la, k, t, e, lt, sp, C.role(E.tiles_of(v), E.ins_of(v), E.outs_of(v), C.world(E.tiles_of(v), E.ins_of(v), E.outs_of(v), laid_all(v, la)), k, t, e))

# A block on a list of ChainLoad (see Chain.stays) has a place.
def place(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +st: M.Yes(Nat.is_lt(k, E.own(v)) || C.span_at(List.get(&2, B.Tile, E.site(v), k))), +nv: {C.is_void(B.block_of(t)) == False{} : Bool}) -> Found(v, k, t):
  pick(Nat.is_lt(k, E.own(v)), v, la, k, t, e, {==}, (%e : M.Yes(Nat.is_lt(k, E.own(v)) || C.span_at(_))
    st), nv)
