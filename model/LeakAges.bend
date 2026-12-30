# A quiet tick, and all of time: a fault some day, or nothing from smelter i.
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
import ./LeakPair.bend as P
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./Cycle.bend as Cy
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakPick.bend as K
import ./LeakTurn.bend as N
import ./LeakStill.bend as R
import ./LeakTurns.bend as Z
import ./LeakOut.bend as F
import ./LeakPour.bend as E
import ./LeakNight.bend as I
import ./LeakSetup.bend as X
import ./LeakDay.bend as D
import ./Ports.bend as Po
import ./Rate.bend as Rate

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- The end of a quiet tick ----

def sold_less(f: Bool, +sold: Nat) -> T.Le(M.deliver(f, sold), sold):
  match f:
    case True{}:
      A.zero_le(sold)
    case False{}:
      A.le_refl(sold)

def one_times(+a: Nat, +c: Nat, +e: {c == 1n : Nat}) -> T.Le(a, Nat.mul(a, c)):
  %Equal.sym(Nat, c, 1n, e) : T.Le(a, Nat.mul(a, _))
  A.le_of_eq(a, Nat.mul(a, 1n), Equal.sym(Nat, Nat.mul(a, 1n), a, A.mul_one(a)))

def even_go(+z: Nat, +p: Nat, +b: Nat, +was: Nat, +ov: Nat, +c: Nat, +got: Nat, +sold: Nat, +left: Nat, +t0: Nat, +t1: Nat, +le: T.Le(got, sold), +et: {t1 == t0 : Nat}, +one: {c == 1n : Nat},
  +pd: T.Le(Nat.add(Nat.add(Nat.mul(sold, 40n), Nat.add(left, t0)), Nat.mul(ov, c)), b), +hb: T.Le(b, Nat.add(p, was)), +hp: T.Le(p, Nat.add(z, ov))) -> T.Le(Nat.add(Nat.mul(got, 40n), Nat.add(left, t1)), Nat.add(z, was)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}},
    [T.Claim{T.V{0n}, T.V{5n}},
     T.Claim{T.V{2n}, T.V{6n}},
     T.Claim{T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.V{6n}}}, T.V{7n}}, T.V{8n}},
     T.Claim{T.V{8n}, T.Plus{T.V{9n}, T.V{4n}}},
     T.Claim{T.V{9n}, T.Plus{T.V{3n}, T.V{10n}}},
     T.Claim{T.V{10n}, T.V{7n}}],
    [Nat.mul(got, 40n), left, t1, z, was, Nat.mul(sold, 40n), t0, Nat.mul(ov, c), b, p, ov],
    (A.mul_le_mul_r(got, sold, 40n, le), (A.le_of_eq(t1, t0, et), (pd, (hb, (hp, (one_times(ov, c, one), Unit{})))))), {==})

