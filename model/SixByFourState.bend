import Base
import ./Arith.bend as A
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./SixByFourCoal.bend as Co
import ./SixByFourHalf.bend as Ha
import ./SixByFourPlant.bend as Pl
import ./SixByFourSand.bend as Sa
import ./Timing.bend as T

# The state of the 6x4 print in the middle of a tick, and all that holds there
# (explore/more/SIXBYFOUR.md). a, d: the smelters 0 and 3, beside the silicon belts
# 6 and 9. c, e: 7 and 8, behind them.

# A smelter. left: at least that many more steps before the one that ends its craft.
# todo: 1 until its update in this tick. did: 1 if it worked then.
type Pot is Data:
  Pot{coal: Nat, sand: Nat, made: Nat, prog: U32, turn: Nat, left: Nat, todo: Nat, did: Nat}

def p_coal(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, todo, did}:
      coal

def p_sand(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, todo, did}:
      sand

def p_made(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, todo, did}:
      made

def p_prog(x: Pot) -> U32:
  match x:
    case Pot{coal, sand, made, prog, turn, left, todo, did}:
      prog

def p_turn(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, todo, did}:
      turn

def p_left(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, todo, did}:
      left

def p_todo(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, todo, did}:
      todo

def p_did(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, todo, did}:
      did

# A belt, the deadlines of its items, and whether its update is to come.
type Strip is Data:
  Strip{load: M.Load, low: U32, nap: Nat, due: Dr.Due, todo: Nat}

def s_load(x: Strip) -> M.Load:
  match x:
    case Strip{load, low, nap, due, todo}:
      load

def s_low(x: Strip) -> U32:
  match x:
    case Strip{load, low, nap, due, todo}:
      low

def s_nap(x: Strip) -> Nat:
  match x:
    case Strip{load, low, nap, due, todo}:
      nap

def s_due(x: Strip) -> Dr.Due:
  match x:
    case Strip{load, low, nap, due, todo}:
      due

def s_todo(x: Strip) -> Nat:
  match x:
    case Strip{load, low, nap, due, todo}:
      todo

# The two ends of the sand's bridge: the sand in 2 and in 11.
type Ends is Data:
  Ends{two: Nat, take2: M.Item, turn2: Nat, todo2: Nat, out: Nat, take11: M.Item, turn11: Nat, count: Nat, had: Bool, todo11: Nat}

def n_two(x: Ends) -> Nat:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      two

def n_take2(x: Ends) -> M.Item:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      take2

def n_turn2(x: Ends) -> Nat:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      turn2

def n_todo2(x: Ends) -> Nat:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      todo2

def n_out(x: Ends) -> Nat:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      out

def n_take11(x: Ends) -> M.Item:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      take11

def n_turn11(x: Ends) -> Nat:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      turn11

def n_count(x: Ends) -> Nat:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      count

def n_had(x: Ends) -> Bool:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      had

def n_todo11(x: Ends) -> Nat:
  match x:
    case Ends{two, take2, turn2, todo2, out, take11, turn11, count, had, todo11}:
      todo11

# The print. west, east: belts 6 and 9; fw, fe: who their last item is from.
type Z is Data:
  Z{a: Pot, d: Pot, c: Pot, e: Pot, f4: B.Sides, f5: B.Sides, coal: Strip, west: Strip, east: Strip, ends: Ends, n12: Nat, n13: Nat, fw: Ha.From, fe: Ha.From, done: +List<Nat>, sold: Nat}

def z_a(x: Z) -> Pot:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      a

def z_d(x: Z) -> Pot:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      d

def z_c(x: Z) -> Pot:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      c

def z_e(x: Z) -> Pot:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      e

def z_f4(x: Z) -> B.Sides:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      f4

def z_f5(x: Z) -> B.Sides:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      f5

def z_coal(x: Z) -> Strip:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      coal

def z_west(x: Z) -> Strip:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      west

def z_east(x: Z) -> Strip:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      east

def z_ends(x: Z) -> Ends:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      ends

def z_n12(x: Z) -> Nat:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      n12

def z_n13(x: Z) -> Nat:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      n13

def z_fw(x: Z) -> Ha.From:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      fw

def z_fe(x: Z) -> Ha.From:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      fe

def z_done(x: Z) -> +List<Nat>:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      done

def z_sold(x: Z) -> Nat:
  match x:
    case Z{a, d, c, e, f4, f5, coal, west, east, ends, n12, n13, fw, fe, done, sold}:
      sold

