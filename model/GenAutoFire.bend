import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoRead.bend as Rd
import ./GenAutoLand.bend as La
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T

# An item that the maker needs goes into it.

def in_todo(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, w: G.Work, h: Pu.Stand(e, v, xs, w)) -> S.Blocks(e, xs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w)):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      (a, b) = h
      a

# Block j of a print that stands.
def found(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +j: Nat, +x: C.Spot, +get: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +h: Pu.Stand(e, v, xs, w)) ->
    Rd.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), j, j, x, S.h_parts(e), G.cells_of(w), S.h_olds(e)):
  Rd.good_get(S.h_parts(e), xs, G.cells_of(w), S.h_olds(e), j, S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), 0n, j, x, A.add_zero(j), S.b_good(e, xs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), in_todo(e, v, xs, w, h)), get)

# The maker with one more.
def more(+item: Nat, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat) -> C.Spot:
  C.Make{fresh, did, out, g, G.more_at(held, item), steps, rest}

# A maker that needs the item and has less than its cap of it stays within its room with one more. i: the first item.
law room_more:
  for held: +List<Nat>
  for ns: +List<Nat>
  for j: Nat
  for +i: Nat
  for +goal: Nat
  for +cap: Nat
  for +h: Sp.Room(held, ns, i, goal, cap)
  for +u: M.Yes(G.needed(G.nth0(ns, j)))
  for +l: T.Le(1n+G.nth0(held, j), cap)
  Sp.Room(G.more_at(held, j), ns, i, goal, cap)

def or_second(a: Bool, +b: Bool, +h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def below_cap(n: Nat, +a: Nat, +cap: Nat, +u: M.Yes(G.needed(n)), +l: T.Le(a, cap)) -> T.Le(a, Nat.mul(cap, M.ones(Nat.is_le(1n, n)))):
  match n:
    case 0n:
      Empty.absurd(T.Le(a, Nat.mul(cap, 0n)), M.clash(u))
    case 1n++m:
      %Equal.sym(Bool, Nat.is_le(0n, m), True{}, A.zero_le(m)) : T.Le(a, Nat.mul(cap, M.ones(_)))
      %Equal.sym(Nat, Nat.mul(cap, 1n), cap, A.mul_one(cap)) : T.Le(a, _)
      l

def room_more(held, ns, j, i, goal, cap, h, u, l):
  match held ns j:
    case Nil{} Nil{} +j:
      Unit{}
    case Con{+x, +r} Con{+n, +s} 0n:
      (or_second(Nat.is_eq(i, goal), Nat.is_le(1n+x, Nat.mul(cap, M.ones(Nat.is_le(1n, n)))), below_cap(n, 1n+x, cap, u, l)),
        M.snd(M.Yes(Nat.is_eq(i, goal) || Nat.is_le(x, Nat.mul(cap, M.ones(Nat.is_le(1n, n))))), Sp.Room(r, s, 1n+i, goal, cap), h))
    case Con{+x, +r} Con{+n, +s} 1n++k:
      (M.fst(M.Yes(Nat.is_eq(i, goal) || Nat.is_le(x, Nat.mul(cap, M.ones(Nat.is_le(1n, n))))), Sp.Room(r, s, 1n+i, goal, cap), h),
        room_more(r, s, k, 1n+i, goal, cap, M.snd(M.Yes(Nat.is_eq(i, goal) || Nat.is_le(x, Nat.mul(cap, M.ones(Nat.is_le(1n, n))))), Sp.Room(r, s, 1n+i, goal, cap), h), u, l))
    case Nil{} Con{+n, +s} +j:
      Empty.absurd(Sp.Room(G.more_at(Nil{}, j), n <> s, i, goal, cap), h)
    case Con{+x, +r} Nil{} +j:
      Empty.absurd(Sp.Room(G.more_at(x <> r, j), Nil{}, i, goal, cap), h)

# What a delivery shows: the maker needs the item and had less than its cap.
def Wants(+mk: G.Maker, +held: +List<Nat>, +item: Nat) -> Data:
  M.Both(M.Yes(G.needed(G.nth0(G.needs_of(mk), item))), T.Le(1n+G.nth0(held, item), G.cap_of(mk)))

def melts_more(+r: Sp.Rule, +part: G.Part, +cell: G.Cell, +c0: G.Cell, +item: Nat, +fresh: Bool, +did: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat,
  +wants: Wants(Sp.r_mk(r), held, item), h: Sp.Makes(r, part, cell, c0, fresh, did, held, steps, rest)) ->
    Sp.Makes(r, part, G.Craft{Sp.r_mk(r), G.more_at(held, item), Sp.clock_of(cell), Sp.turn_of(cell)}, c0, fresh, did, G.more_at(held, item), steps, rest):
  (u, l) = wants
  (a, x1) = h
  (b, x2) = x1
  (c, x3) = x2
  (a, ({==}, (room_more(held, G.needs_of(Sp.r_mk(r)), item, 0n, G.makes_of(Sp.r_mk(r)), G.cap_of(Sp.r_mk(r)), c, u, l), x3)))

def melt_cell(+r: Sp.Rule, +part: G.Part, +cell: G.Cell, +c0: G.Cell, +fresh: Bool, +did: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat, h: Sp.Makes(r, part, cell, c0, fresh, did, held, steps, rest)) -> {cell == G.Craft{Sp.r_mk(r), held, Sp.clock_of(cell), Sp.turn_of(cell)} : G.Cell}:
  (a, x1) = h
  (b, x2) = x1
  b

def melt_part(+r: Sp.Rule, +part: G.Part, +cell: G.Cell, +c0: G.Cell, +fresh: Bool, +did: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat, h: Sp.Makes(r, part, cell, c0, fresh, did, held, steps, rest)) -> {part == Sp.oven_part(Sp.r_t(r), Sp.r_mk(r), part) : G.Part}:
  (a, x1) = h
  a

def awake(+a: G.Maker, +b: +List<Nat>, +p: U32, +t: Nat, +cell: G.Cell, +e: {cell == G.Craft{a, b, p, t} : G.Cell}) -> {G.cell_asleep(cell) == False{} : Bool}:
  Equal.cong(G.Cell, Bool, z => G.cell_asleep(z), cell, G.Craft{a, b, p, t}, e)

# What it gives: the print stands with one more in that maker.
def Fired(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +w: G.Work) -> Data:
  Pu.Stand(e, v, List.set(&2, C.Spot, xs, j, more(item, fresh, did, out, g, held, steps, rest)), w)

law fire_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +j: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +item: Nat
  for +t: B.Tick
  for +part: G.Part
  for +cell: G.Cell
  for +fresh: Bool
  for +did: Bool
  for +out: Nat
  for +g: Nat
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +get: {List.get(&2, C.Spot, xs, j) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{part} : Maybe<&2, G.Part>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{cell} : Maybe<&2, G.Cell>}
  for +go: M.Yes(Mo.taker(Some{part}, Some{cell}, dir, f, item))
  for +all: Pu.Stand(e, v, xs, w)
  Fired(e, v, xs, j, item, fresh, did, out, g, held, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{part}}, item, t, w))