def calm_close(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +b: Nat, +was: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +levels: +List<Nat>, +coal: Nat, +sand: Nat, +now: Nat, +fault: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +fr: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +fi: Yes(X.unfed(feeds, i)), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hb: T.Le(b, Nat.add(p, was)),
  h: M.Both(E.Hush(1n+n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}), M.Both(U.Paid(b, i, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}), {V.cnt(done, i) == 1n : Nat}))) -> D.Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, was, B.report_of(B.close(B.Pour{levels, coal, sand, B.Work{cells, done, Nil{}, sold, wrong, lost}}, now, fault)), B.after(B.Plant{parts, feeds}, B.close(B.Pour{levels, coal, sand, B.Work{cells, done, Nil{}, sold, wrong, lost}}, now, fault))):
  (h1, h2) = h
  (pd, one) = h2
  (False{}, ((((fr, es), (fi, fo)), (hp, h1)),
    even_go(z, p, b, was, Y.oven_on(List.get(&2, B.Part, parts, i)), V.cnt(done, i), M.deliver(fault || (lost || wrong), sold), sold, Y.tot(U.sil(), cells), Y.turns(0n, parts, done), Y.turns(0n, parts, List.reverse.go(&2, Nat, done, Nil{})), sold_less(fault || (lost || wrong), sold),
      Equal.trans(Nat, Y.turns(0n, parts, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(Y.turns(0n, parts, done), 0n), Y.turns(0n, parts, done), Y.reversed(0n, parts, done, Nil{}), A.add_zero(Y.turns(0n, parts, done))), one, pd, hb, hp)))

def round_close(y: Bool, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +b: Nat, +was: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +levels: +List<Nat>, +coal: Nat, +sand: Nat, +now: Nat, +fault: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +fr: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +fi: Yes(X.unfed(feeds, i)), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hb: T.Le(b, Nat.add(p, was)),
  h: F.Round(y, n, b, i, o, k, ps, js, xs, parts, B.Work{cells, done, todo, sold, wrong, lost}), +ov: F.Over(B.Work{cells, done, todo, sold, wrong, lost})) -> D.Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, was, B.report_of(B.close(B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}, now, fault)), B.after(B.Plant{parts, feeds}, B.close(B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}, now, fault))):
  match y todo:
    case True{} todo:
      (True{}, D.drip_end(0n, i, o, rot, ud, v, k, ps, js, xs, parts, feeds, B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}, now, fault, eo, es, h, ov))
    case False{} Nil{}:
      calm_close(i, o, rot, ud, v, k, ps, js, xs, n, z, p, b, was, parts, feeds, levels, coal, sand, now, fault, cells, done, sold, wrong, lost, fr, es, fi, fo, hp, hb, I.night(n, i, o, k, ps, js, xs, parts, b, cells, done, sold, wrong, lost, h))
    case False{} Con{+a, +rest}:
      (True{}, (True{}, D.broken(fault, lost || wrong, D.over_more(lost || wrong, ov))))

def round_end(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +b: Nat, +was: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, pp: B.Pour, +now: Nat, +fault: Bool, +fr: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +fi: Yes(X.unfed(feeds, i)), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hb: T.Le(b, Nat.add(p, was)),
  h: F.Rounds(n, b, i, o, k, ps, js, xs, parts, B.work_of(pp)), +ov: F.Over(B.work_of(pp))) -> D.Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, was, B.report_of(B.close(pp, now, fault)), B.after(B.Plant{parts, feeds}, B.close(pp, now, fault))):
  match pp:
    case B.Pour{+levels, +coal, +sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      (y, k0) = h
      round_close(y, i, o, rot, ud, v, k, ps, js, xs, n, z, p, b, was, parts, feeds, levels, coal, sand, now, fault, cells, done, todo, sold, wrong, lost, fr, eo, es, fi, fo, hp, hb, k0, ov)

def round_end2(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +b: Nat, +was: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +pp: B.Pour, +now: Nat, +fault: Bool, +fr: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +fi: Yes(X.unfed(feeds, i)), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hb: T.Le(b, Nat.add(p, was)),
  h: M.Both(F.Rounds(n, b, i, o, k, ps, js, xs, parts, B.work_of(pp)), F.Over(B.work_of(pp)))) -> D.Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, was, B.report_of(B.close(pp, now, fault)), B.after(B.Plant{parts, feeds}, B.close(pp, now, fault))):
  (a, c) = h
  round_end(i, o, rot, ud, v, k, ps, js, xs, n, z, p, b, was, parts, feeds, pp, now, fault, fr, eo, es, fi, fo, hp, hb, a, c)

# ---- The bill at the start of the round ----

def no_raw(+b: Nat, +c: Nat) -> {Y.inputs(U.sil(), b, c) == 0n : Nat}:
  %Equal.sym(Nat, Nat.mul(b, 0n), 0n, A.mul_zero(b)) : {Nat.add(_, Nat.mul(c, 0n)) == 0n : Nat}
  A.mul_zero(c)

def pour_bud(+parts: +List<B.Part>, pp: B.Pour, +x: Nat, +ok: Y.PourOk(U.sil(), parts, pp, x)) -> T.Le(Y.bud(U.sil(), parts, None{}, B.work_of(pp)), x):
  match pp:
    case B.Pour{levels, +coal, +sand, +w}:
      T.lin(T.Claim{T.V{0n}, T.V{2n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.K{0n}}],
        [Y.bud(U.sil(), parts, None{}, w), Y.inputs(U.sil(), coal, sand), x], (ok, (A.le_of_eq(Y.inputs(U.sil(), coal, sand), 0n, no_raw(coal, sand)), Unit{})), {==})

