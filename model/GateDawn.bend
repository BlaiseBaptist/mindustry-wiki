import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./GateBelt.bend as Gb
import ./GateDoor.bend as Gd
import ./GateIn.bend as In
import ./GateRuns.bend as Th
import ./GateStock.bend as St
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# The 4x3 print between two ticks, and how the feeds lead from there to what
# GateRuns.loop_is starts with. explore/gate/gen/dawn.py writes this file.

# ---- The state ----

# How far an item of the slow belt may be from its start after a ticks: a steps of
# 18790482 and what rounding adds.
def ladder(a: Nat) -> U32:
  match a:
    case 0n:
      0
    case 1n:
      18790514
    case 2n:
      37581028
    case 3n:
      56371542
    case 4n:
      75162056
    case 5n:
      93952570
    case 6n:
      112743084
    case 7n:
      131533598
    case 8n:
      150324112
    case 9n:
      169114626
    case 10n:
      187905140
    case 11n:
      206695654
    case 12n:
      225486168
    case 13n:
      244276682
    case 14n:
      263067196
    case 15n:
      281857710
    case 16n:
      300648224
    case 17n:
      319438738
    case 18n:
      338229252
    case 19n:
      357019766
    case 20n+b:
      375810280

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

# What never changes: see GateRuns.Env.
type Fix is Data:
  Fix{t: M.Timing, l: B.Luck, m: Nat, owed: Nat, o: U32, g: U32, v: Nat, u: Nat, sg: U32, md: U32, gg: U32, qq: U32, pp: U32}

def f_t(x: Fix) -> M.Timing:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      t

def f_l(x: Fix) -> B.Luck:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      l

