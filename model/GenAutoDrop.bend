import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoDoor.bend as D
import ./GenAutoRead.bend as Rd
import ./GenAutoFire.bend as Fi
import ./GenAutoLand.bend as La
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T

# An item of the goal goes on an outlet.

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
  M.Both(T.Le(2n+Pu.path(in, quick), Nat.add(C.room(quick, side), Nat.mul(5n, g))), T.Le(C.apart(quick), Nat.mul(5n, g)))

def both(a: Bool, b: Bool, h: M.Yes(a && b)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), M.clash(h))
    case False{} +b:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), M.clash(h))

def fits_is(in: Bool, +g: Nat, +quick: Bool, +side: Bool, +h: M.Yes(D.fits(g, quick, side, Some{in}))) -> Fits(g, quick, side, in):
  match in:
    case True{}:
      both(Nat.is_le(2n+C.half(quick), Nat.add(C.room(quick, side), Nat.mul(5n, g))), Nat.is_le(C.apart(quick), Nat.mul(5n, g)), h)
    case False{}:
      both(Nat.is_le(2n+C.whole(quick), Nat.add(C.room(quick, side), Nat.mul(5n, g))), Nat.is_le(C.apart(quick), Nat.mul(5n, g)), h)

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
def Boarded(+r: Sp.Rule, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, +side: Bool) -> Data:
  Sigma<&2, &2, G.Load, +next => M.Both({Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w) == G.put(j, G.Belt{next, Sp.low_of(c), 0n}, G.cell_asleep(c), w) : G.Work}, Pu.Grew(r, item, quick, p, c, due, side, next))>

