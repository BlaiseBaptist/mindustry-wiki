import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoInv.bend as In
import ./GenBlocks.bend as G
import ./GenAutoRead.bend as Rd
import ./GenAutoBoard.bend as Bo
import ./GenAutoDrop.bend as De
import ./GenAutoEnd.bend as Ed
import ./GenAutoFire.bend as Fi
import ./GenAutoPut.bend as Pu
import ./GenAutoSell.bend as Sl
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T

# The update of an empty belt: it dozes, and after sixty it sleeps.

def fuel_two(b: Bool, +n: Nat, +top: Nat, w: G.Work, h: Pu.Fuel(Nat.add(Nat.mul(2n, M.ones(b)), n), top, w)) -> Pu.Fuel(2n+n, top, w):
  match b w:
    case True{} G.Work{+cells, +done, +todo, sold, wrong, lost}:
      h
    case False{} G.Work{+cells, +done, +todo, sold, wrong, lost}:
      (a, c) = h
      (A.le_trans(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, In.naps(cells))), n, 2n+n, a, A.le_add_l(2n, n)), c)

# What it leaves: the spot y at i.
def Dozed(+e: S.Hall, +i: Nat, +y: C.Spot, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +had: Nat, +out: G.Work) -> Data:
  M.Both(Pu.Stand(e, None{}, List.set(&2, C.Spot, xs, i, y), out), M.Both(Pu.Fuel(2n+n, 1n+top, out), {Sl.sold_of(out) == had : Nat}))

# The empty belt, what is on it and its position as names.
def empty_runs(+r: Sp.Rule, +item: Nat, +quick: Bool, +p: G.Part, +load: G.Load, +low: U32, +nap: Nat, +ep: {p == Sp.belt_part(quick, p) : G.Part}, +el: {Sp.lowest(load) == low : U32}, +row: Sp.Row(Sp.r_o(r), Sp.r_v(r, quick), C.apart(quick), item, Dr.D0{}, load)) -> Sp.Runs(r, item, quick, p, G.Belt{load, low, nap}, Dr.D0{}):
  (ep, ({==}, (row, ({==}, (A.le_of_eq(T.val(Sp.lowest(load)), T.val(low), Equal.cong(U32, Nat, z => T.val(z), Sp.lowest(load), low, el)), Inr{{==}})))))

def empty_head(+r: Sp.Rule, +item: Nat, +quick: Bool, +g: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +load: G.Load, +low: U32, +nap: Nat, +el: {Sp.lowest(load) == low : U32}, +row: Sp.Row(Sp.r_o(r), Sp.r_v(r, quick), C.apart(quick), item, Dr.D0{}, load), h: Sp.Fit(r, p, C.Head{True{}, item, quick, Dr.D0{}, g}, c, c0)) -> Sp.Fit(r, p, C.Head{False{}, item, quick, Dr.D0{}, g}, G.Belt{load, low, nap}, c0):
  (nm, h1) = h
  (ru, ca) = h1
  (nm, (empty_runs(r, item, quick, p, load, low, nap, De.part_is(r, item, quick, p, c, Dr.D0{}, ru), el, row), ca))

def empty_drain(+r: Sp.Rule, +quick: Bool, +side: Bool, +s: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +load: G.Load, +low: U32, +nap: Nat, +el: {Sp.lowest(load) == low : U32}, +row: Sp.Row(Sp.r_o(r), Sp.r_v(r, quick), C.apart(quick), G.makes_of(Sp.r_mk(r)), Dr.D0{}, load), h: Sp.Fit(r, p, C.Drain{True{}, quick, side, Dr.D0{}, s}, c, c0)) -> Sp.Fit(r, p, C.Drain{False{}, quick, side, Dr.D0{}, s}, G.Belt{load, low, nap}, c0):
  (nm, h1) = h
  (ru, h2) = h1
  (ti, re) = h2
  (nm, (empty_runs(r, G.makes_of(Sp.r_mk(r)), quick, p, load, low, nap, De.part_is(r, G.makes_of(Sp.r_mk(r)), quick, p, c, Dr.D0{}, ru), el, row), (Sl.sooner(0n, 0n, C.room(quick, side), s, Sl.room_some(quick, side, s), ti, {==}), re)))

