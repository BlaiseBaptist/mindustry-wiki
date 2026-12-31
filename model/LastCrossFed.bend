import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastBright.bend as BR
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastCrossBoard.bend as CB
import ./LastCrossEmpty.bend as CQ
import ./LastCrossLone.bend as CO
import ./LastCrossPair.bend as CP
import ./LastCrossShut.bend as CX
import ./LastCrossSite.bend as CS
import ./LastCrossWalk.bend as CC
import ./LastEnds.bend as En
import ./LastFire.bend as F
import ./LastFits.bend as Fi
import ./LastGood.bend as GO
import ./LastPlace.bend as G
import ./LastShape.bend as N
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./LastWorks.bend as WO
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./ReachPrint.bend as RP
import ./Served.bend as Sv
import ./SharedSize.bend as SS

# A print of the ten shapes with a crossed inlet, whose four smelters all have coal, sand, light and a way out for the silicon:
# there is none.

# ---- The four smelters ----

# Block k of the print is smelter number `no` of the frame.
def Oven(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +no: Nat) -> Type:
  &k:Nat -> (&u:B.Tile -> (C.At(B.shift(tiles), k, u) & (F.Fired(N.env(t, tiles, ins, outs), k, u, no, WO.as_cell(WO.spot(t, no))) & M.Yes(SS.corner(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, no))))))

def fired_go(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +no: Nat, +on: F.OvenNo(G.ovens_of(N.frame(t)), no, WO.as_cell(WO.spot(t, no))), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(B.shift(tiles), k, B.Tile{b, x, y, r, it, to, ls}),
    s: M.Both(M.Yes(PF.smelts(b)), T.Sits(B.Tile{b, x, y, r, it, to, ls}, N.left_of(tiles), N.low_of(tiles), WO.as_cell(WO.spot(t, no))))) -> F.Fired(N.env(t, tiles, ins, outs), k, B.Tile{b, x, y, r, it, to, ls}, no, WO.as_cell(WO.spot(t, no))):
  (+sm, si) = s
  (C.in_site(tiles, ins, outs, k, B.Tile{b, x, y, r, it, to, ls}, e), (C.at_short(B.shift(tiles), k, B.Tile{b, x, y, r, it, to, ls}, e), ((%Equal.sym(B.Block, b, B.Smelter{}, WO.oven_of(b, sm)) : {W.is_oven(_) == True{} : Bool}
    {==}), (si, on))))

def fired(u: B.Tile, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +no: Nat, +on: F.OvenNo(G.ovens_of(N.frame(t)), no, WO.as_cell(WO.spot(t, no))), +k: Nat, +e: C.At(B.shift(tiles), k, u), +co: M.Yes(SS.corner(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, no)))) -> F.Fired(N.env(t, tiles, ins, outs), k, u, no, WO.as_cell(WO.spot(t, no))):
  match u:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      fired_go(t, tiles, ins, outs, no, on, k, b, x, y, r, it, to, ls, e, WO.sits_of(WO.spot(t, no), b, x, y, r, it, to, ls, N.left_of(tiles), N.low_of(tiles), co))

def oven_of(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +no: Nat, +on: F.OvenNo(G.ovens_of(N.frame(t)), no, WO.as_cell(WO.spot(t, no))), +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), +co: M.Yes(SS.corner(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, no)))) -> Oven(t, tiles, ins, outs, no):
  (k, (u, (e, (fired(u, t, tiles, ins, outs, no, on, k, e, co), co))))

def oven_at(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +no: Nat, +on: F.OvenNo(G.ovens_of(N.frame(t)), no, WO.as_cell(WO.spot(t, no))), s: WO.Stands(B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, no))) -> Oven(t, tiles, ins, outs, no):
  (+k, s1) = s
  (+u, s2) = s1
  (+e, co0) = s2
  oven_of(t, tiles, ins, outs, no, on, k, u, e, co0)

def oven(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +sh: N.Shaped(t, tiles), +no: Nat, +lt: M.Yes(Nat.is_lt(no, 4n))) -> Oven(t, tiles, ins, outs, no):
  +c = {WO.spot(t, no) : SS.Cell}
  oven_at(t, tiles, ins, outs, no, WO.spot_no(t, no, lt), WO.stands(B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c, WO.every_has(N.corners(t), B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c, WO.spot_in(t, no, lt), WO.shaped_every(t, tiles, sh))))

