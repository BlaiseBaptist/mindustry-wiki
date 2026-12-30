# One tick, and all ticks: the print faults some day, or smelter i never works.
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
import ./Ports.bend as Po
import ./Rate.bend as Rate

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- The leak over the inlets' items ----

def Wet(+r: Nat, +o: Nat, +w: B.Work) -> Data:
  M.Both(Z.Leak(r, o, w), {V.done_of(w) == Nil{} : +List<Nat>})

def WetF(+r: Nat, +o: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{level, count, +w}:
      Wet(r, o, w)

def gave_done(+ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, d: {V.done_of(w) == Nil{} : +List<Nat>}) -> {V.done_of(v) == Nil{} : +List<Nat>}:
  Equal.trans(+List<Nat>, V.done_of(v), V.done_of(w), Nil{},
    E.rel_done(w, v, E.got_rel(B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w), False{}, 0n, w, v, eg, V.ripe_rel(ripe, False{}, 0n, parts, {==}, t, to, dir, B.supply(back), item, w, {==}))), d)

def gave_wet(+r: Nat, +o: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +v: B.Work, +eg: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == Some{v} : Maybe<&2, B.Work>}, h: Wet(r, o, w)) -> Wet(r, o, v):
  (h1, d) = h
  (+m, h2) = h1
  (h3, h4) = h2
  (hm, f) = h3
  (oo, hr) = h4
  (F.drop_leak(r, m, o, w, v, hm, f, hr, E.gave_once(o, ripe, parts, t, to, dir, back, item, w, v, eg, oo), E.gave_drop(o, ripe, parts, t, to, dir, back, item, w, v, eg)), gave_done(ripe, parts, t, to, dir, back, item, w, v, eg, d))

def fed_wet(got: Maybe<&2, B.Work>, +r: Nat, +o: Nat, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +level: Nat, +unit: Nat, +count: Nat, +e: {B.ripe_give(ripe, parts, t, to, dir, B.supply(back), item, w) == got : Maybe<&2, B.Work>}, h: Wet(r, o, w)) -> WetF(r, o, B.fed(got, level, unit, count, w)):
  match got:
    case Some{+v}:
      gave_wet(r, o, ripe, parts, t, to, dir, back, item, w, v, e, h)
    case None{}:
      h

def fill_go_wet(z: Nat, +r: Nat, +o: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, f: B.Fill, h: WetF(r, o, f)) -> WetF(r, o, B.fill.go(z, parts, t, to, dir, back, unit, item, f)):
  match z:
    case 0n:
      h
    case 1n+p:
      match f:
        case B.Fill{+level, +count, +w}:
          fill_go_wet(p, r, o, parts, t, to, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w), level, unit, count, w),
            fed_wet(B.ripe_give(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w), r, o, Nat.is_le(unit, level), parts, t, to, dir, back, item, w, level, unit, count, {==}, h))

def capped_wet(-unit: Nat, +r: Nat, +o: Nat, f: B.Fill, h: WetF(r, o, f)) -> WetF(r, o, B.capped(unit, f)):
  match f:
    case B.Fill{level, count, w}:
      h

def absorb_wet(+r: Nat, +o: Nat, f: B.Fill, acc: B.Pour, item: M.Item, h: WetF(r, o, f)) -> Wet(r, o, B.work_of(B.absorb(f, acc, item))):
  match f acc item:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      h

def pour_wet(fs: +List<B.Feed>, +r: Nat, +o: Nat, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, h: Wet(r, o, B.work_of(acc))) -> Wet(r, o, B.work_of(B.pour(fs, parts, t, levels, acc))):
  match fs:
    case Nil{}:
      h
    case Con{B.Feed{+to, +dir, +back, +item, +rate}, +rs}:
      pour_wet(rs, r, o, parts, t, Po.tail0(levels), B.absorb(B.fill(B.Feed{to, dir, back, item, rate}, parts, t, Po.head0(levels), B.work_of(acc)), acc, item),
        absorb_wet(r, o, B.fill(B.Feed{to, dir, back, item, rate}, parts, t, Po.head0(levels), B.work_of(acc)), acc, item,
          capped_wet(Rate.den(rate), r, o, B.fill.go(6n, parts, t, to, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), Po.head0(levels)), 0n, B.work_of(acc)}),
            fill_go_wet(6n, r, o, parts, t, to, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), Po.head0(levels)), 0n, B.work_of(acc)}, h))))

# ---- Between two ticks ----

