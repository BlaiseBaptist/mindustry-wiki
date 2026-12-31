import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastBoarded.bend as BO
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastCount.bend as CO
import ./LastFire.bend as F
import ./LastGive.bend as I
import ./LastHeld.bend as HE
import ./LastLone.bend as LO
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastSeat.bend as S
import ./LastShape.bend as N
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as Y
import ./LastStripTrail.bend as Q
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./LastWorks.bend as WO
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as SS
import ./Slope.bend as Sl
import ./TapGiven.bend as TG

# A tile of the strip with an unset unloader that gives to an outlet, beside smelters with few unloaders: then the
# print has such a tap (TapGiven.tapped), and TapGiven says that it leaks.

# ---- The unloader ----

def link_not(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +h: M.Yes(K.ask(K.Frees{}, W.link_kind(w, g, lx, ly, ts, n)))) -> Empty:
  match w:
    case None{}:
      M.clash(h)
    case Some{B.Way{k, d}}:
      M.clash(h)

def tray_not(b: Bool, +r: Game.Rot, +h: M.Yes(K.ask(K.Frees{}, W.tray_if(b, r)))) -> Empty:
  match b:
    case True{}:
      M.clash(h)
    case False{}:
      M.clash(h)

def set_no(it: Maybe<&2, M.Item>, +h: M.Yes(K.ask(K.Frees{}, K.Unl{H.lets(it, M.Coal{}), H.lets(it, M.Sand{}), H.lets(it, M.Silicon{})}))) -> M.Yes(TG.unset(it)):
  match it:
    case None{}:
      {==}
    case Some{i}:
      match i:
        case M.Coal{}:
          h
        case M.Sand{}:
          h
        case M.Silicon{}:
          h

def free_tile(t: B.Tile, +v: E.Env, +k: Nat, +h: M.Yes(K.ask(K.Frees{}, E.kind(v, t, k)))) -> M.Both(M.Yes(Fl.is_unl(B.block_of(t))), M.Yes(TG.unset(B.set_of(t)))):
  match t:
    case B.Tile{b, +x, +y, +r, +it, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Node{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Conveyor{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Titanium{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Armored{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Plastanium{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), tray_not(LO.lo(v, B.Tile{B.Plastanium{}, x, y, r, it, to, ls}), G.tn(G.turn_of(E.frame(v)), r), h))
        case B.Junction{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Bridge{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), link_not(B.link_way(E.site(v), B.Tile{B.Bridge{}, x, y, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), h))
        case B.Phase{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), link_not(B.link_way(E.site(v), B.Tile{B.Phase{}, x, y, r, it, to, ls}), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), h))
        case B.Sorter{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Inverted{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Router{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Distributor{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Overflow{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Underflow{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Unloader{}:
          ({==}, set_no(it, h))
        case B.Driver{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))
        case B.Void{}:
          Empty.absurd(M.Both(M.Yes(False{}), M.Yes(TG.unset(it))), M.clash(h))

# ---- The outlet ----

def port_head(x: Game.Rot, +c: G.Cell, -r: +List<G.Cell>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) ->
    {K.ports(V.single(W.view(c <> r, g, lx, ly, ts, n, ins, os)), 0n, x) == [W.port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), x))] : +List<K.Port>}:
  match x:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def port_view(cs: +List<G.Cell>, j: Nat, +x: Game.Rot, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +c: G.Cell, +e: {List.get(&2, G.Cell, cs, j) == Some{c} : Maybe<&2, G.Cell>}) ->
    {K.ports(V.single(W.view(cs, g, lx, ly, ts, n, ins, os)), j, x) == [W.port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), x))] : +List<K.Port>}:
  match cs j:
    case Nil{} 0n:
      T.no_cell(c, {Nil{} == [W.port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), x))] : +List<K.Port>}, e)
    case Nil{} 1n+i:
      T.no_cell(c, {Nil{} == [W.port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), x))] : +List<K.Port>}, e)
    case Con{+b, r} 0n:
      %T.some_cell(b, c, e) : {K.ports(V.single(W.view(b <> r, g, lx, ly, ts, n, ins, os)), 0n, x) == [W.port(ins, os, G.sx(lx, _), G.sy(ly, _), G.un(G.turn_of(g), x))] : +List<K.Port>}
      port_head(x, b, r, g, lx, ly, ts, n, ins, os)
    case Con{b, +r} 1n+i:
      port_view(r, i, x, g, lx, ly, ts, n, ins, os, c, e)

def way_out(a: Bool, b: Bool, c: Bool, +h: M.Yes(K.all_port(K.Outs{}, [W.port_by(a, b, c)]))) -> M.Yes(c):
  match a b c:
    case True{} b c:
      Empty.absurd(M.Yes(c), M.clash(h))
    case False{} True{} c:
      Empty.absurd(M.Yes(c), M.clash(h))
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      h

def port_under(os: +List<P.Outlet>, +tk: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +c: M.Yes(B.covers(tk, x, y)), +h: M.Yes(W.has_out(os, x, y, s))) -> M.Yes(TG.on_port(os, tk)):
  match os:
    case Nil{}:
      h
    case Con{P.Outlet{+u, +w, +d}, +r}:
      +a = {C.over_link(tk, C.port_cell(u, w)) : Bool}
      +q = {Nat.is_eq(4n+u, x) && Nat.is_eq(4n+w, y) : Bool}
      C.or_do(P.same_rot(s, d) && q, W.has_out(r, x, y, s), M.Yes(a || TG.on_port(r, tk)), h,
        +z => C.or_l(a, TG.on_port(r, tk), (%Equal.sym(Nat, 4n+u, x, C.nat_true(4n+u, x, M.left(Nat.is_eq(4n+u, x), Nat.is_eq(4n+w, y), M.right(P.same_rot(s, d), q, z)))) : M.Yes(B.covers(tk, _, 4n+w))
          (%Equal.sym(Nat, 4n+w, y, C.nat_true(4n+w, y, M.right(Nat.is_eq(4n+u, x), Nat.is_eq(4n+w, y), M.right(P.same_rot(s, d), q, z)))) : M.Yes(B.covers(tk, x, _))
            c))),
        +z => C.or_r(a, TG.on_port(r, tk), port_under(r, tk, x, y, s, c, z)))

def out_here(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +tk: B.Tile, +c: M.Yes(B.covers(tk, G.sx(E.left(v), CO.cell(v, j)), G.sy(E.low(v), CO.cell(v, j)))), +x: Game.Rot, +h: M.Yes(K.tap_out(E.foot(v), V.single(E.view(v)), j, x))) -> M.Yes(TG.on_port(E.outs_of(v), tk)):
  +a = {G.sx(E.left(v), CO.cell(v, j)) : Nat}
  +b = {G.sy(E.low(v), CO.cell(v, j)) : Nat}
  +s = {G.un(G.turn_of(E.frame(v)), x) : Game.Rot}
  +eg = {(%Equal.sym(G.Frame, E.frame(v), N.frame(t0), fr) : {List.get(&2, G.Cell, G.cells_of(_), j) == Some{T.cell_of(List.get(&2, G.Cell, G.cells_of(_), j))} : Maybe<&2, G.Cell>}
    HE.nth_is(t0, j, lt)) : {List.get(&2, G.Cell, G.cells_of(E.frame(v)), j) == Some{CO.cell(v, j)} : Maybe<&2, G.Cell>}}
  port_under(E.outs_of(v), tk, a, b, s, c, way_out(W.has_in(E.ins_of(v), M.Coal{}, a, b, s), W.has_in(E.ins_of(v), M.Sand{}, a, b, s), W.has_out(E.outs_of(v), a, b, s),
    (%port_view(G.cells_of(E.frame(v)), j, x, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v), CO.cell(v, j), eg) : M.Yes(K.all_port(K.Outs{}, _))
      M.right(K.is_rim(K.side(E.foot(v), j, x)), K.all_port(K.Outs{}, K.ports(V.single(E.view(v)), j, x)), h))))