def solid(u: B.Tile, +h: M.Yes(PF.sm(u))) -> M.Yes(C.is_oven_block(B.block_of(u))):
  %Equal.sym(B.Block, B.block_of(u), B.Smelter{}, WO.oven_of(B.block_of(u), h)) : M.Yes(C.is_oven_block(_))
  {==}

def firm(+u: B.Tile, +h: M.Yes(PF.sm(u))) -> {C.is_void(B.block_of(u)) == False{} : Bool}:
  %Equal.sym(B.Block, B.block_of(u), B.Smelter{}, WO.oven_of(B.block_of(u), h)) : {C.is_void(_) == False{} : Bool}
  {==}

# ---- What each gets ----

def maker_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +k: Nat, at: M.Yes(Nat.is_lt(k, C.own(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))) & M.Yes(Fl.sm_at(C.places(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), k))) -> M.Yes(CL.maker(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k)):
  (l, s) = at
  Sv.all_makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, hk, k, l, s)

# It is a maker: enough of them are, and the print has no other smelters than it needs.
def maker(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), +sm: M.Yes(PF.sm(u))) -> M.Yes(CL.maker(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k)):
  maker_go(w, h, tiles, ins, outs, grid, hk, k, Sv.own_at(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k, u, e, sm))

# Its list for a raw item.
def Trail(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +it: M.Item, +k: Nat) -> Type:
  &r:+List<C.Stop> -> CL.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), it, C.body(k), r)

def raw_trail(i: K.Item, +rw: M.Yes(K.raw(i)), +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +k: Nat, x: CL.Trailed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k)) -> Trail(tiles, ins, outs, W.item_of(i), k):
  match i:
    case K.Coal{}:
      (co, x1) = x
      co
    case K.Sand{}:
      (co, x1) = x
      (sa, si) = x1
      sa
    case K.Sil{}:
      Empty.absurd(Trail(tiles, ins, outs, M.Silicon{}, k), M.clash(rw))

def sil_trail(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +k: Nat, x: CL.Trailed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k)) -> &r:+List<C.Stop> -> CL.Lives(True{}, Nil{}, C.ground(tiles, ins, outs), M.Silicon{}, C.body(k), r):
  (co, x1) = x
  (sa, si) = x1
  si

def can_oven(i: K.Item, +rw: M.Yes(K.raw(i)), +u: B.Tile, +k: Nat, +ts: +List<B.Tile>) -> M.Yes(C.can(B.Smelter{}, u, ts, k, W.item_of(i))):
  match i:
    case K.Coal{}:
      {==}
    case K.Sand{}:
      {==}
    case K.Sil{}:
      Empty.absurd(M.Yes(C.can(B.Smelter{}, u, ts, k, M.Silicon{})), M.clash(rw))

def can_tile(i: K.Item, +rw: M.Yes(K.raw(i)), +u: B.Tile, +k: Nat, +ts: +List<B.Tile>, +sm: M.Yes(PF.sm(u))) -> M.Yes(C.can(B.block_of(u), u, ts, k, W.item_of(i))):
  %Equal.sym(B.Block, B.block_of(u), B.Smelter{}, WO.oven_of(B.block_of(u), sm)) : M.Yes(C.can(_, u, ts, k, W.item_of(i)))
  can_oven(i, rw, u, k, ts)

def can_raw(i: K.Item, +rw: M.Yes(K.raw(i)), +u: B.Tile, +k: Nat, +ts: +List<B.Tile>, +e: C.At(ts, k, u), +sm: M.Yes(PF.sm(u))) -> M.Yes(C.carries(ts, W.item_of(i), C.body(k))):
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, k), Some{u}, e) : M.Yes(C.can_at(_, ts, k, W.item_of(i)))
  can_tile(i, rw, u, k, ts, sm)

