import Base
import ./Arith.bend as A
import ./AutoFire.bend as Fi
import ./AutoLand.bend as La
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

# Silicon goes on an outlet.

# ---- A round of five ticks more ----

def rem_times(g: Nat, +n: Nat) -> {B.rem5(Nat.add(Nat.mul(g, 5n), n)) == B.rem5(n) : Nat}:
  match g:
    case 0n:
      {==}
    case 1n+k:
      rem_times(k, n)

def rem_more(+s: Nat, +g: Nat, +now: Nat, +h: {B.rem5(Nat.add(s, now)) == 0n : Nat}) -> {B.rem5(Nat.add(Nat.add(s, Nat.mul(5n, g)), now)) == 0n : Nat}:
  %Equal.sym(Nat, Nat.mul(5n, g), Nat.mul(g, 5n), A.mul_comm(5n, g)) : {B.rem5(Nat.add(Nat.add(s, _), now)) == 0n : Nat}
  %Equal.sym(Nat, Nat.add(s, Nat.mul(g, 5n)), Nat.add(Nat.mul(g, 5n), s), A.add_comm(s, Nat.mul(g, 5n))) : {B.rem5(Nat.add(_, now)) == 0n : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(g, 5n), s), now), Nat.add(Nat.mul(g, 5n), Nat.add(s, now)), A.add_assoc(Nat.mul(g, 5n), s, now)) : {B.rem5(_) == 0n : Nat}
  Equal.trans(Nat, B.rem5(Nat.add(Nat.mul(g, 5n), Nat.add(s, now))), B.rem5(Nat.add(s, now)), 0n, rem_times(g, Nat.add(s, now)), h)

# ---- It has time to leave ----

# In: where the new one enters. side: the kind of room that is owed.
def Fits(+g: Nat, +quick: Bool, +side: Bool, +in: Bool) -> Data:
  M.Both(T.Le(2n+Pu.path(in, quick), Nat.add(Sp.room(quick, side), Nat.mul(5n, g))), T.Le(Sp.apart(quick), Nat.mul(5n, g)))

def both(a: Bool, b: Bool, h: M.Yes(a && b)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), M.clash(h))
    case False{} +b:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), M.clash(h))

def fits_is(in: Bool, +g: Nat, +quick: Bool, +side: Bool, +h: M.Yes(Pl.fits(g, quick, side, Some{in}))) -> Fits(g, quick, side, in):
  match in:
    case True{}:
      both(Nat.is_le(2n+Sp.half(quick), Nat.add(Sp.room(quick, side), Nat.mul(5n, g))), Nat.is_le(Sp.apart(quick), Nat.mul(5n, g)), h)
    case False{}:
      both(Nat.is_le(2n+Sp.whole(quick), Nat.add(Sp.room(quick, side), Nat.mul(5n, g))), Nat.is_le(Sp.apart(quick), Nat.mul(5n, g)), h)

def ones_or(a: Bool, b: Bool) -> T.Le(M.ones(a), M.ones(a || b)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# r: room, u: five times g, f: 1 if it is still to be updated.
def in_time(+rear: Nat, +next: Nat, +path: Nat, +c: Nat, +r: Nat, +s: Nat, +u: Nat, +f: Nat, +f2: Nat, +old: T.Le(1n+rear, Nat.add(Nat.add(r, s), f)), +ff: T.Le(f, f2), +a: T.Le(2n+path, Nat.add(r, u)), +b: T.Le(c, u), g: En.Grown(c, path, rear, next)) ->
    T.Le(1n+next, Nat.add(Nat.add(r, Nat.add(s, u)), f2)):
  match g:
    case Inl{+h}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.K{2n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}], [next, path, r, s, u, f2], (h, (a, Unit{})), {==})
    case Inr{+h}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}, T.V{5n}}},
        [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{4n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{7n}}}, T.Claim{T.V{7n}, T.V{5n}}],
        [next, rear, r, s, u, f2, c, f], (h, (b, (old, (ff, Unit{})))), {==})

