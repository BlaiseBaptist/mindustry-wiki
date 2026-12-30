# The tap law over time: the inlets, the end of a tick, and all ticks. The print faults some day, or it makes
# no more than all its smelters but one.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakPick.bend as K
import ./LeakTurn.bend as N
import ./LeakStill.bend as R
import ./Cycle.bend as Cy
import ./Ports.bend as Po
import ./Rate.bend as Rate
import ./LeakOut.bend as F
import ./LeakPour.bend as E
import ./LeakNight.bend as I
import ./LeakSetup.bend as X
import ./LeakDay.bend as D
import ./LeakAges.bend as H
import ./TapBill.bend as P
import ./TapStill.bend as St
import ./TapTurns.bend as Tu

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- One item from an inlet ----

def gave_hush2(+n: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, ho: U.Hidden(o, parts), +fo: Yes(V.away(to, o)),
  ba: U.Bare(o, w), +uo: U.Unlisted(o, k, parts, w), +c: R.Clock(n, k, ps, w), +ok: O.Once(k, w), +oo: O.Once(o, w), al: G.Alives(js, n, k, parts, w), hx: R.Hollows(xs, w)) -> St.Hush(n, o, k, ps, js, xs, parts, v):
  (o1, o2) = ho
  +uk = {R.clock_lifts(n, k, ps, w, c) : Yes(V.lifts(V.cell(B.cells_of(w), k)))}
  (((U.bare_same(o, w, v, ba, U.kept_cell(o, w, v, E.gave(True{}, o, ripe, parts, t, to, dir, back, item, w, v, eg, o2, fo))), E.gave_avoids(List.length(&2, B.Part, parts), [k], o, ripe, parts, t, to, dir, back, item, w, v, eg, uo)),
      ((R.clock_same(n, k, ps, w, v, c, E.gave_alone(k, ripe, parts, t, to, dir, back, item, w, v, eg, uk)), E.gave_once(k, ripe, parts, t, to, dir, back, item, w, v, eg, ok)), E.gave_once(o, ripe, parts, t, to, dir, back, item, w, v, eg, oo))),
    (E.gave_alives(js, n, k, ripe, parts, t, to, dir, back, item, w, v, eg, uk, al), E.gave_hollows(xs, ripe, parts, t, to, dir, back, item, w, v, eg, hx)))

def gave_hush(+n: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +ho: U.Hidden(o, parts), +fo: Yes(V.away(to, o)), h: St.Hush(n, o, k, ps, js, xs, parts, w)) -> St.Hush(n, o, k, ps, js, xs, parts, v):
  (h2, ar) = h
  (st, tu) = h2
  (ba, uo) = st
  (t1, oo) = tu
  (c, ok) = t1
  (al, hx) = ar
  gave_hush2(n, o, k, ps, js, xs, ripe, parts, t, to, dir, back, item, w, v, eg, ho, fo, ba, uo, c, ok, oo, al, hx)

def hush_cold(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, mi: Yes(R.mated(js, i)), pins: G.Pins(js, k, parts), h: St.Hush(n, o, k, ps, js, xs, parts, w)) -> P.Cold(V.core(V.cell(B.cells_of(w), i))):
  (h2, ar) = h
  (al, hx) = ar
  P.fits_cold(n, i, k, parts, w, P.fits(js, i, n, k, parts, w, mi, pins, al))

# ---- All items of one inlet, and all inlets ----

# Quiet, nothing is done yet, and smelter i holds at least c0.
def Eve(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +c0: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Both(St.Hush(n, o, k, ps, js, xs, parts, w), {V.done_of(w) == Nil{} : +List<Nat>}), T.Le(c0, P.load(i, w)))

def EveF(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +c0: Nat, +parts: +List<B.Part>, f: B.Fill) -> Data:
  match f:
    case B.Fill{level, count, +w}:
      Eve(n, i, o, k, ps, js, xs, c0, parts, w)

