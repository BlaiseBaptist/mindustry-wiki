import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BlockPlace.bend as BP
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCanon.bend as KK
import ./LastCarry.bend as CA
import ./LastCheck.bend as V
import ./LastFromCells.bend as FC
import ./LastFromPhase.bend as FP
import ./LastFire.bend as FI
import ./LastFromPlaces.bend as H
import ./LastFromPlan.bend as LP
import ./LastFromSlots.bend as S
import ./LastFromTail.bend as TL
import ./LastFromTiles.bend as FT
import ./LastFromView.bend as F
import ./LastLoose.bend as Z
import ./LastPairs.bend as Q
import ./LastPlace.bend as G
import ./LastPlaced.bend as PD
import ./LastPlan.bend as Y
import ./LastPlanned.bend as PL
import ./LastRoles.bend as RO
import ./LastSorted.bend as D
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as SD
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./LastWritten.bend as WR
import ./Machine.bend as M
import ./Ports.bend as P

# From the view of a print to its written-out plan, part 8: the print is built to the plan of its view.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What a block on a cell is ----

def xor_self(u: Bool) -> Yes(Bool.not(Bool.xor(u, u))):
  match u:
    case True{}:
      {==}
    case False{}:
      {==}

def under_self(k: K.K, +b: B.Block) -> Yes(F.under_ok(k, b, F.is_under(b))):
  match k:
    case K.Inert{}:
      {==}
    case K.Hub{}:
      {==}
    case K.Gate{}:
      xor_self(F.is_under(b))
    case K.End{}:
      {==}
    case K.Link{+m, +d}:
      {==}
    case K.Cross{}:
      {==}
    case K.Tray{}:
      {==}
    case K.Load{+r2}:
      {==}
    case K.Belt{+r2}:
      {==}
    case K.Arm{+r2}:
      {==}
    case K.Unl{+c2, +s2, +x2}:
      {==}
    case K.Sort{+c2, +s2, +x2}:
      {==}

def slot_is(+v: E.Env, +ks: +List<K.K>, +j: Nat, +c: G.Cell, +kj: K.K, +u: Bool, +ek: FT.KAt(ks, j, kj), +ec: H.CAt(FT.cells(v), j, c), +eu: {LP.bit_m(v, Some{c}) == u : Bool}) -> {LP.slot_j(v, ks, j) == F.slot_of(kj, F.spot(c), u, FT.cells(v)) : Y.Slot}:
  +cs = {FT.cells(v) : +List<G.Cell>}
  +end = {F.slot_of(kj, F.spot(c), u, cs) : Y.Slot}
  %Equal.sym(Maybe<&2, K.K>, List.get(&2, K.K, ks, j), Some{kj}, ek) : {F.slot_of(LP.kd(_), F.spot_no(List.get(&2, G.Cell, cs, j)), LP.bit_m(v, List.get(&2, G.Cell, cs, j)), cs) == end : Y.Slot}
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cs, j), Some{c}, ec) : {F.slot_of(kj, F.spot_no(_), LP.bit_m(v, _), cs) == end : Y.Slot}
  %Equal.sym(Bool, LP.bit_m(v, Some{c}), u, eu) : {F.slot_of(kj, F.spot(c), _, cs) == end : Y.Slot}
  {==}