def f_m(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      m

def f_owed(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      owed

def f_o(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      o

def f_g(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      g

def f_v(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      v

def f_u(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      u

def f_sg(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      sg

def f_md(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      md

def f_gg(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      gg

def f_qq(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      qq

def f_pp(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}:
      pp

# gc, gs: the credit of the two lines, h0: the work done and not yet sold, todo: the update
# list, age: how long ago an item came onto the belt with the sand.
type Past is Data:
  Past{a: Cup, b: Cup, f: B.Sides, coal: Th.Strip, sand: Th.Strip, out: Th.Strip, n7: Nat, n8: Nat, todo: +List<Nat>, gc: Nat, gs: Nat, h0: Nat, clock: Nat, warm: Bool, age: Nat}

def x_a(x: Past) -> Cup:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      a

def x_b(x: Past) -> Cup:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      b

def x_f(x: Past) -> B.Sides:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      f

def x_coal(x: Past) -> Th.Strip:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      coal

def x_sand(x: Past) -> Th.Strip:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      sand

def x_out(x: Past) -> Th.Strip:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      out

def x_n7(x: Past) -> Nat:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      n7

def x_n8(x: Past) -> Nat:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      n8

def x_todo(x: Past) -> +List<Nat>:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      todo

def x_gc(x: Past) -> Nat:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      gc

def x_gs(x: Past) -> Nat:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      gs

def x_h0(x: Past) -> Nat:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      h0

def x_clock(x: Past) -> Nat:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      clock

def x_warm(x: Past) -> Bool:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      warm

def x_age(x: Past) -> Nat:
  match x:
    case Past{a, b, f, coal, sand, out, n7, n8, todo, gc, gs, h0, clock, warm, age}:
      age

# The print as the next tick finds it.
def dawn(+x: Past) -> Th.Z:
  Th.Z{pot(x_a(x)), pot(x_b(x)), x_f(x), x_coal(x), x_sand(x), x_out(x), x_n7(x), x_n8(x), Nil{}, 0n, False{}}

def tick(+x: Past) -> B.Tick:
  B.tick_of(B.later(x_clock(x)), x_warm(x))

# hc, hs: the credit after the feeds of the tick. ag: the age after them.
def env(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +ag: Nat) -> Th.Env:
  Th.Env{f_t(f), f_l(f), tick(x), f_m(f), f_owed(f), Nat.add(Nat.mul(f_m(f), Th.coal_x(dawn(x))), x_gc(x)), hc, Nat.add(Nat.mul(f_m(f), Th.sand_x(dawn(x))), x_gs(x)), hs, x_h0(x),
    c_prog(x_a(x)), c_prog(x_b(x)), f_o(f), f_g(f), f_v(f), f_u(f), 1n+B.rem5(x_clock(x)), f_sg(f), f_md(f), f_gg(f), f_qq(f), f_pp(f), ladder(ag), ladder(1n+ag)}

# The print before a feed.
def dock(+f: Fix, +x: Past) -> In.Dock:
  In.Dock{env(f, x, 0n, 0n, 0n), dawn(x), x_todo(x)}

# A smelter in order.
def Ready(+t: M.Timing, +c: Cup) -> Data:
  M.Both(T.Le(c_coal(c), 10n), M.Both(T.Le(c_sand(c), 10n), Cr.Craft(t, c_left(c), c_prog(c))))

def ready_coal(+t: M.Timing, +c: Cup, all: Ready(t, c)) -> T.Le(c_coal(c), 10n):
  (x0, (x1, x2)) = all
  x0

def ready_sand(+t: M.Timing, +c: Cup, all: Ready(t, c)) -> T.Le(c_sand(c), 10n):
  (x0, (x1, x2)) = all
  x1

def ready_craft(+t: M.Timing, +c: Cup, all: Ready(t, c)) -> Cr.Craft(t, c_left(c), c_prog(c)):
  (x0, (x1, x2)) = all
  x2

# Every smelter is on the update list once, and a belt is either on it once or asleep.
def Listed(+x: Past) -> Data:
  M.Both({Or.tally(x_todo(x), 0n) == 1n : Nat}, M.Both({Or.tally(x_todo(x), 1n) == 1n : Nat}, M.Both({Nat.add(Or.tally(x_todo(x), 6n), Th.nods(Th.s_nap(x_coal(x)))) == 1n : Nat}, M.Both({Nat.add(Or.tally(x_todo(x), 2n), Th.nods(Th.s_nap(x_sand(x)))) == 1n : Nat}, M.Both({Nat.add(Or.tally(x_todo(x), 4n), Th.nods(Th.s_nap(x_out(x)))) == 1n : Nat}, M.Both(Or.All(~Th.known, x_todo(x)), T.Le(Nat.add(M.len(x_todo(x)), Th.dozing(dawn(x))), 8n)))))))

def listed_has0(+x: Past, all: Listed(x)) -> {Or.tally(x_todo(x), 0n) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x0

def listed_has1(+x: Past, all: Listed(x)) -> {Or.tally(x_todo(x), 1n) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x1

def listed_in_coal(+x: Past, all: Listed(x)) -> {Nat.add(Or.tally(x_todo(x), 6n), Th.nods(Th.s_nap(x_coal(x)))) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x2

def listed_in_sand(+x: Past, all: Listed(x)) -> {Nat.add(Or.tally(x_todo(x), 2n), Th.nods(Th.s_nap(x_sand(x)))) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x3

def listed_in_out(+x: Past, all: Listed(x)) -> {Nat.add(Or.tally(x_todo(x), 4n), Th.nods(Th.s_nap(x_out(x)))) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x4

def listed_known(+x: Past, all: Listed(x)) -> Or.All(~Th.known, x_todo(x)):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x5

def listed_len(+x: Past, all: Listed(x)) -> T.Le(Nat.add(M.len(x_todo(x)), Th.dozing(dawn(x))), 8n):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x6

# The sand's belt is empty and smelter 0 has nothing for it, or an item came not long ago.
def Aged(+f: Fix, +x: Past) -> Data:
  St.OneOf(M.Both({Dr.many(Th.s_due(x_sand(x))) == 0n : Nat}, T.Le(Nat.add(c_sand(x_a(x)), c_made(x_a(x))), 0n)),
    M.Both(T.Le(x_age(x), 19n), M.Both(Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f))))))

# All that the print keeps between two ticks.
def Dawn(+f: Fix, +x: Past) -> Data:
  M.Both(Ready(f_t(f), x_a(x)), M.Both(Ready(f_t(f), x_b(x)), M.Both(Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Coal{}, x_coal(x)), M.Both(Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Sand{}, x_sand(x)), M.Both(Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Silicon{}, x_out(x)), M.Both(St.Rest(f_owed(f), Nat.mul(f_m(f), 40n), 40n, 798n, x_gc(x), Th.coal_x(dawn(x)), 7n, Dr.rear(Th.s_due(x_coal(x)))), M.Both({Th.s_low(x_coal(x)) == Dr.lowest(Th.s_load(x_coal(x))) : U32}, M.Both(St.Rest(f_owed(f), Nat.mul(f_m(f), 20n), 20n, 458n, x_gs(x), Th.sand_x(dawn(x)), 17n, Dr.rear(Th.s_due(x_sand(x)))), M.Both({Th.s_low(x_sand(x)) == Dr.lowest(Th.s_load(x_sand(x))) : U32}, M.Both(Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(x_coal(x))), M.Both(Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(x_sand(x))), M.Both(St.OneOf({x_warm(x) == True{} : Bool}, T.Le(Th.coal_x(dawn(x)), 478n)), M.Both(Aged(f, x), M.Both(T.Le(Dr.rear(Th.s_due(x_out(x))), Th.s_room(x_out(x))), M.Both(St.OneOf(M.Both(T.Le(1n, Dr.many(Th.s_due(x_out(x)))), T.Le(9n, Th.s_room(x_out(x)))), {M.open(Th.s_low(x_out(x)), True{}) == True{} : Bool}), M.Both(T.Le(Nat.add(Nat.mul(3n, Th.s_room(x_out(x))), Nat.add(Nat.mul(40n, c_made(x_a(x))), Nat.mul(80n, c_made(x_b(x))))), Nat.add(Nat.add(c_left(x_a(x)), Nat.mul(2n, c_left(x_b(x)))), 24n)), M.Both(St.OneOf({c_made(x_a(x)) == 0n : Nat}, T.Le(9n, Nat.add(Th.s_room(x_out(x)), 1n+B.rem5(x_clock(x))))), M.Both(St.OneOf({c_made(x_b(x)) == 0n : Nat}, T.Le(9n, Nat.add(Th.s_room(x_out(x)), 1n+B.rem5(x_clock(x))))), M.Both(Th.Kept(f_t(f), x_h0(x), 0n, Th.lefts(dawn(x)), Th.silicon(dawn(x))), Listed(x))))))))))))))))))))

def dawn_a(+f: Fix, +x: Past, all: Dawn(f, x)) -> Ready(f_t(f), x_a(x)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x0

def dawn_b(+f: Fix, +x: Past, all: Dawn(f, x)) -> Ready(f_t(f), x_b(x)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x1

def dawn_coal(+f: Fix, +x: Past, all: Dawn(f, x)) -> Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Coal{}, x_coal(x)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x2

def dawn_sand(+f: Fix, +x: Past, all: Dawn(f, x)) -> Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Sand{}, x_sand(x)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x3

def dawn_out(+f: Fix, +x: Past, all: Dawn(f, x)) -> Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Silicon{}, x_out(x)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x4

def dawn_rc(+f: Fix, +x: Past, all: Dawn(f, x)) -> St.Rest(f_owed(f), Nat.mul(f_m(f), 40n), 40n, 798n, x_gc(x), Th.coal_x(dawn(x)), 7n, Dr.rear(Th.s_due(x_coal(x)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x5

def dawn_lc(+f: Fix, +x: Past, all: Dawn(f, x)) -> {Th.s_low(x_coal(x)) == Dr.lowest(Th.s_load(x_coal(x))) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x6

def dawn_rs(+f: Fix, +x: Past, all: Dawn(f, x)) -> St.Rest(f_owed(f), Nat.mul(f_m(f), 20n), 20n, 458n, x_gs(x), Th.sand_x(dawn(x)), 17n, Dr.rear(Th.s_due(x_sand(x)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x7

def dawn_ls(+f: Fix, +x: Past, all: Dawn(f, x)) -> {Th.s_low(x_sand(x)) == Dr.lowest(Th.s_load(x_sand(x))) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x8

def dawn_pc(+f: Fix, +x: Past, all: Dawn(f, x)) -> Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(x_coal(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x9

def dawn_ps(+f: Fix, +x: Past, all: Dawn(f, x)) -> Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(x_sand(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x10

def dawn_warm(+f: Fix, +x: Past, all: Dawn(f, x)) -> St.OneOf({x_warm(x) == True{} : Bool}, T.Le(Th.coal_x(dawn(x)), 478n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x11

def dawn_age(+f: Fix, +x: Past, all: Dawn(f, x)) -> Aged(f, x):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x12

def dawn_fit(+f: Fix, +x: Past, all: Dawn(f, x)) -> T.Le(Dr.rear(Th.s_due(x_out(x))), Th.s_room(x_out(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x13

def dawn_lo(+f: Fix, +x: Past, all: Dawn(f, x)) -> St.OneOf(M.Both(T.Le(1n, Dr.many(Th.s_due(x_out(x)))), T.Le(9n, Th.s_room(x_out(x)))), {M.open(Th.s_low(x_out(x)), True{}) == True{} : Bool}):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x14

def dawn_pot(+f: Fix, +x: Past, all: Dawn(f, x)) -> T.Le(Nat.add(Nat.mul(3n, Th.s_room(x_out(x))), Nat.add(Nat.mul(40n, c_made(x_a(x))), Nat.mul(80n, c_made(x_b(x))))), Nat.add(Nat.add(c_left(x_a(x)), Nat.mul(2n, c_left(x_b(x)))), 24n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x15

def dawn_wa(+f: Fix, +x: Past, all: Dawn(f, x)) -> St.OneOf({c_made(x_a(x)) == 0n : Nat}, T.Le(9n, Nat.add(Th.s_room(x_out(x)), 1n+B.rem5(x_clock(x))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x16

def dawn_wb(+f: Fix, +x: Past, all: Dawn(f, x)) -> St.OneOf({c_made(x_b(x)) == 0n : Nat}, T.Le(9n, Nat.add(Th.s_room(x_out(x)), 1n+B.rem5(x_clock(x))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x17

def dawn_kept(+f: Fix, +x: Past, all: Dawn(f, x)) -> Th.Kept(f_t(f), x_h0(x), 0n, Th.lefts(dawn(x)), Th.silicon(dawn(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x18

def dawn_list(+f: Fix, +x: Past, all: Dawn(f, x)) -> Listed(x):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, (x18, x19))))))))))))))))))) = all
  x19

# The belts and the request. least: it is 30/19 of silicon a second or more.
def Firm(+f: Fix) -> Data:
  M.Both(Dr.Speed(f_o(f), f_g(f), 43003360, f_v(f), 5n), M.Both(Dr.Wide(f_o(f), f_v(f), 5n, 12n), M.Both(Dr.Speed(f_o(f), f_g(f), 18790482, f_u(f), 12n), M.Both(Dr.Wide(f_o(f), f_u(f), 12n, 28n), M.Both(Gb.Marks(f_o(f), f_g(f), f_gg(f), f_qq(f), f_pp(f)), M.Both({M.side_gap() == f_sg(f) : U32}, M.Both(T.Le(Nat.add(1n+T.val(f_sg(f)), Nat.mul(8n, f_u(f))), T.val(f_o(f))), M.Both(M.Both({M.entry(True{}) == f_md(f) : U32}, Dr.Near(f_o(f), f_md(f), Nat.mul(16n, f_u(f)))), M.Both(T.Le(Nat.add(Nat.mul(7n, f_v(f)), T.val(f_g(f))), T.val(f_o(f))), M.Both(T.Le(Nat.add(Nat.mul(17n, f_u(f)), T.val(f_g(f))), T.val(f_o(f))), M.Both(Gd.Room(f_o(f), f_g(f), f_pp(f), f_v(f), 5n, 3n, 8n), M.Both(Gd.Room(f_o(f), f_g(f), f_pp(f), f_u(f), 12n, 6n, 18n), M.Both(T.Le(1n, f_m(f)), M.Both(T.Le(Nat.mul(3n, f_owed(f)), Nat.mul(4n, f_m(f))), M.Both(T.Le(Nat.mul(6n, f_owed(f)), Nat.mul(f_m(f), 40n)), M.Both(T.Le(Nat.mul(13n, f_owed(f)), Nat.mul(f_m(f), 20n)), T.Le(Nat.mul(f_m(f), 20n), Nat.mul(19n, f_owed(f)))))))))))))))))))

def firm_quick(+f: Fix, all: Firm(f)) -> Dr.Speed(f_o(f), f_g(f), 43003360, f_v(f), 5n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x0

def firm_qwide(+f: Fix, all: Firm(f)) -> Dr.Wide(f_o(f), f_v(f), 5n, 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x1

def firm_slow(+f: Fix, all: Firm(f)) -> Dr.Speed(f_o(f), f_g(f), 18790482, f_u(f), 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x2

def firm_swide(+f: Fix, all: Firm(f)) -> Dr.Wide(f_o(f), f_u(f), 12n, 28n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x3

def firm_marks(+f: Fix, all: Firm(f)) -> Gb.Marks(f_o(f), f_g(f), f_gg(f), f_qq(f), f_pp(f)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x4

def firm_side(+f: Fix, all: Firm(f)) -> {M.side_gap() == f_sg(f) : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x5

def firm_far(+f: Fix, all: Firm(f)) -> T.Le(Nat.add(1n+T.val(f_sg(f)), Nat.mul(8n, f_u(f))), T.val(f_o(f))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x6

def firm_mid(+f: Fix, all: Firm(f)) -> M.Both({M.entry(True{}) == f_md(f) : U32}, Dr.Near(f_o(f), f_md(f), Nat.mul(16n, f_u(f)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x7

def firm_seven(+f: Fix, all: Firm(f)) -> T.Le(Nat.add(Nat.mul(7n, f_v(f)), T.val(f_g(f))), T.val(f_o(f))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x8

def firm_teen(+f: Fix, all: Firm(f)) -> T.Le(Nat.add(Nat.mul(17n, f_u(f)), T.val(f_g(f))), T.val(f_o(f))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x9

def firm_rq(+f: Fix, all: Firm(f)) -> Gd.Room(f_o(f), f_g(f), f_pp(f), f_v(f), 5n, 3n, 8n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x10

def firm_rs(+f: Fix, all: Firm(f)) -> Gd.Room(f_o(f), f_g(f), f_pp(f), f_u(f), 12n, 6n, 18n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x11

def firm_one(+f: Fix, all: Firm(f)) -> T.Le(1n, f_m(f)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x12

def firm_four(+f: Fix, all: Firm(f)) -> T.Le(Nat.mul(3n, f_owed(f)), Nat.mul(4n, f_m(f))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x13

def firm_coal(+f: Fix, all: Firm(f)) -> T.Le(Nat.mul(6n, f_owed(f)), Nat.mul(f_m(f), 40n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x14

def firm_sand(+f: Fix, all: Firm(f)) -> T.Le(Nat.mul(13n, f_owed(f)), Nat.mul(f_m(f), 20n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x15

def firm_least(+f: Fix, all: Firm(f)) -> T.Le(Nat.mul(f_m(f), 20n), Nat.mul(19n, f_owed(f))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, x16)))))))))))))))) = all
  x16


# ---- A belt after its feed ----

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

def not_less(+x: Nat, -G: Type, +h: T.Le(1n+x, x)) -> G:
  Empty.absurd(G, A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{0n}}], [x], (h, Unit{}), {==})))

# A belt that holds an item is on the list.
def waits(+many: Nat, +nap: Nat, +ah: Nat, +in: {Nat.add(ah, Th.nods(nap)) == 1n : Nat}, x: St.OneOf({many == 0n : Nat}, {nap == 0n : Nat})) -> St.OneOf({many == 0n : Nat}, T.Le(1n, ah)):
  match x:
    case Inl{e}:
      Inl{e}
    case Inr{+e}:
      Inr{(%A.add_zero(ah) : T.Le(1n, _)
        (%e : T.Le(1n, Nat.add(ah, Th.nods(_)))
          A.le_of_eq(1n, Nat.add(ah, Th.nods(nap)), Equal.sym(Nat, Nat.add(ah, Th.nods(nap)), 1n, in))))}

# With no item on the belt there is no deadline to wait for.
def going_empty(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, +no: {e == 0n : Nat}, x: St.Going(m, owed, q, p, full, a, h, y, 1n+d, e)) -> St.Going(m, owed, q, p, full, a, h, y, d, e):
  (b, op) = x
  (+r, s) = op
  (le, safe) = s
  (b, (r, ((%Equal.sym(Nat, e, 0n, no) : T.Le(_, Nat.add(d, r))
    A.zero_le(Nat.add(d, r))), safe)))

def drawing(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Th.Strip, +ahead: Nat, +g: St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, 1n+d, Dr.rear(Th.s_due(s))),
  low: {Dr.many(Th.s_due(s)) == 0n : Nat} -> {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}, x: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ahead))) -> Th.Drawing(e, p, full, a, h, y, d, s, ahead):
  match x:
    case Inl{+no}:
      Inl{(going_empty(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, d, Dr.rear(Th.s_due(s)), Th.none_rear(Th.s_due(s), no), g), low(no))}
    case Inr{w}:
      Inr{(g, w)}

def turn_mul(+f: Nat, +b: Nat, +c: Nat, +n: Nat, +h: T.Le(f, Nat.add(b, Nat.mul(c, n)))) -> T.Le(f, Nat.add(b, Nat.mul(n, c))):
  %A.mul_comm(c, n) : T.Le(f, Nat.add(b, _))
  h

def none_more(+many: Nat, +a: Nat, +m: Nat, -G: Type, +is0: {many == Nat.add(a, 1n+m) : Nat}, +no: {many == 0n : Nat}) -> G:
  Empty.absurd(G, A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{0n}}], [a, m, many], (A.le_of_eq(Nat.add(a, 1n+m), many, Equal.sym(Nat, many, Nat.add(a, 1n+m), is0)), (A.le_of_eq(many, 0n, no), Unit{})), {==})))

# ---- Coal ----

def coal_lane(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +la: Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Coal{}, x_coal(x)), +gr: In.CoalGrew(dock(f, x), k, s, woke)) -> Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Coal{}, s):
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_coal(x), M.fst({s == x_coal(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : Th.Lane(f_o(f), f_v(f), 5n, 12n, M.Coal{}, _)
      la
    case 1n++m:
      In.coalnew_lane(dock(f, x), 1n+m, s, woke, gr)

def coal_many(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.CoalGrew(dock(f, x), k, s, woke)) -> {Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(x_coal(x))), k) : Nat}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_coal(x), M.fst({s == x_coal(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Dr.many(Th.s_due(_)) == Nat.add(Dr.many(Th.s_due(x_coal(x))), 0n) : Nat}
      Equal.sym(Nat, Nat.add(Dr.many(Th.s_due(x_coal(x))), 0n), Dr.many(Th.s_due(x_coal(x))), A.add_zero(Dr.many(Th.s_due(x_coal(x)))))
    case 1n++m:
      In.coalnew_many(dock(f, x), 1n+m, s, woke, gr)

def coal_apart(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +pa: Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(x_coal(x))), +gr: In.CoalGrew(dock(f, x), k, s, woke)) -> Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(s)):
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_coal(x), M.fst({s == x_coal(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(_))
      pa
    case 1n++m:
      In.coalnew_apart(dock(f, x), 1n+m, s, woke, gr)

def coal_low(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.CoalGrew(dock(f, x), k, s, woke)) -> {Th.s_low(s) == Th.s_low(x_coal(x)) : U32}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_coal(x), M.fst({s == x_coal(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Th.s_low(_) == Th.s_low(x_coal(x)) : U32}
      {==}
    case 1n++m:
      In.coalnew_low(dock(f, x), 1n+m, s, woke, gr)

def coal_nap(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.CoalGrew(dock(f, x), k, s, woke)) -> {Nat.add(Th.nods(Th.s_nap(s)), M.ones(woke)) == Th.nods(Th.s_nap(x_coal(x))) : Nat}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_coal(x), M.fst({s == x_coal(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(Th.nods(Th.s_nap(_)), M.ones(woke)) == Th.nods(Th.s_nap(x_coal(x))) : Nat}
      %Equal.sym(Bool, woke, False{}, M.snd({s == x_coal(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(Th.nods(Th.s_nap(x_coal(x))), M.ones(_)) == Th.nods(Th.s_nap(x_coal(x))) : Nat}
      A.add_zero(Th.nods(Th.s_nap(x_coal(x))))
    case 1n++m:
      %Equal.sym(Nat, Th.s_nap(s), 0n, In.coalnew_nap(dock(f, x), 1n+m, s, woke, gr)) : {Nat.add(Th.nods(_), M.ones(woke)) == Th.nods(Th.s_nap(x_coal(x))) : Nat}
      %Equal.sym(Bool, woke, Nat.is_eq(Th.s_nap(x_coal(x)), 60n), In.coalnew_woke(dock(f, x), 1n+m, s, woke, gr)) : {M.ones(_) == Th.nods(Th.s_nap(x_coal(x))) : Nat}
      {==}

def coal_rear(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.CoalGrew(dock(f, x), k, s, woke)) ->
    St.OneOf(M.Both(T.Le(1n, k), T.Le(Dr.rear(Th.s_due(s)), Nat.add(8n, Nat.mul(k, 5n)))), M.Both({k == 0n : Nat}, T.Le(Dr.rear(Th.s_due(s)), Dr.rear(Th.s_due(x_coal(x)))))):
  match k:
    case 0n:
      Inr{({==}, (%Equal.sym(Th.Strip, s, x_coal(x), M.fst({s == x_coal(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : T.Le(Dr.rear(Th.s_due(_)), Dr.rear(Th.s_due(x_coal(x))))
        A.le_refl(Dr.rear(Th.s_due(x_coal(x))))))}
    case 1n++m:
      Inl{(A.zero_le(m), turn_mul(Dr.rear(Th.s_due(s)), 8n, 5n, 1n+m, In.coalnew_rear(dock(f, x), 1n+m, s, woke, gr)))}

def coal_few(+k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.CoalGrew(dock(f, x), k, s, woke)) -> T.Le(k, 3n):
  A.le_trans(k, Dr.many(Th.s_due(s)), 3n, (%Equal.sym(Nat, Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due(x_coal(x))), k), coal_many(k, f, x, s, woke, gr)) : T.Le(k, _)
    A.le_add_l(Dr.many(Th.s_due(x_coal(x))), k)), many_most(Th.s_due(s)))

def coal_last(+k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.CoalGrew(dock(f, x), k, s, woke)) -> St.Last(5n, 7n, k, Dr.rear(Th.s_due(x_coal(x))), Dr.rear(Th.s_due(s))):
  (coal_few(k, f, x, s, woke, gr), coal_rear(k, f, x, s, woke, gr))

def coal_same(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.CoalGrew(dock(f, x), k, s, woke), +lo: {Th.s_low(x_coal(x)) == Dr.lowest(Th.s_load(x_coal(x))) : U32}, +no: {Dr.many(Th.s_due(s)) == 0n : Nat}) -> {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_coal(x), M.fst({s == x_coal(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Th.s_low(_) == Dr.lowest(Th.s_load(_)) : U32}
      lo
    case 1n++m:
      none_more(Dr.many(Th.s_due(s)), Dr.many(Th.s_due(x_coal(x))), m, {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}, In.coalnew_many(dock(f, x), 1n+m, s, woke, gr), no)

# The entrance was shut before the feed, if nothing came in.
def coal_closed(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.CoalGrew(dock(f, x), k, s, woke), y: In.CoalShut(dock(f, x), Th.s_load(s))) -> T.Le(1n, k) | M.Both(In.Close(Th.s_load(x_coal(x))), T.Le(8n, Dr.rear(Th.s_due(x_coal(x))))):
  match k y:
    case 0n Inl{z}:
      Inr{z}
    case 0n Inr{z}:
      not_less(Arr.room(Th.s_load(x_coal(x))), T.Le(1n, 0n) | M.Both(In.Close(Th.s_load(x_coal(x))), T.Le(8n, Dr.rear(Th.s_due(x_coal(x))))), (%M.fst({s == x_coal(x) : Th.Strip}, {woke == False{} : Bool}, gr) : T.Le(1n+Arr.room(Th.s_load(_)), Arr.room(Th.s_load(x_coal(x))))
        z))
    case 1n++m z:
      Inl{A.zero_le(m)}

def coal_shut_r(+k: Nat, +load: M.Load, +e: Nat, y: T.Le(1n, k) | M.Both(In.Close(load), T.Le(8n, e))) -> T.Le(1n, k) | T.Le(8n, e):
  match y:
    case Inl{z}:
      Inl{z}
    case Inr{z}:
      (z1, z2) = z
      Inr{z2}

def coal_going(+f: Fix, +x: Past, +k: Nat, +s: Th.Strip, +woke: Bool, +h: Nat, +fm: Firm(f), +dn: Dawn(f, x), +gr: In.CoalGrew(dock(f, x), k, s, woke),
  came: Arr.Arrival(x_gc(x), f_owed(f), Nat.mul(f_m(f), 40n), k, h, In.CoalShut(dock(f, x), Th.s_load(s)))) ->
    St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), 40n), 40n, 798n, Nat.add(Nat.mul(f_m(f), Th.coal_x(dawn(x))), x_gc(x)), h, Nat.add(Th.coal_x(dawn(x)), Nat.mul(k, 40n)), 8n, Dr.rear(Th.s_due(s))):
  St.line_fed(f_m(f), f_owed(f), 40n, 798n, 5n, 7n, x_gc(x), Th.coal_x(dawn(x)), Dr.rear(Th.s_due(x_coal(x))), k, h, Dr.rear(Th.s_due(s)), In.CoalShut(dock(f, x), Th.s_load(s)),
    firm_coal(f, fm), dawn_rc(f, x, dn), came, coal_last(k, f, x, s, woke, gr), y => coal_shut_r(k, Th.s_load(x_coal(x)), Dr.rear(Th.s_due(x_coal(x))), coal_closed(k, f, x, s, woke, gr, y)))

# k items more are 40 k steps of work more.
def coal_plus(+a: Nat, +b: Nat, +n: Nat, +l: Nat, +k: Nat, +n2: Nat, +is0: {n2 == Nat.add(n, k) : Nat}) ->
    {Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, n)), l), Nat.mul(k, 40n)) == Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, n2)), l), 0n) : Nat}:
  %Equal.sym(Nat, n2, Nat.add(n, k), is0) : {Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, n)), l), Nat.mul(k, 40n)) == Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, _)), l), 0n) : Nat}
  %A.mul_comm(40n, k) : {Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, n)), l), _) == Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, Nat.add(n, k))), l), 0n) : Nat}
  A.le_antisym(Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, n)), l), Nat.mul(40n, k)), Nat.add(Nat.add(Nat.mul(40n, Th.items(a, b, Nat.add(n, k))), l), 0n),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{40n, T.V{4n}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}}, T.V{3n}}, T.K{0n}}}, [], [a, b, n, l, k], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, T.K{0n}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{4n}}, T.Times{40n, T.V{3n}}}}, [], [a, b, n, k, l], Unit{}, {==}))