# ---- The smelters ----

def Fires(+v: E.Env, +q: Nat, +c: G.Cell) -> Type:
  &l:Nat -> (&w:B.Tile -> F.Fired(v, l, w, q, c))

def sm_oven(b: B.Block, +h: M.Yes(PF.smelts(b))) -> {W.is_oven(b) == True{} : Bool}:
  match b:
    case B.Smelter{}:
      h
    case B.Node{}:
      h
    case B.Conveyor{}:
      h
    case B.Titanium{}:
      h
    case B.Armored{}:
      h
    case B.Plastanium{}:
      h
    case B.Junction{}:
      h
    case B.Bridge{}:
      h
    case B.Phase{}:
      h
    case B.Sorter{}:
      h
    case B.Inverted{}:
      h
    case B.Router{}:
      h
    case B.Distributor{}:
      h
    case B.Overflow{}:
      h
    case B.Underflow{}:
      h
    case B.Unloader{}:
      h
    case B.Driver{}:
      h
    case B.Void{}:
      h

def fire_is(u: B.Tile, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +q: Nat, +c: SS.Cell, +on: F.OvenNo(G.ovens_of(N.frame(t)), q, WO.as_cell(c)), +k: Nat, +e: C.At(B.shift(tiles), k, u), +co: M.Yes(SS.corner(u, 3n+N.left_of(tiles), 3n+N.low_of(tiles), c))) -> Fires(N.env(t, tiles, ins, outs), q, WO.as_cell(c)):
  match u:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      +s = {WO.sits_of(c, b, x, y, r, it, to, ls, N.left_of(tiles), N.low_of(tiles), co) : M.Both(M.Yes(PF.smelts(b)), T.Sits(B.Tile{b, x, y, r, it, to, ls}, N.left_of(tiles), N.low_of(tiles), WO.as_cell(c)))}
      +w = {B.Tile{b, x, y, r, it, to, ls} : B.Tile}
      (k, (w, (C.at_left(B.shift(tiles), k, Y.rest_of(N.env(t, tiles, ins, outs)), w, e), (C.at_short(B.shift(tiles), k, w, e), (sm_oven(b, X.fst(M.Yes(PF.smelts(b)), T.Sits(w, N.left_of(tiles), N.low_of(tiles), WO.as_cell(c)), s)), (X.snd(M.Yes(PF.smelts(b)), T.Sits(w, N.left_of(tiles), N.low_of(tiles), WO.as_cell(c)), s), on))))))

def fire_st(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +q: Nat, +c: SS.Cell, +on: F.OvenNo(G.ovens_of(N.frame(t)), q, WO.as_cell(c)), s: WO.Stands(B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c)) -> Fires(N.env(t, tiles, ins, outs), q, WO.as_cell(c)):
  (+k, s1) = s
  (+u, s2) = s1
  (+e, co) = s2
  fire_is(u, t, tiles, ins, outs, q, c, on, k, e, co)

# Smelter q of the strip is a block of the print.
def fires(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +s: N.Shaped(t, tiles), +q: Nat, +lt: M.Yes(Nat.is_lt(q, 4n))) -> Fires(N.env(t, tiles, ins, outs), q, WO.as_cell(WO.spot(t, q))):
  +c = {WO.spot(t, q) : SS.Cell}
  fire_st(t, tiles, ins, outs, q, c, WO.spot_no(t, q, lt), WO.stands(B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c, WO.every_has(N.corners(t), B.shift(tiles), 3n+N.left_of(tiles), 3n+N.low_of(tiles), c, WO.spot_in(t, q, lt), WO.shaped_every(t, tiles, s))))

# A cell with smelter q at a side touches it.
def by_oven(s: K.Side, +t: N.Ten, +c: G.Cell) -> Bool:
  match s:
    case K.Fire{+q}:
      Nat.is_lt(q, 4n) && Fl.touched(G.touch_at(0n, 0n, 1n, c, 2n, WO.as_cell(WO.spot(t, q))))
    case k:
      True{}

