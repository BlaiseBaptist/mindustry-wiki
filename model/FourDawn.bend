import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourFacts.bend as Ff
import ./FourFeed.bend as Fe
import ./FourNight.bend as Fn
import ./FourOrder.bend as Fo
import ./FourSums.bend as Su
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# The 24-tile print between two ticks, and the facts of a tick after its feeds.

# What never changes. owed / m: the work a tick asks, o, g, v: the belts.

type Fix is Data:
  Fix{t: M.Timing, l: B.Luck, m: Nat, owed: Nat, o: U32, g: U32, v: Nat}

def f_t(x: Fix) -> M.Timing:
  match x:
    case Fix{t, l, m, owed, o, g, v}:
      t

def f_l(x: Fix) -> B.Luck:
  match x:
    case Fix{t, l, m, owed, o, g, v}:
      l

def f_m(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v}:
      m

def f_owed(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v}:
      owed

def f_o(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v}:
      o

def f_g(x: Fix) -> U32:
  match x:
    case Fix{t, l, m, owed, o, g, v}:
      g

def f_v(x: Fix) -> Nat:
  match x:
    case Fix{t, l, m, owed, o, g, v}:
      v

# z: the print as the last tick left it, b: the beat of the tick to come, gc, gs: the
# credit of the two ores, h0: the work done and not yet sold.

type Past is Data:
  Past{z: F.Z, b: F.Beat, todo: +List<Nat>, gc: Nat, gs: Nat, h0: Nat, clock: Nat}

def p_z(x: Past) -> F.Z:
  match x:
    case Past{z, b, todo, gc, gs, h0, clock}:
      z

def p_b(x: Past) -> F.Beat:
  match x:
    case Past{z, b, todo, gc, gs, h0, clock}:
      b

def p_todo(x: Past) -> +List<Nat>:
  match x:
    case Past{z, b, todo, gc, gs, h0, clock}:
      todo

def p_gc(x: Past) -> Nat:
  match x:
    case Past{z, b, todo, gc, gs, h0, clock}:
      gc

def p_gs(x: Past) -> Nat:
  match x:
    case Past{z, b, todo, gc, gs, h0, clock}:
      gs

def p_h0(x: Past) -> Nat:
  match x:
    case Past{z, b, todo, gc, gs, h0, clock}:
      h0

def p_clock(x: Past) -> Nat:
  match x:
    case Past{z, b, todo, gc, gs, h0, clock}:
      clock

def fresh_pot(+p: F.Pot) -> F.Pot:
  F.Pot{F.p_coal(p), F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), False{}, 0n, F.p_prog(p)}

def fresh_tank(+k: F.Tank) -> F.Tank:
  F.Tank{F.k_n(k), F.k_take(k), F.k_turn(k), False{}}

# Nothing is visited yet.
def fresh(+z: F.Z) -> F.Z:
  F.Z{fresh_pot(F.z_a(z)), fresh_pot(F.z_c(z)), fresh_pot(F.z_d(z)), fresh_pot(F.z_e(z)), fresh_tank(F.z_p(z)), fresh_tank(F.z_q(z)), fresh_tank(F.z_x(z)), fresh_tank(F.z_y(z)),
    F.z_f1(z), F.z_f2(z), F.z_h1(z), F.z_h2(z), F.z_n3(z), F.z_n4(z), Nil{}, 0n}

def dawn(+x: Past) -> F.Z:
  fresh(p_z(x))

def coal_of(+z: F.Z) -> Nat:
  Su.coal_all(Ff.coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), Ff.lefts(z))

def sand_of(+z: F.Z) -> Nat:
  Su.sand_all(Ff.sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), Ff.lefts(z))

def coal_worth(+f: Fix) -> Nat:
  Nat.mul(f_m(f), 40n)

def sand_worth(+f: Fix) -> Nat:
  Nat.mul(f_m(f), 20n)

def fire_at(+c: Nat) -> Bool:
  Nat.is_eq(B.rem5(B.later(c)), 0n)

# Ticks from the tick after clock c to the next offer.
def phase_at(+c: Nat) -> Nat:
  Nat.sub(4n, B.rem5(B.later(c)))

