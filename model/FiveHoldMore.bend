import Base
import ./Arith.bend as A
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveFacts.bend as Ff
import ./FiveHold.bend as Ho
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveOrder.bend as Od
import ./FiveShip.bend as Sh
import ./FiveSilica.bend as Sa
import ./FiveSilicaMore.bend as Sm
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# The unloader 6 takes silicon from H; and what is left of the updates after
# each kind of visit. Written by explore/three/gen/hold5.py.

def laid_six(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +n: Nat, +u1: F.Arm, +s: F.Strip, +woke: Bool, wo: M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sj) : Bool}), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, 1n+n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{2n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, 1n+n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{2n, rest})) -> Ho.Listed(Ff.places(Ff.Core{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u1, v, ys}), M.wake(woke, 15n, rest), Con{2n, done}):
  (+e1, e2) = wo
  %Equal.sym(Bool, woke, Fm.wakes(sj), e2) : Ho.Listed(Ff.places(Ff.Core{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u1, v, ys}), M.wake(_, 15n, rest), Con{2n, done})
  %Equal.sym(Nat, F.s_nap(s), 0n, e1) : Ho.Listed([Od.Place{0n, 0n}, Od.Place{2n, 0n}, Od.Place{3n, 0n}, Od.Place{5n, 0n}, Od.Place{6n, Ff.idle(F.s_nap(sc))}, Od.Place{7n, 0n}, Od.Place{8n, 0n}, Od.Place{9n, 0n}, Od.Place{12n, 0n}, Od.Place{13n, Ff.idle(F.s_nap(sk))}, Od.Place{14n, 0n}, Od.Place{15n, Ff.idle(_)}, Od.Place{16n, Ff.idle(F.s_nap(si))}, Od.Place{17n, Ff.idle(n1)}, Od.Place{18n, Ff.idle(n2)}, Od.Place{19n, 0n}, Od.Place{20n, 0n}, Od.Place{21n, 0n}], M.wake(Fm.wakes(sj), 15n, rest), Con{2n, done})
  Ho.woken(Fm.wakes(sj), Ff.places(Ff.Core{ma, mr, 1n+n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), 2n, 15n, rest, done, od, on, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, ({==}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))))), {==})

def hold_six_si_in(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +rest: +List<Nat>, +f: Fl.Fit(Ff.e_q(e)), +n: Nat, +u1: F.Arm, +ar1: Ff.Arms(u1, v), +s: F.Strip, +woke: Bool, +fi: Fl.More(Ff.e_q(e), Fm.X{}, 1n, sj, s, woke), +od: Od.Ord(Ff.places(Ff.Core{ma, mr, 1n+n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{2n, rest}, done), +on: Od.Only(Ff.places(Ff.Core{ma, mr, 1n+n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), Con{2n, rest}), +hsi: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, 1n+n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{2n, rest})), +ka: Ff.Kay(Ff.e_d(e), sk), +ar: Ff.Arms(u, v), +yq: {M.ones(ys) == L.count(done, 14n) : Nat}, +lq: Ff.Late(sk, L.count(Con{2n, rest}, 13n)), +kn: Od.Only(Ff.names(), done)) -> Ff.Facts(e, Ff.Core{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u1, v, ys}, Con{2n, done}, M.wake(woke, 15n, rest)):
  +lo = {laid_six(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, n, u1, s, woke, Fl.more_awake(Ff.e_q(e), Fm.X{}, 1n, sj, s, woke, fi), od, on) : Ho.Listed(Ff.places(Ff.Core{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u1, v, ys}), M.wake(woke, 15n, rest), Con{2n, done})}
  (M.fst(Od.Ord(Ff.places(Ff.Core{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u1, v, ys}), M.wake(woke, 15n, rest), Con{2n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u1, v, ys}), M.wake(woke, 15n, rest)), lo), (M.snd(Od.Ord(Ff.places(Ff.Core{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u1, v, ys}), M.wake(woke, 15n, rest), Con{2n, done}), Od.Only(Ff.places(Ff.Core{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u1, v, ys}), M.wake(woke, 15n, rest)), lo), (Ho.relist(e, ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), L.count(M.wake(woke, 15n, rest), 6n), L.count(M.wake(woke, 15n, rest), 15n), L.count(M.wake(woke, 15n, rest), 16n), Ho.count_woke(woke, 15n, rest, 6n), Ho.count_woke(woke, 15n, rest, 15n), Ho.count_woke(woke, 15n, rest, 16n), Sm.six_sells(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, L.count(done, 0n), L.count(done, 3n), L.count(done, 5n), L.count(done, 7n), L.count(done, 9n), L.count(rest, 6n), L.count(rest, 15n), L.count(rest, 16n), f, n, s, woke, fi, hsi)), (ka, (ar1, (yq, (Ho.late_up(sk, L.count(rest, 13n), L.count(M.wake(woke, 15n, rest), 13n), Ho.count_woke(woke, 15n, rest, 13n), lq), ({==}, kn))))))))

