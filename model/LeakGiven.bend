import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as Law
import ./LeakFeeds.bend as Fe
import ./LeakGroup.bend as G
import ./LeakHollow.bend as Ho
import ./LeakLists.bend as LL
import ./LeakMate.bend as J
import ./LeakMates.bend as Q
import ./LeakMouth.bend as Mo
import ./LeakNear.bend as N
import ./LeakParts.bend as Pa
import ./LeakPick.bend as K
import ./LeakPlace.bend as L
import ./LeakSeats.bend as Z
import ./LeakRing.bend as Ri
import ./LeakSetup.bend as Se
import ./LeakSpots.bend as X
import ./LeakStill.bend as R
import ./LeakVisit.bend as V
import ./LeakWhole.bend as Wh
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Slope.bend as Sl
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./Tight.bend as Ti

# From a print whose unloader leaks as Tight says: the luck and the places that LeakSetup asks for.
# The timing is the nominal one. The luck keeps the file's order of the blocks and only sets the
# unloader's counters, so that it looks at the belt outside its outlet last.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- Small facts ----

def side_touched(m: Maybe<&2, Game.Rot>, +h: Yes(B.is_side(m))) -> Yes(W.touched(m)):
  match m:
    case None{}:
      h
    case Some{d}:
      h

def free_set(m: Maybe<&2, M.Item>, +a: Yes(H.lets(m, M.Coal{})), +b: Yes(H.lets(m, M.Sand{}))) -> {m == None{} : Maybe<&2, M.Item>}:
  match m:
    case None{}:
      {==}
    case Some{x}:
      match x:
        case M.Coal{}:
          Empty.absurd({Some{M.Coal{}} == None{} : Maybe<&2, M.Item>}, M.clash(b))
        case M.Sand{}:
          Empty.absurd({Some{M.Sand{}} == None{} : Maybe<&2, M.Item>}, M.clash(a))
        case M.Silicon{}:
          Empty.absurd({Some{M.Silicon{}} == None{} : Maybe<&2, M.Item>}, M.clash(a))

def spurn_oven(+P: +List<B.Part>, +i: Nat, h: Q.Oven(i, P)) -> Yes(V.spurns(List.get(&2, B.Part, P, i), M.Silicon{})):
  (+on, h1) = h
  (+near, +e) = h1
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, P, i), Some{B.Oven{on, 1, 40, near}}, e) : Yes(V.spurns(_, M.Silicon{}))
  {==}

def port_side(tk: B.Tile, +X: Nat, +Y: Nat, +S0: Game.Rot, +uk: Yes(W.is_unl(B.block_of(tk))), +ck: Yes(C.over_link(tk, C.port_cell(X, Y)))) -> Yes(B.is_side(B.touching(tk, C.out_tile(P.Outlet{X, Y, S0})))):
  match tk:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      +one = {Ti.unl_one(b, uk) : {B.size(b) == 1n : Nat}}
      +c = {(%one : Yes(M.inside(4n+X, x, _) && M.inside(4n+Y, y, _))
        ck) : Yes(M.inside(4n+X, x, 1n) && M.inside(4n+Y, y, 1n))}
      %PF.only(x, 4n+X, M.left(M.inside(4n+X, x, 1n), M.inside(4n+Y, y, 1n), c)) : Yes(B.is_side(B.touching(B.Tile{b, _, y, r, it, to, ls}, C.out_tile(P.Outlet{X, Y, S0}))))
      %PF.only(y, 4n+Y, M.right(M.inside(4n+X, x, 1n), M.inside(4n+Y, y, 1n), c)) : Yes(B.is_side(B.touching(B.Tile{b, 4n+X, _, r, it, to, ls}, C.out_tile(P.Outlet{X, Y, S0}))))
      Mo.unl_belt(S0, b, X, Y, r, it, to, ls, one)

def edge_side(+p: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +d: Game.Rot, h: C.Edge(p, x, y, s, C.G1{}, d)) -> Yes(P.same_rot(d, s) && True{}):
  (a, b) = h
  a