# ---- The belt in the words of its spot ----

# next: what is on it then.
def Boarded(+r: Sp.Rule, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +side: Bool) -> Data:
  Sigma<&2, &2, M.Load, +next => M.Both({Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w) == B.put(j, B.Belt{next, Sp.low_of(c), 0n}, B.cell_asleep(c), w) : B.Work}, Pu.Grew(r, item, quick, p, c, due, side, next))>

def cell_is(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> {c == Sp.belt_cell(c) : B.Cell}:
  (a, r1) = h
  (b, r2) = r1
  b

def part_is(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> {p == Sp.belt_part(quick, p) : B.Part}:
  (a, r1) = h
  a

def boarded_go(+r: Sp.Rule, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +runs: Sp.Runs(r, item, quick, p, c, due), h: La.Boards(j, dir, f, p, c, item, side, t, w)) ->
    Boarded(r, w, j, dir, f, item, t, quick, p, c, due, side):
  (+next, h1) = h
  (o, h2) = h1
  (pu, la) = h2
  (next, (la, Pu.grew_is(r, item, quick, p, c, due, side, next, z, g, runs, pu)))

law boarded_is:
  for +r: Sp.Rule
  for +w: B.Work
  for +j: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +item: M.Item
  for +t: B.Tick
  for +quick: Bool
  for +p: B.Part
  for +c: B.Cell
  for +due: Dr.Due
  for +side: Bool
  for +z: Pu.Sizes
  for +g: Pu.Gears(r, z)
  for +runs: Sp.Runs(r, item, quick, p, c, due)
  for +way: {Pl.door_way(Mo.Door{Some{j}, dir, f, Some{p}}) == Some{side} : Maybe<&2, Bool>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  Boarded(r, w, j, dir, f, item, t, quick, p, c, due, side)

def boarded_is(r, w, j, dir, f, item, t, quick, p, c, due, side, z, g, runs, way, gc, go):
  boarded_go(r, w, j, dir, f, item, t, quick, p, c, due, side, z, g, runs, La.boards_is(j, dir, f, p, c, item, side, t, w, way, gc, go))

def track_plain(+quick: Bool, +p: B.Part, +h: {p == Sp.belt_part(quick, p) : B.Part}) -> M.Yes(Mo.plain(Some{p})):
  %Equal.sym(B.Part, p, Sp.belt_part(quick, p), h) : M.Yes(Mo.plain(Some{_}))
  {==}

# ---- Silicon on an outlet ----

def drop_to(+quick: Bool, +side: Bool, +in: Bool, +g: Nat, +fresh: Bool, +due: Dr.Due, +s: Nat, +c: B.Cell) -> Sp.Spot:
  Sp.Drain{fresh || B.cell_asleep(c), quick, side, En.added(due, Sp.apart(quick), Pu.path(in, quick)), Nat.add(s, Nat.mul(5n, g))}

law drop_fit:
  for +r: Sp.Rule
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +fresh: Bool
  for +quick: Bool
  for +side: Bool
  for +in: Bool
  for +g: Nat
  for +due: Dr.Due
  for +s: Nat
  for +next: M.Load
  for +fits: Fits(g, quick, side, in)
  for old: Sp.Fit(r, p, Sp.Drain{fresh, quick, side, due, s}, c, c0)
  for grew: Pu.Grew(r, M.Silicon{}, quick, p, c, due, in, next)
  Sp.Fit(r, p, drop_to(quick, side, in, g, fresh, due, s, c), B.Belt{next, Sp.low_of(c), 0n}, c0)

def drop_fit(r, p, c, c0, fresh, quick, side, in, g, due, s, next, fits, old, grew):
  (x, y) = fits
  (a, o1) = old
  (b, o2) = o1
  (d, m) = o2
  (runs, g1) = grew
  (many, gr) = g1
  (a, (runs, (in_time(Dr.rear(due), Dr.rear(En.added(due, Sp.apart(quick), Pu.path(in, quick))), Pu.path(in, quick), Sp.apart(quick), Sp.room(quick, side), s, Nat.mul(5n, g), M.ones(fresh), M.ones(fresh || B.cell_asleep(c)), d, ones_or(fresh, B.cell_asleep(c)), x, y, gr),
    rem_more(s, g, Sp.r_now(r), m))))

def Dropped(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +j: Nat, +quick: Bool, +side: Bool, +in: Bool, +g: Nat, +fresh: Bool, +due: Dr.Due, +s: Nat, +c: B.Cell, +w: B.Work) -> Data:
  M.Both(Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, drop_to(quick, side, in, g, fresh, due, s, c)), w), {Dr.many(En.added(due, Sp.apart(quick), Pu.path(in, quick))) == 1n+Dr.many(due) : Nat})

def grew_many(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +in: Bool, +next: M.Load, h: Pu.Grew(r, item, quick, p, c, due, in, next)) -> {Dr.many(En.added(due, Sp.apart(quick), Pu.path(in, quick))) == 1n+Dr.many(due) : Nat}:
  (a, b) = h
  (d, f) = b
  d

def drain_runs(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, h: Sp.Fit(r, p, Sp.Drain{fresh, quick, side, due, s}, c, c0)) -> Sp.Runs(r, M.Silicon{}, quick, p, c, due):
  (a, h1) = h
  (b, h2) = h1
  b

def drop_by(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +t: B.Tick, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +in: Bool, +g: Nat, +due: Dr.Due, +s: Nat,
  +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>},
  +fits: Fits(g, quick, side, in), +all: Pu.Stand(e, v, xs, w), +fit: Sp.Fit(S.h_r(e), p, Sp.Drain{fresh, quick, side, due, s}, c, c0), +q: Sp.Queue(j, Sp.Drain{fresh, quick, side, due, s}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w)),
  bo: Boarded(S.h_r(e), w, j, dir, f, M.Silicon{}, t, quick, p, c, due, in)) -> Dropped(e, v, xs, j, quick, side, in, g, fresh, due, s, c, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, M.Silicon{}, t, w)):
  (+next, b1) = bo
  (+land, +grew) = b1
  +y = {drop_to(quick, side, in, g, fresh, due, s, c) : Sp.Spot}
  +d = {B.Belt{next, Sp.low_of(c), 0n} : B.Cell}
  ((%Equal.sym(B.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, M.Silicon{}, t, w), B.put(j, d, B.cell_asleep(c), w), land) : Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, y), _)
    Se.stand_put(e, v, xs, w, j, p, c, c0, Sp.Drain{fresh, quick, side, due, s}, y, d, get, gp, go, track_plain(quick, p, part_is(S.h_r(e), M.Silicon{}, quick, p, c, due, drain_runs(S.h_r(e), p, c, c0, fresh, quick, side, due, s, fit))),
      {==}, {==}, {==}, {==}, {==}, drop_fit(S.h_r(e), p, c, c0, fresh, quick, side, in, g, due, s, next, fits, fit, grew), q, all)),
    grew_many(S.h_r(e), M.Silicon{}, quick, p, c, due, in, next, grew))

