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
import ./LastRim.bend as D
import ./LastSeat.bend as S
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastTake.bend as U
import ./LastView.bend as W
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./TrayTake.bend as TT

# One step of a trail, between any two places it can stand: an own block on its seat, a smelter, or
# the bridge outside an inlet, which on the strip stands on the place of that inlet.

# ---- Where a block stands ----

type Spot is Data:
  Sit{s: Nat, p: G.Seat}
  Oven{q: Nat, c: G.Cell}
  Out{b: B.Block, x: Nat, y: Nat, side: Game.Rot, l: Nat, u: B.Tile, z: Nat, q: G.Seat}

# Block k, the tile t, is the bridge b outside the inlet at x, y; the inlet is block l, the tile u.
def Outer(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat) -> Data:
  M.Both(C.At(E.site(v), k, t), M.Both({Nat.is_lt(k, E.own(v)) == False{} : Bool}, M.Both(M.Yes(C.is_span(b)), M.Both({C.far_tile(b, x, y, s) == t : B.Tile}, M.Both(M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), x, y, s)), M.Both({C.find_at(E.site(v), C.port_cell(x, y), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>}, M.Both(E.Seated(v, l, u, z, q), M.Both(M.Yes(C.over_link(u, C.port_cell(x, y))), M.Yes(Bool.not(C.no_way(B.link_way(E.site(v), t))))))))))))

def Good(+v: E.Env, +k: Nat, +t: B.Tile, w: Spot) -> Data:
  match w:
    case Sit{+s, +p}:
      E.Seated(v, k, t, s, p)
    case Oven{+q, +c}:
      F.Fired(v, k, t, q, c)
    case Out{+b, +x, +y, +s, +l, +u, +z, +q}:
      Outer(v, k, t, b, x, y, s, l, u, z, q)

def fst(-X: Data, -Y: Data, h: M.Both(X, Y)) -> X:
  (a, b) = h
  a

def snd(-X: Data, -Y: Data, h: M.Both(X, Y)) -> Y:
  (a, b) = h
  b

def good_at(+v: E.Env, +k: Nat, +t: B.Tile, w: Spot, h: Good(v, k, t, w)) -> C.At(E.site(v), k, t):
  match w:
    case Sit{+s, +p}:
      E.s_at(v, k, t, s, p, h)
    case Oven{+q, +c}:
      F.f_at(v, k, t, q, c, h)
    case Out{+b, +x, +y, +s, +l, +u, +z, +q}:
      (a, r) = h
      a

# ---- The stop on the strip ----

def sub_no(os: +List<G.Cell>, q: Nat, +cs: +List<G.Cell>, +k: Nat, +c: G.Cell, h: F.OvenNo(os, q, c), +n: G.Yes(G.numbered(os, cs, k))) -> {G.number_of(cs, c) == Nat.add(q, k) : Nat}:
  match os q:
    case Nil{} q:
      Empty.absurd({G.number_of(cs, c) == Nat.add(q, k) : Nat}, h)
    case Con{+o, +r} 0n:
      %h : {G.number_of(cs, _) == k : Nat}
      C.nat_true(G.number_of(cs, o), k, S.both_l(Nat.is_eq(G.number_of(cs, o), k), G.numbered(r, cs, 1n+k), n))
    case Con{+o, +r} 1n++i:
      +g0 = {sub_no(r, i, cs, 1n+k, c, h, S.both_r(Nat.is_eq(G.number_of(cs, o), k), G.numbered(r, cs, 1n+k), n)) : {G.number_of(cs, c) == Nat.add(i, 1n+k) : Nat}}
      %A.add_succ(i, k) : {G.number_of(cs, c) == _ : Nat}
      g0

