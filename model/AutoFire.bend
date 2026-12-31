import Base
import ./Arith.bend as A
import ./AutoFuel.bend as Fu
import ./AutoLand.bend as La
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# Coal or sand goes into a smelter.

def in_todo(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, w: B.Work, h: Pu.Stand(e, v, xs, w)) -> S.Blocks(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w)):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      (a, b) = h
      a

# Block j of a print that stands.
def found(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +x: Sp.Spot, +get: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +h: Pu.Stand(e, v, xs, w)) ->
    Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), j, j, x, S.h_parts(e), B.cells_of(w), S.h_olds(e)):
  Sp.good_get(S.h_parts(e), xs, B.cells_of(w), S.h_olds(e), j, S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), 0n, j, x, A.add_zero(j), S.b_good(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), in_todo(e, v, xs, w, h)), get)

# The smelter with one more.
def more(+item: M.Item, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat) -> Sp.Spot:
  Sp.Melt{fresh, did, out, g, La.more_coal(item, coal), La.more_sand(item, sand), made, steps, rest}

def melts_more(+r: Sp.Rule, +part: B.Part, +cell: B.Cell, +c0: B.Cell, +item: M.Item, +fresh: Bool, +did: Bool, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat,
  +ten: M.Both(T.Le(La.more_coal(item, coal), 10n), T.Le(La.more_sand(item, sand), 10n)), h: Sp.Melts(r, part, cell, c0, fresh, did, coal, sand, made, steps, rest)) ->
    Sp.Melts(r, part, B.Smelt{La.more_coal(item, coal), La.more_sand(item, sand), made, Sp.clock_of(cell), Sp.turn_of(cell)}, c0, fresh, did, La.more_coal(item, coal), La.more_sand(item, sand), made, steps, rest):
  (a, x1) = h
  (b, x2) = x1
  (c, x3) = x2
  (a, ({==}, (ten, x3)))

def melt_ten(+r: Sp.Rule, +part: B.Part, +cell: B.Cell, +c0: B.Cell, +fresh: Bool, +did: Bool, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, h: Sp.Melts(r, part, cell, c0, fresh, did, coal, sand, made, steps, rest)) -> M.Both(T.Le(coal, 10n), T.Le(sand, 10n)):
  (a, x1) = h
  (b, x2) = x1
  (c, x3) = x2
  c

def melt_cell(+r: Sp.Rule, +part: B.Part, +cell: B.Cell, +c0: B.Cell, +fresh: Bool, +did: Bool, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, h: Sp.Melts(r, part, cell, c0, fresh, did, coal, sand, made, steps, rest)) -> {cell == B.Smelt{coal, sand, made, Sp.clock_of(cell), Sp.turn_of(cell)} : B.Cell}:
  (a, x1) = h
  (b, x2) = x1
  b

def melt_part(+r: Sp.Rule, +part: B.Part, +cell: B.Cell, +c0: B.Cell, +fresh: Bool, +did: Bool, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, h: Sp.Melts(r, part, cell, c0, fresh, did, coal, sand, made, steps, rest)) -> {part == Sp.oven_part(Sp.r_t(r), part) : B.Part}:
  (a, x1) = h
  a

def awake(+a: Nat, +b: Nat, +c: Nat, +p: U32, +t: Nat, +cell: B.Cell, +e: {cell == B.Smelt{a, b, c, p, t} : B.Cell}) -> {B.cell_asleep(cell) == False{} : Bool}:
  Equal.cong(B.Cell, Bool, z => B.cell_asleep(z), cell, B.Smelt{a, b, c, p, t}, e)

# What it gives: the print stands with one more in that smelter.
def Fired(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +w: B.Work) -> Data:
  Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, more(item, fresh, did, out, g, coal, sand, made, steps, rest)), w)