# An own block on cell j is the slot number j.
def cell_slot(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}), +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +j: Nat, +c: G.Cell, +kj: K.K,
    +ec: H.CAt(FT.cells(v), j, c), +ek: FT.KAt(ks, j, kj), +si: T.Sits(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, E.left(v), E.low(v), c), +ha: Yes(K.has([kj], E.kind(v, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, k))), +sz: {B.size(b) == 1n : Nat}, +sn: {FC.seen_at(v, c) == Some{B.Spot{k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}}} : Maybe<&2, B.Spot>}) ->
    Yes(WR.is_slot(LP.slot_j(v, ks, j), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  +cs = {FT.cells(v) : +List<G.Cell>}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +un = {F.is_under(b) : Bool}
  +gd = {S.good(cs, ks, jl, ml, m2, ie, ii, j, kj, c, LP.tab_t(v, ks, jl, ml, m2, ie, ii, t), ek, ec) : S.Good(cs, ks, jl, ml, m2, ie, ii, j, kj, c)}
  +kn = {S.gd_known(cs, ks, jl, ml, m2, ie, ii, j, kj, c, gd) : Yes(F.known(kj))}
  +eu = {Equal.cong(Maybe<&2, B.Spot>, Bool, z => LP.under_at(z), FC.seen_at(v, c), Some{B.Spot{k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}}}, sn) : {LP.bit_m(v, Some{c}) == un : Bool}}
  +ph = {S.phase_fine(K.is_span(kj), b, kj, {==}, +z => FP.of_ph(v, k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, c, sn, S.ph_cell(v, j, c, ec, S.three_in(v, j, jl, ml, m2, S.three_ph(v, ks, n, dr, jl, ml, m2, ie, ii, t), S.not_or(K.is_span(kj), S.in3(j, jl, ml, m2), z, S.gd_span(cs, ks, jl, ml, m2, ie, ii, j, kj, c, gd)))))) : Yes(F.phase_ok(kj, b))}
  +is1 = {F.kind_is(kj, b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls), k, E.frame(v), lx, ly, E.site(v), E.own(v), un, no, nv, sz, kn, under_self(kj, b), ph, ha) : F.Is(F.slot_b(kj, un), F.slot_set(kj), b, i)}
  +sp = {LP.spot_fit(c, lx, ly, x, y, S.gd_pos(cs, ks, jl, ml, m2, ie, ii, j, kj, c, gd), M.fst({4n+x == G.sx(E.left(v), c) : Nat}, {4n+y == G.sy(E.low(v), c) : Nat}, si), M.snd({4n+x == G.sx(E.left(v), c) : Nat}, {4n+y == G.sy(E.low(v), c) : Nat}, si)) : {Game.Link{x, y} == BP.move_link(F.spot(c), lx, ly) : Game.Link}}
  %Equal.sym(Y.Slot, LP.slot_j(v, ks, j), F.slot_of(kj, F.spot(c), un, cs), slot_is(v, ks, j, c, kj, un, ek, ec, eu)) : Yes(WR.is_slot(_, B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie)))
  LP.slot_go(F.spot(c), F.slot_b(kj, un), F.slot_set(kj), F.slot_to(kj, cs), b, x, y, r, i, to, ls, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie), is1, LP.spot_same(Game.Link{x, y}, BP.move_link(F.spot(c), lx, ly), sp),
    +a => +a2 => LP.link_fit(kj, un, a, a2, b, x, y, r, i, to, ls, cs, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie), kn, LP.link_fine(v, ks, n, dr, jl, ml, m2, ie, ii, t, k, b, x, y, r, i, to, ls, e0, j, c, kj, ec, ek, si, ha, sn, gd)))

# ---- One of the slots ----

def some_past(os: +List<G.Cell>, +p: +List<Y.Slot>, +t: B.Tile, +lx: Nat, +ly: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +h: Yes(WR.some_slot(p, t, lx, ly, e, eto))) -> Yes(WR.some_slot(LP.oven_slots(os, p), t, lx, ly, e, eto)):
  match os:
    case Nil{}:
      h
    case Con{+c, +r}:
      C.or_r(WR.is_slot(LP.oven_slot(c), t, lx, ly, e, eto), WR.some_slot(LP.oven_slots(r, p), t, lx, ly, e, eto), some_past(r, p, t, lx, ly, e, eto, h))

def some_oven(os: +List<G.Cell>, q: Nat, +c: G.Cell, h: FI.OvenNo(os, q, c), +p: +List<Y.Slot>, +t: B.Tile, +lx: Nat, +ly: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +y: Yes(WR.is_slot(LP.oven_slot(c), t, lx, ly, e, eto))) -> Yes(WR.some_slot(LP.oven_slots(os, p), t, lx, ly, e, eto)):
  match os q:
    case Nil{} q:
      Empty.absurd(Yes(WR.some_slot(p, t, lx, ly, e, eto)), h)
    case Con{+o, +r} 0n:
      C.or_l(WR.is_slot(LP.oven_slot(o), t, lx, ly, e, eto), WR.some_slot(LP.oven_slots(r, p), t, lx, ly, e, eto), (%Equal.sym(G.Cell, o, c, h) : Yes(WR.is_slot(LP.oven_slot(_), t, lx, ly, e, eto))
        y))
    case Con{+o, +r} 1n+i:
      C.or_r(WR.is_slot(LP.oven_slot(o), t, lx, ly, e, eto), WR.some_slot(LP.oven_slots(r, p), t, lx, ly, e, eto), some_oven(r, i, c, h, p, t, lx, ly, e, eto, y))