def oven_at(u: B.Tile, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +c: G.Cell, h: T.Sits(u, lx, ly, c)) -> {W.no_of(cs, lx, ly, W.spot_of(Some{u}, True{})) == G.number_of(cs, c) : Nat}:
  match u:
    case B.Tile{b, +x, +y, r, i, None{}, ls}:
      (hx, hy) = h
      %Equal.sym(Nat, x, G.sx(lx, c), hx) : {G.cell_no(cs, lx, ly, _, y, 0n) == G.number_of(cs, c) : Nat}
      %Equal.sym(Nat, y, G.sy(ly, c), hy) : {G.cell_no(cs, lx, ly, G.sx(lx, c), _, 0n) == G.number_of(cs, c) : Nat}
      T.num_low(cs, lx, ly, c)
    case B.Tile{b, +x, +y, r, i, Some{l}, ls}:
      (hx, hy) = h
      %Equal.sym(Nat, x, G.sx(lx, c), hx) : {G.cell_no(cs, lx, ly, _, y, 0n) == G.number_of(cs, c) : Nat}
      %Equal.sym(Nat, y, G.sy(ly, c), hy) : {G.cell_no(cs, lx, ly, G.sx(lx, c), _, 0n) == G.number_of(cs, c) : Nat}
      T.num_low(cs, lx, ly, c)

def Ovens(+v: E.Env) -> Data:
  G.Yes(G.numbered(G.ovens_of(E.frame(v)), G.ovens_of(E.frame(v)), 0n))

def stop_oven(+v: E.Env, +ov: Ovens(v), +k: Nat, +t: B.Tile, +q: Nat, +c: G.Cell, +h: F.Fired(v, k, t, q, c), +d: Game.Rot, +n: Nat) -> {E.stop(v, C.Stop{k, d, n}) == K.Oven{q} : K.Stop}:
  +g = {E.frame(v) : G.Frame}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), k), Some{t}, F.f_at(v, k, t, q, c, h)) : {W.stop_in(_, Nat.is_lt(k, E.own(v)), g, lx, ly, d, n) == K.Oven{q} : K.Stop}
  %Equal.sym(Bool, Nat.is_lt(k, E.own(v)), True{}, F.f_lt(v, k, t, q, c, h)) : {W.stop_in(Some{t}, _, g, lx, ly, d, n) == K.Oven{q} : K.Stop}
  %Equal.sym(Bool, W.is_oven(B.block_of(t)), True{}, F.f_is(v, k, t, q, c, h)) : {W.stop_if(_, W.no_of(G.ovens_of(g), lx, ly, W.spot_of(Some{t}, True{})), K.At{W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{t}, True{})), W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}) == K.Oven{q} : K.Stop}
  %Equal.sym(Nat, W.no_of(G.ovens_of(g), lx, ly, W.spot_of(Some{t}, True{})), q, Equal.trans(Nat, W.no_of(G.ovens_of(g), lx, ly, W.spot_of(Some{t}, True{})), G.number_of(G.ovens_of(g), c), q, oven_at(t, G.ovens_of(g), lx, ly, c, F.f_sits(v, k, t, q, c, h)),
    (%A.add_zero(q) : {G.number_of(G.ovens_of(g), c) == _ : Nat}
      sub_no(G.ovens_of(g), q, G.ovens_of(g), 0n, c, F.f_no(v, k, t, q, c, h), ov)))) : {K.Oven{_} == K.Oven{q} : K.Stop}
  {==}

# The place of an inlet, by the bridge outside it.
def far_rest(+k: Nat, +d: Game.Rot, +n: Nat, h: M.Yes(K.east(d, n))) -> {K.At{k, Game.East{}, n} == K.At{k, Game.East{}, 0n} : K.Stop}:
  %snd({Game.East{} == d : Game.Rot}, {0n == n : Nat}, T.east_is(d, n, h)) : {K.At{k, Game.East{}, _} == K.At{k, Game.East{}, 0n} : K.Stop}
  {==}

