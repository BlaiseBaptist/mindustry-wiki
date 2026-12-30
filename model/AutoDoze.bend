import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoDrop.bend as De
import ./AutoEnd.bend as Ed
import ./AutoFire.bend as Fi
import ./AutoLine.bend as Li
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSell.bend as Sl
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./Timing.bend as T

# The update of an empty belt: it dozes, and after sixty it sleeps.

def fuel_two(b: Bool, +n: Nat, +top: Nat, w: B.Work, h: Pu.Fuel(Nat.add(Nat.mul(2n, M.ones(b)), n), top, w)) -> Pu.Fuel(2n+n, top, w):
  match b w:
    case True{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      h
    case False{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      (a, c) = h
      (A.le_trans(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, S.naps(cells))), n, 2n+n, a, A.le_add_l(2n, n)), c)

# What it leaves: the spot y at i.
def Dozed(+e: S.Hall, +i: Nat, +y: Sp.Spot, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +out: B.Work) -> Data:
  M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, i, y), out), M.Both(Pu.Fuel(2n+n, 1n+top, out), {Sl.sold_of(out) == had : Nat}))

# The empty belt, what is on it and its position as names.
def empty_runs(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +load: M.Load, +low: U32, +nap: Nat, +ep: {p == Sp.belt_part(quick, p) : B.Part}, +el: {Dr.lowest(load) == low : U32}, +row: Dr.Row(Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), item, Dr.D0{}, load)) -> Sp.Runs(r, item, quick, p, B.Belt{load, low, nap}, Dr.D0{}):
  (ep, ({==}, (row, ({==}, (A.le_of_eq(T.val(Dr.lowest(load)), T.val(low), Equal.cong(U32, Nat, z => T.val(z), Dr.lowest(load), low, el)), Inr{{==}})))))

def empty_head(+r: Sp.Rule, +item: M.Item, +quick: Bool, +g: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +load: M.Load, +low: U32, +nap: Nat, +el: {Dr.lowest(load) == low : U32}, +row: Dr.Row(Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), item, Dr.D0{}, load), h: Sp.Fit(r, p, Sp.Head{True{}, item, quick, Dr.D0{}, g}, c, c0)) -> Sp.Fit(r, p, Sp.Head{False{}, item, quick, Dr.D0{}, g}, B.Belt{load, low, nap}, c0):
  (nm, h1) = h
  (ru, ca) = h1
  (nm, (empty_runs(r, item, quick, p, load, low, nap, De.part_is(r, item, quick, p, c, Dr.D0{}, ru), el, row), ca))

def empty_drain(+r: Sp.Rule, +quick: Bool, +side: Bool, +s: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +load: M.Load, +low: U32, +nap: Nat, +el: {Dr.lowest(load) == low : U32}, +row: Dr.Row(Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), M.Silicon{}, Dr.D0{}, load), h: Sp.Fit(r, p, Sp.Drain{True{}, quick, side, Dr.D0{}, s}, c, c0)) -> Sp.Fit(r, p, Sp.Drain{False{}, quick, side, Dr.D0{}, s}, B.Belt{load, low, nap}, c0):
  (nm, h1) = h
  (ru, h2) = h1
  (ti, re) = h2
  (nm, (empty_runs(r, M.Silicon{}, quick, p, load, low, nap, De.part_is(r, M.Silicon{}, quick, p, c, Dr.D0{}, ru), el, row), (Sl.sooner(0n, 0n, Sp.room(quick, side), s, Sl.room_some(quick, side, s), ti, {==}), re)))

def empty_idle(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +nap: Nat, h: Sp.Fit(r, p, Sp.Idle{True{}}, c, c0)) -> Sp.Fit(r, p, Sp.Idle{False{}}, B.Belt{M.Empty{}, M.one(), nap}, c0):
  (nm, h1) = h
  (tr, e) = h1
  (nm, (tr, {==}))