# The unloader 6 takes silicon.
law hold_six_si:
  for +e: Ff.Env
  for +ma: Nat
  for +mr: Nat
  for +mh: Nat
  for +ml: Nat
  for +me: Nat
  for +la: Nat
  for +lr: Nat
  for +lh: Nat
  for +ll: Nat
  for +le: Nat
  for +pa: U32
  for +pr: U32
  for +ph: U32
  for +pl: U32
  for +pe: U32
  for +sc: F.Strip
  for +sj: F.Strip
  for +si: F.Strip
  for +sk: F.Strip
  for +n1: Nat
  for +n2: Nat
  for +u: F.Arm
  for +v: F.Arm
  for +ys: Bool
  for +done: +List<Nat>
  for +rest: +List<Nat>
  for +f: Fl.Fit(Ff.e_q(e))
  for +n: Nat
  for +u1: F.Arm
  for +ar1: Ff.Arms(u1, v)
  for +s: F.Strip
  for +woke: Bool
  for +fi: Fl.More(Ff.e_q(e), Fm.X{}, 1n, sj, s, woke)
  for h: Ff.Facts(e, Ff.Core{ma, mr, 1n+n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, Con{2n, rest})
  Ff.Facts(e, Ff.Core{ma, mr, n, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u1, v, ys}, Con{2n, done}, M.wake(woke, 15n, rest))

def hold_six_si(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, n, u1, ar1, s, woke, fi, h):
  (+od, h1) = h
  (+on, h2) = h1
  (+hsi, h3) = h2
  (+ka, h4) = h3
  (+ar, h5) = h4
  (+yq, h6) = h5
  (+lq, kn) = h6
  hold_six_si_in(e, ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys, done, rest, f, n, u1, ar1, s, woke, fi, od, on, hsi, ka, ar, yq, lq, kn)

# ---- What is left of the updates ----

def fuel_plain(+n: Nat, +c: Ff.Core, +i: Nat, +rest: +List<Nat>, +h: Ff.Fuel(1n+n, c, Con{i, rest})) -> Ff.Fuel(n, c, rest):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.K{1n}, T.V{2n}}}], [Ff.napping(c), M.len(rest), n], (h, Unit{}), {==})

def fuel_sc(+n: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +i: Nat, +rest: +List<Nat>, +s: F.Strip, +h: Ff.Fuel(1n+n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{i, rest})) -> Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}, Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)):
  %Equal.sym(Nat, M.len(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), M.len(rest), Ho.len_off(Nat.is_eq(F.s_nap(s), 60n), rest)) : T.Le(Nat.add(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), Nat.mul(2n, _)), n)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.V{7n}}}, T.V{8n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{8n}}}, T.Claim{T.V{6n}, T.K{1n}}], [Ff.idle(F.s_nap(sc)), Ff.idle(F.s_nap(sk)), Ff.idle(F.s_nap(sj)), Ff.idle(F.s_nap(si)), Ff.idle(n1), Ff.idle(n2), Ff.idle(F.s_nap(s)), M.len(rest), n], (h, (Ho.ones_most(Nat.is_eq(F.s_nap(s), 60n)), Unit{})), {==})