def out_dir(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0))) -> {B.touching(tk, C.out_tile(P.Outlet{X, Y, S0})) == Some{S0} : Maybe<&2, Game.Rot>}:
  Mo.side_is(B.touching(tk, C.out_tile(P.Outlet{X, Y, S0})), S0, side_touched(B.touching(tk, C.out_tile(P.Outlet{X, Y, S0})), port_side(tk, X, Y, S0, uk, ck)), +d => +e =>
    Sl.same_rot_e(d, S0, M.left(P.same_rot(d, S0), True{}, edge_side(tk, X, Y, S0, d, C.edge(T, k, tk, ek, X, Y, S0, C.G1{}, d, B.Conveyor{}, S0, {==}, lo, L.on_some(B.touching(tk, C.out_tile(P.Outlet{X, Y, S0})), d, e))))))

def lift_none(+P: +List<B.Part>, +k: Nat, +s: Maybe<&2, M.Item>, +e: {s == None{} : Maybe<&2, M.Item>}, +h: {List.get(&2, B.Part, P, k) == Some{B.Lifter{s, 11, 60}} : Maybe<&2, B.Part>}) -> {List.get(&2, B.Part, P, k) == Some{B.Lifter{None{}, 11, 60}} : Maybe<&2, B.Part>}:
  (%e : {List.get(&2, B.Part, P, k) == Some{B.Lifter{_, 11, 60}} : Maybe<&2, B.Part>}
    h)

def belt_cell(+l: Game.Link, +s: Game.Rot, +ts: +List<B.Tile>, +used: +List<B.Row>, +o: Nat, +eo: C.At(ts, o, B.outside(B.Conveyor{}, l, s, None{}))) -> Se.First(o, B.Belt{M.Empty{}, M.one(), 0n}, B.cells(ts, 0n, ts, Nil{}, used), B.order(ts, 0n)):
  match l:
    case Game.Link{+x, +y}:
      Wh.first(ts, used, o, B.outside(B.Conveyor{}, Game.Link{x, y}, s, None{}), eo, {==})

# ---- The parts of Setup ----

def fed(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +le: Yes(Ti.lean(B.shift(T), C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), i, tk)), +hu: Yes(W.hush(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))) -> Se.Fed(i, o, S0, A.pred(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)), v, C.site_parts(C.ground(T, I, Os), on), C.feeds_here(T, I, Os)):
  +ov = {Z.oven_at(C.ground(T, I, Os), on, i, ti, C.in_site(T, I, Os, i, ti, ei), si) : Q.Oven(i, C.site_parts(C.ground(T, I, Os), on))}
  (((Wh.hidden(C.ground(T, I, Os), on, i, X.safes_i(C.ground(T, I, Os), T, I, Os, w, on, k, tk, ek, uk, i, ti, ei, si, al, C.site_parts(C.ground(T, I, Os), on), spurn_oven(C.site_parts(C.ground(T, I, Os), on), i, ov), 0n, {==})), Wh.hidden(C.ground(T, I, Os), on, o, X.safes_o(C.ground(T, I, Os), T, I, Os, w, on, k, tk, ek, uk, X, Y, S0, ck, lo, o, eo, no, v, ev, C.site_parts(C.ground(T, I, Os), on), 0n, {==}))),
    (Fe.unfed_i(C.back_leads(T, I), T, I, Os, w, i, ti, ei, si, 0n, C.low(T, I, Os), {==}), Fe.unfed_o(C.back_leads(T, I), T, I, Os, w, k, tk, ek, X, Y, S0, ck, o, eo, no, 0n, C.low(T, I, Os), {==}))),
   (ov, (Mo.mouth(T, I, Os, w, on, X, Y, S0, o, eo, v, ev), Mo.sink(C.ground(T, I, Os), on, C.spot_out(X, Y, S0, C.G2{}), S0, v, ev))))