# x: its spot, awake during the update.
law doze_end:
  for +e: S.Hall
  for +i: Nat
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +n: Nat
  for +top: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +d: B.Cell
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}
  for +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {Pl.kind(x) == Pl.kind(y) : Sp.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +fx: {Sp.fresh_of(x) == True{} : Bool}
  for +fy: {Sp.fresh_of(y) == False{} : Bool}
  for +fit: Sp.Fit(S.h_r(e), p, y, d, c0)
  for +q: Sp.Queue(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +fu: Pu.Fuel(n, top, w)
  Dozed(e, i, y, xs, n, top, Sl.sold_of(w), B.settle(i, B.Moved{d, w}))

def woken(+i: Nat, +x: Sp.Spot, +c: B.Cell, +todo: +List<Nat>, +done: +List<Nat>, +fx: {Sp.fresh_of(x) == True{} : Bool}, h: Sp.Queue(i, x, c, todo, done)) -> {B.cell_asleep(c) == False{} : Bool}:
  (a, r) = h
  (b, d) = r
  %fx : {Bool.and(_, B.cell_asleep(c)) == False{} : Bool}
  d

def doze_end(e, i, xs, w, n, top, p, c, c0, x, y, d, get, gp, gc, go, pl, same, lx, ly, fx, fy, fit, q, st, fu):
  (Ed.stand_end(e, xs, w, i, p, c, c0, x, y, d, get, gp, go, pl, same, lx, ly, fy, fit, q, st),
    (fuel_two(B.cell_asleep(d), n, 1n+top, B.settle(i, B.Moved{d, w}), Ed.fuel_end(n, top, w, i, c, d, gc, woken(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), fx, q), fu)),
      Sl.sold_settle(B.cell_asleep(d), d, i, w)))

# ---- From the game's update ----

def track_goes(p: B.Part, +h: M.Yes(Sp.is_track(p))) -> M.Yes(Mo.plain(Some{p})):
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      {==}
    case B.Oven{+y0, +y1, +y2, +y3}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Oven{y0, y1, y2, y3}})), M.clash(h))
    case B.Hub{+y0}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Hub{y0}})), M.clash(h))
    case B.Cross{+y0}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Cross{y0}})), M.clash(h))
    case B.Gate{+y0, +y1, +y2}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Gate{y0, y1, y2}})), M.clash(h))
    case B.Span{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Span{y0, y1, y2, y3, y4}})), M.clash(h))
    case B.Lifter{+y0, +y1, +y2}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Lifter{y0, y1, y2}})), M.clash(h))
    case B.Stack{+y0, +y1, +y2}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Stack{y0, y1, y2}})), M.clash(h))
    case B.Sink{}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Sink{}})), M.clash(h))
    case B.Fixed{}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Fixed{}})), M.clash(h))

def idle_plain(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, h: Sp.Fit(r, p, Sp.Idle{True{}}, c, c0)) -> M.Yes(Mo.plain(Some{p})):
  (nm, h1) = h
  (tr, e) = h1
  track_goes(p, tr)

def head_dozes_go(+e: S.Hall, +i: Nat, +item: M.Item, +quick: Bool, +g: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Head{True{}, item, quick, Dr.D0{}, g}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, Sp.Head{True{}, item, quick, Dr.D0{}, g}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Dozed(e, i, Sp.Head{False{}, item, quick, Dr.D0{}, g}, xs, n, top, Sl.sold_of(w), B.settle(i, B.Moved{B.Belt{M.Empty{}, M.one(), nap}, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  doze_end(e, i, xs, w, n, top, p, c, c0, Sp.Head{True{}, item, quick, Dr.D0{}, g}, Sp.Head{False{}, item, quick, Dr.D0{}, g}, B.Belt{M.Empty{}, M.one(), nap}, get, g1, g2, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), item, quick, p, c, Dr.D0{}, Bo.head_runs(S.h_r(e), p, c, c0, True{}, item, quick, Dr.D0{}, g, fit))), {==}, {==}, {==}, {==}, {==}, empty_head(S.h_r(e), item, quick, g, p, c, c0, M.Empty{}, M.one(), nap, {==}, Unit{}, fit), q, st, fu)

# nap: how long it dozed before.
def head_dozes(+e: S.Hall, +t: B.Tick, +i: Nat, +speed: U32, +lim: U32, +ln: B.Lane, +item: M.Item, +quick: Bool, +g: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Head{True{}, item, quick, Dr.D0{}, g}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)) ->
    Dozed(e, i, Sp.Head{False{}, item, quick, Dr.D0{}, g}, xs, n, top, Sl.sold_of(w), B.settle(i, B.roll(M.Empty{}, nap, speed, lim, S.h_parts(e), t, ln, w))):
  head_dozes_go(e, i, item, quick, g, xs, w, n, top, M.doze(Nat.is_lt(nap, 60n), nap), get, st, fu, Fi.found(e, Some{i}, xs, w, i, Sp.Head{True{}, item, quick, Dr.D0{}, g}, get, st))