def by_ovens(t: N.Ten, j: Nat, x: Game.Rot, +lt: M.Yes(Nat.is_lt(j, 6n))) -> M.Yes(by_oven(K.side(N.foot(t), j, x), t, HE.nth(t, j))):
  match t j x:
    case N.ASwap{} 0n Game.East{}:
      {==}
    case N.ASwap{} 0n Game.North{}:
      {==}
    case N.ASwap{} 0n Game.West{}:
      {==}
    case N.ASwap{} 0n Game.South{}:
      {==}
    case N.ASwap{} 1n Game.East{}:
      {==}
    case N.ASwap{} 1n Game.North{}:
      {==}
    case N.ASwap{} 1n Game.West{}:
      {==}
    case N.ASwap{} 1n Game.South{}:
      {==}
    case N.ASwap{} 2n Game.East{}:
      {==}
    case N.ASwap{} 2n Game.North{}:
      {==}
    case N.ASwap{} 2n Game.West{}:
      {==}
    case N.ASwap{} 2n Game.South{}:
      {==}
    case N.ASwap{} 3n Game.East{}:
      {==}
    case N.ASwap{} 3n Game.North{}:
      {==}
    case N.ASwap{} 3n Game.West{}:
      {==}
    case N.ASwap{} 3n Game.South{}:
      {==}
    case N.ASwap{} 4n Game.East{}:
      {==}
    case N.ASwap{} 4n Game.North{}:
      {==}
    case N.ASwap{} 4n Game.West{}:
      {==}
    case N.ASwap{} 4n Game.South{}:
      {==}
    case N.ASwap{} 5n Game.East{}:
      {==}
    case N.ASwap{} 5n Game.North{}:
      {==}
    case N.ASwap{} 5n Game.West{}:
      {==}
    case N.ASwap{} 5n Game.South{}:
      {==}
    case N.ASwap{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.ASwap{}), 6n+m, x), N.ASwap{}, HE.nth(N.ASwap{}, 6n+m))), V.none_below(m, lt))
    case N.BSwap{} 0n Game.East{}:
      {==}
    case N.BSwap{} 0n Game.North{}:
      {==}
    case N.BSwap{} 0n Game.West{}:
      {==}
    case N.BSwap{} 0n Game.South{}:
      {==}
    case N.BSwap{} 1n Game.East{}:
      {==}
    case N.BSwap{} 1n Game.North{}:
      {==}
    case N.BSwap{} 1n Game.West{}:
      {==}
    case N.BSwap{} 1n Game.South{}:
      {==}
    case N.BSwap{} 2n Game.East{}:
      {==}
    case N.BSwap{} 2n Game.North{}:
      {==}
    case N.BSwap{} 2n Game.West{}:
      {==}
    case N.BSwap{} 2n Game.South{}:
      {==}
    case N.BSwap{} 3n Game.East{}:
      {==}
    case N.BSwap{} 3n Game.North{}:
      {==}
    case N.BSwap{} 3n Game.West{}:
      {==}
    case N.BSwap{} 3n Game.South{}:
      {==}
    case N.BSwap{} 4n Game.East{}:
      {==}
    case N.BSwap{} 4n Game.North{}:
      {==}
    case N.BSwap{} 4n Game.West{}:
      {==}
    case N.BSwap{} 4n Game.South{}:
      {==}
    case N.BSwap{} 5n Game.East{}:
      {==}
    case N.BSwap{} 5n Game.North{}:
      {==}
    case N.BSwap{} 5n Game.West{}:
      {==}
    case N.BSwap{} 5n Game.South{}:
      {==}
    case N.BSwap{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.BSwap{}), 6n+m, x), N.BSwap{}, HE.nth(N.BSwap{}, 6n+m))), V.none_below(m, lt))
    case N.CSwap{} 0n Game.East{}:
      {==}
    case N.CSwap{} 0n Game.North{}:
      {==}
    case N.CSwap{} 0n Game.West{}:
      {==}
    case N.CSwap{} 0n Game.South{}:
      {==}
    case N.CSwap{} 1n Game.East{}:
      {==}
    case N.CSwap{} 1n Game.North{}:
      {==}
    case N.CSwap{} 1n Game.West{}:
      {==}
    case N.CSwap{} 1n Game.South{}:
      {==}
    case N.CSwap{} 2n Game.East{}:
      {==}
    case N.CSwap{} 2n Game.North{}:
      {==}
    case N.CSwap{} 2n Game.West{}:
      {==}
    case N.CSwap{} 2n Game.South{}:
      {==}
    case N.CSwap{} 3n Game.East{}:
      {==}
    case N.CSwap{} 3n Game.North{}:
      {==}
    case N.CSwap{} 3n Game.West{}:
      {==}
    case N.CSwap{} 3n Game.South{}:
      {==}
    case N.CSwap{} 4n Game.East{}:
      {==}
    case N.CSwap{} 4n Game.North{}:
      {==}
    case N.CSwap{} 4n Game.West{}:
      {==}
    case N.CSwap{} 4n Game.South{}:
      {==}
    case N.CSwap{} 5n Game.East{}:
      {==}
    case N.CSwap{} 5n Game.North{}:
      {==}
    case N.CSwap{} 5n Game.West{}:
      {==}
    case N.CSwap{} 5n Game.South{}:
      {==}
    case N.CSwap{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.CSwap{}), 6n+m, x), N.CSwap{}, HE.nth(N.CSwap{}, 6n+m))), V.none_below(m, lt))
    case N.BSpin{} 0n Game.East{}:
      {==}
    case N.BSpin{} 0n Game.North{}:
      {==}
    case N.BSpin{} 0n Game.West{}:
      {==}
    case N.BSpin{} 0n Game.South{}:
      {==}
    case N.BSpin{} 1n Game.East{}:
      {==}
    case N.BSpin{} 1n Game.North{}:
      {==}
    case N.BSpin{} 1n Game.West{}:
      {==}
    case N.BSpin{} 1n Game.South{}:
      {==}
    case N.BSpin{} 2n Game.East{}:
      {==}
    case N.BSpin{} 2n Game.North{}:
      {==}
    case N.BSpin{} 2n Game.West{}:
      {==}
    case N.BSpin{} 2n Game.South{}:
      {==}
    case N.BSpin{} 3n Game.East{}:
      {==}
    case N.BSpin{} 3n Game.North{}:
      {==}
    case N.BSpin{} 3n Game.West{}:
      {==}
    case N.BSpin{} 3n Game.South{}:
      {==}
    case N.BSpin{} 4n Game.East{}:
      {==}
    case N.BSpin{} 4n Game.North{}:
      {==}
    case N.BSpin{} 4n Game.West{}:
      {==}
    case N.BSpin{} 4n Game.South{}:
      {==}
    case N.BSpin{} 5n Game.East{}:
      {==}
    case N.BSpin{} 5n Game.North{}:
      {==}
    case N.BSpin{} 5n Game.West{}:
      {==}
    case N.BSpin{} 5n Game.South{}:
      {==}
    case N.BSpin{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.BSpin{}), 6n+m, x), N.BSpin{}, HE.nth(N.BSpin{}, 6n+m))), V.none_below(m, lt))
    case N.ASpin{} 0n Game.East{}:
      {==}
    case N.ASpin{} 0n Game.North{}:
      {==}
    case N.ASpin{} 0n Game.West{}:
      {==}
    case N.ASpin{} 0n Game.South{}:
      {==}
    case N.ASpin{} 1n Game.East{}:
      {==}
    case N.ASpin{} 1n Game.North{}:
      {==}
    case N.ASpin{} 1n Game.West{}:
      {==}
    case N.ASpin{} 1n Game.South{}:
      {==}
    case N.ASpin{} 2n Game.East{}:
      {==}
    case N.ASpin{} 2n Game.North{}:
      {==}
    case N.ASpin{} 2n Game.West{}:
      {==}
    case N.ASpin{} 2n Game.South{}:
      {==}
    case N.ASpin{} 3n Game.East{}:
      {==}
    case N.ASpin{} 3n Game.North{}:
      {==}
    case N.ASpin{} 3n Game.West{}:
      {==}
    case N.ASpin{} 3n Game.South{}:
      {==}
    case N.ASpin{} 4n Game.East{}:
      {==}
    case N.ASpin{} 4n Game.North{}:
      {==}
    case N.ASpin{} 4n Game.West{}:
      {==}
    case N.ASpin{} 4n Game.South{}:
      {==}
    case N.ASpin{} 5n Game.East{}:
      {==}
    case N.ASpin{} 5n Game.North{}:
      {==}
    case N.ASpin{} 5n Game.West{}:
      {==}
    case N.ASpin{} 5n Game.South{}:
      {==}
    case N.ASpin{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.ASpin{}), 6n+m, x), N.ASpin{}, HE.nth(N.ASpin{}, 6n+m))), V.none_below(m, lt))
    case N.ASame{} 0n Game.East{}:
      {==}
    case N.ASame{} 0n Game.North{}:
      {==}
    case N.ASame{} 0n Game.West{}:
      {==}
    case N.ASame{} 0n Game.South{}:
      {==}
    case N.ASame{} 1n Game.East{}:
      {==}
    case N.ASame{} 1n Game.North{}:
      {==}
    case N.ASame{} 1n Game.West{}:
      {==}
    case N.ASame{} 1n Game.South{}:
      {==}
    case N.ASame{} 2n Game.East{}:
      {==}
    case N.ASame{} 2n Game.North{}:
      {==}
    case N.ASame{} 2n Game.West{}:
      {==}
    case N.ASame{} 2n Game.South{}:
      {==}
    case N.ASame{} 3n Game.East{}:
      {==}
    case N.ASame{} 3n Game.North{}:
      {==}
    case N.ASame{} 3n Game.West{}:
      {==}
    case N.ASame{} 3n Game.South{}:
      {==}
    case N.ASame{} 4n Game.East{}:
      {==}
    case N.ASame{} 4n Game.North{}:
      {==}
    case N.ASame{} 4n Game.West{}:
      {==}
    case N.ASame{} 4n Game.South{}:
      {==}
    case N.ASame{} 5n Game.East{}:
      {==}
    case N.ASame{} 5n Game.North{}:
      {==}
    case N.ASame{} 5n Game.West{}:
      {==}
    case N.ASame{} 5n Game.South{}:
      {==}
    case N.ASame{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.ASame{}), 6n+m, x), N.ASame{}, HE.nth(N.ASame{}, 6n+m))), V.none_below(m, lt))
    case N.BSame{} 0n Game.East{}:
      {==}
    case N.BSame{} 0n Game.North{}:
      {==}
    case N.BSame{} 0n Game.West{}:
      {==}
    case N.BSame{} 0n Game.South{}:
      {==}
    case N.BSame{} 1n Game.East{}:
      {==}
    case N.BSame{} 1n Game.North{}:
      {==}
    case N.BSame{} 1n Game.West{}:
      {==}
    case N.BSame{} 1n Game.South{}:
      {==}
    case N.BSame{} 2n Game.East{}:
      {==}
    case N.BSame{} 2n Game.North{}:
      {==}
    case N.BSame{} 2n Game.West{}:
      {==}
    case N.BSame{} 2n Game.South{}:
      {==}
    case N.BSame{} 3n Game.East{}:
      {==}
    case N.BSame{} 3n Game.North{}:
      {==}
    case N.BSame{} 3n Game.West{}:
      {==}
    case N.BSame{} 3n Game.South{}:
      {==}
    case N.BSame{} 4n Game.East{}:
      {==}
    case N.BSame{} 4n Game.North{}:
      {==}
    case N.BSame{} 4n Game.West{}:
      {==}
    case N.BSame{} 4n Game.South{}:
      {==}
    case N.BSame{} 5n Game.East{}:
      {==}
    case N.BSame{} 5n Game.North{}:
      {==}
    case N.BSame{} 5n Game.West{}:
      {==}
    case N.BSame{} 5n Game.South{}:
      {==}
    case N.BSame{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.BSame{}), 6n+m, x), N.BSame{}, HE.nth(N.BSame{}, 6n+m))), V.none_below(m, lt))
    case N.CSame{} 0n Game.East{}:
      {==}
    case N.CSame{} 0n Game.North{}:
      {==}
    case N.CSame{} 0n Game.West{}:
      {==}
    case N.CSame{} 0n Game.South{}:
      {==}
    case N.CSame{} 1n Game.East{}:
      {==}
    case N.CSame{} 1n Game.North{}:
      {==}
    case N.CSame{} 1n Game.West{}:
      {==}
    case N.CSame{} 1n Game.South{}:
      {==}
    case N.CSame{} 2n Game.East{}:
      {==}
    case N.CSame{} 2n Game.North{}:
      {==}
    case N.CSame{} 2n Game.West{}:
      {==}
    case N.CSame{} 2n Game.South{}:
      {==}
    case N.CSame{} 3n Game.East{}:
      {==}
    case N.CSame{} 3n Game.North{}:
      {==}
    case N.CSame{} 3n Game.West{}:
      {==}
    case N.CSame{} 3n Game.South{}:
      {==}
    case N.CSame{} 4n Game.East{}:
      {==}
    case N.CSame{} 4n Game.North{}:
      {==}
    case N.CSame{} 4n Game.West{}:
      {==}
    case N.CSame{} 4n Game.South{}:
      {==}
    case N.CSame{} 5n Game.East{}:
      {==}
    case N.CSame{} 5n Game.North{}:
      {==}
    case N.CSame{} 5n Game.West{}:
      {==}
    case N.CSame{} 5n Game.South{}:
      {==}
    case N.CSame{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.CSame{}), 6n+m, x), N.CSame{}, HE.nth(N.CSame{}, 6n+m))), V.none_below(m, lt))
    case N.BFlip{} 0n Game.East{}:
      {==}
    case N.BFlip{} 0n Game.North{}:
      {==}
    case N.BFlip{} 0n Game.West{}:
      {==}
    case N.BFlip{} 0n Game.South{}:
      {==}
    case N.BFlip{} 1n Game.East{}:
      {==}
    case N.BFlip{} 1n Game.North{}:
      {==}
    case N.BFlip{} 1n Game.West{}:
      {==}
    case N.BFlip{} 1n Game.South{}:
      {==}
    case N.BFlip{} 2n Game.East{}:
      {==}
    case N.BFlip{} 2n Game.North{}:
      {==}
    case N.BFlip{} 2n Game.West{}:
      {==}
    case N.BFlip{} 2n Game.South{}:
      {==}
    case N.BFlip{} 3n Game.East{}:
      {==}
    case N.BFlip{} 3n Game.North{}:
      {==}
    case N.BFlip{} 3n Game.West{}:
      {==}
    case N.BFlip{} 3n Game.South{}:
      {==}
    case N.BFlip{} 4n Game.East{}:
      {==}
    case N.BFlip{} 4n Game.North{}:
      {==}
    case N.BFlip{} 4n Game.West{}:
      {==}
    case N.BFlip{} 4n Game.South{}:
      {==}
    case N.BFlip{} 5n Game.East{}:
      {==}
    case N.BFlip{} 5n Game.North{}:
      {==}
    case N.BFlip{} 5n Game.West{}:
      {==}
    case N.BFlip{} 5n Game.South{}:
      {==}
    case N.BFlip{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.BFlip{}), 6n+m, x), N.BFlip{}, HE.nth(N.BFlip{}, 6n+m))), V.none_below(m, lt))
    case N.AFlip{} 0n Game.East{}:
      {==}
    case N.AFlip{} 0n Game.North{}:
      {==}
    case N.AFlip{} 0n Game.West{}:
      {==}
    case N.AFlip{} 0n Game.South{}:
      {==}
    case N.AFlip{} 1n Game.East{}:
      {==}
    case N.AFlip{} 1n Game.North{}:
      {==}
    case N.AFlip{} 1n Game.West{}:
      {==}
    case N.AFlip{} 1n Game.South{}:
      {==}
    case N.AFlip{} 2n Game.East{}:
      {==}
    case N.AFlip{} 2n Game.North{}:
      {==}
    case N.AFlip{} 2n Game.West{}:
      {==}
    case N.AFlip{} 2n Game.South{}:
      {==}
    case N.AFlip{} 3n Game.East{}:
      {==}
    case N.AFlip{} 3n Game.North{}:
      {==}
    case N.AFlip{} 3n Game.West{}:
      {==}
    case N.AFlip{} 3n Game.South{}:
      {==}
    case N.AFlip{} 4n Game.East{}:
      {==}
    case N.AFlip{} 4n Game.North{}:
      {==}
    case N.AFlip{} 4n Game.West{}:
      {==}
    case N.AFlip{} 4n Game.South{}:
      {==}
    case N.AFlip{} 5n Game.East{}:
      {==}
    case N.AFlip{} 5n Game.North{}:
      {==}
    case N.AFlip{} 5n Game.West{}:
      {==}
    case N.AFlip{} 5n Game.South{}:
      {==}
    case N.AFlip{} 6n++m +x:
      Empty.absurd(M.Yes(by_oven(K.side(N.foot(N.AFlip{}), 6n+m, x), N.AFlip{}, HE.nth(N.AFlip{}, 6n+m))), V.none_below(m, lt))

