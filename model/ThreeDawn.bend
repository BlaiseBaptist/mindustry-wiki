import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./ThreeIn.bend as In
import ./ThreeRuns.bend as Th
import ./Timing.bend as T

# The 6x3 print between two ticks, and how the feeds lead from there to what
# ThreeRuns.loop_is starts with. explore/three/gen/dawn.py writes this file.

# ---- The state ----

# A smelter between two ticks.
type Cup is Data:
  Cup{coal: Nat, sand: Nat, made: Nat, prog: U32, turn: Nat, left: Nat}

def c_coal(x: Cup) -> Nat:
  match x:
    case Cup{coal, sand, made, prog, turn, left}:
      coal

def c_sand(x: Cup) -> Nat:
  match x:
    case Cup{coal, sand, made, prog, turn, left}:
      sand

def c_made(x: Cup) -> Nat:
  match x:
    case Cup{coal, sand, made, prog, turn, left}:
      made

def c_prog(x: Cup) -> U32:
  match x:
    case Cup{coal, sand, made, prog, turn, left}:
      prog

def c_turn(x: Cup) -> Nat:
  match x:
    case Cup{coal, sand, made, prog, turn, left}:
      turn

def c_left(x: Cup) -> Nat:
  match x:
    case Cup{coal, sand, made, prog, turn, left}:
      left

def pot(+c: Cup) -> Th.Pot:
  Th.Pot{c_coal(c), c_sand(c), c_made(c), c_prog(c), c_turn(c), c_left(c), False{}, 0n}

# What never changes: see ThreeRuns.Env.
type Fix is Data:
  Fix{t: M.Timing, l: B.Luck, m: Nat, owed: Nat, o: U32, g: U32, v: Nat, u: Nat}

def f_t(x: Fix) -> M.Timing:
  match x:
    case Fix{t, l, m, owed, o, g, v, u}:
      t

def f_l(x: Fix) -> B.Luck:
  match x:
    case Fix{t, l, m, owed, o, g, v, u}:
      l

def f_m(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v, u}:
      m

def f_owed(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v, u}:
      owed

def f_o(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v, u}:
      o

def f_g(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v, u}:
      g

def f_v(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v, u}:
      v

def f_u(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v, u}:
      u

# gc, gs: the credit of the two lines, h0: the work done and not yet sold, todo: the update list.
type Past is Data:
  Past{a: Cup, b: Cup, c: Cup, f1: B.Sides, f2: B.Sides, f7: B.Sides, coal: Th.Strip, sand: Th.Strip, out: Th.Strip, side: Th.Strip, n11: Nat, n12: Nat, l6: Nat, l10: Nat, todo: +List<Nat>, gc: Nat, gs: Nat, h0: Nat, clock: Nat, warm: Bool}

def x_a(x: Past) -> Cup:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      a

def x_b(x: Past) -> Cup:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      b

def x_c(x: Past) -> Cup:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      c

def x_f1(x: Past) -> B.Sides:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      f1

def x_f2(x: Past) -> B.Sides:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      f2

def x_f7(x: Past) -> B.Sides:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      f7

def x_coal(x: Past) -> Th.Strip:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      coal

def x_sand(x: Past) -> Th.Strip:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      sand

def x_out(x: Past) -> Th.Strip:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      out

def x_side(x: Past) -> Th.Strip:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      side

def x_n11(x: Past) -> Nat:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      n11

def x_n12(x: Past) -> Nat:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      n12

def x_l6(x: Past) -> Nat:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      l6

def x_l10(x: Past) -> Nat:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      l10

def x_todo(x: Past) -> +List<Nat>:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      todo

def x_gc(x: Past) -> Nat:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      gc

def x_gs(x: Past) -> Nat:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      gs

def x_h0(x: Past) -> Nat:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      h0

def x_clock(x: Past) -> Nat:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      clock

def x_warm(x: Past) -> Bool:
  match x:
    case Past{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, l6, l10, todo, gc, gs, h0, clock, warm}:
      warm

# The print as the next tick finds it.
def dawn(+x: Past) -> Th.Z:
  Th.Z{pot(x_a(x)), pot(x_b(x)), pot(x_c(x)), x_f1(x), x_f2(x), x_f7(x), x_coal(x), x_sand(x), x_out(x), x_side(x), x_n11(x), x_n12(x), Nil{}, 0n, False{}, x_l6(x), False{}, x_l10(x)}

def tick(+x: Past) -> B.Tick:
  B.tick_of(B.later(x_clock(x)), x_warm(x))

# hc, hs: the credit after the feeds of the tick.
def env(+f: Fix, +x: Past, +hc: Nat, +hs: Nat) -> Th.Env:
  Th.Env{f_t(f), f_l(f), tick(x), f_m(f), f_owed(f), Nat.add(Nat.mul(f_m(f), Th.coal_x(dawn(x))), x_gc(x)), hc, Nat.add(Nat.mul(f_m(f), Th.sand_x(dawn(x))), x_gs(x)), hs, x_h0(x),
    c_prog(x_a(x)), c_prog(x_b(x)), c_prog(x_c(x)), f_o(f), f_g(f), f_v(f), f_u(f), B.rem5(x_clock(x))}

# A smelter in order.
def Ready(+t: M.Timing, +c: Cup) -> Data:
  M.Both(T.Le(c_coal(c), 10n),
    M.Both(T.Le(c_sand(c), 10n),
    Cr.Craft(t, c_left(c), c_prog(c))))

def ready_coal(+t: M.Timing, +c: Cup, all: Ready(t, c)) -> T.Le(c_coal(c), 10n):
  (coal0, (sand0, craft0)) = all
  coal0

def ready_sand(+t: M.Timing, +c: Cup, all: Ready(t, c)) -> T.Le(c_sand(c), 10n):
  (coal0, (sand0, craft0)) = all
  sand0

def ready_craft(+t: M.Timing, +c: Cup, all: Ready(t, c)) -> Cr.Craft(t, c_left(c), c_prog(c)):
  (coal0, (sand0, craft0)) = all
  craft0

# A belt on the way out, see ThreeRuns.Outlet.
def Exit(+k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +top: Nat) -> Data:
  M.Both(St.OneOf(M.Both(T.Le(1n, Dr.many(Th.s_due(s))), T.Le(1n, Dr.rear(Th.s_due(s)))), M.Both({Dr.many(Th.s_due(s)) == 0n : Nat}, {Th.s_low(s) == M.one() : U32})),
    M.Both(T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), held), Nat.add(spare, Nat.mul(k, l))),
    M.Both(St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, {l == 0n : Nat}),
    T.Le(l, top))))

def exit_some(+k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +top: Nat, all: Exit(k, s, l, held, spare, top)) -> St.OneOf(M.Both(T.Le(1n, Dr.many(Th.s_due(s))), T.Le(1n, Dr.rear(Th.s_due(s)))), M.Both({Dr.many(Th.s_due(s)) == 0n : Nat}, {Th.s_low(s) == M.one() : U32})):
  (some0, (time0, (phase0, lag0))) = all
  some0

def exit_time(+k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +top: Nat, all: Exit(k, s, l, held, spare, top)) -> T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), held), Nat.add(spare, Nat.mul(k, l))):
  (some0, (time0, (phase0, lag0))) = all
  time0

def exit_phase(+k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +top: Nat, all: Exit(k, s, l, held, spare, top)) -> St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, {l == 0n : Nat}):
  (some0, (time0, (phase0, lag0))) = all
  phase0

def exit_lag(+k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +top: Nat, all: Exit(k, s, l, held, spare, top)) -> T.Le(l, top):
  (some0, (time0, (phase0, lag0))) = all
  lag0