def gave_eve(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +c0: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, +ho: U.Hidden(o, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(V.away(to, o)), h: Eve(n, i, o, k, ps, js, xs, c0, parts, w)) -> Eve(n, i, o, k, ps, js, xs, c0, parts, v):
  (h0, le) = h
  (+h1, d) = h0
  ((gave_hush(n, o, k, ps, js, xs, ripe, parts, t, to, dir, back, item, w, v, eg, ho, fo, h1), Equal.trans(+List<Nat>, V.done_of(v), V.done_of(w), Nil{},
      E.rel_done(w, v, E.got_rel(B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w), False{}, 0n, w, v, eg, V.ripe_rel(ripe, False{}, 0n, parts, {==}, t, to, dir, B.supply(back), item, w, {==}))), d)),
    A.le_trans(c0, P.load(i, w), P.load(i, v), le, P.load_kept(i, w, v, hush_cold(n, i, o, k, ps, js, xs, parts, w, mi, pins, h1), E.gave_drop(i, ripe, parts, t, to, dir, back, item, w, v, eg))))

def fed_eve(got: Maybe<&2, B.Work>, +n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +c0: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +level: Nat, +unit: Nat, +count: Nat, +e: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == got : Maybe<&2, B.Work>},
  +ho: U.Hidden(o, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(V.away(to, o)), h: Eve(n, i, o, k, ps, js, xs, c0, parts, w)) -> EveF(n, i, o, k, ps, js, xs, c0, parts, B.fed(got, level, unit, count, w)):
  match got:
    case Some{+v}:
      gave_eve(n, i, o, k, ps, js, xs, c0, ripe, parts, t, to, dir, back, item, w, v, e, ho, mi, pins, fo, h)
    case None{}:
      h

def fill_go_eve(z: Nat, +n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +c0: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, f: B.Fill, +ho: U.Hidden(o, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(V.away(to, o)), h: EveF(n, i, o, k, ps, js, xs, c0, parts, f)) -> EveF(n, i, o, k, ps, js, xs, c0, parts, B.fill.go(z, parts, t, to, dir, back, unit, item, f)):
  match z:
    case 0n:
      h
    case 1n+p:
      match f:
        case B.Fill{+level, +count, +w}:
          fill_go_eve(p, n, i, o, k, ps, js, xs, c0, parts, t, to, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w), level, unit, count, w), ho, mi, pins, fo,
            fed_eve(B.ripe_give(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w), n, i, o, k, ps, js, xs, c0, Nat.is_le(unit, level), parts, t, to, dir, back, item, w, level, unit, count, {==}, ho, mi, pins, fo, h))

def capped_eve(-unit: Nat, +n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +c0: Nat, +parts: +List<B.Part>, f: B.Fill, h: EveF(n, i, o, k, ps, js, xs, c0, parts, f)) -> EveF(n, i, o, k, ps, js, xs, c0, parts, B.capped(unit, f)):
  match f:
    case B.Fill{level, count, w}:
      h

def absorb_eve(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +c0: Nat, +parts: +List<B.Part>, f: B.Fill, acc: B.Pour, item: M.Item, h: EveF(n, i, o, k, ps, js, xs, c0, parts, f)) -> Eve(n, i, o, k, ps, js, xs, c0, parts, B.work_of(B.absorb(f, acc, item))):
  match f acc item:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      h

def pour_eve(fs: +List<B.Feed>, +n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +c0: Nat, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +ho: U.Hidden(o, parts), +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(X.unfed(fs, o)), h: Eve(n, i, o, k, ps, js, xs, c0, parts, B.work_of(acc))) -> Eve(n, i, o, k, ps, js, xs, c0, parts, B.work_of(B.pour(fs, parts, t, levels, acc))):
  match fs:
    case Nil{}:
      h
    case Con{B.Feed{+to, +dir, +back, +item, +rate}, +r}:
      pour_eve(r, n, i, o, k, ps, js, xs, c0, parts, t, Po.tail0(levels), B.absorb(B.fill(B.Feed{to, dir, back, item, rate}, parts, t, Po.head0(levels), B.work_of(acc)), acc, item), ho, mi, pins, M.right(V.away(to, o), X.unfed(r, o), fo),
        absorb_eve(n, i, o, k, ps, js, xs, c0, parts, B.fill(B.Feed{to, dir, back, item, rate}, parts, t, Po.head0(levels), B.work_of(acc)), acc, item,
          capped_eve(Rate.den(rate), n, i, o, k, ps, js, xs, c0, parts, B.fill.go(6n, parts, t, to, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), Po.head0(levels)), 0n, B.work_of(acc)}),
            fill_go_eve(6n, n, i, o, k, ps, js, xs, c0, parts, t, to, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), Po.head0(levels)), 0n, B.work_of(acc)}, ho, mi, pins, M.left(V.away(to, o), X.unfed(r, o), fo), h))))

# ---- From the end of the round to the next tick ----