def fuel_put_sc(+n: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +i: Nat, +rest: +List<Nat>, +s: F.Strip, +woke: Bool, +h: Ff.Fuel(1n+n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{i, rest}), wo: St.OneOf(M.Both({s == sc : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sc) : Bool}))) -> Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}, M.wake(woke, 6n, rest)):
  match wo:
    case Inl{(e1, e2)}:
      %Equal.sym(F.Strip, s, sc, e1) : Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, _, sj, si, sk, n1, n2, u, v, ys}, M.wake(woke, 6n, rest))
      %Equal.sym(Bool, woke, False{}, e2) : Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, M.wake(_, 6n, rest))
      fuel_plain(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, i, rest, h)
    case Inr{(e1, e2)}:
      %Equal.sym(Bool, woke, Fm.wakes(sc), e2) : Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}, M.wake(_, 6n, rest))
      %Equal.sym(Nat, M.len(M.wake(Fm.wakes(sc), 6n, rest)), Nat.add(M.ones(Fm.wakes(sc)), M.len(rest)), Od.len_wake(Fm.wakes(sc), 6n, rest)) : T.Le(Nat.add(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, s, sj, si, sk, n1, n2, u, v, ys}), Nat.mul(2n, _)), n)
      %Equal.sym(Nat, F.s_nap(s), 0n, e1) : T.Le(Nat.add(Nat.add(Ff.idle(_), Nat.add(Ff.idle(F.s_nap(sk)), Nat.add(Ff.idle(F.s_nap(sj)), Nat.add(Ff.idle(F.s_nap(si)), Nat.add(Ff.idle(n1), Nat.add(Ff.idle(n2), 0n)))))), Nat.mul(2n, Nat.add(M.ones(Fm.wakes(sc)), M.len(rest)))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.V{0n}, T.V{7n}}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{0n}, T.K{1n}}], [Ff.idle(F.s_nap(sc)), Ff.idle(F.s_nap(sk)), Ff.idle(F.s_nap(sj)), Ff.idle(F.s_nap(si)), Ff.idle(n1), Ff.idle(n2), n, M.len(rest)], (h, (Ho.ones_most(Fm.wakes(sc)), Unit{})), {==})

def fuel_sk(+n: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +i: Nat, +rest: +List<Nat>, +s: F.Strip, +h: Ff.Fuel(1n+n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{i, rest})) -> Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}, Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)):
  %Equal.sym(Nat, M.len(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), M.len(rest), Ho.len_off(Nat.is_eq(F.s_nap(s), 60n), rest)) : T.Le(Nat.add(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}), Nat.mul(2n, _)), n)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{6n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.V{7n}}}, T.V{8n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{8n}}}, T.Claim{T.V{6n}, T.K{1n}}], [Ff.idle(F.s_nap(sc)), Ff.idle(F.s_nap(sk)), Ff.idle(F.s_nap(sj)), Ff.idle(F.s_nap(si)), Ff.idle(n1), Ff.idle(n2), Ff.idle(F.s_nap(s)), M.len(rest), n], (h, (Ho.ones_most(Nat.is_eq(F.s_nap(s), 60n)), Unit{})), {==})

def fuel_sj(+n: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +i: Nat, +rest: +List<Nat>, +s: F.Strip, +h: Ff.Fuel(1n+n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{i, rest})) -> Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}, Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)):
  %Equal.sym(Nat, M.len(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), M.len(rest), Ho.len_off(Nat.is_eq(F.s_nap(s), 60n), rest)) : T.Le(Nat.add(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), Nat.mul(2n, _)), n)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.V{7n}}}, T.V{8n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{8n}}}, T.Claim{T.V{6n}, T.K{1n}}], [Ff.idle(F.s_nap(sc)), Ff.idle(F.s_nap(sk)), Ff.idle(F.s_nap(sj)), Ff.idle(F.s_nap(si)), Ff.idle(n1), Ff.idle(n2), Ff.idle(F.s_nap(s)), M.len(rest), n], (h, (Ho.ones_most(Nat.is_eq(F.s_nap(s), 60n)), Unit{})), {==})