def cnt_none(+w: B.Work, +i: Nat, +d: {V.done_of(w) == Nil{} : +List<Nat>}) -> {V.cnt(V.done_of(w), i) == 0n : Nat}:
  %Equal.sym(+List<Nat>, V.done_of(w), Nil{}, d) : {V.cnt(_, i) == 0n : Nat}
  {==}

def paid_begin(+b: Nat, +i: Nat, +parts: +List<B.Part>, +w: B.Work, +h: T.Le(Y.bud(U.sil(), parts, None{}, w), b), +d: {V.done_of(w) == Nil{} : +List<Nat>}) -> U.Paid(b, i, parts, w):
  %Equal.sym(Nat, V.cnt(V.done_of(w), i), 0n, cnt_none(w, i, d)) : T.Le(Nat.add(Y.bud(U.sil(), parts, None{}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), _)), b)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.K{0n}}], [Y.bud(U.sil(), parts, None{}, w), Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), 0n), b], (h, (A.le_of_eq(Nat.mul(Y.oven_on(List.get(&2, B.Part, parts, i)), 0n), 0n, A.mul_zero(Y.oven_on(List.get(&2, B.Part, parts, i)))), Unit{})), {==})

def wake2(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +b: Nat, +w: B.Work, h: E.Eve(n, i, o, k, ps, js, xs, parts, w), +pay: T.Le(Y.bud(U.sil(), parts, None{}, w), b), +snd: T.Le(Y.bud(U.bad(), parts, None{}, w), 0n)) -> R.Quiet(n, b, i, o, k, ps, js, xs, parts, w):
  (h1, d) = h
  (h2, ar) = h1
  (h2, (ar, (paid_begin(b, i, parts, w, pay, d), snd)))

# ---- A quiet tick ----

def was_enough(+p: Nat, +t: Nat, +u: Nat, +v: Nat, +tt: Nat, +h: T.Le(Nat.add(tt, u), p)) -> T.Le(Nat.add(t, u), Nat.add(p, Nat.add(t, v))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}], [t, u, p, v, tt], (h, Unit{}), {==})

def day(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool, +gd: Y.Geared(M.Nominal{}, parts), +cl: Y.Clean(feeds), +bad: T.Le(Y.cells_held(U.bad(), parts, 0n, B.State{cells, order, levels, clock, warm, fault}), 0n),
  +most: T.Le(Y.cells_held(Y.Side{M.Nominal{}, Y.OfTurn{}}, parts, 1n, B.State{cells, order, levels, clock, warm, fault}), p),
  +fr: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, +hi: U.Hidden(i, parts), +ho: U.Hidden(o, parts), +fi: Yes(X.unfed(feeds, i)), +fo: Yes(X.unfed(feeds, o)), +hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), +hu: E.Hush(n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}})) ->
    D.Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, Y.held(U.sil(), B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), B.report(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), B.step(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}})):
  +t = {B.tick_of(B.later(clock), warm) : B.Tick}
  +p1 = {B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}) : B.Pour}
  +w2 = {B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, B.work_of(p1)) : B.Work}
  +ev = {E.pour_eve(feeds, n, i, o, k, ps, js, xs, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, hi, ho, fi, fo, (hu, {==})) : E.Eve(n, i, o, k, ps, js, xs, parts, B.work_of(p1))}
  +pay = {pour_bud(parts, p1, Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)), Y.feeds_ok(feeds, U.sil(), parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)), cl, Y.begin_ok(U.sil(), parts, cells, order))) : T.Le(Y.bud(U.sil(), parts, None{}, B.work_of(p1)), Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)))}
  +snd = {Y.poured_bad(M.Nominal{}, parts, p1, Nat.add(Y.tot(U.bad(), cells), Y.turns(0n, parts, order)), bad, Y.feeds_ok(feeds, U.bad(), parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, Nat.add(Y.tot(U.bad(), cells), Y.turns(0n, parts, order)), cl, Y.begin_ok(U.bad(), parts, cells, order))) : T.Le(Y.bud(U.bad(), parts, None{}, B.work_of(p1)), 0n)}
  round_end2(i, o, rot, ud, v, k, ps, js, xs, n, z, p, Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)), Y.held(U.sil(), B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), parts, feeds, B.ran(parts, t, p1), B.later(clock), fault, fr, eo, es, fi, fo, hp,
    was_enough(p, Y.tot(U.sil(), cells), Y.turns(1n, parts, order), Y.turns(0n, parts, order), Y.tot(Y.Side{M.Nominal{}, Y.OfTurn{}}, cells), most),
    (%Equal.sym(B.Work, B.work_of(B.ran(parts, t, p1)), w2, D.ran_work(parts, t, p1)) : M.Both(F.Rounds(n, Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)), i, o, k, ps, js, xs, parts, _), F.Over(_))
      F.run_calm(Nat.mul(4n, List.length(&2, B.Part, parts)), n, Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)), i, o, k, ps, js, xs, rot, ud, v, parts, t, fr, eo, es, B.work_of(p1), wake2(n, i, o, k, ps, js, xs, parts, Nat.add(Y.tot(U.sil(), cells), Y.turns(1n, parts, order)), B.work_of(p1), ev, pay, snd))))

