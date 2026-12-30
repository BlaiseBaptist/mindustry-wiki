# The run's half of the tap law: an unset unloader on an outlet, beside smelters with at most two other
# unloaders each, keeps the print from using all its smelters.
import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as Cy
import ./Flow.bend as Fl
import ./Handover.bend as H
import ../Inventory.bend as I
import ./Law.bend as L
import ./LeakAges.bend as G
import ./LeakSetup.bend as X
import ./LeakStart.bend as St
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./SharedSize.bend as S
import ./Supply.bend as Supply
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakQuiet.bend as U

import ./LeakGroup.bend as K
import ./LeakVisit.bend as V
import ./LeakStill.bend as R
import ./LeakRun.bend as Ru
import ./TapSetup.bend as Se
import ./TapStill.bend as Sl
import ./TapDay.bend as D

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def first_hush2(+o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<K.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>, +ck: {V.cell(cells, k) == Some{B.Lift{0, M.Silicon{}, ps}} : Maybe<&2, B.Cell>}, +ok: {V.cnt(order, k) == 1n : Nat}, +co: {V.cell(cells, o) == Some{B.Belt{M.Empty{}, M.one(), 0n}} : Maybe<&2, B.Cell>}, +oo: {V.cnt(order, o) == 1n : Nat},
  uo: U.Unlisted(o, k, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), al: K.Alives(js, 0n, k, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), hx: R.Hollows(xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}})) -> Sl.Hush(0n, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  ((((0n, co), uo), (((0n, (ck, ok)), St.first_once(k, B.Lift{0, M.Silicon{}, ps}, cells, order, ck, ok, {==})), St.first_once(o, B.Belt{M.Empty{}, M.one(), 0n}, cells, order, co, oo, {==}))), (al, hx))

def first_hush(+o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<K.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>, h: Se.Began(o, k, ps, js, xs, parts, cells, order)) -> Sl.Hush(0n, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}):
  (h1, h2) = h
  (h3, h4) = h1
  (ck, ok) = h3
  (co, oo) = h4
  (uo, h5) = h2
  (ov, hx) = h5
  first_hush2(o, k, ps, js, xs, parts, cells, order, ck, ok, co, oo, uo, St.first_alives(js, k, parts, cells, order, ov), hx)

def begun(+z: Nat, s: X.Spots, x: B.Live, gr: Y.Geared(M.Nominal{}, Y.parts_in(St.plant_in(x))), h: Se.Given(z, s, x)) -> D.Rest(0n, z, Y.ovens(Y.parts_in(St.plant_in(x))), s, x):
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      (h1, h2) = h
      (f, r) = h1
      (f1, f2) = f
      (hid, unf) = f1
      (eo, es) = f2
      (r1, r2) = r
      (ek, r3) = r1
      (r4, r5) = r2
      (mi, ko) = r5
      (sp, be) = h2
      ((((((mi, hid), eo), (((gr, ek), r3), (r4, ko))), es), unf), (sp, first_hush(o, k, ps, js, xs, parts, cells, order, be)))

# A print that starts so and delivers r has z smelters to spare for it.
def rate_tap(+z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, +r: Rate.Rate, +n: Nat, +want: Yes(Nat.is_lt(0n, Rate.num(r))), +start: T.Le(Y.held(U.sil(), x), 0n), +g: Y.Good(M.Nominal{}, p, x), h: D.Rest(0n, z, p, s, x),
  claim: Cy.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), x)) -> Yes(H.ample(r, n, z)):
  (+c, all) = claim
  Ru.rate_in(z, x, r, n, c, want, start, all, D.aged(1n+Nat.mul(c, 40n), z, s, x, D.ages(1n+Nat.mul(c, 40n), 0n, z, p, s, x, g, h)))

def tap_ample(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, +s: X.Spots, set: Se.Setup(d, l, s), +want: Y.Wants(q), legal: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), del: L.delivers(B.init(B.Job{d, M.Nominal{}, l}), q, n)) -> Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, A.pred(X.smelters_in(d)))):
  +x = {B.init(B.Job{d, M.Nominal{}, l}) : B.Live}
  +p = {Y.ovens(Y.parts_in(St.plant_in(x))) : Nat}
  +g = {Ru.first_good(d, M.split(q, Nat.sub(n, 1n)), l, legal) : Y.Good(M.Nominal{}, p, x)}
  rate_tap(A.pred(X.smelters_in(d)), p, s, x, Rate.per_tick(T.wanted_of(q)), n, Ru.wants_tick(q, want),
    Y.start_none(B.site(d), M.Nominal{}, Y.OfSilicon{}, l, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l), {==}), g,
    begun(A.pred(X.smelters_in(d)), s, x, St.geared_in(x, p, g), set),
    Service.one_delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), x, n, del))

def tap_run(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, +s: X.Spots, set: Se.Setup(d, l, s), +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), w: L.works(q, d, n)) -> Empty:
  (ok, more) = w
  (own, any) = more
  Ru.leak_end(q, d, n, want, pn, al, tap_ample(q, d, n, l, s, set, want,
    M.left(B.legal(d, M.split(q, Nat.sub(n, 1n))), L.enough(L.inlets(d), M.Coal{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})), ok),
    Ru.own_silicon(q, d, n, l, own(l))))