def some_six(+v: E.Env, +ks: +List<K.K>, j: Nat, +lj: Yes(Nat.is_lt(j, 6n)), +t: B.Tile, +lx: Nat, +ly: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +h: Yes(WR.is_slot(LP.slot_j(v, ks, j), t, lx, ly, e, eto))) -> Yes(WR.some_slot(LP.six(v, ks), t, lx, ly, e, eto)):
  match j:
    case 0n:
      C.or_l(WR.is_slot(LP.slot_j(v, ks, 0n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))))), h)
    case 1n:
      C.or_r(WR.is_slot(LP.slot_j(v, ks, 0n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))))), C.or_l(WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{})))), h))
    case 2n:
      C.or_r(WR.is_slot(LP.slot_j(v, ks, 0n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))))), C.or_r(WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{})))), C.or_l(WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))), h)))
    case 3n:
      C.or_r(WR.is_slot(LP.slot_j(v, ks, 0n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))))), C.or_r(WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{})))), C.or_r(WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))), C.or_l(WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{})), h))))
    case 4n:
      C.or_r(WR.is_slot(LP.slot_j(v, ks, 0n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))))), C.or_r(WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{})))), C.or_r(WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))), C.or_r(WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{})), C.or_l(WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}), h)))))
    case 5n:
      C.or_r(WR.is_slot(LP.slot_j(v, ks, 0n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))))), C.or_r(WR.is_slot(LP.slot_j(v, ks, 1n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{})))), C.or_r(WR.is_slot(LP.slot_j(v, ks, 2n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}))), C.or_r(WR.is_slot(LP.slot_j(v, ks, 3n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto) || (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{})), C.or_r(WR.is_slot(LP.slot_j(v, ks, 4n), t, lx, ly, e, eto), (WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto) || False{}), C.or_l(WR.is_slot(LP.slot_j(v, ks, 5n), t, lx, ly, e, eto), False{}, h))))))
    case 6n++q:
      Empty.absurd(Yes(WR.some_slot(LP.six(v, ks), t, lx, ly, e, eto)), LP.lt_none(q, lj))

def oven_code(b: B.Block, +i: Maybe<&2, M.Item>, +h: {W.is_oven(b) == True{} : Bool}) -> F.Is(B.Smelter{}, None{}, b, i):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Node{}, i), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Conveyor{}, i), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Titanium{}, i), M.clash(h))
    case B.Armored{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Armored{}, i), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Plastanium{}, i), M.clash(h))
    case B.Junction{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Junction{}, i), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Bridge{}, i), M.clash(h))
    case B.Phase{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Phase{}, i), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Sorter{}, i), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Inverted{}, i), M.clash(h))
    case B.Router{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Router{}, i), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Distributor{}, i), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Overflow{}, i), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Underflow{}, i), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Unloader{}, i), M.clash(h))
    case B.Driver{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Driver{}, i), M.clash(h))
    case B.Void{}:
      Empty.absurd(F.Is(B.Smelter{}, None{}, B.Void{}, i), M.clash(h))