def fed_walk(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +i: K.Item, +rw: M.Yes(K.raw(i)), +n: Nat, +p: P.Inlet, +du: CC.Duo(N.env(t, tiles, ins, outs), n, p, i), +no: Nat, +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), +hq: F.Fired(N.env(t, tiles, ins, outs), k, u, no, WO.as_cell(WO.spot(t, no))), +sm: M.Yes(PF.sm(u)), +r: +List<C.Stop>, +l: CL.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), W.item_of(i), C.body(k), r)) -> V.Served(N.foot(t), E.view(N.env(t, tiles, ins, outs)), i, no):
  %X.stop_oven(N.env(t, tiles, ins, outs), CO.g_ovens(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), k, u, no, WO.as_cell(WO.spot(t, no)), hq, Game.East{}, 0n) : R.Srv(i, N.foot(t), E.view(N.env(t, tiles, ins, outs)), _)
  WO.good_srv(N.env(t, tiles, ins, outs), i, k, CC.walk(r, N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g, i, rw, n, p, du, k, Game.East{}, 0n, u, e, firm(u, sm), can_raw(i, rw, u, k, C.ground(tiles, ins, outs), C.in_site(tiles, ins, outs, k, u, e), sm), l))

def fed_go(+w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +i: K.Item, +rw: M.Yes(K.raw(i)), +n: Nat, +p: P.Inlet, +du: CC.Duo(N.env(t, tiles, ins, outs), n, p, i), +no: Nat, +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), +hq: F.Fired(N.env(t, tiles, ins, outs), k, u, no, WO.as_cell(WO.spot(t, no))), +sm: M.Yes(PF.sm(u)), x: Trail(tiles, ins, outs, W.item_of(i), k)) -> V.Served(N.foot(t), E.view(N.env(t, tiles, ins, outs)), i, no):
  (+r, l) = x
  fed_walk(t, tiles, ins, outs, g, i, rw, n, p, du, no, k, u, e, hq, sm, r, l)

def fed_sm(+w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +i: K.Item, +rw: M.Yes(K.raw(i)), +n: Nat, +p: P.Inlet, +du: CC.Duo(N.env(t, tiles, ins, outs), n, p, i), +no: Nat, +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), +hq: F.Fired(N.env(t, tiles, ins, outs), k, u, no, WO.as_cell(WO.spot(t, no))), +sm: M.Yes(PF.sm(u))) -> V.Served(N.foot(t), E.view(N.env(t, tiles, ins, outs)), i, no):
  fed_go(w, h, grid, t, tiles, ins, outs, g, i, rw, n, p, du, no, k, u, e, hq, sm, raw_trail(i, rw, w, h, tiles, ins, outs, grid, k, CL.trailed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k, maker(w, h, tiles, ins, outs, grid, hk, k, u, e, sm))))

# The other item comes over the board.
def fed_at(+w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +i: K.Item, +rw: M.Yes(K.raw(i)), +n: Nat, +p: P.Inlet, +du: CC.Duo(N.env(t, tiles, ins, outs), n, p, i), +no: Nat, o: Oven(t, tiles, ins, outs, no)) -> V.Served(N.foot(t), E.view(N.env(t, tiles, ins, outs)), i, no):
  (+k, o1) = o
  (+u, o2) = o1
  (+e, o3) = o2
  (+hq, co0) = o3
  fed_sm(w, h, grid, t, tiles, ins, outs, g, hk, i, rw, n, p, du, no, k, u, e, hq, BR.corner_sm(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, no), co0))

def out_go(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +no: Nat, +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), +hq: F.Fired(N.env(t, tiles, ins, outs), k, u, no, WO.as_cell(WO.spot(t, no))), +sm: M.Yes(PF.sm(u)), x: &r:+List<C.Stop> -> CL.Lives(True{}, Nil{}, C.ground(tiles, ins, outs), M.Silicon{}, C.body(k), r)) -> CB.Out(N.foot(t), E.view(N.env(t, tiles, ins, outs)), no):
  (+r, l) = x
  CQ.emptied(r, N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g, k, u, no, WO.as_cell(WO.spot(t, no)), hq, e, solid(u, sm), l)

def out_sm(+w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +no: Nat, +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), +hq: F.Fired(N.env(t, tiles, ins, outs), k, u, no, WO.as_cell(WO.spot(t, no))), +sm: M.Yes(PF.sm(u))) -> CB.Out(N.foot(t), E.view(N.env(t, tiles, ins, outs)), no):
  out_go(t, tiles, ins, outs, g, no, k, u, e, hq, sm, sil_trail(w, h, tiles, ins, outs, grid, k, CL.trailed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k, maker(w, h, tiles, ins, outs, grid, hk, k, u, e, sm))))

