import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveCoal.bend as Co
import ./FiveFacts.bend as Ff
import ./FiveLanes.bend as Fl
import ./FiveOpen.bend as Op
import ./FiveOrder.bend as Od
import ./FiveSilica.bend as Sa
import ./FiveSilicaMore.bend as Sm
import ./FiveState.bend as F
import ./FiveTurn.bend as Tn
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# From the end of a tick of the print with five smelters to the start of the
# next one: what FiveFacts.bend says stays true. Written by explore/three/gen/dusk5.py.

# What doesn't change in a run: the timing, the luck, the measures of the slow and the fast belts.
type Fix is Data:
  Fix{t: M.Timing, l: B.Luck, q: Fl.Gear, d: Co.Gear}

def f_t(x: Fix) -> M.Timing:
  match x:
    case Fix{t, l, q, d}:
      t

def f_l(x: Fix) -> B.Luck:
  match x:
    case Fix{t, l, q, d}:
      l

def f_q(x: Fix) -> Fl.Gear:
  match x:
    case Fix{t, l, q, d}:
      q

def f_d(x: Fix) -> Co.Gear:
  match x:
    case Fix{t, l, q, d}:
      d

def Firm(+f: Fix) -> Data:
  M.Both(Fl.Fit(f_q(f)), M.Both(Op.Room(f_q(f)), M.Both(Co.Fit(f_d(f)), T.Le(Nat.add(Nat.mul(7n, Co.d_v(f_d(f))), T.val(Co.d_g(f_d(f)))), T.val(Co.d_o(f_d(f)))))))

# The tick after the one with number c.
def env(+f: Fix, +b: F.Beat, +c: Nat) -> Ff.Env:
  Ff.Env{f_t(f), f_l(f), b, B.tick_of(B.later(c), F.had_of(b)), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), f_d(f)}

def gear(+f: Fix, +b: F.Beat, +c: Nat, fm: Firm(f), +h: T.Le(c, 19n)) -> Ff.Gear(env(f, b, c)):
  (fq, r) = fm
  (ro, r2) = r
  (fd, seven) = r2
  (fq, (ro, (fd, (M.fst({B.fire_of(B.tick_of(B.later(c), F.had_of(b))) == Sm.fire_next(Tn.phi_of(c)) : Bool}, M.Both({Sm.phi_next(Tn.phi_of(c)) == Tn.phi_of(B.later(c)) : Nat}, T.Le(B.later(c), 19n)), Tn.clock_on(c, F.had_of(b), h)), {==}))))

# The print at the start of a tick.
def unseen(+k: F.Tank) -> F.Tank:
  F.Tank{F.k_n(k), F.k_take(k), F.k_turn(k), False{}}

def clean(+z: F.Z) -> F.Z:
  F.Z{F.z_a(z), F.z_r(z), F.z_h(z), F.z_l(z), F.z_e(z), F.z_p(z), unseen(F.z_y(z)), F.z_k(z), F.z_c(z), F.z_j(z), F.z_i(z), F.z_u(z), F.z_v(z), F.z_fj(z), F.z_fi(z), F.z_fg(z), F.z_n1(z), F.z_n2(z), Nil{}, 0n}

# What is known between two ticks. c: the number of the last tick, b: the beat of the next one.
def Dawn(+f: Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>) -> Data:
  M.Both(T.Le(c, 19n), M.Both(Ff.Facts(env(f, b, c), Ff.core(clean(z)), Nil{}, todo), {F.s_low(F.z_k(z)) == Dr.lowest(F.s_load(F.z_k(z))) : U32}))

def low_now(+s: F.Strip, h: Ff.Late(s, 0n)) -> {F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}:
  match h:
    case Inl{a}:
      Empty.absurd({F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}, A.false_true(a))
    case Inr{b}:
      b

def up_is(b: Bool, +x: Nat, +y: Nat, +e: {y == x : Nat}, +h: {Nat.add(M.ones(b), x) == 1n : Nat}) -> {Sm.up(b) == y : Nat}:
  match b:
    case True{}:
      Equal.sym(Nat, y, 0n, Equal.trans(Nat, y, x, 0n, e, Equal.cong(Nat, Nat, n => A.pred(n), 1n+x, 1n, h)))
    case False{}:
      Equal.sym(Nat, y, 1n, Equal.trans(Nat, y, x, 1n, e, h))

