import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveBoard.bend as P5
import ./FiveKay.bend as Co
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveHold.bend as Ho
import ./FiveIn.bend as In
import ./FiveOrder.bend as Od
import ./FiveRun.bend as Ru
import ./FiveSandIn.bend as Sd
import ./FiveSilica.bend as Sa
import ./FiveState.bend as F
import ./FiveTurn.bend as Tn
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Stock.bend as St
import ./Timing.bend as T

# A whole tick of the print with five smelters, from the state between two ticks
# to the next one, for one item or none at each inlet: the feeds, the visits and
# the end of the tick. Written by explore/three/gen/pour5.py.

# ---- The facts after coal came ----

def listed_order(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +s: F.Strip, +e1: {F.s_nap(s) == 0n : Nat}, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, Nil{}), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo)) -> Ho.Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), Nil{}):
  %Equal.sym(Nat, F.s_nap(s), 0n, e1) : Ho.Listed([Od.Place{0n, 0n}, Od.Place{2n, 0n}, Od.Place{3n, 0n}, Od.Place{5n, 0n}, Od.Place{6n, Ff.idle(F.s_nap(sc))}, Od.Place{7n, 0n}, Od.Place{8n, 0n}, Od.Place{9n, 0n}, Od.Place{12n, 0n}, Od.Place{13n, Ff.idle(_)}, Od.Place{14n, 0n}, Od.Place{15n, Ff.idle(F.s_nap(sj))}, Od.Place{16n, Ff.idle(F.s_nap(si))}, Od.Place{17n, Ff.idle(n1)}, Od.Place{18n, Ff.idle(n2)}, Od.Place{19n, 0n}, Od.Place{20n, 0n}, Od.Place{21n, 0n}], M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), Nil{})
  (Od.ord_wake(Nat.is_eq(F.s_nap(sk), 60n), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 13n, todo, Nil{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, ({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))))), od), Od.only_put(M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 13n, 0n, Od.only_wake(Nat.is_eq(F.s_nap(sk), 60n), Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 13n, todo, on, {==})))

def is_listed(+x: Nat, +n: Nat, +z: {x == 0n : Nat}, +h: {Nat.add(M.ones(Nat.is_eq(x, 60n)), Nat.add(n, 0n)) == 1n : Nat}) -> T.Le(1n, n):
  +h2 = {(%z : {Nat.add(M.ones(Nat.is_eq(_, 60n)), Nat.add(n, 0n)) == 1n : Nat}
    h) : {Nat.add(n, 0n) == 1n : Nat}}
  A.le_of_eq(1n, n, Equal.sym(Nat, n, 1n, (%A.add_zero(n) : {_ == 1n : Nat}
    h2)))

def coal_new(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +s: F.Strip, +lan: Co.Lane(Ff.e_d(e), s), +e1: {F.s_nap(s) == 0n : Nat}, +od: Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, Nil{}), +on: Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Nil{}, todo)), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == 0n : Nat}) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}, Nil{}, M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo)):
  +lo = {listed_order(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, todo, s, e1, od, on) : Ho.Listed(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), Nil{})}
  +o1 = {M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), Nil{}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo)), lo) : Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), Nil{})}
  (o1, (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), Nil{}), Od.Only(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo)), lo), (Ho.relist(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, 0n, 0n, 0n, 0n, 0n, L.count(todo, 6n), L.count(todo, 15n), L.count(todo, 16n), L.count(M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), 6n), L.count(M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), 15n), L.count(M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), 16n), Ho.count_woke(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo, 6n), Ho.count_woke(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo, 15n), Ho.count_woke(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo, 16n), hsi),
    ((lan, Inr{e1}), (ar, (yq, (Inl{is_listed(F.s_nap(s), L.count(M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), 13n), e1, Du.at13(ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys, M.wake(Nat.is_eq(F.s_nap(sk), 60n), 13n, todo), Nil{}, o1))}, Unit{})))))))

def coal_same(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +s: F.Strip, +woke: Bool, h: M.Both({s == sk : F.Strip}, {woke == False{} : Bool}), +fa: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Nil{}, todo)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}, Nil{}, M.wake(woke, 13n, todo)):
  (+a, +b) = h
  %Equal.sym(F.Strip, s, sk, a) : Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, _, n1, n2, u, v, ys}, Nil{}, M.wake(woke, 13n, todo))
  %Equal.sym(Bool, woke, False{}, b) : Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Nil{}, M.wake(_, 13n, todo))
  fa

