import Base
import ./Arith.bend as A
import ./AutoDrop.bend as De
import ./AutoFire.bend as Fi
import ./AutoLand.bend as La
import ./AutoLine.bend as Li
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./Timing.bend as T

# An item goes on the head of its line. While the feed fills it, the credit in
# its spot is none; the real one is kept beside it.

# ---- No credit is always calm ----

def top(+quick: Bool) -> Nat:
  1n+Dr.roof(3n, Sp.whole(quick), Sp.apart(quick))

def roof_top(due: Dr.Due, +j: Nat, +c: Nat) -> T.Le(Dr.roof(Dr.many(due), j, c), Dr.roof(3n, j, c)):
  match due:
    case Dr.D0{}:
      A.zero_le(Nat.add(Nat.add(j, c), c))
    case Dr.D1{e}:
      A.le_trans(j, Nat.add(j, c), Nat.add(Nat.add(j, c), c), A.le_add_r(j, c), A.le_add_r(Nat.add(j, c), c))
    case Dr.D2{e, f}:
      A.le_add_r(Nat.add(j, c), c)
    case Dr.D3{e, f, g}:
      A.le_refl(Nat.add(Nat.add(j, c), c))

def togo_le(fresh: Bool, r: Nat) -> T.Le(Sp.togo(fresh, r), r):
  match fresh r:
    case True{} 0n:
      {==}
    case True{} 1n++x:
      A.le_succ(x)
    case False{} +r:
      A.le_refl(r)

# A full belt that has only just taken its last item is no longer than five items' worth.
def Long(+r: Sp.Rule, +item: M.Item, +quick: Bool) -> Data:
  T.Le(Nat.mul(Li.wait(top(quick), Sp.room(quick, False{})), Sp.r_owed(r)), Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(item))))

def free_calm(+r: Sp.Rule, +item: M.Item, +quick: Bool, +due: Dr.Due, +fresh: Bool, +long: Long(r, item, quick), +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick)))) ->
    Li.Calm(0n, Sp.r_owed(r), Nat.mul(Sp.r_m(r), Sp.worth(item)), Sp.room(quick, False{}), 0n, Sp.togo(fresh, Dr.rear(due))):
  +w = {Nat.mul(Li.wait(Sp.togo(fresh, Dr.rear(due)), Sp.room(quick, False{})), Sp.r_owed(r)) : Nat}
  +five = {Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(item))) : Nat}
  A.le_trans(w, five, Nat.add(five, 0n),
    A.le_trans(w, Nat.mul(Li.wait(top(quick), Sp.room(quick, False{})), Sp.r_owed(r)), five,
      A.mul_le_mul_r(Li.wait(Sp.togo(fresh, Dr.rear(due)), Sp.room(quick, False{})), Li.wait(top(quick), Sp.room(quick, False{})), Sp.r_owed(r),
        Li.sub_mono(Sp.room(quick, False{}), Sp.togo(fresh, Dr.rear(due)), top(quick), A.le_trans(Sp.togo(fresh, Dr.rear(due)), Dr.rear(due), top(quick), togo_le(fresh, Dr.rear(due)),
          A.le_trans(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick)), top(quick), tall, roof_top(due, Sp.whole(quick), Sp.apart(quick)))))), long),
    A.le_add_r(five, 0n))

# ---- The landing ----

def head_to(+item: M.Item, +quick: Bool, +fresh: Bool, +due: Dr.Due, +c: B.Cell) -> Sp.Spot:
  Sp.Head{fresh || B.cell_asleep(c), item, quick, En.added(due, Sp.apart(quick), Pu.path(False{}, quick)), 0n}

def runs_tall(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick))):
  (a, r1) = h
  (b, r2) = r1
  (d, r3) = r2
  (t, r4) = r3
  t

def head_runs(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, h: Sp.Fit(r, p, Sp.Head{fresh, item, quick, due, g}, c, c0)) -> Sp.Runs(r, item, quick, p, c, due):
  (a, h1) = h
  (b, h2) = h1
  b

def head_belt(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, h: Sp.Fit(r, p, Sp.Head{fresh, item, quick, due, g}, c, c0)) -> M.No(Sp.is_melt(c0)):
  (a, h1) = h
  (b, u) = a
  b

def head_under(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, h: Sp.Fit(r, p, Sp.Head{fresh, item, quick, due, g}, c, c0)) -> Sp.Under(Sp.r_cap(r), item, g):
  (a, h1) = h
  (b, u) = a
  u

def grew_runs(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +in: Bool, +next: M.Load, h: Pu.Grew(r, item, quick, p, c, due, in, next)) ->
    Sp.Runs(r, item, quick, p, B.Belt{next, Sp.low_of(c), 0n}, En.added(due, Sp.apart(quick), Pu.path(in, quick))):
  (a, b) = h
  a