# Every smelter is on the update list once, and a belt that is not on it is asleep.
def Listed(+x: Past) -> Data:
  M.Both({Or.tally(x_todo(x), 0n) == 1n : Nat},
    M.Both({Or.tally(x_todo(x), 4n) == 1n : Nat},
    M.Both({Or.tally(x_todo(x), 3n) == 1n : Nat},
    M.Both(T.Le(1n, Nat.add(Or.tally(x_todo(x), 8n), Th.nods(Th.s_nap(x_coal(x))))),
    M.Both(T.Le(1n, Nat.add(Or.tally(x_todo(x), 9n), Th.nods(Th.s_nap(x_sand(x))))),
    M.Both(T.Le(1n, Nat.add(Or.tally(x_todo(x), 6n), Th.nods(Th.s_nap(x_out(x))))),
    M.Both(T.Le(1n, Nat.add(Or.tally(x_todo(x), 10n), Th.nods(Th.s_nap(x_side(x))))),
    M.Both(Or.All(~Th.known, x_todo(x)),
    T.Le(Nat.add(M.len(x_todo(x)), Th.dozing(dawn(x))), 11n)))))))))

def listed_has0(+x: Past, all: Listed(x)) -> {Or.tally(x_todo(x), 0n) == 1n : Nat}:
  (has00, (has40, (has30, (in_coal0, (in_sand0, (in_out0, (in_side0, (known0, len0)))))))) = all
  has00

def listed_has4(+x: Past, all: Listed(x)) -> {Or.tally(x_todo(x), 4n) == 1n : Nat}:
  (has00, (has40, (has30, (in_coal0, (in_sand0, (in_out0, (in_side0, (known0, len0)))))))) = all
  has40

def listed_has3(+x: Past, all: Listed(x)) -> {Or.tally(x_todo(x), 3n) == 1n : Nat}:
  (has00, (has40, (has30, (in_coal0, (in_sand0, (in_out0, (in_side0, (known0, len0)))))))) = all
  has30

def listed_in_coal(+x: Past, all: Listed(x)) -> T.Le(1n, Nat.add(Or.tally(x_todo(x), 8n), Th.nods(Th.s_nap(x_coal(x))))):
  (has00, (has40, (has30, (in_coal0, (in_sand0, (in_out0, (in_side0, (known0, len0)))))))) = all
  in_coal0

def listed_in_sand(+x: Past, all: Listed(x)) -> T.Le(1n, Nat.add(Or.tally(x_todo(x), 9n), Th.nods(Th.s_nap(x_sand(x))))):
  (has00, (has40, (has30, (in_coal0, (in_sand0, (in_out0, (in_side0, (known0, len0)))))))) = all
  in_sand0

def listed_in_out(+x: Past, all: Listed(x)) -> T.Le(1n, Nat.add(Or.tally(x_todo(x), 6n), Th.nods(Th.s_nap(x_out(x))))):
  (has00, (has40, (has30, (in_coal0, (in_sand0, (in_out0, (in_side0, (known0, len0)))))))) = all
  in_out0

def listed_in_side(+x: Past, all: Listed(x)) -> T.Le(1n, Nat.add(Or.tally(x_todo(x), 10n), Th.nods(Th.s_nap(x_side(x))))):
  (has00, (has40, (has30, (in_coal0, (in_sand0, (in_out0, (in_side0, (known0, len0)))))))) = all
  in_side0

def listed_known(+x: Past, all: Listed(x)) -> Or.All(~Th.known, x_todo(x)):
  (has00, (has40, (has30, (in_coal0, (in_sand0, (in_out0, (in_side0, (known0, len0)))))))) = all
  known0

def listed_len(+x: Past, all: Listed(x)) -> T.Le(Nat.add(M.len(x_todo(x)), Th.dozing(dawn(x))), 11n):
  (has00, (has40, (has30, (in_coal0, (in_sand0, (in_out0, (in_side0, (known0, len0)))))))) = all
  len0

# All that the print keeps between two ticks.
def Dawn(+f: Fix, +x: Past) -> Data:
  M.Both(Ready(f_t(f), x_a(x)),
    M.Both(Ready(f_t(f), x_b(x)),
    M.Both(Ready(f_t(f), x_c(x)),
    M.Both(Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Coal{}, x_coal(x)),
    M.Both(Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Sand{}, x_sand(x)),
    M.Both(Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Silicon{}, x_out(x)),
    M.Both(Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Silicon{}, x_side(x)),
    M.Both(St.Rest(f_owed(f), Nat.mul(f_m(f), 40n), 40n, 1237n, x_gc(x), Th.coal_x(dawn(x)), Dr.rear(Th.s_due(x_coal(x)))),
    M.Both({Th.s_low(x_coal(x)) == Dr.lowest(Th.s_load(x_coal(x))) : U32},
    M.Both(St.Rest(f_owed(f), Nat.mul(f_m(f), 20n), 20n, 697n, x_gs(x), Th.sand_x(dawn(x)), Dr.rear(Th.s_due(x_sand(x)))),
    M.Both({Th.s_low(x_sand(x)) == Dr.lowest(Th.s_load(x_sand(x))) : U32},
    M.Both(St.OneOf({x_warm(x) == True{} : Bool}, T.Le(Th.coal_x(dawn(x)), 917n)),
    M.Both(Exit(2n, x_out(x), x_l6(x), Nat.mul(36n, Nat.add(c_made(x_a(x)), c_made(x_b(x)))), Nat.add(c_left(x_a(x)), c_left(x_b(x))), B.rem5(x_clock(x))),
    M.Both(Exit(1n, x_side(x), x_l10(x), Nat.mul(34n, c_made(x_c(x))), c_left(x_c(x)), B.rem5(x_clock(x))),
    M.Both(Th.Kept(f_t(f), x_h0(x), 0n, Th.lefts(dawn(x)), Th.silicon(dawn(x))),
    Listed(x))))))))))))))))

def dawn_a(+f: Fix, +x: Past, all: Dawn(f, x)) -> Ready(f_t(f), x_a(x)):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  a0

def dawn_b(+f: Fix, +x: Past, all: Dawn(f, x)) -> Ready(f_t(f), x_b(x)):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  b0

def dawn_c(+f: Fix, +x: Past, all: Dawn(f, x)) -> Ready(f_t(f), x_c(x)):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  c0

def dawn_coal(+f: Fix, +x: Past, all: Dawn(f, x)) -> Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Coal{}, x_coal(x)):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  coal0

def dawn_sand(+f: Fix, +x: Past, all: Dawn(f, x)) -> Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Sand{}, x_sand(x)):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  sand0

def dawn_out(+f: Fix, +x: Past, all: Dawn(f, x)) -> Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Silicon{}, x_out(x)):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  out0

def dawn_side(+f: Fix, +x: Past, all: Dawn(f, x)) -> Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Silicon{}, x_side(x)):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  side0

def dawn_rc(+f: Fix, +x: Past, all: Dawn(f, x)) -> St.Rest(f_owed(f), Nat.mul(f_m(f), 40n), 40n, 1237n, x_gc(x), Th.coal_x(dawn(x)), Dr.rear(Th.s_due(x_coal(x)))):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  rc0

def dawn_lc(+f: Fix, +x: Past, all: Dawn(f, x)) -> {Th.s_low(x_coal(x)) == Dr.lowest(Th.s_load(x_coal(x))) : U32}:
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  lc0

def dawn_rs(+f: Fix, +x: Past, all: Dawn(f, x)) -> St.Rest(f_owed(f), Nat.mul(f_m(f), 20n), 20n, 697n, x_gs(x), Th.sand_x(dawn(x)), Dr.rear(Th.s_due(x_sand(x)))):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  rs0