def faulted(x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault

# Nothing has leaked for n ticks.
def Rest(+n: Nat, +z: Nat, +p: Nat, s: X.Spots, x: B.Live) -> Data:
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, levels, clock, warm, fault}}:
      M.Both(M.Both(M.Both(R.Frame(i, o, rot, ud, v, k, ps, js, xs, parts), {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}), M.Both(Yes(X.unfed(feeds, i)), Yes(X.unfed(feeds, o)))),
        M.Both(T.Le(p, Nat.add(z, Y.oven_on(List.get(&2, B.Part, parts, i)))), E.Hush(n, i, o, k, ps, js, xs, parts, B.Work{cells, Nil{}, order, 0n, False{}, False{}})))

# An item is on the outlet belt since r ticks.
def Drip(+r: Nat, s: X.Spots, x: B.Live) -> Data:
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, levels, clock, warm, fault}}:
      M.Both(M.Both({List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}), Z.Leak(r, o, B.Work{cells, Nil{}, order, 0n, False{}, False{}}))

def Gone1(b: Bool, +r: Nat, +s: X.Spots, +x: B.Live) -> Data:
  match b:
    case True{}:
      Yes(faulted(x))
    case False{}:
      Drip(r, s, x)

def Gone(+r: Nat, +s: X.Spots, +x: B.Live) -> Data:
  Sigma<&2, &2, Bool, b => Gone1(b, r, s, x)>

# What a tick sells and what the print holds after it, against before.
def Even(+z: Nat, +was: Nat, r: M.Report, +y: B.Live) -> Data:
  T.Le(Nat.add(Nat.mul(M.silicon_in(r), 40n), Y.held(U.sil(), y)), Nat.add(z, was))

def Fate1(b: Bool, +n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +was: Nat, +r: M.Report, +y: B.Live) -> Data:
  match b:
    case True{}:
      Gone(1n, s, y)
    case False{}:
      M.Both(Rest(1n+n, z, p, s, y), Even(z, was, r, y))

def Fate(+n: Nat, +z: Nat, +p: Nat, +s: X.Spots, +was: Nat, +r: M.Report, +y: B.Live) -> Data:
  Sigma<&2, &2, Bool, b => Fate1(b, n, z, p, s, was, r, y)>

# ---- The end of a tick ----

def broken(+fault: Bool, +f: Bool, e: Yes(f)) -> Yes(fault || f):
  V.or_r(fault, f, e)

def over_more(b: Bool, h: Yes(b || False{})) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      h

def drip_close(b: Bool, +r: Nat, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +levels: +List<Nat>, +coal: Nat, +sand: Nat, +now: Nat, +fault: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>},
  h: F.Loose(b, r, o, B.Work{cells, done, todo, sold, wrong, lost}), +ov: F.Over(B.Work{cells, done, todo, sold, wrong, lost})) -> Gone(1n+r, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, B.after(B.Plant{parts, feeds}, B.close(B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}, now, fault))):
  match b todo:
    case True{} todo:
      (True{}, broken(fault, lost || wrong, h))
    case False{} Nil{}:
      (False{}, ((eo, es), I.night_leak(r, o, cells, done, sold, wrong, lost, h)))
    case False{} Con{+a, +rest}:
      (True{}, broken(fault, lost || wrong, over_more(lost || wrong, ov)))

def drip_end(+r: Nat, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, pp: B.Pour, +now: Nat, +fault: Bool, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, h: F.Looses(r, o, B.work_of(pp)), +ov: F.Over(B.work_of(pp))) -> Gone(1n+r, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, B.after(B.Plant{parts, feeds}, B.close(pp, now, fault))):
  match pp:
    case B.Pour{+levels, +coal, +sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      (b, k0) = h
      drip_close(b, r, i, o, rot, ud, v, k, ps, js, xs, parts, feeds, levels, coal, sand, now, fault, cells, done, todo, sold, wrong, lost, eo, es, k0, ov)

def ran_work(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour) -> {B.work_of(B.ran(parts, t, p)) == B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, B.work_of(p)) : B.Work}:
  match p:
    case B.Pour{levels, coal, sand, w}:
      {==}

def drip_end2(+r: Nat, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +pp: B.Pour, +now: Nat, +fault: Bool, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, h: M.Both(F.Looses(r, o, B.work_of(pp)), F.Over(B.work_of(pp)))) -> Gone(1n+r, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, B.after(B.Plant{parts, feeds}, B.close(pp, now, fault))):
  (a, b) = h
  drip_end(r, i, o, rot, ud, v, k, ps, js, xs, parts, feeds, pp, now, fault, eo, es, a, b)