def cold_awake(c: Maybe<&2, B.Cell>, h: P.Cold(V.core(c))) -> {M.ones(B.asleep(c)) == 0n : Nat}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+a0, +a1, +a2}}:
      Empty.absurd({M.ones(B.asleep(Some{B.Belt{a0, a1, a2}})) == 0n : Nat}, h)
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      {==}
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      {==}
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      {==}
    case Some{B.Lift{+a0, +a1, +a2}}:
      {==}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      {==}
    case Some{B.Still{}}:
      {==}

def fits_once(+n: Nat, +i: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work, h: P.Fits(n, i, k, parts, w)) -> O.Once(i, w):
  (a, x) = h
  (ov, on) = a
  on

def night2(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, mi: Yes(R.mated(js, i)), pins: G.Pins(js, k, parts), ba: U.Bare(o, B.Work{cells, done, Nil{}, sold, wrong, lost}), uo: U.Unlisted(o, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), +c: R.Clock(n, k, ps, B.Work{cells, done, Nil{}, sold, wrong, lost}), +ok: O.Once(k, B.Work{cells, done, Nil{}, sold, wrong, lost}), oo: O.Once(o, B.Work{cells, done, Nil{}, sold, wrong, lost}), +al: G.Alives(js, n, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), hx: R.Hollows(xs, B.Work{cells, done, Nil{}, sold, wrong, lost}), pd: P.Owed(b, i, parts, B.Work{cells, done, Nil{}, sold, wrong, lost})) ->
    M.Both(St.Hush(1n+n, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), M.Both(P.Owed(b, i, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), {V.cnt(done, i) == 1n : Nat})):
  +tk = {I.night_todo(k, cells, done, sold, wrong, lost, ok, J.lift_awake(V.cell(cells, k), R.clock_lifts(n, k, ps, B.Work{cells, done, Nil{}, sold, wrong, lost}, c))) : {J.todo(k, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}) == 1n : Nat}}
  +fi = {P.fits(js, i, n, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}, mi, pins, al) : P.Fits(n, i, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost})}
  ((((ba, uo), ((I.night_clock(n, k, ps, cells, done, sold, wrong, lost, tk, c), I.night_once(k, cells, done, sold, wrong, lost, ok)), I.night_once(o, cells, done, sold, wrong, lost, oo))),
      (I.night_alives(js, n, k, parts, cells, done, sold, wrong, lost, tk, al), I.night_hollows(xs, cells, done, sold, wrong, lost, hx))),
    (pd, I.done_one(V.cnt(done, i), V.nap(cells, i), fits_once(n, i, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}, fi), cold_awake(V.cell(cells, i), P.fits_cold(n, i, k, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}, fi)))))

def night(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, mi: Yes(R.mated(js, i)), pins: G.Pins(js, k, parts), h: St.Quiet(n, b, i, o, k, ps, js, xs, parts, B.Work{cells, done, Nil{}, sold, wrong, lost})) ->
    M.Both(St.Hush(1n+n, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), M.Both(P.Owed(b, i, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), {V.cnt(done, i) == 1n : Nat})):
  (h1, bi) = h
  (h2, ar) = h1
  (st, tu) = h2
  (ba, uo) = st
  (t1, oo) = tu
  (c, ok) = t1
  (al, hx) = ar
  (pd, sd) = bi
  night2(n, b, i, o, k, ps, js, xs, parts, cells, done, sold, wrong, lost, mi, pins, ba, uo, c, ok, oo, al, hx, pd)

# ---- One tick ----

# What smelter i holds.
def kept(s: X.Spots, x: B.Live) -> Nat:
  match s x:
    case X.Spots{i, o, rot, ud, v, k, ps, js, xs} B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      Y.cwm(U.sil(), V.cell(cells, i))

# Nothing has leaked for n ticks.
def Rest(+n: Nat, +z: Nat, +p: Nat, s: X.Spots, x: B.Live) -> Data:
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      M.Both(M.Both(M.Both(St.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}), Yes(X.unfed(feeds, o))), M.Both(T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), St.Hush(n, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}})))

def Even(+z: Nat, +was: Nat, +c0: Nat, r: M.Report, +s: X.Spots, +y: B.Live) -> Data:
  T.Le(Nat.add(Nat.add(Nat.mul(M.silicon_in(r), 40n), Y.held(U.sil(), y)), c0), Nat.add(Nat.add(z, was), kept(s, y)))