def warm_in(qs: +List<B.Tile>, i: Nat, +tk: B.Tile, +w: B.Tile, +e: C.At(qs, i, w), +y: M.Yes(PF.sm(w) && Fl.touched(B.touching(tk, w)))) -> M.Yes(TG.warm_by(qs, tk)):
  match qs i:
    case Nil{} +i:
      Fl.get_nil(i, w, M.Yes(False{}), e)
    case Con{+q, +r} 0n:
      C.or_l(PF.sm(q) && Fl.touched(B.touching(tk, q)), TG.warm_by(r, tk), (%Equal.sym(B.Tile, q, w, Fl.tile_same(q, w, e)) : M.Yes(PF.sm(_) && Fl.touched(B.touching(tk, _)))
        y))
    case Con{+q, +r} 1n++m:
      C.or_r(PF.sm(q) && Fl.touched(B.touching(tk, q)), TG.warm_by(r, tk), warm_in(r, m, tk, w, e, y))

def oven_sm(b: B.Block, +h: {W.is_oven(b) == True{} : Bool}) -> M.Yes(PF.smelts(b)):
  match b:
    case B.Smelter{}:
      h
    case B.Node{}:
      h
    case B.Conveyor{}:
      h
    case B.Titanium{}:
      h
    case B.Armored{}:
      h
    case B.Plastanium{}:
      h
    case B.Junction{}:
      h
    case B.Bridge{}:
      h
    case B.Phase{}:
      h
    case B.Sorter{}:
      h
    case B.Inverted{}:
      h
    case B.Router{}:
      h
    case B.Distributor{}:
      h
    case B.Overflow{}:
      h
    case B.Underflow{}:
      h
    case B.Unloader{}:
      h
    case B.Driver{}:
      h
    case B.Void{}:
      h