# In the words of the block that is there.
law drop_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +part: B.Part
  for +cell: B.Cell
  for +fresh: Bool
  for +quick: Bool
  for +side: Bool
  for +in: Bool
  for +g: Nat
  for +due: Dr.Due
  for +s: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{part} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{cell} : Maybe<&2, B.Cell>}
  for +way: {Pl.door_way(Mo.Door{Some{j}, dir, f, Some{part}}) == Some{in} : Maybe<&2, Bool>}
  for +fits: Fits(g, quick, side, in)
  for +go: M.Yes(Mo.taker(Some{part}, Some{cell}, dir, f, M.Silicon{}))
  for +all: Pu.Stand(e, v, xs, w)
  Dropped(e, v, xs, j, quick, side, in, g, fresh, due, s, cell, Mo.land(Mo.Door{Some{j}, dir, f, Some{part}}, M.Silicon{}, t, w))

# What stands at j is what was found there.
def same_part(+parts: +List<B.Part>, +j: Nat, +p: B.Part, +q: B.Part, +a: {List.get(&2, B.Part, parts, j) == Some{p} : Maybe<&2, B.Part>}, +b: {List.get(&2, B.Part, parts, j) == Some{q} : Maybe<&2, B.Part>}) -> {p == q : B.Part}:
  Su.some_is(~B.Part, p, q, Equal.trans(Maybe<&2, B.Part>, Some{p}, List.get(&2, B.Part, parts, j), Some{q}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{p}, a), b))