def ringed(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +le: Yes(Ti.lean(B.shift(T), C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), i, tk)), +hu: Yes(W.hush(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))) -> Se.Ringed(i, o, S0, A.pred(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)), k, B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk), C.site_parts(C.ground(T, I, Os), on)):
  +gk = {C.in_site(T, I, Os, k, tk, ek) : C.At(C.ground(T, I, Os), k, tk)}
  +gi = {C.in_site(T, I, Os, i, ti, ei) : C.At(C.ground(T, I, Os), i, ti)}
  +tt = {out_dir(T, I, Os, w, k, tk, ek, uk, X, Y, S0, ck, lo) : {B.touching(tk, C.out_tile(P.Outlet{X, Y, S0})) == Some{S0} : Maybe<&2, Game.Rot>}}
  +pa = {X.one_low(C.ground(T, I, Os), i, 0n, o, tk, ti, gi, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : No(Nat.is_eq(_, o))
    N.lt_no2(i, o, A.lt_le_trans(i, B.tlen(B.shift(T)), o, C.at_short(B.shift(T), i, ti, ei), no), Nat.is_eq(i, o), {==})), ht) : Yes(Nat.is_lt(0n, B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)))}
  +lg = {X.long(C.ground(T, I, Os), o, 0n, o, tk, C.out_tile(P.Outlet{X, Y, S0}), X.raws(C.ground(T, I, Os), 0n, o, tk), eo, (%Equal.sym(Nat, Nat.add(o, 0n), o, A.add_zero(o)) : Yes(Nat.is_eq(_, o))
    M.nat_same(o)), (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(tk, C.out_tile(P.Outlet{X, Y, S0})), Some{S0}, tt) : Yes(W.touched(_))
    {==})) : Yes(Nat.is_le(1n+B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n), X.plen(B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)))))}
  ((lift_none(C.site_parts(C.ground(T, I, Os), on), k, B.set_of(tk), sn, Z.lift_at(C.ground(T, I, Os), on, k, tk, gk, uk)), (Ri.pins(C.ground(T, I, Os), T, I, Os, w, on, k, tk, ek, uk, i, le, 0n, {==}), X.places_all(C.ground(T, I, Os), o, T, I, Os, w, on, k, tk, ek, uk, i, hu, o, C.out_tile(P.Outlet{X, Y, S0}), S0, tt, pa, 0n, {==}, eo, A.add_zero(o)))),
   ((X.all_in(C.ground(T, I, Os), C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk, o, 0n, {==}), X.two_up(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n), X.plen(B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk))), pa, lg)),
    (Pl.refute(Nat.is_eq(k, i), +y => Z.sm_no_unl(B.block_of(ti), si, (%L.same_at(C.ground(T, I, Os), k, i, tk, ti, M.nat_sound(k, i, y), gk, gi) : Yes(W.is_unl(B.block_of(_)))
      uk))), N.lt_no2(k, o, A.lt_le_trans(k, B.tlen(B.shift(T)), o, C.at_short(B.shift(T), k, tk, ek), no), Nat.is_eq(k, o), {==}))))

def began(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +le: Yes(Ti.lean(B.shift(T), C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), i, tk)), +hu: Yes(W.hush(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))) -> Se.Began(i, o, k, B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk), C.site_parts(C.ground(T, I, Os), on), B.cells(C.ground(T, I, Os), 0n, C.ground(T, I, Os), Nil{}, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk))), B.order(C.ground(T, I, Os), 0n)):
  +n = {List.length(&2, B.Part, C.site_parts(C.ground(T, I, Os), on)) : Nat}
  (((%X.rows_at(k, X.marks(C.ground(T, I, Os), 0n, o, tk)) : Se.First(k, B.Lift{0, M.Silicon{}, B.ranks(B.partners(B.near(C.ground(T, I, Os), 0n, tk), _))}, B.cells(C.ground(T, I, Os), 0n, C.ground(T, I, Os), Nil{}, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk))), B.order(C.ground(T, I, Os), 0n))
      Ri.lift_first(C.ground(T, I, Os), X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), k, tk, C.in_site(T, I, Os, k, tk, ek), uk)),
     (Ri.smelt_first(C.ground(T, I, Os), X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), i, ti, C.in_site(T, I, Os, i, ti, ei), si), belt_cell(C.spot_out(X, Y, S0, C.G1{}), S0, C.ground(T, I, Os), X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), o, eo))),
   ((Wh.avoids(n, C.ground(T, I, Os), on, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), [k], i, X.shy_i(C.ground(T, I, Os), T, I, Os, w, k, i, ti, C.in_site(T, I, Os, i, ti, ei), al, 0n, {==})), Wh.avoids(n, C.ground(T, I, Os), on, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), [k], o, X.shy_o(C.ground(T, I, Os), T, I, Os, w, k, tk, ek, X, Y, S0, ck, lo, o, eo, no, v, ev, 0n, {==}))),
    (Ri.ovens(C.ground(T, I, Os), T, I, Os, w, on, k, tk, ek, uk, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), i, 0n, {==}), Ri.hollows(C.ground(T, I, Os), C.ground(T, I, Os), X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), o, tk, 0n, {==}))))