# x: its spot, awake during the update.
law doze_end:
  for +e: S.Hall
  for +i: Nat
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +n: Nat
  for +top: Nat
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +x: C.Spot
  for +y: C.Spot
  for +d: G.Cell
  for +get: {List.get(&2, C.Spot, xs, i) == Some{x} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}
  for +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}
  for +pl: M.Yes(Mo.plain(Some{p}))
  for +same: {In.kind(x) == In.kind(y) : C.Spot}
  for +lx: M.Yes(Sp.live(x))
  for +ly: M.Yes(Sp.live(y))
  for +fx: {Sp.fresh_of(x) == True{} : Bool}
  for +fy: {Sp.fresh_of(y) == False{} : Bool}
  for +fit: Sp.Fit(S.h_r(e), p, y, d, c0)
  for +q: Sp.Queue(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +fu: Pu.Fuel(n, top, w)
  Dozed(e, i, y, xs, n, top, Sl.sold_of(w), G.settle(i, G.Moved{d, w}))

def woken(+i: Nat, +x: C.Spot, +c: G.Cell, +todo: +List<Nat>, +done: +List<Nat>, +fx: {Sp.fresh_of(x) == True{} : Bool}, h: Sp.Queue(i, x, c, todo, done)) -> {G.cell_asleep(c) == False{} : Bool}:
  (a, r) = h
  (b, d) = r
  %fx : {Bool.and(_, G.cell_asleep(c)) == False{} : Bool}
  d

def doze_end(e, i, xs, w, n, top, p, c, c0, x, y, d, get, gp, gc, go, pl, same, lx, ly, fx, fy, fit, q, st, fu):
  (Ed.stand_end(e, xs, w, i, p, c, c0, x, y, d, get, gp, go, pl, same, lx, ly, fy, fit, q, st),
    (fuel_two(G.cell_asleep(d), n, 1n+top, G.settle(i, G.Moved{d, w}), Ed.fuel_end(n, top, w, i, c, d, gc, woken(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), fx, q), fu)),
      Sl.sold_settle(G.cell_asleep(d), d, i, w)))

# ---- From the game's update ----

def head_dozes_go(+e: S.Hall, +i: Nat, +item: Nat, +quick: Bool, +g: Nat, +xs: +List<C.Spot>, +w: G.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Head{True{}, item, quick, Dr.D0{}, g}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  fo: Rd.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, C.Head{True{}, item, quick, Dr.D0{}, g}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Dozed(e, i, C.Head{False{}, item, quick, Dr.D0{}, g}, xs, n, top, Sl.sold_of(w), G.settle(i, G.Moved{G.Belt{G.Empty{}, M.one(), nap}, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  doze_end(e, i, xs, w, n, top, p, c, c0, C.Head{True{}, item, quick, Dr.D0{}, g}, C.Head{False{}, item, quick, Dr.D0{}, g}, G.Belt{G.Empty{}, M.one(), nap}, get, g1, g2, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), item, quick, p, c, Dr.D0{}, Bo.head_runs(S.h_r(e), p, c, c0, True{}, item, quick, Dr.D0{}, g, fit))), {==}, {==}, {==}, {==}, {==}, empty_head(S.h_r(e), item, quick, g, p, c, c0, G.Empty{}, M.one(), nap, {==}, Unit{}, fit), q, st, fu)

# nap: how long it dozed before.
def head_dozes(+e: S.Hall, +t: B.Tick, +i: Nat, +speed: U32, +lim: U32, +ln: B.Lane, +item: Nat, +quick: Bool, +g: Nat, +xs: +List<C.Spot>, +w: G.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Head{True{}, item, quick, Dr.D0{}, g}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)) ->
    Dozed(e, i, C.Head{False{}, item, quick, Dr.D0{}, g}, xs, n, top, Sl.sold_of(w), G.settle(i, G.roll(G.Empty{}, nap, speed, lim, S.h_parts(e), t, ln, w))):
  head_dozes_go(e, i, item, quick, g, xs, w, n, top, M.doze(Nat.is_lt(nap, 60n), nap), get, st, fu, Fi.found(e, Some{i}, xs, w, i, C.Head{True{}, item, quick, Dr.D0{}, g}, get, st))