def tick(+x: Past) -> B.Tick:
  B.tick_of(B.later(p_clock(x)), F.had_of(p_b(x)))

# hc, hs: the credit after the feeds, kc, ks: the items that came in.
def env(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat) -> Ff.Env:
  Ff.Env{f_t(f), f_l(f), p_b(x), tick(x), fire_at(p_clock(x)), f_o(f), f_g(f), f_v(f), phase_at(p_clock(x)), p_h0(x),
    Su.coal_all(Ff.coals(p_z(x)), F.k_n(F.z_p(p_z(x))), Nat.add(kc, F.k_n(F.z_x(p_z(x)))), Ff.lefts(p_z(x))), Nat.add(hc, Fn.uses(p_b(x), f_owed(f))), Nat.mul(5n, coal_worth(f)),
    Su.sand_all(Ff.sands(p_z(x)), F.k_n(F.z_q(p_z(x))), Nat.add(ks, F.k_n(F.z_y(p_z(x)))), Ff.lefts(p_z(x))), Nat.add(hs, Fn.uses(p_b(x), f_owed(f))), Nat.mul(5n, sand_worth(f)),
    [F.p_prog(F.z_a(p_z(x))), F.p_prog(F.z_c(p_z(x))), F.p_prog(F.z_d(p_z(x))), F.p_prog(F.z_e(p_z(x)))]}

def fed(+x: Past, +kc: Nat, +g1: B.Sides, +g2: B.Sides, +ks: Nat, +g3: B.Sides, +g4: B.Sides) -> F.Z:
  Fe.grow(En.Sand{}, ks, g3, g4, Fe.grow(En.Coal{}, kc, g1, g2, dawn(x)))

def Dawn(+f: Fix, +x: Past) -> Data:
  M.Both(Ff.PotOk(f_t(f), fresh_pot(F.z_a(p_z(x)))), M.Both(Ff.PotOk(f_t(f), fresh_pot(F.z_c(p_z(x)))), M.Both(Ff.PotOk(f_t(f), fresh_pot(F.z_d(p_z(x)))), M.Both(Ff.PotOk(f_t(f), fresh_pot(F.z_e(p_z(x)))), M.Both(Fn.CoalEnd(p_b(x), Ff.coals(p_z(x)), F.k_n(F.z_p(p_z(x))), Ff.lefts(p_z(x))), M.Both(Fn.CoalWait(p_b(x), p_gc(x), f_owed(f), coal_worth(f), F.k_n(F.z_x(p_z(x))), coal_of(p_z(x))), M.Both(M.Both(T.Le(F.k_n(F.z_p(p_z(x))), 10n), T.Le(F.k_n(F.z_x(p_z(x))), 10n)), M.Both(T.Le(p_gc(x), Nat.mul(5n, coal_worth(f))), M.Both(Fn.SandEnd(p_b(x), Ff.sands(p_z(x)), F.k_n(F.z_q(p_z(x))), Ff.lefts(p_z(x))), M.Both(Fn.SandWait(p_b(x), p_gs(x), f_owed(f), sand_worth(f), F.k_n(F.z_y(p_z(x))), sand_of(p_z(x))), M.Both(M.Both(T.Le(F.k_n(F.z_q(p_z(x))), 10n), T.Le(F.k_n(F.z_y(p_z(x))), 10n)), M.Both(T.Le(p_gs(x), Nat.mul(5n, sand_worth(f))), M.Both(Fn.Halves(fire_at(p_clock(x)), phase_at(p_clock(x)), F.p_made(F.z_a(p_z(x))), F.p_made(F.z_c(p_z(x))), F.p_left(F.z_a(p_z(x))), F.p_left(F.z_c(p_z(x))), 0n, 0n, Dr.rear(F.s_due(F.z_h1(p_z(x)))), L.count(p_todo(x), 8n)), M.Both(Fn.Halves(fire_at(p_clock(x)), phase_at(p_clock(x)), F.p_made(F.z_d(p_z(x))), F.p_made(F.z_e(p_z(x))), F.p_left(F.z_d(p_z(x))), F.p_left(F.z_e(p_z(x))), 0n, 0n, Dr.rear(F.s_due(F.z_h2(p_z(x)))), L.count(p_todo(x), 9n)), M.Both(Fb.Lane(f_o(f), f_v(f), F.z_h1(p_z(x))), M.Both(Fb.Lane(f_o(f), f_v(f), F.z_h2(p_z(x))), M.Both(Su.Books(f_t(f), p_h0(x), 0n, Ff.lefts(p_z(x)), 0n, Nat.add(F.p_made(F.z_a(p_z(x))), F.p_made(F.z_c(p_z(x)))), Nat.add(F.p_made(F.z_d(p_z(x))), F.p_made(F.z_e(p_z(x)))), Dr.many(F.s_due(F.z_h1(p_z(x)))), Dr.many(F.s_due(F.z_h2(p_z(x))))), M.Both(Fo.Ord(p_todo(x), Nil{}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, F.s_nap(F.z_h1(p_z(x))), F.s_nap(F.z_h2(p_z(x))), F.z_n3(p_z(x)), F.z_n4(p_z(x))), T.Le(p_clock(x), 19n)))))))))))))))))))