def unl_one(+b: B.Block, +h: M.Yes(Fl.is_unl(b))) -> {B.size(b) == 1n : Nat}:
  HE.dev_one(b, CO.unl_dev(b, h))

# What the strip knows of the tap.
def Tap(+v: E.Env, +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat) -> Data:
  M.Both(HE.Holds(v, j, k, tk, s, p), M.Both(M.Yes(Fl.is_unl(B.block_of(tk))), M.Yes(TG.unset(B.set_of(tk)))))

def warm_on(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(N.env(t, tiles, ins, outs), j, k, tk, s, p), +un: M.Yes(Fl.is_unl(B.block_of(tk))), +q: Nat, +c: G.Cell, +to: M.Yes(Fl.touched(G.touch_at(0n, 0n, 1n, HE.nth(t, j), 2n, c))), +l: Nat, +w: B.Tile, +fi: F.Fired(N.env(t, tiles, ins, outs), l, w, q, c)) -> M.Yes(TG.warm_by(B.shift(tiles), tk)):
  +v = {N.env(t, tiles, ins, outs) : E.Env}
  +st = {HE.h_seat(v, j, k, tk, s, p, ho) : E.Seated(v, k, tk, s, p)}
  +ov = {F.f_is(v, l, w, q, c, fi) : {W.is_oven(B.block_of(w)) == True{} : Bool}}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  warm_in(B.shift(tiles), l, tk, w, C.low_at(B.shift(tiles), l, Y.rest_of(v), w, F.f_at(v, l, w, q, c, fi), F.f_lt(v, l, w, q, c, fi)), M.joined(PF.sm(w), Fl.touched(B.touching(tk, w)), oven_sm(B.block_of(w), ov),
    (%E.touch_sits(tk, w, lx, ly, G.at_of(p), c, E.s_sits(v, k, tk, s, p, st), F.f_sits(v, l, w, q, c, fi)) : M.Yes(Fl.touched(_))
      (%Equal.sym(Nat, B.size(B.block_of(tk)), 1n, unl_one(B.block_of(tk), un)) : M.Yes(Fl.touched(G.touch_at(lx, ly, _, G.at_of(p), B.size(B.block_of(w)), c)))
        (%Equal.sym(Nat, B.size(B.block_of(w)), 2n, F.two_of(w, ov)) : M.Yes(Fl.touched(G.touch_at(lx, ly, 1n, G.at_of(p), _, c)))
          (%Equal.sym(Maybe<&2, Game.Rot>, G.touch_at(lx, ly, 1n, G.at_of(p), 2n, c), G.touch_at(0n, 0n, 1n, G.at_of(p), 2n, c), G.touch_low(lx, ly, 1n, G.at_of(p), 2n, c)) : M.Yes(Fl.touched(_))
            (%HE.h_cell(v, j, k, tk, s, p, ho) : M.Yes(Fl.touched(G.touch_at(0n, 0n, 1n, _, 2n, c)))
              to)))))))

def warm_at(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(N.env(t, tiles, ins, outs), j, k, tk, s, p), +un: M.Yes(Fl.is_unl(B.block_of(tk))), +q: Nat, +c: G.Cell, +to: M.Yes(Fl.touched(G.touch_at(0n, 0n, 1n, HE.nth(t, j), 2n, c))), f: Fires(N.env(t, tiles, ins, outs), q, c)) -> M.Yes(TG.warm_by(B.shift(tiles), tk)):
  (+l, f1) = f
  (+w, fi) = f1
  warm_on(t, tiles, ins, outs, j, k, tk, s, p, ho, un, q, c, to, l, w, fi)

def warm_side(m: K.Side, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +sh: N.Shaped(t, tiles), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(N.env(t, tiles, ins, outs), j, k, tk, s, p), +un: M.Yes(Fl.is_unl(B.block_of(tk))), +y: M.Yes(by_oven(m, t, HE.nth(t, j))), +h: M.Yes(K.some_fire(m))) -> M.Yes(TG.warm_by(B.shift(tiles), tk)):
  match m:
    case K.Rim{}:
      Empty.absurd(M.Yes(TG.warm_by(B.shift(tiles), tk)), M.clash(h))
    case K.By{a}:
      Empty.absurd(M.Yes(TG.warm_by(B.shift(tiles), tk)), M.clash(h))
    case K.Fire{+q}:
      +c = {WO.as_cell(WO.spot(t, q)) : G.Cell}
      warm_at(t, tiles, ins, outs, j, k, tk, s, p, ho, un, q, c, M.right(Nat.is_lt(q, 4n), Fl.touched(G.touch_at(0n, 0n, 1n, HE.nth(t, j), 2n, c)), y),
        fires(t, tiles, ins, outs, sh, q, M.left(Nat.is_lt(q, 4n), Fl.touched(G.touch_at(0n, 0n, 1n, HE.nth(t, j), 2n, c)), y)))

# ---- Calm sides ----

def calm_dir(x: Game.Rot, +f: +List<K.Sides>, +ms: +List<K.Mask>, +j: Nat, +h: M.Yes((K.calm(f, ms, j, Game.East{}) && K.calm(f, ms, j, Game.North{})) && (K.calm(f, ms, j, Game.West{}) && K.calm(f, ms, j, Game.South{})))) -> M.Yes(K.calm(f, ms, j, x)):
  match x:
    case Game.East{}:
      M.left(K.calm(f, ms, j, Game.East{}), K.calm(f, ms, j, Game.North{}), M.left(K.calm(f, ms, j, Game.East{}) && K.calm(f, ms, j, Game.North{}), K.calm(f, ms, j, Game.West{}) && K.calm(f, ms, j, Game.South{}), h))
    case Game.North{}:
      M.right(K.calm(f, ms, j, Game.East{}), K.calm(f, ms, j, Game.North{}), M.left(K.calm(f, ms, j, Game.East{}) && K.calm(f, ms, j, Game.North{}), K.calm(f, ms, j, Game.West{}) && K.calm(f, ms, j, Game.South{}), h))
    case Game.West{}:
      M.left(K.calm(f, ms, j, Game.West{}), K.calm(f, ms, j, Game.South{}), M.right(K.calm(f, ms, j, Game.East{}) && K.calm(f, ms, j, Game.North{}), K.calm(f, ms, j, Game.West{}) && K.calm(f, ms, j, Game.South{}), h))
    case Game.South{}:
      M.right(K.calm(f, ms, j, Game.West{}), K.calm(f, ms, j, Game.South{}), M.right(K.calm(f, ms, j, Game.East{}) && K.calm(f, ms, j, Game.North{}), K.calm(f, ms, j, Game.West{}) && K.calm(f, ms, j, Game.South{}), h))