law fire_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +item: M.Item
  for +t: B.Tick
  for +part: B.Part
  for +cell: B.Cell
  for +fresh: Bool
  for +did: Bool
  for +out: Nat
  for +g: Nat
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +steps: Nat
  for +rest: Nat
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{part} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{cell} : Maybe<&2, B.Cell>}
  for +go: M.Yes(Mo.taker(Some{part}, Some{cell}, dir, f, item))
  for +all: Pu.Stand(e, v, xs, w)
  Fired(e, v, xs, j, item, fresh, did, out, g, coal, sand, made, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{part}}, item, t, w))

def fresh_same(+x: Bool, +c: B.Cell, +e: {B.cell_asleep(c) == False{} : Bool}) -> {x == (x || B.cell_asleep(c)) : Bool}:
  %Equal.sym(Bool, B.cell_asleep(c), False{}, e) : {x == (x || _) : Bool}
  Equal.sym(Bool, x || False{}, x, Se.or_no(x))

# The landing in the words of the spot.
def burn_at(+w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +ts: M.Timing, +p: B.Part, +c: B.Cell, +coal: Nat, +sand: Nat, +made: Nat,
  +ep: {p == Sp.oven_part(ts, p) : B.Part}, +ec: {c == B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)} : B.Cell}, +ten: M.Both(T.Le(coal, 10n), T.Le(sand, 10n)),
  +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))) -> La.Burns(j, dir, f, Sp.oven_part(ts, p), item, coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), t, w):
  La.burns_is(j, dir, f, True{}, Cr.gain(ts), Cr.full(ts), Sp.near_of(p), item, coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), t, w, ten,
    Equal.trans(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), j), Some{c}, Some{B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}}, gc, Equal.cong(B.Cell, Maybe<&2, B.Cell>, z => Some{z}, c, B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}, ec)),
    (%ec : M.Yes(Mo.taker(Some{Sp.oven_part(ts, p)}, Some{_}, dir, f, item))
      %ep : M.Yes(Mo.taker(Some{_}, Some{c}, dir, f, item))
      go))

def oven_plain(+ts: M.Timing, +p: B.Part, +ep: {p == Sp.oven_part(ts, p) : B.Part}) -> M.Yes(Mo.plain(Some{p})):
  %Equal.sym(B.Part, p, Sp.oven_part(ts, p), ep) : M.Yes(Mo.plain(Some{_}))
  {==}

def fire_by(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat,
  +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +go: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>},
  +all: Pu.Stand(e, v, xs, w), +ep: {p == Sp.oven_part(Sp.r_t(S.h_r(e)), p) : B.Part}, +aw: {B.cell_asleep(c) == False{} : Bool},
  +fit: Sp.Melts(S.h_r(e), p, c, c0, fresh, did, coal, sand, made, steps, rest), +q: Sp.Queue(j, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w)),
  burn: La.Burns(j, dir, f, Sp.oven_part(Sp.r_t(S.h_r(e)), p), item, coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), t, w)) ->
    Fired(e, v, xs, j, item, fresh, did, out, g, coal, sand, made, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  (+ten, +land) = burn
  +d = {B.Smelt{La.more_coal(item, coal), La.more_sand(item, sand), made, Sp.clock_of(c), Sp.turn_of(c)} : B.Cell}
  +y = {more(item, fresh, did, out, g, coal, sand, made, steps, rest) : Sp.Spot}
  %Equal.sym(B.Part, p, Sp.oven_part(Sp.r_t(S.h_r(e)), p), ep) : Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, y), Mo.land(Mo.Door{Some{j}, dir, f, Some{_}}, item, t, w))
  %Equal.sym(B.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{Sp.oven_part(Sp.r_t(S.h_r(e)), p)}}, item, t, w), B.put(j, d, False{}, w), land) : Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, y), _)
  %aw : Pu.Stand(e, v, List.set(&2, Sp.Spot, xs, j, y), B.put(j, d, _, w))
  Se.stand_put(e, v, xs, w, j, p, c, c0, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}, y, d, get, gp, go, oven_plain(Sp.r_t(S.h_r(e)), p, ep), {==}, {==}, {==}, {==}, fresh_same(fresh, c, aw),
    melts_more(S.h_r(e), p, c, c0, item, fresh, did, coal, sand, made, steps, rest, ten, fit), q, all)