def dawn_ls(+f: Fix, +x: Past, all: Dawn(f, x)) -> {Th.s_low(x_sand(x)) == Dr.lowest(Th.s_load(x_sand(x))) : U32}:
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  ls0

def dawn_warm(+f: Fix, +x: Past, all: Dawn(f, x)) -> St.OneOf({x_warm(x) == True{} : Bool}, T.Le(Th.coal_x(dawn(x)), 917n)):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  warm0

def dawn_o6(+f: Fix, +x: Past, all: Dawn(f, x)) -> Exit(2n, x_out(x), x_l6(x), Nat.mul(36n, Nat.add(c_made(x_a(x)), c_made(x_b(x)))), Nat.add(c_left(x_a(x)), c_left(x_b(x))), B.rem5(x_clock(x))):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  o60

def dawn_o10(+f: Fix, +x: Past, all: Dawn(f, x)) -> Exit(1n, x_side(x), x_l10(x), Nat.mul(34n, c_made(x_c(x))), c_left(x_c(x)), B.rem5(x_clock(x))):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  o100

def dawn_kept(+f: Fix, +x: Past, all: Dawn(f, x)) -> Th.Kept(f_t(f), x_h0(x), 0n, Th.lefts(dawn(x)), Th.silicon(dawn(x))):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  kept0

def dawn_list(+f: Fix, +x: Past, all: Dawn(f, x)) -> Listed(x):
  (a0, (b0, (c0, (coal0, (sand0, (out0, (side0, (rc0, (lc0, (rs0, (ls0, (warm0, (o60, (o100, (kept0, list0))))))))))))))) = all
  list0

# The belts and the request.
def Firm(+f: Fix) -> Data:
  M.Both(Dr.Speed(f_o(f), f_g(f), 43003360, f_v(f), 5n),
    M.Both(Dr.Wide(f_o(f), f_v(f), 5n, 12n),
    M.Both(Dr.Speed(f_o(f), f_g(f), 18790482, f_u(f), 12n),
    M.Both(Dr.Wide(f_o(f), f_u(f), 12n, 28n),
    M.Both(St.Fits(f_m(f), f_owed(f), 40n, 1237n),
    M.Both(St.Fits(f_m(f), f_owed(f), 20n, 697n),
    T.Le(Nat.add(Nat.mul(7n, f_v(f)), T.val(f_g(f))), T.val(f_o(f)))))))))

def firm_quick(+f: Fix, all: Firm(f)) -> Dr.Speed(f_o(f), f_g(f), 43003360, f_v(f), 5n):
  (quick0, (qwide0, (slow0, (swide0, (coal0, (sand0, seven0)))))) = all
  quick0

def firm_qwide(+f: Fix, all: Firm(f)) -> Dr.Wide(f_o(f), f_v(f), 5n, 12n):
  (quick0, (qwide0, (slow0, (swide0, (coal0, (sand0, seven0)))))) = all
  qwide0

def firm_slow(+f: Fix, all: Firm(f)) -> Dr.Speed(f_o(f), f_g(f), 18790482, f_u(f), 12n):
  (quick0, (qwide0, (slow0, (swide0, (coal0, (sand0, seven0)))))) = all
  slow0

def firm_swide(+f: Fix, all: Firm(f)) -> Dr.Wide(f_o(f), f_u(f), 12n, 28n):
  (quick0, (qwide0, (slow0, (swide0, (coal0, (sand0, seven0)))))) = all
  swide0

def firm_coal(+f: Fix, all: Firm(f)) -> St.Fits(f_m(f), f_owed(f), 40n, 1237n):
  (quick0, (qwide0, (slow0, (swide0, (coal0, (sand0, seven0)))))) = all
  coal0

def firm_sand(+f: Fix, all: Firm(f)) -> St.Fits(f_m(f), f_owed(f), 20n, 697n):
  (quick0, (qwide0, (slow0, (swide0, (coal0, (sand0, seven0)))))) = all
  sand0

def firm_seven(+f: Fix, all: Firm(f)) -> T.Le(Nat.add(Nat.mul(7n, f_v(f)), T.val(f_g(f))), T.val(f_o(f))):
  (quick0, (qwide0, (slow0, (swide0, (coal0, (sand0, seven0)))))) = all
  seven0

# ---- A belt after its feed ----

def in_lane_on(+it: M.Item, +i: Nat, +o: U32, +v: Nat, n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +la: Th.Lane(o, v, 5n, 12n, it, s0), +gr: In.InGrew(it, i, o, v, n, s0, s, woke)) -> Th.Lane(o, v, 5n, 12n, it, s):
  match n:
    case 0n:
      %Equal.sym(Th.Strip, s, s0, M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr)) : Th.Lane(o, v, 5n, 12n, it, _)
      la
    case 1n++m:
      In.innew_lane(it, i, o, v, 1n+m, s0, s, woke, gr)

def in_many_on(+it: M.Item, +i: Nat, +o: U32, +v: Nat, n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(it, i, o, v, n, s0, s, woke)) -> {Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(s0)), n) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Th.Strip, s, s0, M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr)) : {Dr.many(Th.s_due(_)) == Nat.add(Dr.many(Th.s_due(s0)), 0n) : Nat}
      Equal.sym(Nat, Nat.add(Dr.many(Th.s_due(s0)), 0n), Dr.many(Th.s_due(s0)), A.add_zero(Dr.many(Th.s_due(s0))))
    case 1n++m:
      In.innew_many(it, i, o, v, 1n+m, s0, s, woke, gr)