# ---- The order, for one block ----

def at0(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(0n, Nat.add(L.count(todo, 0n), L.count(done, 0n))) == 1n : Nat}:
  (e0, h0) = h
  e0

def at3(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(0n, Nat.add(L.count(todo, 3n), L.count(done, 3n))) == 1n : Nat}:
  (e0, h0) = h
  (e1, h1) = h0
  (e2, h2) = h1
  e2

def at5(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(0n, Nat.add(L.count(todo, 5n), L.count(done, 5n))) == 1n : Nat}:
  (e0, h0) = h
  (e1, h1) = h0
  (e2, h2) = h1
  (e3, h3) = h2
  e3

def at6(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(Ff.idle(F.s_nap(sc)), Nat.add(L.count(todo, 6n), L.count(done, 6n))) == 1n : Nat}:
  (e0, h0) = h
  (e1, h1) = h0
  (e2, h2) = h1
  (e3, h3) = h2
  (e4, h4) = h3
  e4

def at7(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(0n, Nat.add(L.count(todo, 7n), L.count(done, 7n))) == 1n : Nat}:
  (e0, h0) = h
  (e1, h1) = h0
  (e2, h2) = h1
  (e3, h3) = h2
  (e4, h4) = h3
  (e5, h5) = h4
  e5

def at9(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(0n, Nat.add(L.count(todo, 9n), L.count(done, 9n))) == 1n : Nat}:
  (e0, h0) = h
  (e1, h1) = h0
  (e2, h2) = h1
  (e3, h3) = h2
  (e4, h4) = h3
  (e5, h5) = h4
  (e6, h6) = h5
  (e7, h7) = h6
  e7

def at13(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(Ff.idle(F.s_nap(sk)), Nat.add(L.count(todo, 13n), L.count(done, 13n))) == 1n : Nat}:
  (e0, h0) = h
  (e1, h1) = h0
  (e2, h2) = h1
  (e3, h3) = h2
  (e4, h4) = h3
  (e5, h5) = h4
  (e6, h6) = h5
  (e7, h7) = h6
  (e8, h8) = h7
  (e9, h9) = h8
  e9

def at14(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(0n, Nat.add(L.count(todo, 14n), L.count(done, 14n))) == 1n : Nat}:
  (e0, h0) = h
  (e1, h1) = h0
  (e2, h2) = h1
  (e3, h3) = h2
  (e4, h4) = h3
  (e5, h5) = h4
  (e6, h6) = h5
  (e7, h7) = h6
  (e8, h8) = h7
  (e9, h9) = h8
  (e10, h10) = h9
  e10

def at15(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(Ff.idle(F.s_nap(sj)), Nat.add(L.count(todo, 15n), L.count(done, 15n))) == 1n : Nat}:
  (e0, h0) = h
  (e1, h1) = h0
  (e2, h2) = h1
  (e3, h3) = h2
  (e4, h4) = h3
  (e5, h5) = h4
  (e6, h6) = h5
  (e7, h7) = h6
  (e8, h8) = h7
  (e9, h9) = h8
  (e10, h10) = h9
  (e11, h11) = h10
  e11

def at16(+ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done)) -> {Nat.add(Ff.idle(F.s_nap(si)), Nat.add(L.count(todo, 16n), L.count(done, 16n))) == 1n : Nat}:
  (e0, h0) = h
  (e1, h1) = h0
  (e2, h2) = h1
  (e3, h3) = h2
  (e4, h4) = h3
  (e5, h5) = h4
  (e6, h6) = h5
  (e7, h7) = h6
  (e8, h8) = h7
  (e9, h9) = h8
  (e10, h10) = h9
  (e11, h11) = h10
  (e12, h12) = h11
  e12

# ---- The facts ----