def given(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +le: Yes(Ti.lean(B.shift(T), C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), i, tk)), +hu: Yes(W.hush(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{})), +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool) -> Se.Given(A.pred(B.smelters(T)), Se.Spots{i, o, S0, A.pred(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)), v, k, B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk)}, B.Live{B.Plant{C.site_parts(C.ground(T, I, Os), on), C.feeds_here(T, I, Os)}, B.State{B.cells(C.ground(T, I, Os), 0n, C.ground(T, I, Os), Nil{}, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk))), B.order(C.ground(T, I, Os), 0n), levels, clock, warm, fault}}):
  ((fed(T, I, Os, w, on, k, tk, ek, uk, i, ti, ei, si, al, le, hu, ht, sn, X, Y, S0, ck, lo, o, eo, no, v, ev), ringed(T, I, Os, w, on, k, tk, ek, uk, i, ti, ei, si, al, le, hu, ht, sn, X, Y, S0, ck, lo, o, eo, no, v, ev)), (Fe.spare(T, I, Os, on, i, ti, ei, si), began(T, I, Os, w, on, k, tk, ek, uk, i, ti, ei, si, al, le, hu, ht, sn, X, Y, S0, ck, lo, o, eo, no, v, ev)))

# ---- Finding them ----

def Ready(+d: B.Design) -> Type:
  &l: B.Luck -> (&s: Se.Spots -> Se.Setup(d, l, s))

def power_here(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +grid: +List<Game.Link>) -> +List<Bool>:
  B.power(C.ground(T, I, Os), B.grid_nodes(grid, B.shift(T)), B.grid_of(B.leads(I, B.shift(T), B.tlen(B.shift(T)))))

def ready(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +le: Yes(Ti.lean(B.shift(T), C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), i, tk)), +hu: Yes(W.hush(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  +l = {B.Luck{Nil{}, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk))} : B.Luck}
  (l, (Se.Spots{i, o, S0, A.pred(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)), v, k, B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk)}, given(T, I, Os, w, power_here(T, I, Os, grid), k, tk, ek, uk, i, ti, ei, si, al, le, hu, ht, sn, X, Y, S0, ck, lo, o, eo, no, v, ev, B.zeros(C.feeds_here(T, I, Os)), 0n, False{},
    Bool.not(B.placed(B.Design{B.Layout{w0, h0, T}, I, Os, grid})) || B.dock_short(B.site(B.Design{B.Layout{w0, h0, T}, I, Os, grid}), l))))

def put_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +le: Yes(Ti.lean(B.shift(T), C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), i, tk)), +hu: Yes(W.hush(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), h: Mo.Put(B.drains(Os, B.shift(T)), X, Y, S0)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (p, q) = h
  (+a, ea0) = p
  (+b, eb0) = q
  +ea = {ea0 : C.At(C.drawn_out(T, Os), a, C.out_tile(P.Outlet{X, Y, S0}))}
  +eb = {eb0 : C.At(C.sinks(T, Os), b, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))}
  +xs = {C.extras(T, I) : +List<B.Tile>}
  +ds = {C.drawn_out(T, Os) : +List<B.Tile>}
  +bs = {B.backs(C.back_leads(T, I)) : +List<B.Tile>}
  +ks = {C.sinks(T, Os) : +List<B.Tile>}
  +r3 = {List.append(&2, B.Tile, bs, ks) : +List<B.Tile>}
  +r2 = {List.append(&2, B.Tile, ds, r3) : +List<B.Tile>}
  +r1 = {List.append(&2, B.Tile, xs, r2) : +List<B.Tile>}
  ready(w0, h0, grid, T, I, Os, w, k, tk, ek, uk, i, ti, ei, si, al, le, hu, ht, sn, X, Y, S0, ck, lo, Nat.add(B.tlen(B.shift(T)), Nat.add(B.tlen(xs), a)),
    C.at_right(B.shift(T), r1, Nat.add(B.tlen(xs), a), C.out_tile(P.Outlet{X, Y, S0}), C.at_right(xs, r2, a, C.out_tile(P.Outlet{X, Y, S0}), C.at_left(ds, a, r3, C.out_tile(P.Outlet{X, Y, S0}), ea))), A.le_add_r(B.tlen(B.shift(T)), Nat.add(B.tlen(xs), a)),
    Nat.add(B.tlen(B.shift(T)), Nat.add(B.tlen(xs), Nat.add(B.tlen(ds), Nat.add(B.tlen(bs), b)))),
    C.at_right(B.shift(T), r1, Nat.add(B.tlen(xs), Nat.add(B.tlen(ds), Nat.add(B.tlen(bs), b))), C.void_tile(P.Outlet{X, Y, S0}, C.G2{}), C.at_right(xs, r2, Nat.add(B.tlen(ds), Nat.add(B.tlen(bs), b)), C.void_tile(P.Outlet{X, Y, S0}, C.G2{}), C.at_right(ds, r3, Nat.add(B.tlen(bs), b), C.void_tile(P.Outlet{X, Y, S0}, C.G2{}), C.at_right(bs, ks, b, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}), eb)))))