def all_pos(cs: +List<G.Cell>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      S.pos(c) && all_pos(r)

def oven_pos(os: +List<G.Cell>, q: Nat, +c: G.Cell, h: FI.OvenNo(os, q, c), +p: Yes(all_pos(os))) -> Yes(S.pos(c)):
  match os q:
    case Nil{} q:
      Empty.absurd(Yes(S.pos(c)), h)
    case Con{+o, +r} 0n:
      (%h : Yes(S.pos(_))
        M.left(S.pos(o), all_pos(r), p))
    case Con{+o, +r} 1n+i:
      oven_pos(r, i, c, h, M.right(S.pos(o), all_pos(r), p))

def oven_tile(+v: E.Env, +ks: +List<K.K>, +ie: Nat, +po: Yes(all_pos(G.ovens_of(E.frame(v)))), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +q: Nat, +c: G.Cell, +yo: {W.is_oven(b) == True{} : Bool}, +si: T.Sits(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, E.left(v), E.low(v), c), +on: FI.OvenNo(G.ovens_of(E.frame(v)), q, c)) ->
    Yes(WR.some_slot(LP.made(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +sp = {LP.spot_fit(c, lx, ly, x, y, oven_pos(G.ovens_of(E.frame(v)), q, c, on, po), M.fst({4n+x == G.sx(E.left(v), c) : Nat}, {4n+y == G.sy(E.low(v), c) : Nat}, si), M.snd({4n+x == G.sx(E.left(v), c) : Nat}, {4n+y == G.sy(E.low(v), c) : Nat}, si)) : {Game.Link{x, y} == BP.move_link(F.spot(c), lx, ly) : Game.Link}}
  some_oven(G.ovens_of(E.frame(v)), q, c, on, LP.six(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie), LP.slot_go(F.spot(c), B.Smelter{}, None{}, None{}, b, x, y, r, i, to, ls, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie), oven_code(b, i, yo), LP.spot_same(Game.Link{x, y}, BP.move_link(F.spot(c), lx, ly), sp), +a => +a2 => {==}))

def j_lt(+ks: +List<K.K>, j: Nat, +k: K.K, +s: Yes(S.six(ks)), +e: FT.KAt(ks, j, k)) -> Yes(Nat.is_lt(j, 6n)):
  match j:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n++q:
      Empty.absurd(Yes(Nat.is_lt(6n+q, 6n)), S.six_short(ks, q, k, s, e))

def tab_six(+v: E.Env, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii)) -> Yes(S.six(ks)):
  +cs = {FT.cells(v) : +List<G.Cell>}
  +r = {S.good_j(cs, ks, jl, ml, m2, ie, ii, 0n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n))))) : Bool}
  M.left(S.six(ks), S.chain(cs, ks, jl, ml, m2, ie, ii), M.left(S.six(ks) && S.chain(cs, ks, jl, ml, m2, ie, ii), r, LP.tab_t(v, ks, jl, ml, m2, ie, ii, t)))

def at_up(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +po: Yes(all_pos(G.ovens_of(E.frame(v)))), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls})) -> C.At(FC.us(v), k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}):
  C.shift_at(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}, e0)

def fi_si(+v: E.Env, +k: Nat, +t: B.Tile, +q: Nat, +c: G.Cell, h: FI.Fired(v, k, t, q, c)) -> T.Sits(t, E.left(v), E.low(v), c):
  (a, r) = h
  (b, r2) = r
  (d, r3) = r2
  (e, f) = r3
  e

def fi_no(+v: E.Env, +k: Nat, +t: B.Tile, +q: Nat, +c: G.Cell, h: FI.Fired(v, k, t, q, c)) -> FI.OvenNo(G.ovens_of(E.frame(v)), q, c):
  (a, r) = h
  (b, r2) = r
  (d, r3) = r2
  (e, f) = r3
  f