def drain_dozes_go(+e: S.Hall, +i: Nat, +quick: Bool, +side: Bool, +s: Nat, +xs: +List<C.Spot>, +w: G.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, Dr.D0{}, s}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  fo: Rd.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, C.Drain{True{}, quick, side, Dr.D0{}, s}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Dozed(e, i, C.Drain{False{}, quick, side, Dr.D0{}, s}, xs, n, top, Sl.sold_of(w), G.settle(i, G.Moved{G.Belt{G.Empty{}, M.one(), nap}, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  doze_end(e, i, xs, w, n, top, p, c, c0, C.Drain{True{}, quick, side, Dr.D0{}, s}, C.Drain{False{}, quick, side, Dr.D0{}, s}, G.Belt{G.Empty{}, M.one(), nap}, get, g1, g2, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), G.makes_of(Sp.r_mk(S.h_r(e))), quick, p, c, Dr.D0{}, De.drain_runs(S.h_r(e), p, c, c0, True{}, quick, side, Dr.D0{}, s, fit))), {==}, {==}, {==}, {==}, {==}, empty_drain(S.h_r(e), quick, side, s, p, c, c0, G.Empty{}, M.one(), nap, {==}, Unit{}, fit), q, st, fu)

# nap: how long it dozed before.
def drain_dozes(+e: S.Hall, +t: B.Tick, +i: Nat, +speed: U32, +lim: U32, +ln: B.Lane, +quick: Bool, +side: Bool, +s: Nat, +xs: +List<C.Spot>, +w: G.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, Dr.D0{}, s}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)) ->
    Dozed(e, i, C.Drain{False{}, quick, side, Dr.D0{}, s}, xs, n, top, Sl.sold_of(w), G.settle(i, G.roll(G.Empty{}, nap, speed, lim, S.h_parts(e), t, ln, w))):
  drain_dozes_go(e, i, quick, side, s, xs, w, n, top, M.doze(Nat.is_lt(nap, 60n), nap), get, st, fu, Fi.found(e, Some{i}, xs, w, i, C.Drain{True{}, quick, side, Dr.D0{}, s}, get, st))

# d: what the update leaves of the block.
def idle_ends_go(+e: S.Hall, +i: Nat, +xs: +List<C.Spot>, +w: G.Work, +n: Nat, +top: Nat, +p0: G.Part, +d: G.Cell, +gp0: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p0} : Maybe<&2, G.Part>}, +lz: Sp.Lazy(p0, d), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Idle{True{}}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  fo: Rd.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, C.Idle{True{}}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Dozed(e, i, C.Idle{False{}}, xs, n, top, Sl.sold_of(w), G.settle(i, G.Moved{d, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  (nm, r) = fit
  doze_end(e, i, xs, w, n, top, p0, c, c0, C.Idle{True{}}, C.Idle{False{}}, d, get, gp0, g2, g3, Rd.lazy_plain(p0, d, lz), {==}, {==}, {==}, {==}, {==}, (nm, lz), q, st, fu)

def idle_ends(+e: S.Hall, +i: Nat, +xs: +List<C.Spot>, +w: G.Work, +n: Nat, +top: Nat, +p0: G.Part, +d: G.Cell, +gp0: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p0} : Maybe<&2, G.Part>}, +lz: Sp.Lazy(p0, d), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Idle{True{}}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)) -> Dozed(e, i, C.Idle{False{}}, xs, n, top, Sl.sold_of(w), G.settle(i, G.Moved{d, w})):
  idle_ends_go(e, i, xs, w, n, top, p0, d, gp0, lz, get, st, fu, Fi.found(e, Some{i}, xs, w, i, C.Idle{True{}}, get, st))

# nap: how long it dozed before.
def idle_dozes(+e: S.Hall, +t: B.Tick, +i: Nat, +speed: U32, +lim: U32, +ln: B.Lane, +xs: +List<C.Spot>, +w: G.Work, +n: Nat, +top: Nat, +nap: Nat, +p0: G.Part, +gp0: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p0} : Maybe<&2, G.Part>}, +tr: M.Yes(Sp.is_track(p0)), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Idle{True{}}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w)) ->
    Dozed(e, i, C.Idle{False{}}, xs, n, top, Sl.sold_of(w), G.settle(i, G.roll(G.Empty{}, nap, speed, lim, S.h_parts(e), t, ln, w))):
  idle_ends(e, i, xs, w, n, top, p0, G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, gp0, Inl{(tr, {==})}, get, st, fu)