def cell_is(+r: Sp.Rule, +item: Nat, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> {c == Sp.belt_cell(c) : G.Cell}:
  (a, r1) = h
  (b, r2) = r1
  b

def part_is(+r: Sp.Rule, +item: Nat, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> {p == Sp.belt_part(quick, p) : G.Part}:
  (a, r1) = h
  a

def boarded_go(+r: Sp.Rule, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, +side: Bool, +z: Pu.Sizes, +g: Pu.Gears(r, z), +runs: Sp.Runs(r, item, quick, p, c, due), h: La.Boards(j, dir, f, p, c, item, side, t, w)) ->
    Boarded(r, w, j, dir, f, item, t, quick, p, c, due, side):
  (+next, h1) = h
  (o, h2) = h1
  (pu, la) = h2
  (next, (la, Pu.grew_is(r, item, quick, p, c, due, side, next, z, g, runs, pu)))

law boarded_is:
  for +r: Sp.Rule
  for +w: G.Work
  for +j: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +item: Nat
  for +t: B.Tick
  for +quick: Bool
  for +p: G.Part
  for +c: G.Cell
  for +due: Dr.Due
  for +side: Bool
  for +z: Pu.Sizes
  for +g: Pu.Gears(r, z)
  for +runs: Sp.Runs(r, item, quick, p, c, due)
  for +way: {D.way_of(Mo.Door{Some{j}, dir, f, Some{p}}) == Some{side} : Maybe<&2, Bool>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  Boarded(r, w, j, dir, f, item, t, quick, p, c, due, side)

def boarded_is(r, w, j, dir, f, item, t, quick, p, c, due, side, z, g, runs, way, gc, go):
  boarded_go(r, w, j, dir, f, item, t, quick, p, c, due, side, z, g, runs, La.boards_is(j, dir, f, p, c, item, side, t, w, way, gc, go))

def track_plain(+quick: Bool, +p: G.Part, +h: {p == Sp.belt_part(quick, p) : G.Part}) -> M.Yes(Mo.plain(Some{p})):
  %Equal.sym(G.Part, p, Sp.belt_part(quick, p), h) : M.Yes(Mo.plain(Some{_}))
  {==}

# ---- The goal on an outlet ----

def drop_to(+quick: Bool, +side: Bool, +in: Bool, +g: Nat, +fresh: Bool, +due: Dr.Due, +s: Nat, +c: G.Cell) -> C.Spot:
  C.Drain{fresh || G.cell_asleep(c), quick, side, En.added(due, C.apart(quick), Pu.path(in, quick)), Nat.add(s, Nat.mul(5n, g))}

law drop_fit:
  for +r: Sp.Rule
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +fresh: Bool
  for +quick: Bool
  for +side: Bool
  for +in: Bool
  for +g: Nat
  for +due: Dr.Due
  for +s: Nat
  for +next: G.Load
  for +fits: Fits(g, quick, side, in)
  for old: Sp.Fit(r, p, C.Drain{fresh, quick, side, due, s}, c, c0)
  for grew: Pu.Grew(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due, in, next)
  Sp.Fit(r, p, drop_to(quick, side, in, g, fresh, due, s, c), G.Belt{next, Sp.low_of(c), 0n}, c0)

def drop_fit(r, p, c, c0, fresh, quick, side, in, g, due, s, next, fits, old, grew):
  (x, y) = fits
  (a, o1) = old
  (b, o2) = o1
  (d, m) = o2
  (runs, g1) = grew
  (many, gr) = g1
  (a, (runs, (in_time(Dr.rear(due), Dr.rear(En.added(due, C.apart(quick), Pu.path(in, quick))), Pu.path(in, quick), C.apart(quick), C.room(quick, side), s, Nat.mul(5n, g), M.ones(fresh), M.ones(fresh || G.cell_asleep(c)), d, ones_or(fresh, G.cell_asleep(c)), x, y, gr),
    rem_more(s, g, Sp.r_now(r), m))))

def Dropped(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +j: Nat, +quick: Bool, +side: Bool, +in: Bool, +g: Nat, +fresh: Bool, +due: Dr.Due, +s: Nat, +c: G.Cell, +w: G.Work) -> Data:
  M.Both(Pu.Stand(e, v, List.set(&2, C.Spot, xs, j, drop_to(quick, side, in, g, fresh, due, s, c)), w), {Dr.many(En.added(due, C.apart(quick), Pu.path(in, quick))) == 1n+Dr.many(due) : Nat})

def grew_many(+r: Sp.Rule, +item: Nat, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, +in: Bool, +next: G.Load, h: Pu.Grew(r, item, quick, p, c, due, in, next)) -> {Dr.many(En.added(due, C.apart(quick), Pu.path(in, quick))) == 1n+Dr.many(due) : Nat}:
  (a, b) = h
  (d, f) = b
  d

def drain_runs(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, h: Sp.Fit(r, p, C.Drain{fresh, quick, side, due, s}, c, c0)) -> Sp.Runs(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due):
  (a, h1) = h
  (b, h2) = h1
  b

def drop_by(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +t: B.Tick, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +in: Bool, +g: Nat, +due: Dr.Due, +s: Nat,
  +get: {List.get(&2, C.Spot, xs, j) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +go: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>},
  +fits: Fits(g, quick, side, in), +all: Pu.Stand(e, v, xs, w), +fit: Sp.Fit(S.h_r(e), p, C.Drain{fresh, quick, side, due, s}, c, c0), +q: Sp.Queue(j, C.Drain{fresh, quick, side, due, s}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w)),
  bo: Boarded(S.h_r(e), w, j, dir, f, G.makes_of(Sp.r_mk(S.h_r(e))), t, quick, p, c, due, in)) -> Dropped(e, v, xs, j, quick, side, in, g, fresh, due, s, c, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)):
  (+next, b1) = bo
  (+land, +grew) = b1
  +y = {drop_to(quick, side, in, g, fresh, due, s, c) : C.Spot}
  +d = {G.Belt{next, Sp.low_of(c), 0n} : G.Cell}
  ((%Equal.sym(G.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w), G.put(j, d, G.cell_asleep(c), w), land) : Pu.Stand(e, v, List.set(&2, C.Spot, xs, j, y), _)
    Se.stand_put(e, v, xs, w, j, p, c, c0, C.Drain{fresh, quick, side, due, s}, y, d, get, gp, go, track_plain(quick, p, part_is(S.h_r(e), G.makes_of(Sp.r_mk(S.h_r(e))), quick, p, c, due, drain_runs(S.h_r(e), p, c, c0, fresh, quick, side, due, s, fit))),
      {==}, {==}, {==}, {==}, {==}, drop_fit(S.h_r(e), p, c, c0, fresh, quick, side, in, g, due, s, next, fits, fit, grew), q, all)),
    grew_many(S.h_r(e), G.makes_of(Sp.r_mk(S.h_r(e))), quick, p, c, due, in, next, grew))