def coal_more(+k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.CoalGrew(dock(f, x), k, s, woke)) -> {Nat.add(Th.coal_x(dawn(x)), Nat.mul(k, 40n)) == Nat.add(Nat.add(Nat.mul(40n, Th.items(c_coal(x_a(x)), c_coal(x_b(x)), Dr.many(Th.s_due(s)))), Th.lefts(dawn(x))), 0n) : Nat}:
  coal_plus(c_coal(x_a(x)), c_coal(x_b(x)), Dr.many(Th.s_due(x_coal(x))), Th.lefts(dawn(x)), k, Dr.many(Th.s_due(s)), coal_many(k, f, x, s, woke, gr))

# ---- Sand ----

def sand_lane(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +la: Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Sand{}, x_sand(x)), +gr: In.SandGrew(dock(f, x), k, s, woke)) -> Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Sand{}, s):
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_sand(x), M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Sand{}, _)
      la
    case 1n++m:
      In.sandnew_lane(dock(f, x), 1n+m, s, woke, gr)

def sand_many(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.SandGrew(dock(f, x), k, s, woke)) -> {Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(x_sand(x))), k) : Nat}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_sand(x), M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Dr.many(Th.s_due(_)) == Nat.add(Dr.many(Th.s_due(x_sand(x))), 0n) : Nat}
      Equal.sym(Nat, Nat.add(Dr.many(Th.s_due(x_sand(x))), 0n), Dr.many(Th.s_due(x_sand(x))), A.add_zero(Dr.many(Th.s_due(x_sand(x)))))
    case 1n++m:
      In.sandnew_many(dock(f, x), 1n+m, s, woke, gr)