def fuel_put_sj(+n: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +i: Nat, +rest: +List<Nat>, +s: F.Strip, +woke: Bool, +h: Ff.Fuel(1n+n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{i, rest}), wo: St.OneOf(M.Both({s == sj : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(sj) : Bool}))) -> Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}, M.wake(woke, 15n, rest)):
  match wo:
    case Inl{(e1, e2)}:
      %Equal.sym(F.Strip, s, sj, e1) : Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, _, si, sk, n1, n2, u, v, ys}, M.wake(woke, 15n, rest))
      %Equal.sym(Bool, woke, False{}, e2) : Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, M.wake(_, 15n, rest))
      fuel_plain(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, i, rest, h)
    case Inr{(e1, e2)}:
      %Equal.sym(Bool, woke, Fm.wakes(sj), e2) : Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}, M.wake(_, 15n, rest))
      %Equal.sym(Nat, M.len(M.wake(Fm.wakes(sj), 15n, rest)), Nat.add(M.ones(Fm.wakes(sj)), M.len(rest)), Od.len_wake(Fm.wakes(sj), 15n, rest)) : T.Le(Nat.add(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, s, si, sk, n1, n2, u, v, ys}), Nat.mul(2n, _)), n)
      %Equal.sym(Nat, F.s_nap(s), 0n, e1) : T.Le(Nat.add(Nat.add(Ff.idle(F.s_nap(sc)), Nat.add(Ff.idle(F.s_nap(sk)), Nat.add(Ff.idle(_), Nat.add(Ff.idle(F.s_nap(si)), Nat.add(Ff.idle(n1), Nat.add(Ff.idle(n2), 0n)))))), Nat.mul(2n, Nat.add(M.ones(Fm.wakes(sj)), M.len(rest)))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.V{2n}, T.V{7n}}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{2n}, T.K{1n}}], [Ff.idle(F.s_nap(sc)), Ff.idle(F.s_nap(sk)), Ff.idle(F.s_nap(sj)), Ff.idle(F.s_nap(si)), Ff.idle(n1), Ff.idle(n2), n, M.len(rest)], (h, (Ho.ones_most(Fm.wakes(sj)), Unit{})), {==})

def fuel_si(+n: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +i: Nat, +rest: +List<Nat>, +s: F.Strip, +h: Ff.Fuel(1n+n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{i, rest})) -> Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}, Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)):
  %Equal.sym(Nat, M.len(Sh.todo_of(Nat.is_eq(F.s_nap(s), 60n), rest)), M.len(rest), Ho.len_off(Nat.is_eq(F.s_nap(s), 60n), rest)) : T.Le(Nat.add(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), Nat.mul(2n, _)), n)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{6n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.V{7n}}}, T.V{8n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{8n}}}, T.Claim{T.V{6n}, T.K{1n}}], [Ff.idle(F.s_nap(sc)), Ff.idle(F.s_nap(sk)), Ff.idle(F.s_nap(sj)), Ff.idle(F.s_nap(si)), Ff.idle(n1), Ff.idle(n2), Ff.idle(F.s_nap(s)), M.len(rest), n], (h, (Ho.ones_most(Nat.is_eq(F.s_nap(s), 60n)), Unit{})), {==})