def in_nap_on(+it: M.Item, +i: Nat, +o: U32, +v: Nat, n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(it, i, o, v, n, s0, s, woke)) -> {Nat.add(Th.nods(Th.s_nap(s)), M.ones(woke)) == Th.nods(Th.s_nap(s0)) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Th.Strip, s, s0, M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(Th.nods(Th.s_nap(_)), M.ones(woke)) == Th.nods(Th.s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, False{}, M.snd({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(Th.nods(Th.s_nap(s0)), M.ones(_)) == Th.nods(Th.s_nap(s0)) : Nat}
      A.add_zero(Th.nods(Th.s_nap(s0)))
    case 1n++m:
      %Equal.sym(Nat, Th.s_nap(s), 0n, In.innew_nap(it, i, o, v, 1n+m, s0, s, woke, gr)) : {Nat.add(Th.nods(_), M.ones(woke)) == Th.nods(Th.s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, Nat.is_eq(Th.s_nap(s0), 60n), In.innew_woke(it, i, o, v, 1n+m, s0, s, woke, gr)) : {M.ones(_) == Th.nods(Th.s_nap(s0)) : Nat}
      {==}

def in_same(+it: M.Item, +i: Nat, +o: U32, +v: Nat, n: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(it, i, o, v, n, s0, s, woke)) -> St.OneOf({Dr.rear(Th.s_due(s)) == Dr.rear(Th.s_due(s0)) : Nat}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{Equal.cong(Th.Strip, Nat, w => Dr.rear(Th.s_due(w)), s, s0, M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr))}
    case 1n++m:
      Inr{A.zero_le(m)}

def last_more(+m: Nat, +r: Nat, +r0: Nat, x: St.OneOf(T.Le(r, Nat.add(8n, Nat.mul(5n, 1n+m))), T.Le(r, Nat.add(r0, Nat.mul(5n, 1n+m))))) ->
    St.OneOf(M.Both(T.Le(1n, 1n+m), T.Le(r, Nat.add(8n, Nat.mul(5n, 1n+m)))), T.Le(r, Nat.add(r0, Nat.mul(5n, 1n+m)))):
  match x:
    case Inl{y}:
      Inl{(A.zero_le(m), y)}
    case Inr{y}:
      Inr{y}

def last_rear(n: Nat, +it: M.Item, +i: Nat, +o: U32, +v: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(it, i, o, v, n, s0, s, woke)) ->
    St.OneOf(M.Both(T.Le(1n, n), T.Le(Dr.rear(Th.s_due(s)), Nat.add(8n, Nat.mul(5n, n)))), T.Le(Dr.rear(Th.s_due(s)), Nat.add(Dr.rear(Th.s_due(s0)), Nat.mul(5n, n)))):
  match n:
    case 0n:
      %Equal.sym(Th.Strip, s, s0, M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr)) : St.OneOf(M.Both(T.Le(1n, 0n), T.Le(Dr.rear(Th.s_due(_)), Nat.add(8n, Nat.mul(5n, 0n)))), T.Le(Dr.rear(Th.s_due(_)), Nat.add(Dr.rear(Th.s_due(s0)), Nat.mul(5n, 0n))))
      Inr{A.le_add_r(Dr.rear(Th.s_due(s0)), 0n)}
    case 1n++m:
      last_more(m, Dr.rear(Th.s_due(s)), Dr.rear(Th.s_due(s0)), In.innew_rear(it, i, o, v, 1n+m, s0, s, woke, gr))

def many_most(d: Dr.Due) -> T.Le(Dr.many(d), 3n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def roof_most(d: Dr.Due) -> T.Le(1n+Dr.roof(Dr.many(d), 12n, 5n), 23n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def last_of(+n: Nat, +it: M.Item, +i: Nat, +o: U32, +v: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +la: Th.Lane(o, v, 5n, 12n, it, s0), +gr: In.InGrew(it, i, o, v, n, s0, s, woke)) ->
    St.Last(n, Dr.rear(Th.s_due(s0)), Dr.rear(Th.s_due(s))):
  (A.le_trans(n, Dr.many(Th.s_due(s)), 3n, (%Equal.sym(Nat, Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due(s0)), n), in_many_on(it, i, o, v, n, s0, s, woke, gr)) : T.Le(n, _)
      A.le_add_l(Dr.many(Th.s_due(s0)), n)), many_most(Th.s_due(s))),
    (A.le_trans(Dr.rear(Th.s_due(s)), 1n+Dr.roof(Dr.many(Th.s_due(s)), 12n, 5n), 23n, Th.lane_tall(o, v, 5n, 12n, it, s, in_lane_on(it, i, o, v, n, s0, s, woke, la, gr)), roof_most(Th.s_due(s))),
      last_rear(n, it, i, o, v, s0, s, woke, gr)))

def not_less(+x: Nat, -G: Type, +h: T.Le(1n+x, x)) -> G:
  Empty.absurd(G, A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{0n}}], [x], (h, Unit{}), {==})))

def none_low(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Th.Strip, +ah: Nat, +la: Th.Lane(o, v, c, j, it, s), +in: T.Le(1n, Nat.add(ah, Th.nods(Th.s_nap(s)))), x: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, {Th.s_nap(s) == 0n : Nat})) ->
    St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ah)):
  match x:
    case Inl{e}:
      Inl{e}
    case Inr{+e}:
      Inr{(%A.add_zero(ah) : T.Le(1n, _)
        (%e : T.Le(1n, Nat.add(ah, Th.nods(_)))
          in))}

# A belt that holds an item is on the list.
def waits(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Th.Strip, +ah: Nat, +la: Th.Lane(o, v, c, j, it, s), +in: T.Le(1n, Nat.add(ah, Th.nods(Th.s_nap(s))))) ->
    St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ah)):
  none_low(o, v, c, j, it, s, ah, la, in, Th.lane_nap(o, v, c, j, it, s, la))

def same_low(n: Nat, +it: M.Item, +i: Nat, +o: U32, +v: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(it, i, o, v, n, s0, s, woke), +lo: {Th.s_low(s0) == Dr.lowest(Th.s_load(s0)) : U32}, +no: {Dr.many(Th.s_due(s)) == 0n : Nat}) ->
    {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}:
  match n:
    case 0n:
      %Equal.sym(Th.Strip, s, s0, M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr)) : {Th.s_low(_) == Dr.lowest(Th.s_load(_)) : U32}
      lo
    case 1n++m:
      Empty.absurd({Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}, A.succ_zero(Nat.add(Dr.many(Th.s_due(s0)), m),
        Equal.trans(Nat, 1n+Nat.add(Dr.many(Th.s_due(s0)), m), Nat.add(Dr.many(Th.s_due(s0)), 1n+m), 0n, Equal.sym(Nat, Nat.add(Dr.many(Th.s_due(s0)), 1n+m), 1n+Nat.add(Dr.many(Th.s_due(s0)), m), A.add_succ(Dr.many(Th.s_due(s0)), m)),
          Equal.trans(Nat, Nat.add(Dr.many(Th.s_due(s0)), 1n+m), Dr.many(Th.s_due(s)), 0n, Equal.sym(Nat, Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due(s0)), 1n+m), In.innew_many(it, i, o, v, 1n+m, s0, s, woke, gr)), no))))

# With no item on the belt there is no deadline to wait for.
def going_empty(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +e: Nat, +no: {e == 0n : Nat}, x: St.Going(m, owed, q, p, full, a, h, y, 8n, e)) -> St.Going(m, owed, q, p, full, a, h, y, 7n, e):
  (b, op) = x
  (+r, s) = op
  (le, safe) = s
  (b, (r, ((%Equal.sym(Nat, e, 0n, no) : T.Le(_, Nat.add(7n, r))
    A.zero_le(Nat.add(7n, r))), safe)))

def drawing(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip, +ahead: Nat, +g: St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, 8n, Dr.rear(Th.s_due(s))),
  low: {Dr.many(Th.s_due(s)) == 0n : Nat} -> {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}, x: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ahead))) -> Th.Drawing(e, p, full, a, h, y, s, ahead):
  match x:
    case Inl{+no}:
      Inl{(going_empty(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, Dr.rear(Th.s_due(s)), Th.none_rear(Th.s_due(s), no), g), low(no))}
    case Inr{w}:
      Inr{(g, w)}


# ---- Coal ----

def coal_shut(k: Nat, +o: U32, +v: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(M.Coal{}, 8n, o, v, k, s0, s, woke), x: St.OneOf(T.Le(8n, Dr.rear(Th.s_due(s0))), T.Le(1n+Arr.room(Th.s_load(s)), Arr.room(Th.s_load(s0))))) ->
    T.Le(1n, k) | T.Le(8n, Dr.rear(Th.s_due(s0))):
  match k x:
    case 0n Inl{y}:
      Inr{y}
    case 0n Inr{y}:
      not_less(Arr.room(Th.s_load(s0)), T.Le(1n, 0n) | T.Le(8n, Dr.rear(Th.s_due(s0))), (%M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr) : T.Le(1n+Arr.room(Th.s_load(_)), Arr.room(Th.s_load(s0)))
        y))
    case 1n++m y:
      Inl{A.zero_le(m)}