def drain_dozes_go(+e: S.Hall, +i: Nat, +quick: Bool, +side: Bool, +s: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, Dr.D0{}, s}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, Sp.Drain{True{}, quick, side, Dr.D0{}, s}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Dozed(e, i, Sp.Drain{False{}, quick, side, Dr.D0{}, s}, xs, n, top, Sl.sold_of(w), B.settle(i, B.Moved{B.Belt{M.Empty{}, M.one(), nap}, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  doze_end(e, i, xs, w, n, top, p, c, c0, Sp.Drain{True{}, quick, side, Dr.D0{}, s}, Sp.Drain{False{}, quick, side, Dr.D0{}, s}, B.Belt{M.Empty{}, M.one(), nap}, get, g1, g2, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), M.Silicon{}, quick, p, c, Dr.D0{}, De.drain_runs(S.h_r(e), p, c, c0, True{}, quick, side, Dr.D0{}, s, fit))), {==}, {==}, {==}, {==}, {==}, empty_drain(S.h_r(e), quick, side, s, p, c, c0, M.Empty{}, M.one(), nap, {==}, Unit{}, fit), q, st, fu)

# nap: how long it dozed before.
def drain_dozes(+e: S.Hall, +t: B.Tick, +i: Nat, +speed: U32, +lim: U32, +ln: B.Lane, +quick: Bool, +side: Bool, +s: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, Dr.D0{}, s}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)) ->
    Dozed(e, i, Sp.Drain{False{}, quick, side, Dr.D0{}, s}, xs, n, top, Sl.sold_of(w), B.settle(i, B.roll(M.Empty{}, nap, speed, lim, S.h_parts(e), t, ln, w))):
  drain_dozes_go(e, i, quick, side, s, xs, w, n, top, M.doze(Nat.is_lt(nap, 60n), nap), get, st, fu, Fi.found(e, Some{i}, xs, w, i, Sp.Drain{True{}, quick, side, Dr.D0{}, s}, get, st))

def idle_dozes_go(+e: S.Hall, +i: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, Sp.Idle{True{}}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Dozed(e, i, Sp.Idle{False{}}, xs, n, top, Sl.sold_of(w), B.settle(i, B.Moved{B.Belt{M.Empty{}, M.one(), nap}, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  doze_end(e, i, xs, w, n, top, p, c, c0, Sp.Idle{True{}}, Sp.Idle{False{}}, B.Belt{M.Empty{}, M.one(), nap}, get, g1, g2, g3, idle_plain(S.h_r(e), p, c, c0, fit), {==}, {==}, {==}, {==}, {==}, empty_idle(S.h_r(e), p, c, c0, nap, fit), q, st, fu)

# nap: how long it dozed before.
def idle_dozes(+e: S.Hall, +t: B.Tick, +i: Nat, +speed: U32, +lim: U32, +ln: B.Lane, +xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Idle{True{}}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)) ->
    Dozed(e, i, Sp.Idle{False{}}, xs, n, top, Sl.sold_of(w), B.settle(i, B.roll(M.Empty{}, nap, speed, lim, S.h_parts(e), t, ln, w))):
  idle_dozes_go(e, i, xs, w, n, top, M.doze(Nat.is_lt(nap, 60n), nap), get, st, fu, Fi.found(e, Some{i}, xs, w, i, Sp.Idle{True{}}, get, st))