def sand_apart(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +pa: Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(x_sand(x))), +gr: In.SandGrew(dock(f, x), k, s, woke)) -> Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(s)):
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_sand(x), M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : Gb.Apart(f_gg(f), f_qq(f), f_pp(f), Th.s_load(_))
      pa
    case 1n++m:
      In.sandnew_apart(dock(f, x), 1n+m, s, woke, gr)

def sand_low(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.SandGrew(dock(f, x), k, s, woke)) -> {Th.s_low(s) == Th.s_low(x_sand(x)) : U32}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_sand(x), M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Th.s_low(_) == Th.s_low(x_sand(x)) : U32}
      {==}
    case 1n++m:
      In.sandnew_low(dock(f, x), 1n+m, s, woke, gr)

def sand_nap(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.SandGrew(dock(f, x), k, s, woke)) -> {Nat.add(Th.nods(Th.s_nap(s)), M.ones(woke)) == Th.nods(Th.s_nap(x_sand(x))) : Nat}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_sand(x), M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(Th.nods(Th.s_nap(_)), M.ones(woke)) == Th.nods(Th.s_nap(x_sand(x))) : Nat}
      %Equal.sym(Bool, woke, False{}, M.snd({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(Th.nods(Th.s_nap(x_sand(x))), M.ones(_)) == Th.nods(Th.s_nap(x_sand(x))) : Nat}
      A.add_zero(Th.nods(Th.s_nap(x_sand(x))))
    case 1n++m:
      %Equal.sym(Nat, Th.s_nap(s), 0n, In.sandnew_nap(dock(f, x), 1n+m, s, woke, gr)) : {Nat.add(Th.nods(_), M.ones(woke)) == Th.nods(Th.s_nap(x_sand(x))) : Nat}
      %Equal.sym(Bool, woke, Nat.is_eq(Th.s_nap(x_sand(x)), 60n), In.sandnew_woke(dock(f, x), 1n+m, s, woke, gr)) : {M.ones(_) == Th.nods(Th.s_nap(x_sand(x))) : Nat}
      {==}

def sand_rear(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.SandGrew(dock(f, x), k, s, woke)) ->
    St.OneOf(M.Both(T.Le(1n, k), T.Le(Dr.rear(Th.s_due(s)), Nat.add(18n, Nat.mul(k, 12n)))), M.Both({k == 0n : Nat}, T.Le(Dr.rear(Th.s_due(s)), Dr.rear(Th.s_due(x_sand(x)))))):
  match k:
    case 0n:
      Inr{({==}, (%Equal.sym(Th.Strip, s, x_sand(x), M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : T.Le(Dr.rear(Th.s_due(_)), Dr.rear(Th.s_due(x_sand(x))))
        A.le_refl(Dr.rear(Th.s_due(x_sand(x))))))}
    case 1n++m:
      Inl{(A.zero_le(m), turn_mul(Dr.rear(Th.s_due(s)), 18n, 12n, 1n+m, In.sandnew_rear(dock(f, x), 1n+m, s, woke, gr)))}

def sand_few(+k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.SandGrew(dock(f, x), k, s, woke)) -> T.Le(k, 3n):
  A.le_trans(k, Dr.many(Th.s_due(s)), 3n, (%Equal.sym(Nat, Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due(x_sand(x))), k), sand_many(k, f, x, s, woke, gr)) : T.Le(k, _)
    A.le_add_l(Dr.many(Th.s_due(x_sand(x))), k)), many_most(Th.s_due(s)))

def sand_last(+k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.SandGrew(dock(f, x), k, s, woke)) -> St.Last(12n, 17n, k, Dr.rear(Th.s_due(x_sand(x))), Dr.rear(Th.s_due(s))):
  (sand_few(k, f, x, s, woke, gr), sand_rear(k, f, x, s, woke, gr))

def sand_same(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.SandGrew(dock(f, x), k, s, woke), +lo: {Th.s_low(x_sand(x)) == Dr.lowest(Th.s_load(x_sand(x))) : U32}, +no: {Dr.many(Th.s_due(s)) == 0n : Nat}) -> {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_sand(x), M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : {Th.s_low(_) == Dr.lowest(Th.s_load(_)) : U32}
      lo
    case 1n++m:
      none_more(Dr.many(Th.s_due(s)), Dr.many(Th.s_due(x_sand(x))), m, {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}, In.sandnew_many(dock(f, x), 1n+m, s, woke, gr), no)

# The entrance was shut before the feed, if nothing came in.
def sand_closed(k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.SandGrew(dock(f, x), k, s, woke), y: In.SandShut(dock(f, x), Th.s_load(s))) -> T.Le(1n, k) | M.Both(In.Close(Th.s_load(x_sand(x))), T.Le(18n, Dr.rear(Th.s_due(x_sand(x))))):
  match k y:
    case 0n Inl{z}:
      Inr{z}
    case 0n Inr{z}:
      not_less(Arr.room(Th.s_load(x_sand(x))), T.Le(1n, 0n) | M.Both(In.Close(Th.s_load(x_sand(x))), T.Le(18n, Dr.rear(Th.s_due(x_sand(x))))), (%M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr) : T.Le(1n+Arr.room(Th.s_load(_)), Arr.room(Th.s_load(x_sand(x))))
        z))
    case 1n++m z:
      Inl{A.zero_le(m)}

def sand_shut_r(+k: Nat, +load: M.Load, +e: Nat, y: T.Le(1n, k) | M.Both(In.Close(load), T.Le(18n, e))) -> T.Le(1n, k) | T.Le(18n, e):
  match y:
    case Inl{z}:
      Inl{z}
    case Inr{z}:
      (z1, z2) = z
      Inr{z2}

def sand_going(+f: Fix, +x: Past, +k: Nat, +s: Th.Strip, +woke: Bool, +h: Nat, +fm: Firm(f), +dn: Dawn(f, x), +gr: In.SandGrew(dock(f, x), k, s, woke),
  came: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k, h, In.SandShut(dock(f, x), Th.s_load(s)))) ->
    St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), 20n), 20n, 458n, Nat.add(Nat.mul(f_m(f), Th.sand_x(dawn(x))), x_gs(x)), h, Nat.add(Th.sand_x(dawn(x)), Nat.mul(k, 20n)), 18n, Dr.rear(Th.s_due(s))):
  St.line_fed(f_m(f), f_owed(f), 20n, 458n, 12n, 17n, x_gs(x), Th.sand_x(dawn(x)), Dr.rear(Th.s_due(x_sand(x))), k, h, Dr.rear(Th.s_due(s)), In.SandShut(dock(f, x), Th.s_load(s)),
    firm_sand(f, fm), dawn_rs(f, x, dn), came, sand_last(k, f, x, s, woke, gr), y => sand_shut_r(k, Th.s_load(x_sand(x)), Dr.rear(Th.s_due(x_sand(x))), sand_closed(k, f, x, s, woke, gr, y)))

