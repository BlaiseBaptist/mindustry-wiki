import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Cycle.bend as C
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./GateBelt.bend as Gb
import ./GateDoor.bend as Gd
import ./GateStock.bend as St
import ./Law.bend as L
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Oven.bend as Ov
import ./Ports.bend as P
import ./Rate.bend as R
import ./Timing.bend as T

# The 4x3 print for two smelters (GatePrint.bend) runs and keeps running from 30/19
# to 2 silicon a second. Written by explore/gate/gen, along the print for three.
#
#     O N B B       smelters: 0 (A) bottom left, 1 (B) top middle
#     A A B B  <- K 2: conveyor north, sand; 3: underflow gate (G); 4: conveyor west (O)
#     A A C G K     6: titanium west, coal; 7, 8: empty conveyors behind 6 and 2; 9: sink
#         ^
# (The rows are drawn loosely: see GatePrint.two for the places.)

# ---- What it compiles to ----

def base_a() -> +List<B.Way>:
  [B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}]

def base_b() -> +List<B.Way>:
  [B.Way{0n, Game.South{}}, B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}]

# The neighbours of smelter k, in the order that luck gives.
def near(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(B.row_at(B.orders_of(l), k), ws)

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

def gate(+k: B.Valve, +near: B.Four) -> B.Part:
  B.Gate{k, None{}, near}

def belt(+s: U32, +r: Game.Rot, +to: Nat, +aligned: Bool) -> B.Part:
  B.Track{s, False{}, r, Some{to}, aligned}

def parts(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  [B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())},
   belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{},
   belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}]

def plant(+t: M.Timing, +l: B.Luck, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  Be.fed_plant(parts(t, l), Some{6n}, Game.West{}, 7n, coal, Some{2n}, Game.North{}, 8n, sand)

def new_smelt() -> B.Cell:
  B.Smelt{0n, 0n, 0n, 0, 0n}

def new_flips() -> B.Cell:
  B.Flips{False{}, False{}, False{}, False{}}

def new_belt() -> B.Cell:
  B.Belt{M.Empty{}, M.one(), 0n}

def new_state() -> B.State:
  B.State{[new_smelt(), new_smelt(), new_belt(), new_flips(), new_belt(), B.Still{}, new_belt(), new_belt(), new_belt(), B.Still{}],
    [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, False{}, False{}}

# ---- The state in the proof ----

# A smelter. left: the full steps before the last of its craft. seen: visited in
# this tick, did: 1 if it worked then.
type Pot is Data:
  Pot{coal: Nat, sand: Nat, made: Nat, prog: U32, turn: Nat, left: Nat, seen: Bool, did: Nat}

def p_coal(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      coal

def p_sand(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      sand

def p_made(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      made

def p_prog(x: Pot) -> U32:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      prog

def p_turn(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      turn

def p_left(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      left

def p_seen(x: Pot) -> Bool:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      seen

def p_did(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      did

# A belt and the deadlines of its items. room (of the outlet's belt only): what the last
# deadline is counted as, one less at each visit.
type Strip is Data:
  Strip{load: M.Load, low: U32, nap: Nat, due: Dr.Due, room: Nat}

def s_load(x: Strip) -> M.Load:
  match x:
    case Strip{load, low, nap, due, room}:
      load

def s_low(x: Strip) -> U32:
  match x:
    case Strip{load, low, nap, due, room}:
      low

def s_nap(x: Strip) -> Nat:
  match x:
    case Strip{load, low, nap, due, room}:
      nap

def s_due(x: Strip) -> Dr.Due:
  match x:
    case Strip{load, low, nap, due, room}:
      due

def s_room(x: Strip) -> Nat:
  match x:
    case Strip{load, low, nap, due, room}:
      room

# The print in a tick. a, b: smelters 0 and 1. coal, sand, out: belts 6, 2 and 4.
# v: belt 4 was visited.
type Z is Data:
  Z{a: Pot, b: Pot, f: B.Sides, coal: Strip, sand: Strip, out: Strip, n7: Nat, n8: Nat, done: +List<Nat>, sold: Nat, v: Bool}

def z_a(x: Z) -> Pot:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      a

def z_b(x: Z) -> Pot:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      b

def z_f(x: Z) -> B.Sides:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      f

def z_coal(x: Z) -> Strip:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      coal

def z_sand(x: Z) -> Strip:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      sand

def z_out(x: Z) -> Strip:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      out

def z_n7(x: Z) -> Nat:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      n7

def z_n8(x: Z) -> Nat:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      n8

def z_done(x: Z) -> +List<Nat>:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      done

def z_sold(x: Z) -> Nat:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      sold

def z_v(x: Z) -> Bool:
  match x:
    case Z{a, b, f, coal, sand, out, n7, n8, done, sold, v}:
      v

# What stays the same in a tick. m, owed: see GateStock.bend. ac, hc, as_, hs: its a and h for
# coal and sand. pa, pb: the progress at the start. o, g, sg, md: one belt, one gap, a side's gap, the
# middle.# lag: the ticks since the timer last fired. gg, qq, pp: GateBelt.bend's marks. y0, y1: some
# item of the sand's belt is no further than y0 before its visit, y1 after it.
type Env is Data:
  Env{t: M.Timing, l: B.Luck, k: B.Tick, m: Nat, owed: Nat, ac: Nat, hc: Nat, as_: Nat, hs: Nat, h0: Nat, pa: U32, pb: U32, o: U32, g: U32, v: Nat, u: Nat, lag: Nat, sg: U32, md: U32, gg: U32, qq: U32, pp: U32, y0: U32, y1: U32}

def e_t(x: Env) -> M.Timing:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      t

def e_l(x: Env) -> B.Luck:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      l

def e_k(x: Env) -> B.Tick:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      k

def e_m(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      m

def e_owed(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      owed

def e_ac(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      ac

def e_hc(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      hc

def e_as_(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      as_

def e_hs(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      hs

def e_h0(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      h0

def e_pa(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      pa

def e_pb(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      pb

def e_o(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      o

def e_g(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      g

def e_v(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      v

def e_u(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      u

def e_lag(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      lag

def e_sg(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      sg

def e_md(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      md

def e_gg(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      gg

def e_qq(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      qq

def e_pp(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      pp

def e_y0(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      y0

def e_y1(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, o, g, v, u, lag, sg, md, gg, qq, pp, y0, y1}:
      y1

def smelt(+p: Pot) -> B.Cell:
  B.Smelt{p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p)}

def flips(+f: B.Sides) -> B.Cell:
  B.Flips{B.bit(f, Game.East{}), B.bit(f, Game.North{}), B.bit(f, Game.West{}), B.bit(f, Game.South{})}

def belt_of(+s: Strip) -> B.Cell:
  B.Belt{s_load(s), s_low(s), s_nap(s)}

def bare(+n: Nat) -> B.Cell:
  B.Belt{M.Empty{}, M.one(), n}

def board(+a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat) -> +List<B.Cell>:
  [smelt(a), smelt(b), belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}]

def cells(+z: Z) -> +List<B.Cell>:
  board(z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), z_n8(z))

def work_at(+z: Z, +todo: +List<Nat>) -> B.Work:
  B.Work{cells(z), z_done(z), todo, z_sold(z), False{}, False{}}

def plan(+e: Env) -> +List<B.Part>:
  parts(e_t(e), e_l(e))

# ---- The facts ----

def works(+z: Z) -> Nat:
  Nat.add(p_did(z_a(z)), p_did(z_b(z)))

def seens(+z: Z) -> Nat:
  Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))

def lefts(+z: Z) -> Nat:
  Nat.add(p_left(z_a(z)), p_left(z_b(z)))

def items(+x: Nat, +y: Nat, +n: Nat) -> Nat:
  Nat.add(x, Nat.add(y, n))

# The work the print holds as coal, and as sand.
def coal_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))), lefts(z))

def sand_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))))), lefts(z))

# A smelter not yet seen stands as at the start; one seen made a full step or none.
def Shift(+t: M.Timing, seen: Bool, +did: Nat, +p0: U32, +p: U32) -> Data:
  match seen:
    case False{}:
      M.Both({did == 0n : Nat}, {p == p0 : U32})
    case True{}:
      St.OneOf(M.Both({did == 1n : Nat}, {p == T.pace(t, p0) : U32}), M.Both({did == 0n : Nat}, {p == p0 : U32}))

def PotOk(+t: M.Timing, +p0: U32, +p: Pot) -> Data:
  M.Both(T.Le(p_coal(p), 10n), M.Both(T.Le(p_sand(p), 10n), M.Both(Cr.Craft(t, p_left(p), p_prog(p)), Shift(t, p_seen(p), p_did(p), p0, p_prog(p)))))

def potok_coal(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> T.Le(p_coal(p), 10n):
  (x0, (x1, (x2, x3))) = all
  x0

def potok_sand(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> T.Le(p_sand(p), 10n):
  (x0, (x1, (x2, x3))) = all
  x1

def potok_craft(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> Cr.Craft(t, p_left(p), p_prog(p)):
  (x0, (x1, (x2, x3))) = all
  x2

def potok_shift(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> Shift(t, p_seen(p), p_did(p), p0, p_prog(p)):
  (x0, (x1, (x2, x3))) = all
  x3

# Every smelter seen so far worked, or the print is short of coal or of sand.
def Stall(+seen: Nat, +did: Nat, +cx: Nat, +sx: Nat) -> Data:
  St.OneOf(T.Le(seen, did), St.OneOf(T.Le(cx, 598n), T.Le(sx, 358n)))

# A belt's own facts. v, c, j: Drift.bend's.
def Lane(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip) -> Data:
  M.Both(Dr.Row(o, v, c, it, s_due(s), s_load(s)), M.Both(T.Le(Dr.rear(s_due(s)), 1n+Dr.roof(Dr.many(s_due(s)), j, c)), St.OneOf({Dr.many(s_due(s)) == 0n : Nat}, {s_nap(s) == 0n : Nat})))

def lane_row(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> Dr.Row(o, v, c, it, s_due(s), s_load(s)):
  (x0, (x1, x2)) = all
  x0

def lane_tall(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> T.Le(Dr.rear(s_due(s)), 1n+Dr.roof(Dr.many(s_due(s)), j, c)):
  (x0, (x1, x2)) = all
  x1

def lane_nap(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> St.OneOf({Dr.many(s_due(s)) == 0n : Nat}, {s_nap(s) == 0n : Nat}):
  (x0, (x1, x2)) = all
  x2

# An inlet's belt: seen by this tick, or still to be seen. a, h, y, d: GateStock.bend's.
def Drawing(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Strip, +ahead: Nat) -> Data:
  St.OneOf(M.Both(St.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s))), {s_low(s) == Dr.lowest(s_load(s)) : U32}),
    M.Both(St.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 1n+d, Dr.rear(s_due(s))), T.Le(1n, ahead)))

# The sand's belt is empty, or some item is near its start.
def Age(+y0: U32, +y1: U32, +s: Strip, +ahead: Nat) -> Data:
  St.OneOf({Dr.many(s_due(s)) == 0n : Nat}, St.OneOf(M.Both(Gb.Young(y1, s_load(s)), {ahead == 0n : Nat}), M.Both(Gb.Young(y0, s_load(s)), T.Le(1n, ahead))))

# Smelter 0 has nothing to bring silicon onto the sand's belt with, or that belt is shut to it.
def Seal(+p: Pot, +s: Strip) -> Data:
  St.OneOf(T.Le(Nat.add(p_sand(p), p_made(p)), 0n), M.Both(T.Le(1n, Dr.many(s_due(s))), {M.open(s_low(s), True{}) == False{} : Bool}))

# The outlet's belt. held: what the silicon waiting for it weighs, spare: what the crafts leave.
def Outlet(+s: Strip, +v: Bool, +held: Nat, +spare: Nat, +ahead: Nat, +past: Nat) -> Data:
  M.Both(T.Le(Dr.rear(s_due(s)), s_room(s)), M.Both(St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(s))), T.Le(9n, s_room(s))), {M.open(s_low(s), True{}) == True{} : Bool}), M.Both(T.Le(Nat.add(Nat.mul(3n, s_room(s)), Nat.add(held, Nat.mul(3n, M.ones(v)))), Nat.add(spare, 24n)), M.Both(T.Le(past, M.ones(v)), St.OneOf({v == False{} : Bool}, St.OneOf({ahead == 0n : Nat}, T.Le(10n, s_room(s))))))))

def outlet_fit(+s: Strip, +v: Bool, +held: Nat, +spare: Nat, +ahead: Nat, +past: Nat, all: Outlet(s, v, held, spare, ahead, past)) -> T.Le(Dr.rear(s_due(s)), s_room(s)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x0

def outlet_low(+s: Strip, +v: Bool, +held: Nat, +spare: Nat, +ahead: Nat, +past: Nat, all: Outlet(s, v, held, spare, ahead, past)) -> St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(s))), T.Le(9n, s_room(s))), {M.open(s_low(s), True{}) == True{} : Bool}):
  (x0, (x1, (x2, (x3, x4)))) = all
  x1

def outlet_pot(+s: Strip, +v: Bool, +held: Nat, +spare: Nat, +ahead: Nat, +past: Nat, all: Outlet(s, v, held, spare, ahead, past)) -> T.Le(Nat.add(Nat.mul(3n, s_room(s)), Nat.add(held, Nat.mul(3n, M.ones(v)))), Nat.add(spare, 24n)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x2

def outlet_past(+s: Strip, +v: Bool, +held: Nat, +spare: Nat, +ahead: Nat, +past: Nat, all: Outlet(s, v, held, spare, ahead, past)) -> T.Le(past, M.ones(v)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x3

def outlet_once(+s: Strip, +v: Bool, +held: Nat, +spare: Nat, +ahead: Nat, +past: Nat, all: Outlet(s, v, held, spare, ahead, past)) -> St.OneOf({v == False{} : Bool}, St.OneOf({ahead == 0n : Nat}, T.Le(10n, s_room(s)))):
  (x0, (x1, (x2, (x3, x4)))) = all
  x4

# Silicon waits in a smelter only while the outlet's belt has a while to go. On a tick of
# the timer this starts anew.
def Wait(fire: Bool, seen: Bool, +made: Nat, +v: Bool, +lag: Nat, +room: Nat) -> Data:
  match fire seen:
    case True{} True{}:
      St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(room, M.ones(v))))
    case _ _:
      St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(room, Nat.add(M.ones(v), lag))))

def silicon(+z: Z) -> Nat:
  Nat.add(Nat.add(p_made(z_a(z)), p_made(z_b(z))), Nat.add(Dr.many(s_due(z_out(z))), z_sold(z)))

# Under Nominal: no work is lost.
def Kept(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 78n))

def known(k: Nat) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n:
      True{}
    case 2n:
      True{}
    case 3n:
      False{}
    case 4n:
      True{}
    case 5n:
      False{}
    case 6n:
      True{}
    case 7n:
      True{}
    case 8n:
      True{}
    case 9n:
      True{}
    case o:
      False{}

def nods(+n: Nat) -> Nat:
  M.ones(Nat.is_eq(n, 60n))

def dozing(+z: Z) -> Nat:
  Nat.add(nods(s_nap(z_coal(z))), Nat.add(nods(s_nap(z_sand(z))), Nat.add(nods(s_nap(z_out(z))), Nat.add(nods(z_n7(z)), nods(z_n8(z))))))

# The update list: every smelter once, every belt listed or asleep, n visits enough.
def Ord(+n: Nat, +z: Z, +todo: +List<Nat>) -> Data:
  M.Both({Or.tally(z_done(z), 0n) == M.ones(p_seen(z_a(z))) : Nat}, M.Both({Nat.add(Or.tally(todo, 0n), M.ones(p_seen(z_a(z)))) == 1n : Nat}, M.Both({Or.tally(z_done(z), 1n) == M.ones(p_seen(z_b(z))) : Nat}, M.Both({Nat.add(Or.tally(todo, 1n), M.ones(p_seen(z_b(z)))) == 1n : Nat}, M.Both(T.Le(1n, Nat.add(Or.tally(todo, 6n), Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z)))))), M.Both(T.Le(Nat.add(Or.tally(todo, 6n), Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))), 1n), M.Both(T.Le(1n, Nat.add(Or.tally(todo, 2n), Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z)))))), M.Both(T.Le(Nat.add(Or.tally(todo, 2n), Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))), 1n), M.Both(T.Le(1n, Nat.add(Or.tally(todo, 4n), Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z)))))), M.Both(T.Le(Nat.add(Or.tally(todo, 4n), Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))), 1n), M.Both(Or.All(~known, todo), M.Both(Or.All(~known, z_done(z)), M.Both(T.Le(Nat.add(M.len(todo), Nat.add(M.len(z_done(z)), dozing(z))), 8n), T.Le(Nat.add(dozing(z), Nat.mul(2n, M.len(todo))), n))))))))))))))

def ord_da(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Or.tally(z_done(z), 0n) == M.ones(p_seen(z_a(z))) : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x0

def ord_qa(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Nat.add(Or.tally(todo, 0n), M.ones(p_seen(z_a(z)))) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x1

def ord_db(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Or.tally(z_done(z), 1n) == M.ones(p_seen(z_b(z))) : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x2

def ord_qb(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Nat.add(Or.tally(todo, 1n), M.ones(p_seen(z_b(z)))) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x3

def ord_in_coal(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(1n, Nat.add(Or.tally(todo, 6n), Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z)))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x4

def ord_up_coal(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(Nat.add(Or.tally(todo, 6n), Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))), 1n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x5

def ord_in_sand(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(1n, Nat.add(Or.tally(todo, 2n), Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z)))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x6

def ord_up_sand(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(Nat.add(Or.tally(todo, 2n), Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))), 1n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x7

def ord_in_out(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(1n, Nat.add(Or.tally(todo, 4n), Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z)))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x8

def ord_up_out(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(Nat.add(Or.tally(todo, 4n), Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))), 1n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x9

def ord_todo(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> Or.All(~known, todo):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x10

def ord_done(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> Or.All(~known, z_done(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x11

def ord_len(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(Nat.add(M.len(todo), Nat.add(M.len(z_done(z)), dozing(z))), 8n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x12

def ord_fuel(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(Nat.add(dozing(z), Nat.mul(2n, M.len(todo))), n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x13

# All that holds before every visit of a tick, with n visits enough for the rest.
def Facts(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>) -> Data:
  M.Both(PotOk(e_t(e), e_pa(e), z_a(z)), M.Both(PotOk(e_t(e), e_pb(e), z_b(z)), M.Both(Stall(seens(z), works(z), coal_x(z), sand_x(z)), M.Both(St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(z), 598n)), M.Both(Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z)), M.Both(Lane(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z)), M.Both(Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z)), M.Both(Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), 7n, z_coal(z), Or.tally(todo, 6n)), M.Both(Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), 17n, z_sand(z), Or.tally(todo, 2n)), M.Both(Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_coal(z))), M.Both(Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_sand(z))), M.Both(Age(e_y0(e), e_y1(e), z_sand(z), Or.tally(todo, 2n)), M.Both(Seal(z_a(z), z_sand(z)), M.Both(Outlet(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(todo, 4n), Or.tally(z_done(z), 4n)), M.Both(Wait(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z))), M.Both(Wait(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z))), M.Both(Kept(e_t(e), e_h0(e), works(z), lefts(z), silicon(z)), Ord(n, z, todo))))))))))))))))))

def facts_a(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> PotOk(e_t(e), e_pa(e), z_a(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x0

def facts_b(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> PotOk(e_t(e), e_pb(e), z_b(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x1

def facts_stall(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Stall(seens(z), works(z), coal_x(z), sand_x(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x2

def facts_warm(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(z), 598n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x3

def facts_coal(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x4

def facts_sand(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x5

def facts_out(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x6

def facts_ci(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), 7n, z_coal(z), Or.tally(todo, 6n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x7

def facts_si(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), 17n, z_sand(z), Or.tally(todo, 2n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x8

def facts_gc(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_coal(z))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x9

def facts_gs(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_sand(z))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x10

def facts_age(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Age(e_y0(e), e_y1(e), z_sand(z), Or.tally(todo, 2n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x11

def facts_seal(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Seal(z_a(z), z_sand(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x12

def facts_o4(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Outlet(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(todo, 4n), Or.tally(z_done(z), 4n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x13

def facts_ta(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Wait(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x14

def facts_tb(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Wait(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x15

def facts_kept(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Kept(e_t(e), e_h0(e), works(z), lefts(z), silicon(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x16

def facts_ord(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Ord(n, z, todo):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x17

# The two speeds of belt, the timer's wait, the gaps, and the steps of the sand.
def Gear(+e: Env) -> Data:
  M.Both(Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n), M.Both(Dr.Wide(e_o(e), e_v(e), 5n, 12n), M.Both(Dr.Speed(e_o(e), e_g(e), 18790482, e_u(e), 12n), M.Both(Dr.Wide(e_o(e), e_u(e), 12n, 28n), M.Both(T.Le(e_lag(e), 5n), M.Both(Gb.Marks(e_o(e), e_g(e), e_gg(e), e_qq(e), e_pp(e)), M.Both({M.side_gap() == e_sg(e) : U32}, M.Both(T.Le(Nat.add(1n+T.val(e_sg(e)), Nat.mul(8n, e_u(e))), T.val(e_o(e))), M.Both(M.Both({M.entry(True{}) == e_md(e) : U32}, Dr.Near(e_o(e), e_md(e), Nat.mul(16n, e_u(e)))), M.Both(Gb.Step(e_y0(e), 18790482, e_y1(e)), T.Below(e_y1(e), M.side_gap())))))))))))

def gear_fast(+e: Env, all: Gear(e)) -> Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x0

def gear_wide(+e: Env, all: Gear(e)) -> Dr.Wide(e_o(e), e_v(e), 5n, 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x1

def gear_slow(+e: Env, all: Gear(e)) -> Dr.Speed(e_o(e), e_g(e), 18790482, e_u(e), 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x2

def gear_broad(+e: Env, all: Gear(e)) -> Dr.Wide(e_o(e), e_u(e), 12n, 28n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x3

def gear_lag(+e: Env, all: Gear(e)) -> T.Le(e_lag(e), 5n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x4

def gear_marks(+e: Env, all: Gear(e)) -> Gb.Marks(e_o(e), e_g(e), e_gg(e), e_qq(e), e_pp(e)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x5

def gear_side(+e: Env, all: Gear(e)) -> {M.side_gap() == e_sg(e) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x6

def gear_far(+e: Env, all: Gear(e)) -> T.Le(Nat.add(1n+T.val(e_sg(e)), Nat.mul(8n, e_u(e))), T.val(e_o(e))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x7

def gear_mid(+e: Env, all: Gear(e)) -> M.Both({M.entry(True{}) == e_md(e) : U32}, Dr.Near(e_o(e), e_md(e), Nat.mul(16n, e_u(e)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x8

def gear_step(+e: Env, all: Gear(e)) -> Gb.Step(e_y0(e), 18790482, e_y1(e)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x9

def gear_shy(+e: Env, all: Gear(e)) -> T.Below(e_y1(e), M.side_gap()):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, x10)))))))))) = all
  x10

def Holds(+e: Env, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Z, +z => Sigma<&2, &2, +List<Nat>, +todo => M.Both({w == work_at(z, todo) : B.Work}, M.Both(Gear(e), Facts(e, n, z, todo)))>>


# ---- Flip bits ----

def Peeled(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, +ds: +List<B.Cell>) -> Type:
  &d:B.Cell -> &es:+List<B.Cell> -> ({ds == Con{d, es} : +List<B.Cell>} & M.Both(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es)))

def peel(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, ds: +List<B.Cell>, +a: Mo.Flipped(Con{p, ps}, Con{c, cs}, ds)) -> Peeled(p, ps, c, cs, ds):
  match ds:
    case Nil{}:
      Empty.absurd(Peeled(p, ps, c, cs, Nil{}), a)
    case Con{+d, +es}:
      (d, (es, ({==}, (M.fst(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es), a), M.snd(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es), a)))))

def cons_is(+ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {c == d : B.Cell}, +j: {es == cs : +List<B.Cell>}) ->
    {ds == Con{c, cs} : +List<B.Cell>}:
  %j : {ds == Con{c, _} : +List<B.Cell>}
  %Equal.sym(B.Cell, c, d, i) : {ds == Con{_, es} : +List<B.Cell>}
  h

def GateBits(+d: B.Cell) -> Data:
  Sigma<&2, &2, B.Sides, +f => {flips(f) == d : B.Cell}>

def gate_bits(+k: B.Valve, +n: B.Four, d: B.Cell, +s: Mo.Sound(Some{gate(k, n)}, Some{d})) -> GateBits(d):
  match d:
    case B.Flips{+e, +n1, +w, +s1}:
      (B.Sides{e, n1, w, s1}, {==})
    case B.Belt{+y0, +y1, +y2}:
      Empty.absurd(GateBits(B.Belt{y0, y1, y2}), s)
    case B.Smelt{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(GateBits(B.Smelt{y0, y1, y2, y3, y4}), s)
    case B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}:
      Empty.absurd(GateBits(B.Held{y0, y1, y2, y3, y4, y5, y6}), s)
    case B.Lanes{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(GateBits(B.Lanes{y0, y1, y2, y3, y4}), s)
    case B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}:
      Empty.absurd(GateBits(B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}), s)
    case B.Lift{+y0, +y1, +y2}:
      Empty.absurd(GateBits(B.Lift{y0, y1, y2}), s)
    case B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}:
      Empty.absurd(GateBits(B.Tray{y0, y1, y2, y3, y4, y5}), s)
    case B.Still{}:
      Empty.absurd(GateBits(B.Still{}), s)

def Turned(+a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Sides, +g => {ds == board(a, b, g, k, c, o, n7, n8) : +List<B.Cell>}>

def join_9(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {B.Still{} == d : B.Cell},
  x: {es == [] : +List<B.Cell>}) ->
    {ds == [B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, B.Still{}, [], h, i, j)

def open_9(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(B.Sink{}, [], B.Still{}, [], ds)) ->
    {ds == [B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Sink{}, B.Still{}, d), Mo.Flipped([], [], es), w) : Mo.Alike(B.Sink{}, B.Still{}, d)}
  +rest = {M.snd(Mo.Alike(B.Sink{}, B.Still{}, d), Mo.Flipped([], [], es), w) : Mo.Flipped([], [], es)}
  join_9(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, one, Equal.sym(+List<B.Cell>, Nil{}, es, rest))

def turned_9(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Sink{}], [B.Still{}], ds)) ->
    {ds == [B.Still{}] : +List<B.Cell>}:
  open_9(t, l, a, b, f, k, c, o, n7, n8, ds, peel(B.Sink{}, [], B.Still{}, [], ds, fl))

def join_8(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {bare(n8) == d : B.Cell},
  x: {es == [B.Still{}] : +List<B.Cell>}) ->
    {ds == [bare(n8), B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, bare(n8), [B.Still{}], h, i, j)

def open_8(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(belt(slow(), Game.North{}, 2n, True{}), [B.Sink{}], bare(n8), [B.Still{}], ds)) ->
    {ds == [bare(n8), B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(slow(), Game.North{}, 2n, True{}), bare(n8), d), Mo.Flipped([B.Sink{}], [B.Still{}], es), w) : Mo.Alike(belt(slow(), Game.North{}, 2n, True{}), bare(n8), d)}
  +rest = {M.snd(Mo.Alike(belt(slow(), Game.North{}, 2n, True{}), bare(n8), d), Mo.Flipped([B.Sink{}], [B.Still{}], es), w) : Mo.Flipped([B.Sink{}], [B.Still{}], es)}
  join_8(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, one, turned_9(t, l, a, b, f, k, c, o, n7, n8, es, rest))

def turned_8(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [bare(n8), B.Still{}], ds)) ->
    {ds == [bare(n8), B.Still{}] : +List<B.Cell>}:
  open_8(t, l, a, b, f, k, c, o, n7, n8, ds, peel(belt(slow(), Game.North{}, 2n, True{}), [B.Sink{}], bare(n8), [B.Still{}], ds, fl))

def join_7(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {bare(n7) == d : B.Cell},
  x: {es == [bare(n8), B.Still{}] : +List<B.Cell>}) ->
    {ds == [bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, bare(n7), [bare(n8), B.Still{}], h, i, j)

def open_7(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(belt(slow(), Game.West{}, 6n, True{}), [belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], bare(n7), [bare(n8), B.Still{}], ds)) ->
    {ds == [bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(slow(), Game.West{}, 6n, True{}), bare(n7), d), Mo.Flipped([belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [bare(n8), B.Still{}], es), w) : Mo.Alike(belt(slow(), Game.West{}, 6n, True{}), bare(n7), d)}
  +rest = {M.snd(Mo.Alike(belt(slow(), Game.West{}, 6n, True{}), bare(n7), d), Mo.Flipped([belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [bare(n8), B.Still{}], es), w) : Mo.Flipped([belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [bare(n8), B.Still{}], es)}
  join_7(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, one, turned_8(t, l, a, b, f, k, c, o, n7, n8, es, rest))

def turned_7(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [bare(n7), bare(n8), B.Still{}], ds)) ->
    {ds == [bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  open_7(t, l, a, b, f, k, c, o, n7, n8, ds, peel(belt(slow(), Game.West{}, 6n, True{}), [belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], bare(n7), [bare(n8), B.Still{}], ds, fl))

def join_6(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {belt_of(k) == d : B.Cell},
  x: {es == [bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}) ->
    {ds == [belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, belt_of(k), [bare(n7), bare(n8), B.Still{}], h, i, j)

def open_6(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(belt(fast(), Game.West{}, 3n, False{}), [belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], belt_of(k), [bare(n7), bare(n8), B.Still{}], ds)) ->
    {ds == [belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(fast(), Game.West{}, 3n, False{}), belt_of(k), d), Mo.Flipped([belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [bare(n7), bare(n8), B.Still{}], es), w) : Mo.Alike(belt(fast(), Game.West{}, 3n, False{}), belt_of(k), d)}
  +rest = {M.snd(Mo.Alike(belt(fast(), Game.West{}, 3n, False{}), belt_of(k), d), Mo.Flipped([belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [bare(n7), bare(n8), B.Still{}], es), w) : Mo.Flipped([belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [bare(n7), bare(n8), B.Still{}], es)}
  join_6(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, one, turned_7(t, l, a, b, f, k, c, o, n7, n8, es, rest))

def turned_6(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    {ds == [belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  open_6(t, l, a, b, f, k, c, o, n7, n8, ds, peel(belt(fast(), Game.West{}, 3n, False{}), [belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], belt_of(k), [bare(n7), bare(n8), B.Still{}], ds, fl))

def join_5(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {B.Still{} == d : B.Cell},
  x: {es == [belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}) ->
    {ds == [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, B.Still{}, [belt_of(k), bare(n7), bare(n8), B.Still{}], h, i, j)

def open_5(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(B.Fixed{}, [belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], B.Still{}, [belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    {ds == [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Fixed{}, B.Still{}, d), Mo.Flipped([belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Alike(B.Fixed{}, B.Still{}, d)}
  +rest = {M.snd(Mo.Alike(B.Fixed{}, B.Still{}, d), Mo.Flipped([belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Flipped([belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(k), bare(n7), bare(n8), B.Still{}], es)}
  join_5(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, one, turned_6(t, l, a, b, f, k, c, o, n7, n8, es, rest))

def turned_5(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    {ds == [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  open_5(t, l, a, b, f, k, c, o, n7, n8, ds, peel(B.Fixed{}, [belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], B.Still{}, [belt_of(k), bare(n7), bare(n8), B.Still{}], ds, fl))

def join_4(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {belt_of(o) == d : B.Cell},
  x: {es == [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}) ->
    {ds == [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, belt_of(o), [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], h, i, j)

def open_4(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(belt(slow(), Game.West{}, 9n, False{}), [B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], belt_of(o), [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    {ds == [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(slow(), Game.West{}, 9n, False{}), belt_of(o), d), Mo.Flipped([B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Alike(belt(slow(), Game.West{}, 9n, False{}), belt_of(o), d)}
  +rest = {M.snd(Mo.Alike(belt(slow(), Game.West{}, 9n, False{}), belt_of(o), d), Mo.Flipped([B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Flipped([B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es)}
  join_4(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, one, turned_5(t, l, a, b, f, k, c, o, n7, n8, es, rest))

def turned_4(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    {ds == [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}:
  open_4(t, l, a, b, f, k, c, o, n7, n8, ds, peel(belt(slow(), Game.West{}, 9n, False{}), [B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], belt_of(o), [B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds, fl))

def join_3(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +q: B.Sides, +i: {flips(q) == d : B.Cell},
  x: {es == [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  +j = x
  (q, cons_is(ds, d, es, flips(q), [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], h, i, j))

def bits_3(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, gb: GateBits(d),
  x: {es == [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  (+q, i0) = gb
  +i = i0
  join_3(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, q, i, x)

def open_3(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), [belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], flips(f), [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), flips(f), d), Mo.Flipped([belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Alike(gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), flips(f), d)}
  +rest = {M.snd(Mo.Alike(gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), flips(f), d), Mo.Flipped([belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Flipped([belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es)}
  bits_3(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, gate_bits(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}, d, M.snd(Mo.Sound(Some{gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}})}, Some{flips(f)}), Mo.Sound(Some{gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}})}, Some{d}), one)), turned_4(t, l, a, b, f, k, c, o, n7, n8, es, rest))

def turned_3(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  open_3(t, l, a, b, f, k, c, o, n7, n8, ds, peel(gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), [belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], flips(f), [belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds, fl))

def join_2(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {belt_of(c) == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g => {es == [flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  (+g, j0) = x
  +j = j0
  (g, cons_is(ds, d, es, belt_of(c), [flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], h, i, j))

def open_2(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(belt(slow(), Game.North{}, 3n, False{}), [gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], belt_of(c), [flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(slow(), Game.North{}, 3n, False{}), belt_of(c), d), Mo.Flipped([gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Alike(belt(slow(), Game.North{}, 3n, False{}), belt_of(c), d)}
  +rest = {M.snd(Mo.Alike(belt(slow(), Game.North{}, 3n, False{}), belt_of(c), d), Mo.Flipped([gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Flipped([gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es)}
  join_2(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, one, turned_3(t, l, a, b, f, k, c, o, n7, n8, es, rest))

def turned_2(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  open_2(t, l, a, b, f, k, c, o, n7, n8, ds, peel(belt(slow(), Game.North{}, 3n, False{}), [gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], belt_of(c), [flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds, fl))

def join_1(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {smelt(b) == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g => {es == [belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [smelt(b), belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  (+g, j0) = x
  +j = j0
  (g, cons_is(ds, d, es, smelt(b), [belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], h, i, j))

def open_1(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, [belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], smelt(b), [belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [smelt(b), belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, smelt(b), d), Mo.Flipped([belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, smelt(b), d)}
  +rest = {M.snd(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, smelt(b), d), Mo.Flipped([belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Flipped([belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es)}
  join_1(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, one, turned_2(t, l, a, b, f, k, c, o, n7, n8, es, rest))

def turned_1(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [smelt(b), belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [smelt(b), belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  open_1(t, l, a, b, f, k, c, o, n7, n8, ds, peel(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, [belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], smelt(b), [belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds, fl))

def join_0(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {smelt(a) == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g => {es == [smelt(b), belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [smelt(a), smelt(b), belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  (+g, j0) = x
  +j = j0
  (g, cons_is(ds, d, es, smelt(a), [smelt(b), belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], h, i, j))

def open_0(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, x: Peeled(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, [B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], smelt(a), [smelt(b), belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [smelt(a), smelt(b), belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, smelt(a), d), Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [smelt(b), belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, smelt(a), d)}
  +rest = {M.snd(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, smelt(a), d), Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [smelt(b), belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es), w) : Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [smelt(b), belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], es)}
  join_0(t, l, a, b, f, k, c, o, n7, n8, ds, d, es, h, one, turned_1(t, l, a, b, f, k, c, o, n7, n8, es, rest))

def turned_0(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], [smelt(a), smelt(b), belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g => {ds == [smelt(a), smelt(b), belt_of(c), flips(g), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}] : +List<B.Cell>}>:
  open_0(t, l, a, b, f, k, c, o, n7, n8, ds, peel(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, [B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}, belt(slow(), Game.North{}, 3n, False{}), gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}), belt(slow(), Game.West{}, 9n, False{}), B.Fixed{}, belt(fast(), Game.West{}, 3n, False{}), belt(slow(), Game.West{}, 6n, True{}), belt(slow(), Game.North{}, 2n, True{}), B.Sink{}], smelt(a), [smelt(b), belt_of(c), flips(f), belt_of(o), B.Still{}, belt_of(k), bare(n7), bare(n8), B.Still{}], ds, fl))

# Other flip bits, and the same print.
def turned(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped(parts(t, l), board(a, b, f, k, c, o, n7, n8), ds)) -> Turned(a, b, f, k, c, o, n7, n8, ds):
  turned_0(t, l, a, b, f, k, c, o, n7, n8, ds, fl)

# ---- A visit to an inlet's belt ----

# A visit: the print before it, and what is left to visit then.
type Here is Data:
  Here{e: Env, z: Z, rest: +List<Nat>}

def h_e(x: Here) -> Env:
  match x:
    case Here{e, z, rest}:
      e

def h_z(x: Here) -> Z:
  match x:
    case Here{e, z, rest}:
      z

def h_rest(x: Here) -> +List<Nat>:
  match x:
    case Here{e, z, rest}:
      rest

def yes_room(b: Bool, +c: B.Cell, h: {B.taken(B.guard(b, c)) == True{} : Bool}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(h))

def ten_more(+x: Nat, +h: {Nat.is_lt(x, 10n) == True{} : Bool}) -> T.Le(1n+x, 10n):
  A.succ_le_of_lt(x, 10n, h)

def coal_to(+p: Pot, +x: Nat) -> Pot:
  Pot{x, p_sand(p), p_made(p), p_prog(p), p_turn(p), p_left(p), p_seen(p), p_did(p)}

def coal_all(+z: Z) -> Nat:
  items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))

def coal_board(+h: Here, +x: Nat, +y: Nat, +g: B.Sides) -> +List<B.Cell>:
  board(coal_to(z_a(h_z(h)), x), coal_to(z_b(h_z(h)), y), g, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h)))

def coal_work(+h: Here, +x: Nat, +y: Nat, +g: B.Sides) -> B.Work:
  B.Work{coal_board(h, x, y, g), z_done(h_z(h)), h_rest(h), z_sold(h_z(h)), False{}, False{}}

# n of the belt's items are still on it, the others are in the smelters.
def CoalSum(+h: Here, +n: Nat, +x: Nat, +y: Nat) -> Data:
  M.Both(T.Le(x, 10n), M.Both(T.Le(y, 10n), M.Both(T.Le(coal_all(h_z(h)), items(x, y, n)), T.Le(items(x, y, n), coal_all(h_z(h))))))

def coalsum_a(+h: Here, +n: Nat, +x: Nat, +y: Nat, all: CoalSum(h, n, x, y)) -> T.Le(x, 10n):
  (x0, (x1, (x2, x3))) = all
  x0

def coalsum_b(+h: Here, +n: Nat, +x: Nat, +y: Nat, all: CoalSum(h, n, x, y)) -> T.Le(y, 10n):
  (x0, (x1, (x2, x3))) = all
  x1

def coalsum_up(+h: Here, +n: Nat, +x: Nat, +y: Nat, all: CoalSum(h, n, x, y)) -> T.Le(coal_all(h_z(h)), items(x, y, n)):
  (x0, (x1, (x2, x3))) = all
  x2

def coalsum_down(+h: Here, +n: Nat, +x: Nat, +y: Nat, all: CoalSum(h, n, x, y)) -> T.Le(items(x, y, n), coal_all(h_z(h))):
  (x0, (x1, (x2, x3))) = all
  x3

def CoalOut(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +x => Sigma<&2, &2, Nat, +y => Sigma<&2, &2, B.Sides, +g => M.Both({w == coal_work(h, x, y, g) : B.Work}, CoalSum(h, n, x, y))>>>

def coal_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{plan(h_e(y)), e_k(h_e(y)), 6n, Some{3n}, Game.West{}, M.Coal{}}

def coal_in_a(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: CoalSum(h, 1n+n, x, y), +tk: {B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(h_z(h)), 1n+x)))) == True{} : Bool}) ->
    CoalOut(h, n, B.stored(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(h_z(h)), 1n+x))), False{}, Some{0n}, coal_work(h, x, y, g))):
  +e = {yes_room(Nat.is_lt(x, 10n), smelt(coal_to(z_a(h_z(h)), 1n+x)), tk) : {Nat.is_lt(x, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(x, 10n), True{}, e) : CoalOut(h, n, B.stored(B.guard(_, smelt(coal_to(z_a(h_z(h)), 1n+x))), False{}, Some{0n}, coal_work(h, x, y, g)))
  (1n+x, (y, (g, ({==}, (ten_more(x, e), (coalsum_b(h, 1n+n, x, y, s), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}], [p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), Dr.many(s_due(z_coal(h_z(h)))), x, y, n], (coalsum_up(h, 1n+n, x, y, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}], [x, y, n, p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), Dr.many(s_due(z_coal(h_z(h))))], (coalsum_down(h, 1n+n, x, y, s), Unit{}), {==}))))))))

def coal_in_b(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: CoalSum(h, 1n+n, x, y), +tk: {B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(h_z(h)), 1n+y)))) == True{} : Bool}) ->
    CoalOut(h, n, B.stored(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(h_z(h)), 1n+y))), False{}, Some{1n}, coal_work(h, x, y, g))):
  +e = {yes_room(Nat.is_lt(y, 10n), smelt(coal_to(z_b(h_z(h)), 1n+y)), tk) : {Nat.is_lt(y, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(y, 10n), True{}, e) : CoalOut(h, n, B.stored(B.guard(_, smelt(coal_to(z_b(h_z(h)), 1n+y))), False{}, Some{1n}, coal_work(h, x, y, g)))
  (x, (1n+y, (g, ({==}, (coalsum_a(h, 1n+n, x, y, s), (ten_more(y, e), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}], [p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), Dr.many(s_due(z_coal(h_z(h)))), x, y, n], (coalsum_up(h, 1n+n, x, y, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}], [x, y, n, p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), Dr.many(s_due(z_coal(h_z(h))))], (coalsum_down(h, 1n+n, x, y, s), Unit{}), {==}))))))))

def coal_door(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: CoalSum(h, 1n+n, x, y), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{3n}, B.part_at(plan(h_e(h)), Some{3n}), Game.West{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}))) ->
    {Mo.takes(coal_board(h, x, y, i1), M.Coal{}, d) == True{} : Bool} -> CoalOut(h, n, Mo.land(d, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(coal_board(h, x, y, i1), M.Coal{}, _) == True{} : Bool} -> CoalOut(h, n, Mo.land(_, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, g)))
      (tk => coal_in_a(h, n, x, y, g, s, tk))
    case Inr{Inl{q}}:
      %q : {Mo.takes(coal_board(h, x, y, i1), M.Coal{}, _) == True{} : Bool} -> CoalOut(h, n, Mo.land(_, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, g)))
      (tk => coal_in_b(h, n, x, y, g, s, tk))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(coal_board(h, x, y, i1), M.Coal{}, _) == True{} : Bool} -> CoalOut(h, n, Mo.land(_, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, g)))
      (tk => Empty.absurd(CoalOut(h, n, B.lose(coal_work(h, x, y, g))), A.false_true(tk)))
    case Inr{Inr{Inr{q}}}:
      Empty.absurd({Mo.takes(coal_board(h, x, y, i1), M.Coal{}, d) == True{} : Bool} -> CoalOut(h, n, Mo.land(d, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, g))), q)

def coal_turned(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: CoalSum(h, 1n+n, x, y), +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  f: Turned(coal_to(z_a(h_z(h)), x), coal_to(z_b(h_z(h)), y), g, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h)), ds),
  i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{3n}, B.part_at(plan(h_e(h)), Some{3n}), Game.West{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{})), tk: {Mo.takes(coal_board(h, x, y, g), M.Coal{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Coal{}, e_k(h_e(h)), Mo.recell(coal_work(h, x, y, g), ds)) : B.Work}) -> CoalOut(h, n, v):
  (+j1, eq) = f
  %Equal.sym(B.Work, v, Mo.land(d, M.Coal{}, e_k(h_e(h)), Mo.recell(coal_work(h, x, y, g), ds)), end) : CoalOut(h, n, _)
  %Equal.sym(+List<B.Cell>, ds, coal_board(h, x, y, j1), eq) : CoalOut(h, n, Mo.land(d, M.Coal{}, e_k(h_e(h)), Mo.recell(coal_work(h, x, y, g), _)))
  coal_door(h, n, x, y, j1, s, g, d, i, tk)

def coal_landed(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: CoalSum(h, 1n+n, x, y), +v: B.Work, l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Coal{}, Mo.outs(3n, plan(h_e(h)), Some{3n}, B.part_at(plan(h_e(h)), Some{3n}), Game.West{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}), coal_work(h, x, y, g), v)) -> CoalOut(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  coal_turned(h, n, x, y, g, s, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), coal_to(z_a(h_z(h)), x), coal_to(z_b(h_z(h)), y), g, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h)), ds, fl), i, tk, end)

def coal_valves(+h: Here, +n: Nat, +w: B.Work, +i: CoalOut(h, n, w)) -> Mo.Valves(Dr.parts_of(coal_site(h)), B.cells_of(w)):
  (+x, r0) = i
  (+y, r1) = r0
  (+g, r2) = r1
  (eq0, s0) = r2
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, coal_work(h, x, y, g), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))

def coal_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: CoalOut(h, 1n+n, w), l: Dr.Passes(coal_site(h), w, v)) -> CoalOut(h, n, v):
  (+x, r0) = i
  (+y, r1) = r0
  (+g, r2) = r1
  (eq0, s0) = r2
  +eq = eq0
  +s = s0
  coal_landed(h, n, x, y, g, s, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Coal{}, Mo.outs(3n, plan(h_e(h)), Some{3n}, B.part_at(plan(h_e(h)), Some{3n}), Game.West{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}), _, v)
      l))

def sand_to(+p: Pot, +x: Nat) -> Pot:
  Pot{p_coal(p), x, p_made(p), p_prog(p), p_turn(p), p_left(p), p_seen(p), p_did(p)}

def sand_all(+z: Z) -> Nat:
  items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))))

def sand_board(+h: Here, +x: Nat, +y: Nat, +g: B.Sides) -> +List<B.Cell>:
  board(sand_to(z_a(h_z(h)), x), sand_to(z_b(h_z(h)), y), g, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h)))

def sand_work(+h: Here, +x: Nat, +y: Nat, +g: B.Sides) -> B.Work:
  B.Work{sand_board(h, x, y, g), z_done(h_z(h)), h_rest(h), z_sold(h_z(h)), False{}, False{}}

# n of the belt's items are still on it, the others are in the smelters.
def SandSum(+h: Here, +n: Nat, +x: Nat, +y: Nat) -> Data:
  M.Both(T.Le(x, 10n), M.Both(T.Le(y, 10n), M.Both(T.Le(sand_all(h_z(h)), items(x, y, n)), T.Le(items(x, y, n), sand_all(h_z(h))))))

def sandsum_a(+h: Here, +n: Nat, +x: Nat, +y: Nat, all: SandSum(h, n, x, y)) -> T.Le(x, 10n):
  (x0, (x1, (x2, x3))) = all
  x0

def sandsum_b(+h: Here, +n: Nat, +x: Nat, +y: Nat, all: SandSum(h, n, x, y)) -> T.Le(y, 10n):
  (x0, (x1, (x2, x3))) = all
  x1

def sandsum_up(+h: Here, +n: Nat, +x: Nat, +y: Nat, all: SandSum(h, n, x, y)) -> T.Le(sand_all(h_z(h)), items(x, y, n)):
  (x0, (x1, (x2, x3))) = all
  x2

def sandsum_down(+h: Here, +n: Nat, +x: Nat, +y: Nat, all: SandSum(h, n, x, y)) -> T.Le(items(x, y, n), sand_all(h_z(h))):
  (x0, (x1, (x2, x3))) = all
  x3

def SandOut(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +x => Sigma<&2, &2, Nat, +y => Sigma<&2, &2, B.Sides, +g => M.Both({w == sand_work(h, x, y, g) : B.Work}, SandSum(h, n, x, y))>>>

def sand_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{plan(h_e(y)), e_k(h_e(y)), 2n, Some{3n}, Game.North{}, M.Sand{}}

def sand_in_a(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: SandSum(h, 1n+n, x, y), +tk: {B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(h_z(h)), 1n+x)))) == True{} : Bool}) ->
    SandOut(h, n, B.stored(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(h_z(h)), 1n+x))), False{}, Some{0n}, sand_work(h, x, y, g))):
  +e = {yes_room(Nat.is_lt(x, 10n), smelt(sand_to(z_a(h_z(h)), 1n+x)), tk) : {Nat.is_lt(x, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(x, 10n), True{}, e) : SandOut(h, n, B.stored(B.guard(_, smelt(sand_to(z_a(h_z(h)), 1n+x))), False{}, Some{0n}, sand_work(h, x, y, g)))
  (1n+x, (y, (g, ({==}, (ten_more(x, e), (sandsum_b(h, 1n+n, x, y, s), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}], [p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), Dr.many(s_due(z_sand(h_z(h)))), x, y, n], (sandsum_up(h, 1n+n, x, y, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}], [x, y, n, p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), Dr.many(s_due(z_sand(h_z(h))))], (sandsum_down(h, 1n+n, x, y, s), Unit{}), {==}))))))))

def sand_in_b(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: SandSum(h, 1n+n, x, y), +tk: {B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(h_z(h)), 1n+y)))) == True{} : Bool}) ->
    SandOut(h, n, B.stored(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(h_z(h)), 1n+y))), False{}, Some{1n}, sand_work(h, x, y, g))):
  +e = {yes_room(Nat.is_lt(y, 10n), smelt(sand_to(z_b(h_z(h)), 1n+y)), tk) : {Nat.is_lt(y, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(y, 10n), True{}, e) : SandOut(h, n, B.stored(B.guard(_, smelt(sand_to(z_b(h_z(h)), 1n+y))), False{}, Some{1n}, sand_work(h, x, y, g)))
  (x, (1n+y, (g, ({==}, (sandsum_a(h, 1n+n, x, y, s), (ten_more(y, e), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}], [p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), Dr.many(s_due(z_sand(h_z(h)))), x, y, n], (sandsum_up(h, 1n+n, x, y, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}], [x, y, n, p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), Dr.many(s_due(z_sand(h_z(h))))], (sandsum_down(h, 1n+n, x, y, s), Unit{}), {==}))))))))

def sand_door(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: SandSum(h, 1n+n, x, y), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{3n}, B.part_at(plan(h_e(h)), Some{3n}), Game.North{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}))) ->
    {Mo.takes(sand_board(h, x, y, i1), M.Sand{}, d) == True{} : Bool} -> SandOut(h, n, Mo.land(d, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(sand_board(h, x, y, i1), M.Sand{}, _) == True{} : Bool} -> SandOut(h, n, Mo.land(_, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, g)))
      (tk => sand_in_b(h, n, x, y, g, s, tk))
    case Inr{Inl{q}}:
      %q : {Mo.takes(sand_board(h, x, y, i1), M.Sand{}, _) == True{} : Bool} -> SandOut(h, n, Mo.land(_, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, g)))
      (tk => Empty.absurd(SandOut(h, n, B.lose(sand_work(h, x, y, g))), A.false_true(tk)))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(sand_board(h, x, y, i1), M.Sand{}, _) == True{} : Bool} -> SandOut(h, n, Mo.land(_, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, g)))
      (tk => sand_in_a(h, n, x, y, g, s, tk))
    case Inr{Inr{Inr{q}}}:
      Empty.absurd({Mo.takes(sand_board(h, x, y, i1), M.Sand{}, d) == True{} : Bool} -> SandOut(h, n, Mo.land(d, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, g))), q)

def sand_turned(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: SandSum(h, 1n+n, x, y), +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  f: Turned(sand_to(z_a(h_z(h)), x), sand_to(z_b(h_z(h)), y), g, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h)), ds),
  i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{3n}, B.part_at(plan(h_e(h)), Some{3n}), Game.North{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{})), tk: {Mo.takes(sand_board(h, x, y, g), M.Sand{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Sand{}, e_k(h_e(h)), Mo.recell(sand_work(h, x, y, g), ds)) : B.Work}) -> SandOut(h, n, v):
  (+j1, eq) = f
  %Equal.sym(B.Work, v, Mo.land(d, M.Sand{}, e_k(h_e(h)), Mo.recell(sand_work(h, x, y, g), ds)), end) : SandOut(h, n, _)
  %Equal.sym(+List<B.Cell>, ds, sand_board(h, x, y, j1), eq) : SandOut(h, n, Mo.land(d, M.Sand{}, e_k(h_e(h)), Mo.recell(sand_work(h, x, y, g), _)))
  sand_door(h, n, x, y, j1, s, g, d, i, tk)

def sand_landed(+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: SandSum(h, 1n+n, x, y), +v: B.Work, l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Sand{}, Mo.outs(3n, plan(h_e(h)), Some{3n}, B.part_at(plan(h_e(h)), Some{3n}), Game.North{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}), sand_work(h, x, y, g), v)) -> SandOut(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  sand_turned(h, n, x, y, g, s, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), sand_to(z_a(h_z(h)), x), sand_to(z_b(h_z(h)), y), g, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h)), ds, fl), i, tk, end)

def sand_valves(+h: Here, +n: Nat, +w: B.Work, +i: SandOut(h, n, w)) -> Mo.Valves(Dr.parts_of(sand_site(h)), B.cells_of(w)):
  (+x, r0) = i
  (+y, r1) = r0
  (+g, r2) = r1
  (eq0, s0) = r2
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, sand_work(h, x, y, g), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))

def sand_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: SandOut(h, 1n+n, w), l: Dr.Passes(sand_site(h), w, v)) -> SandOut(h, n, v):
  (+x, r0) = i
  (+y, r1) = r0
  (+g, r2) = r1
  (eq0, s0) = r2
  +eq = eq0
  +s = s0
  sand_landed(h, n, x, y, g, s, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Sand{}, Mo.outs(3n, plan(h_e(h)), Some{3n}, B.part_at(plan(h_e(h)), Some{3n}), Game.North{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}), _, v)
      l))


# ---- Silicon on its way out ----

# A belt that says yes holds the item now.
def Taken(+free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32) -> Data:
  Sigma<&2, &2, M.Load, +next => M.Both({M.push(load, item, y) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(free, load, item, y, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>

def pushed(got: Maybe<&2, M.Load>, +low: U32, +h: {B.taken(B.belted(got, low)) == True{} : Bool}) ->
    Sigma<&2, &2, M.Load, +next => M.Both({got == Some{next} : Maybe<&2, M.Load>}, {B.belted(got, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>:
  match got:
    case None{}:
      Empty.absurd(Sigma<&2, &2, M.Load, +next => M.Both({None{} == Some{next} : Maybe<&2, M.Load>}, {B.belted(None{}, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>, A.false_true(h))
    case Some{+next}:
      (next, ({==}, {==}))

def belt_got(free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32, +h: {B.taken(B.belt_in(free, load, item, y, low)) == True{} : Bool}) -> Taken(free, load, item, y, low):
  match free:
    case False{}:
      Empty.absurd(Taken(False{}, load, item, y, low), A.false_true(h))
    case True{}:
      pushed(M.push(load, item, y), low, h)

def plus_one(+n: Nat) -> {1n+n == Nat.add(n, 1n) : Nat}:
  A.add_comm(1n, n)

def more_many(+x: Nat, +y: Nat, +z: Nat, +n: Nat, +a: {x == 1n+y : Nat}, +b: {y == Nat.add(z, n) : Nat}) -> {x == Nat.add(z, 1n+n) : Nat}:
  Equal.trans(Nat, x, 1n+y, Nat.add(z, 1n+n), a, Equal.trans(Nat, 1n+y, 1n+Nat.add(z, n), Nat.add(z, 1n+n), Equal.cong(Nat, Nat, w => 1n+w, y, Nat.add(z, n), b),
    Equal.sym(Nat, Nat.add(z, 1n+n), 1n+Nat.add(z, n), A.add_succ(z, n))))

def got_row(+o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load, x: Gd.Comes(o, v, c, it, j, j2, d, load)) -> Dr.Row(o, v, c, it, En.added(d, c, j2), load):
  (x0, (x1, (x2, x3))) = x
  x0

def got_many(+o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load, x: Gd.Comes(o, v, c, it, j, j2, d, load)) -> {Dr.many(En.added(d, c, j2)) == 1n+Dr.many(d) : Nat}:
  (x0, (x1, (x2, x3))) = x
  x1

def got_tall(+o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load, x: Gd.Comes(o, v, c, it, j, j2, d, load)) -> T.Le(Dr.rear(En.added(d, c, j2)), 1n+Dr.roof(Dr.many(En.added(d, c, j2)), j, c)):
  (x0, (x1, (x2, x3))) = x
  x2

def got_grown(+o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load, x: Gd.Comes(o, v, c, it, j, j2, d, load)) -> En.Grown(c, j2, Dr.rear(d), Dr.rear(En.added(d, c, j2))):
  (x0, (x1, (x2, x3))) = x
  x3

# room goes up as the deadline does.
def rise(+c: Nat, +j2: Nat, +r: Nat) -> Nat:
  En.greater(1n+j2, Nat.add(r, c))

def rise_of(+c: Nat, +j2: Nat, +r: Nat) -> M.Both(M.Both(T.Le(1n+j2, rise(c, j2, r)), T.Le(Nat.add(r, c), rise(c, j2, r))), Either<&2, &2, {rise(c, j2, r) == 1n+j2 : Nat}, {rise(c, j2, r) == Nat.add(r, c) : Nat}>):
  En.greater_of(Nat.is_le(1n+j2, Nat.add(r, c)), 1n+j2, Nat.add(r, c), {==})

def rise_grown(+c: Nat, +j2: Nat, +r: Nat) -> En.Grown(c, j2, r, rise(c, j2, r)):
  En.grown(c, j2, r, rise(c, j2, r), rise_of(c, j2, r))

def rise_least(+c: Nat, +j2: Nat, +r: Nat) -> T.Le(1n+j2, rise(c, j2, r)):
  En.over_a(1n+j2, Nat.add(r, c), rise_of(c, j2, r))

def rise_more(+c: Nat, +j2: Nat, +r: Nat) -> T.Le(r, rise(c, j2, r)):
  A.le_trans(r, Nat.add(r, c), rise(c, j2, r), A.le_add_r(r, c), En.over_b(1n+j2, Nat.add(r, c), rise_of(c, j2, r)))

def rise_fit(+c: Nat, +j2: Nat, +r: Nat, +e: Nat, +f: Nat, +le: T.Le(e, r), g: En.Grown(c, j2, e, f)) -> T.Le(f, rise(c, j2, r)):
  match g:
    case Inl{h}:
      A.le_trans(f, 1n+j2, rise(c, j2, r), h, rise_least(c, j2, r))
    case Inr{h}:
      A.le_trans(f, Nat.add(e, c), rise(c, j2, r), h, A.le_trans(Nat.add(e, c), Nat.add(r, c), rise(c, j2, r), A.add_le_add_r(e, r, c, le), En.over_b(1n+j2, Nat.add(r, c), rise_of(c, j2, r))))

def from_start(+o: U32, +y: U32, +w: Nat, h: T.Le(T.val(o), w)) -> Dr.Near(o, y, w):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [T.val(o), T.val(y), w], (h, Unit{}), {==})

# A side that is shut takes nothing.
def sealed_no(b: Bool, +load: M.Load, +y: U32, +low: U32, +no: {b == False{} : Bool}, +tk: {B.taken(B.belt_in(Bool.and(b, True{}), load, M.Silicon{}, y, low)) == True{} : Bool}) -> Empty:
  match b:
    case False{}:
      A.false_true(tk)
    case True{}:
      A.true_false(no)

# Belt 4 was s0 and is s after n items of smelter a's. woke: it is on the list again.
def ANew(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  M.Both(Lane(o, v, 12n, 28n, M.Silicon{}, s), M.Both({Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}, M.Both(St.OneOf(T.Le(s_room(s), Nat.add(4n, Nat.mul(12n, n))), T.Le(s_room(s), Nat.add(s_room(s0), Nat.mul(12n, n)))), M.Both(T.Le(10n, s_room(s)), M.Both(T.Le(s_room(s0), s_room(s)), M.Both(T.Le(Dr.rear(s_due(s)), s_room(s)), M.Both({s_nap(s) == 0n : Nat}, {woke == Nat.is_eq(s_nap(s0), 60n) : Bool})))))))

def anew_lane(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: ANew(o, v, n, s0, s, woke)) -> Lane(o, v, 12n, 28n, M.Silicon{}, s):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x0

def anew_many(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: ANew(o, v, n, s0, s, woke)) -> {Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x1

def anew_rear(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: ANew(o, v, n, s0, s, woke)) -> St.OneOf(T.Le(s_room(s), Nat.add(4n, Nat.mul(12n, n))), T.Le(s_room(s), Nat.add(s_room(s0), Nat.mul(12n, n)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x2

def anew_far(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: ANew(o, v, n, s0, s, woke)) -> T.Le(10n, s_room(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x3

def anew_more(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: ANew(o, v, n, s0, s, woke)) -> T.Le(s_room(s0), s_room(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x4

def anew_fit(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: ANew(o, v, n, s0, s, woke)) -> T.Le(Dr.rear(s_due(s)), s_room(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x5

def anew_nap(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: ANew(o, v, n, s0, s, woke)) -> {s_nap(s) == 0n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x6

def anew_woke(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: ANew(o, v, n, s0, s, woke)) -> {woke == Nat.is_eq(s_nap(s0), 60n) : Bool}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x7

def AGrew(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == s0 : Strip}, {woke == False{} : Bool})
    case 1n++m:
      ANew(o, v, 1n+m, s0, s, woke)

def a_next(+s: Strip, +load: M.Load) -> Strip:
  Strip{load, s_low(s), 0n, En.added(s_due(s), 12n, 15n), rise(12n, 15n, s_room(s))}

# One item more, and the list with it.
def AStep(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +w2 => M.Both({M.wake(Nat.is_eq(s_nap(s), 60n), 4n, M.wake(woke, 4n, rest)) == M.wake(w2, 4n, rest) : +List<Nat>}, AGrew(o, v, 1n+n, s0, a_next(s, next), w2))>

def a_rear_a(+r: Nat, +r0: Nat, g: En.Grown(12n, 15n, r0, r)) -> St.OneOf(T.Le(r, Nat.add(4n, Nat.mul(12n, 1n))), T.Le(r, Nat.add(r0, Nat.mul(12n, 1n)))):
  match g:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      Inr{h}

def a_rear_b(+m: Nat, +r: Nat, +q: Nat, +r0: Nat, g: En.Grown(12n, 15n, q, r), old: St.OneOf(T.Le(q, Nat.add(4n, Nat.mul(12n, 1n+m))), T.Le(q, Nat.add(r0, Nat.mul(12n, 1n+m))))) ->
    St.OneOf(T.Le(r, Nat.add(4n, Nat.mul(12n, 2n+m))), T.Le(r, Nat.add(r0, Nat.mul(12n, 2n+m)))):
  match g old:
    case Inl{h} x:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{4n}, T.Times{12n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.K{15n}}}], [r, m], (h, Unit{}), {==})}
    case Inr{h} Inl{x}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{4n}, T.Times{12n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{12n}}}, T.Claim{T.V{2n}, T.Plus{T.K{4n}, T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}}}], [r, m, q], (h, (x, Unit{})), {==})}
    case Inr{h} Inr{x}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{12n, T.Plus{T.K{2n}, T.V{2n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.K{12n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.Times{12n, T.Plus{T.K{1n}, T.V{2n}}}}}], [r, r0, m, q], (h, (x, Unit{})), {==})}

def a_put_a(+o: U32, +v: Nat, +s: Strip, +rest: +List<Nat>, +next: M.Load, +fit: T.Le(Dr.rear(s_due(s)), s_room(s)), +x: Gd.Comes(o, v, 12n, M.Silicon{}, 28n, 15n, s_due(s), next)) -> AStep(o, v, 0n, s, s, False{}, rest, next):
  +row = got_row(o, v, 12n, 28n, 15n, M.Silicon{}, s_due(s), next, x)
  +many = got_many(o, v, 12n, 28n, 15n, M.Silicon{}, s_due(s), next, x)
  +tall = got_tall(o, v, 12n, 28n, 15n, M.Silicon{}, s_due(s), next, x)
  +gr = got_grown(o, v, 12n, 28n, 15n, M.Silicon{}, s_due(s), next, x)
  (Nat.is_eq(s_nap(s), 60n), ({==}, ((row, (tall, Inr{{==}})), (Equal.trans(Nat, Dr.many(En.added(s_due(s), 12n, 15n)), 1n+Dr.many(s_due(s)), Nat.add(Dr.many(s_due(s)), 1n), many, plus_one(Dr.many(s_due(s)))),
    (a_rear_a(rise(12n, 15n, s_room(s)), s_room(s), rise_grown(12n, 15n, s_room(s))), (A.le_trans(10n, 16n, rise(12n, 15n, s_room(s)), {==}, rise_least(12n, 15n, s_room(s))), (rise_more(12n, 15n, s_room(s)), (rise_fit(12n, 15n, s_room(s), Dr.rear(s_due(s)), Dr.rear(En.added(s_due(s), 12n, 15n)), fit, gr), ({==}, {==})))))))))

def a_put_b(+o: U32, +v: Nat, +m: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +x: Gd.Comes(o, v, 12n, M.Silicon{}, 28n, 15n, s_due(s), next), +was: ANew(o, v, 1n+m, s0, s, woke)) -> AStep(o, v, 1n+m, s0, s, woke, rest, next):
  +row = got_row(o, v, 12n, 28n, 15n, M.Silicon{}, s_due(s), next, x)
  +many = got_many(o, v, 12n, 28n, 15n, M.Silicon{}, s_due(s), next, x)
  +tall = got_tall(o, v, 12n, 28n, 15n, M.Silicon{}, s_due(s), next, x)
  +gr = got_grown(o, v, 12n, 28n, 15n, M.Silicon{}, s_due(s), next, x)
  +nap = {anew_nap(o, v, 1n+m, s0, s, woke, was) : {s_nap(s) == 0n : Nat}}
  (woke, ((%Equal.sym(Nat, s_nap(s), 0n, nap) : {M.wake(Nat.is_eq(_, 60n), 4n, M.wake(woke, 4n, rest)) == M.wake(woke, 4n, rest) : +List<Nat>}
      {==}), ((row, (tall, Inr{{==}})), (more_many(Dr.many(En.added(s_due(s), 12n, 15n)), Dr.many(s_due(s)), Dr.many(s_due(s0)), 1n+m, many, anew_many(o, v, 1n+m, s0, s, woke, was)),
    (a_rear_b(m, rise(12n, 15n, s_room(s)), s_room(s), s_room(s0), rise_grown(12n, 15n, s_room(s)), anew_rear(o, v, 1n+m, s0, s, woke, was)), (A.le_trans(10n, 16n, rise(12n, 15n, s_room(s)), {==}, rise_least(12n, 15n, s_room(s))), (A.le_trans(s_room(s0), s_room(s), rise(12n, 15n, s_room(s)), anew_more(o, v, 1n+m, s0, s, woke, was), rise_more(12n, 15n, s_room(s))), (rise_fit(12n, 15n, s_room(s), Dr.rear(s_due(s)), Dr.rear(En.added(s_due(s), 12n, 15n)), anew_fit(o, v, 1n+m, s0, s, woke, was), gr), ({==}, anew_woke(o, v, 1n+m, s0, s, woke, was))))))))))

def a_put(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +y: U32, +wide: Dr.Near(o, y, Nat.mul(16n, v)), +ty: T.Below(y, M.one()),
  +la: Lane(o, v, 12n, 28n, M.Silicon{}, s0), +fit: T.Le(Dr.rear(s_due(s0)), s_room(s0)), +gr: AGrew(o, v, n, s0, s, woke), +in: {M.push(s_load(s), M.Silicon{}, y) == Some{next} : Maybe<&2, M.Load>}) -> AStep(o, v, n, s0, s, woke, rest, next):
  match n:
    case 0n:
      +es = {M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr) : {s == s0 : Strip}}
      +ew = {M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : AStep(o, v, 0n, s0, s, _, rest, next)
      %es : AStep(o, v, 0n, _, s, False{}, rest, next)
      a_put_a(o, v, s, rest, next, (%Equal.sym(Strip, s, s0, es) : T.Le(Dr.rear(s_due(_)), s_room(_))
        fit), Gd.comes_is(s_load(s), s_due(s), next, o, v, 12n, 28n, 15n, M.Silicon{}, y, ty, wide, {==},
        (%Equal.sym(Strip, s, s0, es) : Dr.Row(o, v, 12n, M.Silicon{}, s_due(_), s_load(_))
          lane_row(o, v, 12n, 28n, M.Silicon{}, s0, la)),
        (%Equal.sym(Strip, s, s0, es) : T.Le(Dr.rear(s_due(_)), 1n+Dr.roof(Dr.many(s_due(_)), 28n, 12n))
          lane_tall(o, v, 12n, 28n, M.Silicon{}, s0, la)), in))
    case 1n++m:
      +ls = {anew_lane(o, v, 1n+m, s0, s, woke, gr) : Lane(o, v, 12n, 28n, M.Silicon{}, s)}
      a_put_b(o, v, m, s0, s, woke, rest, next, Gd.comes_is(s_load(s), s_due(s), next, o, v, 12n, 28n, 15n, M.Silicon{}, y, ty, wide, {==},
        lane_row(o, v, 12n, 28n, M.Silicon{}, s, ls), lane_tall(o, v, 12n, 28n, M.Silicon{}, s, ls), in), gr)

# Belt 4 was s0 and is s after n items of smelter b's. woke: it is on the list again.
def BNew(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  M.Both(Lane(o, v, 12n, 28n, M.Silicon{}, s), M.Both({Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}, M.Both(St.OneOf(T.Le(s_room(s), Nat.add(17n, Nat.mul(12n, n))), T.Le(s_room(s), Nat.add(s_room(s0), Nat.mul(12n, n)))), M.Both(T.Le(10n, s_room(s)), M.Both(T.Le(s_room(s0), s_room(s)), M.Both(T.Le(Dr.rear(s_due(s)), s_room(s)), M.Both({s_nap(s) == 0n : Nat}, {woke == Nat.is_eq(s_nap(s0), 60n) : Bool})))))))

def bnew_lane(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: BNew(o, v, n, s0, s, woke)) -> Lane(o, v, 12n, 28n, M.Silicon{}, s):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x0

def bnew_many(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: BNew(o, v, n, s0, s, woke)) -> {Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x1

def bnew_rear(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: BNew(o, v, n, s0, s, woke)) -> St.OneOf(T.Le(s_room(s), Nat.add(17n, Nat.mul(12n, n))), T.Le(s_room(s), Nat.add(s_room(s0), Nat.mul(12n, n)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x2

def bnew_far(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: BNew(o, v, n, s0, s, woke)) -> T.Le(10n, s_room(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x3

def bnew_more(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: BNew(o, v, n, s0, s, woke)) -> T.Le(s_room(s0), s_room(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x4

def bnew_fit(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: BNew(o, v, n, s0, s, woke)) -> T.Le(Dr.rear(s_due(s)), s_room(s)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x5

def bnew_nap(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: BNew(o, v, n, s0, s, woke)) -> {s_nap(s) == 0n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x6

def bnew_woke(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: BNew(o, v, n, s0, s, woke)) -> {woke == Nat.is_eq(s_nap(s0), 60n) : Bool}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = all
  x7

def BGrew(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == s0 : Strip}, {woke == False{} : Bool})
    case 1n++m:
      BNew(o, v, 1n+m, s0, s, woke)

def b_next(+s: Strip, +load: M.Load) -> Strip:
  Strip{load, s_low(s), 0n, En.added(s_due(s), 12n, 28n), rise(12n, 28n, s_room(s))}

# One item more, and the list with it.
def BStep(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +w2 => M.Both({M.wake(Nat.is_eq(s_nap(s), 60n), 4n, M.wake(woke, 4n, rest)) == M.wake(w2, 4n, rest) : +List<Nat>}, BGrew(o, v, 1n+n, s0, b_next(s, next), w2))>

def b_rear_a(+r: Nat, +r0: Nat, g: En.Grown(12n, 28n, r0, r)) -> St.OneOf(T.Le(r, Nat.add(17n, Nat.mul(12n, 1n))), T.Le(r, Nat.add(r0, Nat.mul(12n, 1n)))):
  match g:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      Inr{h}

def b_rear_b(+m: Nat, +r: Nat, +q: Nat, +r0: Nat, g: En.Grown(12n, 28n, q, r), old: St.OneOf(T.Le(q, Nat.add(17n, Nat.mul(12n, 1n+m))), T.Le(q, Nat.add(r0, Nat.mul(12n, 1n+m))))) ->
    St.OneOf(T.Le(r, Nat.add(17n, Nat.mul(12n, 2n+m))), T.Le(r, Nat.add(r0, Nat.mul(12n, 2n+m)))):
  match g old:
    case Inl{h} x:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.K{28n}}}], [r, m], (h, Unit{}), {==})}
    case Inr{h} Inl{x}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{12n}}}, T.Claim{T.V{2n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}}}], [r, m, q], (h, (x, Unit{})), {==})}
    case Inr{h} Inr{x}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{12n, T.Plus{T.K{2n}, T.V{2n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.K{12n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.Times{12n, T.Plus{T.K{1n}, T.V{2n}}}}}], [r, r0, m, q], (h, (x, Unit{})), {==})}

def b_put_a(+o: U32, +v: Nat, +s: Strip, +rest: +List<Nat>, +next: M.Load, +fit: T.Le(Dr.rear(s_due(s)), s_room(s)), +x: Gd.Comes(o, v, 12n, M.Silicon{}, 28n, 28n, s_due(s), next)) -> BStep(o, v, 0n, s, s, False{}, rest, next):
  +row = got_row(o, v, 12n, 28n, 28n, M.Silicon{}, s_due(s), next, x)
  +many = got_many(o, v, 12n, 28n, 28n, M.Silicon{}, s_due(s), next, x)
  +tall = got_tall(o, v, 12n, 28n, 28n, M.Silicon{}, s_due(s), next, x)
  +gr = got_grown(o, v, 12n, 28n, 28n, M.Silicon{}, s_due(s), next, x)
  (Nat.is_eq(s_nap(s), 60n), ({==}, ((row, (tall, Inr{{==}})), (Equal.trans(Nat, Dr.many(En.added(s_due(s), 12n, 28n)), 1n+Dr.many(s_due(s)), Nat.add(Dr.many(s_due(s)), 1n), many, plus_one(Dr.many(s_due(s)))),
    (b_rear_a(rise(12n, 28n, s_room(s)), s_room(s), rise_grown(12n, 28n, s_room(s))), (A.le_trans(10n, 29n, rise(12n, 28n, s_room(s)), {==}, rise_least(12n, 28n, s_room(s))), (rise_more(12n, 28n, s_room(s)), (rise_fit(12n, 28n, s_room(s), Dr.rear(s_due(s)), Dr.rear(En.added(s_due(s), 12n, 28n)), fit, gr), ({==}, {==})))))))))

def b_put_b(+o: U32, +v: Nat, +m: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +x: Gd.Comes(o, v, 12n, M.Silicon{}, 28n, 28n, s_due(s), next), +was: BNew(o, v, 1n+m, s0, s, woke)) -> BStep(o, v, 1n+m, s0, s, woke, rest, next):
  +row = got_row(o, v, 12n, 28n, 28n, M.Silicon{}, s_due(s), next, x)
  +many = got_many(o, v, 12n, 28n, 28n, M.Silicon{}, s_due(s), next, x)
  +tall = got_tall(o, v, 12n, 28n, 28n, M.Silicon{}, s_due(s), next, x)
  +gr = got_grown(o, v, 12n, 28n, 28n, M.Silicon{}, s_due(s), next, x)
  +nap = {bnew_nap(o, v, 1n+m, s0, s, woke, was) : {s_nap(s) == 0n : Nat}}
  (woke, ((%Equal.sym(Nat, s_nap(s), 0n, nap) : {M.wake(Nat.is_eq(_, 60n), 4n, M.wake(woke, 4n, rest)) == M.wake(woke, 4n, rest) : +List<Nat>}
      {==}), ((row, (tall, Inr{{==}})), (more_many(Dr.many(En.added(s_due(s), 12n, 28n)), Dr.many(s_due(s)), Dr.many(s_due(s0)), 1n+m, many, bnew_many(o, v, 1n+m, s0, s, woke, was)),
    (b_rear_b(m, rise(12n, 28n, s_room(s)), s_room(s), s_room(s0), rise_grown(12n, 28n, s_room(s)), bnew_rear(o, v, 1n+m, s0, s, woke, was)), (A.le_trans(10n, 29n, rise(12n, 28n, s_room(s)), {==}, rise_least(12n, 28n, s_room(s))), (A.le_trans(s_room(s0), s_room(s), rise(12n, 28n, s_room(s)), bnew_more(o, v, 1n+m, s0, s, woke, was), rise_more(12n, 28n, s_room(s))), (rise_fit(12n, 28n, s_room(s), Dr.rear(s_due(s)), Dr.rear(En.added(s_due(s), 12n, 28n)), bnew_fit(o, v, 1n+m, s0, s, woke, was), gr), ({==}, bnew_woke(o, v, 1n+m, s0, s, woke, was))))))))))

def b_put(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +y: U32, +wide: Dr.Near(o, y, Nat.mul(29n, v)), +ty: T.Below(y, M.one()),
  +la: Lane(o, v, 12n, 28n, M.Silicon{}, s0), +fit: T.Le(Dr.rear(s_due(s0)), s_room(s0)), +gr: BGrew(o, v, n, s0, s, woke), +in: {M.push(s_load(s), M.Silicon{}, y) == Some{next} : Maybe<&2, M.Load>}) -> BStep(o, v, n, s0, s, woke, rest, next):
  match n:
    case 0n:
      +es = {M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr) : {s == s0 : Strip}}
      +ew = {M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : BStep(o, v, 0n, s0, s, _, rest, next)
      %es : BStep(o, v, 0n, _, s, False{}, rest, next)
      b_put_a(o, v, s, rest, next, (%Equal.sym(Strip, s, s0, es) : T.Le(Dr.rear(s_due(_)), s_room(_))
        fit), Gd.comes_is(s_load(s), s_due(s), next, o, v, 12n, 28n, 28n, M.Silicon{}, y, ty, wide, {==},
        (%Equal.sym(Strip, s, s0, es) : Dr.Row(o, v, 12n, M.Silicon{}, s_due(_), s_load(_))
          lane_row(o, v, 12n, 28n, M.Silicon{}, s0, la)),
        (%Equal.sym(Strip, s, s0, es) : T.Le(Dr.rear(s_due(_)), 1n+Dr.roof(Dr.many(s_due(_)), 28n, 12n))
          lane_tall(o, v, 12n, 28n, M.Silicon{}, s0, la)), in))
    case 1n++m:
      +ls = {bnew_lane(o, v, 1n+m, s0, s, woke, gr) : Lane(o, v, 12n, 28n, M.Silicon{}, s)}
      b_put_b(o, v, m, s0, s, woke, rest, next, Gd.comes_is(s_load(s), s_due(s), next, o, v, 12n, 28n, 28n, M.Silicon{}, y, ty, wide, {==},
        lane_row(o, v, 12n, 28n, M.Silicon{}, s, ls), lane_tall(o, v, 12n, 28n, M.Silicon{}, s, ls), in), gr)

def a_board(+h: Here, +s: Strip, +g: B.Sides) -> +List<B.Cell>:
  board(z_a(h_z(h)), z_b(h_z(h)), g, z_coal(h_z(h)), z_sand(h_z(h)), s, z_n7(h_z(h)), z_n8(h_z(h)))

def a_work(+h: Here, +s: Strip, +woke: Bool, +g: B.Sides) -> B.Work:
  B.Work{a_board(h, s, g), z_done(h_z(h)), M.wake(woke, 4n, h_rest(h)), z_sold(h_z(h)), False{}, False{}}

# n silicon of the smelter's went to belt 4.
def AAt(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides) -> Data:
  M.Both({w == a_work(h, s, woke, g) : B.Work}, M.Both(Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), M.Both(Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), M.Both(T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), M.Both({M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, M.Both({M.entry(True{}) == e_md(h_e(h)) : U32}, AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke)))))))

def aat_is(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: AAt(h, n, w, s, woke, g)) -> {w == a_work(h, s, woke, g) : B.Work}:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x0

def aat_wide(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: AAt(h, n, w, s, woke, g)) -> Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x1

def aat_lane(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: AAt(h, n, w, s, woke, g)) -> Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x2

def aat_fit(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: AAt(h, n, w, s, woke, g)) -> T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x3

def aat_seal(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: AAt(h, n, w, s, woke, g)) -> {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x4

def aat_mid(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: AAt(h, n, w, s, woke, g)) -> {M.entry(True{}) == e_md(h_e(h)) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x5

def aat_grew(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: AAt(h, n, w, s, woke, g)) -> AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x6

def AWent(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Strip, +s => Sigma<&2, &2, Bool, +woke => Sigma<&2, &2, B.Sides, +g => AAt(h, n, w, s, woke, g)>>>

def a_side_go(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +next: M.Load, +in: {M.push(s_load(s), M.Silicon{}, M.entry(True{})) == Some{next} : Maybe<&2, M.Load>}, +x: AStep(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke, h_rest(h), next)) ->
    AWent(h, 1n+n, B.stored(Some{B.Belt{next, s_low(s), 0n}}, Nat.is_eq(s_nap(s), 60n), Some{4n}, a_work(h, s, woke, g))):
  (+w2, y0) = x
  +y = y0
  +eq = M.fst({M.wake(Nat.is_eq(s_nap(s), 60n), 4n, M.wake(woke, 4n, h_rest(h))) == M.wake(w2, 4n, h_rest(h)) : +List<Nat>}, AGrew(e_o(h_e(h)), e_u(h_e(h)), 1n+n, z_out(h_z(h)), a_next(s, next), w2), y)
  +gn = M.snd({M.wake(Nat.is_eq(s_nap(s), 60n), 4n, M.wake(woke, 4n, h_rest(h))) == M.wake(w2, 4n, h_rest(h)) : +List<Nat>}, AGrew(e_o(h_e(h)), e_u(h_e(h)), 1n+n, z_out(h_z(h)), a_next(s, next), w2), y)
  (a_next(s, next), (w2, (g, ((%eq : {B.Work{a_board(h, a_next(s, next), g), z_done(h_z(h)), M.wake(Nat.is_eq(s_nap(s), 60n), 4n, M.wake(woke, 4n, h_rest(h))), z_sold(h_z(h)), False{}, False{}} == B.Work{a_board(h, a_next(s, next), g), z_done(h_z(h)), _, z_sold(h_z(h)), False{}, False{}} : B.Work}
      {==}), (wide, (la, (fit, (seal, (mid, gn)))))))))

def a_side_in(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), x: Taken(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s))) -> AWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{4n}, a_work(h, s, woke, g))):
  (+next, y0) = x
  +y = y0
  +in = M.fst({M.push(s_load(s), M.Silicon{}, M.entry(True{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  +is0 = M.snd({M.push(s_load(s), M.Silicon{}, M.entry(True{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  %Equal.sym(Maybe<&2, B.Cell>, B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)), Some{B.Belt{next, s_low(s), 0n}}, is0) : AWent(h, 1n+n, B.stored(_, Nat.is_eq(s_nap(s), 60n), Some{4n}, a_work(h, s, woke, g)))
  a_side_go(h, n, s, woke, g, wide, la, fit, seal, mid, gr, next, in, a_put(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke, h_rest(h), next, M.entry(True{}), (%Equal.sym(U32, M.entry(True{}), e_md(h_e(h)), mid) : Dr.Near(e_o(h_e(h)), _, Nat.mul(16n, e_u(h_e(h))))
    wide), {==}, la, fit, gr, in))

def a_side(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +tk: {B.taken(B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s))) == True{} : Bool}) -> AWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{4n}, a_work(h, s, woke, g))):
  a_side_in(h, n, s, woke, g, wide, la, fit, seal, mid, gr, belt_got(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s), tk))

def a_way_0(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, B.Way{1n, Game.North{}}))) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(a_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (tk => Empty.absurd(AWent(h, 1n+n, B.lose(a_work(h, s, woke, g))), A.false_true(tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))), q)

def a_way_1(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, B.Way{2n, Game.East{}}))) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(a_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (tk => Empty.absurd(AWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(z_sand(h_z(h))), True{}), True{}), s_load(z_sand(h_z(h))), M.Silicon{}, M.entry(True{}), s_low(z_sand(h_z(h)))), Nat.is_eq(s_nap(z_sand(h_z(h))), 60n), Some{2n}, a_work(h, s, woke, g))), sealed_no(M.open(s_low(z_sand(h_z(h))), True{}), s_load(z_sand(h_z(h))), M.entry(True{}), s_low(z_sand(h_z(h))), seal, tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))), q)

def a_way_2(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, B.Way{3n, Game.East{}}))) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(a_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (tk => Empty.absurd(AWent(h, 1n+n, B.lose(a_work(h, s, woke, g))), A.false_true(tk)))
    case Inr{Inl{q}}:
      %q : {Mo.takes(a_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (tk => Empty.absurd(AWent(h, 1n+n, B.lose(a_work(h, s, woke, g))), A.false_true(tk)))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(a_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (tk => Empty.absurd(AWent(h, 1n+n, B.lose(a_work(h, s, woke, g))), A.false_true(tk)))
    case Inr{Inr{Inr{q}}}:
      Empty.absurd({Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))), q)

def a_way_3(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, B.Way{4n, Game.North{}}))) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(a_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (tk => a_side(h, n, s, woke, g, wide, la, fit, seal, mid, gr, tk))
    case Inr{q}:
      Empty.absurd({Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))), q)

def a_way(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_a())) -> Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y)) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))):
  match near:
    case Inl{q}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, _)) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (i => a_way_0(h, n, s, woke, g, wide, la, fit, seal, mid, gr, i1, d, i))
    case Inr{Inl{q}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, _)) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (i => a_way_1(h, n, s, woke, g, wide, la, fit, seal, mid, gr, i1, d, i))
    case Inr{Inr{Inl{q}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, _)) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (i => a_way_2(h, n, s, woke, g, wide, la, fit, seal, mid, gr, i1, d, i))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, _)) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g)))
      (i => a_way_3(h, n, s, woke, g, wide, la, fit, seal, mid, gr, i1, d, i))
    case Inr{Inr{Inr{Inr{q}}}}:
      Empty.absurd(Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y)) -> {Mo.takes(a_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), a_work(h, s, woke, g))), q)

def a_turned(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_a()), f: Turned(z_a(h_z(h)), z_b(h_z(h)), g, z_coal(h_z(h)), z_sand(h_z(h)), s, z_n7(h_z(h)), z_n8(h_z(h)), ds),
  i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y)), tk: {Mo.takes(a_board(h, s, g), M.Silicon{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(a_work(h, s, woke, g), ds)) : B.Work}) -> AWent(h, 1n+n, v):
  (+j1, eq) = f
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(a_work(h, s, woke, g), ds)), end) : AWent(h, 1n+n, _)
  %Equal.sym(+List<B.Cell>, ds, a_board(h, s, j1), eq) : AWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(a_work(h, s, woke, g), _)))
  a_way(h, n, s, woke, j1, wide, la, fit, seal, mid, gr, g, d, y, near, i, tk)

def a_landed(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}, +mid: {M.entry(True{}) == e_md(h_e(h)) : U32}, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +v: B.Work, +y: B.Way, near: Mo.Near(y, base_a()), l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y), a_work(h, s, woke, g), v)) -> AWent(h, 1n+n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  a_turned(h, n, s, woke, g, wide, la, fit, seal, mid, gr, v, ds, d, y, near, turned(e_t(h_e(h)), e_l(h_e(h)), z_a(h_z(h)), z_b(h_z(h)), g, z_coal(h_z(h)), z_sand(h_z(h)), s, z_n7(h_z(h)), z_n8(h_z(h)), ds, fl), i, tk, end)

def a_oven(h: Here) -> Ov.Oven:
  +y = h
  Ov.Oven{plan(h_e(y)), e_k(h_e(y)), 0n, near(e_l(h_e(y)), 0n, base_a())}

def a_sound(+h: Here, +n: Nat, +w: B.Work, +i: AWent(h, n, w)) -> Mo.Valves(plan(h_e(h)), B.cells_of(w)):
  (+s, r0) = i
  (+woke, r1) = r0
  (+g, r2) = r1
  +f = r2
  +eq = {aat_is(h, n, w, s, woke, g, f) : {w == a_work(h, s, woke, g) : B.Work}}
  +wide = {aat_wide(h, n, w, s, woke, g, f) : Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h))))}
  +la = {aat_lane(h, n, w, s, woke, g, f) : Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h)))}
  +fit = {aat_fit(h, n, w, s, woke, g, f) : T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h))))}
  +seal = {aat_seal(h, n, w, s, woke, g, f) : {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}}
  +mid = {aat_mid(h, n, w, s, woke, g, f) : {M.entry(True{}) == e_md(h_e(h)) : U32}}
  +gr = {aat_grew(h, n, w, s, woke, g, f) : AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke)}
  %Equal.sym(B.Work, w, a_work(h, s, woke, g), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))

def a_valves(+h: Here, +n: Nat, +w: B.Work, +i: AWent(h, n, w)) -> Mo.Valves(Ov.parts_of(a_oven(h)), B.cells_of(w)):
  a_sound(h, n, w, i)

def a_pass_on(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: AWent(h, n, w), +y: B.Way, near: Mo.Near(y, Ov.near_of(a_oven(h))), land: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y), w, v)) -> AWent(h, 1n+n, v):
  (+s, r0) = i
  (+woke, r1) = r0
  (+g, r2) = r1
  +f = r2
  +eq = {aat_is(h, n, w, s, woke, g, f) : {w == a_work(h, s, woke, g) : B.Work}}
  +wide = {aat_wide(h, n, w, s, woke, g, f) : Dr.Near(e_o(h_e(h)), e_md(h_e(h)), Nat.mul(16n, e_u(h_e(h))))}
  +la = {aat_lane(h, n, w, s, woke, g, f) : Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h)))}
  +fit = {aat_fit(h, n, w, s, woke, g, f) : T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h))))}
  +seal = {aat_seal(h, n, w, s, woke, g, f) : {M.open(s_low(z_sand(h_z(h))), True{}) == False{} : Bool}}
  +mid = {aat_mid(h, n, w, s, woke, g, f) : {M.entry(True{}) == e_md(h_e(h)) : U32}}
  +gr = {aat_grew(h, n, w, s, woke, g, f) : AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke)}
  a_landed(h, n, s, woke, g, wide, la, fit, seal, mid, gr, v, y, Lu.from_order(y, B.row_at(B.orders_of(e_l(h_e(h))), 0n), base_a(), near),
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y), _, v)
      land))

def a_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: AWent(h, n, w), l: Ov.Sends(a_oven(h), w, v)) -> AWent(h, 1n+n, v):
  (+y, l1) = l
  (near, land) = l1
  a_pass_on(h, n, w, v, i, y, near, land)

def b_board(+h: Here, +s: Strip, +g: B.Sides) -> +List<B.Cell>:
  board(z_a(h_z(h)), z_b(h_z(h)), g, z_coal(h_z(h)), z_sand(h_z(h)), s, z_n7(h_z(h)), z_n8(h_z(h)))

def b_work(+h: Here, +s: Strip, +woke: Bool, +g: B.Sides) -> B.Work:
  B.Work{b_board(h, s, g), z_done(h_z(h)), M.wake(woke, 4n, h_rest(h)), z_sold(h_z(h)), False{}, False{}}

# n silicon of the smelter's went to belt 4.
def BAt(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides) -> Data:
  M.Both({w == b_work(h, s, woke, g) : B.Work}, M.Both(T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), M.Both(Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), M.Both(T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), M.Both(Unit, M.Both(Unit, BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke)))))))

def bat_is(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: BAt(h, n, w, s, woke, g)) -> {w == b_work(h, s, woke, g) : B.Work}:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x0

def bat_wide(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: BAt(h, n, w, s, woke, g)) -> T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x1

def bat_lane(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: BAt(h, n, w, s, woke, g)) -> Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x2

def bat_fit(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: BAt(h, n, w, s, woke, g)) -> T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x3

def bat_seal(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: BAt(h, n, w, s, woke, g)) -> Unit:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x4

def bat_mid(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: BAt(h, n, w, s, woke, g)) -> Unit:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x5

def bat_grew(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides, all: BAt(h, n, w, s, woke, g)) -> BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x6

def BWent(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Strip, +s => Sigma<&2, &2, Bool, +woke => Sigma<&2, &2, B.Sides, +g => BAt(h, n, w, s, woke, g)>>>

def b_back_go(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +next: M.Load, +in: {M.push(s_load(s), M.Silicon{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, +x: BStep(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke, h_rest(h), next)) ->
    BWent(h, 1n+n, B.stored(Some{B.Belt{next, s_low(s), 0n}}, Nat.is_eq(s_nap(s), 60n), Some{4n}, b_work(h, s, woke, g))):
  (+w2, y0) = x
  +y = y0
  +eq = M.fst({M.wake(Nat.is_eq(s_nap(s), 60n), 4n, M.wake(woke, 4n, h_rest(h))) == M.wake(w2, 4n, h_rest(h)) : +List<Nat>}, BGrew(e_o(h_e(h)), e_u(h_e(h)), 1n+n, z_out(h_z(h)), b_next(s, next), w2), y)
  +gn = M.snd({M.wake(Nat.is_eq(s_nap(s), 60n), 4n, M.wake(woke, 4n, h_rest(h))) == M.wake(w2, 4n, h_rest(h)) : +List<Nat>}, BGrew(e_o(h_e(h)), e_u(h_e(h)), 1n+n, z_out(h_z(h)), b_next(s, next), w2), y)
  (b_next(s, next), (w2, (g, ((%eq : {B.Work{b_board(h, b_next(s, next), g), z_done(h_z(h)), M.wake(Nat.is_eq(s_nap(s), 60n), 4n, M.wake(woke, 4n, h_rest(h))), z_sold(h_z(h)), False{}, False{}} == B.Work{b_board(h, b_next(s, next), g), z_done(h_z(h)), _, z_sold(h_z(h)), False{}, False{}} : B.Work}
      {==}), (wide, (la, (fit, (seal, (mid, gn)))))))))

def b_back_in(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), x: Taken(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))) -> BWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{4n}, b_work(h, s, woke, g))):
  (+next, y0) = x
  +y = y0
  +in = M.fst({M.push(s_load(s), M.Silicon{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  +is0 = M.snd({M.push(s_load(s), M.Silicon{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  %Equal.sym(Maybe<&2, B.Cell>, B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)), Some{B.Belt{next, s_low(s), 0n}}, is0) : BWent(h, 1n+n, B.stored(_, Nat.is_eq(s_nap(s), 60n), Some{4n}, b_work(h, s, woke, g)))
  b_back_go(h, n, s, woke, g, wide, la, fit, seal, mid, gr, next, in, b_put(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke, h_rest(h), next, M.entry(False{}), from_start(e_o(h_e(h)), M.entry(False{}), Nat.mul(29n, e_u(h_e(h))), wide), {==}, la, fit, gr, in))

def b_back(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +tk: {B.taken(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))) == True{} : Bool}) -> BWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{4n}, b_work(h, s, woke, g))):
  b_back_in(h, n, s, woke, g, wide, la, fit, seal, mid, gr, belt_got(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s), tk))

def b_way_0(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, B.Way{0n, Game.South{}}))) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(b_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (tk => Empty.absurd(BWent(h, 1n+n, B.lose(b_work(h, s, woke, g))), A.false_true(tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))), q)

def b_way_1(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, B.Way{3n, Game.South{}}))) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(b_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (tk => Empty.absurd(BWent(h, 1n+n, B.lose(b_work(h, s, woke, g))), A.false_true(tk)))
    case Inr{Inl{q}}:
      %q : {Mo.takes(b_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (tk => Empty.absurd(BWent(h, 1n+n, B.lose(b_work(h, s, woke, g))), A.false_true(tk)))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(b_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (tk => Empty.absurd(BWent(h, 1n+n, B.lose(b_work(h, s, woke, g))), A.false_true(tk)))
    case Inr{Inr{Inr{q}}}:
      Empty.absurd({Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))), q)

def b_way_2(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, B.Way{4n, Game.West{}}))) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(b_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (tk => b_back(h, n, s, woke, g, wide, la, fit, seal, mid, gr, tk))
    case Inr{q}:
      Empty.absurd({Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))), q)

def b_way_3(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, B.Way{5n, Game.West{}}))) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(b_board(h, s, i1), M.Silicon{}, _) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (tk => Empty.absurd(BWent(h, 1n+n, B.lose(b_work(h, s, woke, g))), A.false_true(tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))), q)

def b_way(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_b())) -> Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, y)) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))):
  match near:
    case Inl{q}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, _)) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (i => b_way_0(h, n, s, woke, g, wide, la, fit, seal, mid, gr, i1, d, i))
    case Inr{Inl{q}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, _)) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (i => b_way_1(h, n, s, woke, g, wide, la, fit, seal, mid, gr, i1, d, i))
    case Inr{Inr{Inl{q}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, _)) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (i => b_way_2(h, n, s, woke, g, wide, la, fit, seal, mid, gr, i1, d, i))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, _)) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g)))
      (i => b_way_3(h, n, s, woke, g, wide, la, fit, seal, mid, gr, i1, d, i))
    case Inr{Inr{Inr{Inr{q}}}}:
      Empty.absurd(Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, y)) -> {Mo.takes(b_board(h, s, i1), M.Silicon{}, d) == True{} : Bool} -> BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), b_work(h, s, woke, g))), q)

def b_turned(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_b()), f: Turned(z_a(h_z(h)), z_b(h_z(h)), g, z_coal(h_z(h)), z_sand(h_z(h)), s, z_n7(h_z(h)), z_n8(h_z(h)), ds),
  i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, y)), tk: {Mo.takes(b_board(h, s, g), M.Silicon{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(b_work(h, s, woke, g), ds)) : B.Work}) -> BWent(h, 1n+n, v):
  (+j1, eq) = f
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(b_work(h, s, woke, g), ds)), end) : BWent(h, 1n+n, _)
  %Equal.sym(+List<B.Cell>, ds, b_board(h, s, j1), eq) : BWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(b_work(h, s, woke, g), _)))
  b_way(h, n, s, woke, j1, wide, la, fit, seal, mid, gr, g, d, y, near, i, tk)

def b_landed(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h)))), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +seal: Unit, +mid: Unit, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +v: B.Work, +y: B.Way, near: Mo.Near(y, base_b()), l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, y), b_work(h, s, woke, g), v)) -> BWent(h, 1n+n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  b_turned(h, n, s, woke, g, wide, la, fit, seal, mid, gr, v, ds, d, y, near, turned(e_t(h_e(h)), e_l(h_e(h)), z_a(h_z(h)), z_b(h_z(h)), g, z_coal(h_z(h)), z_sand(h_z(h)), s, z_n7(h_z(h)), z_n8(h_z(h)), ds, fl), i, tk, end)

def b_oven(h: Here) -> Ov.Oven:
  +y = h
  Ov.Oven{plan(h_e(y)), e_k(h_e(y)), 1n, near(e_l(h_e(y)), 1n, base_b())}

def b_sound(+h: Here, +n: Nat, +w: B.Work, +i: BWent(h, n, w)) -> Mo.Valves(plan(h_e(h)), B.cells_of(w)):
  (+s, r0) = i
  (+woke, r1) = r0
  (+g, r2) = r1
  +f = r2
  +eq = {bat_is(h, n, w, s, woke, g, f) : {w == b_work(h, s, woke, g) : B.Work}}
  +wide = {bat_wide(h, n, w, s, woke, g, f) : T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h))))}
  +la = {bat_lane(h, n, w, s, woke, g, f) : Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h)))}
  +fit = {bat_fit(h, n, w, s, woke, g, f) : T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h))))}
  +seal = {bat_seal(h, n, w, s, woke, g, f) : Unit}
  +mid = {bat_mid(h, n, w, s, woke, g, f) : Unit}
  +gr = {bat_grew(h, n, w, s, woke, g, f) : BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke)}
  %Equal.sym(B.Work, w, b_work(h, s, woke, g), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))

def b_valves(+h: Here, +n: Nat, +w: B.Work, +i: BWent(h, n, w)) -> Mo.Valves(Ov.parts_of(b_oven(h)), B.cells_of(w)):
  b_sound(h, n, w, i)

def b_pass_on(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: BWent(h, n, w), +y: B.Way, near: Mo.Near(y, Ov.near_of(b_oven(h))), land: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, y), w, v)) -> BWent(h, 1n+n, v):
  (+s, r0) = i
  (+woke, r1) = r0
  (+g, r2) = r1
  +f = r2
  +eq = {bat_is(h, n, w, s, woke, g, f) : {w == b_work(h, s, woke, g) : B.Work}}
  +wide = {bat_wide(h, n, w, s, woke, g, f) : T.Le(T.val(e_o(h_e(h))), Nat.mul(29n, e_u(h_e(h))))}
  +la = {bat_lane(h, n, w, s, woke, g, f) : Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h)))}
  +fit = {bat_fit(h, n, w, s, woke, g, f) : T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h))))}
  +seal = {bat_seal(h, n, w, s, woke, g, f) : Unit}
  +mid = {bat_mid(h, n, w, s, woke, g, f) : Unit}
  +gr = {bat_grew(h, n, w, s, woke, g, f) : BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke)}
  b_landed(h, n, s, woke, g, wide, la, fit, seal, mid, gr, v, y, Lu.from_order(y, B.row_at(B.orders_of(e_l(h_e(h))), 1n), base_b(), near),
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(1n), M.Silicon{}, y), _, v)
      land))

def b_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: BWent(h, n, w), l: Ov.Sends(b_oven(h), w, v)) -> BWent(h, 1n+n, v):
  (+y, l1) = l
  (near, land) = l1
  b_pass_on(h, n, w, v, i, y, near, land)


# ---- The update list after a visit ----

def wake_same(b: Bool, +xs: +List<Nat>, +i: Nat, +k: Nat, +ne: {Or.one(i, k) == 0n : Nat}) -> {Or.tally(M.wake(b, i, xs), k) == Or.tally(xs, k) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      Equal.trans(Nat, Or.tally(M.wake(True{}, i, xs), k), Nat.add(Or.tally(xs, k), Or.one(i, k)), Or.tally(xs, k), Or.count_wake(xs, i, k),
        (%Equal.sym(Nat, Or.one(i, k), 0n, ne) : {Nat.add(Or.tally(xs, k), _) == Or.tally(xs, k) : Nat}
          A.add_zero(Or.tally(xs, k))))

def wake_more(b: Bool, +xs: +List<Nat>, +i: Nat, +ne: {Or.one(i, i) == 1n : Nat}) -> {Or.tally(M.wake(b, i, xs), i) == Nat.add(Or.tally(xs, i), M.ones(b)) : Nat}:
  match b:
    case False{}:
      Equal.sym(Nat, Nat.add(Or.tally(xs, i), 0n), Or.tally(xs, i), A.add_zero(Or.tally(xs, i)))
    case True{}:
      %ne : {Or.tally(M.wake(True{}, i, xs), i) == Nat.add(Or.tally(xs, i), _) : Nat}
      Or.count_wake(xs, i, i)

def wake_len(b: Bool, +xs: +List<Nat>, +i: Nat) -> {M.len(M.wake(b, i, xs)) == Nat.add(M.len(xs), M.ones(b)) : Nat}:
  match b:
    case False{}:
      Equal.sym(Nat, Nat.add(M.len(xs), 0n), M.len(xs), A.add_zero(M.len(xs)))
    case True{}:
      Equal.trans(Nat, M.len(M.wake(True{}, i, xs)), 1n+M.len(xs), Nat.add(M.len(xs), 1n), Or.len_wake(xs, i), plus_one(M.len(xs)))

def wake_all(b: Bool, +xs: +List<Nat>, +i: Nat, +a: Or.All(~known, xs), +g: M.Yes(known(i))) -> Or.All(~known, M.wake(b, i, xs)):
  match b:
    case False{}:
      a
    case True{}:
      Or.all_wake(~known, xs, i, a, g)

def awake_6(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{6n, rest}), +nn: T.Le(nods(s_nap(s)), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), s, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (ord_da(1n+n, z, Con{6n, rest}, o), (ord_qa(1n+n, z, Con{6n, rest}, o), (ord_db(1n+n, z, Con{6n, rest}, o), (ord_qb(1n+n, z, Con{6n, rest}, o), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, [], [Or.tally(rest, 6n), Or.tally(z_done(z), 6n), nods(s_nap(s))], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.K{1n}}, T.Claim{T.V{2n}, T.K{0n}}], [Or.tally(rest, 6n), Or.tally(z_done(z), 6n), nods(s_nap(s)), nods(s_nap(z_coal(z)))], (ord_up_coal(1n+n, z, Con{6n, rest}, o), (nn, Unit{})), {==}), (ord_in_sand(1n+n, z, Con{6n, rest}, o), (ord_up_sand(1n+n, z, Con{6n, rest}, o), (ord_in_out(1n+n, z, Con{6n, rest}, o), (ord_up_out(1n+n, z, Con{6n, rest}, o), (M.snd(M.Yes(known(6n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{6n, rest}, o)), (({==}, ord_done(1n+n, z, Con{6n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.V{2n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(s)), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z)), nods(s_nap(z_coal(z)))], (ord_len(1n+n, z, Con{6n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{0n}, T.K{0n}}], [nods(s_nap(s)), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z)), M.len(rest), n, nods(s_nap(z_coal(z)))], (ord_fuel(1n+n, z, Con{6n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_6(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{6n, rest}), +one: T.Le(1n, nods(s_nap(s))), +top: T.Le(nods(s_nap(s)), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), s, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{6n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{6n, rest}, o)), (ord_db(1n+n, z, Con{6n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 1n), Or.tally(rest, 1n), Or.count_swap(rest, 1n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{6n, rest}, o)), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{2n}}], [Or.tally(M.swap(rest), 6n), Or.tally(z_done(z), 6n), nods(s_nap(s))], (one, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{1n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}], [Or.tally(M.swap(rest), 6n), Or.tally(z_done(z), 6n), nods(s_nap(s)), Or.tally(rest, 6n), nods(s_nap(z_coal(z)))], (A.le_of_eq(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), (ord_up_coal(1n+n, z, Con{6n, rest}, o), (top, Unit{}))), {==}), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{6n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))), 1n)
    ord_up_sand(1n+n, z, Con{6n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{6n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))), 1n)
    ord_up_out(1n+n, z, Con{6n, rest}, o)), (Or.all_swap(~known, rest, M.snd(M.Yes(known(6n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{6n, rest}, o))), (ord_done(1n+n, z, Con{6n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.Plus{T.V{1n}, T.Plus{T.V{8n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{7n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(s)), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z)), M.len(rest), nods(s_nap(z_coal(z)))], (ord_len(1n+n, z, Con{6n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{8n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{5n}, T.V{8n}}, T.Claim{T.V{5n}, T.V{8n}}], [nods(s_nap(s)), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z)), M.len(M.swap(rest)), n, nods(s_nap(z_coal(z))), M.len(rest)], (ord_fuel(1n+n, z, Con{6n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

def awake_2(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{2n, rest}), +nn: T.Le(nods(s_nap(s)), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), z_coal(z), s, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (ord_da(1n+n, z, Con{2n, rest}, o), (ord_qa(1n+n, z, Con{2n, rest}, o), (ord_db(1n+n, z, Con{2n, rest}, o), (ord_qb(1n+n, z, Con{2n, rest}, o), (ord_in_coal(1n+n, z, Con{2n, rest}, o), (ord_up_coal(1n+n, z, Con{2n, rest}, o), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, [], [Or.tally(rest, 2n), Or.tally(z_done(z), 2n), nods(s_nap(s))], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.K{1n}}, T.Claim{T.V{2n}, T.K{0n}}], [Or.tally(rest, 2n), Or.tally(z_done(z), 2n), nods(s_nap(s)), nods(s_nap(z_sand(z)))], (ord_up_sand(1n+n, z, Con{2n, rest}, o), (nn, Unit{})), {==}), (ord_in_out(1n+n, z, Con{2n, rest}, o), (ord_up_out(1n+n, z, Con{2n, rest}, o), (M.snd(M.Yes(known(2n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{2n, rest}, o)), (({==}, ord_done(1n+n, z, Con{2n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.V{3n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(s)), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z)), nods(s_nap(z_sand(z)))], (ord_len(1n+n, z, Con{2n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{1n}, T.K{0n}}], [nods(s_nap(z_coal(z))), nods(s_nap(s)), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z)), M.len(rest), n, nods(s_nap(z_sand(z)))], (ord_fuel(1n+n, z, Con{2n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_2(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{2n, rest}), +one: T.Le(1n, nods(s_nap(s))), +top: T.Le(nods(s_nap(s)), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), z_coal(z), s, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{2n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{2n, rest}, o)), (ord_db(1n+n, z, Con{2n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 1n), Or.tally(rest, 1n), Or.count_swap(rest, 1n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{2n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{2n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))), 1n)
    ord_up_coal(1n+n, z, Con{2n, rest}, o)), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{2n}}], [Or.tally(M.swap(rest), 2n), Or.tally(z_done(z), 2n), nods(s_nap(s))], (one, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{1n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}], [Or.tally(M.swap(rest), 2n), Or.tally(z_done(z), 2n), nods(s_nap(s)), Or.tally(rest, 2n), nods(s_nap(z_sand(z)))], (A.le_of_eq(Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)), (ord_up_sand(1n+n, z, Con{2n, rest}, o), (top, Unit{}))), {==}), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{2n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))), 1n)
    ord_up_out(1n+n, z, Con{2n, rest}, o)), (Or.all_swap(~known, rest, M.snd(M.Yes(known(2n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{2n, rest}, o))), (ord_done(1n+n, z, Con{2n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{8n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{7n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(s)), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z)), M.len(rest), nods(s_nap(z_sand(z)))], (ord_len(1n+n, z, Con{2n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{8n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{5n}, T.V{8n}}, T.Claim{T.V{5n}, T.V{8n}}], [nods(s_nap(z_coal(z))), nods(s_nap(s)), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z)), M.len(M.swap(rest)), n, nods(s_nap(z_sand(z))), M.len(rest)], (ord_fuel(1n+n, z, Con{2n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

def awake_4(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{4n, rest}), +nn: T.Le(nods(s_nap(s)), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), s, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (ord_da(1n+n, z, Con{4n, rest}, o), (ord_qa(1n+n, z, Con{4n, rest}, o), (ord_db(1n+n, z, Con{4n, rest}, o), (ord_qb(1n+n, z, Con{4n, rest}, o), (ord_in_coal(1n+n, z, Con{4n, rest}, o), (ord_up_coal(1n+n, z, Con{4n, rest}, o), (ord_in_sand(1n+n, z, Con{4n, rest}, o), (ord_up_sand(1n+n, z, Con{4n, rest}, o), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, [], [Or.tally(rest, 4n), Or.tally(z_done(z), 4n), nods(s_nap(s))], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.K{1n}}, T.Claim{T.V{2n}, T.K{0n}}], [Or.tally(rest, 4n), Or.tally(z_done(z), 4n), nods(s_nap(s)), nods(s_nap(z_out(z)))], (ord_up_out(1n+n, z, Con{4n, rest}, o), (nn, Unit{})), {==}), (M.snd(M.Yes(known(4n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{4n, rest}, o)), (({==}, ord_done(1n+n, z, Con{4n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.V{4n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(z_n7(z)), nods(z_n8(z)), nods(s_nap(z_out(z)))], (ord_len(1n+n, z, Con{4n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{2n}, T.K{0n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(z_n7(z)), nods(z_n8(z)), M.len(rest), n, nods(s_nap(z_out(z)))], (ord_fuel(1n+n, z, Con{4n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_4(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{4n, rest}), +one: T.Le(1n, nods(s_nap(s))), +top: T.Le(nods(s_nap(s)), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), s, z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{4n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{4n, rest}, o)), (ord_db(1n+n, z, Con{4n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 1n), Or.tally(rest, 1n), Or.count_swap(rest, 1n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{4n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{4n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))), 1n)
    ord_up_coal(1n+n, z, Con{4n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{4n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))), 1n)
    ord_up_sand(1n+n, z, Con{4n, rest}, o)), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{2n}}], [Or.tally(M.swap(rest), 4n), Or.tally(z_done(z), 4n), nods(s_nap(s))], (one, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{1n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}], [Or.tally(M.swap(rest), 4n), Or.tally(z_done(z), 4n), nods(s_nap(s)), Or.tally(rest, 4n), nods(s_nap(z_out(z)))], (A.le_of_eq(Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)), (ord_up_out(1n+n, z, Con{4n, rest}, o), (top, Unit{}))), {==}), (Or.all_swap(~known, rest, M.snd(M.Yes(known(4n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{4n, rest}, o))), (ord_done(1n+n, z, Con{4n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{8n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{7n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(z_n7(z)), nods(z_n8(z)), M.len(rest), nods(s_nap(z_out(z)))], (ord_len(1n+n, z, Con{4n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{8n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{5n}, T.V{8n}}, T.Claim{T.V{5n}, T.V{8n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(z_n7(z)), nods(z_n8(z)), M.len(M.swap(rest)), n, nods(s_nap(z_out(z))), M.len(rest)], (ord_fuel(1n+n, z, Con{4n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

def awake_7(+n: Nat, +z: Z, +rest: +List<Nat>, +k: Nat, +o: Ord(1n+n, z, Con{7n, rest}), +nn: T.Le(nods(k), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), k, z_n8(z), Con{7n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (ord_da(1n+n, z, Con{7n, rest}, o), (ord_qa(1n+n, z, Con{7n, rest}, o), (ord_db(1n+n, z, Con{7n, rest}, o), (ord_qb(1n+n, z, Con{7n, rest}, o), (ord_in_coal(1n+n, z, Con{7n, rest}, o), (ord_up_coal(1n+n, z, Con{7n, rest}, o), (ord_in_sand(1n+n, z, Con{7n, rest}, o), (ord_up_sand(1n+n, z, Con{7n, rest}, o), (ord_in_out(1n+n, z, Con{7n, rest}, o), (ord_up_out(1n+n, z, Con{7n, rest}, o), (M.snd(M.Yes(known(7n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{7n, rest}, o)), (({==}, ord_done(1n+n, z, Con{7n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{7n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.V{5n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(k), nods(z_n8(z)), nods(z_n7(z))], (ord_len(1n+n, z, Con{7n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{3n}, T.K{0n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(k), nods(z_n8(z)), M.len(rest), n, nods(z_n7(z))], (ord_fuel(1n+n, z, Con{7n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_7(+n: Nat, +z: Z, +rest: +List<Nat>, +k: Nat, +o: Ord(1n+n, z, Con{7n, rest}), +one: T.Le(1n, nods(k)), +top: T.Le(nods(k), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), k, z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{7n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{7n, rest}, o)), (ord_db(1n+n, z, Con{7n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 1n), Or.tally(rest, 1n), Or.count_swap(rest, 1n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{7n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{7n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))), 1n)
    ord_up_coal(1n+n, z, Con{7n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{7n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))), 1n)
    ord_up_sand(1n+n, z, Con{7n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{7n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))), 1n)
    ord_up_out(1n+n, z, Con{7n, rest}, o)), (Or.all_swap(~known, rest, M.snd(M.Yes(known(7n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{7n, rest}, o))), (ord_done(1n+n, z, Con{7n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{8n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{7n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(k), nods(z_n8(z)), M.len(rest), nods(z_n7(z))], (ord_len(1n+n, z, Con{7n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{8n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{5n}, T.V{8n}}, T.Claim{T.V{5n}, T.V{8n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(k), nods(z_n8(z)), M.len(M.swap(rest)), n, nods(z_n7(z)), M.len(rest)], (ord_fuel(1n+n, z, Con{7n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

def awake_8(+n: Nat, +z: Z, +rest: +List<Nat>, +k: Nat, +o: Ord(1n+n, z, Con{8n, rest}), +nn: T.Le(nods(k), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), k, Con{8n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (ord_da(1n+n, z, Con{8n, rest}, o), (ord_qa(1n+n, z, Con{8n, rest}, o), (ord_db(1n+n, z, Con{8n, rest}, o), (ord_qb(1n+n, z, Con{8n, rest}, o), (ord_in_coal(1n+n, z, Con{8n, rest}, o), (ord_up_coal(1n+n, z, Con{8n, rest}, o), (ord_in_sand(1n+n, z, Con{8n, rest}, o), (ord_up_sand(1n+n, z, Con{8n, rest}, o), (ord_in_out(1n+n, z, Con{8n, rest}, o), (ord_up_out(1n+n, z, Con{8n, rest}, o), (M.snd(M.Yes(known(8n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{8n, rest}, o)), (({==}, ord_done(1n+n, z, Con{8n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{7n}}}}}}}, T.K{8n}}, T.Claim{T.V{6n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(k), nods(z_n8(z))], (ord_len(1n+n, z, Con{8n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{7n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{4n}, T.K{0n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(k), M.len(rest), n, nods(z_n8(z))], (ord_fuel(1n+n, z, Con{8n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_8(+n: Nat, +z: Z, +rest: +List<Nat>, +k: Nat, +o: Ord(1n+n, z, Con{8n, rest}), +one: T.Le(1n, nods(k)), +top: T.Le(nods(k), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), k, z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{8n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{8n, rest}, o)), (ord_db(1n+n, z, Con{8n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 1n), Or.tally(rest, 1n), Or.count_swap(rest, 1n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{8n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{8n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))), 1n)
    ord_up_coal(1n+n, z, Con{8n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{8n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))), 1n)
    ord_up_sand(1n+n, z, Con{8n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{8n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))))), 1n)
    ord_up_out(1n+n, z, Con{8n, rest}, o)), (Or.all_swap(~known, rest, M.snd(M.Yes(known(8n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{8n, rest}, o))), (ord_done(1n+n, z, Con{8n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{8n}}}}}}}, T.K{8n}}, T.Claim{T.V{6n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{7n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(k), M.len(rest), nods(z_n8(z))], (ord_len(1n+n, z, Con{8n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{7n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{8n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{5n}, T.V{8n}}, T.Claim{T.V{5n}, T.V{8n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(k), M.len(M.swap(rest)), n, nods(z_n8(z)), M.len(rest)], (ord_fuel(1n+n, z, Con{8n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

# It was listed, so it was not seen yet, and is not listed again.
def once_more(x: Nat, y: Nat, +h: {Nat.add(1n+x, y) == 1n : Nat}) -> {Nat.add(x, 1n) == 1n : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+r:
      Empty.absurd({Nat.add(1n+r, 1n) == 1n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), Nat.add(2n+r, y), 1n, h)))

def once_seen(x: Nat, y: Nat, +d: Nat, +h: {Nat.add(1n+x, y) == 1n : Nat}, +k: {d == y : Nat}) -> {1n+d == 1n : Nat}:
  match x y:
    case 0n 0n:
      %Equal.sym(Nat, d, 0n, k) : {1n+_ == 1n : Nat}
      {==}
    case 0n 1n+r:
      Empty.absurd({1n+d == 1n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), 2n+r, 1n, h)))
    case 1n+r +y2:
      Empty.absurd({1n+d == 1n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), Nat.add(2n+r, y2), 1n, h)))

# The nap of the smelter's belt went over to the list, if it woke.
def cooked_a(+n: Nat, +z: Z, +rest: +List<Nat>, +p: Pot, +s: Strip, +woke: Bool, +o: Ord(1n+n, z, Con{0n, rest}), +sp: {p_seen(p) == True{} : Bool},
  +fore: T.Le(Nat.add(nods(s_nap(s)), M.ones(woke)), nods(s_nap(z_out(z)))), +back: T.Le(nods(s_nap(z_out(z))), Nat.add(nods(s_nap(s)), M.ones(woke)))) -> Ord(n, Z{p, z_b(z), z_f(z), z_coal(z), z_sand(z), s, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}, M.wake(woke, 4n, rest)):
  ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {1n+Or.tally(z_done(z), 0n) == M.ones(_) : Nat}
    once_seen(Or.tally(rest, 0n), M.ones(p_seen(z_a(z))), Or.tally(z_done(z), 0n), ord_qa(1n+n, z, Con{0n, rest}, o), ord_da(1n+n, z, Con{0n, rest}, o))), ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {Nat.add(Or.tally(M.wake(woke, 4n, rest), 0n), M.ones(_)) == 1n : Nat}
    %Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 0n), Or.tally(rest, 0n), wake_same(woke, rest, 4n, 0n, {==})) : {Nat.add(_, 1n) == 1n : Nat}
    once_more(Or.tally(rest, 0n), M.ones(p_seen(z_a(z))), ord_qa(1n+n, z, Con{0n, rest}, o))), (ord_db(1n+n, z, Con{0n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 1n), Or.tally(rest, 1n), wake_same(woke, rest, 4n, 1n, {==})) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{0n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 6n), Or.tally(rest, 6n), wake_same(woke, rest, 4n, 6n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{0n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 6n), Or.tally(rest, 6n), wake_same(woke, rest, 4n, 6n, {==})) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))), 1n)
    ord_up_coal(1n+n, z, Con{0n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 2n), Or.tally(rest, 2n), wake_same(woke, rest, 4n, 2n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{0n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 2n), Or.tally(rest, 2n), wake_same(woke, rest, 4n, 2n, {==})) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))), 1n)
    ord_up_sand(1n+n, z, Con{0n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 4n), Nat.add(Or.tally(rest, 4n), M.ones(woke)), wake_more(woke, rest, 4n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(s)))))
    T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Plus{T.V{3n}, T.V{1n}}}], [Or.tally(rest, 4n), M.ones(woke), Or.tally(z_done(z), 4n), nods(s_nap(s)), nods(s_nap(z_out(z)))], (ord_in_out(1n+n, z, Con{0n, rest}, o), (back, Unit{})), {==})), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 4n), Nat.add(Or.tally(rest, 4n), M.ones(woke)), wake_more(woke, rest, 4n, {==})) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(s)))), 1n)
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.K{1n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{4n}}], [Or.tally(rest, 4n), M.ones(woke), Or.tally(z_done(z), 4n), nods(s_nap(s)), nods(s_nap(z_out(z)))], (ord_up_out(1n+n, z, Con{0n, rest}, o), (fore, Unit{})), {==})), (wake_all(woke, rest, 4n, M.snd(M.Yes(known(0n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{0n, rest}, o)), {==}), (({==}, ord_done(1n+n, z, Con{0n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{8n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.Plus{T.V{4n}, T.V{9n}}, T.V{8n}}, T.Claim{T.V{0n}, T.Plus{T.V{7n}, T.V{9n}}}], [M.len(M.wake(woke, 4n, rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(z_n7(z)), nods(z_n8(z)), M.len(rest), nods(s_nap(z_out(z))), M.ones(woke)], (ord_len(1n+n, z, Con{0n, rest}, o), (fore, (A.le_of_eq(M.len(M.wake(woke, 4n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 4n)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{8n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.Plus{T.V{2n}, T.V{9n}}, T.V{7n}}, T.Claim{T.Plus{T.V{2n}, T.V{9n}}, T.V{7n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{5n}, T.Plus{T.V{8n}, T.V{9n}}}, T.Claim{T.V{5n}, T.Plus{T.V{8n}, T.V{9n}}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(z_n7(z)), nods(z_n8(z)), M.len(M.wake(woke, 4n, rest)), n, nods(s_nap(z_out(z))), M.len(rest), M.ones(woke)], (ord_fuel(1n+n, z, Con{0n, rest}, o), (fore, (fore, (T.bit_le(Nat.is_eq(s_nap(z_out(z)), 60n)), (A.le_of_eq(M.len(M.wake(woke, 4n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 4n)), (A.le_of_eq(M.len(M.wake(woke, 4n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 4n)), Unit{})))))), {==}))))))))))))))

# The nap of the smelter's belt went over to the list, if it woke.
def cooked_b(+n: Nat, +z: Z, +rest: +List<Nat>, +p: Pot, +s: Strip, +woke: Bool, +o: Ord(1n+n, z, Con{1n, rest}), +sp: {p_seen(p) == True{} : Bool},
  +fore: T.Le(Nat.add(nods(s_nap(s)), M.ones(woke)), nods(s_nap(z_out(z)))), +back: T.Le(nods(s_nap(z_out(z))), Nat.add(nods(s_nap(s)), M.ones(woke)))) -> Ord(n, Z{z_a(z), p, z_f(z), z_coal(z), z_sand(z), s, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}, M.wake(woke, 4n, rest)):
  (ord_da(1n+n, z, Con{1n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 0n), Or.tally(rest, 0n), wake_same(woke, rest, 4n, 0n, {==})) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{1n, rest}, o)), ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {1n+Or.tally(z_done(z), 1n) == M.ones(_) : Nat}
    once_seen(Or.tally(rest, 1n), M.ones(p_seen(z_b(z))), Or.tally(z_done(z), 1n), ord_qb(1n+n, z, Con{1n, rest}, o), ord_db(1n+n, z, Con{1n, rest}, o))), ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {Nat.add(Or.tally(M.wake(woke, 4n, rest), 1n), M.ones(_)) == 1n : Nat}
    %Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 1n), Or.tally(rest, 1n), wake_same(woke, rest, 4n, 1n, {==})) : {Nat.add(_, 1n) == 1n : Nat}
    once_more(Or.tally(rest, 1n), M.ones(p_seen(z_b(z))), ord_qb(1n+n, z, Con{1n, rest}, o))), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 6n), Or.tally(rest, 6n), wake_same(woke, rest, 4n, 6n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{1n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 6n), Or.tally(rest, 6n), wake_same(woke, rest, 4n, 6n, {==})) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_coal(z))))), 1n)
    ord_up_coal(1n+n, z, Con{1n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 2n), Or.tally(rest, 2n), wake_same(woke, rest, 4n, 2n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{1n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 2n), Or.tally(rest, 2n), wake_same(woke, rest, 4n, 2n, {==})) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z))))), 1n)
    ord_up_sand(1n+n, z, Con{1n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 4n), Nat.add(Or.tally(rest, 4n), M.ones(woke)), wake_more(woke, rest, 4n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(s)))))
    T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Plus{T.V{3n}, T.V{1n}}}], [Or.tally(rest, 4n), M.ones(woke), Or.tally(z_done(z), 4n), nods(s_nap(s)), nods(s_nap(z_out(z)))], (ord_in_out(1n+n, z, Con{1n, rest}, o), (back, Unit{})), {==})), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 4n), Nat.add(Or.tally(rest, 4n), M.ones(woke)), wake_more(woke, rest, 4n, {==})) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(s)))), 1n)
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.K{1n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{4n}}], [Or.tally(rest, 4n), M.ones(woke), Or.tally(z_done(z), 4n), nods(s_nap(s)), nods(s_nap(z_out(z)))], (ord_up_out(1n+n, z, Con{1n, rest}, o), (fore, Unit{})), {==})), (wake_all(woke, rest, 4n, M.snd(M.Yes(known(1n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{1n, rest}, o)), {==}), (({==}, ord_done(1n+n, z, Con{1n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{8n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, T.Claim{T.Plus{T.V{4n}, T.V{9n}}, T.V{8n}}, T.Claim{T.V{0n}, T.Plus{T.V{7n}, T.V{9n}}}], [M.len(M.wake(woke, 4n, rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(z_n7(z)), nods(z_n8(z)), M.len(rest), nods(s_nap(z_out(z))), M.ones(woke)], (ord_len(1n+n, z, Con{1n, rest}, o), (fore, (A.le_of_eq(M.len(M.wake(woke, 4n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 4n)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{8n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.Plus{T.V{2n}, T.V{9n}}, T.V{7n}}, T.Claim{T.Plus{T.V{2n}, T.V{9n}}, T.V{7n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{5n}, T.Plus{T.V{8n}, T.V{9n}}}, T.Claim{T.V{5n}, T.Plus{T.V{8n}, T.V{9n}}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(z_n7(z)), nods(z_n8(z)), M.len(M.wake(woke, 4n, rest)), n, nods(s_nap(z_out(z))), M.len(rest), M.ones(woke)], (ord_fuel(1n+n, z, Con{1n, rest}, o), (fore, (fore, (T.bit_le(Nat.is_eq(s_nap(z_out(z)), 60n)), (A.le_of_eq(M.len(M.wake(woke, 4n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 4n)), (A.le_of_eq(M.len(M.wake(woke, 4n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 4n)), Unit{})))))), {==}))))))))))))))

def idle_9(+n: Nat, +z: Z, +rest: +List<Nat>, +o: Ord(1n+n, z, Con{9n, rest})) -> Ord(n, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{9n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (ord_da(1n+n, z, Con{9n, rest}, o), (ord_qa(1n+n, z, Con{9n, rest}, o), (ord_db(1n+n, z, Con{9n, rest}, o), (ord_qb(1n+n, z, Con{9n, rest}, o), (ord_in_coal(1n+n, z, Con{9n, rest}, o), (ord_up_coal(1n+n, z, Con{9n, rest}, o), (ord_in_sand(1n+n, z, Con{9n, rest}, o), (ord_up_sand(1n+n, z, Con{9n, rest}, o), (ord_in_out(1n+n, z, Con{9n, rest}, o), (ord_up_out(1n+n, z, Con{9n, rest}, o), (M.snd(M.Yes(known(9n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{9n, rest}, o)), (({==}, ord_done(1n+n, z, Con{9n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.K{8n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z))], (ord_len(1n+n, z, Con{9n, rest}, o), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{6n}}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(z_n7(z)), nods(z_n8(z)), M.len(rest), n], (ord_fuel(1n+n, z, Con{9n, rest}, o), Unit{}), {==}))))))))))))))


# ---- What a smelter's update does to the facts ----

def Honest(t: M.Timing, +x: Nat, +y: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(x, y)

def forty(+m: Nat, +h: T.Le(m, 0n)) -> T.Le(Nat.mul(40n, m), 0n):
  A.mul_le_mul_l(40n, m, 0n, h)

def few(m: Nat, +h: T.Le(Nat.mul(40n, m), 144n)) -> T.Le(m, 3n):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n++r:
      Empty.absurd(T.Le(4n+r, 3n), A.false_true(A.le_trans(160n, Nat.mul(40n, 4n+r), 144n, A.mul_le_mul_l(40n, 4n, 4n+r, A.zero_le(r)), h)))

def heavy_c(+x: Nat, +l: Nat, +h: T.Le(x, 13n), +k: T.Le(l, 78n)) -> T.Le(Nat.add(Nat.mul(40n, x), l), 598n):
  A.add_le_add(Nat.mul(40n, x), 520n, l, 78n, A.mul_le_mul_l(40n, x, 13n, h), k)

def heavy_s(+x: Nat, +l: Nat, +h: T.Le(x, 14n), +k: T.Le(l, 78n)) -> T.Le(Nat.add(Nat.mul(20n, x), l), 358n):
  A.add_le_add(Nat.mul(20n, x), 280n, l, 78n, A.mul_le_mul_l(20n, x, 14n, h), k)

def cold(warm: Bool, +m: Nat, +cx: Nat, +e: {Bool.and(warm, Nat.is_lt(m, 10n)) == False{} : Bool}, +le: T.Le(m, 3n), w: St.OneOf({warm == True{} : Bool}, T.Le(cx, 598n))) -> T.Le(cx, 598n):
  match warm w:
    case False{} Inl{x}:
      Empty.absurd(T.Le(cx, 598n), A.false_true(x))
    case False{} Inr{x}:
      x
    case True{} Inr{x}:
      x
    case True{} Inl{x}:
      Empty.absurd(T.Le(cx, 598n), A.false_true(A.le_trans(10n, m, 3n, A.le_of_lt_false(m, 10n, e), le)))

def unseen(b: Bool, +x: Nat, +h: {Nat.add(1n+x, M.ones(b)) == 1n : Nat}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(A.le_trans(2n, 2n+x, 1n, A.zero_le(x), (%A.add_comm(x, 1n) : T.Le(1n+_, 1n)
        A.le_of_eq(1n+Nat.add(x, 1n), 1n, h)))))

def shift_start(+t: M.Timing, seen: Bool, +did: Nat, +p0: U32, +p: U32, +no: {seen == False{} : Bool}, x: Shift(t, seen, did, p0, p)) -> M.Both({did == 0n : Nat}, {p == p0 : U32}):
  match seen:
    case False{}:
      x
    case True{}:
      Empty.absurd(M.Both({did == 0n : Nat}, {p == p0 : U32}), A.true_false(no))

def shift_go(+t: M.Timing, +did: Nat, +p0: U32, +p: U32, +q: U32, +e: {p == p0 : U32}, x: St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p) : U32}), M.Both({did == 0n : Nat}, {q == p : U32}))) -> Shift(t, True{}, did, p0, q):
  %e : Shift(t, True{}, did, _, q)
  x

def ones_le(+b: Bool) -> T.Le(M.ones(b), 1n):
  T.bit_le(b)

def bare_row(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, r: Dr.Row(o, v, c, it, d, load), +none: {Dr.many(d) == 0n : Nat}) -> {load == M.Empty{} : M.Load}:
  match d load:
    case Dr.D0{} M.Empty{}:
      {==}
    case Dr.D0{} M.One{+a, +p}:
      Empty.absurd({M.One{a, p} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Two{+a, +p, +b, +q}:
      Empty.absurd({M.Two{a, p, b, q} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Three{+a, +p, +b, +q, +k, +w}:
      Empty.absurd({M.Three{a, p, b, q, k, w} == M.Empty{} : M.Load}, r)
    case Dr.D1{e} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 1n, 0n, none)))
    case Dr.D2{e, f} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 2n, 0n, none)))
    case Dr.D3{e, f, h} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 3n, 0n, none)))

def draw_on(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +d: Nat, +s: Strip, +ah: Nat, +ah2: Nat, +le: T.Le(y, y2), +at: T.Le(ah, ah2), x: Drawing(e, p, full, a, h, y, d, s, ah)) -> Drawing(e, p, full, a, h, y2, d, s, ah2):
  match x:
    case Inl{z}:
      (g, low) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s)), y2, le, g), low)}
    case Inr{z}:
      (g, some) = z
      Inr{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 1n+d, Dr.rear(s_due(s)), y2, le, g), A.le_trans(1n, ah, ah2, some, at))}

def kept_on(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat, +did2: Nat, +left2: Nat, +si2: Nat, +fin: Nat, +a: Honest(t, Nat.add(did2, left2), Nat.add(Nat.add(did, left), Nat.mul(40n, fin))), +b: T.Le(Nat.add(si, fin), si2),
  +x: Kept(t, h0, did, left, si)) -> Kept(t, h0, did2, left2, si2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      +m = {A.mul_le_mul_l(40n, Nat.add(si, fin), si2, b) : T.Le(Nat.mul(40n, Nat.add(si, fin)), Nat.mul(40n, si2))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{40n, T.V{3n}}, T.K{78n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.Times{40n, T.V{6n}}, T.K{78n}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{40n, T.V{7n}}}}, T.Claim{T.Times{40n, T.Plus{T.V{6n}, T.V{7n}}}, T.Times{40n, T.V{3n}}}], [h0, did2, left2, si2, did, left, si, fin], (x, (a, (m, Unit{}))), {==})

def honest_le(t: M.Timing, +x: Nat, +y: Nat, +x2: Nat, +y2: Nat, +a: T.Le(Nat.add(x2, y), Nat.add(x, y2)), +h: Honest(t, x, y)) -> Honest(t, x2, y2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.V{2n}}], [x2, y2, y, x], (a, (h, Unit{})), {==})

# ---- The outlet's belt after a smelter ----

def soft(fire: Bool, seen: Bool, +made: Nat, +v: Bool, +lag: Nat, +room: Nat, x: Wait(fire, seen, made, v, lag, room)) -> St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(room, Nat.add(M.ones(v), lag)))):
  match fire seen x:
    case True{} True{} Inl{y}:
      Inl{y}
    case True{} True{} Inr{y}:
      Inr{T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.V{1n}}}], [room, M.ones(v), lag], (y, Unit{}), {==})}
    case True{} False{} y:
      y
    case False{} True{} y:
      y
    case False{} False{} y:
      y

def more_two(+a: Nat, +b: Nat, +x: Nat, +y: T.Le(9n, Nat.add(a, x)), +le: T.Le(a, b)) -> T.Le(9n, Nat.add(b, x)):
  A.le_trans(9n, Nat.add(a, x), Nat.add(b, x), y, A.add_le_add_r(a, b, x, le))

def one_wait(+made: Nat, +a: Nat, +b: Nat, +x: Nat, +le: T.Le(a, b), y: St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(a, x)))) -> St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(b, x))):
  match y:
    case Inl{z}:
      Inl{z}
    case Inr{+z}:
      Inr{more_two(a, b, x, z, le)}

def wait_on(fire: Bool, seen: Bool, +made: Nat, +v: Bool, +lag: Nat, +a: Nat, +b: Nat, +le: T.Le(a, b), x: Wait(fire, seen, made, v, lag, a)) -> Wait(fire, seen, made, v, lag, b):
  match fire seen:
    case True{} True{}:
      one_wait(made, a, b, M.ones(v), le, x)
    case True{} False{}:
      one_wait(made, a, b, Nat.add(M.ones(v), lag), le, x)
    case False{} True{}:
      one_wait(made, a, b, Nat.add(M.ones(v), lag), le, x)
    case False{} False{}:
      one_wait(made, a, b, Nat.add(M.ones(v), lag), le, x)

def far_wait(fire: Bool, +made: Nat, +v: Bool, +lag: Nat, +b: Nat, +far: T.Le(9n, b)) -> Wait(fire, True{}, made, v, lag, b):
  match fire:
    case True{}:
      Inr{A.le_trans(9n, b, Nat.add(b, M.ones(v)), far, A.le_add_r(b, M.ones(v)))}
    case False{}:
      Inr{A.le_trans(9n, b, Nat.add(b, Nat.add(M.ones(v), lag)), far, A.le_add_r(b, Nat.add(M.ones(v), lag)))}

def none_wait(fire: Bool, +made: Nat, +v: Bool, +lag: Nat, +b: Nat, +no: {made == 0n : Nat}) -> Wait(fire, True{}, made, v, lag, b):
  match fire:
    case True{}:
      Inl{no}
    case False{}:
      Inl{no}

def less_none(m: Nat, +k: Nat, +le: T.Le(m, k), +no: {k == 0n : Nat}) -> {m == 0n : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+r:
      Empty.absurd({1n+r == 0n : Nat}, A.false_true((%no : T.Le(1n+r, _)
        le)))

def old_wait(+made: Nat, +m: Nat, +x: Nat, +a: Nat, +b: Nat, +up: T.Le(a, b), +le: T.Le(m, made), y: St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(a, x)))) -> St.OneOf({m == 0n : Nat}, T.Le(9n, Nat.add(b, x))):
  match y:
    case Inl{z}:
      Inl{less_none(m, made, le, z)}
    case Inr{+z}:
      Inr{more_two(a, b, x, z, up)}

# Why silicon waits after a visit: it did before, or the belt has a while to go.
def Why(+fire: Bool, +made: Nat, +m: Nat, +far: Nat) -> Data:
  St.OneOf(M.Both({fire == False{} : Bool}, T.Le(m, made)), St.OneOf({m == 0n : Nat}, T.Le(9n, far)))

def wait_new(fire: Bool, +made: Nat, +m: Nat, +v: Bool, +lag: Nat, +a: Nat, +b: Nat, +up: T.Le(a, b), +was: St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(a, Nat.add(M.ones(v), lag)))), x: Why(fire, made, m, b)) -> Wait(fire, True{}, m, v, lag, b):
  match fire x:
    case False{} Inl{y}:
      (e, le) = y
      old_wait(made, m, Nat.add(M.ones(v), lag), a, b, up, le, was)
    case True{} Inl{y}:
      (e, le) = y
      Empty.absurd(Wait(True{}, True{}, m, v, lag, b), A.true_false(e))
    case True{} Inr{Inl{y}}:
      none_wait(True{}, m, v, lag, b, y)
    case False{} Inr{Inl{y}}:
      none_wait(False{}, m, v, lag, b, y)
    case True{} Inr{Inr{y}}:
      far_wait(True{}, m, v, lag, b, y)
    case False{} Inr{Inr{y}}:
      far_wait(False{}, m, v, lag, b, y)

def once_on(+v: Bool, b: Bool, +ah: Nat, +ah2: Nat, +room: Nat, +at: {ah2 == Nat.add(ah, M.ones(b)) : Nat}, +no: {b == False{} : Bool}, x: St.OneOf({v == False{} : Bool}, St.OneOf({ah == 0n : Nat}, T.Le(10n, room)))) -> St.OneOf({v == False{} : Bool}, St.OneOf({ah2 == 0n : Nat}, T.Le(10n, room))):
  match b x:
    case False{} Inl{y}:
      Inl{y}
    case False{} Inr{Inl{y}}:
      Inr{Inl{Equal.trans(Nat, ah2, Nat.add(ah, 0n), 0n, at, Equal.trans(Nat, Nat.add(ah, 0n), ah, 0n, A.add_zero(ah), y))}}
    case False{} Inr{Inr{y}}:
      Inr{Inr{y}}
    case True{} y:
      Empty.absurd(St.OneOf({v == False{} : Bool}, St.OneOf({ah2 == 0n : Nat}, T.Le(10n, room))), A.true_false(no))

def a_lane_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +la: Lane(o, v, 12n, 28n, M.Silicon{}, s0), +gr: AGrew(o, v, n, s0, s, woke)) -> Lane(o, v, 12n, 28n, M.Silicon{}, s):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : Lane(o, v, 12n, 28n, M.Silicon{}, _)
      la
    case 1n++m:
      anew_lane(o, v, 1n+m, s0, s, woke, gr)

def a_many_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: AGrew(o, v, n, s0, s, woke)) -> {Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Dr.many(s_due(_)) == Nat.add(Dr.many(s_due(s0)), 0n) : Nat}
      Equal.sym(Nat, Nat.add(Dr.many(s_due(s0)), 0n), Dr.many(s_due(s0)), A.add_zero(Dr.many(s_due(s0))))
    case 1n++m:
      anew_many(o, v, 1n+m, s0, s, woke, gr)

def a_nap_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: AGrew(o, v, n, s0, s, woke)) -> {Nat.add(nods(s_nap(s)), M.ones(woke)) == nods(s_nap(s0)) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(nods(s_nap(_)), M.ones(woke)) == nods(s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, False{}, M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(nods(s_nap(s0)), M.ones(_)) == nods(s_nap(s0)) : Nat}
      A.add_zero(nods(s_nap(s0)))
    case 1n++m:
      %Equal.sym(Nat, s_nap(s), 0n, anew_nap(o, v, 1n+m, s0, s, woke, gr)) : {Nat.add(nods(_), M.ones(woke)) == nods(s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, Nat.is_eq(s_nap(s0), 60n), anew_woke(o, v, 1n+m, s0, s, woke, gr)) : {M.ones(_) == nods(s_nap(s0)) : Nat}
      {==}

def a_more(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: AGrew(o, v, n, s0, s, woke)) -> T.Le(s_room(s0), s_room(s)):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : T.Le(s_room(s0), s_room(_))
      A.le_refl(s_room(s0))
    case 1n++m:
      anew_more(o, v, 1n+m, s0, s, woke, gr)

def a_gives(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: AGrew(o, v, n, s0, s, woke), +some: T.Le(1n, n)) -> T.Le(9n, s_room(s)):
  match n:
    case 0n:
      Empty.absurd(T.Le(9n, s_room(s)), A.false_true(some))
    case 1n++m:
      A.le_trans(9n, 10n, s_room(s), {==}, anew_far(o, v, 1n+m, s0, s, woke, gr))

def a_pot_late(+w: Nat, +r2: Nat, +r: Nat, +ov: Nat, +lg: Nat, +ma: Nat, +mb: Nat, +m: Nat, +sp: Nat, +sp2: Nat, +fin: Nat, +flow: T.Le(Nat.mul(40n, Nat.add(m, 1n+w)), Nat.mul(40n, Nat.add(ma, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2),
  +pot: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp, 24n)), +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), +g: T.Le(r2, Nat.add(4n, Nat.mul(12n, 1n+w))), +wt: T.Le(9n, Nat.add(r, Nat.add(ov, lg)))) -> T.Le(Nat.add(Nat.mul(3n, r2), Nat.add(Nat.add(Nat.mul(40n, m), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp2, 24n)):
  T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{24n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{4n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.V{0n}, T.Plus{T.K{4n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.V{0n}, T.Plus{T.K{4n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.Times{40n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{5n}}}}, T.Times{40n, T.Plus{T.V{6n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.Times{40n, T.V{7n}}}, T.V{4n}}, T.Claim{T.Plus{T.Times{3n, T.V{9n}}, T.Plus{T.Plus{T.Times{40n, T.V{6n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{8n}, T.K{24n}}}, T.Claim{T.K{9n}, T.Plus{T.V{9n}, T.Plus{T.V{3n}, T.V{10n}}}}, T.Claim{T.K{9n}, T.Plus{T.V{9n}, T.Plus{T.V{3n}, T.V{10n}}}}, T.Claim{T.K{9n}, T.Plus{T.V{9n}, T.Plus{T.V{3n}, T.V{10n}}}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{10n}, T.K{5n}}, T.Claim{T.V{10n}, T.K{5n}}, T.Claim{T.V{10n}, T.K{5n}}], [r2, m, mb, ov, sp2, w, ma, fin, sp, r, lg], (g, (g, (g, (flow, (grow, (pot, (wt, (wt, (wt, (o1, (o1, (o1, (l5, (l5, (l5, Unit{}))))))))))))))), {==})

def a_pot_new(+w: Nat, +r2: Nat, +r: Nat, +ov: Nat, +lg: Nat, +ma: Nat, +mb: Nat, +m: Nat, +sp: Nat, +sp2: Nat, +fin: Nat, +flow: T.Le(Nat.mul(40n, Nat.add(m, 1n+w)), Nat.mul(40n, Nat.add(ma, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2),
  +pot: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp, 24n)), +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), +g: T.Le(r2, Nat.add(4n, Nat.mul(12n, 1n+w))), +na: T.Le(Nat.mul(40n, ma), 0n), +nb: T.Le(Nat.mul(80n, mb), 0n)) -> T.Le(Nat.add(Nat.mul(3n, r2), Nat.add(Nat.add(Nat.mul(40n, m), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp2, 24n)):
  T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{24n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{4n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.V{0n}, T.Plus{T.K{4n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.V{0n}, T.Plus{T.K{4n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.Times{40n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{5n}}}}, T.Times{40n, T.Plus{T.V{6n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.Times{40n, T.V{7n}}}, T.V{4n}}, T.Claim{T.Times{40n, T.V{6n}}, T.K{0n}}, T.Claim{T.Times{80n, T.V{2n}}, T.K{0n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}], [r2, m, mb, ov, sp2, w, ma, fin, sp], (g, (g, (g, (flow, (grow, (na, (nb, (o1, (o1, (o1, Unit{})))))))))), {==})

def a_pot(+w: Nat, +r2: Nat, +r: Nat, +ov: Nat, +lg: Nat, +ma: Nat, +mb: Nat, +m: Nat, +sp: Nat, +sp2: Nat, +fin: Nat, +flow: T.Le(Nat.mul(40n, Nat.add(m, 1n+w)), Nat.mul(40n, Nat.add(ma, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2),
  +pot: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp, 24n)), +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), wa: St.OneOf({ma == 0n : Nat}, T.Le(9n, Nat.add(r, Nat.add(ov, lg)))), wb: St.OneOf({mb == 0n : Nat}, T.Le(9n, Nat.add(r, Nat.add(ov, lg)))), rear: St.OneOf(T.Le(r2, Nat.add(4n, Nat.mul(12n, 1n+w))), T.Le(r2, Nat.add(r, Nat.mul(12n, 1n+w))))) -> T.Le(Nat.add(Nat.mul(3n, r2), Nat.add(Nat.add(Nat.mul(40n, m), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp2, 24n)):
  match wa wb rear:
    case Inl{+x} Inl{+y} Inl{+g}:
      a_pot_new(w, r2, r, ov, lg, ma, mb, m, sp, sp2, fin, flow, grow, pot, o1, l5, g, A.mul_le_mul_l(40n, ma, 0n, A.le_of_eq(ma, 0n, x)), A.mul_le_mul_l(80n, mb, 0n, A.le_of_eq(mb, 0n, y)))
    case Inr{+x} y Inl{+g}:
      a_pot_late(w, r2, r, ov, lg, ma, mb, m, sp, sp2, fin, flow, grow, pot, o1, l5, g, x)
    case Inl{+x} Inr{+y} Inl{+g}:
      a_pot_late(w, r2, r, ov, lg, ma, mb, m, sp, sp2, fin, flow, grow, pot, o1, l5, g, y)
    case x y Inr{+g}:
      T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{24n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.Times{12n, T.Plus{T.K{1n}, T.V{6n}}}}}, T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.Times{12n, T.Plus{T.K{1n}, T.V{6n}}}}}, T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.Times{12n, T.Plus{T.K{1n}, T.V{6n}}}}}, T.Claim{T.Times{40n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{6n}}}}, T.Times{40n, T.Plus{T.V{7n}, T.V{8n}}}}, T.Claim{T.Plus{T.V{9n}, T.Times{40n, T.V{8n}}}, T.V{4n}}, T.Claim{T.Plus{T.Times{3n, T.V{5n}}, T.Plus{T.Plus{T.Times{40n, T.V{7n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{9n}, T.K{24n}}}], [r2, m, mb, ov, sp2, r, w, ma, fin, sp], (g, (g, (g, (flow, (grow, (pot, Unit{})))))), {==})

def a_outlet(+o: U32, +u: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +v: Bool, +lg: Nat, +ma: Nat, +mb: Nat, +sp: Nat, +ah: Nat, +pa: Nat, +m: Nat, +sp2: Nat, +ah2: Nat, +fin: Nat, +gr: AGrew(o, u, n, s0, s, woke), +l5: T.Le(lg, 5n),
  +flow: T.Le(Nat.mul(40n, Nat.add(m, n)), Nat.mul(40n, Nat.add(ma, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2), +at: {ah2 == Nat.add(ah, M.ones(woke)) : Nat}, +wa: St.OneOf({ma == 0n : Nat}, T.Le(9n, Nat.add(s_room(s0), Nat.add(M.ones(v), lg)))), +wb: St.OneOf({mb == 0n : Nat}, T.Le(9n, Nat.add(s_room(s0), Nat.add(M.ones(v), lg)))), +old: Outlet(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa)) -> Outlet(s, v, Nat.add(Nat.mul(40n, m), Nat.mul(80n, mb)), sp2, ah2, pa):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : Outlet(_, v, Nat.add(Nat.mul(40n, m), Nat.mul(80n, mb)), sp2, ah2, pa)
      (outlet_fit(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), (outlet_low(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), (T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{24n}}}, [T.Claim{T.Times{40n, T.Plus{T.V{1n}, T.K{0n}}}, T.Times{40n, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{40n, T.V{6n}}}, T.V{4n}}, T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{5n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{7n}, T.K{24n}}}], [s_room(s0), m, mb, M.ones(v), sp2, ma, fin, sp], (flow, (grow, (outlet_pot(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), Unit{}))), {==}), (outlet_past(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), once_on(v, woke, ah, ah2, s_room(s0), at, M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr), outlet_once(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old))))))
    case 1n++w:
      (anew_fit(o, u, 1n+w, s0, s, woke, gr), (Inl{((%Equal.sym(Nat, Dr.many(s_due(s)), Nat.add(Dr.many(s_due(s0)), 1n+w), anew_many(o, u, 1n+w, s0, s, woke, gr)) : T.Le(1n, _)
          A.le_trans(1n, 1n+w, Nat.add(Dr.many(s_due(s0)), 1n+w), A.zero_le(w), A.le_add_l(Dr.many(s_due(s0)), 1n+w))), A.le_trans(9n, 10n, s_room(s), {==}, anew_far(o, u, 1n+w, s0, s, woke, gr)))}, (a_pot(w, s_room(s), s_room(s0), M.ones(v), lg, ma, mb, m, sp, sp2, fin, flow, grow, outlet_pot(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), T.bit_le(v), l5, wa, wb, anew_rear(o, u, 1n+w, s0, s, woke, gr)),
        (outlet_past(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), Inr{Inr{anew_far(o, u, 1n+w, s0, s, woke, gr)}}))))

def b_lane_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +la: Lane(o, v, 12n, 28n, M.Silicon{}, s0), +gr: BGrew(o, v, n, s0, s, woke)) -> Lane(o, v, 12n, 28n, M.Silicon{}, s):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : Lane(o, v, 12n, 28n, M.Silicon{}, _)
      la
    case 1n++m:
      bnew_lane(o, v, 1n+m, s0, s, woke, gr)

def b_many_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: BGrew(o, v, n, s0, s, woke)) -> {Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Dr.many(s_due(_)) == Nat.add(Dr.many(s_due(s0)), 0n) : Nat}
      Equal.sym(Nat, Nat.add(Dr.many(s_due(s0)), 0n), Dr.many(s_due(s0)), A.add_zero(Dr.many(s_due(s0))))
    case 1n++m:
      bnew_many(o, v, 1n+m, s0, s, woke, gr)

def b_nap_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: BGrew(o, v, n, s0, s, woke)) -> {Nat.add(nods(s_nap(s)), M.ones(woke)) == nods(s_nap(s0)) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(nods(s_nap(_)), M.ones(woke)) == nods(s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, False{}, M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(nods(s_nap(s0)), M.ones(_)) == nods(s_nap(s0)) : Nat}
      A.add_zero(nods(s_nap(s0)))
    case 1n++m:
      %Equal.sym(Nat, s_nap(s), 0n, bnew_nap(o, v, 1n+m, s0, s, woke, gr)) : {Nat.add(nods(_), M.ones(woke)) == nods(s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, Nat.is_eq(s_nap(s0), 60n), bnew_woke(o, v, 1n+m, s0, s, woke, gr)) : {M.ones(_) == nods(s_nap(s0)) : Nat}
      {==}

def b_more(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: BGrew(o, v, n, s0, s, woke)) -> T.Le(s_room(s0), s_room(s)):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : T.Le(s_room(s0), s_room(_))
      A.le_refl(s_room(s0))
    case 1n++m:
      bnew_more(o, v, 1n+m, s0, s, woke, gr)

def b_gives(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: BGrew(o, v, n, s0, s, woke), +some: T.Le(1n, n)) -> T.Le(9n, s_room(s)):
  match n:
    case 0n:
      Empty.absurd(T.Le(9n, s_room(s)), A.false_true(some))
    case 1n++m:
      A.le_trans(9n, 10n, s_room(s), {==}, bnew_far(o, v, 1n+m, s0, s, woke, gr))

def b_pot_late(+w: Nat, +r2: Nat, +r: Nat, +ov: Nat, +lg: Nat, +ma: Nat, +mb: Nat, +m: Nat, +sp: Nat, +sp2: Nat, +fin: Nat, +flow: T.Le(Nat.mul(80n, Nat.add(m, 1n+w)), Nat.mul(80n, Nat.add(mb, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(80n, fin)), sp2),
  +pot: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp, 24n)), +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), +g: T.Le(r2, Nat.add(17n, Nat.mul(12n, 1n+w))), +wt: T.Le(9n, Nat.add(r, Nat.add(ov, lg)))) -> T.Le(Nat.add(Nat.mul(3n, r2), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, m)), Nat.mul(3n, ov))), Nat.add(sp2, 24n)):
  T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{24n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.Times{80n, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{5n}}}}, T.Times{80n, T.Plus{T.V{6n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.Times{80n, T.V{7n}}}, T.V{4n}}, T.Claim{T.Plus{T.Times{3n, T.V{9n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{6n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{8n}, T.K{24n}}}, T.Claim{T.K{9n}, T.Plus{T.V{9n}, T.Plus{T.V{3n}, T.V{10n}}}}, T.Claim{T.K{9n}, T.Plus{T.V{9n}, T.Plus{T.V{3n}, T.V{10n}}}}, T.Claim{T.K{9n}, T.Plus{T.V{9n}, T.Plus{T.V{3n}, T.V{10n}}}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{10n}, T.K{5n}}, T.Claim{T.V{10n}, T.K{5n}}, T.Claim{T.V{10n}, T.K{5n}}], [r2, ma, m, ov, sp2, w, mb, fin, sp, r, lg], (g, (g, (g, (flow, (grow, (pot, (wt, (wt, (wt, (o1, (o1, (o1, (l5, (l5, (l5, Unit{}))))))))))))))), {==})

def b_pot_new(+w: Nat, +r2: Nat, +r: Nat, +ov: Nat, +lg: Nat, +ma: Nat, +mb: Nat, +m: Nat, +sp: Nat, +sp2: Nat, +fin: Nat, +flow: T.Le(Nat.mul(80n, Nat.add(m, 1n+w)), Nat.mul(80n, Nat.add(mb, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(80n, fin)), sp2),
  +pot: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp, 24n)), +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), +g: T.Le(r2, Nat.add(17n, Nat.mul(12n, 1n+w))), +na: T.Le(Nat.mul(40n, ma), 0n), +nb: T.Le(Nat.mul(80n, mb), 0n)) -> T.Le(Nat.add(Nat.mul(3n, r2), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, m)), Nat.mul(3n, ov))), Nat.add(sp2, 24n)):
  T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{24n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{1n}, T.V{5n}}}}}, T.Claim{T.Times{80n, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{5n}}}}, T.Times{80n, T.Plus{T.V{6n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{8n}, T.Times{80n, T.V{7n}}}, T.V{4n}}, T.Claim{T.Times{40n, T.V{1n}}, T.K{0n}}, T.Claim{T.Times{80n, T.V{6n}}, T.K{0n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}], [r2, ma, m, ov, sp2, w, mb, fin, sp], (g, (g, (g, (flow, (grow, (na, (nb, (o1, (o1, (o1, Unit{})))))))))), {==})

def b_pot(+w: Nat, +r2: Nat, +r: Nat, +ov: Nat, +lg: Nat, +ma: Nat, +mb: Nat, +m: Nat, +sp: Nat, +sp2: Nat, +fin: Nat, +flow: T.Le(Nat.mul(80n, Nat.add(m, 1n+w)), Nat.mul(80n, Nat.add(mb, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(80n, fin)), sp2),
  +pot: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp, 24n)), +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), wa: St.OneOf({ma == 0n : Nat}, T.Le(9n, Nat.add(r, Nat.add(ov, lg)))), wb: St.OneOf({mb == 0n : Nat}, T.Le(9n, Nat.add(r, Nat.add(ov, lg)))), rear: St.OneOf(T.Le(r2, Nat.add(17n, Nat.mul(12n, 1n+w))), T.Le(r2, Nat.add(r, Nat.mul(12n, 1n+w))))) -> T.Le(Nat.add(Nat.mul(3n, r2), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, m)), Nat.mul(3n, ov))), Nat.add(sp2, 24n)):
  match wa wb rear:
    case Inl{+x} Inl{+y} Inl{+g}:
      b_pot_new(w, r2, r, ov, lg, ma, mb, m, sp, sp2, fin, flow, grow, pot, o1, l5, g, A.mul_le_mul_l(40n, ma, 0n, A.le_of_eq(ma, 0n, x)), A.mul_le_mul_l(80n, mb, 0n, A.le_of_eq(mb, 0n, y)))
    case Inr{+x} y Inl{+g}:
      b_pot_late(w, r2, r, ov, lg, ma, mb, m, sp, sp2, fin, flow, grow, pot, o1, l5, g, x)
    case Inl{+x} Inr{+y} Inl{+g}:
      b_pot_late(w, r2, r, ov, lg, ma, mb, m, sp, sp2, fin, flow, grow, pot, o1, l5, g, y)
    case x y Inr{+g}:
      T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{24n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.Times{12n, T.Plus{T.K{1n}, T.V{6n}}}}}, T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.Times{12n, T.Plus{T.K{1n}, T.V{6n}}}}}, T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.Times{12n, T.Plus{T.K{1n}, T.V{6n}}}}}, T.Claim{T.Times{80n, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{6n}}}}, T.Times{80n, T.Plus{T.V{7n}, T.V{8n}}}}, T.Claim{T.Plus{T.V{9n}, T.Times{80n, T.V{8n}}}, T.V{4n}}, T.Claim{T.Plus{T.Times{3n, T.V{5n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{7n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{9n}, T.K{24n}}}], [r2, ma, m, ov, sp2, r, w, mb, fin, sp], (g, (g, (g, (flow, (grow, (pot, Unit{})))))), {==})

def b_outlet(+o: U32, +u: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +v: Bool, +lg: Nat, +ma: Nat, +mb: Nat, +sp: Nat, +ah: Nat, +pa: Nat, +m: Nat, +sp2: Nat, +ah2: Nat, +fin: Nat, +gr: BGrew(o, u, n, s0, s, woke), +l5: T.Le(lg, 5n),
  +flow: T.Le(Nat.mul(80n, Nat.add(m, n)), Nat.mul(80n, Nat.add(mb, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(80n, fin)), sp2), +at: {ah2 == Nat.add(ah, M.ones(woke)) : Nat}, +wa: St.OneOf({ma == 0n : Nat}, T.Le(9n, Nat.add(s_room(s0), Nat.add(M.ones(v), lg)))), +wb: St.OneOf({mb == 0n : Nat}, T.Le(9n, Nat.add(s_room(s0), Nat.add(M.ones(v), lg)))), +old: Outlet(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa)) -> Outlet(s, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, m)), sp2, ah2, pa):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : Outlet(_, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, m)), sp2, ah2, pa)
      (outlet_fit(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), (outlet_low(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), (T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{24n}}}, [T.Claim{T.Times{80n, T.Plus{T.V{2n}, T.K{0n}}}, T.Times{80n, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{80n, T.V{6n}}}, T.V{4n}}, T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{5n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.V{7n}, T.K{24n}}}], [s_room(s0), ma, m, M.ones(v), sp2, mb, fin, sp], (flow, (grow, (outlet_pot(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), Unit{}))), {==}), (outlet_past(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), once_on(v, woke, ah, ah2, s_room(s0), at, M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr), outlet_once(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old))))))
    case 1n++w:
      (bnew_fit(o, u, 1n+w, s0, s, woke, gr), (Inl{((%Equal.sym(Nat, Dr.many(s_due(s)), Nat.add(Dr.many(s_due(s0)), 1n+w), bnew_many(o, u, 1n+w, s0, s, woke, gr)) : T.Le(1n, _)
          A.le_trans(1n, 1n+w, Nat.add(Dr.many(s_due(s0)), 1n+w), A.zero_le(w), A.le_add_l(Dr.many(s_due(s0)), 1n+w))), A.le_trans(9n, 10n, s_room(s), {==}, bnew_far(o, u, 1n+w, s0, s, woke, gr)))}, (b_pot(w, s_room(s), s_room(s0), M.ones(v), lg, ma, mb, m, sp, sp2, fin, flow, grow, outlet_pot(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), T.bit_le(v), l5, wa, wb, bnew_rear(o, u, 1n+w, s0, s, woke, gr)),
        (outlet_past(s0, v, Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), sp, ah, pa, old), Inr{Inr{bnew_far(o, u, 1n+w, s0, s, woke, gr)}}))))


# ---- A visit to a smelter ----

# What one update does: a, s, m, q and lf are the smelter's coal, sand, silicon, progress
# and steps left after it. fin: 1 if it ended a craft, did: 1 if it worked, n: silicon given.
def Books(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32) -> Data:
  M.Both(T.Le(a, p_coal(p)), M.Both(T.Le(s, p_sand(p)), M.Both(Cr.Craft(t, lf, q), M.Both(St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p_prog(p)) : U32}), M.Both({did == 0n : Nat}, {q == p_prog(p) : U32})), M.Both(T.Le(Nat.add(m, n), Nat.add(p_made(p), fin)), M.Both(T.Le(Nat.add(p_made(p), fin), Nat.add(m, n)), M.Both(T.Le(Nat.add(p_left(p), Nat.mul(40n, fin)), 1n+lf), M.Both(T.Le(Nat.add(Nat.mul(40n, p_coal(p)), p_left(p)), Nat.add(Nat.mul(40n, a), Nat.add(lf, did))), M.Both(T.Le(Nat.add(Nat.mul(40n, a), lf), Nat.add(Nat.mul(40n, p_coal(p)), p_left(p))), M.Both(T.Le(Nat.add(Nat.mul(20n, p_sand(p)), p_left(p)), Nat.add(Nat.mul(20n, s), Nat.add(lf, did))), M.Both(T.Le(Nat.add(Nat.mul(20n, s), lf), Nat.add(Nat.mul(20n, p_sand(p)), p_left(p))), M.Both(Honest(t, Nat.add(did, lf), Nat.add(p_left(p), Nat.mul(40n, fin))), St.OneOf({did == 1n : Nat}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(p_coal(p), 0n), T.Le(p_sand(p), 1n))))))))))))))))

def books_ca(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(a, p_coal(p)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x0

def books_sa(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(s, p_sand(p)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x1

def books_craft(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> Cr.Craft(t, lf, q):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x2

def books_shift(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p_prog(p)) : U32}), M.Both({did == 0n : Nat}, {q == p_prog(p) : U32})):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x3

def books_out(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(m, n), Nat.add(p_made(p), fin)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x4

def books_all(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(p_made(p), fin), Nat.add(m, n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x5

def books_grow(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(p_left(p), Nat.mul(40n, fin)), 1n+lf):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x6

def books_cx(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(40n, p_coal(p)), p_left(p)), Nat.add(Nat.mul(40n, a), Nat.add(lf, did))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x7

def books_cy(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(40n, a), lf), Nat.add(Nat.mul(40n, p_coal(p)), p_left(p))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x8

def books_sx(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(20n, p_sand(p)), p_left(p)), Nat.add(Nat.mul(20n, s), Nat.add(lf, did))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x9

def books_sy(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(20n, s), lf), Nat.add(Nat.mul(20n, p_sand(p)), p_left(p))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x10

def books_true(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> Honest(t, Nat.add(did, lf), Nat.add(p_left(p), Nat.mul(40n, fin))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x11

def books_stall(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> St.OneOf({did == 1n : Nat}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(p_coal(p), 0n), T.Le(p_sand(p), 1n)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x12

def honest_same(t: M.Timing, +l: Nat) -> Honest(t, Nat.add(0n, l), Nat.add(l, Nat.mul(40n, 0n))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.Times{40n, T.K{0n}}}}, [], [l], Unit{}, {==})

def honest_on(t: M.Timing, l: Nat, +ex: Cr.Exact(t, l)) -> Honest(t, Nat.add(1n, A.pred(l)), Nat.add(l, Nat.mul(40n, 0n))):
  match t l:
    case M.Float{} +r:
      Unit{}
    case M.Nominal{} 0n:
      Empty.absurd(T.Le(1n, 0n), A.false_true(ex))
    case M.Nominal{} 1n++r:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{40n, T.K{0n}}}}, [], [r], Unit{}, {==})

def honest_over(t: M.Timing, +l: Nat, +z: {l == 0n : Nat}) -> Honest(t, 40n, Nat.add(l, Nat.mul(40n, 1n))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      %Equal.sym(Nat, l, 0n, z) : T.Le(40n, Nat.add(_, Nat.mul(40n, 1n)))
      {==}

def lacking(+ready: Bool, +x: Nat, +y: Nat, l: Ov.Lacks(ready, x, y)) -> St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(x, 0n), T.Le(y, 1n))):
  match l:
    case Inl{e}:
      Inl{e}
    case Inr{Inl{e}}:
      Inr{Inl{e}}
    case Inr{Inr{e}}:
      Inr{Inr{e}}

def books_lack(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +c: Cr.Craft(t, l, g), l0: Ov.Lacks(ready, x, y)) -> Books(t, Pot{x, y, k, g, u, l, sn, dd}, ready, 0n, l, 0n, 0n, x, y, k, g):
  +why = {lacking(ready, x, y, l0) : St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(x, 0n), T.Le(y, 1n)))}
  (A.le_refl(x), (A.le_refl(y), (c, (Inr{({==}, {==})}, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{0n}}}, T.Plus{T.K{1n}, T.V{0n}}}, [], [l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [y, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}}, [], [y, l], Unit{}, {==}), (honest_same(t, l), Inr{why}))))))))))))

def books_on(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.On(t, l, g, q)) -> Books(t, Pot{x, y, k, g, u, l, sn, dd}, ready, 0n, A.pred(l), 1n, 0n, x, y, k, q):
  +o2 = {M.snd(Cr.Craft(t, A.pred(l), q), M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l)), o) : M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l))}
  +up = {St.pred_least(l) : T.Le(l, 1n+A.pred(l))}
  +dn = {Cr.pred_le(l) : T.Le(A.pred(l), l)}
  (A.le_refl(x), (A.le_refl(y), (M.fst(Cr.Craft(t, A.pred(l), q), M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l)), o), (Inl{({==}, M.fst({q == T.pace(t, g) : U32}, Cr.Exact(t, l), o2))}, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{0n}}}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [l, A.pred(l)], (up, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [x, l, A.pred(l)], (up, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [x, A.pred(l), l], (dn, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [y, l, A.pred(l)], (up, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [y, A.pred(l), l], (dn, Unit{}), {==}), (honest_on(t, l, M.snd({q == T.pace(t, g) : U32}, Cr.Exact(t, l), o2)), Inl{{==}}))))))))))))

def books_gave(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.Ended(t, l, g, q)) -> Books(t, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, 1n, 39n, 1n, 1n, x, y, k, q):
  +z = {M.fst({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : {l == 0n : Nat}}
  +o2 = {M.snd({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32})}
  +lz = {A.le_of_eq(l, 0n, z) : T.Le(l, 0n)}
  (A.le_succ(x), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{2n}, T.V{0n}}}, [], [y], Unit{}, {==}), (M.fst(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2), (Inl{({==}, M.snd(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2))}, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{1n}}}, T.Plus{T.K{1n}, T.K{39n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [x, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [y, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}}, [], [y, l], Unit{}, {==}), (honest_over(t, l, z), Inl{{==}}))))))))))))

def books_kept(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.Ended(t, l, g, q)) -> Books(t, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, 0n, 39n, 1n, 1n, x, y, 1n+k, q):
  +z = {M.fst({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : {l == 0n : Nat}}
  +o2 = {M.snd({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32})}
  +lz = {A.le_of_eq(l, 0n, z) : T.Le(l, 0n)}
  (A.le_succ(x), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{2n}, T.V{0n}}}, [], [y], Unit{}, {==}), (M.fst(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2), (Inl{({==}, M.snd(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2))}, (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{1n}}}, T.Plus{T.K{1n}, T.K{39n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [x, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [y, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}}, [], [y, l], Unit{}, {==}), (honest_over(t, l, z), Inl{{==}}))))))))))))

def books_more(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +k: Nat, +q: U32, +b: Books(t, p, ready, n, lf, did, fin, a, s, 1n+k, q)) -> Books(t, p, ready, 1n+n, lf, did, fin, a, s, k, q):
  (books_ca(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_sa(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_craft(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_shift(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [k, n, p_made(p), fin], (books_out(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}], [p_made(p), fin, k, n], (books_all(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), Unit{}), {==}), (books_grow(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_cx(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_cy(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_sx(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_sy(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_true(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), books_stall(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b)))))))))))))

def ACooked(+h: Here, +p: Pot, +ready: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), M.Both(AWent(h, n, w), St.OneOf(T.Le(m, p_made(p)), St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(h), w)))))>>>>
    case o:
      Empty

def ADone(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), M.Both(AWent(h, n, w), St.OneOf(M.Both({fire == False{} : Bool}, T.Le(m, p_made(p))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(h), w))))))>>>>
    case o:
      Empty

def a_lacked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: Ov.Lacks(ready, x, y) & ({a == x : Nat} & ({s == y : Nat} & ({m == k : Nat} & ({q == g : U32} & AWent(h, 0n, w)))))) -> ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (why, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, x, ea) : ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  %Equal.sym(U32, q, g, eq) : ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, k, _, turn}, w})
  (0n, (l, (0n, (0n, (books_lack(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, c, why), (i, Inl{A.le_refl(k)}))))))

def a_worked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == True{} : Bool} & ({a == 1n+x : Nat} & ({s == 2n+y : Nat} & ({m == k : Nat} & ({q == M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))) : U32} & AWent(h, 0n, w)))))) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, 1n+x, ea) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, 2n+y, es) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, _, q, turn}, w})
  %Equal.sym(U32, q, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), eq) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, k, _, turn}, w})
  (0n, (A.pred(l), (1n, (0n, (books_on(1n+x, 2n+y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), Cr.craft_on(e_t(h_e(h)), l, g, c, lt)), (i, Inl{A.le_refl(k)}))))))

def a_sent_on(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), +em: {m == k : Nat}, i: AWent(h, 1n, w)) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  %Equal.sym(Nat, m, k, em) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  (1n, (39n, (1n, (1n, (books_gave(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), (i, Inl{A.le_refl(k)}))))))

def a_sent_no(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), +em: {m == 1n+k : Nat}, i: AWent(h, 0n, w), dry: Ov.Stuck(a_oven(h), w)) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  %Equal.sym(Nat, m, 1n+k, em) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  (0n, (39n, (1n, (1n, (books_kept(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), (i, Inr{Inr{dry}}))))))

def a_sent_l(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), z: {m == k : Nat} & AWent(h, 1n, w)) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  (em, i) = z
  a_sent_on(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, o, em, i)

def a_sent_r(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), z: {m == 1n+k : Nat} & (AWent(h, 0n, w) & Ov.Stuck(a_oven(h), w))) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  (em, z1) = z
  (i, dry) = z1
  a_sent_no(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, o, em, i, dry)

def a_sent(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), r: Ov.Kept(~Here, ~e => n => w => AWent(e, n, w), ~e => a_oven(e), h, k, 0n, m, w)) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  match r:
    case Inl{z}:
      a_sent_l(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, o, z)
    case Inr{z}:
      a_sent_r(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, o, z)

def a_ended(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == False{} : Bool} & ({a == x : Nat} & ({s == y : Nat} & ({q == M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)) : U32} & Ov.Kept(~Here, ~e => n => w => AWent(e, n, w), ~e => a_oven(e), h, k, 0n, m, w))))) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (eq, i) = x3
  %Equal.sym(Nat, a, x, ea) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(U32, q, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), eq) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, _, turn}, w})
  a_sent(h, ready, x, y, k, g, u, l, sn, dd, turn, w, x, y, m, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), c, Cr.craft_over(e_t(h_e(h)), l, g, c, lt), i)

def a_works(+h: Here, +ready: Bool, x: Nat, y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), r: Ov.Works(~Here, ~e => n => w => AWent(e, n, w), ~e => a_oven(e), h, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), a, s, m, q, w)) -> ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match x y r:
    case 1n++x1 2n++y1 Inl{z}:
      a_worked(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 1n++x1 2n++y1 Inr{z}:
      a_ended(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 0n +y1 z:
      Empty.absurd(ACooked(h, Pot{0n, y1, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 0n z:
      Empty.absurd(ACooked(h, Pot{1n+x1, 0n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 1n z:
      Empty.absurd(ACooked(h, Pot{1n+x1, 1n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)

def a_cooked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), r: B.Moved, x0: Ov.Cooked(~Here, ~e => n => w => AWent(e, n, w), ~e => a_oven(e), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), r)) -> ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, r):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inl{z}:
      a_lacked(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inr{z}:
      a_works(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Still{}, w}), z)

def a_offers(+h: Here, +p: Pot, +ready: Bool, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, m0: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), x: Ov.Offers(~Here, ~e => n => w => AWent(e, n, w), ~e => a_oven(e), h, True{}, m0, n, m, w)) -> ADone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match m0 x:
    case 1n++k Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : ADone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (1n+n, (lf, (did, (fin, (books_more(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, k, q, b), (i, Inr{Inr{Inl{A.zero_le(n)}}}))))))
    case 1n++k Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : ADone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inr{Inr{dry}}}))))))
    case 0n z:
      (em, i) = z
      %Equal.sym(Nat, m, 0n, em) : ADone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inl{{==}}}))))))

def a_timed(+h: Here, +p: Pot, +ready: Bool, +a: Nat, +s: Nat, +m0: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), r: B.Moved, x0: Ov.Timed(~Here, ~e => n => w => AWent(e, n, w), ~e => a_oven(e), h, True{}, a, s, m0, q, n, r)) -> ADone(h, p, ready, True{}, r):
  match r x0:
    case B.Moved{B.Smelt{+a1, +s1, +m, +q1, +turn}, +w} z:
      (ea, z1) = z
      (es, z2) = z1
      (eq, i) = z2
      %Equal.sym(Nat, a1, a, ea) : ADone(h, p, ready, True{}, B.Moved{B.Smelt{_, s1, m, q1, turn}, w})
      %Equal.sym(Nat, s1, s, es) : ADone(h, p, ready, True{}, B.Moved{B.Smelt{a, _, m, q1, turn}, w})
      %Equal.sym(U32, q1, q, eq) : ADone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, m, _, turn}, w})
      a_offers(h, p, ready, turn, w, a, s, m, q, n, lf, did, fin, m0, b, i)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.Moved{B.Still{}, w}), z)

def a_tock(+h: Here, +p: Pot, +ready: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: ACooked(h, p, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, ev) = x5
  a_timed(h, p, ready, a, s, m, q, n, lf, did, fin, b, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w}),
    Ov.dump_is(~Here, ~e => n => w => AWent(e, n, w), ~e => a_oven(e), ~+e => +n => +w => +h => a_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => a_pass(e, n, w, v, h, l), h, True{}, a, s, m, q, turn, n, w, i))

def a_why(+h: Here, +p: Pot, +n: Nat, +m: Nat, +w: B.Work, ev: St.OneOf(T.Le(m, p_made(p)), St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(h), w)))) -> St.OneOf(M.Both({False{} == False{} : Bool}, T.Le(m, p_made(p))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(h), w)))):
  match ev:
    case Inl{x}:
      Inl{({==}, x)}
    case Inr{x}:
      Inr{Inr{x}}

def a_calm(+h: Here, +p: Pot, +ready: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: ACooked(h, p, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> ADone(h, p, ready, False{}, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, ev) = x5
  (n, (lf, (did, (fin, (b, (i, a_why(h, p, n, m, w, ev)))))))

def a_idle(+h: Here, +p: Pot, +ready: Bool, r: B.Moved, x0: ACooked(h, p, ready, r)) -> ADone(h, p, ready, False{}, r):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} z:
      a_calm(h, p, ready, a, s, m, q, turn, w, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, False{}, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(ADone(h, p, ready, False{}, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(ADone(h, p, ready, False{}, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(ADone(h, p, ready, False{}, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(ADone(h, p, ready, False{}, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, False{}, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(ADone(h, p, ready, False{}, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(ADone(h, p, ready, False{}, B.Moved{B.Still{}, w}), z)

def a_ring(+h: Here, +p: Pot, +ready: Bool, r: B.Moved, x0: ACooked(h, p, ready, r)) -> ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), r)):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} z:
      a_tock(h, p, ready, a, s, m, q, turn, w, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Belt{q0, q1, q2}, w})), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Flips{q0, q1, q2, q3}, w})), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Lift{q0, q1, q2}, w})), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(ADone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Still{}, w})), z)

def a_tick(+h: Here, +p: Pot, +ready: Bool, fire: Bool, r: B.Moved, x0: ACooked(h, p, ready, r)) -> ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), r)):
  match fire:
    case False{}:
      a_idle(h, p, ready, r, x0)
    case True{}:
      a_ring(h, p, ready, r, x0)

def a_burns(+h: Here, +ready: Bool, +fire: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), +w: B.Work, +i: AWent(h, 0n, w)) ->
    ADone(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), w))):
  a_tick(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), w),
    a_cooked(h, ready, x, y, k, g, u, l, sn, dd, c, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), w),
      Ov.cook_is(~Here, ~e => n => w => AWent(e, n, w), ~e => a_oven(e), ~+e => +n => +w => +h => a_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => a_pass(e, n, w, v, h, l), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), u, w, i)))

def BCooked(+h: Here, +p: Pot, +ready: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), M.Both(BWent(h, n, w), St.OneOf(T.Le(m, p_made(p)), St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(h), w)))))>>>>
    case o:
      Empty

def BDone(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), M.Both(BWent(h, n, w), St.OneOf(M.Both({fire == False{} : Bool}, T.Le(m, p_made(p))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(h), w))))))>>>>
    case o:
      Empty

def b_lacked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: Ov.Lacks(ready, x, y) & ({a == x : Nat} & ({s == y : Nat} & ({m == k : Nat} & ({q == g : U32} & BWent(h, 0n, w)))))) -> BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (why, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, x, ea) : BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  %Equal.sym(U32, q, g, eq) : BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, k, _, turn}, w})
  (0n, (l, (0n, (0n, (books_lack(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, c, why), (i, Inl{A.le_refl(k)}))))))

def b_worked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == True{} : Bool} & ({a == 1n+x : Nat} & ({s == 2n+y : Nat} & ({m == k : Nat} & ({q == M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))) : U32} & BWent(h, 0n, w)))))) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, 1n+x, ea) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, 2n+y, es) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, _, q, turn}, w})
  %Equal.sym(U32, q, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), eq) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, k, _, turn}, w})
  (0n, (A.pred(l), (1n, (0n, (books_on(1n+x, 2n+y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), Cr.craft_on(e_t(h_e(h)), l, g, c, lt)), (i, Inl{A.le_refl(k)}))))))

def b_sent_on(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), +em: {m == k : Nat}, i: BWent(h, 1n, w)) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  %Equal.sym(Nat, m, k, em) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  (1n, (39n, (1n, (1n, (books_gave(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), (i, Inl{A.le_refl(k)}))))))

def b_sent_no(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), +em: {m == 1n+k : Nat}, i: BWent(h, 0n, w), dry: Ov.Stuck(b_oven(h), w)) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  %Equal.sym(Nat, m, 1n+k, em) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  (0n, (39n, (1n, (1n, (books_kept(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), (i, Inr{Inr{dry}}))))))

def b_sent_l(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), z: {m == k : Nat} & BWent(h, 1n, w)) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  (em, i) = z
  b_sent_on(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, o, em, i)

def b_sent_r(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), z: {m == 1n+k : Nat} & (BWent(h, 0n, w) & Ov.Stuck(b_oven(h), w))) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  (em, z1) = z
  (i, dry) = z1
  b_sent_no(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, o, em, i, dry)

def b_sent(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), r: Ov.Kept(~Here, ~e => n => w => BWent(e, n, w), ~e => b_oven(e), h, k, 0n, m, w)) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  match r:
    case Inl{z}:
      b_sent_l(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, o, z)
    case Inr{z}:
      b_sent_r(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, o, z)

def b_ended(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == False{} : Bool} & ({a == x : Nat} & ({s == y : Nat} & ({q == M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)) : U32} & Ov.Kept(~Here, ~e => n => w => BWent(e, n, w), ~e => b_oven(e), h, k, 0n, m, w))))) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (eq, i) = x3
  %Equal.sym(Nat, a, x, ea) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(U32, q, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), eq) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, _, turn}, w})
  b_sent(h, ready, x, y, k, g, u, l, sn, dd, turn, w, x, y, m, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), c, Cr.craft_over(e_t(h_e(h)), l, g, c, lt), i)

def b_works(+h: Here, +ready: Bool, x: Nat, y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), r: Ov.Works(~Here, ~e => n => w => BWent(e, n, w), ~e => b_oven(e), h, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), a, s, m, q, w)) -> BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match x y r:
    case 1n++x1 2n++y1 Inl{z}:
      b_worked(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 1n++x1 2n++y1 Inr{z}:
      b_ended(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 0n +y1 z:
      Empty.absurd(BCooked(h, Pot{0n, y1, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 0n z:
      Empty.absurd(BCooked(h, Pot{1n+x1, 0n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 1n z:
      Empty.absurd(BCooked(h, Pot{1n+x1, 1n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)

def b_cooked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), r: B.Moved, x0: Ov.Cooked(~Here, ~e => n => w => BWent(e, n, w), ~e => b_oven(e), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), r)) -> BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, r):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inl{z}:
      b_lacked(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inr{z}:
      b_works(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Still{}, w}), z)

def b_offers(+h: Here, +p: Pot, +ready: Bool, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, m0: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), x: Ov.Offers(~Here, ~e => n => w => BWent(e, n, w), ~e => b_oven(e), h, True{}, m0, n, m, w)) -> BDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match m0 x:
    case 1n++k Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : BDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (1n+n, (lf, (did, (fin, (books_more(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, k, q, b), (i, Inr{Inr{Inl{A.zero_le(n)}}}))))))
    case 1n++k Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : BDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inr{Inr{dry}}}))))))
    case 0n z:
      (em, i) = z
      %Equal.sym(Nat, m, 0n, em) : BDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inl{{==}}}))))))

def b_timed(+h: Here, +p: Pot, +ready: Bool, +a: Nat, +s: Nat, +m0: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), r: B.Moved, x0: Ov.Timed(~Here, ~e => n => w => BWent(e, n, w), ~e => b_oven(e), h, True{}, a, s, m0, q, n, r)) -> BDone(h, p, ready, True{}, r):
  match r x0:
    case B.Moved{B.Smelt{+a1, +s1, +m, +q1, +turn}, +w} z:
      (ea, z1) = z
      (es, z2) = z1
      (eq, i) = z2
      %Equal.sym(Nat, a1, a, ea) : BDone(h, p, ready, True{}, B.Moved{B.Smelt{_, s1, m, q1, turn}, w})
      %Equal.sym(Nat, s1, s, es) : BDone(h, p, ready, True{}, B.Moved{B.Smelt{a, _, m, q1, turn}, w})
      %Equal.sym(U32, q1, q, eq) : BDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, m, _, turn}, w})
      b_offers(h, p, ready, turn, w, a, s, m, q, n, lf, did, fin, m0, b, i)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.Moved{B.Still{}, w}), z)

def b_tock(+h: Here, +p: Pot, +ready: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: BCooked(h, p, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, ev) = x5
  b_timed(h, p, ready, a, s, m, q, n, lf, did, fin, b, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w}),
    Ov.dump_is(~Here, ~e => n => w => BWent(e, n, w), ~e => b_oven(e), ~+e => +n => +w => +h => b_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => b_pass(e, n, w, v, h, l), h, True{}, a, s, m, q, turn, n, w, i))

def b_why(+h: Here, +p: Pot, +n: Nat, +m: Nat, +w: B.Work, ev: St.OneOf(T.Le(m, p_made(p)), St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(h), w)))) -> St.OneOf(M.Both({False{} == False{} : Bool}, T.Le(m, p_made(p))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(h), w)))):
  match ev:
    case Inl{x}:
      Inl{({==}, x)}
    case Inr{x}:
      Inr{Inr{x}}

def b_calm(+h: Here, +p: Pot, +ready: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: BCooked(h, p, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> BDone(h, p, ready, False{}, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, ev) = x5
  (n, (lf, (did, (fin, (b, (i, b_why(h, p, n, m, w, ev)))))))

def b_idle(+h: Here, +p: Pot, +ready: Bool, r: B.Moved, x0: BCooked(h, p, ready, r)) -> BDone(h, p, ready, False{}, r):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} z:
      b_calm(h, p, ready, a, s, m, q, turn, w, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, False{}, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(BDone(h, p, ready, False{}, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(BDone(h, p, ready, False{}, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(BDone(h, p, ready, False{}, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(BDone(h, p, ready, False{}, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, False{}, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(BDone(h, p, ready, False{}, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(BDone(h, p, ready, False{}, B.Moved{B.Still{}, w}), z)

def b_ring(+h: Here, +p: Pot, +ready: Bool, r: B.Moved, x0: BCooked(h, p, ready, r)) -> BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), r)):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} z:
      b_tock(h, p, ready, a, s, m, q, turn, w, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Belt{q0, q1, q2}, w})), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Flips{q0, q1, q2, q3}, w})), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Lift{q0, q1, q2}, w})), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(BDone(h, p, ready, True{}, B.dump(True{}, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Still{}, w})), z)

def b_tick(+h: Here, +p: Pot, +ready: Bool, fire: Bool, r: B.Moved, x0: BCooked(h, p, ready, r)) -> BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), r)):
  match fire:
    case False{}:
      b_idle(h, p, ready, r, x0)
    case True{}:
      b_ring(h, p, ready, r, x0)

def b_burns(+h: Here, +ready: Bool, +fire: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), +w: B.Work, +i: BWent(h, 0n, w)) ->
    BDone(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), w))):
  b_tick(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), w),
    b_cooked(h, ready, x, y, k, g, u, l, sn, dd, c, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), w),
      Ov.cook_is(~Here, ~e => n => w => BWent(e, n, w), ~e => b_oven(e), ~+e => +n => +w => +h => b_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => b_pass(e, n, w, v, h, l), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), u, w, i)))


# ---- A visit to a smelter keeps the facts ----

def warm_on(-W: Data, +x: Nat, +y: Nat, +le: T.Le(x, y), h: St.OneOf(W, T.Le(y, 598n))) -> St.OneOf(W, T.Le(x, 598n)):
  match h:
    case Inl{k}:
      Inl{k}
    case Inr{k}:
      Inr{A.le_trans(x, y, 598n, le, k)}

def three_most(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, r: Dr.Row(o, v, c, it, d, load)) -> T.Le(Dr.many(d), 3n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def is_same(+x: Nat, +y: Nat, +e: {x == y : Nat}) -> T.Le(y, x):
  A.le_of_eq(y, x, Equal.sym(Nat, x, y, e))

def a_few(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{0n, rest})) -> T.Le(p_made(z_a(z)), 3n):
  few(p_made(z_a(z)), T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.K{144n}}, [T.Claim{T.Plus{T.Times{3n, T.V{1n}}, T.Plus{T.Plus{T.Times{40n, T.V{0n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{2n, T.Plus{T.V{6n}, T.V{7n}}}}, T.K{24n}}}, T.Claim{T.V{4n}, T.K{39n}}, T.Claim{T.V{6n}, T.K{39n}}, T.Claim{T.V{6n}, T.K{39n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{7n}, T.K{1n}}], [p_made(z_a(z)), s_room(z_out(z)), p_made(z_b(z)), M.ones(z_v(z)), p_left(z_a(z)), M.ones(p_seen(z_a(z))), p_left(z_b(z)), M.ones(p_seen(z_b(z)))], (outlet_pot(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{0n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{0n, rest}, facts)), (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts))), (ones_le(p_seen(z_a(z))), (ones_le(p_seen(z_b(z))), (ones_le(p_seen(z_b(z))), Unit{}))))))), {==}))

def a_short(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{0n, rest}), +did: Nat,
  why: St.OneOf({did == 1n : Nat}, St.OneOf({Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)) == False{} : Bool}, St.OneOf(T.Le(p_coal(z_a(z)), 0n), T.Le(p_sand(z_a(z)), 1n))))) -> Stall(1n, did, coal_x(z), sand_x(z)):
  match why:
    case Inl{h}:
      Inl{is_same(did, 1n, h)}
    case Inr{Inl{h}}:
      Inr{Inl{cold(B.warm_of(e_k(e)), p_made(z_a(z)), coal_x(z), h, a_few(e, f, z, rest, facts), facts_warm(e, 1n+f, z, Con{0n, rest}, facts))}}
    case Inr{Inr{Inl{h}}}:
      Inr{Inl{heavy_c(items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{13n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{3n}}], [p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))], (h, (potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts)), (three_most(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{0n, rest}, facts))), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{78n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts))), Unit{})), {==}))}}
    case Inr{Inr{Inr{h}}}:
      Inr{Inr{heavy_s(items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{14n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{3n}}], [p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z)))], (h, (potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts)), (three_most(e_o(e), e_u(e), 12n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{0n, rest}, facts))), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{78n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts))), Unit{})), {==}))}}

def stall_a(+z: Z, +did: Nat, +cx2: Nat, +sx2: Nat, +dz: T.Le(p_did(z_a(z)), 0n), +sz: T.Le(M.ones(p_seen(z_a(z))), 0n), +c: T.Le(cx2, coal_x(z)), +s: T.Le(sx2, sand_x(z)),
  one: Stall(1n, did, coal_x(z), sand_x(z)), all: Stall(seens(z), works(z), coal_x(z), sand_x(z))) -> Stall(Nat.add(1n, M.ones(p_seen(z_b(z)))), Nat.add(did, p_did(z_b(z))), cx2, sx2):
  match one all:
    case Inl{h} Inl{k}:
      Inl{T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.K{1n}, T.V{1n}}, T.Claim{T.V{4n}, T.K{0n}}], [M.ones(p_seen(z_b(z))), did, p_did(z_b(z)), M.ones(p_seen(z_a(z))), p_did(z_a(z))], (k, (h, (dz, Unit{}))), {==})}
    case Inr{Inl{h}} k:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 598n, c, h)}}
    case Inr{Inr{h}} k:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 358n, s, h)}}
    case Inl{h} Inr{Inl{k}}:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 598n, c, k)}}
    case Inl{h} Inr{Inr{k}}:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 358n, s, k)}}

def a_new_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> PotOk(e_t(e), e_pa(e), z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  (A.le_trans(ca, p_coal(z_a(z)), 10n, books_ca(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (A.le_trans(sn, p_sand(z_a(z)), 10n, books_sa(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (books_craft(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), shift_go(e_t(e), did, e_pa(e), p_prog(z_a(z)), qa, M.snd({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss), books_shift(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)))))

def a_new_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Stall(seens(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{40n, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{6n}, T.V{4n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{40n, T.V{5n}}, T.V{6n}}}], [ca, p_coal(z_b(z)), Dr.many(s_due(z_coal(z))), lf, p_left(z_b(z)), p_coal(z_a(z)), p_left(z_a(z))], (books_cy(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{20n, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{6n}, T.V{4n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{20n, T.V{5n}}, T.V{6n}}}], [sn, p_sand(z_b(z)), Dr.many(s_due(z_sand(z))), lf, p_left(z_b(z)), p_sand(z_a(z)), p_left(z_a(z))], (books_sy(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(z))}
  stall_a(z, did, coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), dz, sz, cdn, sdn, a_short(e, f, z, rest, facts, did, books_stall(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), facts_stall(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_warm(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), 598n)):
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{40n, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{6n}, T.V{4n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{40n, T.V{5n}}, T.V{6n}}}], [ca, p_coal(z_b(z)), Dr.many(s_due(z_coal(z))), lf, p_left(z_b(z)), p_coal(z_a(z)), p_left(z_a(z))], (books_cy(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{20n, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{6n}, T.V{4n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{20n, T.V{5n}}, T.V{6n}}}], [sn, p_sand(z_b(z)), Dr.many(s_due(z_sand(z))), lf, p_left(z_b(z)), p_sand(z_a(z)), p_left(z_a(z))], (books_sy(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(z))}
  warm_on({B.warm_of(e_k(e)) == True{} : Bool}, coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(z), cdn, facts_warm(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})):
  a_lane_on(e_o(e), e_u(e), n, z_out(z), st, woke, facts_out(e, 1n+f, z, Con{0n, rest}, facts), gr)

def a_new_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), 7n, z_coal(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(M.wake(woke, 4n, rest), 6n)):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  draw_on(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), 7n, z_coal(z), Or.tally(Con{0n, rest}, 6n), Or.tally(M.wake(woke, 4n, rest), 6n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{8n}, T.V{4n}}}, T.Plus{T.V{9n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{40n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Claim{T.V{5n}, T.K{0n}}], [p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))), p_left(z_a(z)), p_left(z_b(z)), p_did(z_a(z)), p_did(z_b(z)), ca, lf, did], (books_cx(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 4n, rest), 6n), Or.tally(rest, 6n), wake_same(woke, rest, 4n, 6n, {==})), facts_ci(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), 17n, z_sand(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(M.wake(woke, 4n, rest), 2n)):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  draw_on(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), 17n, z_sand(z), Or.tally(Con{0n, rest}, 2n), Or.tally(M.wake(woke, 4n, rest), 2n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{8n}, T.V{4n}}}, T.Plus{T.V{9n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{3n}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Claim{T.V{5n}, T.K{0n}}], [p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))), p_left(z_a(z)), p_left(z_b(z)), p_did(z_a(z)), p_did(z_b(z)), sn, lf, did], (books_sx(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 4n, rest), 2n), Or.tally(rest, 2n), wake_same(woke, rest, 4n, 2n, {==})), facts_si(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Age(e_y0(e), e_y1(e), z_sand(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(M.wake(woke, 4n, rest), 2n)):
  (%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 2n), Or.tally(rest, 2n), wake_same(woke, rest, 4n, 2n, {==})) : Age(e_y0(e), e_y1(e), z_sand(z), _)
    facts_age(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_seal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Seal(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), z_sand(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})):
  sl

def a_new_o4(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Outlet(z_out(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), z_v(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), Nat.add(Nat.mul(40n, p_made(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}))), Nat.mul(80n, p_made(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})))), Nat.add(Nat.add(p_left(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), M.ones(p_seen(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})))), Nat.mul(2n, Nat.add(p_left(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), M.ones(p_seen(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})))))), Or.tally(M.wake(woke, 4n, rest), 4n), Or.tally(z_done(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), 4n)):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  a_outlet(e_o(e), e_u(e), n, z_out(z), st, woke, z_v(z), e_lag(e), p_made(z_a(z)), p_made(z_b(z)), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(rest, 4n), Or.tally(z_done(z), 4n), ma, Nat.add(Nat.add(lf, 1n), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(M.wake(woke, 4n, rest), 4n), fin, gr, gear_lag(e, gear), A.mul_le_mul_l(40n, Nat.add(ma, n), Nat.add(p_made(z_a(z)), fin), books_out(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{2n, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{40n, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.K{1n}}, T.Times{2n, T.Plus{T.V{2n}, T.V{3n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{4n}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{1n}, T.K{0n}}], [p_left(z_a(z)), M.ones(p_seen(z_a(z))), p_left(z_b(z)), M.ones(p_seen(z_b(z))), fin, lf], (books_grow(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (sz, Unit{})), {==}), wake_more(woke, rest, 4n, {==}), soft(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_ta(e, 1n+f, z, Con{0n, rest}, facts)), soft(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_tb(e, 1n+f, z, Con{0n, rest}, facts)), facts_o4(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_ta(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Wait(B.fire_of(e_k(e)), p_seen(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), p_made(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), z_v(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), e_lag(e), s_room(z_out(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}))):
  wait_new(B.fire_of(e_k(e)), p_made(z_a(z)), ma, z_v(z), e_lag(e), s_room(z_out(z)), s_room(st), a_more(e_o(e), e_u(e), n, z_out(z), st, woke, gr), soft(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_ta(e, 1n+f, z, Con{0n, rest}, facts)), ev)

def a_new_tb(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Wait(B.fire_of(e_k(e)), p_seen(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), p_made(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), z_v(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), e_lag(e), s_room(z_out(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}))):
  wait_on(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), s_room(st), a_more(e_o(e), e_u(e), n, z_out(z), st, woke, gr), facts_tb(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_kept(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Kept(e_t(e), e_h0(e), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), lefts(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), silicon(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})):
  kept_on(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), lefts(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), silicon(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), fin, honest_le(e_t(e), Nat.add(did, lf), Nat.add(p_left(z_a(z)), Nat.mul(40n, fin)), Nat.add(works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}), lefts(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)})), Nat.add(Nat.add(works(z), lefts(z)), Nat.mul(40n, fin)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.Times{40n, T.V{5n}}}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{6n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{3n}}}, T.Times{40n, T.V{5n}}}}}, [], [did, p_did(z_b(z)), lf, p_left(z_b(z)), p_left(z_a(z)), fin, p_did(z_a(z))], Unit{}, {==}), books_true(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{4n}}, T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.V{6n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{7n}}}, T.Claim{T.Plus{T.V{2n}, T.V{7n}}, T.V{6n}}], [p_made(z_a(z)), p_made(z_b(z)), Dr.many(s_due(z_out(z))), z_sold(z), fin, ma, Dr.many(s_due(st)), n], (books_all(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (is_same(Dr.many(s_due(st)), Nat.add(Dr.many(s_due(z_out(z))), n), a_many_on(e_o(e), e_u(e), n, z_out(z), st, woke, gr)), Unit{})), {==}), facts_kept(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Ord(f, Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}, M.wake(woke, 4n, rest)):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  cooked_a(f, z, rest, Pot{ca, sn, ma, qa, tu, lf, True{}, did}, st, woke, od, {==}, A.le_of_eq(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_out(z))), a_nap_on(e_o(e), e_u(e), n, z_out(z), st, woke, gr)), is_same(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_out(z))), a_nap_on(e_o(e), e_u(e), n, z_out(z), st, woke, gr)))

def a_facts(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: AGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_a(z)), ma, s_room(st)), +sl: Seal(Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_sand(z))) -> Facts(e, f, Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}, M.wake(woke, 4n, rest)):
  (a_new_a(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (facts_b(e, 1n+f, z, Con{0n, rest}, facts), (a_new_stall(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (a_new_warm(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (facts_coal(e, 1n+f, z, Con{0n, rest}, facts), (facts_sand(e, 1n+f, z, Con{0n, rest}, facts), (a_new_out(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (a_new_ci(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (a_new_si(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (facts_gc(e, 1n+f, z, Con{0n, rest}, facts), (facts_gs(e, 1n+f, z, Con{0n, rest}, facts), (a_new_age(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (a_new_seal(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (a_new_o4(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (a_new_ta(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (a_new_tb(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), (a_new_kept(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl), a_new_ord(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev, sl))))))))))))))))))

def b_few(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{1n, rest})) -> T.Le(p_made(z_b(z)), 3n):
  few(p_made(z_b(z)), T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.K{144n}}, [T.Claim{T.Plus{T.Times{3n, T.V{1n}}, T.Plus{T.Plus{T.Times{40n, T.V{2n}}, T.Times{80n, T.V{0n}}}, T.Times{3n, T.V{3n}}}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{2n, T.Plus{T.V{6n}, T.V{7n}}}}, T.K{24n}}}, T.Claim{T.V{4n}, T.K{39n}}, T.Claim{T.V{6n}, T.K{39n}}, T.Claim{T.V{6n}, T.K{39n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{7n}, T.K{1n}}], [p_made(z_b(z)), s_room(z_out(z)), p_made(z_a(z)), M.ones(z_v(z)), p_left(z_a(z)), M.ones(p_seen(z_a(z))), p_left(z_b(z)), M.ones(p_seen(z_b(z)))], (outlet_pot(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{1n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{1n, rest}, facts)), (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{1n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{1n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{1n, rest}, facts))), (ones_le(p_seen(z_a(z))), (ones_le(p_seen(z_b(z))), (ones_le(p_seen(z_b(z))), Unit{}))))))), {==}))

def b_short(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{1n, rest}), +did: Nat,
  why: St.OneOf({did == 1n : Nat}, St.OneOf({Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)) == False{} : Bool}, St.OneOf(T.Le(p_coal(z_b(z)), 0n), T.Le(p_sand(z_b(z)), 1n))))) -> Stall(1n, did, coal_x(z), sand_x(z)):
  match why:
    case Inl{h}:
      Inl{is_same(did, 1n, h)}
    case Inr{Inl{h}}:
      Inr{Inl{cold(B.warm_of(e_k(e)), p_made(z_b(z)), coal_x(z), h, b_few(e, f, z, rest, facts), facts_warm(e, 1n+f, z, Con{1n, rest}, facts))}}
    case Inr{Inr{Inl{h}}}:
      Inr{Inl{heavy_c(items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{13n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{3n}}], [p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))], (h, (potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{1n, rest}, facts)), (three_most(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{1n, rest}, facts))), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{78n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{1n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{1n, rest}, facts))), Unit{})), {==}))}}
    case Inr{Inr{Inr{h}}}:
      Inr{Inr{heavy_s(items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{14n}}, [T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{3n}}], [p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z)))], (h, (potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{1n, rest}, facts)), (three_most(e_o(e), e_u(e), 12n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{1n, rest}, facts))), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{78n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{1n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{1n, rest}, facts))), Unit{})), {==}))}}

def stall_b(+z: Z, +did: Nat, +cx2: Nat, +sx2: Nat, +dz: T.Le(p_did(z_b(z)), 0n), +sz: T.Le(M.ones(p_seen(z_b(z))), 0n), +c: T.Le(cx2, coal_x(z)), +s: T.Le(sx2, sand_x(z)),
  one: Stall(1n, did, coal_x(z), sand_x(z)), all: Stall(seens(z), works(z), coal_x(z), sand_x(z))) -> Stall(Nat.add(M.ones(p_seen(z_a(z))), 1n), Nat.add(p_did(z_a(z)), did), cx2, sx2):
  match one all:
    case Inl{h} Inl{k}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.K{1n}, T.V{2n}}, T.Claim{T.V{4n}, T.K{0n}}], [M.ones(p_seen(z_a(z))), p_did(z_a(z)), did, M.ones(p_seen(z_b(z))), p_did(z_b(z))], (k, (h, (dz, Unit{}))), {==})}
    case Inr{Inl{h}} k:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 598n, c, h)}}
    case Inr{Inr{h}} k:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 358n, s, h)}}
    case Inl{h} Inr{Inl{k}}:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 598n, c, k)}}
    case Inl{h} Inr{Inr{k}}:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 358n, s, k)}}

def b_new_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> PotOk(e_t(e), e_pb(e), z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})):
  +od = {facts_ord(e, 1n+f, z, Con{1n, rest}, facts) : Ord(1n+f, z, Con{1n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 1n), ord_qb(1n+f, z, Con{1n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{1n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  (A.le_trans(ca, p_coal(z_b(z)), 10n, books_ca(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{1n, rest}, facts))), (A.le_trans(sn, p_sand(z_b(z)), 10n, books_sa(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{1n, rest}, facts))), (books_craft(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), shift_go(e_t(e), did, e_pb(e), p_prog(z_b(z)), qa, M.snd({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss), books_shift(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)))))

def b_new_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Stall(seens(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})):
  +od = {facts_ord(e, 1n+f, z, Con{1n, rest}, facts) : Ord(1n+f, z, Con{1n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 1n), ord_qb(1n+f, z, Con{1n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{1n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{40n, T.V{5n}}, T.V{6n}}}], [p_coal(z_a(z)), ca, Dr.many(s_due(z_coal(z))), p_left(z_a(z)), lf, p_coal(z_b(z)), p_left(z_b(z))], (books_cy(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{20n, T.V{5n}}, T.V{6n}}}], [p_sand(z_a(z)), sn, Dr.many(s_due(z_sand(z))), p_left(z_a(z)), lf, p_sand(z_b(z)), p_left(z_b(z))], (books_sy(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(z))}
  stall_b(z, did, coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), dz, sz, cdn, sdn, b_short(e, f, z, rest, facts, did, books_stall(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), facts_stall(e, 1n+f, z, Con{1n, rest}, facts))

def b_new_warm(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), 598n)):
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{40n, T.V{5n}}, T.V{6n}}}], [p_coal(z_a(z)), ca, Dr.many(s_due(z_coal(z))), p_left(z_a(z)), lf, p_coal(z_b(z)), p_left(z_b(z))], (books_cy(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{20n, T.V{5n}}, T.V{6n}}}], [p_sand(z_a(z)), sn, Dr.many(s_due(z_sand(z))), p_left(z_a(z)), lf, p_sand(z_b(z)), p_left(z_b(z))], (books_sy(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(z))}
  warm_on({B.warm_of(e_k(e)) == True{} : Bool}, coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(z), cdn, facts_warm(e, 1n+f, z, Con{1n, rest}, facts))

def b_new_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})):
  b_lane_on(e_o(e), e_u(e), n, z_out(z), st, woke, facts_out(e, 1n+f, z, Con{1n, rest}, facts), gr)

def b_new_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), 7n, z_coal(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(M.wake(woke, 4n, rest), 6n)):
  +od = {facts_ord(e, 1n+f, z, Con{1n, rest}, facts) : Ord(1n+f, z, Con{1n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 1n), ord_qb(1n+f, z, Con{1n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{1n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  draw_on(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), 7n, z_coal(z), Or.tally(Con{1n, rest}, 6n), Or.tally(M.wake(woke, 4n, rest), 6n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{8n}}}, T.Plus{T.V{5n}, T.V{9n}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{40n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Claim{T.V{6n}, T.K{0n}}], [p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))), p_left(z_a(z)), p_left(z_b(z)), p_did(z_a(z)), p_did(z_b(z)), ca, lf, did], (books_cx(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 4n, rest), 6n), Or.tally(rest, 6n), wake_same(woke, rest, 4n, 6n, {==})), facts_ci(e, 1n+f, z, Con{1n, rest}, facts))

def b_new_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), 17n, z_sand(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(M.wake(woke, 4n, rest), 2n)):
  +od = {facts_ord(e, 1n+f, z, Con{1n, rest}, facts) : Ord(1n+f, z, Con{1n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 1n), ord_qb(1n+f, z, Con{1n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{1n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  draw_on(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), 17n, z_sand(z), Or.tally(Con{1n, rest}, 2n), Or.tally(M.wake(woke, 4n, rest), 2n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.V{8n}}}, T.Plus{T.V{5n}, T.V{9n}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{4n}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Claim{T.V{6n}, T.K{0n}}], [p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))), p_left(z_a(z)), p_left(z_b(z)), p_did(z_a(z)), p_did(z_b(z)), sn, lf, did], (books_sx(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 4n, rest), 2n), Or.tally(rest, 2n), wake_same(woke, rest, 4n, 2n, {==})), facts_si(e, 1n+f, z, Con{1n, rest}, facts))

def b_new_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Age(e_y0(e), e_y1(e), z_sand(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(M.wake(woke, 4n, rest), 2n)):
  (%Equal.sym(Nat, Or.tally(M.wake(woke, 4n, rest), 2n), Or.tally(rest, 2n), wake_same(woke, rest, 4n, 2n, {==})) : Age(e_y0(e), e_y1(e), z_sand(z), _)
    facts_age(e, 1n+f, z, Con{1n, rest}, facts))

def b_new_o4(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Outlet(z_out(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), z_v(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), Nat.add(Nat.mul(40n, p_made(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}))), Nat.mul(80n, p_made(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), M.ones(p_seen(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})))), Nat.mul(2n, Nat.add(p_left(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), M.ones(p_seen(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})))))), Or.tally(M.wake(woke, 4n, rest), 4n), Or.tally(z_done(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), 4n)):
  +od = {facts_ord(e, 1n+f, z, Con{1n, rest}, facts) : Ord(1n+f, z, Con{1n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 1n), ord_qb(1n+f, z, Con{1n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{1n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  b_outlet(e_o(e), e_u(e), n, z_out(z), st, woke, z_v(z), e_lag(e), p_made(z_a(z)), p_made(z_b(z)), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(rest, 4n), Or.tally(z_done(z), 4n), ma, Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(lf, 1n))), Or.tally(M.wake(woke, 4n, rest), 4n), fin, gr, gear_lag(e, gear), A.mul_le_mul_l(80n, Nat.add(ma, n), Nat.add(p_made(z_b(z)), fin), books_out(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{2n, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{80n, T.V{4n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{2n, T.Plus{T.V{5n}, T.K{1n}}}}}, [T.Claim{T.Plus{T.V{2n}, T.Times{40n, T.V{4n}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.Plus{T.V{2n}, T.Times{40n, T.V{4n}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{3n}, T.K{0n}}, T.Claim{T.V{3n}, T.K{0n}}], [p_left(z_a(z)), M.ones(p_seen(z_a(z))), p_left(z_b(z)), M.ones(p_seen(z_b(z))), fin, lf], (books_grow(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (books_grow(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (sz, (sz, Unit{})))), {==}), wake_more(woke, rest, 4n, {==}), soft(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_ta(e, 1n+f, z, Con{1n, rest}, facts)), soft(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_tb(e, 1n+f, z, Con{1n, rest}, facts)), facts_o4(e, 1n+f, z, Con{1n, rest}, facts))

def b_new_ta(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Wait(B.fire_of(e_k(e)), p_seen(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), p_made(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), z_v(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), e_lag(e), s_room(z_out(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}))):
  wait_on(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), s_room(st), b_more(e_o(e), e_u(e), n, z_out(z), st, woke, gr), facts_ta(e, 1n+f, z, Con{1n, rest}, facts))

def b_new_tb(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Wait(B.fire_of(e_k(e)), p_seen(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), p_made(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), z_v(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), e_lag(e), s_room(z_out(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}))):
  wait_new(B.fire_of(e_k(e)), p_made(z_b(z)), ma, z_v(z), e_lag(e), s_room(z_out(z)), s_room(st), b_more(e_o(e), e_u(e), n, z_out(z), st, woke, gr), soft(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_tb(e, 1n+f, z, Con{1n, rest}, facts)), ev)

def b_new_kept(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Kept(e_t(e), e_h0(e), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), lefts(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), silicon(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})):
  kept_on(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), lefts(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), silicon(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), fin, honest_le(e_t(e), Nat.add(did, lf), Nat.add(p_left(z_b(z)), Nat.mul(40n, fin)), Nat.add(works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}), lefts(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)})), Nat.add(Nat.add(works(z), lefts(z)), Nat.mul(40n, fin)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.Times{40n, T.V{5n}}}}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Times{40n, T.V{5n}}}}}, [], [p_did(z_a(z)), did, p_left(z_a(z)), lf, p_left(z_b(z)), fin, p_did(z_b(z))], Unit{}, {==}), books_true(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{4n}}, T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{7n}}}, T.Claim{T.Plus{T.V{2n}, T.V{7n}}, T.V{6n}}], [p_made(z_a(z)), p_made(z_b(z)), Dr.many(s_due(z_out(z))), z_sold(z), fin, ma, Dr.many(s_due(st)), n], (books_all(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (is_same(Dr.many(s_due(st)), Nat.add(Dr.many(s_due(z_out(z))), n), b_many_on(e_o(e), e_u(e), n, z_out(z), st, woke, gr)), Unit{})), {==}), facts_kept(e, 1n+f, z, Con{1n, rest}, facts))

def b_new_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Ord(f, Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}, M.wake(woke, 4n, rest)):
  +od = {facts_ord(e, 1n+f, z, Con{1n, rest}, facts) : Ord(1n+f, z, Con{1n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 1n), ord_qb(1n+f, z, Con{1n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{1n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  cooked_b(f, z, rest, Pot{ca, sn, ma, qa, tu, lf, True{}, did}, st, woke, od, {==}, A.le_of_eq(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_out(z))), b_nap_on(e_o(e), e_u(e), n, z_out(z), st, woke, gr)), is_same(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_out(z))), b_nap_on(e_o(e), e_u(e), n, z_out(z), st, woke, gr)))

def b_facts(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: BGrew(e_o(e), e_u(e), n, z_out(z), st, woke), +ev: Why(B.fire_of(e_k(e)), p_made(z_b(z)), ma, s_room(st))) -> Facts(e, f, Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}, M.wake(woke, 4n, rest)):
  (facts_a(e, 1n+f, z, Con{1n, rest}, facts), (b_new_b(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (b_new_stall(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (b_new_warm(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (facts_coal(e, 1n+f, z, Con{1n, rest}, facts), (facts_sand(e, 1n+f, z, Con{1n, rest}, facts), (b_new_out(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (b_new_ci(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (b_new_si(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (facts_gc(e, 1n+f, z, Con{1n, rest}, facts), (facts_gs(e, 1n+f, z, Con{1n, rest}, facts), (b_new_age(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (facts_seal(e, 1n+f, z, Con{1n, rest}, facts), (b_new_o4(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (b_new_ta(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (b_new_tb(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), (b_new_kept(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev), b_new_ord(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g, gear, facts, b, gr, ev))))))))))))))))))


# ---- Visits to the belts ----

# The print before a visit.
def set_out(+e: Env, +z: Z, +rest: +List<Nat>) -> Here:
  Here{e, z, rest}

def none_or(d: Dr.Due) -> St.OneOf({Dr.many(d) == 0n : Nat}, T.Le(1n, Dr.many(d))):
  match d:
    case Dr.D0{}:
      Inl{{==}}
    case Dr.D1{e}:
      Inr{{==}}
    case Dr.D2{e, f}:
      Inr{{==}}
    case Dr.D3{e, f, h}:
      Inr{{==}}

def none_rear(d: Dr.Due, +no: {Dr.many(d) == 0n : Nat}) -> {Dr.rear(d) == 0n : Nat}:
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      Empty.absurd({e == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 1n, 0n, no)))
    case Dr.D2{e, f}:
      Empty.absurd({f == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 2n, 0n, no)))
    case Dr.D3{e, f, h}:
      Empty.absurd({h == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 3n, 0n, no)))

def up_one(+a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(a, 1n+b):
  A.le_trans(a, b, 1n+b, h, A.le_succ(b))

def not_none(+n: Nat, -R: Data, +some: T.Le(1n, n), +no: {n == 0n : Nat}) -> R:
  Empty.absurd(R, A.false_true((%no : T.Le(1n, _)
    some)))

def turn_sum(+x: Nat, +j: Nat, +c: Nat) -> {Nat.add(Nat.add(x, j), c) == Nat.add(Nat.add(c, x), j) : Nat}:
  A.le_antisym(Nat.add(Nat.add(x, j), c), Nat.add(Nat.add(c, x), j), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{1n}}}, [], [x, j, c], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}}, [], [c, x, j], Unit{}, {==}))

def roof_is(n: Nat, +j: Nat, +c: Nat) -> {Dr.roof(1n+n, j, c) == Nat.add(Nat.mul(n, c), j) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      Equal.trans(Nat, Nat.add(Dr.roof(1n+m, j, c), c), Nat.add(Nat.add(Nat.mul(m, c), j), c), Nat.add(Nat.add(c, Nat.mul(m, c)), j),
        Equal.cong(Nat, Nat, w => Nat.add(w, c), Dr.roof(1n+m, j, c), Nat.add(Nat.mul(m, c), j), roof_is(m, j, c)),
        turn_sum(Nat.mul(m, c), j, c))

def or_left(a: Bool, -b: Bool, +h: {Bool.or(a, b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))

def or_right(a: Bool, -b: Bool, +h: {Bool.or(a, b) == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case False{}:
      h
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(h))

def guard_no(+x: Nat, b: Bool, -c: B.Cell, +e: {Nat.is_lt(x, 10n) == b : Bool}, +h: {B.taken(B.guard(b, c)) == False{} : Bool}) -> T.Le(10n, x):
  match b:
    case False{}:
      A.le_of_lt_false(x, 10n, e)
    case True{}:
      Empty.absurd(T.Le(10n, x), A.true_false(h))

def kept_same(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat, +si2: Nat, +le: T.Le(si, si2), +x: Kept(t, h0, did, left, si)) -> Kept(t, h0, did, left, si2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      A.le_trans(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 78n), Nat.add(Nat.mul(40n, si2), 78n), x,
        A.add_le_add_r(Nat.mul(40n, si), Nat.mul(40n, si2), 78n, A.mul_le_mul_l(40n, si, si2, le)))

def stall_on(+s: Nat, +w: Nat, +cx: Nat, +sx: Nat, +cx2: Nat, +sx2: Nat, +c: T.Le(cx2, cx), +d: T.Le(sx2, sx), x: Stall(s, w, cx, sx)) -> Stall(s, w, cx2, sx2):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{A.le_trans(cx2, cx, 598n, c, y)}}
    case Inr{Inr{y}}:
      Inr{Inr{A.le_trans(sx2, sx, 358n, d, y)}}

def roof_five(+n: Nat, +f: Nat, +le: T.Le(f, Dr.roof(1n+n, 12n, 5n))) -> T.Le(f, Nat.add(7n, Nat.add(5n, Nat.mul(5n, n)))):
  A.le_trans(f, Nat.add(Nat.mul(n, 5n), 12n), Nat.add(7n, Nat.add(5n, Nat.mul(5n, n))), (%roof_is(n, 12n, 5n) : T.Le(f, _)
      le), (%A.mul_comm(5n, n) : T.Le(Nat.add(_, 12n), Nat.add(7n, Nat.add(5n, Nat.mul(5n, n))))
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.Plus{T.K{7n}, T.Plus{T.K{5n}, T.V{0n}}}}, [], [Nat.mul(5n, n)], Unit{}, {==})))

def roof_twelve(+n: Nat, +f: Nat, +le: T.Le(f, Dr.roof(1n+n, 28n, 12n))) -> T.Le(f, Nat.add(17n, Nat.add(11n, Nat.mul(12n, n)))):
  A.le_trans(f, Nat.add(Nat.mul(n, 12n), 28n), Nat.add(17n, Nat.add(11n, Nat.mul(12n, n))), (%roof_is(n, 28n, 12n) : T.Le(f, _)
      le), (%A.mul_comm(12n, n) : T.Le(Nat.add(_, 28n), Nat.add(17n, Nat.add(11n, Nat.mul(12n, n))))
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{28n}}, T.Plus{T.K{17n}, T.Plus{T.K{11n}, T.V{0n}}}}, [], [Nat.mul(12n, n)], Unit{}, {==})))

def jam_coal(+n: Nat, +y: Nat, +h: T.Le(Nat.mul(40n, Nat.add(21n, n)), y)) -> T.Le(Nat.add(798n, Nat.add(3n, Nat.mul(2n, Nat.add(5n, Nat.mul(5n, n))))), Nat.add(y, Nat.mul(5n, 40n))):
  T.lin(T.Claim{T.Plus{T.K{798n}, T.Plus{T.K{3n}, T.Times{2n, T.Plus{T.K{5n}, T.Times{5n, T.V{0n}}}}}}, T.Plus{T.V{1n}, T.K{200n}}}, [T.Claim{T.Times{40n, T.Plus{T.K{21n}, T.V{0n}}}, T.V{1n}}], [n, y], (h, Unit{}), {==})

def jam_sand(+n: Nat, +y: Nat, +h: T.Le(Nat.mul(20n, Nat.add(21n, n)), y), +few: T.Le(n, 2n)) -> T.Le(Nat.add(458n, Nat.add(3n, Nat.mul(2n, Nat.add(11n, Nat.mul(12n, n))))), Nat.add(y, Nat.mul(5n, 20n))):
  T.lin(T.Claim{T.Plus{T.K{458n}, T.Plus{T.K{3n}, T.Times{2n, T.Plus{T.K{11n}, T.Times{12n, T.V{0n}}}}}}, T.Plus{T.V{1n}, T.K{100n}}}, [T.Claim{T.Times{20n, T.Plus{T.K{21n}, T.V{0n}}}, T.V{1n}}, T.Claim{T.V{0n}, T.K{2n}}, T.Claim{T.V{0n}, T.K{2n}}, T.Claim{T.V{0n}, T.K{2n}}, T.Claim{T.V{0n}, T.K{2n}}], [n, y], (h, (few, (few, (few, (few, Unit{}))))), {==})

def more_yet(+x: Nat, +l: Nat, +w: Nat) -> T.Le(x, Nat.add(Nat.add(x, l), w)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [x, l, w], Unit{}, {==})

# Seen by the tick: the deadline of the last item is one less, or was for this one.
def draw_seen(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +d: Nat, +s: Strip, +s2: Strip, +ah: Nat, -ah2: Nat, +le: T.Le(y, y2), +far: T.Le(Dr.rear(s_due(s2)), A.pred(Dr.rear(s_due(s)))), +low: {s_low(s2) == Dr.lowest(s_load(s2)) : U32},
  x: Drawing(e, p, full, a, h, y, d, s, ah)) -> Drawing(e, p, full, a, h, y2, d, s2, ah2):
  match x:
    case Inl{z}:
      (g, old) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s2)), y2, le,
        St.line_less(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), A.le_trans(Dr.rear(s_due(s2)), A.pred(Dr.rear(s_due(s))), Dr.rear(s_due(s)), far, Cr.pred_le(Dr.rear(s_due(s)))), g)), low)}
    case Inr{z}:
      (g, some) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s2)), y2, le,
        St.line_seen(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), far, g)), low)}

# A stuck belt, and 20 in the smelters.
def draw_jams(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +d: Nat, +s: Strip, +s2: Strip, +ah: Nat, -ah2: Nat, +le: T.Le(y, y2), +r: Nat, +top: T.Le(Dr.rear(s_due(s2)), Nat.add(d, r)), +much: T.Le(Nat.add(full, Nat.add(3n, Nat.mul(2n, r))), Nat.add(y2, Nat.mul(5n, p))),
  +low: {s_low(s2) == Dr.lowest(s_load(s2)) : U32}, x: Drawing(e, p, full, a, h, y, d, s, ah)) -> Drawing(e, p, full, a, h, y2, d, s2, ah2):
  match x:
    case Inl{z}:
      (g, old) = z
      Inl{(St.line_jams(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y2, d, d, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), r, top, much,
        St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s)), y2, le, g)), low)}
    case Inr{z}:
      (g, some) = z
      Inl{(St.line_jams(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y2, 1n+d, d, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), r, top, much,
        St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 1n+d, Dr.rear(s_due(s)), y2, le, g)), low)}

# ---- The sand's belt ----

def top_none(x: Nat, +y: Nat, +h: T.Le(Nat.add(1n+x, y), 1n)) -> {x == 0n : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+r:
      Empty.absurd({1n+r == 0n : Nat}, A.false_true(h))

def top_last(+x: Nat, +y: Nat, +w: Nat, +h: T.Le(Nat.add(1n+x, Nat.add(y, w)), 1n)) -> T.Le(1n+y, 1n):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{0n}, T.V{2n}}}, T.K{1n}}], [y, x, w], (h, Unit{}), {==})

def young_now(+y0: U32, +y1: U32, +s: Strip, +ah: Nat, +some: T.Le(1n, Dr.many(s_due(s))), +on: T.Le(1n, ah), x: Age(y0, y1, s, ah)) -> Gb.Young(y0, s_load(s)):
  match x:
    case Inl{y}:
      not_none(Dr.many(s_due(s)), Gb.Young(y0, s_load(s)), some, y)
    case Inr{Inl{y}}:
      (g, no) = y
      not_none(ah, Gb.Young(y0, s_load(s)), on, no)
    case Inr{Inr{y}}:
      (g, some) = y
      g

def young_many(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, +y: U32, r: Dr.Row(o, v, c, it, d, load), x: Gb.Young(y, load)) -> T.Le(1n, Dr.many(d)):
  match d load:
    case Dr.D0{} M.Empty{}:
      Empty.absurd(T.Le(1n, 0n), x)
    case Dr.D0{} M.One{+a, +p}:
      Empty.absurd(T.Le(1n, 0n), r)
    case Dr.D0{} M.Two{+a, +p, +b, +q}:
      Empty.absurd(T.Le(1n, 0n), r)
    case Dr.D0{} M.Three{+a, +p, +b, +q, +k, +w}:
      Empty.absurd(T.Le(1n, 0n), r)
    case Dr.D1{e} l:
      {==}
    case Dr.D2{e, f} l:
      {==}
    case Dr.D3{e, f, h} l:
      {==}

def shut_side(b: Bool, +s: U32, +x: U32, +e: {U32.is_lt(s, x) == b : Bool}, +le: T.Below(x, s)) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.V{0n}}], [T.val(s), T.val(x)], (T.lt_val(s, x, e), (T.le_val(x, s, le), Unit{})), {==})))

# An item near its start keeps the side of the belt shut.
def seal_on(+p: Pot, +s: Strip, +y: U32, +some: T.Le(1n, Dr.many(s_due(s))), +lw: {s_low(s) == Dr.lowest(s_load(s)) : U32}, +g: Gb.Young(y, s_load(s)), +shy: T.Below(y, M.side_gap())) -> Seal(p, s):
  Inr{(some, (%Equal.sym(U32, s_low(s), Dr.lowest(s_load(s)), lw) : {M.open(_, True{}) == False{} : Bool}
    shut_side(U32.is_lt(M.side_gap(), Dr.lowest(s_load(s))), M.side_gap(), Dr.lowest(s_load(s)), {==}, T.below_trans(Dr.lowest(s_load(s)), y, M.side_gap(), Gb.young_low(s_load(s), y, g), shy))))}

def seal_none(+p: Pot, +s: Strip, +s2: Strip, +no: {Dr.many(s_due(s)) == 0n : Nat}, x: Seal(p, s)) -> Seal(p, s2):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      (some, z) = y
      not_none(Dr.many(s_due(s)), Seal(p, s2), some, no)

# ---- The outlet's belt ----

def once_now(+v: Bool, +ah: Nat, +room: Nat, +on: T.Le(1n, ah), x: St.OneOf({v == False{} : Bool}, St.OneOf({ah == 0n : Nat}, T.Le(10n, room)))) -> St.OneOf({v == False{} : Bool}, T.Le(10n, room)):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      not_none(ah, St.OneOf({v == False{} : Bool}, T.Le(10n, room)), on, y)
    case Inr{Inr{y}}:
      Inr{y}

def ten(r: Nat, +x: Nat, +h: T.Le(10n, r)) -> T.Le(9n, Nat.add(A.pred(r), x)):
  match r:
    case 0n:
      Empty.absurd(T.Le(9n, Nat.add(0n, x)), A.false_true(h))
    case 1n++k:
      T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{10n}, T.Plus{T.K{1n}, T.V{0n}}}], [k, x], (h, Unit{}), {==})

def later(+r: Nat, +x: Nat, +h: T.Le(9n, Nat.add(r, x))) -> T.Le(9n, Nat.add(A.pred(r), 1n+x)):
  T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.K{9n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{0n}}}], [A.pred(r), x, r], (h, (St.pred_least(r), Unit{})), {==})

def wait_seen(fire: Bool, seen: Bool, +made: Nat, v: Bool, +lag: Nat, +r: Nat, +ov: St.OneOf({v == False{} : Bool}, T.Le(10n, r)), x: Wait(fire, seen, made, v, lag, r)) -> Wait(fire, seen, made, True{}, lag, A.pred(r)):
  match fire seen v ov x:
    case True{} True{} +w +y Inl{z}:
      Inl{z}
    case True{} False{} +w +y Inl{z}:
      Inl{z}
    case False{} True{} +w +y Inl{z}:
      Inl{z}
    case False{} False{} +w +y Inl{z}:
      Inl{z}
    case True{} True{} +w Inr{+y} Inr{z}:
      Inr{ten(r, 1n, y)}
    case True{} False{} +w Inr{+y} Inr{z}:
      Inr{ten(r, 1n+lag, y)}
    case False{} True{} +w Inr{+y} Inr{z}:
      Inr{ten(r, 1n+lag, y)}
    case False{} False{} +w Inr{+y} Inr{z}:
      Inr{ten(r, 1n+lag, y)}
    case True{} True{} False{} Inl{y} Inr{z}:
      Inr{later(r, 0n, z)}
    case True{} False{} False{} Inl{y} Inr{z}:
      Inr{later(r, lag, z)}
    case False{} True{} False{} Inl{y} Inr{z}:
      Inr{later(r, lag, z)}
    case False{} False{} False{} Inl{y} Inr{z}:
      Inr{later(r, lag, z)}
    case True{} True{} True{} Inl{y} Inr{z}:
      Empty.absurd(Wait(True{}, True{}, made, True{}, lag, A.pred(r)), A.true_false(y))
    case True{} False{} True{} Inl{y} Inr{z}:
      Empty.absurd(Wait(True{}, False{}, made, True{}, lag, A.pred(r)), A.true_false(y))
    case False{} True{} True{} Inl{y} Inr{z}:
      Empty.absurd(Wait(False{}, True{}, made, True{}, lag, A.pred(r)), A.true_false(y))
    case False{} False{} True{} Inl{y} Inr{z}:
      Empty.absurd(Wait(False{}, False{}, made, True{}, lag, A.pred(r)), A.true_false(y))

def soon(+ov: Nat, +lg: Nat, +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), +h: T.Le(9n, Nat.add(0n, Nat.add(ov, lg)))) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{9n}, T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{5n}}], [ov, lg], (h, (o1, (l5, Unit{}))), {==}))

# One visit: the room is one less.
def pot_seen(r: Nat, +ma: Nat, +mb: Nat, +ov: Nat, +lg: Nat, +sp: Nat, +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n), +wa: St.OneOf({ma == 0n : Nat}, T.Le(9n, Nat.add(r, Nat.add(ov, lg)))), +wb: St.OneOf({mb == 0n : Nat}, T.Le(9n, Nat.add(r, Nat.add(ov, lg)))),
  +pot: T.Le(Nat.add(Nat.mul(3n, r), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, ov))), Nat.add(sp, 24n))) -> T.Le(Nat.add(Nat.mul(3n, A.pred(r)), Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), Nat.mul(3n, 1n))), Nat.add(sp, 24n)):
  match r wa wb:
    case 1n++k x y:
      T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.K{3n}}}, T.Plus{T.V{3n}, T.K{24n}}}, [T.Claim{T.Plus{T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.Times{3n, T.V{4n}}}}, T.Plus{T.V{3n}, T.K{24n}}}], [k, ma, mb, sp, ov], (pot, Unit{}), {==})
    case 0n Inl{x} Inl{y}:
      %Equal.sym(Nat, ma, 0n, x) : T.Le(Nat.add(0n, Nat.add(Nat.add(Nat.mul(40n, _), Nat.mul(80n, mb)), 3n)), Nat.add(sp, 24n))
      %Equal.sym(Nat, mb, 0n, y) : T.Le(Nat.add(0n, Nat.add(Nat.add(0n, Nat.mul(80n, _)), 3n)), Nat.add(sp, 24n))
      T.lin(T.Claim{T.K{3n}, T.Plus{T.V{0n}, T.K{24n}}}, [], [sp], Unit{}, {==})
    case 0n Inr{+x} y:
      Empty.absurd(T.Le(Nat.add(0n, Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), 3n)), Nat.add(sp, 24n)), soon(ov, lg, o1, l5, x))
    case 0n Inl{x} Inr{+y}:
      Empty.absurd(T.Le(Nat.add(0n, Nat.add(Nat.add(Nat.mul(40n, ma), Nat.mul(80n, mb)), 3n)), Nat.add(sp, 24n)), soon(ov, lg, o1, l5, y))

# With 8 visits to go at most, the side is open.
def rear_many(d: Dr.Due, +h: T.Le(9n, Dr.rear(d))) -> T.Le(1n, Dr.many(d)):
  match d:
    case Dr.D0{}:
      Empty.absurd(T.Le(1n, 0n), A.false_true(h))
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, g}:
      {==}

def side_low(b: Bool, +o: U32, +u: Nat, +sg: U32, +js: {M.side_gap() == sg : U32}, +far: T.Le(Nat.add(1n+T.val(sg), Nat.mul(8n, u)), T.val(o)), +load: M.Load, +low: U32, +d: Dr.Due, +q: Nat, +row: Dr.Row(o, u, 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +fit: T.Le(Dr.rear(d), q), +e: {Nat.is_lt(Dr.rear(d), 9n) == b : Bool}) -> St.OneOf(M.Both(T.Le(1n, Dr.many(d)), T.Le(9n, q)), {M.open(low, True{}) == True{} : Bool}):
  match b:
    case False{}:
      +r9 = {A.le_of_lt_false(Dr.rear(d), 9n, e) : T.Le(9n, Dr.rear(d))}
      Inl{(rear_many(d, r9), A.le_trans(9n, Dr.rear(d), q, r9, fit))}
    case True{}:
      +le = {A.succ_le_of_lt(Dr.rear(d), 9n, e) : T.Le(1n+Dr.rear(d), 9n)}
      Inr{(%Equal.sym(U32, low, Dr.lowest(load), lw) : {M.open(_, True{}) == True{} : Bool}
        Gd.side_open(load, d, o, u, 12n, M.Silicon{}, sg, 8n, js, far, row, le))}

def coal_up_coal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})):
  ((%bare_row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts)), no) : Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), _)
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts))), (lane_tall(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts)), Inl{no}))

def coal_up_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})), 7n, z_coal(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(rest, 6n)):
  draw_seen(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), 7n, z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, Or.tally(Con{6n, rest}, 6n), Or.tally(rest, 6n), A.le_refl(Nat.add(coal_x(z), works(z))), (%Equal.sym(Nat, Dr.rear(s_due(z_coal(z))), 0n, none_rear(s_due(z_coal(z)), no)) : T.Le(_, A.pred(_))
    {==}), {==}, facts_ci(e, 1n+f, z, Con{6n, rest}, facts))

def coal_up_gc(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_coal(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}))):
  Unit{}

def coal_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  awake_6(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, facts_ord(e, 1n+f, z, Con{6n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def coal_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (facts_a(e, 1n+f, z, Con{6n, rest}, facts), (facts_b(e, 1n+f, z, Con{6n, rest}, facts), (facts_stall(e, 1n+f, z, Con{6n, rest}, facts), (facts_warm(e, 1n+f, z, Con{6n, rest}, facts), (coal_up_coal(e, f, z, rest, gear, facts, no, dz, zz), (facts_sand(e, 1n+f, z, Con{6n, rest}, facts), (facts_out(e, 1n+f, z, Con{6n, rest}, facts), (coal_up_ci(e, f, z, rest, gear, facts, no, dz, zz), (facts_si(e, 1n+f, z, Con{6n, rest}, facts), (coal_up_gc(e, f, z, rest, gear, facts, no, dz, zz), (facts_gs(e, 1n+f, z, Con{6n, rest}, facts), (facts_age(e, 1n+f, z, Con{6n, rest}, facts), (facts_seal(e, 1n+f, z, Con{6n, rest}, facts), (facts_o4(e, 1n+f, z, Con{6n, rest}, facts), (facts_ta(e, 1n+f, z, Con{6n, rest}, facts), (facts_tb(e, 1n+f, z, Con{6n, rest}, facts), (facts_kept(e, 1n+f, z, Con{6n, rest}, facts), coal_up_ord(e, f, z, rest, gear, facts, no, dz, zz))))))))))))))))))

def coal_nap_coal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})):
  ((%bare_row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts)), no) : Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), _)
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts))), (lane_tall(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts)), Inl{no}))

def coal_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})), 7n, z_coal(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 6n)):
  draw_seen(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), 7n, z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, Or.tally(Con{6n, rest}, 6n), Or.tally(M.swap(rest), 6n), A.le_refl(Nat.add(coal_x(z), works(z))), (%Equal.sym(Nat, Dr.rear(s_due(z_coal(z))), 0n, none_rear(s_due(z_coal(z)), no)) : T.Le(_, A.pred(_))
    {==}), {==}, facts_ci(e, 1n+f, z, Con{6n, rest}, facts))

def coal_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})), 17n, z_sand(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 2n)):
  draw_on(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), 17n, z_sand(z), Or.tally(Con{6n, rest}, 2n), Or.tally(M.swap(rest), 2n), A.le_refl(Nat.add(sand_x(z), works(z))), is_same(Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)), facts_si(e, 1n+f, z, Con{6n, rest}, facts))

def coal_nap_gc(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_coal(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}))):
  Unit{}

def coal_nap_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Age(e_y0(e), e_y1(e), z_sand(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 2n)):
  (%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : Age(e_y0(e), e_y1(e), z_sand(z), _)
    facts_age(e, 1n+f, z, Con{6n, rest}, facts))

def coal_nap_o4(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(z_out(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), z_v(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), Nat.add(Nat.mul(40n, p_made(z_a(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}))), Nat.mul(80n, p_made(z_b(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})), M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})))), Nat.mul(2n, Nat.add(p_left(z_b(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})))))), Or.tally(M.swap(rest), 4n), Or.tally(z_done(Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), 4n)):
  (%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : Outlet(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), _, Or.tally(z_done(z), 4n))
    facts_o4(e, 1n+f, z, Con{6n, rest}, facts))

def coal_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  asleep_6(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, facts_ord(e, 1n+f, z, Con{6n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def coal_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{6n, rest}, facts), (facts_b(e, 1n+f, z, Con{6n, rest}, facts), (facts_stall(e, 1n+f, z, Con{6n, rest}, facts), (facts_warm(e, 1n+f, z, Con{6n, rest}, facts), (coal_nap_coal(e, f, z, rest, gear, facts, no, dz, zz), (facts_sand(e, 1n+f, z, Con{6n, rest}, facts), (facts_out(e, 1n+f, z, Con{6n, rest}, facts), (coal_nap_ci(e, f, z, rest, gear, facts, no, dz, zz), (coal_nap_si(e, f, z, rest, gear, facts, no, dz, zz), (coal_nap_gc(e, f, z, rest, gear, facts, no, dz, zz), (facts_gs(e, 1n+f, z, Con{6n, rest}, facts), (coal_nap_age(e, f, z, rest, gear, facts, no, dz, zz), (facts_seal(e, 1n+f, z, Con{6n, rest}, facts), (coal_nap_o4(e, f, z, rest, gear, facts, no, dz, zz), (facts_ta(e, 1n+f, z, Con{6n, rest}, facts), (facts_tb(e, 1n+f, z, Con{6n, rest}, facts), (facts_kept(e, 1n+f, z, Con{6n, rest}, facts), coal_nap_ord(e, f, z, rest, gear, facts, no, dz, zz))))))))))))))))))

def coal_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 6n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, coal_up(e, f, z, rest, gear, facts, no, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_f(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z)), s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}, (M.swap(rest), ({==}, (gear, coal_nap(e, f, z, rest, gear, facts, no, dz, zz)))))

def sand_up_sand(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  ((%bare_row(e_o(e), e_u(e), 12n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts)), no) : Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, s_due(z_sand(z)), _)
    lane_row(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts))), (lane_tall(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts)), Inl{no}))

def sand_up_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})), 17n, z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(rest, 2n)):
  draw_seen(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), 17n, z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, Or.tally(Con{2n, rest}, 2n), Or.tally(rest, 2n), A.le_refl(Nat.add(sand_x(z), works(z))), (%Equal.sym(Nat, Dr.rear(s_due(z_sand(z))), 0n, none_rear(s_due(z_sand(z)), no)) : T.Le(_, A.pred(_))
    {==}), {==}, facts_si(e, 1n+f, z, Con{2n, rest}, facts))

def sand_up_gs(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}))):
  Unit{}

def sand_up_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Age(e_y0(e), e_y1(e), z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(rest, 2n)):
  Inl{no}

def sand_up_seal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Seal(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  seal_none(z_a(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, no, facts_seal(e, 1n+f, z, Con{2n, rest}, facts))

def sand_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  awake_2(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, facts_ord(e, 1n+f, z, Con{2n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def sand_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (facts_a(e, 1n+f, z, Con{2n, rest}, facts), (facts_b(e, 1n+f, z, Con{2n, rest}, facts), (facts_stall(e, 1n+f, z, Con{2n, rest}, facts), (facts_warm(e, 1n+f, z, Con{2n, rest}, facts), (facts_coal(e, 1n+f, z, Con{2n, rest}, facts), (sand_up_sand(e, f, z, rest, gear, facts, no, dz, zz), (facts_out(e, 1n+f, z, Con{2n, rest}, facts), (facts_ci(e, 1n+f, z, Con{2n, rest}, facts), (sand_up_si(e, f, z, rest, gear, facts, no, dz, zz), (facts_gc(e, 1n+f, z, Con{2n, rest}, facts), (sand_up_gs(e, f, z, rest, gear, facts, no, dz, zz), (sand_up_age(e, f, z, rest, gear, facts, no, dz, zz), (sand_up_seal(e, f, z, rest, gear, facts, no, dz, zz), (facts_o4(e, 1n+f, z, Con{2n, rest}, facts), (facts_ta(e, 1n+f, z, Con{2n, rest}, facts), (facts_tb(e, 1n+f, z, Con{2n, rest}, facts), (facts_kept(e, 1n+f, z, Con{2n, rest}, facts), sand_up_ord(e, f, z, rest, gear, facts, no, dz, zz))))))))))))))))))

def sand_nap_sand(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})):
  ((%bare_row(e_o(e), e_u(e), 12n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts)), no) : Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, s_due(z_sand(z)), _)
    lane_row(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts))), (lane_tall(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts)), Inl{no}))

def sand_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})), 7n, z_coal(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 6n)):
  draw_on(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), 7n, z_coal(z), Or.tally(Con{2n, rest}, 6n), Or.tally(M.swap(rest), 6n), A.le_refl(Nat.add(coal_x(z), works(z))), is_same(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), facts_ci(e, 1n+f, z, Con{2n, rest}, facts))

def sand_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})), 17n, z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 2n)):
  draw_seen(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), 17n, z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, Or.tally(Con{2n, rest}, 2n), Or.tally(M.swap(rest), 2n), A.le_refl(Nat.add(sand_x(z), works(z))), (%Equal.sym(Nat, Dr.rear(s_due(z_sand(z))), 0n, none_rear(s_due(z_sand(z)), no)) : T.Le(_, A.pred(_))
    {==}), {==}, facts_si(e, 1n+f, z, Con{2n, rest}, facts))

def sand_nap_gs(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}))):
  Unit{}

def sand_nap_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Age(e_y0(e), e_y1(e), z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 2n)):
  Inl{no}

def sand_nap_seal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Seal(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})):
  seal_none(z_a(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, no, facts_seal(e, 1n+f, z, Con{2n, rest}, facts))

def sand_nap_o4(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), z_v(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), Nat.add(Nat.mul(40n, p_made(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}))), Nat.mul(80n, p_made(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})), M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})))), Nat.mul(2n, Nat.add(p_left(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)})))))), Or.tally(M.swap(rest), 4n), Or.tally(z_done(Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}), 4n)):
  (%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : Outlet(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), _, Or.tally(z_done(z), 4n))
    facts_o4(e, 1n+f, z, Con{2n, rest}, facts))

def sand_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  asleep_2(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, facts_ord(e, 1n+f, z, Con{2n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def sand_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{2n, rest}, facts), (facts_b(e, 1n+f, z, Con{2n, rest}, facts), (facts_stall(e, 1n+f, z, Con{2n, rest}, facts), (facts_warm(e, 1n+f, z, Con{2n, rest}, facts), (facts_coal(e, 1n+f, z, Con{2n, rest}, facts), (sand_nap_sand(e, f, z, rest, gear, facts, no, dz, zz), (facts_out(e, 1n+f, z, Con{2n, rest}, facts), (sand_nap_ci(e, f, z, rest, gear, facts, no, dz, zz), (sand_nap_si(e, f, z, rest, gear, facts, no, dz, zz), (facts_gc(e, 1n+f, z, Con{2n, rest}, facts), (sand_nap_gs(e, f, z, rest, gear, facts, no, dz, zz), (sand_nap_age(e, f, z, rest, gear, facts, no, dz, zz), (sand_nap_seal(e, f, z, rest, gear, facts, no, dz, zz), (sand_nap_o4(e, f, z, rest, gear, facts, no, dz, zz), (facts_ta(e, 1n+f, z, Con{2n, rest}, facts), (facts_tb(e, 1n+f, z, Con{2n, rest}, facts), (facts_kept(e, 1n+f, z, Con{2n, rest}, facts), sand_nap_ord(e, f, z, rest, gear, facts, no, dz, zz))))))))))))))))))

def sand_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 2n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, sand_up(e, f, z, rest, gear, facts, no, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_f(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z)), s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), z_done(z), z_sold(z), z_v(z)}, (M.swap(rest), ({==}, (gear, sand_nap(e, f, z, rest, gear, facts, no, dz, zz)))))

def out_up_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})):
  ((%bare_row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_out(z)), s_load(z_out(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{4n, rest}, facts)), no) : Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_out(z)), _)
    lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{4n, rest}, facts))), (lane_tall(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{4n, rest}, facts)), Inl{no}))

def out_up_o4(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Outlet(z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}), z_v(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}), Nat.add(Nat.mul(40n, p_made(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}))), Nat.mul(80n, p_made(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})), M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})))), Nat.mul(2n, Nat.add(p_left(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})))))), Or.tally(rest, 4n), Or.tally(z_done(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}), 4n)):
  ((%Equal.sym(Nat, Dr.rear(s_due(z_out(z))), 0n, none_rear(s_due(z_out(z)), no)) : T.Le(_, A.pred(s_room(z_out(z))))
    A.zero_le(A.pred(s_room(z_out(z))))), (Inr{{==}}, (pot_seen(s_room(z_out(z)), p_made(z_a(z)), p_made(z_b(z)), M.ones(z_v(z)), e_lag(e), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), T.bit_le(z_v(z)), gear_lag(e, gear), soft(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_ta(e, 1n+f, z, Con{4n, rest}, facts)), soft(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_tb(e, 1n+f, z, Con{4n, rest}, facts)), outlet_pot(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))), (top_last(Or.tally(rest, 4n), Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))), ord_up_out(1n+f, z, Con{4n, rest}, facts_ord(e, 1n+f, z, Con{4n, rest}, facts))), Inr{Inl{top_none(Or.tally(rest, 4n), Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z)))), ord_up_out(1n+f, z, Con{4n, rest}, facts_ord(e, 1n+f, z, Con{4n, rest}, facts)))}}))))

def out_up_ta(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Wait(B.fire_of(e_k(e)), p_seen(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})), p_made(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})), z_v(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}), e_lag(e), s_room(z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}))):
  wait_seen(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), once_now(z_v(z), Or.tally(Con{4n, rest}, 4n), s_room(z_out(z)), A.zero_le(Or.tally(rest, 4n)), outlet_once(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))), facts_ta(e, 1n+f, z, Con{4n, rest}, facts))

def out_up_tb(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Wait(B.fire_of(e_k(e)), p_seen(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})), p_made(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}})), z_v(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}), e_lag(e), s_room(z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}))):
  wait_seen(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), once_now(z_v(z), Or.tally(Con{4n, rest}, 4n), s_room(z_out(z)), A.zero_le(Or.tally(rest, 4n)), outlet_once(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))), facts_tb(e, 1n+f, z, Con{4n, rest}, facts))

def out_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}, rest):
  awake_4(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, facts_ord(e, 1n+f, z, Con{4n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def out_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}, rest):
  (facts_a(e, 1n+f, z, Con{4n, rest}, facts), (facts_b(e, 1n+f, z, Con{4n, rest}, facts), (facts_stall(e, 1n+f, z, Con{4n, rest}, facts), (facts_warm(e, 1n+f, z, Con{4n, rest}, facts), (facts_coal(e, 1n+f, z, Con{4n, rest}, facts), (facts_sand(e, 1n+f, z, Con{4n, rest}, facts), (out_up_out(e, f, z, rest, gear, facts, no, dz, zz), (facts_ci(e, 1n+f, z, Con{4n, rest}, facts), (facts_si(e, 1n+f, z, Con{4n, rest}, facts), (facts_gc(e, 1n+f, z, Con{4n, rest}, facts), (facts_gs(e, 1n+f, z, Con{4n, rest}, facts), (facts_age(e, 1n+f, z, Con{4n, rest}, facts), (facts_seal(e, 1n+f, z, Con{4n, rest}, facts), (out_up_o4(e, f, z, rest, gear, facts, no, dz, zz), (out_up_ta(e, f, z, rest, gear, facts, no, dz, zz), (out_up_tb(e, f, z, rest, gear, facts, no, dz, zz), (facts_kept(e, 1n+f, z, Con{4n, rest}, facts), out_up_ord(e, f, z, rest, gear, facts, no, dz, zz))))))))))))))))))

def out_nap_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})):
  ((%bare_row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_out(z)), s_load(z_out(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{4n, rest}, facts)), no) : Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_out(z)), _)
    lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{4n, rest}, facts))), (lane_tall(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{4n, rest}, facts)), Inl{no}))

def out_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), works(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})), 7n, z_coal(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), Or.tally(M.swap(rest), 6n)):
  draw_on(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), 7n, z_coal(z), Or.tally(Con{4n, rest}, 6n), Or.tally(M.swap(rest), 6n), A.le_refl(Nat.add(coal_x(z), works(z))), is_same(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), facts_ci(e, 1n+f, z, Con{4n, rest}, facts))

def out_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), works(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})), 17n, z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), Or.tally(M.swap(rest), 2n)):
  draw_on(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), 17n, z_sand(z), Or.tally(Con{4n, rest}, 2n), Or.tally(M.swap(rest), 2n), A.le_refl(Nat.add(sand_x(z), works(z))), is_same(Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)), facts_si(e, 1n+f, z, Con{4n, rest}, facts))

def out_nap_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Age(e_y0(e), e_y1(e), z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), Or.tally(M.swap(rest), 2n)):
  (%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : Age(e_y0(e), e_y1(e), z_sand(z), _)
    facts_age(e, 1n+f, z, Con{4n, rest}, facts))

def out_nap_o4(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), z_v(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), Nat.add(Nat.mul(40n, p_made(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}))), Nat.mul(80n, p_made(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})), M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})))), Nat.mul(2n, Nat.add(p_left(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})))))), Or.tally(M.swap(rest), 4n), Or.tally(z_done(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), 4n)):
  ((%Equal.sym(Nat, Dr.rear(s_due(z_out(z))), 0n, none_rear(s_due(z_out(z)), no)) : T.Le(_, A.pred(s_room(z_out(z))))
    A.zero_le(A.pred(s_room(z_out(z))))), (Inr{{==}}, (pot_seen(s_room(z_out(z)), p_made(z_a(z)), p_made(z_b(z)), M.ones(z_v(z)), e_lag(e), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), T.bit_le(z_v(z)), gear_lag(e, gear), soft(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_ta(e, 1n+f, z, Con{4n, rest}, facts)), soft(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_tb(e, 1n+f, z, Con{4n, rest}, facts)), outlet_pot(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))), (A.le_trans(Or.tally(z_done(z), 4n), M.ones(z_v(z)), 1n, outlet_past(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts)), T.bit_le(z_v(z))), Inr{Inl{Equal.trans(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), 0n, Or.count_swap(rest, 4n), top_none(Or.tally(rest, 4n), Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z)))), ord_up_out(1n+f, z, Con{4n, rest}, facts_ord(e, 1n+f, z, Con{4n, rest}, facts))))}}))))

def out_nap_ta(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Wait(B.fire_of(e_k(e)), p_seen(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})), p_made(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})), z_v(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), e_lag(e), s_room(z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}))):
  wait_seen(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), once_now(z_v(z), Or.tally(Con{4n, rest}, 4n), s_room(z_out(z)), A.zero_le(Or.tally(rest, 4n)), outlet_once(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))), facts_ta(e, 1n+f, z, Con{4n, rest}, facts))

def out_nap_tb(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Wait(B.fire_of(e_k(e)), p_seen(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})), p_made(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}})), z_v(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}), e_lag(e), s_room(z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}))):
  wait_seen(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), once_now(z_v(z), Or.tally(Con{4n, rest}, 4n), s_room(z_out(z)), A.zero_le(Or.tally(rest, 4n)), outlet_once(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))), facts_tb(e, 1n+f, z, Con{4n, rest}, facts))

def out_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}, M.swap(rest)):
  asleep_4(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, facts_ord(e, 1n+f, z, Con{4n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def out_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{4n, rest}, facts), (facts_b(e, 1n+f, z, Con{4n, rest}, facts), (facts_stall(e, 1n+f, z, Con{4n, rest}, facts), (facts_warm(e, 1n+f, z, Con{4n, rest}, facts), (facts_coal(e, 1n+f, z, Con{4n, rest}, facts), (facts_sand(e, 1n+f, z, Con{4n, rest}, facts), (out_nap_out(e, f, z, rest, gear, facts, no, dz, zz), (out_nap_ci(e, f, z, rest, gear, facts, no, dz, zz), (out_nap_si(e, f, z, rest, gear, facts, no, dz, zz), (facts_gc(e, 1n+f, z, Con{4n, rest}, facts), (facts_gs(e, 1n+f, z, Con{4n, rest}, facts), (out_nap_age(e, f, z, rest, gear, facts, no, dz, zz), (facts_seal(e, 1n+f, z, Con{4n, rest}, facts), (out_nap_o4(e, f, z, rest, gear, facts, no, dz, zz), (out_nap_ta(e, f, z, rest, gear, facts, no, dz, zz), (out_nap_tb(e, f, z, rest, gear, facts, no, dz, zz), (facts_kept(e, 1n+f, z, Con{4n, rest}, facts), out_nap_ord(e, f, z, rest, gear, facts, no, dz, zz))))))))))))))))))

def out_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 4n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, z_sold(z), True{}}, (rest, ({==}, (gear, out_up(e, f, z, rest, gear, facts, no, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z)), A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), z_done(z), z_sold(z), True{}}, (M.swap(rest), ({==}, (gear, out_nap(e, f, z, rest, gear, facts, no, dz, zz)))))

def n7_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), Con{7n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  awake_7(f, z, rest, dz, facts_ord(e, 1n+f, z, Con{7n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def n7_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), Con{7n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (facts_a(e, 1n+f, z, Con{7n, rest}, facts), (facts_b(e, 1n+f, z, Con{7n, rest}, facts), (facts_stall(e, 1n+f, z, Con{7n, rest}, facts), (facts_warm(e, 1n+f, z, Con{7n, rest}, facts), (facts_coal(e, 1n+f, z, Con{7n, rest}, facts), (facts_sand(e, 1n+f, z, Con{7n, rest}, facts), (facts_out(e, 1n+f, z, Con{7n, rest}, facts), (facts_ci(e, 1n+f, z, Con{7n, rest}, facts), (facts_si(e, 1n+f, z, Con{7n, rest}, facts), (facts_gc(e, 1n+f, z, Con{7n, rest}, facts), (facts_gs(e, 1n+f, z, Con{7n, rest}, facts), (facts_age(e, 1n+f, z, Con{7n, rest}, facts), (facts_seal(e, 1n+f, z, Con{7n, rest}, facts), (facts_o4(e, 1n+f, z, Con{7n, rest}, facts), (facts_ta(e, 1n+f, z, Con{7n, rest}, facts), (facts_tb(e, 1n+f, z, Con{7n, rest}, facts), (facts_kept(e, 1n+f, z, Con{7n, rest}, facts), n7_up_ord(e, f, z, rest, gear, facts, dz, zz))))))))))))))))))

def n7_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)})), 7n, z_coal(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 6n)):
  draw_on(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), 7n, z_coal(z), Or.tally(Con{7n, rest}, 6n), Or.tally(M.swap(rest), 6n), A.le_refl(Nat.add(coal_x(z), works(z))), is_same(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), facts_ci(e, 1n+f, z, Con{7n, rest}, facts))

def n7_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)})), 17n, z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 2n)):
  draw_on(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), 17n, z_sand(z), Or.tally(Con{7n, rest}, 2n), Or.tally(M.swap(rest), 2n), A.le_refl(Nat.add(sand_x(z), works(z))), is_same(Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)), facts_si(e, 1n+f, z, Con{7n, rest}, facts))

def n7_nap_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Age(e_y0(e), e_y1(e), z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 2n)):
  (%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : Age(e_y0(e), e_y1(e), z_sand(z), _)
    facts_age(e, 1n+f, z, Con{7n, rest}, facts))

def n7_nap_o4(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}), z_v(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}), Nat.add(Nat.mul(40n, p_made(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}))), Nat.mul(80n, p_made(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)})), M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)})))), Nat.mul(2n, Nat.add(p_left(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)})), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)})))))), Or.tally(M.swap(rest), 4n), Or.tally(z_done(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}), 4n)):
  (%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : Outlet(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), _, Or.tally(z_done(z), 4n))
    facts_o4(e, 1n+f, z, Con{7n, rest}, facts))

def n7_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  asleep_7(f, z, rest, dz, facts_ord(e, 1n+f, z, Con{7n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def n7_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{7n, rest}, facts), (facts_b(e, 1n+f, z, Con{7n, rest}, facts), (facts_stall(e, 1n+f, z, Con{7n, rest}, facts), (facts_warm(e, 1n+f, z, Con{7n, rest}, facts), (facts_coal(e, 1n+f, z, Con{7n, rest}, facts), (facts_sand(e, 1n+f, z, Con{7n, rest}, facts), (facts_out(e, 1n+f, z, Con{7n, rest}, facts), (n7_nap_ci(e, f, z, rest, gear, facts, dz, zz), (n7_nap_si(e, f, z, rest, gear, facts, dz, zz), (facts_gc(e, 1n+f, z, Con{7n, rest}, facts), (facts_gs(e, 1n+f, z, Con{7n, rest}, facts), (n7_nap_age(e, f, z, rest, gear, facts, dz, zz), (facts_seal(e, 1n+f, z, Con{7n, rest}, facts), (n7_nap_o4(e, f, z, rest, gear, facts, dz, zz), (facts_ta(e, 1n+f, z, Con{7n, rest}, facts), (facts_tb(e, 1n+f, z, Con{7n, rest}, facts), (facts_kept(e, 1n+f, z, Con{7n, rest}, facts), n7_nap_ord(e, f, z, rest, gear, facts, dz, zz))))))))))))))))))

def n7_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest}), +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 7n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), Con{7n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, n7_up(e, f, z, rest, gear, facts, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), dz, z_n8(z), z_done(z), z_sold(z), z_v(z)}, (M.swap(rest), ({==}, (gear, n7_nap(e, f, z, rest, gear, facts, dz, zz)))))

def n8_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, Con{8n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  awake_8(f, z, rest, dz, facts_ord(e, 1n+f, z, Con{8n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def n8_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, Con{8n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (facts_a(e, 1n+f, z, Con{8n, rest}, facts), (facts_b(e, 1n+f, z, Con{8n, rest}, facts), (facts_stall(e, 1n+f, z, Con{8n, rest}, facts), (facts_warm(e, 1n+f, z, Con{8n, rest}, facts), (facts_coal(e, 1n+f, z, Con{8n, rest}, facts), (facts_sand(e, 1n+f, z, Con{8n, rest}, facts), (facts_out(e, 1n+f, z, Con{8n, rest}, facts), (facts_ci(e, 1n+f, z, Con{8n, rest}, facts), (facts_si(e, 1n+f, z, Con{8n, rest}, facts), (facts_gc(e, 1n+f, z, Con{8n, rest}, facts), (facts_gs(e, 1n+f, z, Con{8n, rest}, facts), (facts_age(e, 1n+f, z, Con{8n, rest}, facts), (facts_seal(e, 1n+f, z, Con{8n, rest}, facts), (facts_o4(e, 1n+f, z, Con{8n, rest}, facts), (facts_ta(e, 1n+f, z, Con{8n, rest}, facts), (facts_tb(e, 1n+f, z, Con{8n, rest}, facts), (facts_kept(e, 1n+f, z, Con{8n, rest}, facts), n8_up_ord(e, f, z, rest, gear, facts, dz, zz))))))))))))))))))

def n8_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)})), 7n, z_coal(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 6n)):
  draw_on(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), 7n, z_coal(z), Or.tally(Con{8n, rest}, 6n), Or.tally(M.swap(rest), 6n), A.le_refl(Nat.add(coal_x(z), works(z))), is_same(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), facts_ci(e, 1n+f, z, Con{8n, rest}, facts))

def n8_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}), works(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)})), 17n, z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 2n)):
  draw_on(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), 17n, z_sand(z), Or.tally(Con{8n, rest}, 2n), Or.tally(M.swap(rest), 2n), A.le_refl(Nat.add(sand_x(z), works(z))), is_same(Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)), facts_si(e, 1n+f, z, Con{8n, rest}, facts))

def n8_nap_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Age(e_y0(e), e_y1(e), z_sand(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}), Or.tally(M.swap(rest), 2n)):
  (%Equal.sym(Nat, Or.tally(M.swap(rest), 2n), Or.tally(rest, 2n), Or.count_swap(rest, 2n)) : Age(e_y0(e), e_y1(e), z_sand(z), _)
    facts_age(e, 1n+f, z, Con{8n, rest}, facts))

def n8_nap_o4(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(z_out(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}), z_v(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}), Nat.add(Nat.mul(40n, p_made(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}))), Nat.mul(80n, p_made(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)})), M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)})))), Nat.mul(2n, Nat.add(p_left(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)})), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)})))))), Or.tally(M.swap(rest), 4n), Or.tally(z_done(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}), 4n)):
  (%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : Outlet(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), _, Or.tally(z_done(z), 4n))
    facts_o4(e, 1n+f, z, Con{8n, rest}, facts))

def n8_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  asleep_8(f, z, rest, dz, facts_ord(e, 1n+f, z, Con{8n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def n8_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{8n, rest}, facts), (facts_b(e, 1n+f, z, Con{8n, rest}, facts), (facts_stall(e, 1n+f, z, Con{8n, rest}, facts), (facts_warm(e, 1n+f, z, Con{8n, rest}, facts), (facts_coal(e, 1n+f, z, Con{8n, rest}, facts), (facts_sand(e, 1n+f, z, Con{8n, rest}, facts), (facts_out(e, 1n+f, z, Con{8n, rest}, facts), (n8_nap_ci(e, f, z, rest, gear, facts, dz, zz), (n8_nap_si(e, f, z, rest, gear, facts, dz, zz), (facts_gc(e, 1n+f, z, Con{8n, rest}, facts), (facts_gs(e, 1n+f, z, Con{8n, rest}, facts), (n8_nap_age(e, f, z, rest, gear, facts, dz, zz), (facts_seal(e, 1n+f, z, Con{8n, rest}, facts), (n8_nap_o4(e, f, z, rest, gear, facts, dz, zz), (facts_ta(e, 1n+f, z, Con{8n, rest}, facts), (facts_tb(e, 1n+f, z, Con{8n, rest}, facts), (facts_kept(e, 1n+f, z, Con{8n, rest}, facts), n8_nap_ord(e, f, z, rest, gear, facts, dz, zz))))))))))))))))))

def n8_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 8n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, Con{8n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, n8_up(e, f, z, rest, gear, facts, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), dz, z_done(z), z_sold(z), z_v(z)}, (M.swap(rest), ({==}, (gear, n8_nap(e, f, z, rest, gear, facts, dz, zz)))))

def coal_go_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> PotOk(e_t(e), e_pa(e), z_a(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})):
  (coalsum_a(set_out(e, z, rest), Dr.many(d), x, y, s), (potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{6n, rest}, facts)), (potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{6n, rest}, facts)), potok_shift(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{6n, rest}, facts)))))

def coal_go_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> PotOk(e_t(e), e_pb(e), z_b(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})):
  (coalsum_b(set_out(e, z, rest), Dr.many(d), x, y, s), (potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{6n, rest}, facts)), (potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{6n, rest}, facts)), potok_shift(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{6n, rest}, facts)))))

def coal_go_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Stall(seens(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})):
  stall_on(seens(z), works(z), coal_x(z), sand_x(z), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), A.add_le_add_r(Nat.mul(40n, items(x, y, Dr.many(d))), Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))), lefts(z), A.mul_le_mul_l(40n, items(x, y, Dr.many(d)), items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))), coalsum_down(set_out(e, z, rest), Dr.many(d), x, y, s))), A.le_refl(sand_x(z)), facts_stall(e, 1n+f, z, Con{6n, rest}, facts))

def coal_go_warm(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), 598n)):
  warm_on({B.warm_of(e_k(e)) == True{} : Bool}, coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(z), A.add_le_add_r(Nat.mul(40n, items(x, y, Dr.many(d))), Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))), lefts(z), A.mul_le_mul_l(40n, items(x, y, Dr.many(d)), items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))), coalsum_down(set_out(e, z, rest), Dr.many(d), x, y, s))), facts_warm(e, 1n+f, z, Con{6n, rest}, facts))

def coal_go_coal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), Inr{nz}))

def coal_go_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})), 7n, z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(rest, 6n)):
  draw_seen(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(z)), 7n, z_coal(z), Strip{load, low, nap, d, s_room(z_coal(z))}, Or.tally(Con{6n, rest}, 6n), Or.tally(rest, 6n), A.add_le_add_r(coal_x(z), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(z), A.add_le_add_r(Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))), Nat.mul(40n, items(x, y, Dr.many(d))), lefts(z), A.mul_le_mul_l(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))), items(x, y, Dr.many(d)), coalsum_up(set_out(e, z, rest), Dr.many(d), x, y, s)))), far, lw, facts_ci(e, 1n+f, z, Con{6n, rest}, facts))

def coal_go_gc(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}))):
  gp

def coal_go_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Ord(f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  awake_6(f, z, rest, Strip{load, low, nap, d, s_room(z_coal(z))}, facts_ord(e, 1n+f, z, Con{6n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def coal_go(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Facts(e, f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (coal_go_a(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, far), (coal_go_b(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, far), (coal_go_stall(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, far), (coal_go_warm(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, far), (coal_go_coal(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, far), (facts_sand(e, 1n+f, z, Con{6n, rest}, facts), (facts_out(e, 1n+f, z, Con{6n, rest}, facts), (coal_go_ci(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, far), (facts_si(e, 1n+f, z, Con{6n, rest}, facts), (coal_go_gc(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, far), (facts_gs(e, 1n+f, z, Con{6n, rest}, facts), (facts_age(e, 1n+f, z, Con{6n, rest}, facts), (facts_seal(e, 1n+f, z, Con{6n, rest}, facts), (facts_o4(e, 1n+f, z, Con{6n, rest}, facts), (facts_ta(e, 1n+f, z, Con{6n, rest}, facts), (facts_tb(e, 1n+f, z, Con{6n, rest}, facts), (facts_kept(e, 1n+f, z, Con{6n, rest}, facts), coal_go_ord(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, far))))))))))))))))))

def coal_jam_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> PotOk(e_t(e), e_pa(e), z_a(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})):
  (coalsum_a(set_out(e, z, rest), Dr.many(d), x, y, s), (potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{6n, rest}, facts)), (potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{6n, rest}, facts)), potok_shift(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{6n, rest}, facts)))))

def coal_jam_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> PotOk(e_t(e), e_pb(e), z_b(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})):
  (coalsum_b(set_out(e, z, rest), Dr.many(d), x, y, s), (potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{6n, rest}, facts)), (potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{6n, rest}, facts)), potok_shift(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{6n, rest}, facts)))))

def coal_jam_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Stall(seens(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})):
  stall_on(seens(z), works(z), coal_x(z), sand_x(z), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), A.add_le_add_r(Nat.mul(40n, items(x, y, Dr.many(d))), Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))), lefts(z), A.mul_le_mul_l(40n, items(x, y, Dr.many(d)), items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))), coalsum_down(set_out(e, z, rest), Dr.many(d), x, y, s))), A.le_refl(sand_x(z)), facts_stall(e, 1n+f, z, Con{6n, rest}, facts))

def coal_jam_warm(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), 598n)):
  warm_on({B.warm_of(e_k(e)) == True{} : Bool}, coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(z), A.add_le_add_r(Nat.mul(40n, items(x, y, Dr.many(d))), Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))), lefts(z), A.mul_le_mul_l(40n, items(x, y, Dr.many(d)), items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))), coalsum_down(set_out(e, z, rest), Dr.many(d), x, y, s))), facts_warm(e, 1n+f, z, Con{6n, rest}, facts))

def coal_jam_coal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), Inr{nz}))

def coal_jam_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)})), 7n, z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(rest, 6n)):
  draw_jams(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(z)), 7n, z_coal(z), Strip{load, low, nap, d, s_room(z_coal(z))}, Or.tally(Con{6n, rest}, 6n), Or.tally(rest, 6n), A.add_le_add_r(coal_x(z), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(z), A.add_le_add_r(Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))), Nat.mul(40n, items(x, y, Dr.many(d))), lefts(z), A.mul_le_mul_l(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z)))), items(x, y, Dr.many(d)), coalsum_up(set_out(e, z, rest), Dr.many(d), x, y, s)))), Nat.add(5n, Nat.mul(5n, n)), roof_five(n, Dr.rear(d), (%mn : T.Le(Dr.rear(d), Dr.roof(_, 12n, 5n))
    top)), jam_coal(n, Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(z)), A.le_trans(Nat.mul(40n, Nat.add(21n, n)), Nat.mul(40n, items(x, y, Dr.many(d))), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}), works(z)), A.mul_le_mul_l(40n, Nat.add(21n, n), items(x, y, Dr.many(d)), T.lin(T.Claim{T.Plus{T.K{21n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{2n}}], [n, x, y, Dr.many(d)], (is_same(Dr.many(d), 1n+n, mn), (ax, (ay, Unit{}))), {==})), more_yet(Nat.mul(40n, items(x, y, Dr.many(d))), lefts(z), works(z)))), lw, facts_ci(e, 1n+f, z, Con{6n, rest}, facts))

def coal_jam_gc(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}))):
  gp

def coal_jam_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Ord(f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  awake_6(f, z, rest, Strip{load, low, nap, d, s_room(z_coal(z))}, facts_ord(e, 1n+f, z, Con{6n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def coal_jam(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Facts(e, f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (coal_jam_a(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, n, mn, ax, ay), (coal_jam_b(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, n, mn, ax, ay), (coal_jam_stall(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, n, mn, ax, ay), (coal_jam_warm(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, n, mn, ax, ay), (coal_jam_coal(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, n, mn, ax, ay), (facts_sand(e, 1n+f, z, Con{6n, rest}, facts), (facts_out(e, 1n+f, z, Con{6n, rest}, facts), (coal_jam_ci(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, n, mn, ax, ay), (facts_si(e, 1n+f, z, Con{6n, rest}, facts), (coal_jam_gc(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, n, mn, ax, ay), (facts_gs(e, 1n+f, z, Con{6n, rest}, facts), (facts_age(e, 1n+f, z, Con{6n, rest}, facts), (facts_seal(e, 1n+f, z, Con{6n, rest}, facts), (facts_o4(e, 1n+f, z, Con{6n, rest}, facts), (facts_ta(e, 1n+f, z, Con{6n, rest}, facts), (facts_tb(e, 1n+f, z, Con{6n, rest}, facts), (facts_kept(e, 1n+f, z, Con{6n, rest}, facts), coal_jam_ord(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, n, mn, ax, ay))))))))))))))))))

def sand_go_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> PotOk(e_t(e), e_pa(e), z_a(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  (potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{2n, rest}, facts)), (sandsum_a(set_out(e, z, rest), Dr.many(d), x, y, s), (potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{2n, rest}, facts)), potok_shift(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{2n, rest}, facts)))))

def sand_go_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> PotOk(e_t(e), e_pb(e), z_b(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  (potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{2n, rest}, facts)), (sandsum_b(set_out(e, z, rest), Dr.many(d), x, y, s), (potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{2n, rest}, facts)), potok_shift(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{2n, rest}, facts)))))

def sand_go_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Stall(seens(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  stall_on(seens(z), works(z), coal_x(z), sand_x(z), coal_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), A.le_refl(coal_x(z)), A.add_le_add_r(Nat.mul(20n, items(x, y, Dr.many(d))), Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))))), lefts(z), A.mul_le_mul_l(20n, items(x, y, Dr.many(d)), items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z)))), sandsum_down(set_out(e, z, rest), Dr.many(d), x, y, s))), facts_stall(e, 1n+f, z, Con{2n, rest}, facts))

def sand_go_sand(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n), top), Inr{nz}))

def sand_go_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})), 17n, z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(rest, 2n)):
  draw_seen(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(z)), 17n, z_sand(z), Strip{load, low, nap, d, s_room(z_sand(z))}, Or.tally(Con{2n, rest}, 2n), Or.tally(rest, 2n), A.add_le_add_r(sand_x(z), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(z), A.add_le_add_r(Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))))), Nat.mul(20n, items(x, y, Dr.many(d))), lefts(z), A.mul_le_mul_l(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z)))), items(x, y, Dr.many(d)), sandsum_up(set_out(e, z, rest), Dr.many(d), x, y, s)))), far, lw, facts_si(e, 1n+f, z, Con{2n, rest}, facts))

def sand_go_gs(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}))):
  gp

def sand_go_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Age(e_y0(e), e_y1(e), z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(rest, 2n)):
  Inr{Inl{(yg, top_none(Or.tally(rest, 2n), Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z)))), ord_up_sand(1n+f, z, Con{2n, rest}, facts_ord(e, 1n+f, z, Con{2n, rest}, facts))))}}

def sand_go_seal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Seal(z_a(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  seal_on(sand_to(z_a(z), x), Strip{load, low, nap, d, s_room(z_sand(z))}, e_y1(e), young_many(e_o(e), e_u(e), 12n, M.Sand{}, d, load, e_y1(e), row, yg), lw, yg, gear_shy(e, gear))

def sand_go_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Ord(f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  awake_2(f, z, rest, Strip{load, low, nap, d, s_room(z_sand(z))}, facts_ord(e, 1n+f, z, Con{2n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def sand_go(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Facts(e, f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (sand_go_a(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far), (sand_go_b(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far), (sand_go_stall(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far), (facts_warm(e, 1n+f, z, Con{2n, rest}, facts), (facts_coal(e, 1n+f, z, Con{2n, rest}, facts), (sand_go_sand(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far), (facts_out(e, 1n+f, z, Con{2n, rest}, facts), (facts_ci(e, 1n+f, z, Con{2n, rest}, facts), (sand_go_si(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far), (facts_gc(e, 1n+f, z, Con{2n, rest}, facts), (sand_go_gs(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far), (sand_go_age(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far), (sand_go_seal(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far), (facts_o4(e, 1n+f, z, Con{2n, rest}, facts), (facts_ta(e, 1n+f, z, Con{2n, rest}, facts), (facts_tb(e, 1n+f, z, Con{2n, rest}, facts), (facts_kept(e, 1n+f, z, Con{2n, rest}, facts), sand_go_ord(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far))))))))))))))))))

def sand_jam_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> PotOk(e_t(e), e_pa(e), z_a(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  (potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{2n, rest}, facts)), (sandsum_a(set_out(e, z, rest), Dr.many(d), x, y, s), (potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{2n, rest}, facts)), potok_shift(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{2n, rest}, facts)))))

def sand_jam_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> PotOk(e_t(e), e_pb(e), z_b(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  (potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{2n, rest}, facts)), (sandsum_b(set_out(e, z, rest), Dr.many(d), x, y, s), (potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{2n, rest}, facts)), potok_shift(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{2n, rest}, facts)))))

def sand_jam_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Stall(seens(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), coal_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  stall_on(seens(z), works(z), coal_x(z), sand_x(z), coal_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), A.le_refl(coal_x(z)), A.add_le_add_r(Nat.mul(20n, items(x, y, Dr.many(d))), Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))))), lefts(z), A.mul_le_mul_l(20n, items(x, y, Dr.many(d)), items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z)))), sandsum_down(set_out(e, z, rest), Dr.many(d), x, y, s))), facts_stall(e, 1n+f, z, Con{2n, rest}, facts))

def sand_jam_sand(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n), top), Inr{nz}))

def sand_jam_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})), 17n, z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(rest, 2n)):
  draw_jams(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(z)), 17n, z_sand(z), Strip{load, low, nap, d, s_room(z_sand(z))}, Or.tally(Con{2n, rest}, 2n), Or.tally(rest, 2n), A.add_le_add_r(sand_x(z), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(z), A.add_le_add_r(Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))))), Nat.mul(20n, items(x, y, Dr.many(d))), lefts(z), A.mul_le_mul_l(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z)))), items(x, y, Dr.many(d)), sandsum_up(set_out(e, z, rest), Dr.many(d), x, y, s)))), Nat.add(11n, Nat.mul(12n, n)), roof_twelve(n, Dr.rear(d), (%mn : T.Le(Dr.rear(d), Dr.roof(_, 28n, 12n))
    top)), jam_sand(n, Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(z)), A.le_trans(Nat.mul(20n, Nat.add(21n, n)), Nat.mul(20n, items(x, y, Dr.many(d))), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), works(z)), A.mul_le_mul_l(20n, Nat.add(21n, n), items(x, y, Dr.many(d)), T.lin(T.Claim{T.Plus{T.K{21n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{2n}}], [n, x, y, Dr.many(d)], (is_same(Dr.many(d), 1n+n, mn), (ax, (ay, Unit{}))), {==})), more_yet(Nat.mul(20n, items(x, y, Dr.many(d))), lefts(z), works(z))), T.lin(T.Claim{T.V{0n}, T.K{2n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.K{3n}}], [n, Dr.many(d)], (is_same(Dr.many(d), 1n+n, mn), (three_most(e_o(e), e_u(e), 12n, M.Sand{}, d, load, row), Unit{})), {==})), lw, facts_si(e, 1n+f, z, Con{2n, rest}, facts))

def sand_jam_gs(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}))):
  gp

def sand_jam_age(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Age(e_y0(e), e_y1(e), z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), Or.tally(rest, 2n)):
  Inr{Inl{(yg, top_none(Or.tally(rest, 2n), Nat.add(Or.tally(z_done(z), 2n), nods(s_nap(z_sand(z)))), ord_up_sand(1n+f, z, Con{2n, rest}, facts_ord(e, 1n+f, z, Con{2n, rest}, facts))))}}

def sand_jam_seal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Seal(z_a(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}), z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)})):
  seal_on(sand_to(z_a(z), x), Strip{load, low, nap, d, s_room(z_sand(z))}, e_y1(e), young_many(e_o(e), e_u(e), 12n, M.Sand{}, d, load, e_y1(e), row, yg), lw, yg, gear_shy(e, gear))

def sand_jam_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Ord(f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  awake_2(f, z, rest, Strip{load, low, nap, d, s_room(z_sand(z))}, facts_ord(e, 1n+f, z, Con{2n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def sand_jam(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y)) -> Facts(e, f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (sand_jam_a(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay), (sand_jam_b(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay), (sand_jam_stall(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay), (facts_warm(e, 1n+f, z, Con{2n, rest}, facts), (facts_coal(e, 1n+f, z, Con{2n, rest}, facts), (sand_jam_sand(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay), (facts_out(e, 1n+f, z, Con{2n, rest}, facts), (facts_ci(e, 1n+f, z, Con{2n, rest}, facts), (sand_jam_si(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay), (facts_gc(e, 1n+f, z, Con{2n, rest}, facts), (sand_jam_gs(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay), (sand_jam_age(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay), (sand_jam_seal(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay), (facts_o4(e, 1n+f, z, Con{2n, rest}, facts), (facts_ta(e, 1n+f, z, Con{2n, rest}, facts), (facts_tb(e, 1n+f, z, Con{2n, rest}, facts), (facts_kept(e, 1n+f, z, Con{2n, rest}, facts), sand_jam_ord(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay))))))))))))))))))

def out_sale(+h: Here, +sd: Nat, +g: B.Sides) -> B.Work:
  B.Work{board(z_a(h_z(h)), z_b(h_z(h)), g, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h))), z_done(h_z(h)), h_rest(h), sd, False{}, False{}}

def out_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{plan(h_e(y)), e_k(h_e(y)), 4n, Some{9n}, Game.West{}, M.Silicon{}}

# What the outlet's belt handed to the outside is sold.
def OutSold(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +sd => Sigma<&2, &2, B.Sides, +g => M.Both({w == out_sale(h, sd, g) : B.Work}, {Nat.add(sd, n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat})>>

def out_gone(+h: Here, +n: Nat, +sd: Nat, +g: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat}, +d: Mo.Door, i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{9n}, B.part_at(plan(h_e(h)), Some{9n}), Game.West{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{}))) -> OutSold(h, n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_sale(h, sd, g))):
  match i:
    case Inl{e}:
      %e : OutSold(h, n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_sale(h, sd, g)))
      (1n+sd, (g, ({==}, (%A.add_succ(sd, n) : {_ == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat}
        q))))
    case Inr{e}:
      Empty.absurd(OutSold(h, n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_sale(h, sd, g))), e)

def out_flip(+h: Here, +n: Nat, +sd: Nat, +g: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat}, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, f: Turned(z_a(h_z(h)), z_b(h_z(h)), g, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h)), ds), i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{9n}, B.part_at(plan(h_e(h)), Some{9n}), Game.West{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{})), end: {v == Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_sale(h, sd, g), ds)) : B.Work}) -> OutSold(h, n, v):
  (+j1, eq) = f
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_sale(h, sd, g), ds)), end) : OutSold(h, n, _)
  %Equal.sym(+List<B.Cell>, ds, board(z_a(h_z(h)), z_b(h_z(h)), j1, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h))), eq) : OutSold(h, n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_sale(h, sd, g), _)))
  out_gone(h, n, sd, j1, q, d, i)

def out_landed(+h: Here, +n: Nat, +sd: Nat, +g: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat}, +v: B.Work, l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.outs(3n, plan(h_e(h)), Some{9n}, B.part_at(plan(h_e(h)), Some{9n}), Game.West{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{}), out_sale(h, sd, g), v)) -> OutSold(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  out_flip(h, n, sd, g, q, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), z_a(h_z(h)), z_b(h_z(h)), g, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_n7(h_z(h)), z_n8(h_z(h)), ds, fl), i, end)

def out_doors(+h: Here, +n: Nat, +w: B.Work, i: OutSold(h, n, w)) -> Mo.Valves(Dr.parts_of(out_site(h)), B.cells_of(w)):
  (+sd, i1) = i
  (+g, i2) = i1
  (eq, u) = i2
  %Equal.sym(B.Work, w, out_sale(h, sd, g), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))

def out_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: OutSold(h, 1n+n, w), l: Dr.Passes(out_site(h), w, v)) -> OutSold(h, n, v):
  (+sd, i1) = i
  (+g, i2) = i1
  (eq, q) = i2
  out_landed(h, n, sd, g, q, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.outs(3n, plan(h_e(h)), Some{9n}, B.part_at(plan(h_e(h)), Some{9n}), Game.West{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{}), _, v)
      l))

def out_go_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +sd: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +fit2: T.Le(Dr.rear(d), A.pred(s_room(z_out(z))))) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n), top), Inr{nz}))

def out_go_o4(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +sd: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +fit2: T.Le(Dr.rear(d), A.pred(s_room(z_out(z))))) -> Outlet(z_out(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}), z_v(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}), Nat.add(Nat.mul(40n, p_made(z_a(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}))), Nat.mul(80n, p_made(z_b(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})), M.ones(p_seen(z_a(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})))), Nat.mul(2n, Nat.add(p_left(z_b(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})))))), Or.tally(rest, 4n), Or.tally(z_done(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}), 4n)):
  (fit2, (side_low(Nat.is_lt(Dr.rear(d), 9n), e_o(e), e_u(e), e_sg(e), gear_side(e, gear), gear_far(e, gear), load, low, d, A.pred(s_room(z_out(z))), row, lw, fit2, {==}), (pot_seen(s_room(z_out(z)), p_made(z_a(z)), p_made(z_b(z)), M.ones(z_v(z)), e_lag(e), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), T.bit_le(z_v(z)), gear_lag(e, gear), soft(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_ta(e, 1n+f, z, Con{4n, rest}, facts)), soft(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), facts_tb(e, 1n+f, z, Con{4n, rest}, facts)), outlet_pot(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))), (top_last(Or.tally(rest, 4n), Or.tally(z_done(z), 4n), nods(s_nap(z_out(z))), ord_up_out(1n+f, z, Con{4n, rest}, facts_ord(e, 1n+f, z, Con{4n, rest}, facts))), Inr{Inl{top_none(Or.tally(rest, 4n), Nat.add(Or.tally(z_done(z), 4n), nods(s_nap(z_out(z)))), ord_up_out(1n+f, z, Con{4n, rest}, facts_ord(e, 1n+f, z, Con{4n, rest}, facts)))}}))))

def out_go_ta(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +sd: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +fit2: T.Le(Dr.rear(d), A.pred(s_room(z_out(z))))) -> Wait(B.fire_of(e_k(e)), p_seen(z_a(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})), p_made(z_a(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})), z_v(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}), e_lag(e), s_room(z_out(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}))):
  wait_seen(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v(z), e_lag(e), s_room(z_out(z)), once_now(z_v(z), Or.tally(Con{4n, rest}, 4n), s_room(z_out(z)), A.zero_le(Or.tally(rest, 4n)), outlet_once(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))), facts_ta(e, 1n+f, z, Con{4n, rest}, facts))

def out_go_tb(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +sd: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +fit2: T.Le(Dr.rear(d), A.pred(s_room(z_out(z))))) -> Wait(B.fire_of(e_k(e)), p_seen(z_b(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})), p_made(z_b(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})), z_v(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}), e_lag(e), s_room(z_out(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}))):
  wait_seen(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v(z), e_lag(e), s_room(z_out(z)), once_now(z_v(z), Or.tally(Con{4n, rest}, 4n), s_room(z_out(z)), A.zero_le(Or.tally(rest, 4n)), outlet_once(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))), facts_tb(e, 1n+f, z, Con{4n, rest}, facts))

def out_go_kept(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +sd: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +fit2: T.Le(Dr.rear(d), A.pred(s_room(z_out(z))))) -> Kept(e_t(e), e_h0(e), works(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}), lefts(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}), silicon(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}})):
  kept_same(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), silicon(Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{3n}}}], [Nat.add(p_made(z_a(z)), p_made(z_b(z))), Dr.many(s_due(z_out(z))), z_sold(z), Dr.many(d), sd], (is_same(Nat.add(sd, Dr.many(d)), Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))), q), Unit{}), {==}), facts_kept(e, 1n+f, z, Con{4n, rest}, facts))

def out_go_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +sd: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +fit2: T.Le(Dr.rear(d), A.pred(s_room(z_out(z))))) -> Ord(f, Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}, rest):
  awake_4(f, z, rest, Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, facts_ord(e, 1n+f, z, Con{4n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def out_go(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +sd: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +fit2: T.Le(Dr.rear(d), A.pred(s_room(z_out(z))))) -> Facts(e, f, Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}, rest):
  (facts_a(e, 1n+f, z, Con{4n, rest}, facts), (facts_b(e, 1n+f, z, Con{4n, rest}, facts), (facts_stall(e, 1n+f, z, Con{4n, rest}, facts), (facts_warm(e, 1n+f, z, Con{4n, rest}, facts), (facts_coal(e, 1n+f, z, Con{4n, rest}, facts), (facts_sand(e, 1n+f, z, Con{4n, rest}, facts), (out_go_out(e, f, z, rest, gear, facts, sd, g, load, low, nap, d, q, row, lw, nz, top, fit2), (facts_ci(e, 1n+f, z, Con{4n, rest}, facts), (facts_si(e, 1n+f, z, Con{4n, rest}, facts), (facts_gc(e, 1n+f, z, Con{4n, rest}, facts), (facts_gs(e, 1n+f, z, Con{4n, rest}, facts), (facts_age(e, 1n+f, z, Con{4n, rest}, facts), (facts_seal(e, 1n+f, z, Con{4n, rest}, facts), (out_go_o4(e, f, z, rest, gear, facts, sd, g, load, low, nap, d, q, row, lw, nz, top, fit2), (out_go_ta(e, f, z, rest, gear, facts, sd, g, load, low, nap, d, q, row, lw, nz, top, fit2), (out_go_tb(e, f, z, rest, gear, facts, sd, g, load, low, nap, d, q, row, lw, nz, top, fit2), (out_go_kept(e, f, z, rest, gear, facts, sd, g, load, low, nap, d, q, row, lw, nz, top, fit2), out_go_ord(e, f, z, rest, gear, facts, sd, g, load, low, nap, d, q, row, lw, nz, top, fit2))))))))))))))))))


# ---- Visits to the smelters ----

def going_no(b: Bool, +h: {B.going(B.or_front(B.Stay{}, b, Game.North{})) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      h

# Nothing goes on where nothing waits.
def dry_is(fire: Bool, ready: Bool, x: Nat, +g: U32, +u: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {B.dump(fire, parts, t, me, near, B.cook(ready, x, 0n, 0n, g, u, gain, full, parts, t, me, near, w)) == B.Moved{B.Smelt{x, 0n, 0n, g, u}, w} : B.Moved}:
  match fire ready x:
    case True{} True{} 0n:
      {==}
    case True{} True{} 1n+k:
      {==}
    case True{} False{} k:
      {==}
    case False{} True{} 0n:
      {==}
    case False{} True{} 1n+k:
      {==}
    case False{} False{} k:
      {==}

def none_left(x: Nat, y: Nat, +h: T.Le(Nat.add(x, y), 0n)) -> {x == 0n : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+k:
      Empty.absurd({1n+k == 0n : Nat}, A.false_true(h))

def none_right(+x: Nat, +y: Nat, +h: T.Le(Nat.add(x, y), 0n)) -> {y == 0n : Nat}:
  none_left(y, x, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{0n}}], [y, x], (h, Unit{}), {==}))

def books_dry(+t: M.Timing, p: Pot, +ready: Bool, +c: Cr.Craft(t, p_left(p), p_prog(p)), +ys: {p_sand(p) == 0n : Nat}, +ks: {p_made(p) == 0n : Nat}) -> Books(t, p, ready, 0n, p_left(p), 0n, 0n, p_coal(p), 0n, 0n, p_prog(p)):
  match p:
    case Pot{+x, +y, +k, +g, +u, +l, +sn, +dd}:
      %ys : Books(t, Pot{x, y, k, g, u, l, sn, dd}, ready, 0n, l, 0n, 0n, x, _, 0n, g)
      %ks : Books(t, Pot{x, y, k, g, u, l, sn, dd}, ready, 0n, l, 0n, 0n, x, y, _, g)
      books_lack(x, y, k, g, u, l, sn, dd, t, ready, c, Inr{Inr{A.le_trans(y, 0n, 1n, A.le_of_eq(y, 0n, ys), {==})}})

# A belt that lets nothing in is full, or was not open.
def a_refused(+h: Here, +s: Strip, +woke: Bool, +g: B.Sides, +same: {s == z_out(h_z(h)) : Strip}, +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +dry: Ov.Stuck(a_oven(h), a_work(h, s, woke, g)), low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(9n, s_room(z_out(h_z(h))))), {M.open(s_low(z_out(h_z(h))), True{}) == True{} : Bool})) -> T.Le(9n, s_room(z_out(h_z(h)))):
  match low:
    case Inl{x}:
      M.snd(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(9n, s_room(z_out(h_z(h)))), x)
    case Inr{+x}:
      +no = {Lu.not_one(B.Way{4n, Game.North{}}, near(e_l(h_e(h)), 0n, base_a()), plan(h_e(h)), B.cells_of(a_work(h, s, woke, g)), B.plain(0n), M.Silicon{},
        Lu.in_order(B.Way{4n, Game.North{}}, B.row_at(B.orders_of(e_l(h_e(h))), 0n), base_a(), Inr{Inr{Inr{Inl{{==}}}}}), dry) : {B.taken(B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s))) == False{} : Bool}}
      +no1 = {(%same : {B.taken(B.belt_in(Bool.and(M.open(s_low(_), True{}), True{}), s_load(_), M.Silicon{}, M.entry(True{}), s_low(_))) == False{} : Bool}
        no) : {B.taken(B.belt_in(Bool.and(M.open(s_low(z_out(h_z(h))), True{}), True{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(True{}), s_low(z_out(h_z(h))))) == False{} : Bool}}
      A.le_trans(9n, 24n, s_room(z_out(h_z(h))), {==}, A.le_trans(24n, Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h))),
        Gd.full_far(s_load(z_out(h_z(h))), s_due(z_out(h_z(h))), e_o(h_e(h)), e_u(h_e(h)), 12n, M.Silicon{}, M.entry(True{}), s_low(z_out(h_z(h))), lane_row(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h)), la),
          Gd.refused_low(M.open(s_low(z_out(h_z(h))), True{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(True{}), s_low(z_out(h_z(h))), x, no1)), fit))

def a_held(+h: Here, n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(9n, s_room(z_out(h_z(h))))), {M.open(s_low(z_out(h_z(h))), True{}) == True{} : Bool}), dry: St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(h), a_work(h, s, woke, g)))) -> T.Le(9n, s_room(s)):
  match n dry:
    case 0n Inl{x}:
      Empty.absurd(T.Le(9n, s_room(s)), A.false_true(x))
    case 0n Inr{+x}:
      +es = {M.fst({s == z_out(h_z(h)) : Strip}, {woke == False{} : Bool}, gr) : {s == z_out(h_z(h)) : Strip}}
      A.le_trans(9n, s_room(z_out(h_z(h))), s_room(s), a_refused(h, s, woke, g, es, la, fit, x, low), a_more(e_o(h_e(h)), e_u(h_e(h)), 0n, z_out(h_z(h)), s, woke, gr))
    case 1n++m x:
      a_gives(e_o(h_e(h)), e_u(h_e(h)), 1n+m, z_out(h_z(h)), s, woke, gr, A.zero_le(m))

def a_wait(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +gr: AGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(9n, s_room(z_out(h_z(h))))), {M.open(s_low(z_out(h_z(h))), True{}) == True{} : Bool}), +fire: Bool, +made: Nat, +m: Nat,
  x: St.OneOf(M.Both({fire == False{} : Bool}, T.Le(m, made)), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(h), a_work(h, s, woke, g)))))) -> Why(fire, made, m, s_room(s)):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{y}}
    case Inr{Inr{y}}:
      Inr{Inr{a_held(h, n, s, woke, g, gr, la, fit, low, y)}}

def a_closes(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +shut: M.Both(T.Le(1n, Dr.many(s_due(z_sand(z)))), {M.open(s_low(z_sand(z)), True{}) == False{} : Bool}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, a, s, m, q), i: AWent(set_out(e, z, rest), n, w), +wait: St.OneOf(M.Both({B.fire_of(e_k(e)) == False{} : Bool}, T.Le(m, p_made(z_a(z)))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(set_out(e, z, rest)), w))))) -> Holds(e, f, B.settle(0n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+st, i1) = i
  (+woke, i2) = i1
  (+g, x0) = i2
  +x = x0
  +ew = {aat_is(set_out(e, z, rest), n, w, st, woke, g, x) : {w == a_work(set_out(e, z, rest), st, woke, g) : B.Work}}
  +gr = {aat_grew(set_out(e, z, rest), n, w, st, woke, g, x) : AGrew(e_o(e), e_u(e), n, z_out(z), st, woke)}
  +wait1 = {(%ew : St.OneOf(M.Both({B.fire_of(e_k(e)) == False{} : Bool}, T.Le(m, p_made(z_a(z)))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(set_out(e, z, rest)), _))))
    wait) : St.OneOf(M.Both({B.fire_of(e_k(e)) == False{} : Bool}, T.Le(m, p_made(z_a(z)))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(set_out(e, z, rest)), a_work(set_out(e, z, rest), st, woke, g)))))}
  %Equal.sym(B.Work, w, a_work(set_out(e, z, rest), st, woke, g), ew) : Holds(e, f, B.settle(0n, B.Moved{B.Smelt{a, s, m, q, turn}, _}))
  (Z{Pot{a, s, m, q, turn, lf, True{}, did}, z_b(z), g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}, (M.wake(woke, 4n, rest), ({==}, (gear, a_facts(e, f, z, rest, n, lf, did, fin, a, s, m, q, turn, st, woke, g, gear, facts, b, gr,
    a_wait(set_out(e, z, rest), n, st, woke, g, gr, facts_out(e, 1n+f, z, Con{0n, rest}, facts), outlet_fit(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{0n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{0n, rest}, facts)), outlet_low(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{0n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{0n, rest}, facts)), B.fire_of(e_k(e)), p_made(z_a(z)), m, wait1), Inr{shut})))))

def a_opens(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +shut: M.Both(T.Le(1n, Dr.many(s_due(z_sand(z)))), {M.open(s_low(z_sand(z)), True{}) == False{} : Bool}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x: ADone(set_out(e, z, rest), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), B.fire_of(e_k(e)), B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> Holds(e, f, B.settle(0n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, wait) = x5
  a_closes(e, f, z, rest, gear, facts, shut, a, s, m, q, turn, w, n, lf, did, fin, b, i, wait)

def a_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +shut: M.Both(T.Le(1n, Dr.many(s_due(z_sand(z)))), {M.open(s_low(z_sand(z)), True{}) == False{} : Bool}), r: B.Moved, x: ADone(set_out(e, z, rest), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), B.fire_of(e_k(e)), r)) -> Holds(e, f, B.settle(0n, r)):
  match r x:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} y:
      a_opens(e, f, z, rest, gear, facts, shut, a, s, m, q, turn, w, y)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Belt{q0, q1, q2}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Still{}, w})), y)

def a_fires(+h: Here, +ready: Bool, +fire: Bool, p: Pot, +c: Cr.Craft(e_t(h_e(h)), p_left(p), p_prog(p)), +w: B.Work, +i: AWent(h, 0n, w)) ->
    ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.cook(ready, p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p), Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), w))):
  match p:
    case Pot{+x, +y, +k, +g, +u, +l, +sn, +dd}:
      a_burns(h, ready, fire, x, y, k, g, u, l, sn, dd, c, w, i)

def a_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(0n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), p_coal(z_a(z)), p_sand(z_a(z)), p_made(z_a(z)), p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))) == B.visit(List.get(&2, B.Cell, cells(z), 0n), List.get(&2, B.Part, plan(e), 0n), plan(e), e_k(e), 0n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def a_works_on(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +shut: M.Both(T.Le(1n, Dr.many(s_due(z_sand(z)))), {M.open(s_low(z_sand(z)), True{}) == False{} : Bool})) -> Holds(e, f, B.settle(0n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), p_coal(z_a(z)), p_sand(z_a(z)), p_made(z_a(z)), p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))):
  a_ends(e, f, z, rest, gear, facts, shut, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), p_coal(z_a(z)), p_sand(z_a(z)), p_made(z_a(z)), p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})),
    a_fires(set_out(e, z, rest), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), B.fire_of(e_k(e)), z_a(z), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}},
      (z_out(z), (False{}, (z_f(z), ({==}, (M.snd({M.entry(True{}) == e_md(e) : U32}, Dr.Near(e_o(e), e_md(e), Nat.mul(16n, e_u(e))), gear_mid(e, gear)), (facts_out(e, 1n+f, z, Con{0n, rest}, facts), (outlet_fit(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{0n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{0n, rest}, facts)), (M.snd(T.Le(1n, Dr.many(s_due(z_sand(z)))), {M.open(s_low(z_sand(z)), True{}) == False{} : Bool}, shut), (M.fst({M.entry(True{}) == e_md(e) : U32}, Dr.Near(e_o(e), e_md(e), Nat.mul(16n, e_u(e))), gear_mid(e, gear)), ({==}, {==}))))))))))))

# With no sand and no silicon the smelter does nothing.
def a_rests(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +dry: T.Le(Nat.add(p_sand(z_a(z)), p_made(z_a(z))), 0n)) -> Holds(e, f, B.settle(0n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), p_coal(z_a(z)), p_sand(z_a(z)), p_made(z_a(z)), p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))):
  +ys = {none_left(p_sand(z_a(z)), p_made(z_a(z)), dry) : {p_sand(z_a(z)) == 0n : Nat}}
  +ks = {none_right(p_sand(z_a(z)), p_made(z_a(z)), dry) : {p_made(z_a(z)) == 0n : Nat}}
  %Equal.sym(Nat, p_sand(z_a(z)), 0n, ys) : Holds(e, f, B.settle(0n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), p_coal(z_a(z)), _, p_made(z_a(z)), p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))))
  %Equal.sym(Nat, p_made(z_a(z)), 0n, ks) : Holds(e, f, B.settle(0n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(_, 10n)), p_coal(z_a(z)), 0n, _, p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))))
  %Equal.sym(B.Moved, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(0n, 10n)), p_coal(z_a(z)), 0n, 0n, p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})), B.Moved{B.Smelt{p_coal(z_a(z)), 0n, 0n, p_prog(z_a(z)), p_turn(z_a(z))}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}},
    dry_is(B.fire_of(e_k(e)), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(0n, 10n)), p_coal(z_a(z)), p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) : Holds(e, f, B.settle(0n, _))
  (Z{Pot{p_coal(z_a(z)), 0n, 0n, p_prog(z_a(z)), p_turn(z_a(z)), p_left(z_a(z)), True{}, 0n}, z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{0n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, a_facts(e, f, z, rest, 0n, p_left(z_a(z)), 0n, 0n, p_coal(z_a(z)), 0n, 0n, p_prog(z_a(z)), p_turn(z_a(z)), z_out(z), False{}, z_f(z), gear, facts,
    books_dry(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts)), ys, ks), ({==}, {==}), Inr{Inl{{==}}}, Inl{{==}})))))

def a_either(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), x: Seal(z_a(z), z_sand(z))) -> Holds(e, f, B.settle(0n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), p_coal(z_a(z)), p_sand(z_a(z)), p_made(z_a(z)), p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))):
  match x:
    case Inl{+y}:
      a_rests(e, f, z, rest, gear, facts, y)
    case Inr{+y}:
      a_works_on(e, f, z, rest, gear, facts, y)

def a_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 0n), List.get(&2, B.Part, plan(e), 0n), plan(e), e_k(e), 0n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %a_seen(e, f, z, rest) : Holds(e, f, _)
  a_either(e, f, z, rest, gear, facts, facts_seal(e, 1n+f, z, Con{0n, rest}, facts))

# A belt that lets nothing in is full, or was not open.
def b_refused(+h: Here, +s: Strip, +woke: Bool, +g: B.Sides, +same: {s == z_out(h_z(h)) : Strip}, +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +dry: Ov.Stuck(b_oven(h), b_work(h, s, woke, g)), low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(9n, s_room(z_out(h_z(h))))), {M.open(s_low(z_out(h_z(h))), True{}) == True{} : Bool})) -> T.Le(9n, s_room(z_out(h_z(h)))):
  match low:
    case Inl{x}:
      M.snd(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(9n, s_room(z_out(h_z(h)))), x)
    case Inr{+x}:
      +no = {Lu.not_one(B.Way{4n, Game.West{}}, near(e_l(h_e(h)), 1n, base_b()), plan(h_e(h)), B.cells_of(b_work(h, s, woke, g)), B.plain(1n), M.Silicon{},
        Lu.in_order(B.Way{4n, Game.West{}}, B.row_at(B.orders_of(e_l(h_e(h))), 1n), base_b(), Inr{Inr{Inl{{==}}}}), dry) : {B.taken(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))) == False{} : Bool}}
      +no1 = {(%same : {B.taken(B.belt_in(Bool.and(M.open(s_low(_), False{}), True{}), s_load(_), M.Silicon{}, M.entry(False{}), s_low(_))) == False{} : Bool}
        no) : {B.taken(B.belt_in(Bool.and(M.open(s_low(z_out(h_z(h))), False{}), True{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(False{}), s_low(z_out(h_z(h))))) == False{} : Bool}}
      A.le_trans(9n, 24n, s_room(z_out(h_z(h))), {==}, A.le_trans(24n, Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h))),
        Gd.full_far(s_load(z_out(h_z(h))), s_due(z_out(h_z(h))), e_o(h_e(h)), e_u(h_e(h)), 12n, M.Silicon{}, M.entry(False{}), s_low(z_out(h_z(h))), lane_row(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h)), la),
          Gd.refused_low(M.open(s_low(z_out(h_z(h))), False{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(False{}), s_low(z_out(h_z(h))), Gd.end_open(s_low(z_out(h_z(h))), x), no1)), fit))

def b_held(+h: Here, n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(9n, s_room(z_out(h_z(h))))), {M.open(s_low(z_out(h_z(h))), True{}) == True{} : Bool}), dry: St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(h), b_work(h, s, woke, g)))) -> T.Le(9n, s_room(s)):
  match n dry:
    case 0n Inl{x}:
      Empty.absurd(T.Le(9n, s_room(s)), A.false_true(x))
    case 0n Inr{+x}:
      +es = {M.fst({s == z_out(h_z(h)) : Strip}, {woke == False{} : Bool}, gr) : {s == z_out(h_z(h)) : Strip}}
      A.le_trans(9n, s_room(z_out(h_z(h))), s_room(s), b_refused(h, s, woke, g, es, la, fit, x, low), b_more(e_o(h_e(h)), e_u(h_e(h)), 0n, z_out(h_z(h)), s, woke, gr))
    case 1n++m x:
      b_gives(e_o(h_e(h)), e_u(h_e(h)), 1n+m, z_out(h_z(h)), s, woke, gr, A.zero_le(m))

def b_wait(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +gr: BGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_out(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_out(h_z(h))), +fit: T.Le(Dr.rear(s_due(z_out(h_z(h)))), s_room(z_out(h_z(h)))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(9n, s_room(z_out(h_z(h))))), {M.open(s_low(z_out(h_z(h))), True{}) == True{} : Bool}), +fire: Bool, +made: Nat, +m: Nat,
  x: St.OneOf(M.Both({fire == False{} : Bool}, T.Le(m, made)), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(h), b_work(h, s, woke, g)))))) -> Why(fire, made, m, s_room(s)):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{y}}
    case Inr{Inr{y}}:
      Inr{Inr{b_held(h, n, s, woke, g, gr, la, fit, low, y)}}

def b_closes(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, a, s, m, q), i: BWent(set_out(e, z, rest), n, w), +wait: St.OneOf(M.Both({B.fire_of(e_k(e)) == False{} : Bool}, T.Le(m, p_made(z_b(z)))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(set_out(e, z, rest)), w))))) -> Holds(e, f, B.settle(1n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+st, i1) = i
  (+woke, i2) = i1
  (+g, x0) = i2
  +x = x0
  +ew = {bat_is(set_out(e, z, rest), n, w, st, woke, g, x) : {w == b_work(set_out(e, z, rest), st, woke, g) : B.Work}}
  +gr = {bat_grew(set_out(e, z, rest), n, w, st, woke, g, x) : BGrew(e_o(e), e_u(e), n, z_out(z), st, woke)}
  +wait1 = {(%ew : St.OneOf(M.Both({B.fire_of(e_k(e)) == False{} : Bool}, T.Le(m, p_made(z_b(z)))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(set_out(e, z, rest)), _))))
    wait) : St.OneOf(M.Both({B.fire_of(e_k(e)) == False{} : Bool}, T.Le(m, p_made(z_b(z)))), St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(set_out(e, z, rest)), b_work(set_out(e, z, rest), st, woke, g)))))}
  %Equal.sym(B.Work, w, b_work(set_out(e, z, rest), st, woke, g), ew) : Holds(e, f, B.settle(1n, B.Moved{B.Smelt{a, s, m, q, turn}, _}))
  (Z{z_a(z), Pot{a, s, m, q, turn, lf, True{}, did}, g, z_coal(z), z_sand(z), st, z_n7(z), z_n8(z), Con{1n, z_done(z)}, z_sold(z), z_v(z)}, (M.wake(woke, 4n, rest), ({==}, (gear, b_facts(e, f, z, rest, n, lf, did, fin, a, s, m, q, turn, st, woke, g, gear, facts, b, gr,
    b_wait(set_out(e, z, rest), n, st, woke, g, gr, facts_out(e, 1n+f, z, Con{1n, rest}, facts), outlet_fit(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{1n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{1n, rest}, facts)), outlet_low(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{1n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{1n, rest}, facts)), B.fire_of(e_k(e)), p_made(z_b(z)), m, wait1))))))

def b_opens(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x: BDone(set_out(e, z, rest), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), B.fire_of(e_k(e)), B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> Holds(e, f, B.settle(1n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, wait) = x5
  b_closes(e, f, z, rest, gear, facts, a, s, m, q, turn, w, n, lf, did, fin, b, i, wait)

def b_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest}), r: B.Moved, x: BDone(set_out(e, z, rest), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), B.fire_of(e_k(e)), r)) -> Holds(e, f, B.settle(1n, r)):
  match r x:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} y:
      b_opens(e, f, z, rest, gear, facts, a, s, m, q, turn, w, y)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(1n, B.Moved{B.Belt{q0, q1, q2}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(1n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(1n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(1n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(1n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(1n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(1n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(1n, B.Moved{B.Still{}, w})), y)

def b_fires(+h: Here, +ready: Bool, +fire: Bool, p: Pot, +c: Cr.Craft(e_t(h_e(h)), p_left(p), p_prog(p)), +w: B.Work, +i: BWent(h, 0n, w)) ->
    BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.cook(ready, p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p), Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), w))):
  match p:
    case Pot{+x, +y, +k, +g, +u, +l, +sn, +dd}:
      b_burns(h, ready, fire, x, y, k, g, u, l, sn, dd, c, w, i)

def b_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(1n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 1n, near(e_l(e), 1n, base_b()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), p_coal(z_b(z)), p_sand(z_b(z)), p_made(z_b(z)), p_prog(z_b(z)), p_turn(z_b(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 1n, near(e_l(e), 1n, base_b()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))) == B.visit(List.get(&2, B.Cell, cells(z), 1n), List.get(&2, B.Part, plan(e), 1n), plan(e), e_k(e), 1n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def b_works_on(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest})) -> Holds(e, f, B.settle(1n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 1n, near(e_l(e), 1n, base_b()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), p_coal(z_b(z)), p_sand(z_b(z)), p_made(z_b(z)), p_prog(z_b(z)), p_turn(z_b(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 1n, near(e_l(e), 1n, base_b()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))):
  b_ends(e, f, z, rest, gear, facts, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 1n, near(e_l(e), 1n, base_b()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), p_coal(z_b(z)), p_sand(z_b(z)), p_made(z_b(z)), p_prog(z_b(z)), p_turn(z_b(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 1n, near(e_l(e), 1n, base_b()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})),
    b_fires(set_out(e, z, rest), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), B.fire_of(e_k(e)), z_b(z), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{1n, rest}, facts)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}},
      (z_out(z), (False{}, (z_f(z), ({==}, (Dr.fst(T.Le(T.val(e_o(e)), Nat.mul(29n, e_u(e))), T.Le(12n, 28n), gear_broad(e, gear)), (facts_out(e, 1n+f, z, Con{1n, rest}, facts), (outlet_fit(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{1n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{1n, rest}, facts)), (Unit{}, (Unit{}, ({==}, {==}))))))))))))

def b_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{1n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 1n), List.get(&2, B.Part, plan(e), 1n), plan(e), e_k(e), 1n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %b_seen(e, f, z, rest) : Holds(e, f, _)
  b_works_on(e, f, z, rest, gear, facts)


# ---- From what a belt's update leaves to the next facts ----

def awake_no(+nap: Nat, +nz: {nap == 0n : Nat}) -> {Nat.is_eq(nap, 60n) == False{} : Bool}:
  %Equal.sym(Nat, nap, 0n, nz) : {Nat.is_eq(_, 60n) == False{} : Bool}
  {==}

def belt_set(+i: Nat, +load: M.Load, +low: U32, +nap: Nat, +w: B.Work) -> {B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, i, w) == B.settle(i, B.Moved{B.Belt{load, low, nap}, w}) : B.Work}:
  {==}

def one_more(n: Nat, +some: T.Le(1n, n)) -> Sigma<&2, &2, Nat, +k => {n == 1n+k : Nat}>:
  match n:
    case 0n:
      Empty.absurd(Sigma<&2, &2, Nat, +k => {0n == 1n+k : Nat}>, A.false_true(some))
    case 1n++k:
      (k, {==})

def pred_up(r: Nat, q: Nat, +h: T.Le(r, q)) -> T.Le(A.pred(r), A.pred(q)):
  match r q:
    case 0n +k:
      A.zero_le(A.pred(k))
    case 1n+m 0n:
      Empty.absurd(T.Le(m, 0n), A.false_true(h))
    case 1n+m 1n+k:
      h

def low_fit(+r: Nat, +q: Nat, +f: Nat, +far: T.Le(f, A.pred(r)), +fit: T.Le(r, q)) -> T.Le(f, A.pred(q)):
  A.le_trans(f, A.pred(r), A.pred(q), far, pred_up(r, q, fit))

def coal_stuck(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), k: Sigma<&2, &2, Nat, +k => {Dr.many(d) == 1n+k : Nat}>, +no: {Mo.any(Dr.doors(coal_site(set_out(e, z, rest))), B.cells_of(coal_work(set_out(e, z, rest), x, y, g)), M.Coal{}) == False{} : Bool}) -> Facts(e, f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (+n, mn) = k
  +no0 = {no : {Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), False{})) == False{} : Bool}}
  +no1 = {or_right(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), False{}), no0) : {Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), False{}) == False{} : Bool}}
  +ax = {guard_no(x, Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)), {==}, or_left(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), False{}), no0)) : T.Le(10n, x)}
  +ay = {guard_no(y, Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)), {==}, or_left(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), False{}, no1)) : T.Le(10n, y)}
  coal_jam(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, n, mn, ax, ay)

def coal_fin(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z))))), Dr.Alive(d)), Dr.Held(coal_site(set_out(e, z, rest)), 5n, 12n, d, coal_work(set_out(e, z, rest), x, y, g))>) -> Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 6n, coal_work(set_out(e, z, rest), x, y, g))):
  match x0:
    case Inl{h}:
      (far, al) = h
      (Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, coal_go(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, far)))))
    case Inr{h}:
      (dj, h1) = h
      (+one, no) = h1
      (Z{coal_to(z_a(z), x), coal_to(z_b(z), y), g, Strip{load, low, nap, d, s_room(z_coal(z))}, z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{6n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, coal_stuck(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, one_more(Dr.many(d), one), no)))))

def coal_end(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z))))), Dr.Alive(d)), Dr.Held(coal_site(set_out(e, z, rest)), 5n, 12n, d, coal_work(set_out(e, z, rest), x, y, g))>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 6n, coal_work(set_out(e, z, rest), x, y, g))):
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, awake_no(nap, nz)) : Holds(e, f, B.requeue(_, B.Belt{load, low, nap}, 6n, coal_work(set_out(e, z, rest), x, y, g)))
  coal_fin(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, x0)

def coal_open(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +w: B.Work, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +some: T.Le(1n, Dr.many(s_due(z_coal(z)))), i: CoalOut(set_out(e, z, rest), Dr.many(d), w), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z))))), Dr.Alive(d)), Dr.Held(coal_site(set_out(e, z, rest)), 5n, 12n, d, w)>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 6n, w)):
  (+x, i1) = i
  (+y, i2) = i1
  (+g, i3) = i2
  (eq0, s0) = i3
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, coal_work(set_out(e, z, rest), x, y, g), eq) : Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 6n, _))
  coal_end(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z))))), Dr.Alive(d)), Dr.Held(coal_site(set_out(e, z, rest)), 5n, 12n, d, _)>
      x0))

def coal_split(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, +some: T.Le(1n, Dr.many(s_due(z_coal(z)))), x: Dr.Left(~Here, ~h => n => w => CoalOut(h, n, w), ~h => coal_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_coal(z)))), B.Moved{B.Belt{load, low, nap}, w}), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load)) -> Holds(e, f, B.settle(6n, B.Moved{B.Belt{load, low, nap}, w})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set(6n, load, low, nap, w) : Holds(e, f, _)
  coal_open(e, f, z, rest, gear, facts, load, low, nap, d, w, row, lw, nz, top, gp, some, i, x6)

def coal_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +some: T.Le(1n, Dr.many(s_due(z_coal(z)))), r: B.Moved, x: Dr.Left(~Here, ~h => n => w => CoalOut(h, n, w), ~h => coal_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_coal(z)))), r), gp: Gb.Kept(e_gg(e), e_qq(e), e_pp(e), r)) -> Holds(e, f, B.settle(6n, r)):
  match r x gp:
    case B.Moved{B.Belt{+load, +low, +nap}, +w} y +gp:
      coal_split(e, f, z, rest, gear, facts, load, low, nap, w, some, y, gp)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +w} y v0:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y v0:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y v0:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y v0:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y v0:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y v0:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y v0:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y v0:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Still{}, w})), y)

def coal_bare(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_coal(z)), 60n), s_nap(z_coal(z))), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(s_nap(z_coal(z)), 60n), s_nap(z_coal(z)))}, 6n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.settle(6n, B.roll(M.Empty{}, s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{3n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) : B.Work}:
  {==}

def coal_still(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}) -> Holds(e, f, B.settle(6n, B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{3n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  %Equal.sym(M.Load, s_load(z_coal(z)), M.Empty{}, bare_row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts)), no)) : Holds(e, f, B.settle(6n, B.roll(_, s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{3n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))
  %coal_bare(e, z, rest) : Holds(e, f, _)
  coal_empty(e, f, z, rest, gear, facts, no, M.doze(Nat.is_lt(s_nap(z_coal(z)), 60n), s_nap(z_coal(z))), Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_coal(z)), 60n), s_nap(z_coal(z))), 60n), {==})

def coal_start(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest})) -> CoalOut(set_out(e, z, rest), Dr.many(s_due(z_coal(z))), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}):
  (p_coal(z_a(z)), (p_coal(z_b(z)), (z_f(z), ({==}, (potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{6n, rest}, facts)), (potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{6n, rest}, facts)), (A.le_refl(items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))), A.le_refl(items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))))))))))

def coal_left(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +some: T.Le(1n, Dr.many(s_due(z_coal(z))))) -> Dr.Left(~Here, ~h => n => w => CoalOut(h, n, w), ~h => coal_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_coal(z)))), B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{3n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  Dr.roll_is(~Here, ~h => n => w => CoalOut(h, n, w), ~h => coal_site(h), ~+h => +n => +w => +i => coal_valves(h, n, w, i), ~+h => +n => +w => +v => +i => l => coal_pass(h, n, w, v, i, l), s_load(z_coal(z)), s_due(z_coal(z)), e_o(e), e_g(e), 43003360, e_v(e), 5n, 12n, gear_fast(e, gear), gear_wide(e, gear), set_out(e, z, rest), s_nap(z_coal(z)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, some,
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts)), lane_tall(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts)), coal_start(e, f, z, rest, gear, facts))

def coal_rolls(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), x: St.OneOf({Dr.many(s_due(z_coal(z))) == 0n : Nat}, T.Le(1n, Dr.many(s_due(z_coal(z)))))) -> Holds(e, f, B.settle(6n, B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{3n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  match x:
    case Inl{+no}:
      coal_still(e, f, z, rest, gear, facts, no)
    case Inr{+some}:
      coal_ends(e, f, z, rest, gear, facts, some, B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{3n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}), coal_left(e, f, z, rest, gear, facts, some), Gb.roll_keeps(s_load(z_coal(z)), e_o(e), e_g(e), e_gg(e), e_qq(e), e_pp(e), gear_marks(e, gear), 43003360, e_v(e), 5n, gear_fast(e, gear), s_nap(z_coal(z)), plan(e), e_k(e), B.Lane{6n, Some{3n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, Gd.inside_of(s_load(z_coal(z)), s_due(z_coal(z)), e_o(e), e_v(e), 5n, M.Coal{}, lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{6n, rest}, facts))), facts_gc(e, 1n+f, z, Con{6n, rest}, facts)))

def coal_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(6n, B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{3n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) == B.visit(List.get(&2, B.Cell, cells(z), 6n), List.get(&2, B.Part, plan(e), 6n), plan(e), e_k(e), 6n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def coal_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 6n), List.get(&2, B.Part, plan(e), 6n), plan(e), e_k(e), 6n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %coal_seen(e, f, z, rest) : Holds(e, f, _)
  coal_rolls(e, f, z, rest, gear, facts, none_or(s_due(z_coal(z))))

def sand_stuck(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), k: Sigma<&2, &2, Nat, +k => {Dr.many(d) == 1n+k : Nat}>, +no: {Mo.any(Dr.doors(sand_site(set_out(e, z, rest))), B.cells_of(sand_work(set_out(e, z, rest), x, y, g)), M.Sand{}) == False{} : Bool}) -> Facts(e, f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, rest):
  (+n, mn) = k
  +no0 = {no : {Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), False{})) == False{} : Bool}}
  +no1 = {or_right(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), False{}), no0) : {Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), False{}) == False{} : Bool}}
  +ax = {guard_no(x, Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)), {==}, or_left(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), False{}, no1)) : T.Le(10n, x)}
  +ay = {guard_no(y, Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)), {==}, or_left(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), False{}), no0)) : T.Le(10n, y)}
  sand_jam(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, n, mn, ax, ay)

def sand_fin(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z))))), Dr.Alive(d)), Dr.Held(sand_site(set_out(e, z, rest)), 12n, 28n, d, sand_work(set_out(e, z, rest), x, y, g))>) -> Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 2n, sand_work(set_out(e, z, rest), x, y, g))):
  match x0:
    case Inl{h}:
      (far, al) = h
      (Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, sand_go(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, far)))))
    case Inr{h}:
      (dj, h1) = h
      (+one, no) = h1
      (Z{sand_to(z_a(z), x), sand_to(z_b(z), y), g, z_coal(z), Strip{load, low, nap, d, s_room(z_sand(z))}, z_out(z), z_n7(z), z_n8(z), Con{2n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, sand_stuck(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, one_more(Dr.many(d), one), no)))))

def sand_end(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +x: Nat, +y: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y), +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z))))), Dr.Alive(d)), Dr.Held(sand_site(set_out(e, z, rest)), 12n, 28n, d, sand_work(set_out(e, z, rest), x, y, g))>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 2n, sand_work(set_out(e, z, rest), x, y, g))):
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, awake_no(nap, nz)) : Holds(e, f, B.requeue(_, B.Belt{load, low, nap}, 2n, sand_work(set_out(e, z, rest), x, y, g)))
  sand_fin(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg, x0)

def sand_open(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +w: B.Work, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load), +some: T.Le(1n, Dr.many(s_due(z_sand(z)))), i: SandOut(set_out(e, z, rest), Dr.many(d), w), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z))))), Dr.Alive(d)), Dr.Held(sand_site(set_out(e, z, rest)), 12n, 28n, d, w)>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 2n, w)):
  (+x, i1) = i
  (+y, i2) = i1
  (+g, i3) = i2
  (eq0, s0) = i3
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, sand_work(set_out(e, z, rest), x, y, g), eq) : Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 2n, _))
  sand_end(e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top, gp, yg,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z))))), Dr.Alive(d)), Dr.Held(sand_site(set_out(e, z, rest)), 12n, 28n, d, _)>
      x0))

def sand_split(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, +some: T.Le(1n, Dr.many(s_due(z_sand(z)))), x: Dr.Left(~Here, ~h => n => w => SandOut(h, n, w), ~h => sand_site(h), set_out(e, z, rest), e_o(e), e_u(e), 12n, 28n, A.pred(Dr.rear(s_due(z_sand(z)))), B.Moved{B.Belt{load, low, nap}, w}), +gp: Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load), +yg: Gb.Young(e_y1(e), load)) -> Holds(e, f, B.settle(2n, B.Moved{B.Belt{load, low, nap}, w})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set(2n, load, low, nap, w) : Holds(e, f, _)
  sand_open(e, f, z, rest, gear, facts, load, low, nap, d, w, row, lw, nz, top, gp, yg, some, i, x6)

def sand_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +some: T.Le(1n, Dr.many(s_due(z_sand(z)))), r: B.Moved, x: Dr.Left(~Here, ~h => n => w => SandOut(h, n, w), ~h => sand_site(h), set_out(e, z, rest), e_o(e), e_u(e), 12n, 28n, A.pred(Dr.rear(s_due(z_sand(z)))), r), gp: Gb.Kept(e_gg(e), e_qq(e), e_pp(e), r), yg: Gb.Fresh(e_y1(e), r)) -> Holds(e, f, B.settle(2n, r)):
  match r x gp yg:
    case B.Moved{B.Belt{+load, +low, +nap}, +w} y +gp +yg:
      sand_split(e, f, z, rest, gear, facts, load, low, nap, w, some, y, gp, yg)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +w} y v0 v1:
      Empty.absurd(Holds(e, f, B.settle(2n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y v0 v1:
      Empty.absurd(Holds(e, f, B.settle(2n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y v0 v1:
      Empty.absurd(Holds(e, f, B.settle(2n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y v0 v1:
      Empty.absurd(Holds(e, f, B.settle(2n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y v0 v1:
      Empty.absurd(Holds(e, f, B.settle(2n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y v0 v1:
      Empty.absurd(Holds(e, f, B.settle(2n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y v0 v1:
      Empty.absurd(Holds(e, f, B.settle(2n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y v0 v1:
      Empty.absurd(Holds(e, f, B.settle(2n, B.Moved{B.Still{}, w})), y)

def sand_bare(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_sand(z)), 60n), s_nap(z_sand(z))), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(s_nap(z_sand(z)), 60n), s_nap(z_sand(z)))}, 2n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.settle(2n, B.roll(M.Empty{}, s_nap(z_sand(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{2n, Some{3n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) : B.Work}:
  {==}

def sand_still(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}) -> Holds(e, f, B.settle(2n, B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{2n, Some{3n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  %Equal.sym(M.Load, s_load(z_sand(z)), M.Empty{}, bare_row(e_o(e), e_u(e), 12n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts)), no)) : Holds(e, f, B.settle(2n, B.roll(_, s_nap(z_sand(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{2n, Some{3n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))
  %sand_bare(e, z, rest) : Holds(e, f, _)
  sand_empty(e, f, z, rest, gear, facts, no, M.doze(Nat.is_lt(s_nap(z_sand(z)), 60n), s_nap(z_sand(z))), Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_sand(z)), 60n), s_nap(z_sand(z))), 60n), {==})

def sand_start(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest})) -> SandOut(set_out(e, z, rest), Dr.many(s_due(z_sand(z))), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}):
  (p_sand(z_a(z)), (p_sand(z_b(z)), (z_f(z), ({==}, (potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{2n, rest}, facts)), (potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{2n, rest}, facts)), (A.le_refl(items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))))), A.le_refl(items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))))))))))))

def sand_left(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), +some: T.Le(1n, Dr.many(s_due(z_sand(z))))) -> Dr.Left(~Here, ~h => n => w => SandOut(h, n, w), ~h => sand_site(h), set_out(e, z, rest), e_o(e), e_u(e), 12n, 28n, A.pred(Dr.rear(s_due(z_sand(z)))), B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{2n, Some{3n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  Dr.roll_is(~Here, ~h => n => w => SandOut(h, n, w), ~h => sand_site(h), ~+h => +n => +w => +i => sand_valves(h, n, w, i), ~+h => +n => +w => +v => +i => l => sand_pass(h, n, w, v, i, l), s_load(z_sand(z)), s_due(z_sand(z)), e_o(e), e_g(e), 18790482, e_u(e), 12n, 28n, gear_slow(e, gear), gear_broad(e, gear), set_out(e, z, rest), s_nap(z_sand(z)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, some,
    lane_row(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts)), lane_tall(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts)), sand_start(e, f, z, rest, gear, facts))

def sand_rolls(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest}), x: St.OneOf({Dr.many(s_due(z_sand(z))) == 0n : Nat}, T.Le(1n, Dr.many(s_due(z_sand(z)))))) -> Holds(e, f, B.settle(2n, B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{2n, Some{3n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  match x:
    case Inl{+no}:
      sand_still(e, f, z, rest, gear, facts, no)
    case Inr{+some}:
      sand_ends(e, f, z, rest, gear, facts, some, B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{2n, Some{3n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}), sand_left(e, f, z, rest, gear, facts, some), Gb.roll_keeps(s_load(z_sand(z)), e_o(e), e_g(e), e_gg(e), e_qq(e), e_pp(e), gear_marks(e, gear), 18790482, e_u(e), 12n, gear_slow(e, gear), s_nap(z_sand(z)), plan(e), e_k(e), B.Lane{2n, Some{3n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, Gd.inside_of(s_load(z_sand(z)), s_due(z_sand(z)), e_o(e), e_u(e), 12n, M.Sand{}, lane_row(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{2n, rest}, facts))), facts_gs(e, 1n+f, z, Con{2n, rest}, facts)), Gb.roll_fresh(s_load(z_sand(z)), e_y0(e), 18790482, e_y1(e), gear_step(e, gear), s_nap(z_sand(z)), plan(e), e_k(e), B.Lane{2n, Some{3n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, young_now(e_y0(e), e_y1(e), z_sand(z), Or.tally(Con{2n, rest}, 2n), some, A.zero_le(Or.tally(rest, 2n)), facts_age(e, 1n+f, z, Con{2n, rest}, facts))))

def sand_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(2n, B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{2n, Some{3n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) == B.visit(List.get(&2, B.Cell, cells(z), 2n), List.get(&2, B.Part, plan(e), 2n), plan(e), e_k(e), 2n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def sand_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{2n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 2n), List.get(&2, B.Part, plan(e), 2n), plan(e), e_k(e), 2n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %sand_seen(e, f, z, rest) : Holds(e, f, _)
  sand_rolls(e, f, z, rest, gear, facts, none_or(s_due(z_sand(z))))

def out_fin(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +sd: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_out(z))))), Dr.Alive(d)), Dr.Held(out_site(set_out(e, z, rest)), 12n, 28n, d, out_sale(set_out(e, z, rest), sd, g))>) -> Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 4n, out_sale(set_out(e, z, rest), sd, g))):
  match x0:
    case Inl{h}:
      (far, al) = h
      (Z{z_a(z), z_b(z), g, z_coal(z), z_sand(z), Strip{load, low, nap, d, A.pred(s_room(z_out(z)))}, z_n7(z), z_n8(z), Con{4n, z_done(z)}, sd, True{}}, (rest, ({==}, (gear, out_go(e, f, z, rest, gear, facts, sd, g, load, low, nap, d, s, row, lw, nz, top, low_fit(Dr.rear(s_due(z_out(z))), s_room(z_out(z)), Dr.rear(d), far, outlet_fit(z_out(z), z_v(z), Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z)))))), Or.tally(Con{4n, rest}, 4n), Or.tally(z_done(z), 4n), facts_o4(e, 1n+f, z, Con{4n, rest}, facts))))))))
    case Inr{h}:
      (dj, h1) = h
      (one, no) = h1
      Empty.absurd(Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 4n, out_sale(set_out(e, z, rest), sd, g))), A.true_false(no))

def out_end(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +sd: Nat, +g: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_out(z))))), Dr.Alive(d)), Dr.Held(out_site(set_out(e, z, rest)), 12n, 28n, d, out_sale(set_out(e, z, rest), sd, g))>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 4n, out_sale(set_out(e, z, rest), sd, g))):
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, awake_no(nap, nz)) : Holds(e, f, B.requeue(_, B.Belt{load, low, nap}, 4n, out_sale(set_out(e, z, rest), sd, g)))
  out_fin(e, f, z, rest, gear, facts, sd, g, load, low, nap, d, s, row, lw, nz, top, some, x0)

def out_open(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +w: B.Work, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), i: OutSold(set_out(e, z, rest), Dr.many(d), w), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_out(z))))), Dr.Alive(d)), Dr.Held(out_site(set_out(e, z, rest)), 12n, 28n, d, w)>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 4n, w)):
  (+sd, i1) = i
  (+g, i2) = i1
  (eq0, s0) = i2
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, out_sale(set_out(e, z, rest), sd, g), eq) : Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 4n, _))
  out_end(e, f, z, rest, gear, facts, sd, g, load, low, nap, d, s, row, lw, nz, top, some,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_out(z))))), Dr.Alive(d)), Dr.Held(out_site(set_out(e, z, rest)), 12n, 28n, d, _)>
      x0))

def out_split(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, +some: T.Le(1n, Dr.many(s_due(z_out(z)))), x: Dr.Left(~Here, ~h => n => w => OutSold(h, n, w), ~h => out_site(h), set_out(e, z, rest), e_o(e), e_u(e), 12n, 28n, A.pred(Dr.rear(s_due(z_out(z)))), B.Moved{B.Belt{load, low, nap}, w})) -> Holds(e, f, B.settle(4n, B.Moved{B.Belt{load, low, nap}, w})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set(4n, load, low, nap, w) : Holds(e, f, _)
  out_open(e, f, z, rest, gear, facts, load, low, nap, d, w, row, lw, nz, top, some, i, x6)

def out_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), r: B.Moved, x: Dr.Left(~Here, ~h => n => w => OutSold(h, n, w), ~h => out_site(h), set_out(e, z, rest), e_o(e), e_u(e), 12n, 28n, A.pred(Dr.rear(s_due(z_out(z)))), r)) -> Holds(e, f, B.settle(4n, r)):
  match r x:
    case B.Moved{B.Belt{+load, +low, +nap}, +w} y:
      out_split(e, f, z, rest, gear, facts, load, low, nap, w, some, y)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Still{}, w})), y)

def out_bare(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_out(z)), 60n), s_nap(z_out(z))), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(s_nap(z_out(z)), 60n), s_nap(z_out(z)))}, 4n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.settle(4n, B.roll(M.Empty{}, s_nap(z_out(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{4n, Some{9n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) : B.Work}:
  {==}

def out_still(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}) -> Holds(e, f, B.settle(4n, B.roll(s_load(z_out(z)), s_nap(z_out(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{4n, Some{9n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  %Equal.sym(M.Load, s_load(z_out(z)), M.Empty{}, bare_row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_out(z)), s_load(z_out(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{4n, rest}, facts)), no)) : Holds(e, f, B.settle(4n, B.roll(_, s_nap(z_out(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{4n, Some{9n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))
  %out_bare(e, z, rest) : Holds(e, f, _)
  out_empty(e, f, z, rest, gear, facts, no, M.doze(Nat.is_lt(s_nap(z_out(z)), 60n), s_nap(z_out(z))), Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_out(z)), 60n), s_nap(z_out(z))), 60n), {==})

def out_start(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest})) -> OutSold(set_out(e, z, rest), Dr.many(s_due(z_out(z))), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}):
  (z_sold(z), (z_f(z), ({==}, {==})))

def out_left(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +some: T.Le(1n, Dr.many(s_due(z_out(z))))) -> Dr.Left(~Here, ~h => n => w => OutSold(h, n, w), ~h => out_site(h), set_out(e, z, rest), e_o(e), e_u(e), 12n, 28n, A.pred(Dr.rear(s_due(z_out(z)))), B.roll(s_load(z_out(z)), s_nap(z_out(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{4n, Some{9n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  Dr.roll_is(~Here, ~h => n => w => OutSold(h, n, w), ~h => out_site(h), ~+h => +n => +w => +i => out_doors(h, n, w, i), ~+h => +n => +w => +v => +i => l => out_pass(h, n, w, v, i, l), s_load(z_out(z)), s_due(z_out(z)), e_o(e), e_g(e), 18790482, e_u(e), 12n, 28n, gear_slow(e, gear), gear_broad(e, gear), set_out(e, z, rest), s_nap(z_out(z)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, some,
    lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{4n, rest}, facts)), lane_tall(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{4n, rest}, facts)), out_start(e, f, z, rest, gear, facts))

def out_rolls(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), x: St.OneOf({Dr.many(s_due(z_out(z))) == 0n : Nat}, T.Le(1n, Dr.many(s_due(z_out(z)))))) -> Holds(e, f, B.settle(4n, B.roll(s_load(z_out(z)), s_nap(z_out(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{4n, Some{9n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  match x:
    case Inl{+no}:
      out_still(e, f, z, rest, gear, facts, no)
    case Inr{+some}:
      out_ends(e, f, z, rest, gear, facts, some, B.roll(s_load(z_out(z)), s_nap(z_out(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{4n, Some{9n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}), out_left(e, f, z, rest, gear, facts, some))

def out_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(4n, B.roll(s_load(z_out(z)), s_nap(z_out(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{4n, Some{9n}, Game.West{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) == B.visit(List.get(&2, B.Cell, cells(z), 4n), List.get(&2, B.Part, plan(e), 4n), plan(e), e_k(e), 4n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def out_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 4n), List.get(&2, B.Part, plan(e), 4n), plan(e), e_k(e), 4n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %out_seen(e, f, z, rest) : Holds(e, f, _)
  out_rolls(e, f, z, rest, gear, facts, none_or(s_due(z_out(z))))

def n7_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(z_n7(z), 60n), z_n7(z)), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(z_n7(z), 60n), z_n7(z))}, 7n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.visit(List.get(&2, B.Cell, cells(z), 7n), List.get(&2, B.Part, plan(e), 7n), plan(e), e_k(e), 7n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def n7_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{7n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 7n), List.get(&2, B.Part, plan(e), 7n), plan(e), e_k(e), 7n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %n7_seen(e, z, rest) : Holds(e, f, _)
  n7_empty(e, f, z, rest, gear, facts, M.doze(Nat.is_lt(z_n7(z), 60n), z_n7(z)), Nat.is_eq(M.doze(Nat.is_lt(z_n7(z), 60n), z_n7(z)), 60n), {==})

def n8_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(z_n8(z), 60n), z_n8(z)), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(z_n8(z), 60n), z_n8(z))}, 8n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.visit(List.get(&2, B.Cell, cells(z), 8n), List.get(&2, B.Part, plan(e), 8n), plan(e), e_k(e), 8n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def n8_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 8n), List.get(&2, B.Part, plan(e), 8n), plan(e), e_k(e), 8n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %n8_seen(e, z, rest) : Holds(e, f, _)
  n8_empty(e, f, z, rest, gear, facts, M.doze(Nat.is_lt(z_n8(z), 60n), z_n8(z)), Nat.is_eq(M.doze(Nat.is_lt(z_n8(z), 60n), z_n8(z)), 60n), {==})

def sink9_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {work_at(Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{9n, z_done(z)}, z_sold(z), z_v(z)}, rest) == B.visit(List.get(&2, B.Cell, cells(z), 9n), List.get(&2, B.Part, plan(e), 9n), plan(e), e_k(e), 9n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def sink9_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 9n), List.get(&2, B.Part, plan(e), 9n), plan(e), e_k(e), 9n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %sink9_seen(e, z, rest) : Holds(e, f, _)
  (Z{z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), z_n8(z), Con{9n, z_done(z)}, z_sold(z), z_v(z)}, (rest, ({==}, (gear, (facts_a(e, 1n+f, z, Con{9n, rest}, facts), (facts_b(e, 1n+f, z, Con{9n, rest}, facts), (facts_stall(e, 1n+f, z, Con{9n, rest}, facts), (facts_warm(e, 1n+f, z, Con{9n, rest}, facts), (facts_coal(e, 1n+f, z, Con{9n, rest}, facts), (facts_sand(e, 1n+f, z, Con{9n, rest}, facts), (facts_out(e, 1n+f, z, Con{9n, rest}, facts), (facts_ci(e, 1n+f, z, Con{9n, rest}, facts), (facts_si(e, 1n+f, z, Con{9n, rest}, facts), (facts_gc(e, 1n+f, z, Con{9n, rest}, facts), (facts_gs(e, 1n+f, z, Con{9n, rest}, facts), (facts_age(e, 1n+f, z, Con{9n, rest}, facts), (facts_seal(e, 1n+f, z, Con{9n, rest}, facts), (facts_o4(e, 1n+f, z, Con{9n, rest}, facts), (facts_ta(e, 1n+f, z, Con{9n, rest}, facts), (facts_tb(e, 1n+f, z, Con{9n, rest}, facts), (facts_kept(e, 1n+f, z, Con{9n, rest}, facts), idle_9(f, z, rest, facts_ord(e, 1n+f, z, Con{9n, rest}, facts)))))))))))))))))))))))


# ---- The update list ----

def visit_at(+e: Env, +f: Nat, +z: Z, i: Nat, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{i, rest}), +kn: {known(i) == True{} : Bool}) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), i), List.get(&2, B.Part, plan(e), i), plan(e), e_k(e), i, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match i:
    case 0n:
      a_visit(e, f, z, rest, gear, facts)
    case 1n:
      b_visit(e, f, z, rest, gear, facts)
    case 2n:
      sand_visit(e, f, z, rest, gear, facts)
    case 3n:
      Empty.absurd(Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 3n), List.get(&2, B.Part, plan(e), 3n), plan(e), e_k(e), 3n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})), A.false_true(kn))
    case 4n:
      out_visit(e, f, z, rest, gear, facts)
    case 5n:
      Empty.absurd(Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 5n), List.get(&2, B.Part, plan(e), 5n), plan(e), e_k(e), 5n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})), A.false_true(kn))
    case 6n:
      coal_visit(e, f, z, rest, gear, facts)
    case 7n:
      n7_visit(e, f, z, rest, gear, facts)
    case 8n:
      n8_visit(e, f, z, rest, gear, facts)
    case 9n:
      sink9_visit(e, f, z, rest, gear, facts)
    case 10n++r:
      Empty.absurd(Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 10n+r), List.get(&2, B.Part, plan(e), 10n+r), plan(e), e_k(e), 10n+r, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})), A.false_true(kn))

def hall(e: Env) -> Or.Hall:
  +y = e
  Or.Hall{plan(y), e_k(y)}

def next_is(+e: Env, +z: Z, +i: Nat, +rest: +List<Nat>) -> {B.visit(List.get(&2, B.Cell, cells(z), i), List.get(&2, B.Part, plan(e), i), plan(e), e_k(e), i, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), work_at(z, Con{i, rest})) : B.Work}:
  {==}

def turn_at(+e: Env, +n: Nat, +z: Z, todo: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+n, z, todo), +m: {Or.more(work_at(z, todo)) == True{} : Bool}) -> Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), work_at(z, todo))):
  match todo:
    case Nil{}:
      Empty.absurd(Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), work_at(z, Nil{}))), A.false_true(m))
    case Con{+i, +rest}:
      %next_is(e, z, i, rest) : Holds(e, n, _)
      visit_at(e, n, z, i, rest, gear, facts, M.fst(M.Yes(known(i)), Or.All(~known, rest), ord_todo(1n+n, z, Con{i, rest}, facts_ord(e, 1n+n, z, Con{i, rest}, facts))))

def turn_in(+e: Env, +n: Nat, +w: B.Work, h: Holds(e, 1n+n, w), +m: {Or.more(w) == True{} : Bool}) -> Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  (+z, h1) = h
  (+todo, h2) = h1
  (eq0, h3) = h2
  (gear, facts) = h3
  +eq = eq0
  %Equal.sym(B.Work, w, work_at(z, todo), eq) : Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), _))
  turn_at(e, n, z, todo, gear, facts, (%eq : {Or.more(_) == True{} : Bool}
    m))

# When the list is empty.
def Over(+e: Env, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Z, +z => M.Both({w == work_at(z, Nil{}) : B.Work}, M.Both(Gear(e), Facts(e, n, z, Nil{})))>>

def over_at(+e: Env, +n: Nat, +z: Z, todo: +List<Nat>, +gear: Gear(e), +facts: Facts(e, n, z, todo), +m: {Or.more(work_at(z, todo)) == False{} : Bool}) -> Over(e, work_at(z, todo)):
  match todo:
    case Nil{}:
      (n, (z, ({==}, (gear, facts))))
    case Con{+i, +rest}:
      Empty.absurd(Over(e, work_at(z, Con{i, rest})), A.true_false(m))

def over_in(+e: Env, +n: Nat, +w: B.Work, h: Holds(e, n, w), +m: {Or.more(w) == False{} : Bool}) -> Over(e, w):
  (+z, h1) = h
  (+todo, h2) = h1
  (eq0, h3) = h2
  (gear, facts) = h3
  +eq = eq0
  %Equal.sym(B.Work, w, work_at(z, todo), eq) : Over(e, _)
  over_at(e, n, z, todo, gear, facts, (%eq : {Or.more(_) == False{} : Bool}
    m))

def short_at(+e: Env, +z: Z, todo: +List<Nat>, +facts: Facts(e, 0n, z, todo), +m: {Or.more(work_at(z, todo)) == True{} : Bool}) -> Empty:
  match todo:
    case Nil{}:
      A.false_true(m)
    case Con{+i, +rest}:
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, T.K{0n}}], [dozing(z), M.len(rest)], (ord_fuel(0n, z, Con{i, rest}, facts_ord(e, 0n, z, Con{i, rest}, facts)), Unit{}), {==}))

def short_in(+e: Env, +w: B.Work, h: Holds(e, 0n, w), +m: {Or.more(w) == True{} : Bool}, +v: B.Work) -> Over(e, v):
  (+z, h1) = h
  (+todo, h2) = h1
  (eq0, h3) = h2
  (gear, facts) = h3
  +eq = eq0
  Empty.absurd(Over(e, v), short_at(e, z, todo, facts, (%eq : {Or.more(_) == True{} : Bool}
    m)))

# One round: the list is empty, or a visit and then the rest.
def loop_step(b: Bool, +f: Nat, +e: Env, +w: B.Work, +h: Holds(e, 1n+f, w), +m: {Or.more(w) == b : Bool},
  then: @+h1:Holds(e, f, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)) -> Over(e, B.run(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)))) -> Over(e, B.run(1n+f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(1n+f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), w, Or.run_stops(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w, m)) : Over(e, _)
      over_in(e, 1n+f, w, h, m)
    case True{}:
      %Equal.sym(B.Work, B.run(1n+f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), B.run(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)), Or.run_next(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w, m)) : Over(e, _)
      then(turn_in(e, f, w, h, m))

def loop_end(b: Bool, +e: Env, +w: B.Work, +h: Holds(e, 0n, w), +m: {Or.more(w) == b : Bool}) -> Over(e, B.run(0n, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(0n, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), w, Or.run_dry(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w, m)) : Over(e, _)
      over_in(e, 0n, w, h, m)
    case True{}:
      short_in(e, w, h, m, B.run(0n, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w))

# The whole update loop: from the facts after the feeds to the facts at its end.
def loop_is(fuel: Nat, +e: Env, +w: B.Work, +h: Holds(e, fuel, w)) -> Over(e, B.run(fuel, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  match fuel:
    case 0n:
      loop_end(Or.more(w), e, w, h, {==})
    case 1n++f:
      loop_step(Or.more(w), f, e, w, h, {==}, +h1 => loop_is(f, e, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), h1))