def grew_grown(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +in: Bool, +next: M.Load, h: Pu.Grew(r, item, quick, p, c, due, in, next)) ->
    En.Grown(Sp.apart(quick), Pu.path(in, quick), Dr.rear(due), Dr.rear(En.added(due, Sp.apart(quick), Pu.path(in, quick)))):
  (a, b) = h
  (d, f) = b
  f

# The print stands, the line has one more, and how far the new one has to go.
def Headed(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +fresh: Bool, +due: Dr.Due, +c: B.Cell, +w: B.Work) -> Data:
  +du = {En.added(due, Sp.apart(quick), Pu.path(False{}, quick)) : Dr.Due}
  M.Both(Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, head_to(item, quick, fresh, due, c)), w), M.Both({Dr.many(du) == 1n+Dr.many(due) : Nat}, En.Grown(Sp.apart(quick), Pu.path(False{}, quick), Dr.rear(due), Dr.rear(du))))

def head_by(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +quick: Bool, +due: Dr.Due, +g: Nat,
  +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>},
  +long: Long(S.h_r(e), item, quick), +all: Pu.Stand(e, v, xs, w), +fit: Sp.Fit(S.h_r(e), p, Sp.Head{fresh, item, quick, due, g}, c, c0), +q: Sp.Queue(j, Sp.Head{fresh, item, quick, due, g}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w)),
  bo: De.Boarded(S.h_r(e), w, j, dir, f, item, t, quick, p, c, due, False{})) -> Headed(e, v, xs, j, item, quick, fresh, due, c, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  (+next, b1) = bo
  (+land, +grew) = b1
  +y = {head_to(item, quick, fresh, due, c) : Sp.Spot}
  +d = {B.Belt{next, Sp.low_of(c), 0n} : B.Cell}
  +du = {En.added(due, Sp.apart(quick), Pu.path(False{}, quick)) : Dr.Due}
  +ru = {grew_runs(S.h_r(e), item, quick, p, c, due, False{}, next, grew) : Sp.Runs(S.h_r(e), item, quick, p, d, du)}
  ((%Equal.sym(B.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w), B.put(j, d, B.cell_asleep(c), w), land) : Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, y), _)
    Se.stand_put(e, v, xs, w, j, p, c, c0, Sp.Head{fresh, item, quick, due, g}, y, d, get, gp, go, De.track_plain(quick, p, De.part_is(S.h_r(e), item, quick, p, c, due, head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit))),
      {==}, {==}, {==}, {==}, {==},
      ((head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit), Sp.under_none(Sp.r_cap(S.h_r(e)), item, g, head_under(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit))), (ru, free_calm(S.h_r(e), item, quick, du, fresh || B.cell_asleep(c), long, runs_tall(S.h_r(e), item, quick, p, d, du, ru)))), q, all)),
    (De.grew_many(S.h_r(e), item, quick, p, c, due, False{}, next, grew), grew_grown(S.h_r(e), item, quick, p, c, due, False{}, next, grew)))

law head_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +item: M.Item
  for +t: B.Tick
  for +p: B.Part
  for +c: B.Cell
  for +fresh: Bool
  for +quick: Bool
  for +due: Dr.Due
  for +g: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +long: Long(S.h_r(e), item, quick)
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}
  for +way: {Pl.door_way(Mo.Door{Some{j}, dir, f, Some{p}}) == Some{False{}} : Maybe<&2, Bool>}
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  for +all: Pu.Stand(e, v, xs, w)
  Headed(e, v, xs, j, item, quick, fresh, due, c, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w))

def head_open(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +p: B.Part, +c: B.Cell, +fresh: Bool, +quick: Bool, +due: Dr.Due, +g: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +long: Long(S.h_r(e), item, quick),
  +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>},
  +way: {Pl.door_way(Mo.Door{Some{j}, dir, f, Some{p}}) == Some{False{}} : Maybe<&2, Bool>}, +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item)), +all: Pu.Stand(e, v, xs, w), h: De.Seen(e, v, w, j, Sp.Head{fresh, item, quick, due, g}, p, c)) ->
    Headed(e, v, xs, j, item, quick, fresh, due, c, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  (+c0, h1) = h
  (go0, h2) = h1
  (+fit, q) = h2
  head_by(e, v, xs, w, j, dir, f, item, t, p, c, c0, fresh, quick, due, g, get, gp, go0, long, all, fit, q,
    De.boarded_is(S.h_r(e), w, j, dir, f, item, t, quick, p, c, due, False{}, z, gears, head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit), way, gc, go))

def head_is(e, v, xs, w, j, dir, f, item, t, p, c, fresh, quick, due, g, z, gears, long, get, gp, gc, way, go, all):
  head_open(e, v, xs, w, j, dir, f, item, t, p, c, fresh, quick, due, g, z, gears, long, get, gp, gc, way, go, all,
    De.seen_is(e, v, w, j, Sp.Head{fresh, item, quick, due, g}, p, c, gp, gc, Fi.found(e, v, xs, w, j, Sp.Head{fresh, item, quick, due, g}, get, all)))