def fresh_same(+x: Bool, +c: G.Cell, +e: {G.cell_asleep(c) == False{} : Bool}) -> {x == (x || G.cell_asleep(c)) : Bool}:
  %Equal.sym(Bool, G.cell_asleep(c), False{}, e) : {x == (x || _) : Bool}
  Equal.sym(Bool, x || False{}, x, Se.or_no(x))

# The landing in the words of the spot.
def burn_at(+w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +ts: M.Timing, +mk: G.Maker, +p: G.Part, +c: G.Cell, +held: +List<Nat>,
  +ep: {p == Sp.oven_part(ts, mk, p) : G.Part}, +ec: {c == Sp.make_cell(mk, held, c) : G.Cell},
  +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))) -> La.Burns(j, dir, f, Sp.oven_part(ts, mk, p), item, mk, held, Sp.clock_of(c), Sp.turn_of(c), t, w):
  La.burns_is(j, dir, f, True{}, G.power_of(mk), Sp.gain(ts, mk), Sp.full(ts, mk), Sp.near_of(p), item, mk, held, Sp.clock_of(c), Sp.turn_of(c), t, w,
    Equal.trans(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(w), j), Some{c}, Some{Sp.make_cell(mk, held, c)}, gc, Equal.cong(G.Cell, Maybe<&2, G.Cell>, z => Some{z}, c, Sp.make_cell(mk, held, c), ec)),
    (%ec : M.Yes(Mo.taker(Some{Sp.oven_part(ts, mk, p)}, Some{_}, dir, f, item))
      %ep : M.Yes(Mo.taker(Some{_}, Some{c}, dir, f, item))
      go))

def oven_plain(+ts: M.Timing, +mk: G.Maker, +p: G.Part, +ep: {p == Sp.oven_part(ts, mk, p) : G.Part}) -> M.Yes(Mo.plain(Some{p})):
  %Equal.sym(G.Part, p, Sp.oven_part(ts, mk, p), ep) : M.Yes(Mo.plain(Some{_}))
  {==}