# k items more are 20 k steps of work more.
def sand_plus(+a: Nat, +b: Nat, +n: Nat, +l: Nat, +k: Nat, +n2: Nat, +is0: {n2 == Nat.add(n, k) : Nat}) ->
    {Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, n)), l), Nat.mul(k, 20n)) == Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, n2)), l), 0n) : Nat}:
  %Equal.sym(Nat, n2, Nat.add(n, k), is0) : {Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, n)), l), Nat.mul(k, 20n)) == Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, _)), l), 0n) : Nat}
  %A.mul_comm(20n, k) : {Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, n)), l), _) == Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, Nat.add(n, k))), l), 0n) : Nat}
  A.le_antisym(Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, n)), l), Nat.mul(20n, k)), Nat.add(Nat.add(Nat.mul(20n, Th.items(a, b, Nat.add(n, k))), l), 0n),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}}, T.V{3n}}, T.K{0n}}}, [], [a, b, n, l, k], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, T.K{0n}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{4n}}, T.Times{20n, T.V{3n}}}}, [], [a, b, n, k, l], Unit{}, {==}))

def sand_more(+k: Nat, +f: Fix, +x: Past, +s: Th.Strip, +woke: Bool, +gr: In.SandGrew(dock(f, x), k, s, woke)) -> {Nat.add(Th.sand_x(dawn(x)), Nat.mul(k, 20n)) == Nat.add(Nat.add(Nat.mul(20n, Th.items(c_sand(x_a(x)), c_sand(x_b(x)), Dr.many(Th.s_due(s)))), Th.lefts(dawn(x))), 0n) : Nat}:
  sand_plus(c_sand(x_a(x)), c_sand(x_b(x)), Dr.many(Th.s_due(x_sand(x))), Th.lefts(dawn(x)), k, Dr.many(Th.s_due(s)), sand_many(k, f, x, s, woke, gr))

# ---- The update list after the feeds ----

def pot_ready(+t: M.Timing, +c: Cup, +r: Ready(t, c)) -> Th.PotOk(t, c_prog(c), pot(c)):
  (ready_coal(t, c, r), (ready_sand(t, c, r), (ready_craft(t, c, r), ({==}, {==}))))

def tally_two(+w6: Bool, +w2: Bool, +xs: +List<Nat>, +i: Nat, +n6: {Or.one(6n, i) == 0n : Nat}, +n2: {Or.one(2n, i) == 0n : Nat}) -> {Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, xs)), i) == Or.tally(xs, i) : Nat}:
  Equal.trans(Nat, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, xs)), i), Or.tally(M.wake(w6, 6n, xs), i), Or.tally(xs, i), Th.wake_same(w2, M.wake(w6, 6n, xs), 2n, i, n2), Th.wake_same(w6, xs, 6n, i, n6))

def tally_6(+w6: Bool, +w2: Bool, +xs: +List<Nat>) -> {Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, xs)), 6n) == Nat.add(Or.tally(xs, 6n), M.ones(w6)) : Nat}:
  Equal.trans(Nat, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, xs)), 6n), Or.tally(M.wake(w6, 6n, xs), 6n), Nat.add(Or.tally(xs, 6n), M.ones(w6)), Th.wake_same(w2, M.wake(w6, 6n, xs), 2n, 6n, {==}), Th.wake_more(w6, xs, 6n, {==}))

def tally_2(+w6: Bool, +w2: Bool, +xs: +List<Nat>) -> {Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, xs)), 2n) == Nat.add(Or.tally(xs, 2n), M.ones(w2)) : Nat}:
  Equal.trans(Nat, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, xs)), 2n), Nat.add(Or.tally(M.wake(w6, 6n, xs), 2n), M.ones(w2)), Nat.add(Or.tally(xs, 2n), M.ones(w2)), Th.wake_more(w2, M.wake(w6, 6n, xs), 2n, {==}),
    Equal.cong(Nat, Nat, n => Nat.add(n, M.ones(w2)), Or.tally(M.wake(w6, 6n, xs), 2n), Or.tally(xs, 2n), Th.wake_same(w6, xs, 6n, 2n, {==})))

def len_two(+w6: Bool, +w2: Bool, +xs: +List<Nat>) -> {M.len(M.wake(w2, 2n, M.wake(w6, 6n, xs))) == Nat.add(Nat.add(M.len(xs), M.ones(w6)), M.ones(w2)) : Nat}:
  Equal.trans(Nat, M.len(M.wake(w2, 2n, M.wake(w6, 6n, xs))), Nat.add(M.len(M.wake(w6, 6n, xs)), M.ones(w2)), Nat.add(Nat.add(M.len(xs), M.ones(w6)), M.ones(w2)), Th.wake_len(w2, M.wake(w6, 6n, xs), 2n),
    Equal.cong(Nat, Nat, n => Nat.add(n, M.ones(w2)), M.len(M.wake(w6, 6n, xs)), Nat.add(M.len(xs), M.ones(w6)), Th.wake_len(w6, xs, 6n)))

# A belt that got on the list by the feed is awake.
def in_moved(+a: Nat, +n: Nat, +w: Nat, +n0: Nat, +b: Nat, +ea: {b == Nat.add(a, w) : Nat}, +en: {Nat.add(n, w) == n0 : Nat}, +in: {Nat.add(a, n0) == 1n : Nat}) -> {Nat.add(b, n) == 1n : Nat}:
  %Equal.sym(Nat, b, Nat.add(a, w), ea) : {Nat.add(_, n) == 1n : Nat}
  A.le_antisym(Nat.add(Nat.add(a, w), n), 1n,
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.K{1n}}], [a, w, n, n0], (A.le_of_eq(Nat.add(n, w), n0, en), (A.le_of_eq(Nat.add(a, n0), 1n, in), Unit{})), {==}),
    T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{3n}}}], [a, w, n, n0], (A.le_of_eq(n0, Nat.add(n, w), Equal.sym(Nat, Nat.add(n, w), n0, en)), (A.le_of_eq(1n, Nat.add(a, n0), Equal.sym(Nat, Nat.add(a, n0), 1n, in)), Unit{})), {==}))

def len_moved(+len: Nat, +l0: Nat, +a: Nat, +a0: Nat, +wa: Nat, +b: Nat, +b0: Nat, +wb: Nat, +r: Nat, +el: {len == Nat.add(Nat.add(l0, wa), wb) : Nat}, +ea: {Nat.add(a, wa) == a0 : Nat}, +eb: {Nat.add(b, wb) == b0 : Nat},
  +le: T.Le(Nat.add(l0, Nat.add(a0, Nat.add(b0, r))), 8n)) -> T.Le(Nat.add(len, Nat.add(a, Nat.add(b, r))), 8n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{8n}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{7n}}, T.Claim{T.Plus{T.V{2n}, T.V{6n}}, T.V{8n}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{3n}}}}, T.K{8n}}], [len, a, b, r, l0, wa, wb, a0, b0], (A.le_of_eq(len, Nat.add(Nat.add(l0, wa), wb), el), (A.le_of_eq(Nat.add(a, wa), a0, ea), (A.le_of_eq(Nat.add(b, wb), b0, eb), (le, Unit{})))), {==})

def fuel_60(+len: Nat, +z: Nat, +le: T.Le(Nat.add(len, z), 8n)) -> T.Le(Nat.add(z, Nat.mul(2n, len)), 60n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.K{60n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{8n}}, T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{8n}}], [z, len], (le, (le, Unit{})), {==})

def same_in(+b: Nat, +a: Nat, +n: Nat, +e: {b == a : Nat}, +in: {Nat.add(a, n) == 1n : Nat}) -> {Nat.add(b, n) == 1n : Nat}:
  %Equal.sym(Nat, b, a, e) : {Nat.add(_, n) == 1n : Nat}
  in

def none_in(+a: Nat, +in: {a == 1n : Nat}) -> {Nat.add(a, 0n) == 1n : Nat}:
  %Equal.sym(Nat, a, 1n, in) : {Nat.add(_, 0n) == 1n : Nat}
  {==}

def two_has0(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2)) -> {Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 0n), 0n) == 1n : Nat}:
  none_in(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 0n), Equal.trans(Nat, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 0n), Or.tally(x_todo(x), 0n), 1n, tally_two(w6, w2, x_todo(x), 0n, {==}, {==}), listed_has0(x, dawn_list(f, x, dn))))

def two_has1(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2)) -> {Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 1n), 0n) == 1n : Nat}:
  none_in(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 1n), Equal.trans(Nat, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 1n), Or.tally(x_todo(x), 1n), 1n, tally_two(w6, w2, x_todo(x), 1n, {==}, {==}), listed_has1(x, dawn_list(f, x, dn))))

def two_in_coal(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2)) -> {Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 6n), Th.nods(Th.s_nap(s6))) == 1n : Nat}:
  in_moved(Or.tally(x_todo(x), 6n), Th.nods(Th.s_nap(s6)), M.ones(w6), Th.nods(Th.s_nap(x_coal(x))), Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 6n), tally_6(w6, w2, x_todo(x)), coal_nap(k6, f, x, s6, w6, g6), listed_in_coal(x, dawn_list(f, x, dn)))

def two_in_sand(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2)) -> {Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n), Th.nods(Th.s_nap(s2))) == 1n : Nat}:
  in_moved(Or.tally(x_todo(x), 2n), Th.nods(Th.s_nap(s2)), M.ones(w2), Th.nods(Th.s_nap(x_sand(x))), Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n), tally_2(w6, w2, x_todo(x)), sand_nap(k2, f, x, s2, w2, g2), listed_in_sand(x, dawn_list(f, x, dn)))

def two_in_out(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2)) -> {Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 4n), Th.nods(Th.s_nap(x_out(x)))) == 1n : Nat}:
  same_in(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 4n), Or.tally(x_todo(x), 4n), Th.nods(Th.s_nap(x_out(x))), tally_two(w6, w2, x_todo(x), 4n, {==}, {==}), listed_in_out(x, dawn_list(f, x, dn)))

def two_len(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2)) -> T.Le(Nat.add(M.len(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x)))), Th.dozing(In.with_sand(In.with_coal(dawn(x), s6), s2))), 8n):
  len_moved(M.len(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x)))), M.len(x_todo(x)), Th.nods(Th.s_nap(s6)), Th.nods(Th.s_nap(x_coal(x))), M.ones(w6), Th.nods(Th.s_nap(s2)), Th.nods(Th.s_nap(x_sand(x))), M.ones(w2), Nat.add(Th.nods(Th.s_nap(x_out(x))), Nat.add(Th.nods(x_n7(x)), Th.nods(x_n8(x)))), len_two(w6, w2, x_todo(x)), coal_nap(k6, f, x, s6, w6, g6), sand_nap(k2, f, x, s2, w2, g2), listed_len(x, dawn_list(f, x, dn)))