def coal_going(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k: Nat, +s: Th.Strip, +woke: Bool, +h: Nat, +fm: Firm(f), +dn: Dawn(f, x), +gr: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k, x_coal(x), s, woke),
  came: Arr.Arrival(x_gc(x), f_owed(f), Nat.mul(f_m(f), 40n), k, h, In.CoalShut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s)))) ->
    St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), 40n), 40n, 1237n, Nat.add(Nat.mul(f_m(f), Th.coal_x(dawn(x))), x_gc(x)), h, Nat.add(Th.coal_x(dawn(x)), Nat.mul(k, 40n)), 8n, Dr.rear(Th.s_due(s))):
  St.line_fed(f_m(f), f_owed(f), 40n, 1237n, x_gc(x), Th.coal_x(dawn(x)), Dr.rear(Th.s_due(x_coal(x))), k, h, Dr.rear(Th.s_due(s)), In.CoalShut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s)),
    firm_coal(f, fm), dawn_rc(f, x, dn), came, last_of(k, M.Coal{}, 8n, f_o(f), f_v(f), x_coal(x), s, woke, dawn_coal(f, x, dn), gr), y => coal_shut(k, f_o(f), f_v(f), x_coal(x), s, woke, gr, y))

# k items more are 40 k steps of work more.
def coal_more(+a: Nat, +b: Nat, +c: Nat, +n: Nat, +l: Nat, +k: Nat, +n2: Nat, +is0: {n2 == Nat.add(n, k) : Nat}) ->
    {Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, c, n)), l), Nat.mul(k, 40n)) == Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, c, n2)), l), 0n) : Nat}:
  %Equal.sym(Nat, n2, Nat.add(n, k), is0) : {Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, c, n)), l), Nat.mul(k, 40n)) == Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, c, _)), l), 0n) : Nat}
  %A.mul_comm(40n, k) : {Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, c, n)), l), _) == Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, c, Nat.add(n, k))), l), 0n) : Nat}
  A.le_antisym(Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, c, n)), l), Nat.mul(40n, k)), Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, c, Nat.add(n, k))), l), 0n),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, T.Times{40n, T.V{5n}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}, T.V{4n}}, T.K{0n}}}, [], [a, b, c, n, l, k], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}, T.V{4n}}, T.K{0n}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, T.Times{40n, T.V{5n}}}}, [], [a, b, c, n, l, k], Unit{}, {==}))

# ---- Sand ----

def sand_shut(k: Nat, +o: U32, +v: Nat, +s0: Th.Strip, +s: Th.Strip, +woke: Bool, +gr: In.InGrew(M.Sand{}, 9n, o, v, k, s0, s, woke), x: St.OneOf(T.Le(8n, Dr.rear(Th.s_due(s0))), T.Le(1n+Arr.room(Th.s_load(s)), Arr.room(Th.s_load(s0))))) ->
    T.Le(1n, k) | T.Le(8n, Dr.rear(Th.s_due(s0))):
  match k x:
    case 0n Inl{y}:
      Inr{y}
    case 0n Inr{y}:
      not_less(Arr.room(Th.s_load(s0)), T.Le(1n, 0n) | T.Le(8n, Dr.rear(Th.s_due(s0))), (%M.fst({s == s0 : Th.Strip}, {woke == False{} : Bool}, gr) : T.Le(1n+Arr.room(Th.s_load(_)), Arr.room(Th.s_load(s0)))
        y))
    case 1n++m y:
      Inl{A.zero_le(m)}

def sand_going(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k: Nat, +s: Th.Strip, +woke: Bool, +h: Nat, +fm: Firm(f), +dn: Dawn(f, x), +gr: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k, x_sand(x), s, woke),
  came: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k, h, In.SandShut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s)))) ->
    St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), 20n), 20n, 697n, Nat.add(Nat.mul(f_m(f), Th.sand_x(dawn(x))), x_gs(x)), h, Nat.add(Th.sand_x(dawn(x)), Nat.mul(k, 20n)), 8n, Dr.rear(Th.s_due(s))):
  St.line_fed(f_m(f), f_owed(f), 20n, 697n, x_gs(x), Th.sand_x(dawn(x)), Dr.rear(Th.s_due(x_sand(x))), k, h, Dr.rear(Th.s_due(s)), In.SandShut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s)),
    firm_sand(f, fm), dawn_rs(f, x, dn), came, last_of(k, M.Sand{}, 9n, f_o(f), f_v(f), x_sand(x), s, woke, dawn_sand(f, x, dn), gr), y => sand_shut(k, f_o(f), f_v(f), x_sand(x), s, woke, gr, y))

# k items more are 20 k steps of work more.
def sand_more(+a: Nat, +b: Nat, +c: Nat, +n: Nat, +l: Nat, +k: Nat, +n2: Nat, +is0: {n2 == Nat.add(n, k) : Nat}) ->
    {Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, c, n)), l), Nat.mul(k, 20n)) == Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, c, n2)), l), 0n) : Nat}:
  %Equal.sym(Nat, n2, Nat.add(n, k), is0) : {Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, c, n)), l), Nat.mul(k, 20n)) == Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, c, _)), l), 0n) : Nat}
  %A.mul_comm(20n, k) : {Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, c, n)), l), _) == Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, c, Nat.add(n, k))), l), 0n) : Nat}
  A.le_antisym(Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, c, n)), l), Nat.mul(20n, k)), Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, c, Nat.add(n, k))), l), 0n),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, T.Times{20n, T.V{5n}}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}, T.V{4n}}, T.K{0n}}}, [], [a, b, c, n, l, k], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}, T.V{4n}}, T.K{0n}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, T.Times{20n, T.V{5n}}}}, [], [a, b, c, n, l, k], Unit{}, {==}))


# ---- The update list after the feeds ----

def pot_ready(+t: M.Timing, +c: Cup, +r: Ready(t, c)) -> Th.PotOk(t, c_prog(c), pot(c)):
  (ready_coal(t, c, r), (ready_sand(t, c, r), (ready_craft(t, c, r), ({==}, {==}))))

def tally_2(+w8: Bool, +w9: Bool, +xs: +List<Nat>, +i: Nat, +n8: {Or.one(8n, i) == 0n : Nat}, +n9: {Or.one(9n, i) == 0n : Nat}) -> {Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i) == Or.tally(xs, i) : Nat}:
  Equal.trans(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), Or.tally(M.wake(w8, 8n, xs), i), Or.tally(xs, i), Th.wake_same(w9, M.wake(w8, 8n, xs), 9n, i, n9), Th.wake_same(w8, xs, 8n, i, n8))

def tally_8(+w8: Bool, +w9: Bool, +xs: +List<Nat>) -> {Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), 8n) == Nat.add(Or.tally(xs, 8n), M.ones(w8)) : Nat}:
  Equal.trans(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), 8n), Or.tally(M.wake(w8, 8n, xs), 8n), Nat.add(Or.tally(xs, 8n), M.ones(w8)), Th.wake_same(w9, M.wake(w8, 8n, xs), 9n, 8n, {==}), Th.wake_more(w8, xs, 8n, {==}))

def tally_9(+w8: Bool, +w9: Bool, +xs: +List<Nat>) -> {Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), 9n) == Nat.add(Or.tally(xs, 9n), M.ones(w9)) : Nat}:
  Equal.trans(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), 9n), Nat.add(Or.tally(M.wake(w8, 8n, xs), 9n), M.ones(w9)), Nat.add(Or.tally(xs, 9n), M.ones(w9)), Th.wake_more(w9, M.wake(w8, 8n, xs), 9n, {==}),
    Equal.cong(Nat, Nat, n => Nat.add(n, M.ones(w9)), Or.tally(M.wake(w8, 8n, xs), 9n), Or.tally(xs, 9n), Th.wake_same(w8, xs, 8n, 9n, {==})))