def Fate1(b: Bool, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +was: Nat, +c0: Nat, +r: M.Report, +y: B.Live) -> Data:
  match b:
    case True{}:
      D.Gone(1n, s, y)
    case False{}:
      M.Both(Rest(1n+n, z, p, s, y), Even(z, was, c0, r, s, y))

def Fate(+n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +was: Nat, +c0: Nat, +r: M.Report, +y: B.Live) -> Data:
  Sigma<&2, &2, Bool, b => Fate1(b, n, z, p, s, was, c0, r, y)>

def even_go(+z: Nat, +p: Nat, +b: Nat, +was: Nat, +ov: Nat, +c: Nat, +got: Nat, +sold: Nat, +left: Nat, +t0: Nat, +t1: Nat, +c0: Nat, +c1: Nat, +le: T.Le(got, sold), +et: {t1 == t0 : Nat}, +one: {c == 1n : Nat},
  +pd: T.Le(Nat.add(Nat.add(Nat.mul(sold, 40n), Nat.add(left, t0)), Nat.mul(ov, c)), Nat.add(b, c1)), +hb: T.Le(Nat.add(b, c0), Nat.add(p, was)), +hp: T.Le(p, Nat.add(z, ov))) -> T.Le(Nat.add(Nat.add(Nat.mul(got, 40n), Nat.add(left, t1)), c0), Nat.add(Nat.add(z, was), c1)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{11n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{12n}}},
    [T.Claim{T.V{0n}, T.V{5n}},
     T.Claim{T.V{2n}, T.V{6n}},
     T.Claim{T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.V{6n}}}, T.V{7n}}, T.Plus{T.V{8n}, T.V{12n}}},
     T.Claim{T.Plus{T.V{8n}, T.V{11n}}, T.Plus{T.V{9n}, T.V{4n}}},
     T.Claim{T.V{9n}, T.Plus{T.V{3n}, T.V{10n}}},
     T.Claim{T.V{10n}, T.V{7n}}],
    [Nat.mul(got, 40n), left, t1, z, was, Nat.mul(sold, 40n), t0, Nat.mul(ov, c), b, p, ov, c0, c1],
    (A.mul_le_mul_r(got, sold, 40n, le), (A.le_of_eq(t1, t0, et), (pd, (hb, (hp, (H.one_times(ov, c, one), Unit{})))))), {==})

def calm_close(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +b: Nat, +was: Nat, +c0: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +levels: +List<Nat>, +coal: Nat, +sand: Nat, +now: Nat, +fault: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +fr: St.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hb: T.Le(Nat.add(b, c0), Nat.add(p, was)),
  h: M.Both(St.Hush(1n+n, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), M.Both(P.Owed(b, i, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), {V.cnt(done, i) == 1n : Nat}))) -> Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, was, c0, B.report_of(B.close(B.Pour{levels, coal, sand, B.Work{cells, done, Nil{}, sold, wrong, lost}}, now, fault)), B.after(B.Plant{parts, feeds}, B.close(B.Pour{levels, coal, sand, B.Work{cells, done, Nil{}, sold, wrong, lost}}, now, fault))):
  (h1, h2) = h
  (pd, one) = h2
  (False{}, ((((fr, es), fo), (hp, h1)),
    even_go(z, p, b, was, Y.oven_on(List.get(&2, B.Part, parts, i)), V.cnt(done, i), M.deliver(fault || (lost || wrong), sold), sold, Y.tot(U.sil(), cells), Y.turns(0n, parts, done), Y.turns(0n, parts, List.reverse.go(&2, Nat, done, Nil{})), c0, Y.cwm(U.sil(), V.cell(cells, i)), H.sold_less(fault || (lost || wrong), sold),
      Equal.trans(Nat, Y.turns(0n, parts, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(Y.turns(0n, parts, done), 0n), Y.turns(0n, parts, done), Y.reversed(0n, parts, done, Nil{}), A.add_zero(Y.turns(0n, parts, done))), one, pd, hb, hp)))

def round_close(y: Bool, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +b: Nat, +was: Nat, +c0: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +levels: +List<Nat>, +coal: Nat, +sand: Nat, +now: Nat, +fault: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +fr: St.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hb: T.Le(Nat.add(b, c0), Nat.add(p, was)),
  h: Tu.Round(y, n, b, i, o, k, ps, js, xs, parts, B.Work{cells, done, todo, sold, wrong, lost}), +ov: F.Over(B.Work{cells, done, todo, sold, wrong, lost})) -> Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, was, c0, B.report_of(B.close(B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}, now, fault)), B.after(B.Plant{parts, feeds}, B.close(B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}, now, fault))):
  match y todo:
    case True{} todo:
      (True{}, D.drip_end(0n, i, o, rot, ud, v, k, ps, js, xs, parts, feeds, B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}, now, fault, eo, es, h, ov))
    case False{} Nil{}:
      calm_close(i, o, rot, ud, v, k, ps, js, xs, n, z, p, b, was, c0, parts, feeds, levels, coal, sand, now, fault, cells, done, sold, wrong, lost, fr, eo, es, mi, pins, fo, hp, hb, night(n, b, i, o, k, ps, js, xs, parts, cells, done, sold, wrong, lost, mi, pins, h))
    case False{} Con{+a, +rest}:
      (True{}, (True{}, D.broken(fault, lost || wrong, D.over_more(lost || wrong, ov))))