# What stays the same in a tick. ac, as_: what the print held before it, hc, hs: the feeds' credit after
# them, h0: the silicon at its start, p..: the progress then. o, g, sg, mg: a belt's end, the gaps and its middle as variables,
# v, u: a step of belt 1 and of the others.
type Env is Data:
  Env{t: M.Timing, l: B.Luck, now: Nat, warm: Bool, m: Nat, owed: Nat, ac: Nat, hc: Nat, as_: Nat, hs: Nat, h0: Nat, pa: U32, pd: U32, pc: U32, pe: U32, o: U32, g: U32, sg: U32, mg: U32, v: Nat, u: Nat}

def e_t(x: Env) -> M.Timing:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      t

def e_l(x: Env) -> B.Luck:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      l

def e_now(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      now

def e_warm(x: Env) -> Bool:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      warm

def e_m(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      m

def e_owed(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      owed

def e_ac(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      ac

def e_hc(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      hc

def e_as_(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      as_

def e_hs(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      hs

def e_h0(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      h0

def e_pa(x: Env) -> U32:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      pa

def e_pd(x: Env) -> U32:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      pd

def e_pc(x: Env) -> U32:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      pc

def e_pe(x: Env) -> U32:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      pe

def e_o(x: Env) -> U32:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      o

def e_g(x: Env) -> U32:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      g

def e_sg(x: Env) -> U32:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      sg

def e_mg(x: Env) -> U32:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      mg

def e_v(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      v

def e_u(x: Env) -> Nat:
  match x:
    case Env{t, l, now, warm, m, owed, ac, hc, as_, hs, h0, pa, pd, pc, pe, o, g, sg, mg, v, u}:
      u

def e_k(+e: Env) -> B.Tick:
  B.tick_of(e_now(e), e_warm(e))

def smelt(+p: Pot) -> B.Cell:
  B.Smelt{p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p)}

def flips(f: B.Sides) -> B.Cell:
  match f:
    case B.Sides{e, n, w, s}:
      B.Flips{e, n, w, s}

def belt(+s: Strip) -> B.Cell:
  B.Belt{s_load(s), s_low(s), s_nap(s)}

def bare(+n: Nat) -> B.Cell:
  B.Belt{M.Empty{}, M.one(), n}

def two(+n: Ends) -> B.Cell:
  B.Stock{n_two(n), 0n, 0n, n_take2(n), n_turn2(n), Nil{}, 0n, False{}}

def far(+n: Ends) -> B.Cell:
  B.Stock{n_out(n), 0n, 0n, n_take11(n), n_turn11(n), Nil{}, n_count(n), n_had(n)}

def board(+x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +f4: B.Sides, +f5: B.Sides, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell) -> +List<B.Cell>:
  [x0, x1, x2, x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}]

def cells(+z: Z) -> +List<B.Cell>:
  board(smelt(z_a(z)), belt(z_coal(z)), two(z_ends(z)), smelt(z_d(z)), z_f4(z), z_f5(z), belt(z_west(z)), smelt(z_c(z)), smelt(z_e(z)), belt(z_east(z)), far(z_ends(z)), bare(z_n12(z)), bare(z_n13(z)))

def work_at(+z: Z, +todo: +List<Nat>) -> B.Work:
  B.Work{cells(z), z_done(z), todo, z_sold(z), False{}, False{}}

def plan(+e: Env) -> +List<B.Part>:
  Pl.of_luck(e_t(e), e_l(e))

# ---- What is counted ----

def four(+x: Nat, +y: Nat, +v: Nat, +w: Nat) -> Nat:
  Nat.add(x, Nat.add(y, Nat.add(v, w)))

def works(+z: Z) -> Nat:
  four(p_did(z_a(z)), p_did(z_d(z)), p_did(z_c(z)), p_did(z_e(z)))

def todos(+z: Z) -> Nat:
  four(p_todo(z_a(z)), p_todo(z_d(z)), p_todo(z_c(z)), p_todo(z_e(z)))

def lefts(+z: Z) -> Nat:
  four(p_left(z_a(z)), p_left(z_d(z)), p_left(z_c(z)), p_left(z_e(z)))

def coals(+z: Z) -> Nat:
  Nat.add(four(p_coal(z_a(z)), p_coal(z_d(z)), p_coal(z_c(z)), p_coal(z_e(z))), Dr.many(s_due(z_coal(z))))

def sands(+z: Z) -> Nat:
  Nat.add(four(p_sand(z_a(z)), p_sand(z_d(z)), p_sand(z_c(z)), p_sand(z_e(z))), Nat.add(n_two(z_ends(z)), n_out(z_ends(z))))

def coal_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(40n, coals(z)), lefts(z))

def sand_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(20n, sands(z)), lefts(z))

def silicon(+z: Z) -> Nat:
  Nat.add(four(p_made(z_a(z)), p_made(z_d(z)), p_made(z_c(z)), p_made(z_e(z))), Nat.add(Dr.many(s_due(z_west(z))), Nat.add(Dr.many(s_due(z_east(z))), z_sold(z))))

# ---- What holds ----

# Its progress is what it was, or a step more.
def Shift(+t: M.Timing, +todo: Nat, +did: Nat, +p0: U32, +p: U32) -> Data:
  Co.OneOf(M.Both({did == 0n : Nat}, {p0 == p : U32}), M.Both({did == 1n : Nat}, M.Both({todo == 0n : Nat}, {p == T.pace(t, p0) : U32})))

def PotOk(+t: M.Timing, +p0: U32, +p: Pot) -> Data:
  M.Both(T.Le(p_coal(p), 10n), M.Both(T.Le(p_sand(p), 10n), M.Both(Cr.Craft(t, p_left(p), p_prog(p)), M.Both(Shift(t, p_todo(p), p_did(p), p0, p_prog(p)), T.Le(p_todo(p), 1n)))))

def pot_coal(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> T.Le(p_coal(p), 10n):
  (x0, (x1, (x2, (x3, x4)))) = all
  x0

def pot_sand(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> T.Le(p_sand(p), 10n):
  (x0, (x1, (x2, (x3, x4)))) = all
  x1

def pot_craft(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> Cr.Craft(t, p_left(p), p_prog(p)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x2

def pot_shift(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> Shift(t, p_todo(p), p_did(p), p0, p_prog(p)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x3

def pot_few(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> T.Le(p_todo(p), 1n):
  (x0, (x1, (x2, (x3, x4)))) = all
  x4

def Lane(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip) -> Data:
  M.Both(Dr.Row(o, v, c, it, s_due(s), s_load(s)), M.Both(T.Le(Dr.rear(s_due(s)), 1n+Dr.roof(Dr.many(s_due(s)), j, c)), M.Both(Co.OneOf({Dr.many(s_due(s)) == 0n : Nat}, {s_nap(s) == 0n : Nat}), T.Le(s_todo(s), 1n))))

def lane_row(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> Dr.Row(o, v, c, it, s_due(s), s_load(s)):
  (x0, (x1, (x2, x3))) = all
  x0

def lane_tall(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> T.Le(Dr.rear(s_due(s)), 1n+Dr.roof(Dr.many(s_due(s)), j, c)):
  (x0, (x1, (x2, x3))) = all
  x1

def lane_nap(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> Co.OneOf({Dr.many(s_due(s)) == 0n : Nat}, {s_nap(s) == 0n : Nat}):
  (x0, (x1, (x2, x3))) = all
  x2

def lane_few(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> T.Le(s_todo(s), 1n):
  (x0, (x1, (x2, x3))) = all
  x3

# Every smelter that was updated worked, or the print is short of an item.
def Stall(+u: Nat, +did: Nat, +cx: Nat, +sx: Nat) -> Data:
  Co.OneOf(T.Le(4n, Nat.add(u, did)), Co.OneOf(T.Le(cx, 1476n), T.Le(sx, 1176n)))

# In the first tick there is no power.
def Heat(+warm: Bool, +had: Bool, +sx: Nat, +k: Nat, +c: Nat) -> Data:
  Co.OneOf(M.Both({warm == True{} : Bool}, {had == True{} : Bool}), M.Both({warm == False{} : Bool}, M.Both(T.Le(sx, 1176n), M.Both(T.Le(k, 9n), {c == 0n : Nat}))))

# Is the start of a silicon belt free? low is what it was at the belt's last update.
def Low(+o: U32, +g: U32, +u: Nat, +w: Ha.From, +low: U32, +r: Nat) -> Data:
  Co.OneOf(Dr.Near(o, low, Nat.mul(r, u)), Co.OneOf(M.Both({w == Ha.Side{} : Ha.From}, T.Le(T.val(g), T.val(low))), T.Le(18n, r)))

# A silicon belt with the smelter beside it (x) and the one behind it (y).
def Wing(+e: Env, +x: Pot, +y: Pot, +s: Strip, +w: Ha.From) -> Data:
  M.Both(Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, s), M.Both(Low(e_o(e), e_g(e), e_u(e), w, s_low(s), Dr.rear(s_due(s))), M.Both({p_made(y) == 0n : Nat}, Ha.Half(p_made(x), w, Dr.rear(s_due(s)), p_left(x), p_left(y), p_todo(x), p_todo(y), s_todo(s), p_todo(x), e_now(e)))))

def wing_lane(+e: Env, +x: Pot, +y: Pot, +s: Strip, +w: Ha.From, all: Wing(e, x, y, s, w)) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, s):
  (x0, (x1, (x2, x3))) = all
  x0

def wing_low(+e: Env, +x: Pot, +y: Pot, +s: Strip, +w: Ha.From, all: Wing(e, x, y, s, w)) -> Low(e_o(e), e_g(e), e_u(e), w, s_low(s), Dr.rear(s_due(s))):
  (x0, (x1, (x2, x3))) = all
  x1

def wing_free(+e: Env, +x: Pot, +y: Pot, +s: Strip, +w: Ha.From, all: Wing(e, x, y, s, w)) -> {p_made(y) == 0n : Nat}:
  (x0, (x1, (x2, x3))) = all
  x2

def wing_half(+e: Env, +x: Pot, +y: Pot, +s: Strip, +w: Ha.From, all: Wing(e, x, y, s, w)) -> Ha.Half(p_made(x), w, Dr.rear(s_due(s)), p_left(x), p_left(y), p_todo(x), p_todo(y), s_todo(s), p_todo(x), e_now(e)):
  (x0, (x1, (x2, x3))) = all
  x3

# Under Nominal: no work is lost.
def Kept(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 156n))

# ---- The order ----

def known(k: Nat) -> Bool:
  match k:
    case 4n:
      False{}
    case 5n:
      False{}
    case 10n:
      False{}
    case 16n+o:
      False{}
    case o:
      True{}

def nods(+n: Nat) -> Nat:
  M.ones(Nat.is_eq(n, 60n))

def dozing(+n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat) -> Nat:
  Nat.add(nods(n1), Nat.add(nods(n6), Nat.add(nods(n9), Nat.add(nods(n12), nods(n13)))))

# Block k is to be updated u more times in this tick, and it was, or it sleeps.
def Listed(+todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +u: Nat, +nod: Nat) -> Data:
  M.Both({Or.tally(todo, k) == u : Nat}, {Nat.add(u, Nat.add(Or.tally(done, k), nod)) == 1n : Nat})

# The update list: every block once, or it was updated, or it sleeps. n visits are enough.
def Ord(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat) -> Data:
  M.Both(Listed(todo, done, 0n, ua, 0n), M.Both(Listed(todo, done, 3n, u3, 0n), M.Both(Listed(todo, done, 7n, uc, 0n), M.Both(Listed(todo, done, 8n, ue, 0n), M.Both(Listed(todo, done, 2n, u2, 0n), M.Both(Listed(todo, done, 11n, u11, 0n), M.Both(Listed(todo, done, 1n, z1, nods(n1)), M.Both(Listed(todo, done, 6n, z6, nods(n6)), M.Both(Listed(todo, done, 9n, z9, nods(n9)), M.Both(Or.All(~known, todo), M.Both(Or.All(~known, done), M.Both(T.Le(Nat.add(M.len(todo), Nat.add(M.len(done), dozing(n1, n6, n9, n12, n13))), 13n), T.Le(Nat.add(dozing(n1, n6, n9, n12, n13), Nat.mul(2n, M.len(todo))), n)))))))))))))

def ord_k0(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Listed(todo, done, 0n, ua, 0n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x0

def ord_k3(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Listed(todo, done, 3n, u3, 0n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x1

def ord_k7(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Listed(todo, done, 7n, uc, 0n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x2

def ord_k8(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Listed(todo, done, 8n, ue, 0n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x3

def ord_k2(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Listed(todo, done, 2n, u2, 0n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x4

def ord_k11(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Listed(todo, done, 11n, u11, 0n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x5

def ord_k1(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Listed(todo, done, 1n, z1, nods(n1)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x6

def ord_k6(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Listed(todo, done, 6n, z6, nods(n6)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x7

def ord_k9(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Listed(todo, done, 9n, z9, nods(n9)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x8

def ord_todo(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Or.All(~known, todo):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x9

def ord_done(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> Or.All(~known, done):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x10

def ord_len(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> T.Le(Nat.add(M.len(todo), Nat.add(M.len(done), dozing(n1, n6, n9, n12, n13))), 13n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x11

def ord_fuel(+n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, all: Ord(n, todo, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> T.Le(Nat.add(dozing(n1, n6, n9, n12, n13), Nat.mul(2n, M.len(todo))), n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x12

# All that holds before every visit of a tick, with n visits enough for the rest.
def Facts(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>) -> Data:
  M.Both(PotOk(e_t(e), e_pa(e), z_a(z)), M.Both(PotOk(e_t(e), e_pd(e), z_d(z)), M.Both(PotOk(e_t(e), e_pc(e), z_c(z)), M.Both(PotOk(e_t(e), e_pe(e), z_e(z)), M.Both(Stall(todos(z), works(z), coal_x(z), sand_x(z)), M.Both(Heat(e_warm(e), n_had(z_ends(z)), sand_x(z), n_out(z_ends(z)), n_count(z_ends(z))), M.Both(Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z)), M.Both(Co.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), 40n), 40n, 1676n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(7n, s_todo(z_coal(z))), Dr.rear(s_due(z_coal(z)))), M.Both(Sa.Going(e_m(e), e_owed(e), e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), n_two(z_ends(z)), n_out(z_ends(z)), n_count(z_ends(z)), n_todo2(z_ends(z)), n_todo11(z_ends(z))), M.Both(Wing(e, z_a(z), z_c(z), z_west(z), z_fw(z)), M.Both(Wing(e, z_d(z), z_e(z), z_east(z), z_fe(z)), M.Both(Kept(e_t(e), e_h0(e), works(z), lefts(z), silicon(z)), Ord(n, todo, z_done(z), p_todo(z_a(z)), p_todo(z_d(z)), p_todo(z_c(z)), p_todo(z_e(z)), n_todo2(z_ends(z)), n_todo11(z_ends(z)), s_todo(z_coal(z)), s_todo(z_west(z)), s_todo(z_east(z)), s_nap(z_coal(z)), s_nap(z_west(z)), s_nap(z_east(z)), z_n12(z), z_n13(z))))))))))))))

def facts_a(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> PotOk(e_t(e), e_pa(e), z_a(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x0

def facts_d(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> PotOk(e_t(e), e_pd(e), z_d(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x1

def facts_c(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> PotOk(e_t(e), e_pc(e), z_c(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x2

def facts_e(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> PotOk(e_t(e), e_pe(e), z_e(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x3

def facts_stall(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Stall(todos(z), works(z), coal_x(z), sand_x(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x4

def facts_heat(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Heat(e_warm(e), n_had(z_ends(z)), sand_x(z), n_out(z_ends(z)), n_count(z_ends(z))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x5

def facts_lane(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x6

def facts_coal(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Co.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), 40n), 40n, 1676n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(7n, s_todo(z_coal(z))), Dr.rear(s_due(z_coal(z)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x7

def facts_sand(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Sa.Going(e_m(e), e_owed(e), e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), n_two(z_ends(z)), n_out(z_ends(z)), n_count(z_ends(z)), n_todo2(z_ends(z)), n_todo11(z_ends(z))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x8

def facts_west(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Wing(e, z_a(z), z_c(z), z_west(z), z_fw(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x9

def facts_east(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Wing(e, z_d(z), z_e(z), z_east(z), z_fe(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x10

def facts_kept(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Kept(e_t(e), e_h0(e), works(z), lefts(z), silicon(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x11

def facts_ord(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Ord(n, todo, z_done(z), p_todo(z_a(z)), p_todo(z_d(z)), p_todo(z_c(z)), p_todo(z_e(z)), n_todo2(z_ends(z)), n_todo11(z_ends(z)), s_todo(z_coal(z)), s_todo(z_west(z)), s_todo(z_east(z)), s_nap(z_coal(z)), s_nap(z_west(z)), s_nap(z_east(z)), z_n12(z), z_n13(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x12

# The speeds of the belts, where they are open (SixByFourBelts.bend), and what is asked.
def Gear(+e: Env) -> Data:
  M.Both(Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n), M.Both(Dr.Wide(e_o(e), e_v(e), 5n, 12n), M.Both(Dr.Speed(e_o(e), e_g(e), 18790482, e_u(e), 12n), M.Both(Dr.Wide(e_o(e), e_u(e), 12n, 28n), M.Both(T.Le(Nat.add(Nat.mul(17n, e_u(e)), T.val(e_g(e))), T.val(e_o(e))), M.Both(T.Le(Nat.add(Nat.mul(8n, e_u(e)), 1n+T.val(e_sg(e))), T.val(e_o(e))), M.Both(T.Le(T.val(e_o(e)), Nat.add(Nat.mul(15n, e_u(e)), T.val(e_mg(e)))), M.Both({M.side_gap() == e_sg(e) : U32}, M.Both({M.middle() == e_mg(e) : U32}, M.Both(T.Le(e_now(e), 19n), M.Both(T.Le(1n, e_m(e)), T.Le(e_owed(e), Nat.mul(4n, e_m(e))))))))))))))

def gear_fast(+e: Env, all: Gear(e)) -> Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x0

def gear_wide(+e: Env, all: Gear(e)) -> Dr.Wide(e_o(e), e_v(e), 5n, 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x1

def gear_slow(+e: Env, all: Gear(e)) -> Dr.Speed(e_o(e), e_g(e), 18790482, e_u(e), 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x2

def gear_broad(+e: Env, all: Gear(e)) -> Dr.Wide(e_o(e), e_u(e), 12n, 28n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x3

def gear_back(+e: Env, all: Gear(e)) -> T.Le(Nat.add(Nat.mul(17n, e_u(e)), T.val(e_g(e))), T.val(e_o(e))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x4

def gear_side(+e: Env, all: Gear(e)) -> T.Le(Nat.add(Nat.mul(8n, e_u(e)), 1n+T.val(e_sg(e))), T.val(e_o(e))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x5

def gear_mid(+e: Env, all: Gear(e)) -> T.Le(T.val(e_o(e)), Nat.add(Nat.mul(15n, e_u(e)), T.val(e_mg(e)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x6

def gear_sgap(+e: Env, all: Gear(e)) -> {M.side_gap() == e_sg(e) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x7

def gear_mgap(+e: Env, all: Gear(e)) -> {M.middle() == e_mg(e) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x8

def gear_clock(+e: Env, all: Gear(e)) -> T.Le(e_now(e), 19n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x9

def gear_one(+e: Env, all: Gear(e)) -> T.Le(1n, e_m(e)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x10

def gear_asked(+e: Env, all: Gear(e)) -> T.Le(e_owed(e), Nat.mul(4n, e_m(e))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, x11))))))))))) = all
  x11

def Holds(+e: Env, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Z, +z => Sigma<&2, &2, +List<Nat>, +todo => M.Both({w == work_at(z, todo) : B.Work}, M.Both(Gear(e), Facts(e, n, z, todo)))>>

# ---- Flip bits ----

def GateBits(+d: B.Cell) -> Data:
  Sigma<&2, &2, B.Sides, +f => {flips(f) == d : B.Cell}>

def gate_bits(+n: B.Four, d: B.Cell, +s: Mo.Sound(Some{Pl.under(n)}, Some{d})) -> GateBits(d):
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

# The first cell of a list with other flip bits.
def Head(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Cell, +d => Sigma<&2, &2, +List<B.Cell>, +es => M.Both({Con{d, es} == ds : +List<B.Cell>}, M.Both(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es)))>>

def head(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, ds: +List<B.Cell>, a: Mo.Flipped(Con{p, ps}, Con{c, cs}, ds)) -> Head(p, ps, c, cs, ds):
  match ds:
    case Nil{}:
      Empty.absurd(Head(p, ps, c, cs, Nil{}), a)
    case Con{+d, +es}:
      (d, (es, ({==}, a)))

def cons_eq(+c: B.Cell, +d: B.Cell, +cs: +List<B.Cell>, +es: +List<B.Cell>, +ds: +List<B.Cell>, +i: {c == d : B.Cell}, +j: {cs == es : +List<B.Cell>}, +h: {Con{d, es} == ds : +List<B.Cell>}) -> {Con{c, cs} == ds : +List<B.Cell>}:
  %Equal.sym(B.Cell, c, d, i) : {Con{_, cs} == ds : +List<B.Cell>}
  %Equal.sym(+List<B.Cell>, cs, es, j) : {Con{d, _} == ds : +List<B.Cell>}
  h

def turned_16(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([], [], ds)) -> {Nil{} == ds : +List<B.Cell>}:
  fl

def join_15(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {B.Still{} == y : B.Cell}, r: {[] == es : +List<B.Cell>}) -> {[B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(B.Still{}, y, [], es, ds, i, j, h)

def open_15(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(B.Sink{}, [], B.Still{}, [], ds)) -> {[B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_15(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_16(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_15(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([B.Sink{}], [B.Still{}], ds)) -> {[B.Still{}] == ds : +List<B.Cell>}:
  open_15(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(B.Sink{}, [], B.Still{}, [], ds, fl))

def join_14(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {B.Still{} == y : B.Cell}, r: {[B.Still{}] == es : +List<B.Cell>}) -> {[B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(B.Still{}, y, [B.Still{}], es, ds, i, j, h)

def open_14(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(B.Sink{}, [B.Sink{}], B.Still{}, [B.Still{}], ds)) -> {[B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_14(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_15(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_14(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([B.Sink{}, B.Sink{}], [B.Still{}, B.Still{}], ds)) -> {[B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  open_14(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(B.Sink{}, [B.Sink{}], B.Still{}, [B.Still{}], ds, fl))

def join_13(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x13 == y : B.Cell}, r: {[B.Still{}, B.Still{}] == es : +List<B.Cell>}) -> {[x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(x13, y, [B.Still{}, B.Still{}], es, ds, i, j, h)

def open_13(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, [B.Sink{}, B.Sink{}], x13, [B.Still{}, B.Still{}], ds)) -> {[x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_13(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_14(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_13(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x13, B.Still{}, B.Still{}], ds)) -> {[x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  open_13(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, [B.Sink{}, B.Sink{}], x13, [B.Still{}, B.Still{}], ds, fl))

def join_12(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x12 == y : B.Cell}, r: {[x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}) -> {[x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(x12, y, [x13, B.Still{}, B.Still{}], es, ds, i, j, h)

def open_12(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, [B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x12, [x13, B.Still{}, B.Still{}], ds)) -> {[x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_12(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_13(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_12(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x12, x13, B.Still{}, B.Still{}], ds)) -> {[x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  open_12(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, [B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x12, [x13, B.Still{}, B.Still{}], ds, fl))

def join_11(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x11 == y : B.Cell}, r: {[x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}) -> {[x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(x11, y, [x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)

def open_11(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(Pl.sender(z), [B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x11, [x12, x13, B.Still{}, B.Still{}], ds)) -> {[x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_11(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_12(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_11(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  open_11(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(Pl.sender(z), [B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x11, [x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_10(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {B.Still{} == y : B.Cell}, r: {[x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}) -> {[B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(B.Still{}, y, [x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)

def open_10(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(B.Fixed{}, [Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], B.Still{}, [x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_10(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_11(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_10(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  open_10(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(B.Fixed{}, [Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], B.Still{}, [x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_9(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x9 == y : B.Cell}, r: {[B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}) -> {[x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(x9, y, [B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)

def open_9(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, [B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x9, [B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_9(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_10(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_9(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  open_9(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, [B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x9, [B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_8(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x8 == y : B.Cell}, r: {[x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}) -> {[x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(x8, y, [x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)

def open_8(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(Pl.oven(t, e), [B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x8, [x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_8(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_9(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_8(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  open_8(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(Pl.oven(t, e), [B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x8, [x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_7(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x7 == y : B.Cell}, r: {[x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}) -> {[x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(x7, y, [x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)

def open_7(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(Pl.oven(t, c), [Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x7, [x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_7(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_8(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_7(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  open_7(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(Pl.oven(t, c), [Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x7, [x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_6(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x6 == y : B.Cell}, r: {[x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}) -> {[x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  +j = r
  cons_eq(x6, y, [x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)

def open_6(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, [Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x6, [x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_6(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_7(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_6(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> {[x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}:
  open_6(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, [Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x6, [x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_5(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, gb: GateBits(y), r: {[x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}) -> Sigma<&2, &2, B.Sides, +g5 => {[flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>:
  (+g5, i0) = gb
  +j = r
  +i = i0
  (g5, cons_eq(flips(g5), y, [x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h))

def open_5(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(Pl.under(Pl.gate_five()), [B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], flips(f5), [x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g5 => {[flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_5(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, gate_bits(Pl.gate_five(), y, M.snd(Mo.Sound(Some{Pl.under(Pl.gate_five())}, Some{flips(f5)}), Mo.Sound(Some{Pl.under(Pl.gate_five())}, Some{y}), al)), turned_6(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_5(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g5 => {[flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>:
  open_5(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(Pl.under(Pl.gate_five()), [B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], flips(f5), [x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_4(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, gb: GateBits(y), r: Sigma<&2, &2, B.Sides, +g5 => {[flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}>) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+g4, i0) = gb
  (+g5, j0) = r
  +i = i0
  +j = j0
  (g4, (g5, cons_eq(flips(g4), y, [flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)))

def open_4(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(Pl.under(Pl.gate_four()), [Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], flips(f4), [flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_4(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, gate_bits(Pl.gate_four(), y, M.snd(Mo.Sound(Some{Pl.under(Pl.gate_four())}, Some{flips(f4)}), Mo.Sound(Some{Pl.under(Pl.gate_four())}, Some{y}), al)), turned_5(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_4(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  open_4(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(Pl.under(Pl.gate_four()), [Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], flips(f4), [flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_3(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x3 == y : B.Cell}, r: Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}>>) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+g4, r1) = r
  (+g5, j0) = r1
  +j = j0
  (g4, (g5, cons_eq(x3, y, [flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)))

def open_3(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(Pl.oven(t, d), [Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x3, [flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_3(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_4(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_3(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  open_3(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(Pl.oven(t, d), [Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x3, [flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_2(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x2 == y : B.Cell}, r: Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}>>) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+g4, r1) = r
  (+g5, j0) = r1
  +j = j0
  (g4, (g5, cons_eq(x2, y, [x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)))

def open_2(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(Pl.receiver(s), [Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x2, [x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_2(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_3(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_2(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([Pl.receiver(s), Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x2, x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  open_2(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(Pl.receiver(s), [Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x2, [x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_1(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x1 == y : B.Cell}, r: Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}>>) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x1, x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+g4, r1) = r
  (+g5, j0) = r1
  +j = j0
  (g4, (g5, cons_eq(x1, y, [x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)))

def open_1(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, [Pl.receiver(s), Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x1, [x2, x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x1, x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_1(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_2(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_1(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, Pl.receiver(s), Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x1, x2, x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x1, x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  open_1(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, [Pl.receiver(s), Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x1, [x2, x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

def join_0(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, +y: B.Cell, +es: +List<B.Cell>, +h: {Con{y, es} == ds : +List<B.Cell>}, +i: {x0 == y : B.Cell}, r: Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x1, x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == es : +List<B.Cell>}>>) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x0, x1, x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+g4, r1) = r
  (+g5, j0) = r1
  +j = j0
  (g4, (g5, cons_eq(x0, y, [x1, x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], es, ds, i, j, h)))

def open_0(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, x: Head(Pl.oven(t, a), [B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, Pl.receiver(s), Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x0, [x1, x2, x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x0, x1, x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  (+y, u1) = x
  (+es, u2) = u1
  (h, u3) = u2
  (al, fl) = u3
  join_0(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, y, es, h, al, turned_1(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, es, fl))

def turned_0(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped([Pl.oven(t, a), B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, Pl.receiver(s), Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], [x0, x1, x2, x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds)) -> Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {[x0, x1, x2, x3, flips(g4), flips(g5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}] == ds : +List<B.Cell>}>>:
  open_0(t, a, d, c, e, s, z, x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, head(Pl.oven(t, a), [B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, Pl.receiver(s), Pl.oven(t, d), Pl.under(Pl.gate_four()), Pl.under(Pl.gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, Pl.oven(t, c), Pl.oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, Pl.sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], x0, [x1, x2, x3, flips(f4), flips(f5), x6, x7, x8, x9, B.Still{}, x11, x12, x13, B.Still{}, B.Still{}], ds, fl))

# Other flip bits in the gates, and the same print.
def Turned(+x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => {board(x0, x1, x2, x3, g4, g5, x6, x7, x8, x9, x11, x12, x13) == ds : +List<B.Cell>}>>

def turned(+t: M.Timing, +l: B.Luck, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell, +f4: B.Sides, +f5: B.Sides, +ds: +List<B.Cell>, fl: Mo.Flipped(Pl.of_luck(t, l), board(x0, x1, x2, x3, f4, f5, x6, x7, x8, x9, x11, x12, x13), ds)) -> Turned(x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, ds):
  turned_0(t, Pl.near(l, 0n, Pl.base_a()), Pl.near(l, 3n, Pl.base_d()), Pl.near(l, 7n, Pl.base_c()), Pl.near(l, 8n, Pl.base_e()), Pl.near(l, 2n, Pl.base_two()), Pl.near(l, 11n, Pl.base_link()), x0, x1, x2, x3, x6, x7, x8, x9, x11, x12, x13, f4, f5, ds, fl)