def far_stop(b: B.Block, +sp: M.Yes(C.is_span(b)), l: Game.Link, +s: Game.Rot, +m: Game.Link, +g: G.Frame, +lx: Nat, +ly: Nat, +d: Game.Rot, +n: Nat, +dn: M.Yes(K.east(d, n))) ->
    {W.stop_in(Some{B.outside(b, l, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}:
  match b l:
    case B.Smelter{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Smelter{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Node{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Node{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Conveyor{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Conveyor{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Titanium{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Titanium{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Armored{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Armored{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Plastanium{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Plastanium{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Junction{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Junction{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Bridge{} Game.Link{x, y}:
      far_rest(W.no_of(G.cells_of(g), lx, ly, m), d, n, dn)
    case B.Phase{} Game.Link{x, y}:
      far_rest(W.no_of(G.cells_of(g), lx, ly, m), d, n, dn)
    case B.Sorter{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Sorter{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Inverted{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Inverted{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Router{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Router{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Distributor{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Distributor{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Overflow{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Overflow{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Underflow{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Underflow{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Unloader{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Unloader{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Driver{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Driver{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)
    case B.Void{} Game.Link{x, y}:
      S.false_yes({W.stop_in(Some{B.outside(B.Void{}, Game.Link{x, y}, s, Some{m})}, False{}, g, lx, ly, d, n) == K.At{W.no_of(G.cells_of(g), lx, ly, m), Game.East{}, 0n} : K.Stop}, sp)

def span_size(b: B.Block, +h: M.Yes(C.is_span(b))) -> {B.size(b) == 1n : Nat}:
  match b:
    case B.Smelter{}:
      S.false_yes({B.size(B.Smelter{}) == 1n : Nat}, h)
    case B.Node{}:
      S.false_yes({B.size(B.Node{}) == 1n : Nat}, h)
    case B.Conveyor{}:
      S.false_yes({B.size(B.Conveyor{}) == 1n : Nat}, h)
    case B.Titanium{}:
      S.false_yes({B.size(B.Titanium{}) == 1n : Nat}, h)
    case B.Armored{}:
      S.false_yes({B.size(B.Armored{}) == 1n : Nat}, h)
    case B.Plastanium{}:
      S.false_yes({B.size(B.Plastanium{}) == 1n : Nat}, h)
    case B.Junction{}:
      S.false_yes({B.size(B.Junction{}) == 1n : Nat}, h)
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      S.false_yes({B.size(B.Sorter{}) == 1n : Nat}, h)
    case B.Inverted{}:
      S.false_yes({B.size(B.Inverted{}) == 1n : Nat}, h)
    case B.Router{}:
      S.false_yes({B.size(B.Router{}) == 1n : Nat}, h)
    case B.Distributor{}:
      S.false_yes({B.size(B.Distributor{}) == 1n : Nat}, h)
    case B.Overflow{}:
      S.false_yes({B.size(B.Overflow{}) == 1n : Nat}, h)
    case B.Underflow{}:
      S.false_yes({B.size(B.Underflow{}) == 1n : Nat}, h)
    case B.Unloader{}:
      S.false_yes({B.size(B.Unloader{}) == 1n : Nat}, h)
    case B.Driver{}:
      S.false_yes({B.size(B.Driver{}) == 1n : Nat}, h)
    case B.Void{}:
      S.false_yes({B.size(B.Void{}) == 1n : Nat}, h)

def span_east(b: B.Block, +d: Game.Rot, +n: Nat, +h: M.Yes(C.is_span(b)), +p: M.Yes(I.poised(b, d, n))) -> M.Yes(K.east(d, n)):
  match b:
    case B.Smelter{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Node{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Conveyor{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Titanium{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Armored{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Plastanium{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Junction{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Bridge{}:
      p
    case B.Phase{}:
      p
    case B.Sorter{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Inverted{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Router{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Distributor{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Overflow{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Underflow{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Unloader{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Driver{}:
      S.false_yes(M.Yes(K.east(d, n)), h)
    case B.Void{}:
      S.false_yes(M.Yes(K.east(d, n)), h)

def span_not_oven(b: B.Block, +h: M.Yes(C.is_span(b))) -> {W.is_oven(b) == False{} : Bool}:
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

def span_steers(b: B.Block, +h: M.Yes(C.is_span(b))) -> {W.steers(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      S.false_yes({W.steers(B.Smelter{}) == False{} : Bool}, h)
    case B.Node{}:
      S.false_yes({W.steers(B.Node{}) == False{} : Bool}, h)
    case B.Conveyor{}:
      S.false_yes({W.steers(B.Conveyor{}) == False{} : Bool}, h)
    case B.Titanium{}:
      S.false_yes({W.steers(B.Titanium{}) == False{} : Bool}, h)
    case B.Armored{}:
      S.false_yes({W.steers(B.Armored{}) == False{} : Bool}, h)
    case B.Plastanium{}:
      S.false_yes({W.steers(B.Plastanium{}) == False{} : Bool}, h)
    case B.Junction{}:
      S.false_yes({W.steers(B.Junction{}) == False{} : Bool}, h)
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      S.false_yes({W.steers(B.Sorter{}) == False{} : Bool}, h)
    case B.Inverted{}:
      S.false_yes({W.steers(B.Inverted{}) == False{} : Bool}, h)
    case B.Router{}:
      S.false_yes({W.steers(B.Router{}) == False{} : Bool}, h)
    case B.Distributor{}:
      S.false_yes({W.steers(B.Distributor{}) == False{} : Bool}, h)
    case B.Overflow{}:
      S.false_yes({W.steers(B.Overflow{}) == False{} : Bool}, h)
    case B.Underflow{}:
      S.false_yes({W.steers(B.Underflow{}) == False{} : Bool}, h)
    case B.Unloader{}:
      S.false_yes({W.steers(B.Unloader{}) == False{} : Bool}, h)
    case B.Driver{}:
      S.false_yes({W.steers(B.Driver{}) == False{} : Bool}, h)
    case B.Void{}:
      S.false_yes({W.steers(B.Void{}) == False{} : Bool}, h)

# A 1x1 block that covers a place stands on it.
def stands_on(u: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat, +x: Nat, +y: Nat, +one: {B.size(B.block_of(u)) == 1n : Nat}, +h: M.Yes(C.over_link(u, Game.Link{x, y}))) -> {G.cell_no(G.cells_of(g), lx, ly, x, y, 0n) == T.num_of(u, g, lx, ly) : Nat}:
  match u:
    case B.Tile{+b, +a, +c, r, i, to, ls}:
      +w = {(%one : M.Yes(M.inside(x, a, _) && M.inside(y, c, _))
        h) : M.Yes(M.inside(x, a, 1n) && M.inside(y, c, 1n))}
      %Equal.sym(Nat, x, a, D.one_in(a, x, M.left(M.inside(x, a, 1n), M.inside(y, c, 1n), w))) : {G.cell_no(G.cells_of(g), lx, ly, _, y, 0n) == G.cell_no(G.cells_of(g), lx, ly, a, c, 0n) : Nat}
      %Equal.sym(Nat, y, c, D.one_in(c, y, M.right(M.inside(x, a, 1n), M.inside(y, c, 1n), w))) : {G.cell_no(G.cells_of(g), lx, ly, a, _, 0n) == G.cell_no(G.cells_of(g), lx, ly, a, c, 0n) : Nat}
      {==}

# ---- The parts of Outer ----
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

def o_way(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> M.Yes(Bool.not(C.no_way(B.link_way(E.site(v), t)))):
  (a0, r0) = h
  (a1, r1) = r0
  (a2, r2) = r1
  (a3, r3) = r2
  (a4, r4) = r3
  (a5, r5) = r4
  (a6, r6) = r5
  (a7, r7) = r6
  r7

# ---- A bridge outside, and the inlet's own block ----

def home_is(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: Outer(v, k, t, b, x, y, s, l, u, z, q), +a: C.Stop, +w: M.Yes(C.by_link(B.link_way(E.site(v), t), a))) -> M.Both(M.Yes(C.is_span(B.block_of(u))), M.Yes(C.same_stop(C.body(l), a))):
  C.link_home(C.spot_out(x, y, s, C.G2{}), b, B.back(s), x, y, E.site(v), l, u, a, o_home(v, k, t, b, x, y, s, l, u, z, q, h), (%Equal.sym(B.Tile, C.far_tile(b, x, y, s), t, o_is(v, k, t, b, x, y, s, l, u, z, q, h)) : M.Yes(C.by_link(B.link_way(E.site(v), _), a))
    w))

def home_span(m: Maybe<&2, B.Way>, +v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: Outer(v, k, t, b, x, y, s, l, u, z, q), +em: {B.link_way(E.site(v), t) == m : Maybe<&2, B.Way>}, +w: M.Yes(Bool.not(C.no_way(m)))) -> M.Yes(C.is_span(B.block_of(u))):
  match m:
    case None{}:
      S.false_yes(M.Yes(C.is_span(B.block_of(u))), w)
    case Some{B.Way{+c, +d}}:
      fst(M.Yes(C.is_span(B.block_of(u))), M.Yes(C.same_stop(C.body(l), C.body(c))), home_is(v, k, t, b, x, y, s, l, u, z, q, h, C.body(c), (%Equal.sym(Maybe<&2, B.Way>, B.link_way(E.site(v), t), Some{B.Way{c, d}}, em) : M.Yes(C.by_link(_, C.body(c)))
        C.stop_same(C.body(c)))))

def o_span(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> M.Yes(C.is_span(B.block_of(u))):
  home_span(B.link_way(E.site(v), t), v, k, t, b, x, y, s, l, u, z, q, h, {==}, o_way(v, k, t, b, x, y, s, l, u, z, q, h))

# The place that the strip gives to block k is that of the inlet.
def o_goal(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: Outer(v, k, t, b, x, y, s, l, u, z, q)) -> {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), C.port_cell(x, y)) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}:
  stands_on(u, E.frame(v), E.left(v), E.low(v), 4n+x, 4n+y, span_size(B.block_of(u), o_span(v, k, t, b, x, y, s, l, u, z, q, h)), o_over(v, k, t, b, x, y, s, l, u, z, q, h))

def far_span(b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot) -> {B.block_of(C.far_tile(b, x, y, s)) == b : B.Block}:
  C.outside_block(C.spot_out(x, y, s, C.G2{}), b, B.back(s), Some{C.port_cell(x, y)})

def o_east(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: Outer(v, k, t, b, x, y, s, l, u, z, q), +d: Game.Rot, +n: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n))) -> M.Yes(K.east(d, n)):
  span_east(b, d, n, o_sp(v, k, t, b, x, y, s, l, u, z, q, h), (%far_span(b, x, y, s) : M.Yes(I.poised(_, d, n))
    (%Equal.sym(B.Tile, C.far_tile(b, x, y, s), t, o_is(v, k, t, b, x, y, s, l, u, z, q, h)) : M.Yes(I.poised(B.block_of(_), d, n))
      po)))

def stop_out(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: Outer(v, k, t, b, x, y, s, l, u, z, q), +d: Game.Rot, +n: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n))) ->
    {E.stop(v, C.Stop{k, d, n}) == K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n} : K.Stop}:
  +g = {E.frame(v) : G.Frame}
  %o_goal(v, k, t, b, x, y, s, l, u, z, q, h) : {E.stop(v, C.Stop{k, d, n}) == K.At{_, Game.East{}, 0n} : K.Stop}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), k), Some{t}, o_at(v, k, t, b, x, y, s, l, u, z, q, h)) : {W.stop_in(_, Nat.is_lt(k, E.own(v)), g, E.left(v), E.low(v), d, n) == K.At{W.no_of(G.cells_of(g), E.left(v), E.low(v), C.port_cell(x, y)), Game.East{}, 0n} : K.Stop}
  %Equal.sym(Bool, Nat.is_lt(k, E.own(v)), False{}, o_lt(v, k, t, b, x, y, s, l, u, z, q, h)) : {W.stop_in(Some{t}, _, g, E.left(v), E.low(v), d, n) == K.At{W.no_of(G.cells_of(g), E.left(v), E.low(v), C.port_cell(x, y)), Game.East{}, 0n} : K.Stop}
  %o_is(v, k, t, b, x, y, s, l, u, z, q, h) : {W.stop_in(Some{_}, False{}, g, E.left(v), E.low(v), d, n) == K.At{W.no_of(G.cells_of(g), E.left(v), E.low(v), C.port_cell(x, y)), Game.East{}, 0n} : K.Stop}
  far_stop(b, o_sp(v, k, t, b, x, y, s, l, u, z, q, h), C.spot_out(x, y, s, C.G2{}), B.back(s), C.port_cell(x, y), g, E.left(v), E.low(v), d, n, o_east(v, k, t, b, x, y, s, l, u, z, q, h, d, n, po))

# The stop in the middle of an own bridge.
def stop_home(+v: E.Env, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: E.Seated(v, l, u, z, q), +su: M.Yes(C.is_span(B.block_of(u)))) -> {E.stop(v, C.body(l)) == K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n} : K.Stop}:
  %Equal.sym(K.Stop, E.stop(v, C.Stop{l, Game.East{}, 0n}), E.at(v, u, Game.East{}, 0n), E.stop_at(v, l, u, z, q, h, Game.East{}, 0n)) : {_ == K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n} : K.Stop}
  %Equal.sym(Bool, W.steers(B.block_of(u)), False{}, span_steers(B.block_of(u), su)) : {K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), W.dir_if(_, G.tn(G.turn_of(E.frame(v)), Game.East{})), 0n} == K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n} : K.Stop}
  {==}

# From the bridge outside an item gets only into the inlet's block, and there it is already on the strip.
def from_out(+v: E.Env, +i: K.Item, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: Outer(v, k, t, b, x, y, s, l, u, z, q), +d: Game.Rot, +n: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +j: Nat, +w: B.Tile, +a: C.Stop,
    +e: M.Yes(CL.hopped(t, w, E.site(v), W.item_of(i), C.Stop{k, d, n}, j, a))) -> E.carry(v, i, E.stop(v, C.Stop{k, d, n}), E.stop(v, a)):
  +eq = {o_is(v, k, t, b, x, y, s, l, u, z, q, h) : {C.far_tile(b, x, y, s) == t : B.Tile}}
  +li = {(%eq : M.Yes(C.by_link(B.link_way(E.site(v), _), a))
    CL.span_step(C.spot_out(x, y, s, C.G2{}), b, B.back(s), Some{C.port_cell(x, y)}, w, E.site(v), W.item_of(i), k, d, n, j, a, o_sp(v, k, t, b, x, y, s, l, u, z, q, h), (%Equal.sym(B.Tile, C.far_tile(b, x, y, s), t, eq) : M.Yes(Bool.not(C.no_way(B.link_way(E.site(v), _))))
      o_way(v, k, t, b, x, y, s, l, u, z, q, h)), (%Equal.sym(B.Tile, C.far_tile(b, x, y, s), t, eq) : M.Yes(CL.hopped(_, w, E.site(v), W.item_of(i), C.Stop{k, d, n}, j, a))
        e))) : M.Yes(C.by_link(B.link_way(E.site(v), t), a))}
  %C.stop_true(C.body(l), a, snd(M.Yes(C.is_span(B.block_of(u))), M.Yes(C.same_stop(C.body(l), a)), home_is(v, k, t, b, x, y, s, l, u, z, q, h, a, li))) : E.carry(v, i, E.stop(v, C.Stop{k, d, n}), E.stop(v, _))
  %Equal.sym(K.Stop, E.stop(v, C.Stop{k, d, n}), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}, stop_out(v, k, t, b, x, y, s, l, u, z, q, h, d, n, po)) : E.carry(v, i, _, E.stop(v, C.body(l)))
  %Equal.sym(K.Stop, E.stop(v, C.body(l)), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}, stop_home(v, l, u, z, q, o_seat(v, k, t, b, x, y, s, l, u, z, q, h), o_span(v, k, t, b, x, y, s, l, u, z, q, h))) : E.carry(v, i, K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}, _)
  R.stay(i, E.foot(v), E.view(v), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n})