def round_end(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +b: Nat, +was: Nat, +c0: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, pp: B.Pour, +now: Nat, +fault: Bool, +fr: St.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hb: T.Le(Nat.add(b, c0), Nat.add(p, was)), h: Tu.Rounds(n, b, i, o, k, ps, js, xs, parts, B.work_of(pp)), +ov: F.Over(B.work_of(pp))) -> Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, was, c0, B.report_of(B.close(pp, now, fault)), B.after(B.Plant{parts, feeds}, B.close(pp, now, fault))):
  match pp:
    case B.Pour{+levels, +coal, +sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      (y, k0) = h
      round_close(y, i, o, rot, ud, v, k, ps, js, xs, n, z, p, b, was, c0, parts, feeds, levels, coal, sand, now, fault, cells, done, todo, sold, wrong, lost, fr, eo, es, mi, pins, fo, hp, hb, k0, ov)

def round_end2(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +b: Nat, +was: Nat, +c0: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +pp: B.Pour, +now: Nat, +fault: Bool, +fr: St.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hb: T.Le(Nat.add(b, c0), Nat.add(p, was)), h: M.Both(Tu.Rounds(n, b, i, o, k, ps, js, xs, parts, B.work_of(pp)), F.Over(B.work_of(pp)))) -> Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, was, c0, B.report_of(B.close(pp, now, fault)), B.after(B.Plant{parts, feeds}, B.close(pp, now, fault))):
  (a, c) = h
  round_end(i, o, rot, ud, v, k, ps, js, xs, n, z, p, b, was, c0, parts, feeds, pp, now, fault, fr, eo, es, mi, pins, fo, hp, hb, a, c)

# ---- The bill at the start of the round ----

def rejoin(+g: Y.Side, xs: +List<B.Cell>, +i: Nat) -> T.Le(Y.tot(g, xs), Nat.add(Y.cwm(g, List.get(&2, B.Cell, xs, i)), Y.ex(g, xs, i))):
  match xs i:
    case Nil{} _:
      {==}
    case Con{+x, +t} 0n:
      A.le_refl(Nat.add(Y.cw(g, x), Y.tot(g, t)))
    case Con{+x, +t} 1n+i:
      T.lin(T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{3n}, T.Plus{T.V{0n}, T.V{2n}}}],
        [Y.cwm(g, List.get(&2, B.Cell, t, i)), Y.cw(g, x), Y.ex(g, t, i), Y.tot(g, t)], (rejoin(g, t, i), Unit{}), {==})

def owed_begin(+b: Nat, +i: Nat, +parts: +List<B.Part>, +w: B.Work, +tt: Nat, +c0: Nat, +ex: Nat, +tu: Nat, +h: T.Le(Y.bud(U.sil(), parts, None{}, w), Nat.add(tt, tu)), +j: T.Le(tt, Nat.add(c0, ex)), +eb: {b == Nat.add(ex, tu) : Nat}, +l: T.Le(c0, P.load(i, w)), +d: {V.done_of(w) == Nil{} : +List<Nat>}) -> P.Owed(b, i, parts, w):
  %Equal.sym(Nat, V.cnt(V.done_of(w), i), 0n, H.cnt_none(w, i, d)) : T.Le(Nat.add(Y.bud(U.sil(), parts, None{}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), _)), Nat.add(b, P.load(i, w)))
  %Equal.sym(Nat, b, Nat.add(ex, tu), eb) : T.Le(Nat.add(Y.bud(U.sil(), parts, None{}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), 0n)), Nat.add(_, P.load(i, w)))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.V{5n}, T.Plus{T.V{6n}, T.V{2n}}}, T.Claim{T.V{6n}, T.V{4n}}, T.Claim{T.V{1n}, T.K{0n}}],
    [Y.bud(U.sil(), parts, None{}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), 0n), ex, tu, P.load(i, w), tt, c0], (h, (j, (l, (A.le_of_eq(Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), 0n), 0n, A.mul_zero(Y.oven_on(List.get(&2, B.Part, parts, i)))), Unit{})))), {==})