def turn_in(+f: Fix, +b: F.Beat, +c: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +ck: M.Both({Sm.phi_next(Tn.phi_of(c)) == Tn.phi_of(B.later(c)) : Nat}, T.Le(B.later(c), 19n)), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Nil{}, done), +hsi: Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Nil{})), +ka: Ff.Kay(f_d(f), sk), +ar: Ff.Arms(u, v), +lq: Ff.Late(sk, 0n), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(env(f, F.after(b), B.later(c)), Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, False{}}, Nil{}, Tn.back(done)):
  (Tn.ord_back(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), done, od), (Od.only_back(done, Nil{}, Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, False{}}), Tn.only_named(done, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, False{}}, kn), Unit{}), ((%up_is(Nat.is_eq(F.s_nap(si), 60n), L.count(done, 16n), L.count(Tn.back(done), 16n), Tn.count_back(done, 16n), at16(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, Nil{}, done, od)) : Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(B.later(c))), Sm.phi_next(Tn.phi_of(B.later(c))), f_q(f), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 0n, 0n, 0n, 0n, 0n, L.count(Tn.back(done), 6n), L.count(Tn.back(done), 15n), _})
      (%up_is(Nat.is_eq(F.s_nap(sj), 60n), L.count(done, 15n), L.count(Tn.back(done), 15n), Tn.count_back(done, 15n), at15(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, Nil{}, done, od)) : Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(B.later(c))), Sm.phi_next(Tn.phi_of(B.later(c))), f_q(f), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 0n, 0n, 0n, 0n, 0n, L.count(Tn.back(done), 6n), _, Sm.up(Nat.is_eq(F.s_nap(si), 60n))})
      (%up_is(Nat.is_eq(F.s_nap(sc), 60n), L.count(done, 6n), L.count(Tn.back(done), 6n), Tn.count_back(done, 6n), at6(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, Nil{}, done, od)) : Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(B.later(c))), Sm.phi_next(Tn.phi_of(B.later(c))), f_q(f), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 0n, 0n, 0n, 0n, 0n, _, Sm.up(Nat.is_eq(F.s_nap(sj), 60n)), Sm.up(Nat.is_eq(F.s_nap(si), 60n))})
      (%M.fst({Sm.phi_next(Tn.phi_of(c)) == Tn.phi_of(B.later(c)) : Nat}, T.Le(B.later(c), 19n), ck) : Sa.Facts(f_t(f), Sm.fire_next(_), Sm.phi_next(_), f_q(f), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 0n, 0n, 0n, 0n, 0n, Sm.up(Nat.is_eq(F.s_nap(sc), 60n)), Sm.up(Nat.is_eq(F.s_nap(sj), 60n)), Sm.up(Nat.is_eq(F.s_nap(si), 60n))})
      Sm.dawn(f_t(f), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 1n, 1n, 1n, 1n, 1n, 0n, 0n, 0n, (%at9(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, Nil{}, done, od) : Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 1n, 1n, 1n, 1n, _, 0n, 0n, 0n})
      (%at7(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, Nil{}, done, od) : Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 1n, 1n, 1n, _, L.count(done, 9n), 0n, 0n, 0n})
      (%at5(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, Nil{}, done, od) : Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 1n, 1n, _, L.count(done, 7n), L.count(done, 9n), 0n, 0n, 0n})
      (%at3(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, Nil{}, done, od) : Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 1n, _, L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), 0n, 0n, 0n})
      (%at0(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, Nil{}, done, od) : Sa.Facts(f_t(f), Sm.fire_next(Tn.phi_of(c)), Sm.phi_next(Tn.phi_of(c)), f_q(f), Sa.Sn{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, _, L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), 0n, 0n, 0n})
      hsi)))))))))),
    (ka, (ar, ({==}, (Inr{low_now(sk, lq)}, Unit{})))))))

def seen_by(b: Bool, +n: Nat, +e: {M.ones(b) == n : Nat}, +h: {n == 1n : Nat}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(A.le_of_eq(1n, 0n, Equal.sym(Nat, 0n, 1n, Equal.trans(Nat, 0n, n, 1n, e, h)))))

def Turned(+f: Fix, +b: F.Beat, +c: Nat, +done: +List<Nat>, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool) -> Data:
  M.Both(Ff.Facts(env(f, F.after(b), B.later(c)), Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, False{}}, Nil{}, Tn.back(done)), M.Both({F.s_low(sk) == Dr.lowest(F.s_load(sk)) : U32}, {ys == True{} : Bool}))