# In the words of the block that is there.
law drop_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +j: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +t: B.Tick
  for +part: G.Part
  for +cell: G.Cell
  for +fresh: Bool
  for +quick: Bool
  for +side: Bool
  for +in: Bool
  for +g: Nat
  for +due: Dr.Due
  for +s: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +get: {List.get(&2, C.Spot, xs, j) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{part} : Maybe<&2, G.Part>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{cell} : Maybe<&2, G.Cell>}
  for +way: {D.way_of(Mo.Door{Some{j}, dir, f, Some{part}}) == Some{in} : Maybe<&2, Bool>}
  for +fits: Fits(g, quick, side, in)
  for +go: M.Yes(Mo.taker(Some{part}, Some{cell}, dir, f, G.makes_of(Sp.r_mk(S.h_r(e)))))
  for +all: Pu.Stand(e, v, xs, w)
  Dropped(e, v, xs, j, quick, side, in, g, fresh, due, s, cell, Mo.land(Mo.Door{Some{j}, dir, f, Some{part}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w))

# What stands at j is what was found there.
def same_part(+parts: +List<G.Part>, +j: Nat, +p: G.Part, +q: G.Part, +a: {List.get(&2, G.Part, parts, j) == Some{p} : Maybe<&2, G.Part>}, +b: {List.get(&2, G.Part, parts, j) == Some{q} : Maybe<&2, G.Part>}) -> {p == q : G.Part}:
  Su.some_is(~G.Part, p, q, Equal.trans(Maybe<&2, G.Part>, Some{p}, List.get(&2, G.Part, parts, j), Some{q}, Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, j), Some{p}, a), b))

def same_cell(+cells: +List<G.Cell>, +j: Nat, +p: G.Cell, +q: G.Cell, +a: {List.get(&2, G.Cell, cells, j) == Some{p} : Maybe<&2, G.Cell>}, +b: {List.get(&2, G.Cell, cells, j) == Some{q} : Maybe<&2, G.Cell>}) -> {p == q : G.Cell}:
  Su.some_is(~G.Cell, p, q, Equal.trans(Maybe<&2, G.Cell>, Some{p}, List.get(&2, G.Cell, cells, j), Some{q}, Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, j), Some{p}, a), b))

# The found block, in terms of the one named.
def Seen(+e: S.Hall, +v: Maybe<&2, Nat>, +w: G.Work, +j: Nat, +x: C.Spot, +p: G.Part, +c: G.Cell) -> Data:
  Sigma<&2, &2, G.Cell, +c0 => M.Both({List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>}, M.Both(Sp.Fit(S.h_r(e), p, x, c, c0), Sp.Queue(j, x, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))))>

law seen_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +w: G.Work
  for +j: Nat
  for +x: C.Spot
  for +part: G.Part
  for +cell: G.Cell
  for +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{part} : Maybe<&2, G.Part>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{cell} : Maybe<&2, G.Cell>}
  for fo: Rd.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), j, j, x, S.h_parts(e), G.cells_of(w), S.h_olds(e))
  Seen(e, v, w, j, x, part, cell)

def seen_is(e, v, w, j, x, part, cell, gp, gc, fo):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  %same_part(S.h_parts(e), j, p, part, g1, gp) : Seen(e, v, w, j, x, _, cell)
  %same_cell(G.cells_of(w), j, c, cell, g2, gc) : Seen(e, v, w, j, x, p, _)
  (c0, (g3, r4))

def drop_open(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +t: B.Tick, +p: G.Part, +c: G.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +in: Bool, +g: Nat, +due: Dr.Due, +s: Nat, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z),
  +get: {List.get(&2, C.Spot, xs, j) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>},
  +way: {D.way_of(Mo.Door{Some{j}, dir, f, Some{p}}) == Some{in} : Maybe<&2, Bool>}, +fits: Fits(g, quick, side, in), +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, G.makes_of(Sp.r_mk(S.h_r(e))))), +all: Pu.Stand(e, v, xs, w), h: Seen(e, v, w, j, C.Drain{fresh, quick, side, due, s}, p, c)) ->
    Dropped(e, v, xs, j, quick, side, in, g, fresh, due, s, c, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, G.makes_of(Sp.r_mk(S.h_r(e))), t, w)):
  (+c0, h1) = h
  (go0, h2) = h1
  (+fit, q) = h2
  drop_by(e, v, xs, w, j, dir, f, t, p, c, c0, fresh, quick, side, in, g, due, s, get, gp, go0, fits, all, fit, q,
    boarded_is(S.h_r(e), w, j, dir, f, G.makes_of(Sp.r_mk(S.h_r(e))), t, quick, p, c, due, in, z, gears, drain_runs(S.h_r(e), p, c, c0, fresh, quick, side, due, s, fit), way, gc, go))

def drop_is(e, v, xs, w, j, dir, f, t, part, cell, fresh, quick, side, in, g, due, s, z, gears, get, gp, gc, way, fits, go, all):
  drop_open(e, v, xs, w, j, dir, f, t, part, cell, fresh, quick, side, in, g, due, s, z, gears, get, gp, gc, way, fits, go, all,
    seen_is(e, v, w, j, C.Drain{fresh, quick, side, due, s}, part, cell, gp, gc, Fi.found(e, v, xs, w, j, C.Drain{fresh, quick, side, due, s}, get, all)))
