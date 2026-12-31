import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourCook.bend as Co
import ./FourMoves.bend as Fm
import ./FourOrder.bend as Fo
import ./FourSums.bend as Su
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# What the 24-tile print keeps during a tick.

# What stays the same in a tick. b: the beat of the outside conveyors, k: the
# machine's tick, fire: smelters offer, o, g, v: Drift.bend's end, gap and step,
# phi: ticks to the next offer, k0: the books at the start, b0: the steps an ore is
# good for after the feeds, rr <= rf: its waiting items lose no credit,
# from: the smelters' progress at the start.

type Env is Data:
  Env{t: M.Timing, l: B.Luck, b: F.Beat, k: B.Tick, fire: Bool, o: U32, g: U32, v: Nat, phi: Nat, k0: Nat, cb: Nat, cr: Nat, cf: Nat, sb: Nat, sr: Nat, sf: Nat, from: +List<U32>}

def e_t(x: Env) -> M.Timing:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      t

def e_l(x: Env) -> B.Luck:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      l

def e_b(x: Env) -> F.Beat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      b

def e_k(x: Env) -> B.Tick:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      k

def e_fire(x: Env) -> Bool:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      fire

def e_o(x: Env) -> U32:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      o

def e_g(x: Env) -> U32:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      g

def e_v(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      v

def e_phi(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      phi

def e_k0(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      k0

def e_cb(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      cb

def e_cr(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      cr

def e_cf(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      cf

def e_sb(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      sb

def e_sr(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      sr

def e_sf(x: Env) -> Nat:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      sf

def e_from(x: Env) -> +List<U32>:
  match x:
    case Env{t, l, b, k, fire, o, g, v, phi, k0, cb, cr, cf, sb, sr, sf, from}:
      from

def plan(+e: Env) -> +List<B.Part>:
  F.parts(e_t(e), e_l(e))

def Gear(+e: Env) -> Data:
  M.Both(Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n), M.Both(Dr.Wide(e_o(e), e_v(e), 5n, 12n), M.Both({B.fire_of(e_k(e)) == e_fire(e) : Bool}, {B.warm_of(e_k(e)) == F.had_of(e_b(e)) : Bool})))

def gear_fast(+e: Env, x: Gear(e)) -> Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n):
  (x0, (x1, (x2, x3))) = x
  x0

def gear_wide(+e: Env, x: Gear(e)) -> Dr.Wide(e_o(e), e_v(e), 5n, 12n):
  (x0, (x1, (x2, x3))) = x
  x1

def gear_fire(+e: Env, x: Gear(e)) -> {B.fire_of(e_k(e)) == e_fire(e) : Bool}:
  (x0, (x1, (x2, x3))) = x
  x2

def gear_warm(+e: Env, x: Gear(e)) -> {B.warm_of(e_k(e)) == F.had_of(e_b(e)) : Bool}:
  (x0, (x1, (x2, x3))) = x
  x3

def coals(+z: F.Z) -> Nat:
  Nat.add(F.p_coal(F.z_a(z)), Nat.add(F.p_coal(F.z_c(z)), Nat.add(F.p_coal(F.z_d(z)), F.p_coal(F.z_e(z)))))

def sands(+z: F.Z) -> Nat:
  Nat.add(F.p_sand(F.z_a(z)), Nat.add(F.p_sand(F.z_c(z)), Nat.add(F.p_sand(F.z_d(z)), F.p_sand(F.z_e(z)))))

def lefts(+z: F.Z) -> Nat:
  Nat.add(F.p_left(F.z_a(z)), Nat.add(F.p_left(F.z_c(z)), Nat.add(F.p_left(F.z_d(z)), F.p_left(F.z_e(z)))))

def dids(+z: F.Z) -> Nat:
  Nat.add(F.p_did(F.z_a(z)), Nat.add(F.p_did(F.z_c(z)), Nat.add(F.p_did(F.z_d(z)), F.p_did(F.z_e(z)))))

def seens(+z: F.Z) -> Nat:
  Nat.add(M.ones(F.p_seen(F.z_a(z))), Nat.add(M.ones(F.p_seen(F.z_c(z))), Nat.add(M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))))))

# prog follows from: it worked in this tick, or it is as it was.
def Track(+t: M.Timing, +p: F.Pot) -> Data:
  St.OneOf(M.Both({F.p_did(p) == 0n : Nat}, {F.p_prog(p) == F.p_from(p) : U32}), M.Both({F.p_did(p) == 1n : Nat}, M.Both({F.p_prog(p) == T.pace(t, F.p_from(p)) : U32}, {F.p_seen(p) == True{} : Bool})))

def PotOk(+t: M.Timing, +p: F.Pot) -> Data:
  M.Both(T.Le(F.p_coal(p), 10n), M.Both(T.Le(F.p_sand(p), 10n), M.Both(Cr.Craft(t, F.p_left(p), F.p_prog(p)), Track(t, p))))

def pot_coal(+t: M.Timing, +p: F.Pot, x: PotOk(t, p)) -> T.Le(F.p_coal(p), 10n):
  (x0, (x1, (x2, x3))) = x
  x0

def pot_sand(+t: M.Timing, +p: F.Pot, x: PotOk(t, p)) -> T.Le(F.p_sand(p), 10n):
  (x0, (x1, (x2, x3))) = x
  x1

def pot_craft(+t: M.Timing, +p: F.Pot, x: PotOk(t, p)) -> Cr.Craft(t, F.p_left(p), F.p_prog(p)):
  (x0, (x1, (x2, x3))) = x
  x2

def pot_track(+t: M.Timing, +p: F.Pot, x: PotOk(t, p)) -> Track(t, p):
  (x0, (x1, (x2, x3))) = x
  x3

def West(+e: Env, +z: F.Z, +todo: +List<Nat>) -> Data:
  Sigma<&2, &2, Nat, +u => Su.Half(e_fire(e), e_phi(e), u, F.p_made(F.z_a(z)), F.p_made(F.z_c(z)), F.p_left(F.z_a(z)), F.p_left(F.z_c(z)), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), Dr.rear(F.s_due(F.z_h1(z))), L.count(todo, 8n))>

def East(+e: Env, +z: F.Z, +todo: +List<Nat>) -> Data:
  Sigma<&2, &2, Nat, +u => Su.Half(e_fire(e), e_phi(e), u, F.p_made(F.z_d(z)), F.p_made(F.z_e(z)), F.p_left(F.z_d(z)), F.p_left(F.z_e(z)), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), Dr.rear(F.s_due(F.z_h2(z))), L.count(todo, 9n))>

def Facts(+e: Env, +z: F.Z, +todo: +List<Nat>) -> Data:
  M.Both(PotOk(e_t(e), F.z_a(z)), M.Both(PotOk(e_t(e), F.z_c(z)), M.Both(PotOk(e_t(e), F.z_d(z)), M.Both(PotOk(e_t(e), F.z_e(z)), M.Both(Su.Coal(e_b(e), coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), lefts(z), dids(z), F.k_seen(F.z_p(z)), F.k_seen(F.z_x(z)), e_cb(e), e_cr(e), e_cf(e)), M.Both(Su.Sand(e_b(e), sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), lefts(z), dids(z), F.k_seen(F.z_q(z)), F.k_seen(F.z_y(z)), e_sb(e), e_sr(e), e_sf(e)), M.Both(Su.Stall(seens(z), dids(z), Su.coal_all(coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), lefts(z)), Su.sand_all(sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), lefts(z))), M.Both(Su.Early(e_b(e), Su.coal_all(coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), lefts(z))), M.Both(West(e, z, todo), M.Both(East(e, z, todo), M.Both(Fb.Lane(e_o(e), e_v(e), F.z_h1(z)), M.Both(Fb.Lane(e_o(e), e_v(e), F.z_h2(z)), M.Both(Su.Books(e_t(e), e_k0(e), dids(z), lefts(z), F.z_sold(z), Nat.add(F.p_made(F.z_a(z)), F.p_made(F.z_c(z))), Nat.add(F.p_made(F.z_d(z)), F.p_made(F.z_e(z))), Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z)))), M.Both(Fo.Ord(todo, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z)), {[F.p_from(F.z_a(z)), F.p_from(F.z_c(z)), F.p_from(F.z_d(z)), F.p_from(F.z_e(z))] == e_from(e) : +List<U32>}))))))))))))))