def same_cell(+cells: +List<B.Cell>, +j: Nat, +p: B.Cell, +q: B.Cell, +a: {List.get(&2, B.Cell, cells, j) == Some{p} : Maybe<&2, B.Cell>}, +b: {List.get(&2, B.Cell, cells, j) == Some{q} : Maybe<&2, B.Cell>}) -> {p == q : B.Cell}:
  Su.some_is(~B.Cell, p, q, Equal.trans(Maybe<&2, B.Cell>, Some{p}, List.get(&2, B.Cell, cells, j), Some{q}, Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, cells, j), Some{p}, a), b))

# The found block, in terms of the one named.
def Seen(+e: S.Hall, +v: Maybe<&2, Nat>, +w: B.Work, +j: Nat, +x: Sp.Spot, +p: B.Part, +c: B.Cell) -> Data:
  Sigma<&2, &2, B.Cell, +c0 => M.Both({List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>}, M.Both(Sp.Fit(S.h_r(e), p, x, c, c0), Sp.Queue(j, x, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))))>

law seen_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +w: B.Work
  for +j: Nat
  for +x: Sp.Spot
  for +part: B.Part
  for +cell: B.Cell
  for +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{part} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{cell} : Maybe<&2, B.Cell>}
  for fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), j, j, x, S.h_parts(e), B.cells_of(w), S.h_olds(e))
  Seen(e, v, w, j, x, part, cell)

def seen_is(e, v, w, j, x, part, cell, gp, gc, fo):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  %same_part(S.h_parts(e), j, p, part, g1, gp) : Seen(e, v, w, j, x, _, cell)
  %same_cell(B.cells_of(w), j, c, cell, g2, gc) : Seen(e, v, w, j, x, p, _)
  (c0, (g3, r4))

def drop_open(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +t: B.Tick, +p: B.Part, +c: B.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +in: Bool, +g: Nat, +due: Dr.Due, +s: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z),
  +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>},
  +way: {Pl.door_way(Mo.Door{Some{j}, dir, f, Some{p}}) == Some{in} : Maybe<&2, Bool>}, +fits: Fits(g, quick, side, in), +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, M.Silicon{})), +all: Pu.Stand(e, v, xs, w), h: Seen(e, v, w, j, Sp.Drain{fresh, quick, side, due, s}, p, c)) ->
    Dropped(e, v, xs, j, quick, side, in, g, fresh, due, s, c, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, M.Silicon{}, t, w)):
  (+c0, h1) = h
  (go0, h2) = h1
  (+fit, q) = h2
  drop_by(e, v, xs, w, j, dir, f, t, p, c, c0, fresh, quick, side, in, g, due, s, get, gp, go0, fits, all, fit, q,
    boarded_is(S.h_r(e), w, j, dir, f, M.Silicon{}, t, quick, p, c, due, in, z, gears, drain_runs(S.h_r(e), p, c, c0, fresh, quick, side, due, s, fit), way, gc, go))

def drop_is(e, v, xs, w, j, dir, f, t, part, cell, fresh, quick, side, in, g, due, s, z, gears, get, gp, gc, way, fits, go, all):
  drop_open(e, v, xs, w, j, dir, f, t, part, cell, fresh, quick, side, in, g, due, s, z, gears, get, gp, gc, way, fits, go, all,
    seen_is(e, v, w, j, Sp.Drain{fresh, quick, side, due, s}, part, cell, gp, gc, Fi.found(e, v, xs, w, j, Sp.Drain{fresh, quick, side, due, s}, get, all)))