def ov_at(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +po: Yes(all_pos(G.ovens_of(E.frame(v)))), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}), +yo: {W.is_oven(b) == True{} : Bool}, +q: Nat, +c: G.Cell, +h: FI.Fired(v, k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, q, c)) -> Yes(WR.some_slot(LP.made(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  oven_tile(v, ks, ie, po, k, b, x, y, r, i, to, ls, q, c, yo, fi_si(v, k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, q, c, h), fi_no(v, k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, q, c, h))

def on_ec(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile, +j: Nat, +c: G.Cell, +kj: K.K, o: FT.On(v, ks, k, t, j, c, kj)) -> H.CAt(FT.cells(v), j, c):
  (a1, o1) = o
  a1

def on_ek(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile, +j: Nat, +c: G.Cell, +kj: K.K, o: FT.On(v, ks, k, t, j, c, kj)) -> FT.KAt(ks, j, kj):
  (a1, o1) = o
  (a2, o2) = o1
  a2

def on_si(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile, +j: Nat, +c: G.Cell, +kj: K.K, o: FT.On(v, ks, k, t, j, c, kj)) -> T.Sits(t, E.left(v), E.low(v), c):
  (a1, o1) = o
  (a2, o2) = o1
  (a3, o3) = o2
  a3

def on_ha(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile, +j: Nat, +c: G.Cell, +kj: K.K, o: FT.On(v, ks, k, t, j, c, kj)) -> Yes(K.has([kj], E.kind(v, t, k))):
  (a1, o1) = o
  (a2, o2) = o1
  (a3, o3) = o2
  (a4, o4) = o3
  a4

def on_plan(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +po: Yes(all_pos(G.ovens_of(E.frame(v)))), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}), +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +j: Nat, +c: G.Cell, +kj: K.K, +o: FT.On(v, ks, k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, j, c, kj)) -> Yes(WR.some_slot(LP.made(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  +tu = {B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)} : B.Tile}
  +eu = {C.at_left(FC.us(v), k, FC.tl(v), tu, at_up(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e0)) : C.At(E.site(v), k, tu)}
  +ek = {on_ek(v, ks, k, tu, j, c, kj, o) : FT.KAt(ks, j, kj)}
  +si = {on_si(v, ks, k, tu, j, c, kj, o) : T.Sits(tu, E.left(v), E.low(v), c)}
  +sz = {FC.on_size(v, ks, k, tu, j, c, kj, o) : {B.size(b) == 1n : Nat}}
  some_past(G.ovens_of(E.frame(v)), LP.six(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie), some_six(v, ks, j, j_lt(ks, j, kj, tab_six(v, ks, jl, ml, m2, ie, ii, t), ek), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie),
    cell_slot(v, ks, n, dr, jl, ml, m2, ie, ii, t, k, b, x, y, r, i, to, ls, e0, no, nv, j, c, kj, on_ec(v, ks, k, tu, j, c, kj, o), ek, si, on_ha(v, ks, k, tu, j, c, kj, o), sz, FP.seen(v, FT.n_facts(v, ks, n), k, tu, c, eu, si, sz))))

def on_open(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +po: Yes(all_pos(G.ovens_of(E.frame(v)))), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}), +no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, o: FT.OnCell(v, ks, k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)})) -> Yes(WR.some_slot(LP.made(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  (+j, o1) = o
  (+c, o2) = o1
  (+kj, o3) = o2
  on_plan(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e0, no, nv, j, c, kj, o3)

def ov_go(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +po: Yes(all_pos(G.ovens_of(E.frame(v)))), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}), +yo: {W.is_oven(b) == True{} : Bool}, +lt: Yes(Nat.is_lt(k, E.own(v))), f: PD.Found(v, k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)})) -> Yes(WR.some_slot(LP.made(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  (w, h) = f
  match w:
    case X.Sit{+s, +p}:
      Empty.absurd(Yes(WR.some_slot(LP.made(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))), FT.oven_no(W.is_oven(b), E.s_no(v, k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, s, p, h), yo))
    case X.Oven{+q, +c}:
      ov_at(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e0, yo, q, c, h)
    case X.Out{+b2, +x2, +y2, +s2, +l2, +u2, +z2, +q2}:
      Empty.absurd(Yes(WR.some_slot(LP.made(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))), FT.oven_no(Nat.is_lt(k, E.own(v)), FT.outer_lt(v, k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, b2, x2, y2, s2, l2, u2, z2, q2, h), lt))

def own_slot(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +po: Yes(all_pos(G.ovens_of(E.frame(v)))), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}), +nv: {C.is_void(b) == False{} : Bool}, o: Yes(W.is_oven(b)) | {W.is_oven(b) == False{} : Bool}) -> Yes(WR.some_slot(LP.made(v, ks), B.Tile{b, x, y, r, i, to, ls}, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  match o:
    case Inr{+no}:
      +tu = {B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)} : B.Tile}
      on_open(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e0, no, nv, FT.on_cell(v, ks, n, k, tu, C.at_left(FC.us(v), k, FC.tl(v), tu, at_up(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e0)), C.at_short(FC.us(v), k, tu, at_up(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e0)), no, nv))
    case Inl{+yo}:
      +tu = {B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)} : B.Tile}
      +lt = {C.at_short(FC.us(v), k, tu, at_up(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e0)) : Yes(Nat.is_lt(k, E.own(v)))}
      ov_go(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e0, yo, lt, PD.own_found(v, FT.n_laid(v, ks, n), k, tu, C.at_left(FC.us(v), k, FC.tl(v), tu, at_up(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e0)), lt, nv))