def wake(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, +tt: Nat, +c0: Nat, +ex: Nat, +tu: Nat, h: Eve(n, i, o, k, ps, js, xs, c0, parts, w), +pay: T.Le(Y.bud(U.sil(), parts, None{}, w), Nat.add(tt, tu)), +j: T.Le(tt, Nat.add(c0, ex)), +eb: {b == Nat.add(ex, tu) : Nat}, +snd: T.Le(Y.bud(U.bad(), parts, None{}, w), 0n)) -> St.Quiet(n, b, i, o, k, ps, js, xs, parts, w):
  (h0, le) = h
  (h1, d) = h0
  (h1, (owed_begin(b, i, parts, w, tt, c0, ex, tu, pay, j, eb, le, d), snd))

def was_enough(+p: Nat, +t: Nat, +u: Nat, +v: Nat, +tt: Nat, +ex: Nat, +c0: Nat, +h: T.Le(Nat.add(tt, u), p), +j: T.Le(Nat.add(c0, ex), t)) -> T.Le(Nat.add(Nat.add(ex, u), c0), Nat.add(p, Nat.add(t, v))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{6n}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{6n}, T.V{5n}}, T.V{0n}}], [t, u, p, v, tt, ex, c0], (h, (j, Unit{})), {==})

# ---- A quiet tick ----

def day(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool, +cl: Y.Clean(feeds), +bad: T.Le(Y.cells_held(U.bad(), parts, 0n, B.State{cells, order, levels, clock, warm, fault}), 0n),
  +most: T.Le(Y.cells_held(Y.Side{M.Nominal{}, Y.OfTurn{}}, parts, 1n, B.State{cells, order, levels, clock, warm, fault}), p), +fr: St.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +mi: Yes(R.mated(js, i)), +pins: G.Pins(js, k, parts), +ho: U.Hidden(o, parts), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hu: St.Hush(n, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}})) -> Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, Y.held(U.sil(), B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), Y.cwm(U.sil(), V.cell(cells, i)), B.report(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), B.step(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}})):
  +t = {B.tick_of(B.later(clock), warm) : B.Tick}
  +p1 = {B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}) : B.Pour}
  +w2 = {B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, B.work_of(p1)) : B.Work}
  +ev = {pour_eve(feeds, n, i, o, k, ps, js, xs, Y.cwm(U.sil(), V.cell(cells, i)), parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, ho, mi, pins, fo, ((hu, {==}), A.le_refl(Y.cwm(U.sil(), V.cell(cells, i))))) : Eve(n, i, o, k, ps, js, xs, Y.cwm(U.sil(), V.cell(cells, i)), parts, B.work_of(p1))}
  +pay = {H.pour_bud(parts, p1, Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)), Y.feeds_ok(feeds, U.sil(), parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)), cl, Y.begin_ok(U.sil(), parts, cells, order))) : T.Le(Y.bud(U.sil(), parts, None{}, B.work_of(p1)), Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)))}
  +snd = {Y.poured_bad(M.Nominal{}, parts, p1, Nat.add(Y.tot(U.bad(), cells), Y.turns(0n, parts, order)), bad, Y.feeds_ok(feeds, U.bad(), parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, Nat.add(Y.tot(U.bad(), cells), Y.turns(0n, parts, order)), cl, Y.begin_ok(U.bad(), parts, cells, order))) : T.Le(Y.bud(U.bad(), parts, None{}, B.work_of(p1)), 0n)}
  round_end2(i, o, rot, ud, v, k, ps, js, xs, n, z, p, Nat.add(Y.ex(U.sil(), cells, i), Y.turns(1n, parts, order)), Y.held(U.sil(), B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), Y.cwm(U.sil(), V.cell(cells, i)), parts, feeds, B.ran(parts, t, p1), B.later(clock), fault, fr, eo, es, mi, pins, fo, hp,
    was_enough(p, Y.tot(U.sil(), cells), Y.turns(1n, parts, order), Y.turns(0n, parts, order), Y.tot(Y.Side{M.Nominal{}, Y.OfTurn{}}, cells), Y.ex(U.sil(), cells, i), Y.cwm(U.sil(), V.cell(cells, i)), most, Y.parted(U.sil(), cells, i)),
    (%Equal.sym(B.Work, B.work_of(B.ran(parts, t, p1)), w2, D.ran_work(parts, t, p1)) : M.Both(Tu.Rounds(n, Nat.add(Y.ex(U.sil(), cells, i), Y.turns(1n, parts, order)), i, o, k, ps, js, xs, parts, _), F.Over(_))
      Tu.run_calm(Nat.mul(4n, List.length(&2, B.Part, parts)), n, Nat.add(Y.ex(U.sil(), cells, i), Y.turns(1n, parts, order)), i, o, k, ps, js, xs, rot, ud, v, parts, t, fr, eo, es, B.work_of(p1),
        wake(n, Nat.add(Y.ex(U.sil(), cells, i), Y.turns(1n, parts, order)), i, o, k, ps, js, xs, parts, B.work_of(p1), Y.tot(U.sil(), cells), Y.cwm(U.sil(), V.cell(cells, i)), Y.ex(U.sil(), cells, i), Y.turns(1n, parts, order), ev, pay, rejoin(U.sil(), cells, i), {==}, snd))))