def len_2(+w8: Bool, +w9: Bool, +xs: +List<Nat>) -> {M.len(M.wake(w9, 9n, M.wake(w8, 8n, xs))) == Nat.add(Nat.add(M.len(xs), M.ones(w8)), M.ones(w9)) : Nat}:
  Equal.trans(Nat, M.len(M.wake(w9, 9n, M.wake(w8, 8n, xs))), Nat.add(M.len(M.wake(w8, 8n, xs)), M.ones(w9)), Nat.add(Nat.add(M.len(xs), M.ones(w8)), M.ones(w9)), Th.wake_len(w9, M.wake(w8, 8n, xs), 9n),
    Equal.cong(Nat, Nat, n => Nat.add(n, M.ones(w9)), M.len(M.wake(w8, 8n, xs)), Nat.add(M.len(xs), M.ones(w8)), Th.wake_len(w8, xs, 8n)))

# A belt that got on the list by the feed is awake.
def in_moved(+a: Nat, +n: Nat, +w: Nat, +n0: Nat, +b: Nat, +ea: {b == Nat.add(a, w) : Nat}, +en: {Nat.add(n, w) == n0 : Nat}, +in: T.Le(1n, Nat.add(a, n0))) -> T.Le(1n, Nat.add(b, n)):
  T.lin(T.Claim{T.K{1n}, T.Plus{T.V{4n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{3n}}}], [a, n, w, n0, b],
    (A.le_of_eq(Nat.add(a, w), b, Equal.sym(Nat, b, Nat.add(a, w), ea)), (A.le_of_eq(n0, Nat.add(n, w), Equal.sym(Nat, Nat.add(n, w), n0, en)), (in, Unit{}))), {==})

def len_moved(+len: Nat, +l0: Nat, +a: Nat, +a0: Nat, +wa: Nat, +b: Nat, +b0: Nat, +wb: Nat, +r: Nat, +el: {len == Nat.add(Nat.add(l0, wa), wb) : Nat}, +ea: {Nat.add(a, wa) == a0 : Nat}, +eb: {Nat.add(b, wb) == b0 : Nat},
  +le: T.Le(Nat.add(l0, Nat.add(a0, Nat.add(b0, r))), 11n)) -> T.Le(Nat.add(len, Nat.add(a, Nat.add(b, r))), 11n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{8n}}}}, T.K{11n}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.V{7n}}}, T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.V{3n}}, T.Claim{T.Plus{T.V{5n}, T.V{7n}}, T.V{6n}},
      T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.Plus{T.V{6n}, T.V{8n}}}}, T.K{11n}}], [len, l0, a, a0, wa, b, b0, wb, r],
    (A.le_of_eq(len, Nat.add(Nat.add(l0, wa), wb), el), (A.le_of_eq(Nat.add(a, wa), a0, ea), (A.le_of_eq(Nat.add(b, wb), b0, eb), (le, Unit{})))), {==})

def fuel_60(+len: Nat, +z: Nat, +le: T.Le(Nat.add(len, z), 11n)) -> T.Le(Nat.add(z, Nat.mul(2n, len)), 60n):
  T.lin(T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{60n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}], [len, z], (le, (le, Unit{})), {==})

def two_has(+w8: Bool, +w9: Bool, +xs: +List<Nat>, +i: Nat, +n8: {Or.one(8n, i) == 0n : Nat}, +n9: {Or.one(9n, i) == 0n : Nat}, +is0: {Or.tally(xs, i) == 1n : Nat}) -> {Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), 0n) == 1n : Nat}:
  %Equal.sym(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), Or.tally(xs, i), tally_2(w8, w9, xs, i, n8, n9)) : {Nat.add(_, 0n) == 1n : Nat}
  %Equal.sym(Nat, Or.tally(xs, i), 1n, is0) : {Nat.add(_, 0n) == 1n : Nat}
  {==}

def two_in(+w8: Bool, +w9: Bool, +xs: +List<Nat>, +i: Nat, +n: Nat, +n8: {Or.one(8n, i) == 0n : Nat}, +n9: {Or.one(9n, i) == 0n : Nat}, +in: T.Le(1n, Nat.add(Or.tally(xs, i), n))) -> T.Le(1n, Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), n)):
  %Equal.sym(Nat, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, xs)), i), Or.tally(xs, i), tally_2(w8, w9, xs, i, n8, n9)) : T.Le(1n, Nat.add(_, n))
  in

def two_has0(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> {Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 0n), 0n) == 1n : Nat}:
  two_has(w8, w9, x_todo(x), 0n, {==}, {==}, listed_has0(x, dawn_list(f, x, dn)))

def two_has4(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> {Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 4n), 0n) == 1n : Nat}:
  two_has(w8, w9, x_todo(x), 4n, {==}, {==}, listed_has4(x, dawn_list(f, x, dn)))

def two_has3(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> {Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 3n), 0n) == 1n : Nat}:
  two_has(w8, w9, x_todo(x), 3n, {==}, {==}, listed_has3(x, dawn_list(f, x, dn)))

def two_in_coal(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> T.Le(1n, Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 8n), Th.nods(Th.s_nap(s8)))):
  in_moved(Or.tally(x_todo(x), 8n), Th.nods(Th.s_nap(s8)), M.ones(w8), Th.nods(Th.s_nap(x_coal(x))), Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 8n), tally_8(w8, w9, x_todo(x)), in_nap_on(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8, g8), listed_in_coal(x, dawn_list(f, x, dn)))

def two_in_sand(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> T.Le(1n, Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 9n), Th.nods(Th.s_nap(s9)))):
  in_moved(Or.tally(x_todo(x), 9n), Th.nods(Th.s_nap(s9)), M.ones(w9), Th.nods(Th.s_nap(x_sand(x))), Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 9n), tally_9(w8, w9, x_todo(x)), in_nap_on(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9, g9), listed_in_sand(x, dawn_list(f, x, dn)))

def two_in_out(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> T.Le(1n, Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 6n), Th.nods(Th.s_nap(x_out(x))))):
  two_in(w8, w9, x_todo(x), 6n, Th.nods(Th.s_nap(x_out(x))), {==}, {==}, listed_in_out(x, dawn_list(f, x, dn)))

def two_in_side(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> T.Le(1n, Nat.add(Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 10n), Th.nods(Th.s_nap(x_side(x))))):
  two_in(w8, w9, x_todo(x), 10n, Th.nods(Th.s_nap(x_side(x))), {==}, {==}, listed_in_side(x, dawn_list(f, x, dn)))

def two_len(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> T.Le(Nat.add(M.len(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x)))), Th.dozing(In.with_sand(In.with_coal(dawn(x), s8), s9))), 11n):
  len_moved(M.len(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x)))), M.len(x_todo(x)), Th.nods(Th.s_nap(s8)), Th.nods(Th.s_nap(x_coal(x))), M.ones(w8), Th.nods(Th.s_nap(s9)), Th.nods(Th.s_nap(x_sand(x))), M.ones(w9), Nat.add(Th.nods(Th.s_nap(x_out(x))), Nat.add(Th.nods(Th.s_nap(x_side(x))), Nat.add(Th.nods(x_n11(x)), Th.nods(x_n12(x))))), len_2(w8, w9, x_todo(x)), in_nap_on(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8, g8), in_nap_on(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9, g9), listed_len(x, dawn_list(f, x, dn)))

def two_ord(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> Th.Ord(60n, In.with_sand(In.with_coal(dawn(x), s8), s9), M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x)))):
  ({==}, (two_has0(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9), ({==}, (two_has4(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9), ({==}, (two_has3(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9), (two_in_coal(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9), (two_in_sand(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9), (two_in_out(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9), (two_in_side(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9), (Th.wake_all(w9, M.wake(w8, 8n, x_todo(x)), 9n, Th.wake_all(w8, x_todo(x), 8n, listed_known(x, dawn_list(f, x, dn)), {==}), {==}), (Unit{}, (two_len(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9), fuel_60(M.len(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x)))), Th.dozing(In.with_sand(In.with_coal(dawn(x), s8), s9)), two_len(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9)))))))))))))))