def dawn_a(+f: Fix, +x: Past, all: Dawn(f, x)) -> Ff.PotOk(f_t(f), fresh_pot(F.z_a(p_z(x)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x0

def dawn_c(+f: Fix, +x: Past, all: Dawn(f, x)) -> Ff.PotOk(f_t(f), fresh_pot(F.z_c(p_z(x)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x1

def dawn_d(+f: Fix, +x: Past, all: Dawn(f, x)) -> Ff.PotOk(f_t(f), fresh_pot(F.z_d(p_z(x)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x2

def dawn_e(+f: Fix, +x: Past, all: Dawn(f, x)) -> Ff.PotOk(f_t(f), fresh_pot(F.z_e(p_z(x)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x3

def dawn_coal_end(+f: Fix, +x: Past, all: Dawn(f, x)) -> Fn.CoalEnd(p_b(x), Ff.coals(p_z(x)), F.k_n(F.z_p(p_z(x))), Ff.lefts(p_z(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x4

def dawn_coal_wait(+f: Fix, +x: Past, all: Dawn(f, x)) -> Fn.CoalWait(p_b(x), p_gc(x), f_owed(f), coal_worth(f), F.k_n(F.z_x(p_z(x))), coal_of(p_z(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x5

def dawn_coal_ten(+f: Fix, +x: Past, all: Dawn(f, x)) -> M.Both(T.Le(F.k_n(F.z_p(p_z(x))), 10n), T.Le(F.k_n(F.z_x(p_z(x))), 10n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x6

def dawn_coal_top(+f: Fix, +x: Past, all: Dawn(f, x)) -> T.Le(p_gc(x), Nat.mul(5n, coal_worth(f))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x7

def dawn_sand_end(+f: Fix, +x: Past, all: Dawn(f, x)) -> Fn.SandEnd(p_b(x), Ff.sands(p_z(x)), F.k_n(F.z_q(p_z(x))), Ff.lefts(p_z(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x8

def dawn_sand_wait(+f: Fix, +x: Past, all: Dawn(f, x)) -> Fn.SandWait(p_b(x), p_gs(x), f_owed(f), sand_worth(f), F.k_n(F.z_y(p_z(x))), sand_of(p_z(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x9

def dawn_sand_ten(+f: Fix, +x: Past, all: Dawn(f, x)) -> M.Both(T.Le(F.k_n(F.z_q(p_z(x))), 10n), T.Le(F.k_n(F.z_y(p_z(x))), 10n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x10

def dawn_sand_top(+f: Fix, +x: Past, all: Dawn(f, x)) -> T.Le(p_gs(x), Nat.mul(5n, sand_worth(f))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x11

def dawn_west(+f: Fix, +x: Past, all: Dawn(f, x)) -> Fn.Halves(fire_at(p_clock(x)), phase_at(p_clock(x)), F.p_made(F.z_a(p_z(x))), F.p_made(F.z_c(p_z(x))), F.p_left(F.z_a(p_z(x))), F.p_left(F.z_c(p_z(x))), 0n, 0n, Dr.rear(F.s_due(F.z_h1(p_z(x)))), L.count(p_todo(x), 8n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x12

def dawn_east(+f: Fix, +x: Past, all: Dawn(f, x)) -> Fn.Halves(fire_at(p_clock(x)), phase_at(p_clock(x)), F.p_made(F.z_d(p_z(x))), F.p_made(F.z_e(p_z(x))), F.p_left(F.z_d(p_z(x))), F.p_left(F.z_e(p_z(x))), 0n, 0n, Dr.rear(F.s_due(F.z_h2(p_z(x)))), L.count(p_todo(x), 9n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x13

def dawn_lw(+f: Fix, +x: Past, all: Dawn(f, x)) -> Fb.Lane(f_o(f), f_v(f), F.z_h1(p_z(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x14

def dawn_le(+f: Fix, +x: Past, all: Dawn(f, x)) -> Fb.Lane(f_o(f), f_v(f), F.z_h2(p_z(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x15

def dawn_books(+f: Fix, +x: Past, all: Dawn(f, x)) -> Su.Books(f_t(f), p_h0(x), 0n, Ff.lefts(p_z(x)), 0n, Nat.add(F.p_made(F.z_a(p_z(x))), F.p_made(F.z_c(p_z(x)))), Nat.add(F.p_made(F.z_d(p_z(x))), F.p_made(F.z_e(p_z(x)))), Dr.many(F.s_due(F.z_h1(p_z(x)))), Dr.many(F.s_due(F.z_h2(p_z(x))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x16

def dawn_ord(+f: Fix, +x: Past, all: Dawn(f, x)) -> Fo.Ord(p_todo(x), Nil{}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, F.s_nap(F.z_h1(p_z(x))), F.s_nap(F.z_h2(p_z(x))), F.z_n3(p_z(x)), F.z_n4(p_z(x))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x17

def dawn_clock(+f: Fix, +x: Past, all: Dawn(f, x)) -> T.Le(p_clock(x), 19n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, (x17, x18)))))))))))))))))) = all
  x18

def Firm(+f: Fix) -> Data:
  M.Both(Dr.Speed(f_o(f), f_g(f), 43003360, f_v(f), 5n), M.Both(Dr.Wide(f_o(f), f_v(f), 5n, 12n), M.Both(T.Le(1n, f_m(f)), T.Le(f_owed(f), Nat.mul(4n, f_m(f))))))

def firm_fast(+f: Fix, x: Firm(f)) -> Dr.Speed(f_o(f), f_g(f), 43003360, f_v(f), 5n):
  (x0, (x1, (x2, x3))) = x
  x0

def firm_wide(+f: Fix, x: Firm(f)) -> Dr.Wide(f_o(f), f_v(f), 5n, 12n):
  (x0, (x1, (x2, x3))) = x
  x1

def firm_some(+f: Fix, x: Firm(f)) -> T.Le(1n, f_m(f)):
  (x0, (x1, (x2, x3))) = x
  x2

def firm_few(+f: Fix, x: Firm(f)) -> T.Le(f_owed(f), Nat.mul(4n, f_m(f))):
  (x0, (x1, (x2, x3))) = x
  x3

def speed_at(+e1: U32, +o: U32, +e2: U32, +g: U32, +s: U32, +e3: Nat, +v: Nat, +c: Nat, +x: {o == e1 : U32}, +y: {g == e2 : U32}, +z: {v == e3 : Nat}, h: Dr.Speed(o, g, s, v, c)) -> Dr.Speed(e1, e2, s, e3, c):
  %x : Dr.Speed(_, e2, s, e3, c)
  %y : Dr.Speed(o, _, s, e3, c)
  %z : Dr.Speed(o, g, s, _, c)
  h

def wide_at(+e1: U32, +o: U32, +e3: Nat, +v: Nat, +c: Nat, +j: Nat, +x: {o == e1 : U32}, +z: {v == e3 : Nat}, h: Dr.Wide(o, v, c, j)) -> Dr.Wide(e1, e3, c, j):
  %x : Dr.Wide(_, e3, c, j)
  %z : Dr.Wide(o, _, c, j)
  h

def gear_at(+e: Ff.Env, +f: Fix, +o: {f_o(f) == Ff.e_o(e) : U32}, +g: {f_g(f) == Ff.e_g(e) : U32}, +v: {f_v(f) == Ff.e_v(e) : Nat}, +fi: {B.fire_of(Ff.e_k(e)) == Ff.e_fire(e) : Bool}, +wa: {B.warm_of(Ff.e_k(e)) == F.had_of(Ff.e_b(e)) : Bool}, +fm: Firm(f)) -> Ff.Gear(e):
  (speed_at(Ff.e_o(e), f_o(f), Ff.e_g(e), f_g(f), 43003360, Ff.e_v(e), f_v(f), 5n, o, g, v, firm_fast(f, fm)), (wide_at(Ff.e_o(e), f_o(f), Ff.e_v(e), f_v(f), 5n, 12n, o, v, firm_wide(f, fm)), (fi, wa)))

def gear_dawn(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +fm: Firm(f)) -> Ff.Gear(env(f, x, hc, hs, kc, ks)):
  gear_at(env(f, x, hc, hs, kc, ks), f, {==}, {==}, {==}, {==}, {==}, fm)

def small_coal(+m: Nat, +w: Nat, +h: T.Le(w, Nat.mul(4n, m))) -> T.Le(Nat.mul(5n, w), Nat.mul(m, 40n)):
  %A.mul_comm(40n, m) : T.Le(Nat.mul(5n, w), _)
  T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{40n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}], [w, m], (h, (h, (h, (h, (h, Unit{}))))), {==})

def small_sand(+m: Nat, +w: Nat, +h: T.Le(w, Nat.mul(4n, m))) -> T.Le(Nat.mul(5n, w), Nat.mul(m, 20n)):
  %A.mul_comm(20n, m) : T.Le(Nat.mul(5n, w), _)
  T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{20n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{4n, T.V{1n}}}], [w, m], (h, (h, (h, (h, (h, Unit{}))))), {==})

# ---- What came ----

def came_some(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, b: {h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, w))) -> Fn.Came(g, w, q, k, Nat.mul(k, q), h, x):
  match b:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      Inr{Inl{y}}

def came_or(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, c: (T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, q))) & (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, w))) & (T.Le(1n+h, q) | T.Le(10n, Nat.add(k, x))))) |
  ({h == Nat.mul(5n, q) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)) & T.Le(10n, Nat.add(k, x))))) -> Fn.Came(g, w, q, k, Nat.mul(k, q), h, x):
  match c:
    case Inl{y}:
      (a, y1) = y
      (b, d) = y1
      came_some(g, w, q, k, h, x, b)
    case Inr{y}:
      (a, y1) = y
      (b, d) = y1
      Inr{Inr{(a, (b, d))}}

def came_is(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, a: Arr.Arrival(g, w, q, k, h, T.Le(10n, Nat.add(k, x)))) -> Fn.Came(g, w, q, k, Nat.mul(k, q), h, x):
  (top, c) = a
  came_or(g, w, q, k, h, x, c)

def some_or(k: Nat, +q: Nat) -> Fn.Some_or(k, q, Nat.mul(k, q)):
  match k:
    case 0n:
      Inl{{==}}
    case 1n++j:
      Inr{A.le_add_r(q, Nat.mul(j, q))}

def fed_pa(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Ff.PotOk(Ff.e_t(env(f, x, hc, hs, kc, ks)), F.z_a(fed(x, kc, g1, g2, ks, g3, g4))):
  dawn_a(f, x, dn)

def fed_pc(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Ff.PotOk(Ff.e_t(env(f, x, hc, hs, kc, ks)), F.z_c(fed(x, kc, g1, g2, ks, g3, g4))):
  dawn_c(f, x, dn)

def fed_pd(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Ff.PotOk(Ff.e_t(env(f, x, hc, hs, kc, ks)), F.z_d(fed(x, kc, g1, g2, ks, g3, g4))):
  dawn_d(f, x, dn)

def fed_pe(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Ff.PotOk(Ff.e_t(env(f, x, hc, hs, kc, ks)), F.z_e(fed(x, kc, g1, g2, ks, g3, g4))):
  dawn_e(f, x, dn)

def fed_coal(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Su.Coal(Ff.e_b(env(f, x, hc, hs, kc, ks)), Ff.coals(fed(x, kc, g1, g2, ks, g3, g4)), F.k_n(F.z_p(fed(x, kc, g1, g2, ks, g3, g4))), F.k_n(F.z_x(fed(x, kc, g1, g2, ks, g3, g4))), Ff.lefts(fed(x, kc, g1, g2, ks, g3, g4)), Ff.dids(fed(x, kc, g1, g2, ks, g3, g4)), F.k_seen(F.z_p(fed(x, kc, g1, g2, ks, g3, g4))), F.k_seen(F.z_x(fed(x, kc, g1, g2, ks, g3, g4))), Ff.e_cb(env(f, x, hc, hs, kc, ks)), Ff.e_cr(env(f, x, hc, hs, kc, ks)), Ff.e_cf(env(f, x, hc, hs, kc, ks))):
  Fn.coal_fed(p_b(x), Ff.coals(p_z(x)), F.k_n(F.z_p(p_z(x))), F.k_n(F.z_x(p_z(x))), Ff.lefts(p_z(x)), kc, Nat.mul(kc, coal_worth(f)), p_gc(x), f_owed(f), coal_worth(f), hc, small_coal(f_m(f), f_owed(f), firm_few(f, fm)), dawn_coal_wait(f, x, dn), cc, some_or(kc, coal_worth(f)), dawn_coal_top(f, x, dn), dawn_coal_end(f, x, dn), M.fst(T.Le(F.k_n(F.z_p(p_z(x))), 10n), T.Le(F.k_n(F.z_x(p_z(x))), 10n), dawn_coal_ten(f, x, dn)), tc)

def fed_sand(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Su.Sand(Ff.e_b(env(f, x, hc, hs, kc, ks)), Ff.sands(fed(x, kc, g1, g2, ks, g3, g4)), F.k_n(F.z_q(fed(x, kc, g1, g2, ks, g3, g4))), F.k_n(F.z_y(fed(x, kc, g1, g2, ks, g3, g4))), Ff.lefts(fed(x, kc, g1, g2, ks, g3, g4)), Ff.dids(fed(x, kc, g1, g2, ks, g3, g4)), F.k_seen(F.z_q(fed(x, kc, g1, g2, ks, g3, g4))), F.k_seen(F.z_y(fed(x, kc, g1, g2, ks, g3, g4))), Ff.e_sb(env(f, x, hc, hs, kc, ks)), Ff.e_sr(env(f, x, hc, hs, kc, ks)), Ff.e_sf(env(f, x, hc, hs, kc, ks))):
  Fn.sand_fed(p_b(x), Ff.sands(p_z(x)), F.k_n(F.z_q(p_z(x))), F.k_n(F.z_y(p_z(x))), Ff.lefts(p_z(x)), ks, Nat.mul(ks, sand_worth(f)), p_gs(x), f_owed(f), sand_worth(f), hs, small_sand(f_m(f), f_owed(f), firm_few(f, fm)), dawn_sand_wait(f, x, dn), cs, some_or(ks, sand_worth(f)), dawn_sand_top(f, x, dn), dawn_sand_end(f, x, dn), M.fst(T.Le(F.k_n(F.z_q(p_z(x))), 10n), T.Le(F.k_n(F.z_y(p_z(x))), 10n), dawn_sand_ten(f, x, dn)), ts)

def fed_stall(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Su.Stall(Ff.seens(fed(x, kc, g1, g2, ks, g3, g4)), Ff.dids(fed(x, kc, g1, g2, ks, g3, g4)), Su.coal_all(Ff.coals(fed(x, kc, g1, g2, ks, g3, g4)), F.k_n(F.z_p(fed(x, kc, g1, g2, ks, g3, g4))), F.k_n(F.z_x(fed(x, kc, g1, g2, ks, g3, g4))), Ff.lefts(fed(x, kc, g1, g2, ks, g3, g4))), Su.sand_all(Ff.sands(fed(x, kc, g1, g2, ks, g3, g4)), F.k_n(F.z_q(fed(x, kc, g1, g2, ks, g3, g4))), F.k_n(F.z_y(fed(x, kc, g1, g2, ks, g3, g4))), Ff.lefts(fed(x, kc, g1, g2, ks, g3, g4)))):
  Inl{{==}}

def fed_early(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Su.Early(Ff.e_b(env(f, x, hc, hs, kc, ks)), Su.coal_all(Ff.coals(fed(x, kc, g1, g2, ks, g3, g4)), F.k_n(F.z_p(fed(x, kc, g1, g2, ks, g3, g4))), F.k_n(F.z_x(fed(x, kc, g1, g2, ks, g3, g4))), Ff.lefts(fed(x, kc, g1, g2, ks, g3, g4)))):
  Fn.coal_calm(p_b(x), Ff.coals(p_z(x)), F.k_n(F.z_p(p_z(x))), F.k_n(F.z_x(p_z(x))), Ff.lefts(p_z(x)), kc, dawn_coal_end(f, x, dn), tc)

def fed_west(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Ff.West(env(f, x, hc, hs, kc, ks), fed(x, kc, g1, g2, ks, g3, g4), p_todo(x)):
  dawn_west(f, x, dn)

def fed_east(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Ff.East(env(f, x, hc, hs, kc, ks), fed(x, kc, g1, g2, ks, g3, g4), p_todo(x)):
  dawn_east(f, x, dn)

def fed_lw(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Fb.Lane(Ff.e_o(env(f, x, hc, hs, kc, ks)), Ff.e_v(env(f, x, hc, hs, kc, ks)), F.z_h1(fed(x, kc, g1, g2, ks, g3, g4))):
  dawn_lw(f, x, dn)

def fed_le(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Fb.Lane(Ff.e_o(env(f, x, hc, hs, kc, ks)), Ff.e_v(env(f, x, hc, hs, kc, ks)), F.z_h2(fed(x, kc, g1, g2, ks, g3, g4))):
  dawn_le(f, x, dn)

def fed_books(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Su.Books(Ff.e_t(env(f, x, hc, hs, kc, ks)), Ff.e_k0(env(f, x, hc, hs, kc, ks)), Ff.dids(fed(x, kc, g1, g2, ks, g3, g4)), Ff.lefts(fed(x, kc, g1, g2, ks, g3, g4)), F.z_sold(fed(x, kc, g1, g2, ks, g3, g4)), Nat.add(F.p_made(F.z_a(fed(x, kc, g1, g2, ks, g3, g4))), F.p_made(F.z_c(fed(x, kc, g1, g2, ks, g3, g4)))), Nat.add(F.p_made(F.z_d(fed(x, kc, g1, g2, ks, g3, g4))), F.p_made(F.z_e(fed(x, kc, g1, g2, ks, g3, g4)))), Dr.many(F.s_due(F.z_h1(fed(x, kc, g1, g2, ks, g3, g4)))), Dr.many(F.s_due(F.z_h2(fed(x, kc, g1, g2, ks, g3, g4))))):
  dawn_books(f, x, dn)

def fed_ord(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> Fo.Ord(p_todo(x), F.z_done(fed(x, kc, g1, g2, ks, g3, g4)), M.ones(F.p_seen(F.z_a(fed(x, kc, g1, g2, ks, g3, g4)))), M.ones(F.p_seen(F.z_c(fed(x, kc, g1, g2, ks, g3, g4)))), M.ones(F.p_seen(F.z_d(fed(x, kc, g1, g2, ks, g3, g4)))), M.ones(F.p_seen(F.z_e(fed(x, kc, g1, g2, ks, g3, g4)))), M.ones(F.k_seen(F.z_p(fed(x, kc, g1, g2, ks, g3, g4)))), M.ones(F.k_seen(F.z_q(fed(x, kc, g1, g2, ks, g3, g4)))), M.ones(F.k_seen(F.z_x(fed(x, kc, g1, g2, ks, g3, g4)))), M.ones(F.k_seen(F.z_y(fed(x, kc, g1, g2, ks, g3, g4)))), F.s_nap(F.z_h1(fed(x, kc, g1, g2, ks, g3, g4))), F.s_nap(F.z_h2(fed(x, kc, g1, g2, ks, g3, g4))), F.z_n3(fed(x, kc, g1, g2, ks, g3, g4)), F.z_n4(fed(x, kc, g1, g2, ks, g3, g4))):
  dawn_ord(f, x, dn)

def fed_from(+f: Fix, +x: Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x), +fm: Firm(f), +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x)))), +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x)))), +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n), +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)) -> {[F.p_from(F.z_a(fed(x, kc, g1, g2, ks, g3, g4))), F.p_from(F.z_c(fed(x, kc, g1, g2, ks, g3, g4))), F.p_from(F.z_d(fed(x, kc, g1, g2, ks, g3, g4))), F.p_from(F.z_e(fed(x, kc, g1, g2, ks, g3, g4)))] == Ff.e_from(env(f, x, hc, hs, kc, ks)) : +List<U32>}:
  {==}

def fuel_most(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +n: Nat, +h: T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, Nat.add(n, 0n))))), 14n)) -> T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, n)), 68n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.K{68n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.K{0n}}}}}}, T.K{14n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.K{0n}}}}}}, T.K{14n}}], [a, b, c, d, n], (h, (h, Unit{})), {==})