def two_ord(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2)) -> Th.Ord(60n, In.with_sand(In.with_coal(dawn(x), s6), s2), M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x)))):
  ({==}, (two_has0(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2), ({==}, (two_has1(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2), (A.le_of_eq(1n, Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 6n), Th.nods(Th.s_nap(s6))), Equal.sym(Nat, Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 6n), Th.nods(Th.s_nap(s6))), 1n, two_in_coal(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2))), (A.le_of_eq(Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 6n), Th.nods(Th.s_nap(s6))), 1n, two_in_coal(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2)), (A.le_of_eq(1n, Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n), Th.nods(Th.s_nap(s2))), Equal.sym(Nat, Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n), Th.nods(Th.s_nap(s2))), 1n, two_in_sand(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2))), (A.le_of_eq(Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n), Th.nods(Th.s_nap(s2))), 1n, two_in_sand(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2)), (A.le_of_eq(1n, Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 4n), Th.nods(Th.s_nap(x_out(x)))), Equal.sym(Nat, Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 4n), Th.nods(Th.s_nap(x_out(x)))), 1n, two_in_out(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2))), (A.le_of_eq(Nat.add(Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 4n), Th.nods(Th.s_nap(x_out(x)))), 1n, two_in_out(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2)), (Th.wake_all(w2, M.wake(w6, 6n, x_todo(x)), 2n, Th.wake_all(w6, x_todo(x), 6n, listed_known(x, dawn_list(f, x, dn)), {==}), {==}), (Unit{}, (two_len(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2), fuel_60(M.len(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x)))), Th.dozing(In.with_sand(In.with_coal(dawn(x), s6), s2)), two_len(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2)))))))))))))))

# ---- The other facts ----

def wait_dawn(fire: Bool, +made: Nat, +lag: Nat, +room: Nat, +h: St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(room, lag)))) -> Th.Wait(fire, False{}, made, False{}, lag, room):
  match fire:
    case True{}:
      h
    case False{}:
      h

def pot_dawn(+r: Nat, +h: Nat, +a: Nat, +b: Nat, +p: T.Le(Nat.add(Nat.mul(3n, r), h), Nat.add(Nat.add(a, Nat.mul(2n, b)), 24n))) -> T.Le(Nat.add(Nat.mul(3n, r), Nat.add(h, 0n)), Nat.add(Nat.add(Nat.add(a, 0n), Nat.mul(2n, Nat.add(b, 0n))), 24n)):
  T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Times{2n, T.Plus{T.V{3n}, T.K{0n}}}}, T.K{24n}}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}, T.K{24n}}}], [r, h, a, b], (p, Unit{}), {==})

def warm_least(+x: Nat, +j: Nat, +y: Nat, +few: T.Le(j, 120n), +is0: {Nat.add(x, j) == Nat.add(y, 0n) : Nat}, +w: T.Le(x, 478n)) -> T.Le(y, 598n):
  T.lin(T.Claim{T.V{0n}, T.K{598n}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{2n}, T.K{120n}}, T.Claim{T.V{1n}, T.K{478n}}], [y, x, j], (A.le_of_eq(Nat.add(y, 0n), Nat.add(x, j), Equal.sym(Nat, Nat.add(x, j), Nat.add(y, 0n), is0)), (few, (w, Unit{}))), {==})

def warm_dawn(-W: Data, +x: Nat, +k: Nat, +y: Nat, +few: T.Le(k, 3n), +is0: {Nat.add(x, Nat.mul(k, 40n)) == Nat.add(y, 0n) : Nat}, h: St.OneOf(W, T.Le(x, 478n))) -> St.OneOf(W, T.Le(y, 598n)):
  match h:
    case Inl{w}:
      Inl{w}
    case Inr{w}:
      Inr{warm_least(x, Nat.mul(k, 40n), y, A.mul_le_mul_r(k, 3n, 40n, few), is0, w)}

def two_draw_coal(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2), +hc: Nat, +hs: Nat, +ag: Nat, +fm: Firm(f), came: Arr.Arrival(x_gc(x), f_owed(f), Nat.mul(f_m(f), 40n), k6, hc, In.CoalShut(dock(f, x), Th.s_load(s6)))) -> Th.Drawing(env(f, x, hc, hs, ag), 40n, 798n, Th.e_ac(env(f, x, hc, hs, ag)), hc, Nat.add(Th.coal_x(In.with_sand(In.with_coal(dawn(x), s6), s2)), Th.works(In.with_sand(In.with_coal(dawn(x), s6), s2))), 7n, s6, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 6n)):
  drawing(env(f, x, hc, hs, ag), 40n, 798n, Th.e_ac(env(f, x, hc, hs, ag)), hc, Nat.add(Th.coal_x(In.with_sand(In.with_coal(dawn(x), s6), s2)), Th.works(In.with_sand(In.with_coal(dawn(x), s6), s2))), 7n, s6, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 6n),
    (%coal_more(k6, f, x, s6, w6, g6) : St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), 40n), 40n, 798n, Nat.add(Nat.mul(f_m(f), Th.coal_x(dawn(x))), x_gc(x)), hc, _, 8n, Dr.rear(Th.s_due(s6)))
      coal_going(f, x, k6, s6, w6, hc, fm, dn, g6, came)),
    no => coal_same(k6, f, x, s6, w6, g6, dawn_lc(f, x, dn), no),
    waits(Dr.many(Th.s_due(s6)), Th.s_nap(s6), Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 6n), two_in_coal(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2), Th.lane_nap(f_o(f), f_v(f), 5n, 12n, M.Coal{}, s6, coal_lane(k6, f, x, s6, w6, dawn_coal(f, x, dn), g6))))

def two_draw_sand(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2), +hc: Nat, +hs: Nat, +ag: Nat, +fm: Firm(f), came: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k2, hs, In.SandShut(dock(f, x), Th.s_load(s2)))) -> Th.Drawing(env(f, x, hc, hs, ag), 20n, 458n, Th.e_as_(env(f, x, hc, hs, ag)), hs, Nat.add(Th.sand_x(In.with_sand(In.with_coal(dawn(x), s6), s2)), Th.works(In.with_sand(In.with_coal(dawn(x), s6), s2))), 17n, s2, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n)):
  drawing(env(f, x, hc, hs, ag), 20n, 458n, Th.e_as_(env(f, x, hc, hs, ag)), hs, Nat.add(Th.sand_x(In.with_sand(In.with_coal(dawn(x), s6), s2)), Th.works(In.with_sand(In.with_coal(dawn(x), s6), s2))), 17n, s2, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n),
    (%sand_more(k2, f, x, s2, w2, g2) : St.Going(f_m(f), f_owed(f), Nat.mul(f_m(f), 20n), 20n, 458n, Nat.add(Nat.mul(f_m(f), Th.sand_x(dawn(x))), x_gs(x)), hs, _, 18n, Dr.rear(Th.s_due(s2)))
      sand_going(f, x, k2, s2, w2, hs, fm, dn, g2, came)),
    no => sand_same(k2, f, x, s2, w2, g2, dawn_ls(f, x, dn), no),
    waits(Dr.many(Th.s_due(s2)), Th.s_nap(s2), Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n), two_in_sand(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2), Th.lane_nap(f_o(f), f_u(f), 12n, 28n, M.Sand{}, s2, sand_lane(k2, f, x, s2, w2, dawn_sand(f, x, dn), g2))))

def two_warm(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2)) -> St.OneOf({B.warm_of(tick(x)) == True{} : Bool}, T.Le(Th.coal_x(In.with_sand(In.with_coal(dawn(x), s6), s2)), 598n)):
  warm_dawn({x_warm(x) == True{} : Bool}, Th.coal_x(dawn(x)), k6, Th.coal_x(In.with_sand(In.with_coal(dawn(x), s6), s2)), coal_few(k6, f, x, s6, w6, g6), coal_more(k6, f, x, s6, w6, g6), dawn_warm(f, x, dn))

# ---- How long ago sand came ----

# ag: the age that the tick starts with. Its steps are few and paid for.
def Young2(+f: Fix, +x: Past, +s: Th.Strip, +hs: Nat, +ag: Nat) -> Data:
  M.Both(T.Le(ag, 18n), M.Both(T.Le(Nat.mul(ag, f_owed(f)), hs), St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, Gb.Young(ladder(ag), Th.s_load(s)))))

def below_12(+g: U32, +x: U32, +t: U32, +e: {U32.is_le(g, x) == False{} : Bool}, +le: T.Below(g, t)) -> T.Below(x, t):
  T.val_le(x, t, A.le_trans(T.val(x), T.val(g), T.val(t), A.le_trans(T.val(x), 1n+T.val(x), T.val(g), A.le_succ(T.val(x)), T.nle_val(g, x, e)), T.le_val(g, t, le)))

def closed_12(+load: M.Load, +c: In.Close(load)) -> Gb.Young(ladder(12n), load):
  Gb.low_young(load, 225486168, {==}, below_12(M.gap(), Dr.lowest(load), 225486168, c, {==}))

# With less than a belt's worth of credit the item is young still.
def few_steps(+a: Nat, +owed: Nat, +g: Nat, +h: Nat, +q: Nat, +k: Nat, +paid: T.Le(Nat.mul(a, owed), Nat.add(g, owed)), +more: T.Le(Nat.add(g, owed), Nat.add(h, 0n)), +less: T.Le(1n+h, q), +least: T.Le(q, Nat.mul(19n, owed)), +big: T.Le(19n, a)) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}, T.Claim{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{0n}}], [ Nat.mul(19n, owed), Nat.mul(a, owed), g, owed, h, q], (A.mul_le_mul_r(19n, a, owed, big), (paid, (more, (less, (least, Unit{}))))), {==}))

def paid_on(+z: Nat, +g: Nat, +h: Nat, +paid: T.Le(z, g), +more: T.Le(g, Nat.add(h, 0n))) -> T.Le(z, h):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.K{0n}}}], [z, h, g], (paid, (more, Unit{})), {==})