def drip_tick2(+r: Nat, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, h: M.Both(F.Looses(r, o, B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(B.later(clock), warm), B.work_of(B.pour(feeds, parts, B.tick_of(B.later(clock), warm), levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})))), F.Over(B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(B.later(clock), warm), B.work_of(B.pour(feeds, parts, B.tick_of(B.later(clock), warm), levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})))))) ->
    Gone(1n+r, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, B.step(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}})):
  +t = {B.tick_of(B.later(clock), warm) : B.Tick}
  +p1 = {B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}) : B.Pour}
  +w2 = {B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, B.work_of(p1)) : B.Work}
  +q = {(%Equal.sym(B.Work, B.work_of(B.ran(parts, t, p1)), w2, ran_work(parts, t, p1)) : M.Both(F.Looses(r, o, _), F.Over(_))
    h) : M.Both(F.Looses(r, o, B.work_of(B.ran(parts, t, p1))), F.Over(B.work_of(B.ran(parts, t, p1))))}
  drip_end2(r, i, o, rot, ud, v, k, ps, js, xs, parts, feeds, B.ran(parts, t, p1), B.later(clock), fault, eo, es, q)

def drip_tick1(+r: Nat, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool, +eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, +es: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}, h: Wet(r, o, B.work_of(B.pour(feeds, parts, B.tick_of(B.later(clock), warm), levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})))) -> Gone(1n+r, X.Spots{i, o, rot, ud, v, k, ps, js, xs}, B.step(B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}})):
  (h1, d) = h
  drip_tick2(r, i, o, rot, ud, v, k, ps, js, xs, parts, feeds, cells, order, levels, clock, warm, fault, eo, es, F.run_loose(Nat.mul(4n, List.length(&2, B.Part, parts)), r, o, rot, ud, v, parts, B.tick_of(B.later(clock), warm), eo, es, B.work_of(B.pour(feeds, parts, B.tick_of(B.later(clock), warm), levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), (False{}, h1)))

def drip_tick(+r: Nat, s: X.Spots, x: B.Live, h: Drip(r, s, x)) -> Gone(1n+r, s, B.step(x)):
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      (h1, h2) = h
      (+eo, es) = h1
      drip_tick1(r, i, o, rot, ud, v, k, ps, js, xs, parts, feeds, cells, order, levels, clock, warm, fault, eo, es, pour_wet(feeds, r, o, parts, B.tick_of(B.later(clock), warm), levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, (h2, {==})))

# ---- A leak ends in a fault ----

def FaultDay(+x: B.Live) -> Data:
  Sigma<&2, &2, Nat, j => Yes(faulted(Cy.run(~B.Live, ~B.step, j, x)))>

def day_later(+x: B.Live, h: FaultDay(B.step(x))) -> FaultDay(x):
  (+j, e) = h
  (1n+j, e)

def leak_short(+r: Nat, +o: Nat, +w: B.Work, +big: T.Le(30n, r), h: Z.Leak(r, o, w)) -> Empty:
  (+m, h2) = h
  (h3, h4) = h2
  (hm, f) = h3
  (oo, hr) = h4
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.V{1n}, T.K{28n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.K{1n}, T.V{1n}}}], [r, m, V.cnt(V.done_of(w), o)], (big, (hm, (hr, Unit{}))), {==}))

def drip_short(+r: Nat, s: X.Spots, x: B.Live, +big: T.Le(30n, r), h: Drip(r, s, x)) -> Empty:
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      (h1, h2) = h
      leak_short(r, o, B.Work{cells, Nil{}, order, 0n, False{}, False{}}, big, h2)

def drip_go(b: Bool, +g: Nat, +r: Nat, +s: X.Spots, +x: B.Live, h: Gone1(b, r, s, x), next: Gone(1n+r, s, B.step(x)) -> FaultDay(B.step(x))) -> FaultDay(x):
  match b:
    case True{}:
      (0n, h)
    case False{}:
      day_later(x, next(drip_tick(r, s, x, h)))

def drip_last(b: Bool, +r: Nat, +s: X.Spots, +x: B.Live, +big: T.Le(30n, r), h: Gone1(b, r, s, x)) -> FaultDay(x):
  match b:
    case True{}:
      (0n, h)
    case False{}:
      Empty.absurd(FaultDay(x), drip_short(r, s, x, big, h))

def drip_ends(g: Nat, +r: Nat, +s: X.Spots, +x: B.Live, +big: T.Le(30n, Nat.add(g, r)), h: Gone(r, s, x)) -> FaultDay(x):
  match g:
    case 0n:
      (b, y) = h
      drip_last(b, r, s, x, big, y)
    case 1n++f:
      (b, y) = h
      drip_go(b, f, r, s, x, y, z => drip_ends(f, 1n+r, s, B.step(x), (%Equal.sym(Nat, Nat.add(f, 1n+r), 1n+Nat.add(f, r), A.add_succ(f, r)) : T.Le(30n, _)
        big), z))