def lane_new(+d: Co.Gear, +s: F.Strip, h: In.Track(Co.d_o(d), Co.d_v(d), 5n, 12n, M.Coal{}, s)) -> Co.Lane(d, s):
  (a, (b, c)) = h
  (a, b)

def coal_more(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +n: Nat, +s: F.Strip, +woke: Bool, +h: In.InNew(M.Coal{}, 13n, Co.d_o(Ff.e_d(e)), Co.d_v(Ff.e_d(e)), n, sk, s, woke), fa: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Nil{}, todo)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}, Nil{}, M.wake(woke, 13n, todo)):
  (+od, r1) = fa
  (+on, r2) = r1
  (+hsi, r3) = r2
  (ka, r4) = r3
  (+ar, r5) = r4
  (+yq, r6) = r5
  %Equal.sym(Bool, woke, Nat.is_eq(F.s_nap(sk), 60n), In.innew_woke(M.Coal{}, 13n, Co.d_o(Ff.e_d(e)), Co.d_v(Ff.e_d(e)), n, sk, s, woke, h)) : Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}, Nil{}, M.wake(_, 13n, todo))
  coal_new(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, todo, s, lane_new(Ff.e_d(e), s, In.innew_lane(M.Coal{}, 13n, Co.d_o(Ff.e_d(e)), Co.d_v(Ff.e_d(e)), n, sk, s, woke, h)), In.innew_nap(M.Coal{}, 13n, Co.d_o(Ff.e_d(e)), Co.d_v(Ff.e_d(e)), n, sk, s, woke, h), od, on, hsi, ar, yq)

# n coal came onto the belt.
def fed_facts(n: Nat, +e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +todo: +List<Nat>, +s: F.Strip, +woke: Bool, +h: In.InGrew(M.Coal{}, 13n, Co.d_o(Ff.e_d(e)), Co.d_v(Ff.e_d(e)), n, sk, s, woke), +fa: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Nil{}, todo)) -> Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}, Nil{}, M.wake(woke, 13n, todo)):
  match n:
    case 0n:
      coal_same(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, todo, s, woke, h, fa)
    case 1n+m:
      coal_more(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, todo, 1n+m, s, woke, h, fa)

# ---- The feeds ----

# The tick to come: f, b, c, the print z and the list todo.
def dock(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>) -> In.Dock:
  In.Dock{Du.env(f, b, c), Du.clean(z), todo}

def coal_z(+z: F.Z, +s: F.Strip) -> F.Z:
  In.with_coal(Du.clean(z), s)

def tk(+b: F.Beat, +c: Nat) -> B.Tick:
  B.tick_of(B.later(c), F.had_of(b))

def ps(+f: Du.Fix) -> +List<B.Part>:
  P5.parts(Du.f_t(f), Du.f_l(f))

def fill13(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +a: Nat) -> B.Fill:
  B.fill.go(6n, ps(f), tk(b, c), Some{13n}, Game.South{}, 17n, 1n, M.Coal{}, B.Fill{a, 0n, F.work_at(b, Du.clean(z), todo)})

def fill14(+f: Du.Fix, +b: F.Beat, +c: Nat, +a: Nat, +w: B.Work) -> B.Fill:
  B.fill.go(6n, ps(f), tk(b, c), Some{14n}, Game.South{}, 18n, 1n, M.Sand{}, B.Fill{a, 0n, w})

# r: coal left at the inlet, k: coal that went in, s: the belt then.
def Coal13(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +a: Nat, +r: Nat, +k: Nat, +s: F.Strip, +woke: Bool) -> Data:
  M.Both({fill13(f, b, c, z, todo, a) == B.Fill{r, k, F.work_at(b, coal_z(z, s), M.wake(woke, 13n, todo))} : B.Fill},
    M.Both(In.InGrew(M.Coal{}, 13n, Co.d_o(Du.f_d(f)), Co.d_v(Du.f_d(f)), k, F.z_k(z), s, woke), M.Both({Nat.add(r, k) == a : Nat}, St.OneOf(T.Le(1n+r, 1n), In.CoalShut(dock(f, b, c, z, todo), F.s_load(s))))))

def Coals(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +a: Nat) -> Data:
  Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +k => Sigma<&2, &2, F.Strip, +s => Sigma<&2, &2, Bool, +woke => Coal13(f, b, c, z, todo, a, r, k, s, woke)>>>>