def paid_12(+owed: Nat, +q: Nat, +h: Nat, +slow: T.Le(Nat.mul(13n, owed), q), +more: T.Le(q, h)) -> T.Le(Nat.mul(12n, owed), h):
  A.le_trans(Nat.mul(12n, owed), Nat.mul(13n, owed), h, A.mul_le_mul_r(12n, 13n, owed, {==}), A.le_trans(Nat.mul(13n, owed), q, h, slow, more))

def age_keep(+f: Fix, +x: Past, +hs: Nat, +a: T.Le(x_age(x), 19n), +y: Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), +paid: T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f))), +more: T.Le(Nat.add(x_gs(x), f_owed(f)), Nat.add(hs, 0n)),
  +less: T.Le(1n+hs, Nat.mul(f_m(f), 20n)), +fm: Firm(f), x0: {Nat.is_le(x_age(x), 18n) == True{} : Bool} | {Nat.is_le(19n, x_age(x)) == True{} : Bool}) -> Sigma<&2, &2, Nat, +ag => Young2(f, x, x_sand(x), hs, ag)>:
  match x0:
    case Inl{z}:
      (x_age(x), (z, (paid_on(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f)), hs, paid, more), Inr{y})))
    case Inr{z}:
      Empty.absurd(Sigma<&2, &2, Nat, +ag => Young2(f, x, x_sand(x), hs, ag)>, few_steps(x_age(x), f_owed(f), x_gs(x), hs, Nat.mul(f_m(f), 20n), 0n, paid, more, less, firm_least(f, fm), z))

def age_shut(+f: Fix, +x: Past, +hs: Nat, +fm: Firm(f), +c: In.Close(Th.s_load(x_sand(x))), +more: T.Le(Nat.mul(f_m(f), 20n), hs)) -> Sigma<&2, &2, Nat, +ag => Young2(f, x, x_sand(x), hs, ag)>:
  (12n, ({==}, (paid_12(f_owed(f), Nat.mul(f_m(f), 20n), hs, firm_sand(f, fm), more), Inr{closed_12(Th.s_load(x_sand(x)), c)})))

def shut_only(+f: Fix, +x: Past, y: In.SandShut(dock(f, x), Th.s_load(x_sand(x)))) -> In.Close(Th.s_load(x_sand(x))):
  match y:
    case Inl{z}:
      (z1, z2) = z
      z1
    case Inr{z}:
      not_less(Arr.room(Th.s_load(x_sand(x))), In.Close(Th.s_load(x_sand(x))), z)

def split_18(+a: Nat, x: T.Le(a, 18n) | {Nat.is_lt(18n, a) == True{} : Bool}) -> T.Le(a, 18n) | T.Le(19n, a):
  match x:
    case Inl{z}:
      Inl{z}
    case Inr{z}:
      Inr{A.succ_le_of_lt(18n, a, z)}

def age_mid(+f: Fix, +x: Past, +hs: Nat, +fm: Firm(f), +a: T.Le(x_age(x), 19n), +y: Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), +paid: T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f))), +more: T.Le(Nat.add(x_gs(x), f_owed(f)), Nat.add(hs, 0n)),
  +c: In.Close(Th.s_load(x_sand(x))), z: {Nat.is_le(Nat.mul(f_m(f), 20n), hs) == True{} : Bool} | {Nat.is_lt(hs, Nat.mul(f_m(f), 20n)) == True{} : Bool}) -> Sigma<&2, &2, Nat, +ag => Young2(f, x, x_sand(x), hs, ag)>:
  match z:
    case Inl{w}:
      age_shut(f, x, hs, fm, c, w)
    case Inr{w}:
      age_keep(f, x, hs, a, y, paid, more, A.succ_le_of_lt(hs, Nat.mul(f_m(f), 20n), w), fm, split_18(x_age(x), A.le_or_gt(x_age(x), 18n)))

def age_free(+f: Fix, +x: Past, +hs: Nat, +fm: Firm(f), +a: T.Le(x_age(x), 19n), +y: Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), +paid: T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f))), +more: T.Le(Nat.add(x_gs(x), f_owed(f)), Nat.add(hs, 0n)),
  z: T.Le(1n+hs, Nat.mul(f_m(f), 20n)) | In.SandShut(dock(f, x), Th.s_load(x_sand(x)))) -> Sigma<&2, &2, Nat, +ag => Young2(f, x, x_sand(x), hs, ag)>:
  match z:
    case Inl{w}:
      age_keep(f, x, hs, a, y, paid, more, w, fm, split_18(x_age(x), A.le_or_gt(x_age(x), 18n)))
    case Inr{w}:
      age_mid(f, x, hs, fm, a, y, paid, more, shut_only(f, x, w), A.le_or_gt(Nat.mul(f_m(f), 20n), hs))

def five_q(+q: Nat, +h: Nat, +e: {h == Nat.mul(5n, q) : Nat}) -> T.Le(q, h):
  %Equal.sym(Nat, h, Nat.mul(5n, q), e) : T.Le(q, _)
  T.lin(T.Claim{T.V{0n}, T.Times{5n, T.V{0n}}}, [], [q], Unit{}, {==})

def age_some(+f: Fix, +x: Past, +hs: Nat, +fm: Firm(f), +z: M.Both(T.Le(x_age(x), 19n), M.Both(Gb.Young(ladder(x_age(x)), Th.s_load(x_sand(x))), T.Le(Nat.mul(x_age(x), f_owed(f)), Nat.add(x_gs(x), f_owed(f))))),
  c: (T.Le(Nat.add(x_gs(x), f_owed(f)), Nat.add(hs, 0n)) & (({hs == 0n : Nat} | T.Le(Nat.add(hs, 0n), Nat.add(x_gs(x), f_owed(f)))) & (T.Le(1n+hs, Nat.mul(f_m(f), 20n)) | In.SandShut(dock(f, x), Th.s_load(x_sand(x)))))) |
    ({hs == Nat.mul(5n, Nat.mul(f_m(f), 20n)) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(f_m(f), 20n)), 0n), Nat.add(x_gs(x), f_owed(f))) & In.SandShut(dock(f, x), Th.s_load(x_sand(x)))))) -> Sigma<&2, &2, Nat, +ag => Young2(f, x, x_sand(x), hs, ag)>:
  (+a, z2) = z
  (+y, +paid) = z2
  match c:
    case Inl{u}:
      (+u1, u2) = u
      (u3, u4) = u2
      age_free(f, x, hs, fm, a, y, paid, u1, u4)
    case Inr{u}:
      (+u1, u2) = u
      (u3, u4) = u2
      age_shut(f, x, hs, fm, shut_only(f, x, u4), five_q(Nat.mul(f_m(f), 20n), hs, u1))

def age_none(+f: Fix, +x: Past, +hs: Nat, +fm: Firm(f), +ad: Aged(f, x), came: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), 0n, hs, In.SandShut(dock(f, x), Th.s_load(x_sand(x))))) -> Sigma<&2, &2, Nat, +ag => Young2(f, x, x_sand(x), hs, ag)>:
  match ad came:
    case Inl{+z} c:
      (n, d) = z
      (0n, ({==}, (A.zero_le(hs), Inl{n})))
    case Inr{+z} c:
      (c1, c2) = c
      age_some(f, x, hs, fm, z, c2)

def age_on(k: Nat, +f: Fix, +x: Past, +hs: Nat, +s: Th.Strip, +woke: Bool, +fm: Firm(f), +ad: Aged(f, x), +gr: In.SandGrew(dock(f, x), k, s, woke), came: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k, hs, In.SandShut(dock(f, x), Th.s_load(s)))) -> Sigma<&2, &2, Nat, +ag => Young2(f, x, s, hs, ag)>:
  match k:
    case 0n:
      %Equal.sym(Th.Strip, s, x_sand(x), M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr)) : Sigma<&2, &2, Nat, +ag => Young2(f, x, _, hs, ag)>
      age_none(f, x, hs, fm, ad, (%M.fst({s == x_sand(x) : Th.Strip}, {woke == False{} : Bool}, gr) : Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), 0n, hs, In.SandShut(dock(f, x), Th.s_load(_)))
        came))
    case 1n++m:
      (0n, ({==}, (A.zero_le(hs), Inr{In.sandnew_young(dock(f, x), 1n+m, s, woke, gr)})))

def age_dawn(+y0: U32, +y1: U32, +s: Th.Strip, +ahead: Nat, x: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, Gb.Young(y0, Th.s_load(s))), w: St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, T.Le(1n, ahead))) -> Th.Age(y0, y1, s, ahead):
  match x w:
    case Inl{e} z:
      Inl{e}
    case Inr{y} Inl{e}:
      Inl{e}
    case Inr{y} Inr{z}:
      Inr{Inr{(y, z)}}

def shy_19(a: Nat, +le: T.Le(a, 19n)) -> T.Below(ladder(a), M.side_gap()):
  match a:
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
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n:
      {==}
    case 20n+b:
      Empty.absurd(T.Below(ladder(20n+b), M.side_gap()), A.false_true(le))

def step_18(a: Nat, +le: T.Le(a, 18n)) -> Gb.Step(ladder(a), 18790482, ladder(1n+a)):
  match a:
    case 0n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 1n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 2n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 3n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 4n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 5n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 6n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 7n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 8n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 9n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 10n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 11n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 12n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 13n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 14n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 15n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 16n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 17n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 18n:
      ({==}, ({==}, ({==}, ({==}, {==}))))
    case 19n+b:
      Empty.absurd(Gb.Step(ladder(19n+b), 18790482, ladder(1n+(19n+b))), A.false_true(le))

def shut_low(+low: U32, +le: T.Below(low, M.side_gap())) -> {M.open(low, True{}) == False{} : Bool}:
  Th.shut_side(U32.is_lt(M.side_gap(), low), M.side_gap(), low, {==}, le)