def fire_by(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat,
  +get: {List.get(&2, C.Spot, xs, j) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +go: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>},
  +all: Pu.Stand(e, v, xs, w), +ep: {p == Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p) : G.Part}, +aw: {G.cell_asleep(c) == False{} : Bool},
  +fit: Sp.Makes(S.h_r(e), p, c, c0, fresh, did, held, steps, rest), +q: Sp.Queue(j, C.Make{fresh, did, out, g, held, steps, rest}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w)),
  burn: La.Burns(j, dir, f, Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p), item, Sp.r_mk(S.h_r(e)), held, Sp.clock_of(c), Sp.turn_of(c), t, w)) ->
    Fired(e, v, xs, j, item, fresh, did, out, g, held, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  (+ten, +land) = burn
  +d = {G.Craft{Sp.r_mk(S.h_r(e)), G.more_at(held, item), Sp.clock_of(c), Sp.turn_of(c)} : G.Cell}
  +y = {more(item, fresh, did, out, g, held, steps, rest) : C.Spot}
  %Equal.sym(G.Part, p, Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p), ep) : Pu.Stand(e, v, List.set(&2, C.Spot, xs, j, y), Mo.land(Mo.Door{Some{j}, dir, f, Some{_}}, item, t, w))
  %Equal.sym(G.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p)}}, item, t, w), G.put(j, d, False{}, w), land) : Pu.Stand(e, v, List.set(&2, C.Spot, xs, j, y), _)
  %aw : Pu.Stand(e, v, List.set(&2, C.Spot, xs, j, y), G.put(j, d, _, w))
  Se.stand_put(e, v, xs, w, j, p, c, c0, C.Make{fresh, did, out, g, held, steps, rest}, y, d, get, gp, go, oven_plain(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p, ep), {==}, {==}, {==}, {==}, fresh_same(fresh, c, aw),
    melts_more(S.h_r(e), p, c, c0, item, fresh, did, held, steps, rest, ten, fit), q, all)

def fire_go(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +part: G.Part, +cell: G.Cell, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat,
  +get: {List.get(&2, C.Spot, xs, j) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +go: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>},
  +tk: M.Yes(Mo.taker(Some{part}, Some{cell}, dir, f, item)), +sp: {p == part : G.Part}, +sc: {c == cell : G.Cell}, +all: Pu.Stand(e, v, xs, w),
  +fit: Sp.Makes(S.h_r(e), p, c, c0, fresh, did, held, steps, rest), +q: Sp.Queue(j, C.Make{fresh, did, out, g, held, steps, rest}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))) ->
    Fired(e, v, xs, j, item, fresh, did, out, g, held, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{part}}, item, t, w)):
  %sp : Fired(e, v, xs, j, item, fresh, did, out, g, held, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{_}}, item, t, w))
  +ep = {melt_part(S.h_r(e), p, c, c0, fresh, did, held, steps, rest, fit) : {p == Sp.oven_part(Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p) : G.Part}}
  +ec = {melt_cell(S.h_r(e), p, c, c0, fresh, did, held, steps, rest, fit) : {c == G.Craft{Sp.r_mk(S.h_r(e)), held, Sp.clock_of(c), Sp.turn_of(c)} : G.Cell}}
  fire_by(e, v, xs, w, j, dir, f, item, t, p, c, c0, fresh, did, out, g, held, steps, rest, get, gp, go, all, ep, awake(Sp.r_mk(S.h_r(e)), held, Sp.clock_of(c), Sp.turn_of(c), c, ec), fit, q,
    burn_at(w, j, dir, f, item, t, Sp.r_t(S.h_r(e)), Sp.r_mk(S.h_r(e)), p, c, held, ep, ec, gc,
      (%Equal.sym(G.Part, p, part, sp) : M.Yes(Mo.taker(Some{_}, Some{c}, dir, f, item))
        %Equal.sym(G.Cell, c, cell, sc) : M.Yes(Mo.taker(Some{part}, Some{_}, dir, f, item))
        tk)))

def fire_open(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +part: G.Part, +cell: G.Cell, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat,
  +get: {List.get(&2, C.Spot, xs, j) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{part} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{cell} : Maybe<&2, G.Cell>},
  +tk: M.Yes(Mo.taker(Some{part}, Some{cell}, dir, f, item)), +all: Pu.Stand(e, v, xs, w),
  fo: Rd.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), j, j, C.Make{fresh, did, out, g, held, steps, rest}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) ->
    Fired(e, v, xs, j, item, fresh, did, out, g, held, steps, rest, Mo.land(Mo.Door{Some{j}, dir, f, Some{part}}, item, t, w)):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  (fit, q) = r4
  fire_go(e, v, xs, w, j, dir, f, item, t, part, cell, p, c, c0, fresh, did, out, g, held, steps, rest, get, g1, g2, g3, tk,
    Su.some_is(~G.Part, p, part, Equal.trans(Maybe<&2, G.Part>, Some{p}, List.get(&2, G.Part, S.h_parts(e), j), Some{part}, Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, S.h_parts(e), j), Some{p}, g1), gp)),
    Su.some_is(~G.Cell, c, cell, Equal.trans(Maybe<&2, G.Cell>, Some{c}, List.get(&2, G.Cell, G.cells_of(w), j), Some{cell}, Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(w), j), Some{c}, g2), gc)), all, fit, q)

def fire_is(e, v, xs, w, j, dir, f, item, t, part, cell, fresh, did, out, g, held, steps, rest, get, gp, gc, go, all):
  fire_open(e, v, xs, w, j, dir, f, item, t, part, cell, fresh, did, out, g, held, steps, rest, get, gp, gc, go, all,
    found(e, v, xs, w, j, C.Make{fresh, did, out, g, held, steps, rest}, get, all))