def fire_go(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +part: B.Part, +cell: B.Cell, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat,
  +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{c} : Maybe<&2, B.Cell>}, +go: {List.get(&2, B.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, B.Cell>},
  +tk: M.Yes(Mo.taker(Some{part}, Some{cell}, dir, f, item)), +sp: {p == part : B.Part}, +sc: {c == cell : B.Cell}, +all: Pu.Stand(e, v, xs, w),
  +fit: Sp.Melts(S.h_r(e), p, c, c0, fresh, did, coal, sand, made, steps, rest), +q: Sp.Queue(j, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))) ->
    Fired(e, v, xs, j, item, fresh, did, out, g, coal, sand, made, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{part}}, item, t, w)):
  %sp : Fired(e, v, xs, j, item, fresh, did, out, g, coal, sand, made, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{_}}, item, t, w))
  +ep = {melt_part(S.h_r(e), p, c, c0, fresh, did, coal, sand, made, steps, rest, fit) : {p == Sp.oven_part(Sp.r_t(S.h_r(e)), p) : B.Part}}
  +ec = {melt_cell(S.h_r(e), p, c, c0, fresh, did, coal, sand, made, steps, rest, fit) : {c == B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)} : B.Cell}}
  fire_by(e, v, xs, w, j, dir, f, item, t, p, c, c0, fresh, did, out, g, coal, sand, made, steps, rest, get, gp, go, all, ep, awake(coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), c, ec), fit, q,
    burn_at(w, j, dir, f, item, t, Sp.r_t(S.h_r(e)), p, c, coal, sand, made, ep, ec, melt_ten(S.h_r(e), p, c, c0, fresh, did, coal, sand, made, steps, rest, fit), gc,
      (%Equal.sym(B.Part, p, part, sp) : M.Yes(Mo.taker(Some{_}, Some{c}, dir, f, item))
        %Equal.sym(B.Cell, c, cell, sc) : M.Yes(Mo.taker(Some{part}, Some{_}, dir, f, item))
        tk)))

def fire_open(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +part: B.Part, +cell: B.Cell, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat,
  +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), j) == Some{part} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), j) == Some{cell} : Maybe<&2, B.Cell>},
  +tk: M.Yes(Mo.taker(Some{part}, Some{cell}, dir, f, item)), +all: Pu.Stand(e, v, xs, w),
  fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) ->
    Fired(e, v, xs, j, item, fresh, did, out, g, coal, sand, made, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{part}}, item, t, w)):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  (fit, q) = r4
  fire_go(e, v, xs, w, j, dir, f, item, t, part, cell, p, c, c0, fresh, did, out, g, coal, sand, made, steps, rest, get, g1, g2, g3, tk,
    Su.some_is(~B.Part, p, part, Equal.trans(Maybe<&2, B.Part>, Some{p}, List.get(&2, B.Part, S.h_parts(e), j), Some{part}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), j), Some{p}, g1), gp)),
    Su.some_is(~B.Cell, c, cell, Equal.trans(Maybe<&2, B.Cell>, Some{c}, List.get(&2, B.Cell, B.cells_of(w), j), Some{cell}, Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), j), Some{c}, g2), gc)), all, fit, q)

def fire_is(e, v, xs, w, j, dir, f, item, t, part, cell, fresh, did, out, g, coal, sand, made, steps, rest, get, gp, gc, go, all):
  fire_open(e, v, xs, w, j, dir, f, item, t, part, cell, fresh, did, out, g, coal, sand, made, steps, rest, get, gp, gc, go, all,
    found(e, v, xs, w, j, Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}, get, all))