# Smelter 0 can't put silicon onto the belt with the sand.
def seal_dawn(+f: Fix, +x: Past, +s: Th.Strip, +k: Nat, +is0: {Dr.many(Th.s_due(s)) == Nat.add(Dr.many(Th.s_due(x_sand(x))), k) : Nat}, +sl: {Th.s_low(s) == Th.s_low(x_sand(x)) : U32}, +lo: {Th.s_low(x_sand(x)) == Dr.lowest(Th.s_load(x_sand(x))) : U32},
  +la: Th.Lane(f_o(f), f_u(f), 12n, 28n, M.Sand{}, x_sand(x)), ad: Aged(f, x)) -> Th.Seal(pot(x_a(x)), s):
  match ad:
    case Inl{z}:
      (n, d) = z
      Inl{d}
    case Inr{z}:
      (+a, z2) = z
      (+y, paid) = z2
      Inr{((%Equal.sym(Nat, Dr.many(Th.s_due(s)), Nat.add(Dr.many(Th.s_due(x_sand(x))), k), is0) : T.Le(1n, _)
          A.le_trans(1n, Dr.many(Th.s_due(x_sand(x))), Nat.add(Dr.many(Th.s_due(x_sand(x))), k), Th.young_many(f_o(f), f_u(f), 12n, M.Sand{}, Th.s_due(x_sand(x)), Th.s_load(x_sand(x)), ladder(x_age(x)), Th.lane_row(f_o(f), f_u(f), 12n, 28n, M.Sand{}, x_sand(x), la), y), A.le_add_r(Dr.many(Th.s_due(x_sand(x))), k))),
        (%Equal.sym(U32, Th.s_low(s), Th.s_low(x_sand(x)), sl) : {M.open(_, True{}) == False{} : Bool}
          (%Equal.sym(U32, Th.s_low(x_sand(x)), Dr.lowest(Th.s_load(x_sand(x))), lo) : {M.open(_, True{}) == False{} : Bool}
            shut_low(Dr.lowest(Th.s_load(x_sand(x))), T.below_trans(Dr.lowest(Th.s_load(x_sand(x))), ladder(x_age(x)), M.side_gap(), Gb.young_low(Th.s_load(x_sand(x)), ladder(x_age(x)), y), shy_19(x_age(x), a))))))}

# After both feeds the tick can start.
def fed_facts(+f: Fix, +x: Past, +k6: Nat, +s6: Th.Strip, +w6: Bool, +k2: Nat, +s2: Th.Strip, +w2: Bool, +dn: Dawn(f, x), +g6: In.CoalGrew(dock(f, x), k6, s6, w6), +g2: In.SandGrew(dock(f, x), k2, s2, w2), +hc: Nat, +hs: Nat, +ag: Nat, +fm: Firm(f), +yg: Young2(f, x, s2, hs, ag), cc: Arr.Arrival(x_gc(x), f_owed(f), Nat.mul(f_m(f), 40n), k6, hc, In.CoalShut(dock(f, x), Th.s_load(s6))), cs: Arr.Arrival(x_gs(x), f_owed(f), Nat.mul(f_m(f), 20n), k2, hs, In.SandShut(dock(f, x), Th.s_load(s2)))) -> Th.Facts(env(f, x, hc, hs, ag), 60n, In.with_sand(In.with_coal(dawn(x), s6), s2), M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x)))):
  (pot_ready(f_t(f), x_a(x), dawn_a(f, x, dn)),
    (pot_ready(f_t(f), x_b(x), dawn_b(f, x, dn)),
    (Inl{{==}},
    (two_warm(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2),
    (coal_lane(k6, f, x, s6, w6, dawn_coal(f, x, dn), g6),
    (sand_lane(k2, f, x, s2, w2, dawn_sand(f, x, dn), g2),
    (dawn_out(f, x, dn),
    (two_draw_coal(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2, hc, hs, ag, fm, cc),
    (two_draw_sand(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2, hc, hs, ag, fm, cs),
    (coal_apart(k6, f, x, s6, w6, dawn_pc(f, x, dn), g6),
    (sand_apart(k2, f, x, s2, w2, dawn_ps(f, x, dn), g2),
    (age_dawn(ladder(ag), ladder(1n+ag), s2, Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n), M.snd(T.Le(Nat.mul(ag, f_owed(f)), hs), St.OneOf({Dr.many(Th.s_due(s2)) == 0n : Nat}, Gb.Young(ladder(ag), Th.s_load(s2))), M.snd(T.Le(ag, 18n), M.Both(T.Le(Nat.mul(ag, f_owed(f)), hs), St.OneOf({Dr.many(Th.s_due(s2)) == 0n : Nat}, Gb.Young(ladder(ag), Th.s_load(s2)))), yg)), waits(Dr.many(Th.s_due(s2)), Th.s_nap(s2), Or.tally(M.wake(w2, 2n, M.wake(w6, 6n, x_todo(x))), 2n), two_in_sand(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2), Th.lane_nap(f_o(f), f_u(f), 12n, 28n, M.Sand{}, s2, sand_lane(k2, f, x, s2, w2, dawn_sand(f, x, dn), g2)))),
    (seal_dawn(f, x, s2, k2, sand_many(k2, f, x, s2, w2, g2), sand_low(k2, f, x, s2, w2, g2), dawn_ls(f, x, dn), dawn_sand(f, x, dn), dawn_age(f, x, dn)),
    ((dawn_fit(f, x, dn), (dawn_lo(f, x, dn), (pot_dawn(Th.s_room(x_out(x)), Nat.add(Nat.mul(40n, c_made(x_a(x))), Nat.mul(80n, c_made(x_b(x)))), c_left(x_a(x)), c_left(x_b(x)), dawn_pot(f, x, dn)), ({==}, Inl{{==}})))),
    (wait_dawn(B.fire_of(tick(x)), c_made(x_a(x)), 1n+B.rem5(x_clock(x)), Th.s_room(x_out(x)), dawn_wa(f, x, dn)),
    (wait_dawn(B.fire_of(tick(x)), c_made(x_b(x)), 1n+B.rem5(x_clock(x)), Th.s_room(x_out(x)), dawn_wb(f, x, dn)),
    (dawn_kept(f, x, dn),
    two_ord(f, x, k6, s6, w6, k2, s2, w2, dn, g6, g2))))))))))))))))))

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

def step_at(+y: U32, +y1: U32, +z: U32, +z1: U32, +s: U32, +a: {y == y1 : U32}, +b: {z == z1 : U32}, h: Gb.Step(y, s, z)) -> Gb.Step(y1, s, z1):
  %a : Gb.Step(_, s, z1)
  %b : Gb.Step(y, s, _)
  h

def gear_at(+e: Th.Env, +f: Fix, +ag: Nat, +o: {f_o(f) == Th.e_o(e) : U32}, +g: {f_g(f) == Th.e_g(e) : U32}, +v: {f_v(f) == Th.e_v(e) : Nat}, +u: {f_u(f) == Th.e_u(e) : Nat}, +y0: {ladder(ag) == Th.e_y0(e) : U32}, +y1: {ladder(1n+ag) == Th.e_y1(e) : U32},
  +wd: Dr.Wide(Th.e_o(e), Th.e_v(e), 5n, 12n), +br: Dr.Wide(Th.e_o(e), Th.e_u(e), 12n, 28n), +lag: T.Le(Th.e_lag(e), 5n), +mk: Gb.Marks(Th.e_o(e), Th.e_g(e), Th.e_gg(e), Th.e_qq(e), Th.e_pp(e)), +sd: {M.side_gap() == Th.e_sg(e) : U32},
  +fr: T.Le(Nat.add(1n+T.val(Th.e_sg(e)), Nat.mul(8n, Th.e_u(e))), T.val(Th.e_o(e))), +md: M.Both({M.entry(True{}) == Th.e_md(e) : U32}, Dr.Near(Th.e_o(e), Th.e_md(e), Nat.mul(16n, Th.e_u(e)))), +sh: T.Below(Th.e_y1(e), M.side_gap()),
  +st: Gb.Step(ladder(ag), 18790482, ladder(1n+ag)), +fm: Firm(f)) -> Th.Gear(e):
  (speed_at(Th.e_o(e), f_o(f), Th.e_g(e), f_g(f), 43003360, Th.e_v(e), f_v(f), 5n, o, g, v, firm_quick(f, fm)), (wd, (speed_at(Th.e_o(e), f_o(f), Th.e_g(e), f_g(f), 18790482, Th.e_u(e), f_u(f), 12n, o, g, u, firm_slow(f, fm)), (br, (lag, (mk, (sd, (fr, (md, (step_at(ladder(ag), Th.e_y0(e), ladder(1n+ag), Th.e_y1(e), 18790482, y0, y1, st), sh))))))))))

def gear_dawn(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +ag: Nat, +fm: Firm(f), +a18: T.Le(ag, 18n)) -> Th.Gear(env(f, x, hc, hs, ag)):
  gear_at(env(f, x, hc, hs, ag), f, ag, {==}, {==}, {==}, {==}, {==}, {==}, firm_qwide(f, fm), firm_swide(f, fm), rem_most(x_clock(x)), firm_marks(f, fm), firm_side(f, fm), firm_far(f, fm), firm_mid(f, fm), shy_19(1n+ag, a18), step_18(ag, a18), fm)

def coal_firm(+f: Fix, +x: Past, +fm: Firm(f), +dn: Dawn(f, x)) -> In.CoalFirm(dock(f, x)):
  (firm_qwide(f, fm), (Gb.marks_gap(f_o(f), f_g(f), f_gg(f), f_qq(f), f_pp(f), firm_marks(f, fm)), (firm_seven(f, fm), (firm_marks(f, fm), (firm_rq(f, fm), (dawn_coal(f, x, dn), (dawn_lc(f, x, dn), (dawn_pc(f, x, dn), {==}))))))))

def sand_firm(+f: Fix, +x: Past, +fm: Firm(f), +dn: Dawn(f, x)) -> In.SandFirm(dock(f, x)):
  (firm_swide(f, fm), (Gb.marks_gap(f_o(f), f_g(f), f_gg(f), f_qq(f), f_pp(f), firm_marks(f, fm)), (firm_teen(f, fm), (firm_marks(f, fm), (firm_rs(f, fm), (dawn_sand(f, x, dn), (dawn_ls(f, x, dn), (dawn_ps(f, x, dn), {==}))))))))