def tray_tray(b: Bool, +r: Game.Rot) -> M.Yes(K.ask(K.Trays{}, W.tray_if(b, r))):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# No plastanium conveyor of the print touches the tap.
def soft_met(+v: E.Env, +fa: E.Facts(v), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, tk, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +sl: M.Yes(B.stack_block(B.block_of(u))), +ca: M.Yes((K.calm(E.foot(v), V.single(E.view(v)), j, Game.East{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.North{})) && (K.calm(E.foot(v), V.single(E.view(v)), j, Game.West{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.South{}))), +x: Game.Rot, m: S.Met(G.js_of(p), G.js_of(q), E.foot(v), x)) -> Empty:
  (+i, (+c, (+mi, (+mc, (+a, b))))) = m
  +ms = {V.single(E.view(v)) : +List<K.Mask>}
  +ij = {HE.is_j(G.js_of(p), j, i, HE.h_all(v, j, k, tk, s, p, ho), mi) : {j == i : Nat}}
  +ku = {E.kind(v, u, l) : K.K}
  +iu = {R.are_at(G.js_of(q), E.view(v), ku, c, E.are_of(v, fa, l, u, z, q, hq), mc) : R.Is(E.view(v), c, ku)}
  +tr = {HE.any_one(K.Trays{}, E.view(v), c, ku, iu, (%Equal.sym(K.K, ku, W.tray_if(LO.lo(v, u), LO.faced_to(v, u)), LO.stack_kind(u, v, l, sl)) : M.Yes(K.ask(K.Trays{}, _))
    tray_tray(LO.lo(v, u), LO.faced_to(v, u)))) : M.Yes(K.any(K.Trays{}, K.kinds(ms, c)))}
  LO.not_yes(K.any(K.Trays{}, K.kinds(ms, c)), tr, (%a : M.Yes(K.tap_calm(_, E.foot(v), ms))
    (%ij : M.Yes(K.tap_calm(K.side(E.foot(v), _, x), E.foot(v), ms))
      calm_dir(x, E.foot(v), ms, j, ca))))

def soft_one(+v: E.Env, +fa: E.Facts(v), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, tk, s, p), +l: Nat, +u: B.Tile, +sl: M.Yes(B.stack_block(B.block_of(u))), +ca: M.Yes((K.calm(E.foot(v), V.single(E.view(v)), j, Game.East{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.North{})) && (K.calm(E.foot(v), V.single(E.view(v)), j, Game.West{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.South{}))), +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +o: Game.Rot, +e: {B.touching(tk, u) == Some{o} : Maybe<&2, Game.Rot>}) -> Empty:
  soft_met(v, fa, j, k, tk, s, p, ho, l, u, z, q, hq, sl, ca, G.tn(G.turn_of(E.frame(v)), o), E.meet_of(v, fa, k, tk, s, p, HE.h_seat(v, j, k, tk, s, p, ho), l, u, z, q, hq, o, e))

def soft_seat(+v: E.Env, +fa: E.Facts(v), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, tk, s, p), +l: Nat, +u: B.Tile, +sl: M.Yes(B.stack_block(B.block_of(u))), +ca: M.Yes((K.calm(E.foot(v), V.single(E.view(v)), j, Game.East{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.North{})) && (K.calm(E.foot(v), V.single(E.view(v)), j, Game.West{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.South{}))), h: HE.Seat(v, l, u), g: &o:Game.Rot -> {B.touching(tk, u) == Some{o} : Maybe<&2, Game.Rot>}) -> Empty:
  (+z, h1) = h
  (+q, hq0) = h1
  (+o, e) = g
  soft_one(v, fa, j, k, tk, s, p, ho, l, u, sl, ca, z, q, hq0, o, e)

def soft_all(qs: +List<B.Tile>, +n: Nat, +v: E.Env, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, tk, s, p), +ca: M.Yes((K.calm(E.foot(v), V.single(E.view(v)), j, Game.East{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.North{})) && (K.calm(E.foot(v), V.single(E.view(v)), j, Game.West{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.South{}))), +e: {H.skip(n, B.shift(E.tiles_of(v))) == qs : +List<B.Tile>}) -> M.Yes(TG.soft_by(qs, tk)):
  match qs:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      +a = {Fl.touched(B.touching(tk, u)) : Bool}
      +b = {B.stack_block(B.block_of(u)) : Bool}
      +eu = {C.at_left(B.shift(E.tiles_of(v)), n, Y.rest_of(v), u, Fl.head_tile(n, u, r, B.shift(E.tiles_of(v)), e)) : C.At(E.site(v), n, u)}
      M.joined(Bool.not(a && b), TG.soft_by(r, tk), LO.yes_no(a && b, +h => soft_seat(v, fa, j, k, tk, s, p, ho, n, u, M.right(a, b, h), ca, HE.dev_seat(v, la, n, u, eu, LO.stack_dev(B.block_of(u), M.right(a, b, h))), CO.touch_got(B.touching(tk, u), M.left(a, b, h)))),
        soft_all(r, 1n+n, v, fa, la, j, k, tk, s, p, ho, ca, Fl.tail_tiles(n, u, r, B.shift(E.tiles_of(v)), e)))

# ---- Few unloaders at each smelter ----

def few_fired(+v: E.Env, +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, tk, s, p), +q: Nat, +ca: M.Yes((K.calm(E.foot(v), V.single(E.view(v)), j, Game.East{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.North{})) && (K.calm(E.foot(v), V.single(E.view(v)), j, Game.West{}) && K.calm(E.foot(v), V.single(E.view(v)), j, Game.South{}))), +x: Game.Rot, m: S.Fired(G.js_of(p), E.foot(v), x, q)) -> M.Yes(Nat.is_le(K.drains(E.foot(v), V.single(E.view(v)), q), 3n)):
  (+i, y) = m
  (+mi, a0) = y
  +a = {a0 : {K.side(E.foot(v), i, x) == K.Fire{q} : K.Side}}
  +ij = {HE.is_j(G.js_of(p), j, i, HE.h_all(v, j, k, tk, s, p, ho), mi) : {j == i : Nat}}
  %a : M.Yes(K.tap_calm(_, E.foot(v), V.single(E.view(v))))
  %ij : M.Yes(K.tap_calm(K.side(E.foot(v), _, x), E.foot(v), V.single(E.view(v))))
  calm_dir(x, E.foot(v), V.single(E.view(v)), j, ca)

def few_oven(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(N.env(t, tiles, ins, outs), j, k, tk, s, p), +l: Nat, +w: B.Tile, +q: Nat, +c: G.Cell, +fi: F.Fired(N.env(t, tiles, ins, outs), l, w, q, c), +ca: M.Yes((K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.East{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.North{})) && (K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.West{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.South{}))), g: &o:Game.Rot -> {B.touching(tk, w) == Some{o} : Maybe<&2, Game.Rot>}) -> M.Yes(Nat.is_le(TG.lifts(C.ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), w), 3n)):
  (+o, e) = g
  A.le_trans(TG.lifts(C.ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), w), K.drains(N.foot(t), V.single(E.view(N.env(t, tiles, ins, outs))), q), 3n, CO.lifts_few(t, tiles, ins, outs, fa, la, l, w, q, c, fi),
    few_fired(N.env(t, tiles, ins, outs), j, k, tk, s, p, ho, q, ca, G.tn(G.turn_of(N.frame(t)), o), F.fire_met(N.env(t, tiles, ins, outs), fa, k, tk, s, p, HE.h_seat(N.env(t, tiles, ins, outs), j, k, tk, s, p, ho), l, w, q, c, fi, o, e)))

def oven_void(b: B.Block, +h: M.Yes(PF.smelts(b))) -> {C.is_void(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({C.is_void(B.Node{}) == False{} : Bool}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({C.is_void(B.Conveyor{}) == False{} : Bool}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({C.is_void(B.Titanium{}) == False{} : Bool}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({C.is_void(B.Armored{}) == False{} : Bool}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({C.is_void(B.Plastanium{}) == False{} : Bool}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({C.is_void(B.Junction{}) == False{} : Bool}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({C.is_void(B.Bridge{}) == False{} : Bool}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({C.is_void(B.Phase{}) == False{} : Bool}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({C.is_void(B.Sorter{}) == False{} : Bool}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({C.is_void(B.Inverted{}) == False{} : Bool}, M.clash(h))
    case B.Router{}:
      Empty.absurd({C.is_void(B.Router{}) == False{} : Bool}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({C.is_void(B.Distributor{}) == False{} : Bool}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({C.is_void(B.Overflow{}) == False{} : Bool}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({C.is_void(B.Underflow{}) == False{} : Bool}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({C.is_void(B.Unloader{}) == False{} : Bool}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({C.is_void(B.Driver{}) == False{} : Bool}, M.clash(h))
    case B.Void{}:
      Empty.absurd({C.is_void(B.Void{}) == False{} : Bool}, M.clash(h))

def few_spot(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(N.env(t, tiles, ins, outs), j, k, tk, s, p), +l: Nat, +w: B.Tile, +own: M.Yes(Nat.is_lt(l, E.own(N.env(t, tiles, ins, outs)))), +sm: M.Yes(PF.sm(w)), +to: M.Yes(Fl.touched(B.touching(tk, w))), +ca: M.Yes((K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.East{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.North{})) && (K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.West{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.South{}))), z: X.Spot, +go: X.Good(N.env(t, tiles, ins, outs), l, w, z)) -> M.Yes(Nat.is_le(TG.lifts(C.ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), w), 3n)):
  match z:
    case X.Sit{+a, +b}:
      Empty.absurd(M.Yes(Nat.is_le(TG.lifts(C.ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), w), 3n)), Z.both(W.is_oven(B.block_of(w)), sm_oven(B.block_of(w), sm), E.s_no(N.env(t, tiles, ins, outs), l, w, a, b, go)))
    case X.Oven{+q, +c}:
      few_oven(t, tiles, ins, outs, fa, la, j, k, tk, s, p, ho, l, w, q, c, go, ca, CO.touch_got(B.touching(tk, w), to))
    case X.Out{+b, +x, +y, +u, +a, +d, +e, +f}:
      Empty.absurd(M.Yes(Nat.is_le(TG.lifts(C.ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), w), 3n)), Z.both(Nat.is_lt(l, E.own(N.env(t, tiles, ins, outs))), own, X.o_lt(N.env(t, tiles, ins, outs), l, w, b, x, y, u, a, d, e, f, go)))

def few_found(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(N.env(t, tiles, ins, outs), j, k, tk, s, p), +l: Nat, +w: B.Tile, +own: M.Yes(Nat.is_lt(l, E.own(N.env(t, tiles, ins, outs)))), +sm: M.Yes(PF.sm(w)), +to: M.Yes(Fl.touched(B.touching(tk, w))), +ca: M.Yes((K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.East{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.North{})) && (K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.West{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.South{}))), f: Z.Found(N.env(t, tiles, ins, outs), l, w)) -> M.Yes(Nat.is_le(TG.lifts(C.ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), w), 3n)):
  (+z, go) = f
  few_spot(t, tiles, ins, outs, fa, la, j, k, tk, s, p, ho, l, w, own, sm, to, ca, z, go)

def not_or(a: Bool, +b: Bool, f: M.Yes(a) -> M.Yes(b)) -> M.Yes(Bool.not(a) || b):
  match a:
    case True{}:
      f({==})
    case False{}:
      {==}

def few_all(qs: +List<B.Tile>, +n: Nat, +t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(N.env(t, tiles, ins, outs), j, k, tk, s, p), +ca: M.Yes((K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.East{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.North{})) && (K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.West{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.South{}))), +e: {H.skip(n, B.shift(tiles)) == qs : +List<B.Tile>}) -> M.Yes(TG.few_by(qs, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), tk)):
  match qs:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      +a = {PF.sm(u) : Bool}
      +b = {Fl.touched(B.touching(tk, u)) : Bool}
      +d = {Nat.is_le(TG.lifts(C.ground(tiles, ins, outs), 0n, B.tlen(B.shift(tiles)), u), 3n) : Bool}
      +e1 = {Fl.head_tile(n, u, r, B.shift(tiles), e) : C.At(B.shift(tiles), n, u)}
      +lt = {C.at_short(B.shift(tiles), n, u, e1) : M.Yes(Nat.is_lt(n, B.tlen(B.shift(tiles))))}
      M.joined(Bool.not(a && b) || d, TG.few_by(r, C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), tk), not_or(a && b, d, +h => few_found(t, tiles, ins, outs, fa, la, j, k, tk, s, p, ho, n, u, lt, M.left(a, b, h), M.right(a, b, h), ca,
          Z.own_found(N.env(t, tiles, ins, outs), la, n, u, C.at_left(B.shift(tiles), n, Y.rest_of(N.env(t, tiles, ins, outs)), u, e1), lt, oven_void(B.block_of(u), M.left(a, b, h))))),
        few_all(r, 1n+n, t, tiles, ins, outs, fa, la, j, k, tk, s, p, ho, ca, Fl.tail_tiles(n, u, r, B.shift(tiles), e)))

# ---- The tap ----

def tap_some(qs: +List<B.Tile>, i: Nat, +T: +List<B.Tile>, +I: +List<P.Inlet>, +O: +List<P.Outlet>, +tk: B.Tile, +e: C.At(qs, i, tk), +y: M.Yes(TG.tap_at(T, I, O, tk))) -> M.Yes(TG.some_tap(qs, T, I, O)):
  match qs i:
    case Nil{} +i:
      Fl.get_nil(i, tk, M.Yes(False{}), e)
    case Con{+q, +r} 0n:
      C.or_l(TG.tap_at(T, I, O, q), TG.some_tap(r, T, I, O), (%Equal.sym(B.Tile, q, tk, Fl.tile_same(q, tk, e)) : M.Yes(TG.tap_at(T, I, O, _))
        y))
    case Con{+q, +r} 1n++m:
      C.or_r(TG.tap_at(T, I, O, q), TG.some_tap(r, T, I, O), tap_some(r, m, T, I, O, tk, e, y))

def some_out(+f: +List<K.Sides>, +ms: +List<K.Mask>, +j: Nat, +h: M.Yes(K.tap_out(f, ms, j, Game.East{}) || (K.tap_out(f, ms, j, Game.North{}) || (K.tap_out(f, ms, j, Game.West{}) || K.tap_out(f, ms, j, Game.South{}))))) -> &x:Game.Rot -> M.Yes(K.tap_out(f, ms, j, x)):
  C.or_do(K.tap_out(f, ms, j, Game.East{}), K.tap_out(f, ms, j, Game.North{}) || (K.tap_out(f, ms, j, Game.West{}) || K.tap_out(f, ms, j, Game.South{})), &x:Game.Rot -> M.Yes(K.tap_out(f, ms, j, x)), h, z => (Game.East{}, z), +y =>
    C.or_do(K.tap_out(f, ms, j, Game.North{}), K.tap_out(f, ms, j, Game.West{}) || K.tap_out(f, ms, j, Game.South{}), &x:Game.Rot -> M.Yes(K.tap_out(f, ms, j, x)), y, z => (Game.North{}, z), +w =>
      C.or_do(K.tap_out(f, ms, j, Game.West{}), K.tap_out(f, ms, j, Game.South{}), &x:Game.Rot -> M.Yes(K.tap_out(f, ms, j, x)), w, z => (Game.West{}, z), z => (Game.South{}, z))))

def some_warm(+f: +List<K.Sides>, +j: Nat, +h: M.Yes(K.some_fire(K.side(f, j, Game.East{})) || (K.some_fire(K.side(f, j, Game.North{})) || (K.some_fire(K.side(f, j, Game.West{})) || K.some_fire(K.side(f, j, Game.South{})))))) -> &x:Game.Rot -> M.Yes(K.some_fire(K.side(f, j, x))):
  C.or_do(K.some_fire(K.side(f, j, Game.East{})), K.some_fire(K.side(f, j, Game.North{})) || (K.some_fire(K.side(f, j, Game.West{})) || K.some_fire(K.side(f, j, Game.South{}))), &x:Game.Rot -> M.Yes(K.some_fire(K.side(f, j, x))), h, z => (Game.East{}, z), +y =>
    C.or_do(K.some_fire(K.side(f, j, Game.North{})), K.some_fire(K.side(f, j, Game.West{})) || K.some_fire(K.side(f, j, Game.South{})), &x:Game.Rot -> M.Yes(K.some_fire(K.side(f, j, x))), y, z => (Game.North{}, z), +w =>
      C.or_do(K.some_fire(K.side(f, j, Game.West{})), K.some_fire(K.side(f, j, Game.South{})), &x:Game.Rot -> M.Yes(K.some_fire(K.side(f, j, x))), w, z => (Game.West{}, z), z => (Game.South{}, z))))

def cover_cell(+t: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t) : G.Frame}, +fa: E.Facts(v), +j: Nat, +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(v, j, k, tk, s, p)) -> M.Yes(B.covers(tk, G.sx(E.left(v), CO.cell(v, j)), G.sy(E.low(v), CO.cell(v, j)))):
  X.snd(G.Yes(G.has_no(CO.six(), j)), M.Yes(B.covers(tk, G.sx(E.left(v), CO.cell(v, j)), G.sy(E.low(v), CO.cell(v, j)))), CO.seat_over(t, v, fr, fa, k, tk, s, p, HE.h_seat(v, j, k, tk, s, p, ho), j, HE.h_has(v, j, k, tk, s, p, ho)))

def tap_all(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +sh: N.Shaped(t, tiles), +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(N.env(t, tiles, ins, outs), j, k, tk, s, p), +un: M.Yes(Fl.is_unl(B.block_of(tk))), +us: M.Yes(TG.unset(B.set_of(tk))), +ca: M.Yes((K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.East{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.North{})) && (K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.West{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.South{}))),
    +x: Game.Rot, +ou: M.Yes(K.tap_out(N.foot(t), V.single(E.view(N.env(t, tiles, ins, outs))), j, x)), +y: Game.Rot, +wa: M.Yes(K.some_fire(K.side(N.foot(t), j, y)))) -> M.Yes(TG.some_tap(B.shift(tiles), tiles, ins, outs)):
  +v = {N.env(t, tiles, ins, outs) : E.Env}
  +st = {HE.h_seat(v, j, k, tk, s, p, ho) : E.Seated(v, k, tk, s, p)}
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +a = {Fl.is_unl(B.block_of(tk)) : Bool}
  +b = {TG.unset(B.set_of(tk)) : Bool}
  +o = {TG.on_port(outs, tk) : Bool}
  +w = {TG.warm_by(ts, tk) : Bool}
  +f = {TG.few_by(ts, C.ground(tiles, ins, outs), B.tlen(ts), tk) : Bool}
  +g = {TG.soft_by(ts, tk) : Bool}
  tap_some(ts, k, tiles, ins, outs, tk, C.low_at(ts, k, Y.rest_of(v), tk, E.s_at(v, k, tk, s, p, st), E.s_lt(v, k, tk, s, p, st)),
    M.joined((a && b) && o, w && (f && g), M.joined(a && b, o, M.joined(a, b, un, us), out_here(t, v, {==}, j, lt, tk, cover_cell(t, v, {==}, fa, j, k, tk, s, p, ho), x, ou)),
      M.joined(w, f && g, warm_side(K.side(N.foot(t), j, y), t, tiles, ins, outs, sh, j, k, tk, s, p, ho, un, by_ovens(t, j, y, lt), wa),
        M.joined(f, g, few_all(ts, 0n, t, tiles, ins, outs, fa, la, j, k, tk, s, p, ho, ca, {==}), soft_all(ts, 0n, v, fa, la, j, k, tk, s, p, ho, ca, {==})))))

def tap_dirs(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +sh: N.Shaped(t, tiles), +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +k: Nat, +tk: B.Tile, +s: Nat, +p: G.Seat, +ho: HE.Holds(N.env(t, tiles, ins, outs), j, k, tk, s, p), +ca: M.Yes((K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.East{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.North{})) && (K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.West{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.South{}))), u: M.Both(M.Yes(Fl.is_unl(B.block_of(tk))), M.Yes(TG.unset(B.set_of(tk)))),
    ou: &x:Game.Rot -> M.Yes(K.tap_out(N.foot(t), V.single(E.view(N.env(t, tiles, ins, outs))), j, x)), wa: &x:Game.Rot -> M.Yes(K.some_fire(K.side(N.foot(t), j, x)))) -> M.Yes(TG.some_tap(B.shift(tiles), tiles, ins, outs)):
  (+un, us) = u
  (+x, o) = ou
  (+y, w) = wa
  tap_all(t, tiles, ins, outs, sh, fa, la, j, lt, k, tk, s, p, ho, un, us, ca, x, o, y, w)

def tap_held(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +sh: N.Shaped(t, tiles), +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +ca: M.Yes((K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.East{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.North{})) && (K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.West{}) && K.calm(E.foot(N.env(t, tiles, ins, outs)), V.single(E.view(N.env(t, tiles, ins, outs))), j, Game.South{}))), h: HE.Held(N.env(t, tiles, ins, outs), j, K.Frees{}),
    ou: &x:Game.Rot -> M.Yes(K.tap_out(N.foot(t), V.single(E.view(N.env(t, tiles, ins, outs))), j, x)), wa: &x:Game.Rot -> M.Yes(K.some_fire(K.side(N.foot(t), j, x)))) -> M.Yes(TG.some_tap(B.shift(tiles), tiles, ins, outs)):
  (+k, h1) = h
  (+tk, h2) = h1
  (+s, h3) = h2
  (+p, h4) = h3
  (+ho, a) = h4
  tap_dirs(t, tiles, ins, outs, sh, fa, la, j, lt, k, tk, s, p, ho, ca, free_tile(tk, N.env(t, tiles, ins, outs), k, a), ou, wa)

# A tapped tile of the strip is a tap of the print.
def tap_print(+t: N.Ten, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +grid: +List<Game.Link>, +sh: N.Shaped(t, tiles), +fa: E.Facts(N.env(t, tiles, ins, outs)), +la: Z.Laid(N.env(t, tiles, ins, outs)), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +y: M.Yes(K.tapped(N.foot(t), V.single(E.view(N.env(t, tiles, ins, outs))), j))) -> M.Yes(TG.tapped(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})):
  +f = {N.foot(t) : +List<K.Sides>}
  +ms = {V.single(E.view(N.env(t, tiles, ins, outs))) : +List<K.Mask>}
  +a = {K.all(K.Frees{}, K.kinds(ms, j)) : Bool}
  +b = {K.tap_out(f, ms, j, Game.East{}) || (K.tap_out(f, ms, j, Game.North{}) || (K.tap_out(f, ms, j, Game.West{}) || K.tap_out(f, ms, j, Game.South{}))) : Bool}
  +c = {K.some_fire(K.side(f, j, Game.East{})) || (K.some_fire(K.side(f, j, Game.North{})) || (K.some_fire(K.side(f, j, Game.West{})) || K.some_fire(K.side(f, j, Game.South{})))) : Bool}
  +d = {(K.calm(f, ms, j, Game.East{}) && K.calm(f, ms, j, Game.North{})) && (K.calm(f, ms, j, Game.West{}) && K.calm(f, ms, j, Game.South{})) : Bool}
  +r = {M.right(a, (b && c) && d, y) : M.Yes((b && c) && d)}
  +bc = {M.left(b && c, d, r) : M.Yes(b && c)}
  tap_held(t, tiles, ins, outs, sh, fa, la, j, lt, M.right(b && c, d, r), HE.held(t, N.env(t, tiles, ins, outs), {==}, fa, la, j, lt, K.Frees{}, {==}, M.left(a, (b && c) && d, y)), some_out(f, ms, j, M.left(b, c, bc)), some_warm(f, j, M.right(b, c, bc)))