# Its silicon goes to a tile.
def out_at(+w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +no: Nat, o: Oven(t, tiles, ins, outs, no)) -> CB.Out(N.foot(t), E.view(N.env(t, tiles, ins, outs)), no):
  (+k, o1) = o
  (+u, o2) = o1
  (+e, o3) = o2
  (+hq, co0) = o3
  out_sm(w, h, grid, t, tiles, ins, outs, g, hk, no, k, u, e, hq, BR.corner_sm(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, no), co0))

def lit_sm(+w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +no: Nat, +lt: M.Yes(Nat.is_lt(no, 4n)), +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), +co: M.Yes(SS.corner(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, no)))) -> M.Yes(Bool.not(K.dark(K.lamps(BR.lamps(t), no), V.single(E.view(N.env(t, tiles, ins, outs)))))):
  +sm = {BR.corner_sm(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, no), co) : M.Yes(PF.sm(u))}
  CO.lit_at(t, N.env(t, tiles, ins, outs), {==}, CO.g_facts(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), CO.g_laid(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), no, lt, u, co, BR.lit_of(B.shift(tiles), u, RP.powered_node(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k, u, e, sm, CL.maker_lit(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k, maker(w, h, tiles, ins, outs, grid, hk, k, u, e, sm)))))

# A node lights it.
def lit_at(+w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +no: Nat, +lt: M.Yes(Nat.is_lt(no, 4n)), o: Oven(t, tiles, ins, outs, no)) -> M.Yes(Bool.not(K.dark(K.lamps(BR.lamps(t), no), V.single(E.view(N.env(t, tiles, ins, outs)))))):
  (+k, o1) = o
  (+u, o2) = o1
  (+e, o3) = o2
  (hq, co0) = o3
  lit_sm(w, h, grid, t, tiles, ins, outs, g, hk, no, lt, k, u, e, co0)

def bright(m: Nat, +w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +sh: N.Shaped(t, tiles), +le: M.Yes(Nat.is_le(m, 4n))) -> M.Yes(V.bright(BR.lamps(t), V.single(E.view(N.env(t, tiles, ins, outs))), m)):
  match m:
    case 0n:
      {==}
    case 1n++k:
      +lt = {A.lt_of_succ_le(k, 4n, le) : M.Yes(Nat.is_lt(k, 4n))}
      M.joined(Bool.not(K.dark(K.lamps(BR.lamps(t), k), V.single(E.view(N.env(t, tiles, ins, outs))))), V.bright(BR.lamps(t), V.single(E.view(N.env(t, tiles, ins, outs))), k), lit_at(w, h, grid, t, tiles, ins, outs, g, hk, k, lt, oven(t, tiles, ins, outs, sh, k, lt)), bright(k, w, h, grid, t, tiles, ins, outs, g, hk, sh, A.le_trans(k, 1n+k, 4n, A.le_succ(k), le)))

# ---- The pair ----

def pair_go(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +i1: K.Item, +i2: K.Item, +ra: M.Yes(K.raw(i1)), +rb: M.Yes(K.raw(i2)), +ne: {K.item(i1, i2) == False{} : Bool}, +one: {B.inlets_of(ins, W.item_of(i1)) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(i1))), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +k: Nat, +u: B.Tile, +e: C.At(B.shift(tiles), k, u), x: Trail(tiles, ins, outs, W.item_of(i1), k)) -> CP.OnPair(t, E.view(N.env(t, tiles, ins, outs)), i2):
  (+r, l) = x
  CP.pair(t, tiles, ins, outs, g, i1, i2, ra, rb, ne, one, n, p, ep, si, cr, C.body(k), u, e, r, l)

# ---- The end ----

def pair_at(+w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +i1: K.Item, +i2: K.Item, +ra: M.Yes(K.raw(i1)), +rb: M.Yes(K.raw(i2)), +ne: {K.item(i1, i2) == False{} : Bool}, +one: {B.inlets_of(ins, W.item_of(i1)) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(i1))), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +no: Nat, o: Oven(t, tiles, ins, outs, no)) -> CP.OnPair(t, E.view(N.env(t, tiles, ins, outs)), i2):
  (+k, o1) = o
  (+u, o2) = o1
  (+e, o3) = o2
  (hq, co0) = o3
  pair_go(t, tiles, ins, outs, g, i1, i2, ra, rb, ne, one, n, p, ep, si, cr, k, u, e, raw_trail(i1, ra, w, h, tiles, ins, outs, grid, k, CL.trailed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k, maker(w, h, tiles, ins, outs, grid, hk, k, u, e, BR.corner_sm(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), WO.spot(t, no), co0)))))