# The facts of FourFacts.bend hold before the first visit.
law fed_facts:
  for +f: Fix
  for +x: Past
  for +hc: Nat
  for +hs: Nat
  for +kc: Nat
  for +ks: Nat
  for +g1: B.Sides
  for +g2: B.Sides
  for +g3: B.Sides
  for +g4: B.Sides
  for +dn: Dawn(f, x)
  for +fm: Firm(f)
  for +cc: Fn.Came(p_gc(x), f_owed(f), coal_worth(f), kc, Nat.mul(kc, coal_worth(f)), hc, F.k_n(F.z_x(p_z(x))))
  for +cs: Fn.Came(p_gs(x), f_owed(f), sand_worth(f), ks, Nat.mul(ks, sand_worth(f)), hs, F.k_n(F.z_y(p_z(x))))
  for +tc: T.Le(Nat.add(kc, F.k_n(F.z_x(p_z(x)))), 10n)
  for +ts: T.Le(Nat.add(ks, F.k_n(F.z_y(p_z(x)))), 10n)
  Ff.Facts(env(f, x, hc, hs, kc, ks), fed(x, kc, g1, g2, ks, g3, g4), p_todo(x))

def fed_facts(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts):
  (fed_pa(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_pc(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_pd(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_pe(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_coal(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_sand(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_stall(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_early(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_west(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_east(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_lw(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_le(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_books(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), (fed_ord(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts), fed_from(f, x, hc, hs, kc, ks, g1, g2, g3, g4, dn, fm, cc, cs, tc, ts)))))))))))))))

# 68 visits are enough.
def fed_fuel(+f: Fix, +x: Past, +kc: Nat, +ks: Nat, +g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +g4: B.Sides, +dn: Dawn(f, x)) -> Ff.Fuel(68n, fed(x, kc, g1, g2, ks, g3, g4), p_todo(x)):
  fuel_most(Fo.asleep(F.s_nap(F.z_h1(p_z(x)))), Fo.asleep(F.s_nap(F.z_h2(p_z(x)))), Fo.asleep(F.z_n3(p_z(x))), Fo.asleep(F.z_n4(p_z(x))), M.len(p_todo(x)), Fo.ord_span(p_todo(x), Nil{}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, F.s_nap(F.z_h1(p_z(x))), F.s_nap(F.z_h2(p_z(x))), F.z_n3(p_z(x)), F.z_n4(p_z(x)), dawn_ord(f, x, dn)))