def f_pa(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> PotOk(e_t(e), F.z_a(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x0

def f_pc(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> PotOk(e_t(e), F.z_c(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x1

def f_pd(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> PotOk(e_t(e), F.z_d(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x2

def f_pe(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> PotOk(e_t(e), F.z_e(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x3

def f_coal(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> Su.Coal(e_b(e), coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), lefts(z), dids(z), F.k_seen(F.z_p(z)), F.k_seen(F.z_x(z)), e_cb(e), e_cr(e), e_cf(e)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x4

def f_sand(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> Su.Sand(e_b(e), sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), lefts(z), dids(z), F.k_seen(F.z_q(z)), F.k_seen(F.z_y(z)), e_sb(e), e_sr(e), e_sf(e)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x5

def f_stall(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> Su.Stall(seens(z), dids(z), Su.coal_all(coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), lefts(z)), Su.sand_all(sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), lefts(z))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x6

def f_early(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> Su.Early(e_b(e), Su.coal_all(coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), lefts(z))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x7

def f_west(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> West(e, z, todo):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x8

def f_east(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> East(e, z, todo):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x9

def f_lw(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> Fb.Lane(e_o(e), e_v(e), F.z_h1(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x10

def f_le(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> Fb.Lane(e_o(e), e_v(e), F.z_h2(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x11

def f_books(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> Su.Books(e_t(e), e_k0(e), dids(z), lefts(z), F.z_sold(z), Nat.add(F.p_made(F.z_a(z)), F.p_made(F.z_c(z))), Nat.add(F.p_made(F.z_d(z)), F.p_made(F.z_e(z))), Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x12

def f_ord(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> Fo.Ord(todo, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x13

def f_from(+e: Env, +z: F.Z, +todo: +List<Nat>, x: Facts(e, z, todo)) -> {[F.p_from(F.z_a(z)), F.p_from(F.z_c(z)), F.p_from(F.z_d(z)), F.p_from(F.z_e(z))] == e_from(e) : +List<U32>}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, x14)))))))))))))) = x
  x14

def napping(+z: F.Z) -> Nat:
  Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)))))

# n visits are enough.
def Fuel(+n: Nat, +z: F.Z, +todo: +List<Nat>) -> Data:
  T.Le(Nat.add(napping(z), Nat.mul(2n, M.len(todo))), n)

def Holds(+e: Env, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, F.Z, +z => Sigma<&2, &2, +List<Nat>, +todo => M.Both({w == F.work_at(e_b(e), z, todo) : B.Work}, M.Both(Gear(e), M.Both(Facts(e, z, todo), Fuel(n, z, todo))))>>