def apart(a: K.Item, b: K.Item, +ne: {K.item(a, b) == False{} : Bool}) -> {M.same_item(W.item_of(a), W.item_of(b)) == False{} : Bool}:
  match a b:
    case K.Coal{} K.Coal{}:
      ne
    case K.Coal{} K.Sand{}:
      {==}
    case K.Coal{} K.Sil{}:
      {==}
    case K.Sand{} K.Coal{}:
      {==}
    case K.Sand{} K.Sand{}:
      ne
    case K.Sand{} K.Sil{}:
      {==}
    case K.Sil{} K.Coal{}:
      {==}
    case K.Sil{} K.Sand{}:
      {==}
    case K.Sil{} K.Sil{}:
      ne

def duo(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +i1: K.Item, +i2: K.Item, +ne: {K.item(i1, i2) == False{} : Bool}, +one: {B.inlets_of(ins, W.item_of(i1)) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(i1))), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)))) -> CC.Duo(N.env(t, tiles, ins, outs), n, p, i2):
  +eq = {CC.same_self(C.in_item(p), W.item_of(i1), si) : {C.in_item(p) == W.item_of(i1) : M.Item}}
  (ep, (cr, ((%Equal.sym(M.Item, C.in_item(p), W.item_of(i1), eq) : {M.same_item(_, W.item_of(i2)) == False{} : Bool}
    apart(i1, i2, ne)), (%Equal.sym(M.Item, C.in_item(p), W.item_of(i1), eq) : {B.inlets_of(ins, _) == 1n : Nat}
      one))))

def fits(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t))) -> V.Fits(E.view(N.env(t, tiles, ins, outs)), Fi.full(t)):
  CS.view_fits(Fi.full(t), G.cells_of(N.frame(t)), N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), En.e_box(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), CO.g_edges(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g)), CO.g_laid(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), CO.g_world(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), Fi.board_ok(t))

# p is the crossed inlet, for i1; the other item is i2.
def no_cross(+w: Nat, +h: Nat, +grid: +List<Game.Link>, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +g: CO.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t)), +hk: M.Yes(Nat.is_le(SS.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), CL.makers(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}))), +sh: N.Shaped(t, tiles), +i1: K.Item, +i2: K.Item, +ra: M.Yes(K.raw(i1)), +rb: M.Yes(K.raw(i2)), +ne: {K.item(i1, i2) == False{} : Bool}, +one: {B.inlets_of(ins, W.item_of(i1)) == 1n : Nat}, +two: {B.inlets_of(ins, W.item_of(i2)) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), W.item_of(i1))), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p)))) -> Empty:
  +du = {duo(t, tiles, ins, outs, i1, i2, ne, one, n, p, ep, si, cr) : CC.Duo(N.env(t, tiles, ins, outs), n, p, i2)}
  CX.shut(t, E.view(N.env(t, tiles, ins, outs)), i2, rb, pair_at(w, h, grid, t, tiles, ins, outs, g, hk, i1, i2, ra, rb, ne, one, n, p, ep, si, cr, 0n, oven(t, tiles, ins, outs, sh, 0n, {==})), fits(t, tiles, ins, outs, g),
    (+q => +lt => fed_at(w, h, grid, t, tiles, ins, outs, g, hk, i2, rb, n, p, du, q, oven(t, tiles, ins, outs, sh, q, lt)), (+q => +lt => out_at(w, h, grid, t, tiles, ins, outs, g, hk, q, oven(t, tiles, ins, outs, sh, q, lt)), +j => CO.lone_no(t, N.env(t, tiles, ins, outs), {==}, CO.g_facts(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), CO.g_laid(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t), g), j))),
    bright(4n, w, h, grid, t, tiles, ins, outs, g, hk, sh, {==}), GO.one_view(i2, rb, t, tiles, ins, outs, two))