def fuel_put_si(+n: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +i: Nat, +rest: +List<Nat>, +s: F.Strip, +woke: Bool, +h: Ff.Fuel(1n+n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{i, rest}), wo: St.OneOf(M.Both({s == si : F.Strip}, {woke == False{} : Bool}), M.Both({F.s_nap(s) == 0n : Nat}, {woke == Fm.wakes(si) : Bool}))) -> Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}, M.wake(woke, 16n, rest)):
  match wo:
    case Inl{(e1, e2)}:
      %Equal.sym(F.Strip, s, si, e1) : Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, _, sk, n1, n2, u, v, ys}, M.wake(woke, 16n, rest))
      %Equal.sym(Bool, woke, False{}, e2) : Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, M.wake(_, 16n, rest))
      fuel_plain(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, i, rest, h)
    case Inr{(e1, e2)}:
      %Equal.sym(Bool, woke, Fm.wakes(si), e2) : Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}, M.wake(_, 16n, rest))
      %Equal.sym(Nat, M.len(M.wake(Fm.wakes(si), 16n, rest)), Nat.add(M.ones(Fm.wakes(si)), M.len(rest)), Od.len_wake(Fm.wakes(si), 16n, rest)) : T.Le(Nat.add(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, s, sk, n1, n2, u, v, ys}), Nat.mul(2n, _)), n)
      %Equal.sym(Nat, F.s_nap(s), 0n, e1) : T.Le(Nat.add(Nat.add(Ff.idle(F.s_nap(sc)), Nat.add(Ff.idle(F.s_nap(sk)), Nat.add(Ff.idle(F.s_nap(sj)), Nat.add(Ff.idle(_), Nat.add(Ff.idle(n1), Nat.add(Ff.idle(n2), 0n)))))), Nat.mul(2n, Nat.add(M.ones(Fm.wakes(si)), M.len(rest)))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.V{3n}, T.V{7n}}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{6n}}}, T.Claim{T.V{3n}, T.K{1n}}], [Ff.idle(F.s_nap(sc)), Ff.idle(F.s_nap(sk)), Ff.idle(F.s_nap(sj)), Ff.idle(F.s_nap(si)), Ff.idle(n1), Ff.idle(n2), n, M.len(rest)], (h, (Ho.ones_most(Fm.wakes(si)), Unit{})), {==})

def fuel_n1(+n: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +i: Nat, +rest: +List<Nat>, +n9: Nat, +h: Ff.Fuel(1n+n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{i, rest})) -> Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n9, n2, u, v, ys}, Sh.todo_of(Nat.is_eq(n9, 60n), rest)):
  %Equal.sym(Nat, M.len(Sh.todo_of(Nat.is_eq(n9, 60n), rest)), M.len(rest), Ho.len_off(Nat.is_eq(n9, 60n), rest)) : T.Le(Nat.add(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n9, n2, u, v, ys}), Nat.mul(2n, _)), n)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{6n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.V{7n}}}, T.V{8n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{8n}}}, T.Claim{T.V{6n}, T.K{1n}}], [Ff.idle(F.s_nap(sc)), Ff.idle(F.s_nap(sk)), Ff.idle(F.s_nap(sj)), Ff.idle(F.s_nap(si)), Ff.idle(n1), Ff.idle(n2), Ff.idle(n9), M.len(rest), n], (h, (Ho.ones_most(Nat.is_eq(n9, 60n)), Unit{})), {==})

def fuel_n2(+n: Nat, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +i: Nat, +rest: +List<Nat>, +n9: Nat, +h: Ff.Fuel(1n+n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, Con{i, rest})) -> Ff.Fuel(n, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n9, u, v, ys}, Sh.todo_of(Nat.is_eq(n9, 60n), rest)):
  %Equal.sym(Nat, M.len(Sh.todo_of(Nat.is_eq(n9, 60n), rest)), M.len(rest), Ho.len_off(Nat.is_eq(n9, 60n), rest)) : T.Le(Nat.add(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n9, u, v, ys}), Nat.mul(2n, _)), n)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{6n}, T.K{0n}}}}}}}, T.Times{2n, T.V{7n}}}, T.V{8n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.K{0n}}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{8n}}}, T.Claim{T.V{6n}, T.K{1n}}], [Ff.idle(F.s_nap(sc)), Ff.idle(F.s_nap(sk)), Ff.idle(F.s_nap(sj)), Ff.idle(F.s_nap(si)), Ff.idle(n1), Ff.idle(n2), Ff.idle(n9), M.len(rest), n], (h, (Ho.ones_most(Nat.is_eq(n9, 60n)), Unit{})), {==})