def Fixed(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>) -> Data:
  M.Both(M.Both(M.Both(Yes(R.mated(js, i)), G.Pins(js, k, parts)), U.Hidden(o, parts)), {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>})

def frame_fixed(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, f: St.Frame(i, o, rot, ud, v, k, ps, js, xs, parts)) -> Fixed(i, o, rot, ud, v, k, ps, js, xs, parts):
  (f1, f2) = f
  (f3, eo) = f1
  (mi, ho) = f3
  (f5, f6) = f2
  (f7, f8) = f5
  (pins, pl) = f8
  (((mi, pins), ho), eo)

def day_go(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool, g1: M.Both(Y.Geared(M.Nominal{}, parts), Y.Clean(feeds)), g2: M.Both(T.Le(Y.cells_held(U.bad(), parts, 0n, B.State{cells, order, levels, clock, warm, fault}), 0n), T.Le(Y.cells_held(Y.Side{M.Nominal{}, Y.OfTurn{}}, parts, 1n, B.State{cells, order, levels, clock, warm, fault}), p)),
  +fr: St.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, fo: Yes(X.unfed(feeds, o)), hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), hu: St.Hush(n, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), fx: Fixed(i, o, rot, ud, v, k, ps, js, xs, parts)) -> Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, Y.held(U.sil(), B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), Y.cwm(U.sil(), V.cell(cells, i)), B.report(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), B.step(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}})):
  (gd, cl) = g1
  (bad, most) = g2
  (x1, eo) = fx
  (x2, ho) = x1
  (mi, pins) = x2
  day(i, o, rot, ud, v, k, ps, js, xs, n, z, p, parts, feeds, cells, order, levels, clock, warm, fault, cl, bad, most, fr, eo, es, mi, pins, ho, fo, hp, hu)

def one_day(+n: Nat, +z: Nat, +p: Nat, s: X.Spots, x: B.Live, g: Y.Good(M.Nominal{}, p, x), h: Rest(n, z, p, s, x)) -> Fate(n, z, p, s, Y.held(U.sil(), x), kept(s, x), B.report(x), B.step(x)):
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      (g1, g2) = g
      (h1, h2) = h
      (h3, fo) = h1
      (+fr, es) = h3
      (hp, hu) = h2
      day_go(i, o, rot, ud, v, k, ps, js, xs, n, z, p, parts, feeds, cells, order, levels, clock, warm, fault, g1, g2, fr, es, fo, hp, hu, frame_fixed(i, o, rot, ud, v, k, ps, js, xs, parts, fr))

# ---- All ticks ----

def Ages1(b: Bool, +t: Nat, +z: Nat, +s: X.Spots, +x: B.Live) -> Data:
  match b:
    case True{}:
      D.FaultDay(x)
    case False{}:
      T.Le(Nat.add(Nat.mul(Y.made_s(t, x), 40n), kept(s, x)), Nat.add(Nat.mul(t, z), Y.held(U.sil(), x)))