def sum_one(+r: Nat, +k: Nat, +a: Nat, +e: {Nat.add(r, Nat.mul(k, 1n)) == a : Nat}) -> {Nat.add(r, k) == a : Nat}:
  %A.mul_one(k) : {Nat.add(r, _) == a : Nat}
  e

def shut_by(+d: In.Dock, +r: Nat, +l: M.Load, +m: M.Load, +e: {l == m : M.Load}, h: T.Le(1n+r, 1n) | In.CoalShut(d, m)) -> St.OneOf(T.Le(1n+r, 1n), In.CoalShut(d, l)):
  match h:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      %Equal.sym(M.Load, l, m, e) : St.OneOf(T.Le(1n+r, 1n), In.CoalShut(d, _))
      Inr{x}

def coal_at(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +a: Nat, +r: Nat, +k: Nat, +load: M.Load, +w: B.Work, +is0: {fill13(f, b, c, z, todo, a) == B.Fill{r, k, w} : B.Fill}, +sum: {Nat.add(r, Nat.mul(k, 1n)) == a : Nat}, sh: T.Le(1n+r, 1n) | In.CoalShut(dock(f, b, c, z, todo), load), p: In.CoalAt(dock(f, b, c, z, todo), k, load, w)) -> Coals(f, b, c, z, todo, a):
  (+s, p1) = p
  (+woke, p2) = p1
  (+el, p3) = p2
  (+ew, p4) = p3
  (fm, gr) = p4
  (r, (k, (s, (woke, (Equal.trans(B.Fill, fill13(f, b, c, z, todo, a), B.Fill{r, k, w}, B.Fill{r, k, F.work_at(b, coal_z(z, s), M.wake(woke, 13n, todo))}, is0, Equal.cong(B.Work, B.Fill, y => B.Fill{r, k, y}, w, F.work_at(b, coal_z(z, s), M.wake(woke, 13n, todo)), ew)),
    (gr, (sum_one(r, k, a, sum), shut_by(dock(f, b, c, z, todo), r, F.s_load(s), load, el, sh))))))))

def coal_from(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +a: Nat, +fl: B.Fill, +is0: {fill13(f, b, c, z, todo, a) == fl : B.Fill}, h: Arr.Filled(~In.Dock, ~(y => m => l => v => In.CoalAt(y, m, l, v)), ~(y => In.coal_site(y)), ~(y => l => In.CoalShut(y, l)), dock(f, b, c, z, todo), 1n, a, fl)) -> Coals(f, b, c, z, todo, a):
  match fl:
    case B.Fill{+r, +k, +w}:
      (+load, h1) = h
      (p, h2) = h1
      (+sum, sh) = h2
      coal_at(f, b, c, z, todo, a, r, k, load, w, is0, sum, sh, p)

def track_of(+d: Co.Gear, +s: F.Strip, h: Ff.Kay(d, s)) -> In.Track(Co.d_o(d), Co.d_v(d), 5n, 12n, M.Coal{}, s):
  (a, n) = h
  (r, t) = a
  (r, (t, n))

def kay_at(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Facts(e, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo)) -> Ff.Kay(Ff.e_d(e), sk):
  (a, (b, (c, (d, r)))) = h
  d

def coal_firm(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, fm: Du.Firm(f), dn: Du.Dawn(f, b, c, z, todo)) -> In.CoalFirm(dock(f, b, c, z, todo)):
  (fq, r) = fm
  (ro, r2) = r
  (fd, seven) = r2
  (fs, r3) = fd
  (+sp, wd) = r3
  (cl, q) = dn
  (fa, lw) = q
  (wd, ((Dr.speed_apart(Co.d_o(Du.f_d(f)), Co.d_g(Du.f_d(f)), Co.d_s(Du.f_d(f)), Co.d_v(Du.f_d(f)), 5n, sp), seven), (track_of(Du.f_d(f), F.z_k(z), kay_at(Du.env(f, b, c), F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), False{}, Nil{}, todo, fa)), lw)))

def coals(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +a: Nat, +fm: Du.Firm(f), +dn: Du.Dawn(f, b, c, z, todo)) -> Coals(f, b, c, z, todo, a):
  coal_from(f, b, c, z, todo, a, fill13(f, b, c, z, todo, a), {==}, In.coal_fills(dock(f, b, c, z, todo), 1n, a, coal_firm(f, b, c, z, todo, fm, dn)))