# ---- The other facts ----

def timer_dawn(fire: Bool, +made: Nat, +v: Bool, +rear: Nat) -> Th.Timer(fire, False{}, made, v, rear):
  match fire:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def phase_dawn(+l: Nat, +many: Nat, +ahead: Nat, x: St.OneOf({many == 0n : Nat}, {l == 0n : Nat}), y: St.OneOf({many == 0n : Nat}, T.Le(1n, ahead))) -> Th.Phase(False{}, l, many, ahead):
  match x y:
    case Inl{a} b:
      Inl{a}
    case Inr{a} Inl{b}:
      Inl{b}
    case Inr{a} Inr{b}:
      Inr{(a, b)}

def exit_more(+k: Nat, +r: Nat, +held: Nat, +spare: Nat, +l: Nat, +h: T.Le(Nat.add(r, held), Nat.add(spare, l))) -> T.Le(Nat.add(r, Nat.add(held, Nat.mul(k, 0n))), Nat.add(Nat.add(spare, 0n), l)):
  %Equal.sym(Nat, Nat.mul(k, 0n), 0n, A.mul_zero(k)) : T.Le(Nat.add(r, Nat.add(held, _)), Nat.add(Nat.add(spare, 0n), l))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [r, held, spare, l], (h, Unit{}), {==})

def exit_dawn(+e: Th.Env, +k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +ahead: Nat, +x: Exit(k, s, l, held, spare, Th.e_lag(e)), y: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ahead))) ->
    Th.Outlet(e, k, s, False{}, l, held, Nat.add(spare, 0n), ahead):
  (exit_some(k, s, l, held, spare, Th.e_lag(e), x), (exit_more(k, Nat.mul(k, Dr.rear(Th.s_due(s))), held, spare, Nat.mul(k, l), exit_time(k, s, l, held, spare, Th.e_lag(e), x)),
    (phase_dawn(l, Dr.many(Th.s_due(s)), ahead, exit_phase(k, s, l, held, spare, Th.e_lag(e), x), y), exit_lag(k, s, l, held, spare, Th.e_lag(e), x))))

def warm_least(+x: Nat, +j: Nat, +y: Nat, +few: T.Le(j, 120n), +is0: {Nat.add(x, j) == Nat.add(y, 0n) : Nat}, +w: T.Le(x, 917n)) -> T.Le(y, 1037n):
  +e = {(%A.add_zero(y) : {Nat.add(x, j) == _ : Nat}
    is0) : {Nat.add(x, j) == y : Nat}}
  %e : T.Le(_, 1037n)
  A.add_le_add(x, 917n, j, 120n, w, few)

def warm_dawn(-W: Data, +x: Nat, +k: Nat, +y: Nat, +few: T.Le(k, 3n), +is0: {Nat.add(x, Nat.mul(k, 40n)) == Nat.add(y, 0n) : Nat}, h: St.OneOf(W, T.Le(x, 917n))) -> St.OneOf(W, T.Le(y, 1037n)):
  match h:
    case Inl{w}:
      Inl{w}
    case Inr{w}:
      Inr{warm_least(x, Nat.mul(k, 40n), y, A.mul_le_mul_r(k, 3n, 40n, few), is0, w)}

def two_draw_coal(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9), +fm: Firm(f), came: Arr.Arrival(x_gc(x), f_owed(f), Nat.mul(f_m(f), 40n), k8, hc, In.CoalShut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s8)))) -> Th.Drawing(env(f, x, hc, hs), 40n, 1237n, Th.e_ac(env(f, x, hc, hs)), hc, Nat.add(Th.coal_x(In.with_sand(In.with_coal(dawn(x), s8), s9)), Th.works(In.with_sand(In.with_coal(dawn(x), s8), s9))), s8, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 8n)):
  drawing(env(f, x, hc, hs), 40n, 1237n, Th.e_ac(env(f, x, hc, hs)), hc, Nat.add(Th.coal_x(In.with_sand(In.with_coal(dawn(x), s8), s9)), Th.works(In.with_sand(In.with_coal(dawn(x), s8), s9))), s8, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 8n),
    (%coal_more(c_coal(x_a(x)), c_coal(x_b(x)), c_coal(x_c(x)), Dr.many(Th.s_due(x_coal(x))), Th.lefts(dawn(x)), k8, Dr.many(Th.s_due(s8)), in_many_on(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8, g8)) : St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), 40n), 40n, 1237n, Nat.add(Nat.mul(f_m(f), Th.coal_x(dawn(x))), x_gc(x)), hc, _, 8n, Dr.rear(Th.s_due(s8)))
      coal_going(f, x, hc, hs, k8, s8, w8, hc, fm, dn, g8, came)),
    no => same_low(k8, M.Coal{}, 8n, f_o(f), f_v(f), x_coal(x), s8, w8, g8, dawn_lc(f, x, dn), no),
    waits(f_o(f), f_v(f), 5n, 12n, M.Coal{}, s8, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 8n), in_lane_on(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8, dawn_coal(f, x, dn), g8), two_in_coal(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9)))

def two_draw_sand(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9), +fm: Firm(f), came: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k9, hs, In.SandShut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s9)))) -> Th.Drawing(env(f, x, hc, hs), 20n, 697n, Th.e_as_(env(f, x, hc, hs)), hs, Nat.add(Th.sand_x(In.with_sand(In.with_coal(dawn(x), s8), s9)), Th.works(In.with_sand(In.with_coal(dawn(x), s8), s9))), s9, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 9n)):
  drawing(env(f, x, hc, hs), 20n, 697n, Th.e_as_(env(f, x, hc, hs)), hs, Nat.add(Th.sand_x(In.with_sand(In.with_coal(dawn(x), s8), s9)), Th.works(In.with_sand(In.with_coal(dawn(x), s8), s9))), s9, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 9n),
    (%sand_more(c_sand(x_a(x)), c_sand(x_b(x)), c_sand(x_c(x)), Dr.many(Th.s_due(x_sand(x))), Th.lefts(dawn(x)), k9, Dr.many(Th.s_due(s9)), in_many_on(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9, g9)) : St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), 20n), 20n, 697n, Nat.add(Nat.mul(f_m(f), Th.sand_x(dawn(x))), x_gs(x)), hs, _, 8n, Dr.rear(Th.s_due(s9)))
      sand_going(f, x, hc, hs, k9, s9, w9, hs, fm, dn, g9, came)),
    no => same_low(k9, M.Sand{}, 9n, f_o(f), f_v(f), x_sand(x), s9, w9, g9, dawn_ls(f, x, dn), no),
    waits(f_o(f), f_v(f), 5n, 12n, M.Sand{}, s9, Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 9n), in_lane_on(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9, dawn_sand(f, x, dn), g9), two_in_sand(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9)))

def two_out(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> Th.Outlet(env(f, x, hc, hs), 2n, x_out(x), False{}, x_l6(x), Nat.mul(36n, Nat.add(c_made(x_a(x)), c_made(x_b(x)))), Nat.add(Nat.add(c_left(x_a(x)), c_left(x_b(x))), 0n), Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 6n)):
  exit_dawn(env(f, x, hc, hs), 2n, x_out(x), x_l6(x), Nat.mul(36n, Nat.add(c_made(x_a(x)), c_made(x_b(x)))), Nat.add(c_left(x_a(x)), c_left(x_b(x))), Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 6n), dawn_o6(f, x, dn), waits(f_o(f), f_v(f), 5n, 12n, M.Silicon{}, x_out(x), Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 6n), dawn_out(f, x, dn), two_in_out(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9)))