def outs_good(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os)) -> Yes(B.outlets_ok(Os, T, B.bounds(T))):
  (a, r1) = w
  (b, r2) = r1
  (c, d) = r2
  d

def way_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +le: Yes(Ti.lean(B.shift(T), C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), i, tk)), +hu: Yes(W.hush(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), h: Mo.Way(Os, X, Y)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (+m, h1) = h
  (+S0, e0) = h1
  +em = {e0 : C.OutAt(Os, m, P.Outlet{X, Y, S0})}
  put_2(w0, h0, grid, T, I, Os, w, k, tk, ek, uk, i, ti, ei, si, al, le, hu, ht, sn, X, Y, S0, ck, L.looks_of(T, X, Y, S0, C.out_port(Os, m, T, B.bounds(T), P.Outlet{X, Y, S0}, em, outs_good(T, I, Os, w))),
    Mo.put_at(Os, m, B.shift(T), X, Y, S0, em, Mo.unl_faces(B.find(B.shift(T), 0n, 4n+X, 4n+Y), Nat.add(k, 0n), tk, S0,
      C.found_is(B.shift(T), k, 0n, tk, C.port_cell(X, Y), ek, ck, PF.apart_pre(B.shift(T), PF.outer(I, Os, B.shift(T)), C.world_apart(T, I, Os, w))), uk)))

def leaks_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +le: Yes(Ti.lean(B.shift(T), C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), i, tk)), +hu: Yes(W.hush(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), h: W.Leaks(T, I, Os, tk)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (h1, h2) = h
  (uk0, la0) = h1
  (h3, h4) = h2
  (u2, lb0) = h3
  (+X, h5) = h4
  (+Y, h6) = h5
  (ck0, h7) = h6
  (of, ou0) = h7
  +uk = {uk0 : Yes(W.is_unl(B.block_of(tk)))}
  +la = {la0 : Yes(H.lets(B.set_of(tk), M.Coal{}))}
  +lb = {lb0 : Yes(H.lets(B.set_of(tk), M.Sand{}))}
  +ck = {ck0 : Yes(C.over_link(tk, C.port_cell(X, Y)))}
  +ou = {ou0 : Yes(Nat.is_le(1n, S.outs_at(Os, X, Y)))}
  way_2(w0, h0, grid, T, I, Os, w, k, tk, ek, uk, i, ti, ei, si, al, le, hu, ht, free_set(B.set_of(tk), la, lb), X, Y, ck, Mo.way_of(Os, X, Y, ou))

def tight_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), h: Ti.Tight(T, I, Os)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (+i, h1) = h
  (+ti, h2) = h1
  (+k, h3) = h2
  (+tk, h4) = h3
  (a, b) = h4
  (a1, a2) = a
  (ei0, si0) = a1
  (a3, lk) = a2
  (ek0, al0) = a3
  (le0, b1) = b
  (hu0, ht0) = b1
  +ei = {ei0 : C.At(B.shift(T), i, ti)}
  +si = {si0 : Yes(PF.sm(ti))}
  +ek = {ek0 : C.At(B.shift(T), k, tk)}
  +al = {al0 : Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k))}
  +le = {le0 : Yes(Ti.lean(B.shift(T), C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), i, tk))}
  +hu = {hu0 : Yes(W.hush(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), tk))}
  +ht = {ht0 : Yes(W.touched(B.touching(tk, ti)))}
  leaks_2(w0, h0, grid, T, I, Os, w, i, ti, ei, si, k, tk, ek, al, le, hu, ht, lk)

law set_up:
  for +d: B.Design
  for +q: Rate.Request
  for +lg: Yes(B.legal(d, q))
  for h: Ti.Tighten(d)
  Ready(d)

def set_up(d, q, lg, h):
  match d:
    case B.Design{B.Layout{+w0, +h0, +T}, +I, +Os, +grid}:
      tight_2(w0, h0, grid, T, I, Os, C.world_of(w0, h0, T, I, Os, grid, q, lg), h)