def frame_eo(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, h: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts)) -> {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}:
  (h1, h2) = h
  (h3, h4) = h1
  (a, b) = h4
  b

def frame_hidden(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, h: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts)) -> M.Both(U.Hidden(i, parts), U.Hidden(o, parts)):
  (h1, h2) = h
  (h3, h4) = h1
  h3

def day_go(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool, g1: M.Both(Y.Geared(M.Nominal{}, parts), Y.Clean(feeds)), g2: M.Both(T.Le(Y.cells_held(U.bad(), parts, 0n, B.State{cells, order, levels, clock, warm, fault}), 0n), T.Le(Y.cells_held(Y.Side{M.Nominal{}, Y.OfTurn{}}, parts, 1n, B.State{cells, order, levels, clock, warm, fault}), p)),
  +fr: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, u: M.Both(Yes(X.unfed(feeds, i)), Yes(X.unfed(feeds, o))), hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), hu: E.Hush(n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), hh: M.Both(U.Hidden(i, parts), U.Hidden(o, parts))) ->
    D.Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, Y.held(U.sil(), B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), B.report(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), B.step(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}})):
  (gd, cl) = g1
  (bad, most) = g2
  (fi, fo) = u
  (hi, ho) = hh
  day(i, o, rot, ud, v, k, ps, js, xs, n, z, p, parts, feeds, cells, order, levels, clock, warm, fault, gd, cl, bad, most, fr, frame_eo(i, o, rot, ud, v, k, ps, js, xs, parts, fr), es, hi, ho, fi, fo, hp, hu)

def day_go2(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +n: Nat, +z: Nat, +p: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool, g1: M.Both(Y.Geared(M.Nominal{}, parts), Y.Clean(feeds)), g2: M.Both(T.Le(Y.cells_held(U.bad(), parts, 0n, B.State{cells, order, levels, clock, warm, fault}), 0n), T.Le(Y.cells_held(Y.Side{M.Nominal{}, Y.OfTurn{}}, parts, 1n, B.State{cells, order, levels, clock, warm, fault}), p)),
  +fr: R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, u: M.Both(Yes(X.unfed(feeds, i)), Yes(X.unfed(feeds, o))), hp: T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), hu: E.Hush(n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}})) ->
    D.Fate(n, z, p, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, Y.held(U.sil(), B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), B.report(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}), B.step(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}})):
  day_go(i, o, rot, ud, v, k, ps, js, xs, n, z, p, parts, feeds, cells, order, levels, clock, warm, fault, g1, g2, fr, es, u, hp, hu, frame_hidden(i, o, rot, ud, v, k, ps, js, xs, parts, fr))