def two_side(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> Th.Outlet(env(f, x, hc, hs), 1n, x_side(x), False{}, x_l10(x), Nat.mul(34n, c_made(x_c(x))), Nat.add(c_left(x_c(x)), 0n), Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 10n)):
  exit_dawn(env(f, x, hc, hs), 1n, x_side(x), x_l10(x), Nat.mul(34n, c_made(x_c(x))), c_left(x_c(x)), Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 10n), dawn_o10(f, x, dn), waits(f_o(f), f_u(f), 12n, 28n, M.Silicon{}, x_side(x), Or.tally(M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x))), 10n), dawn_side(f, x, dn), two_in_side(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9)))

def two_warm(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9)) -> St.OneOf({B.warm_of(tick(x)) == True{} : Bool}, T.Le(Th.coal_x(In.with_sand(In.with_coal(dawn(x), s8), s9)), 1037n)):
  warm_dawn({x_warm(x) == True{} : Bool}, Th.coal_x(dawn(x)), k8, Th.coal_x(In.with_sand(In.with_coal(dawn(x), s8), s9)), M.fst(T.Le(k8, 3n), M.Both(T.Le(Dr.rear(Th.s_due(s8)), 23n), St.OneOf(M.Both(T.Le(1n, k8), T.Le(Dr.rear(Th.s_due(s8)), Nat.add(8n, Nat.mul(5n, k8)))), T.Le(Dr.rear(Th.s_due(s8)), Nat.add(Dr.rear(Th.s_due(x_coal(x))), Nat.mul(5n, k8))))), last_of(k8, M.Coal{}, 8n, f_o(f), f_v(f), x_coal(x), s8, w8, dawn_coal(f, x, dn), g8)), coal_more(c_coal(x_a(x)), c_coal(x_b(x)), c_coal(x_c(x)), Dr.many(Th.s_due(x_coal(x))), Th.lefts(dawn(x)), k8, Dr.many(Th.s_due(s8)), in_many_on(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8, g8)), dawn_warm(f, x, dn))

# After both feeds the tick can start.
def fed_facts(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Dawn(f, x), +g8: In.InGrew(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8), +g9: In.InGrew(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9), +fm: Firm(f), cc: Arr.Arrival(x_gc(x), f_owed(f), Nat.mul(f_m(f), 40n), k8, hc, In.CoalShut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s8))), cs: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k9, hs, In.SandShut(In.Dock{env(f, x, hc, hs), dawn(x), x_todo(x)}, Th.s_load(s9)))) -> Th.Facts(env(f, x, hc, hs), 60n, In.with_sand(In.with_coal(dawn(x), s8), s9), M.wake(w9, 9n, M.wake(w8, 8n, x_todo(x)))):
  (pot_ready(f_t(f), x_a(x), dawn_a(f, x, dn)),
    (pot_ready(f_t(f), x_b(x), dawn_b(f, x, dn)),
    (pot_ready(f_t(f), x_c(x), dawn_c(f, x, dn)),
    (Inl{{==}},
    (two_warm(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9),
    (in_lane_on(M.Coal{}, 8n, f_o(f), f_v(f), k8, x_coal(x), s8, w8, dawn_coal(f, x, dn), g8),
    (in_lane_on(M.Sand{}, 9n, f_o(f), f_v(f), k9, x_sand(x), s9, w9, dawn_sand(f, x, dn), g9),
    (dawn_out(f, x, dn),
    (dawn_side(f, x, dn),
    (two_draw_coal(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9, fm, cc),
    (two_draw_sand(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9, fm, cs),
    (two_out(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9),
    (two_side(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9),
    (timer_dawn(B.fire_of(tick(x)), c_made(x_a(x)), False{}, Dr.rear(Th.s_due(x_out(x)))),
    (timer_dawn(B.fire_of(tick(x)), c_made(x_b(x)), False{}, Dr.rear(Th.s_due(x_out(x)))),
    (timer_dawn(B.fire_of(tick(x)), c_made(x_c(x)), False{}, Dr.rear(Th.s_due(x_side(x)))),
    (dawn_kept(f, x, dn),
    two_ord(f, x, hc, hs, k8, s8, w8, k9, s9, w9, dn, g8, g9))))))))))))))))))

def rem_most(n: Nat) -> T.Le(B.rem5(n), 4n):
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n+p:
      rem_most(p)

# The fields of e are variables here, so that no speed is counted out.
def speed_at(+e1: U32, +o: U32, +e2: U32, +g: U32, +s: U32, +e3: Nat, +v: Nat, +c: Nat, +x: {o == e1 : U32}, +y: {g == e2 : U32}, +z: {v == e3 : Nat}, h: Dr.Speed(o, g, s, v, c)) -> Dr.Speed(e1, e2, s, e3, c):
  %x : Dr.Speed(_, e2, s, e3, c)
  %y : Dr.Speed(o, _, s, e3, c)
  %z : Dr.Speed(o, g, s, _, c)
  h

def wide_at(+e1: U32, +o: U32, +e3: Nat, +v: Nat, +c: Nat, +j: Nat, +x: {o == e1 : U32}, +z: {v == e3 : Nat}, h: Dr.Wide(o, v, c, j)) -> Dr.Wide(e1, e3, c, j):
  %x : Dr.Wide(_, e3, c, j)
  %z : Dr.Wide(o, _, c, j)
  h

def fits_at(+e1: Nat, +m: Nat, +e2: Nat, +w: Nat, +p: Nat, +full: Nat, +x: {m == e1 : Nat}, +y: {w == e2 : Nat}, h: St.Fits(m, w, p, full)) -> St.Fits(e1, e2, p, full):
  %x : St.Fits(_, e2, p, full)
  %y : St.Fits(m, _, p, full)
  h

def gear_at(+e: Th.Env, +f: Fix, +o: {f_o(f) == Th.e_o(e) : U32}, +g: {f_g(f) == Th.e_g(e) : U32}, +v: {f_v(f) == Th.e_v(e) : Nat}, +u: {f_u(f) == Th.e_u(e) : Nat}, +m: {f_m(f) == Th.e_m(e) : Nat}, +w: {f_owed(f) == Th.e_owed(e) : Nat},
  +lag: T.Le(Th.e_lag(e), 4n), +fm: Firm(f)) -> Th.Gear(e):
  (speed_at(Th.e_o(e), f_o(f), Th.e_g(e), f_g(f), 43003360, Th.e_v(e), f_v(f), 5n, o, g, v, firm_quick(f, fm)), (wide_at(Th.e_o(e), f_o(f), Th.e_v(e), f_v(f), 5n, 12n, o, v, firm_qwide(f, fm)),
    (speed_at(Th.e_o(e), f_o(f), Th.e_g(e), f_g(f), 18790482, Th.e_u(e), f_u(f), 12n, o, g, u, firm_slow(f, fm)), (wide_at(Th.e_o(e), f_o(f), Th.e_u(e), f_u(f), 12n, 28n, o, u, firm_swide(f, fm)),
      (lag, (fits_at(Th.e_m(e), f_m(f), Th.e_owed(e), f_owed(f), 40n, 1237n, m, w, firm_coal(f, fm)), fits_at(Th.e_m(e), f_m(f), Th.e_owed(e), f_owed(f), 20n, 697n, m, w, firm_sand(f, fm))))))))

def gear_dawn(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +fm: Firm(f)) -> Th.Gear(env(f, x, hc, hs)):
  gear_at(env(f, x, hc, hs), f, {==}, {==}, {==}, {==}, {==}, {==}, rem_most(x_clock(x)), fm)