# A fault some day, or at most z a tick in t ticks.
def Ages(+t: Nat, +z: Nat, +s: X.Spots, +x: B.Live) -> Data:
  Sigma<&2, &2, Bool, b => Ages1(b, t, z, s, x)>

def ages_step(b: Bool, +t: Nat, +z: Nat, +s: X.Spots, +x: B.Live, +ev: Even(z, Y.held(U.sil(), x), kept(s, x), B.report(x), s, B.step(x)), h: Ages1(b, t, z, s, B.step(x))) -> Ages(1n+t, z, s, x):
  match b:
    case True{}:
      (True{}, D.day_later(x, h))
    case False{}:
      (False{}, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{7n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}},
        [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}},
         T.Claim{T.Plus{T.Plus{T.V{4n}, T.V{6n}}, T.V{7n}}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{8n}}},
         T.Claim{T.Plus{T.V{5n}, T.V{8n}}, T.Plus{T.V{2n}, T.V{6n}}}],
        [Nat.mul(Nat.add(B.silicon(x), Y.made_s(t, B.step(x))), 40n), z, Nat.mul(t, z), Y.held(U.sil(), x), Nat.mul(B.silicon(x), 40n), Nat.mul(Y.made_s(t, B.step(x)), 40n), Y.held(U.sil(), B.step(x)), kept(s, x), kept(s, B.step(x))],
        (Y.split_le(B.silicon(x), Y.made_s(t, B.step(x)), 40n), (ev, (h, Unit{}))), {==}))

def ages_next(+t: Nat, +z: Nat, +s: X.Spots, +x: B.Live, +ev: Even(z, Y.held(U.sil(), x), kept(s, x), B.report(x), s, B.step(x)), h: Ages(t, z, s, B.step(x))) -> Ages(1n+t, z, s, x):
  (b, k) = h
  ages_step(b, t, z, s, x, ev, k)

def ages_go(b: Bool, +t: Nat, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, h: Fate1(b, n, z, p, s, Y.held(U.sil(), x), kept(s, x), B.report(x), B.step(x)), next: Rest(1n+n, z, p, s, B.step(x)) -> Ages(t, z, s, B.step(x))) -> Ages(1n+t, z, s, x):
  match b:
    case True{}:
      (True{}, D.day_later(x, D.drip_ends(29n, 1n, s, B.step(x), {==}, h)))
    case False{}:
      (r, ev) = h
      ages_next(t, z, s, x, ev, next(r))

def ages_run(+t: Nat, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, h: Fate(n, z, p, s, Y.held(U.sil(), x), kept(s, x), B.report(x), B.step(x)), next: Rest(1n+n, z, p, s, B.step(x)) -> Ages(t, z, s, B.step(x))) -> Ages(1n+t, z, s, x):
  (b, k) = h
  ages_go(b, t, n, z, p, s, x, k, next)

def kept_held(s: X.Spots, x: B.Live) -> T.Le(kept(s, x), Y.held(U.sil(), x)):
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [Y.cwm(U.sil(), V.cell(cells, i)), Y.ex(U.sil(), cells, i), Y.tot(U.sil(), cells), Y.turns(0n, parts, order)], (Y.parted(U.sil(), cells, i), Unit{}), {==})

def ages(t: Nat, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, +g: Y.Good(M.Nominal{}, p, x), h: Rest(n, z, p, s, x)) -> Ages(t, z, s, x):
  match t:
    case 0n:
      (False{}, kept_held(s, x))
    case 1n++u:
      ages_run(u, n, z, p, s, x, one_day(n, z, p, s, x, g, h), r => ages(u, 1n+n, z, p, s, B.step(x), Y.step_good(M.Nominal{}, p, x, g), r))

def ages_plain(b: Bool, +t: Nat, +z: Nat, +s: X.Spots, +x: B.Live, h: Ages1(b, t, z, s, x)) -> H.Ages1(b, t, z, x):
  match b:
    case True{}:
      h
    case False{}:
      A.le_trans(Nat.mul(Y.made_s(t, x), 40n), Nat.add(Nat.mul(Y.made_s(t, x), 40n), kept(s, x)), Nat.add(Nat.mul(t, z), Y.held(U.sil(), x)), A.le_add_r(Nat.mul(Y.made_s(t, x), 40n), kept(s, x)), h)

def aged(+t: Nat, +z: Nat, +s: X.Spots, +x: B.Live, h: Ages(t, z, s, x)) -> H.Ages(t, z, x):
  (+b, k) = h
  (b, ages_plain(b, t, z, s, x, k))