def one_day(+n: Nat, +z: Nat, +p: Nat, s: X.Spots, x: B.Live, g: Y.Good(M.Nominal{}, p, x), h: D.Rest(n, z, p, s, x)) -> D.Fate(n, z, p, s, Y.held(U.sil(), x), B.report(x), B.step(x)):
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      (g1, g2) = g
      (h1, h2) = h
      (h3, u) = h1
      (fr, es) = h3
      (hp, hu) = h2
      day_go2(i, o, rot, ud, v, k, ps, js, xs, n, z, p, parts, feeds, cells, order, levels, clock, warm, fault, g1, g2, fr, es, u, hp, hu)

# ---- All ticks ----

def Ages1(b: Bool, +t: Nat, +z: Nat, +x: B.Live) -> Data:
  match b:
    case True{}:
      D.FaultDay(x)
    case False{}:
      T.Le(Nat.mul(Y.made_s(t, x), 40n), Nat.add(Nat.mul(t, z), Y.held(U.sil(), x)))

# A fault some day, or at most z a tick in t ticks.
def Ages(+t: Nat, +z: Nat, +x: B.Live) -> Data:
  Sigma<&2, &2, Bool, b => Ages1(b, t, z, x)>

def ages_step(b: Bool, +t: Nat, +z: Nat, +x: B.Live, +ev: D.Even(z, Y.held(U.sil(), x), B.report(x), B.step(x)), h: Ages1(b, t, z, B.step(x))) -> Ages(1n+t, z, x):
  match b:
    case True{}:
      (True{}, D.day_later(x, h))
    case False{}:
      (False{}, T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}},
        [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}},
         T.Claim{T.Plus{T.V{4n}, T.V{6n}}, T.Plus{T.V{1n}, T.V{3n}}},
         T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{6n}}}],
        [Nat.mul(Nat.add(B.silicon(x), Y.made_s(t, B.step(x))), 40n), z, Nat.mul(t, z), Y.held(U.sil(), x), Nat.mul(B.silicon(x), 40n), Nat.mul(Y.made_s(t, B.step(x)), 40n), Y.held(U.sil(), B.step(x))],
        (Y.split_le(B.silicon(x), Y.made_s(t, B.step(x)), 40n), (ev, (h, Unit{}))), {==}))

def ages_next(+t: Nat, +z: Nat, +x: B.Live, +ev: D.Even(z, Y.held(U.sil(), x), B.report(x), B.step(x)), h: Ages(t, z, B.step(x))) -> Ages(1n+t, z, x):
  (b, k) = h
  ages_step(b, t, z, x, ev, k)

def ages_go(b: Bool, +t: Nat, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, h: D.Fate1(b, n, z, p, s, Y.held(U.sil(), x), B.report(x), B.step(x)), next: D.Rest(1n+n, z, p, s, B.step(x)) -> Ages(t, z, B.step(x))) -> Ages(1n+t, z, x):
  match b:
    case True{}:
      (True{}, D.day_later(x, D.drip_ends(29n, 1n, s, B.step(x), {==}, h)))
    case False{}:
      (r, ev) = h
      ages_next(t, z, x, ev, next(r))

def ages_run(+t: Nat, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, h: D.Fate(n, z, p, s, Y.held(U.sil(), x), B.report(x), B.step(x)), next: D.Rest(1n+n, z, p, s, B.step(x)) -> Ages(t, z, B.step(x))) -> Ages(1n+t, z, x):
  (b, k) = h
  ages_go(b, t, n, z, p, s, x, k, next)

def ages(t: Nat, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, +g: Y.Good(M.Nominal{}, p, x), h: D.Rest(n, z, p, s, x)) -> Ages(t, z, x):
  match t:
    case 0n:
      (False{}, A.zero_le(Nat.add(0n, Y.held(U.sil(), x))))
    case 1n++u:
      ages_run(u, n, z, p, s, x, one_day(n, z, p, s, x, g, h), r => ages(u, 1n+n, z, p, s, B.step(x), Y.step_good(M.Nominal{}, p, x, g), r))