def turned(+f: Fix, +b: F.Beat, +c: Nat, +done: +List<Nat>, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +h: T.Le(c, 19n), fa: Ff.Facts(env(f, b, c), Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Nil{})) -> Turned(f, b, c, done, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys):
  (+od, r1) = fa
  (on, r2) = r1
  (+hsi, r3) = r2
  (+ka, r4) = r3
  (+ar, r5) = r4
  (+yq, r6) = r5
  (+lq, kn) = r6
  (turn_in(f, b, c, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, M.snd({B.fire_of(B.tick_of(B.later(c), F.had_of(b))) == Sm.fire_next(Tn.phi_of(c)) : Bool}, M.Both({Sm.phi_next(Tn.phi_of(c)) == Tn.phi_of(B.later(c)) : Nat}, T.Le(B.later(c), 19n)), Tn.clock_on(c, F.had_of(b), h)), od, hsi, ka, ar, lq, kn),
    (low_now(sk, lq), seen_by(ys, L.count(done, 14n), yq, at14(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, Nil{}, done, od))))

def Night(+f: Fix, +b: F.Beat, +c: Nat, +z: F.Z) -> Data:
  M.Both(Dawn(f, F.after(b), B.later(c), z, Tn.back(F.z_done(z))), {F.k_seen(F.z_y(z)) == True{} : Bool})

def later_low(+f: Fix, +b: F.Beat, +c: Nat, +h: T.Le(c, 19n)) -> T.Le(B.later(c), 19n):
  M.snd({Sm.phi_next(Tn.phi_of(c)) == Tn.phi_of(B.later(c)) : Nat}, T.Le(B.later(c), 19n), M.snd({B.fire_of(B.tick_of(B.later(c), F.had_of(b))) == Sm.fire_next(Tn.phi_of(c)) : Bool}, M.Both({Sm.phi_next(Tn.phi_of(c)) == Tn.phi_of(B.later(c)) : Nat}, T.Le(B.later(c), 19n)), Tn.clock_on(c, F.had_of(b), h)))

def night_of(+f: Fix, +b: F.Beat, +c: Nat, +z: F.Z, +h: T.Le(c, 19n), t: Turned(f, b, c, F.z_done(z), F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)))) -> Night(f, b, c, z):
  (a, r) = t
  (l, s) = r
  ((later_low(f, b, c, h), (a, l)), s)

# The end of a tick is the start of the next one.
law night:
  for +f: Fix
  for +b: F.Beat
  for +c: Nat
  for +z: F.Z
  for +h: T.Le(c, 19n)
  for fa: Ff.Facts(env(f, b, c), Ff.core(z), F.z_done(z), Nil{})
  Night(f, b, c, z)

def night(f, b, c, z, h, fa):
  night_of(f, b, c, z, h, turned(f, b, c, F.z_done(z), F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), h, fa))

# ---- The cells ----

def link_same(+b: F.Beat, +k: F.Tank, +h: {F.k_seen(k) == True{} : Bool}) -> {F.link_cell(F.after(b), unseen(k)) == F.link_cell(b, k) : B.Cell}:
  %Equal.sym(Bool, F.k_seen(k), True{}, h) : {F.link_cell(F.after(b), unseen(k)) == F.link_at(F.now_of(_, b), k) : B.Cell}
  {==}

def with_link(+z: F.Z, +x: B.Cell) -> +List<B.Cell>:
  [F.smelt(F.z_a(z)), F.flips(F.z_fj(z)), F.lift_of(F.z_u(z)), F.smelt(F.z_r(z)), B.Still{}, F.smelt(F.z_h(z)), F.belt_of(F.z_c(z)), F.smelt(F.z_l(z)), F.lift_of(F.z_v(z)), F.smelt(F.z_e(z)), F.flips(F.z_fi(z)), F.flips(F.z_fg(z)),
   F.end_cell(F.z_p(z)), F.belt_of(F.z_k(z)), x, F.belt_of(F.z_j(z)), F.belt_of(F.z_i(z)), F.bare(F.z_n1(z)), F.bare(F.z_n2(z)), B.Still{}, B.Still{}, B.Still{}]

# The start of a tick has the cells of the end of the last one.
def cells_same(+b: F.Beat, +z: F.Z, +h: {F.k_seen(F.z_y(z)) == True{} : Bool}) -> {F.cells(F.after(b), clean(z)) == F.cells(b, z) : +List<B.Cell>}:
  Equal.cong(B.Cell, +List<B.Cell>, x => with_link(z, x), F.link_cell(F.after(b), unseen(F.z_y(z))), F.link_cell(b, F.z_y(z)), link_same(b, F.z_y(z), h))
