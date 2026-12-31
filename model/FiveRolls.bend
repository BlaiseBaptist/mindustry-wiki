import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveBoard.bend as P
import ./FiveKay.bend as Cl
import ./FiveCook.bend as Ck
import ./FiveCooks.bend as Co
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveHold.bend as Ho
import ./FiveHoldMore.bend as Hm
import ./FiveLanes.bend as Fl
import ./FiveLink.bend as Lk
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveOrder.bend as Od
import ./FiveOven.bend as Ov
import ./FiveQuiet.bend as Qu
import ./FiveShip.bend as Sh
import ./FiveSilica.bend as Sa
import ./FiveSilicaMore.bend as Sm
import ./FiveSilicon.bend as Sil
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# A visit of a belt, the phase end, the phase conveyor outside or a way out
# keeps what FiveFacts.bend says of the tick. Written by explore/three/gen/rolls5.py.

# ---- An empty belt stays empty ----

def is_bare(m: M.Load) -> Bool:
  match m:
    case M.Empty{}:
      True{}
    case o:
      False{}

def bare_load(+o: U32, +v: Nat, +it: M.Item, d: Dr.Due, m: M.Load, +n: {Dr.many(d) == 0n : Nat}, r: Dr.Row(o, v, 12n, it, d, m)) -> {m == M.Empty{} : M.Load}:
  match d m:
    case Dr.D0{} M.Empty{}:
      {==}
    case Dr.D1{+a} m:
      Empty.absurd({m == M.Empty{} : M.Load}, A.false_true(A.le_of_eq(1n, 0n, n)))
    case Dr.D2{+a, +b} m:
      Empty.absurd({m == M.Empty{} : M.Load}, A.false_true(A.le_of_eq(2n, 0n, n)))
    case Dr.D3{+a, +b, +c} m:
      Empty.absurd({m == M.Empty{} : M.Load}, A.false_true(A.le_of_eq(3n, 0n, n)))
    case Dr.D0{} M.One{a, p}:
      Empty.absurd({M.One{a, p} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Two{a, p, b, q}:
      Empty.absurd({M.Two{a, p, b, q} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Three{a, p, b, q, c, s}:
      Empty.absurd({M.Three{a, p, b, q, c, s} == M.Empty{} : M.Load}, r)

def bare_due(+o: U32, +v: Nat, +it: M.Item, d: Dr.Due, m: M.Load, +e: {is_bare(m) == True{} : Bool}, r: Dr.Row(o, v, 12n, it, d, m)) -> {Dr.many(d) == 0n : Nat}:
  match d m:
    case Dr.D0{} m:
      {==}
    case Dr.D1{a} M.Empty{}:
      Empty.absurd({1n == 0n : Nat}, r)
    case Dr.D2{a, b} M.Empty{}:
      Empty.absurd({2n == 0n : Nat}, r)
    case Dr.D3{a, b, c} M.Empty{}:
      Empty.absurd({3n == 0n : Nat}, r)
    case Dr.D1{a} M.One{b, p}:
      Empty.absurd({1n == 0n : Nat}, A.false_true(e))
    case Dr.D1{a} M.Two{b, p, c, q}:
      Empty.absurd({1n == 0n : Nat}, A.false_true(e))
    case Dr.D1{a} M.Three{b, p, c, q, f, s}:
      Empty.absurd({1n == 0n : Nat}, A.false_true(e))
    case Dr.D2{a, g} M.One{b, p}:
      Empty.absurd({2n == 0n : Nat}, A.false_true(e))
    case Dr.D2{a, g} M.Two{b, p, c, q}:
      Empty.absurd({2n == 0n : Nat}, A.false_true(e))
    case Dr.D2{a, g} M.Three{b, p, c, q, f, s}:
      Empty.absurd({2n == 0n : Nat}, A.false_true(e))
    case Dr.D3{a, g, h} M.One{b, p}:
      Empty.absurd({3n == 0n : Nat}, A.false_true(e))
    case Dr.D3{a, g, h} M.Two{b, p, c, q}:
      Empty.absurd({3n == 0n : Nat}, A.false_true(e))
    case Dr.D3{a, g, h} M.Three{b, p, c, q, f, s}:
      Empty.absurd({3n == 0n : Nat}, A.false_true(e))

def roll_bare(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Sh.Ship, +z: F.Z, +rest: +List<Nat>, +e: {F.s_load(Sh.strip(w, z)) == M.Empty{} : M.Load}) -> {is_bare(Sh.load_of(Sh.rolled(q, Sh.Here{t, l, b, k, w, z, rest}))) == True{} : Bool}:
  %Equal.sym(M.Load, F.s_load(Sh.strip(w, z)), M.Empty{}, e) : {is_bare(Sh.load_of(B.roll(_, F.s_nap(Sh.strip(w, z)), Fl.q_s(q), M.one(), P.parts(t, l), k, B.Lane{Sh.at(w), Some{Sh.rim(w)}, Sh.rot_of(w)}, F.work_at(b, z, rest)))) == True{} : Bool}
  {==}

def nap_of(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Sh.Ship, +z: F.Z, +rest: +List<Nat>, +s: F.Strip, +r0: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(Sh.strip(w, z)), F.s_load(Sh.strip(w, z))), +r1: Dr.Row(Fl.q_o(q), Fl.q_v(q), 12n, M.Silicon{}, F.s_due(s), F.s_load(s)),
  +e: {F.s_load(s) == Sh.load_of(Sh.rolled(q, Sh.Here{t, l, b, k, w, z, rest})) : M.Load}, +a: Nat, x: St.OneOf(M.Both({Dr.many(F.s_due(Sh.strip(w, z))) == 0n : Nat}, {F.s_nap(s) == a : Nat}), M.Both(T.Le(1n, Dr.many(F.s_due(Sh.strip(w, z)))), {F.s_nap(s) == 0n : Nat}))) -> St.OneOf({Dr.many(F.s_due(s)) == 0n : Nat}, {F.s_nap(s) == 0n : Nat}):
  match x:
    case Inr{(h, n)}:
      Inr{n}
    case Inl{(+n, h)}:
      Inl{bare_due(Fl.q_o(q), Fl.q_v(q), M.Silicon{}, F.s_due(s), F.s_load(s), (%Equal.sym(M.Load, F.s_load(s), Sh.load_of(Sh.rolled(q, Sh.Here{t, l, b, k, w, z, rest})), e) : {is_bare(_) == True{} : Bool}
        roll_bare(q, t, l, b, k, w, z, rest, bare_load(Fl.q_o(q), Fl.q_v(q), M.Silicon{}, F.s_due(Sh.strip(w, z)), F.s_load(Sh.strip(w, z)), n, r0))), r1)}

# What a visit leaves on a silicon belt has the belt's facts again.
def Left(+q: Fl.Gear, +w: Sh.Ship, +z: F.Z, +s: F.Strip, +sd: Nat) -> Data:
  M.Both(Fl.Lane(q, Sh.lane_of(w), s), M.Both(T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(Sh.strip(w, z))))), {Nat.add(sd, Dr.many(F.s_due(s))) == Nat.add(F.z_sold(z), Dr.many(F.s_due(Sh.strip(w, z)))) : Nat}))

def left_of(+q: Fl.Gear, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Sh.Ship, +z: F.Z, +rest: +List<Nat>, +s: F.Strip, +sd: Nat, +la: Fl.Lane(q, Sh.lane_of(w), Sh.strip(w, z)), h: Sh.Moves(q, Sh.Here{t, l, b, k, w, z, rest}, Sh.strip(w, z), s, sd)) -> Left(q, w, z, s, sd):
  (+row, (low, (+tall, (sum, (fa, (load, nap)))))) = h
  ((row, (A.le_trans(Dr.rear(F.s_due(s)), Dr.roof(Dr.many(F.s_due(s)), 28n, 12n), 1n+Dr.roof(Dr.many(F.s_due(s)), 28n, 12n), tall, A.le_succ(Dr.roof(Dr.many(F.s_due(s)), 28n, 12n))),
    (nap_of(q, t, l, b, k, w, z, rest, s, Fl.lane_row(q, Sh.lane_of(w), Sh.strip(w, z), la), row, load, M.doze(Nat.is_lt(F.s_nap(Sh.strip(w, z)), 60n), F.s_nap(Sh.strip(w, z))), nap), Inl{low}))), (fa, sum))

def room_of(+e: Ff.Env, h: Ff.Gear(e)) -> Op.Room(Ff.e_q(e)):
  (a, (b, r)) = h
  b

def quick_of(+e: Ff.Env, h: Ff.Gear(e)) -> Cl.Fit(Ff.e_d(e)):
  (a, (b, (c, r))) = h
  c

# ---- The silicon belts ----

def lane_c(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo))) -> Fl.Lane(Ff.e_q(e), F.Cee{}, sc):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, (q9, (q10, q11))))))))))) = h
  q9

def roll_c_all(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{6n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{6n, rest}), +runs: Ff.Runs(e, ms, z0, z), +s: F.Strip, +sd: Nat, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{6n, rest})) == F.work_at(Ff.e_b(e), Sh.after(Sh.Cee{}, z, s, sd), Sh.todo_of(Sh.off(s), rest)) : B.Work}, +mo: Sh.Moves(Ff.e_q(e), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Cee{}, z, rest}, F.z_c(z), s, sd), h: Left(Ff.e_q(e), Sh.Cee{}, z, s, sd)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{6n, rest}))):
  (+la, (+fa, sum)) = h
  Co.add(e, n, z0, z, ms, rest, Ff.Roll{Sh.Cee{}, s, sd}, Sh.todo_of(Sh.off(s), rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{6n, rest})), eq, Ho.hold_c(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, Co.fit_of(e, gear), room_of(e, gear), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Cee{}, z, rest}, s, sd, {==}, mo, fa, la, facts),
    Hm.fuel_sc(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 6n, rest, s, fuel), sum, Co.new_of(e, Ff.core(z), 6n, rest, F.z_done(z), {==}, facts), (facts, runs))

def roll_c_mo(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{6n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{6n, rest}), +runs: Ff.Runs(e, ms, z0, z), +s: F.Strip, +sd: Nat, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{6n, rest})) == F.work_at(Ff.e_b(e), Sh.after(Sh.Cee{}, z, s, sd), Sh.todo_of(Sh.off(s), rest)) : B.Work}, +mo: Sh.Moves(Ff.e_q(e), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Cee{}, z, rest}, F.z_c(z), s, sd)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{6n, rest}))):
  roll_c_all(e, n, z0, z, rest, ms, gear, facts, fuel, runs, s, sd, eq, mo, left_of(Ff.e_q(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Cee{}, z, rest, s, sd, lane_c(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{6n, rest}, Co.silica(e, Ff.core(z), F.z_done(z), Con{6n, rest}, facts)), mo))

def roll_c_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{6n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{6n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Sh.Ships(Ff.e_q(e), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Cee{}, z, rest}, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{6n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{6n, rest}))):
  (+s, y) = h
  (+sd, y1) = y
  (+eq, mo) = y1
  roll_c_mo(e, n, z0, z, rest, ms, gear, facts, fuel, runs, s, sd, eq, mo)

law turn_c:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{6n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{6n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{6n, rest})))

def turn_c(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  roll_c_in(e, n, z0, z, rest, ms, gear, facts, fuel, runs, Sh.ship_goes(Ff.e_q(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Cee{}, z, rest, Co.fit_of(e, gear), lane_c(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{6n, rest}, Co.silica(e, Ff.core(z), F.z_done(z), Con{6n, rest}, facts))))

def lane_j(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo))) -> Fl.Lane(Ff.e_q(e), F.Jay{}, sj):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, (q9, (q10, q11))))))))))) = h
  q10

def roll_j_all(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{15n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{15n, rest}), +runs: Ff.Runs(e, ms, z0, z), +s: F.Strip, +sd: Nat, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{15n, rest})) == F.work_at(Ff.e_b(e), Sh.after(Sh.Jay{}, z, s, sd), Sh.todo_of(Sh.off(s), rest)) : B.Work}, +mo: Sh.Moves(Ff.e_q(e), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Jay{}, z, rest}, F.z_j(z), s, sd), h: Left(Ff.e_q(e), Sh.Jay{}, z, s, sd)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{15n, rest}))):
  (+la, (+fa, sum)) = h
  Co.add(e, n, z0, z, ms, rest, Ff.Roll{Sh.Jay{}, s, sd}, Sh.todo_of(Sh.off(s), rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{15n, rest})), eq, Ho.hold_j(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, s, fa, la, facts),
    Hm.fuel_sj(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 15n, rest, s, fuel), sum, Co.new_of(e, Ff.core(z), 15n, rest, F.z_done(z), {==}, facts), (facts, runs))

def roll_j_mo(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{15n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{15n, rest}), +runs: Ff.Runs(e, ms, z0, z), +s: F.Strip, +sd: Nat, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{15n, rest})) == F.work_at(Ff.e_b(e), Sh.after(Sh.Jay{}, z, s, sd), Sh.todo_of(Sh.off(s), rest)) : B.Work}, +mo: Sh.Moves(Ff.e_q(e), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Jay{}, z, rest}, F.z_j(z), s, sd)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{15n, rest}))):
  roll_j_all(e, n, z0, z, rest, ms, gear, facts, fuel, runs, s, sd, eq, mo, left_of(Ff.e_q(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Jay{}, z, rest, s, sd, lane_j(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{15n, rest}, Co.silica(e, Ff.core(z), F.z_done(z), Con{15n, rest}, facts)), mo))

def roll_j_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{15n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{15n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Sh.Ships(Ff.e_q(e), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Jay{}, z, rest}, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{15n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{15n, rest}))):
  (+s, y) = h
  (+sd, y1) = y
  (+eq, mo) = y1
  roll_j_mo(e, n, z0, z, rest, ms, gear, facts, fuel, runs, s, sd, eq, mo)

law turn_j:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{15n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{15n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{15n, rest})))

def turn_j(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  roll_j_in(e, n, z0, z, rest, ms, gear, facts, fuel, runs, Sh.ship_goes(Ff.e_q(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Jay{}, z, rest, Co.fit_of(e, gear), lane_j(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{15n, rest}, Co.silica(e, Ff.core(z), F.z_done(z), Con{15n, rest}, facts))))

def lane_i(+e: Ff.Env, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Sa.Facts(Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e), Ff.sn(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo))) -> Fl.Lane(Ff.e_q(e), F.Eye{}, si):
  (q0, (q1, (q2, (q3, (q4, (q5, (q6, (q7, (q8, (q9, (q10, q11))))))))))) = h
  q11

def roll_i_all(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{16n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{16n, rest}), +runs: Ff.Runs(e, ms, z0, z), +s: F.Strip, +sd: Nat, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{16n, rest})) == F.work_at(Ff.e_b(e), Sh.after(Sh.Eye{}, z, s, sd), Sh.todo_of(Sh.off(s), rest)) : B.Work}, +mo: Sh.Moves(Ff.e_q(e), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Eye{}, z, rest}, F.z_i(z), s, sd), h: Left(Ff.e_q(e), Sh.Eye{}, z, s, sd)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{16n, rest}))):
  (+la, (+fa, sum)) = h
  Co.add(e, n, z0, z, ms, rest, Ff.Roll{Sh.Eye{}, s, sd}, Sh.todo_of(Sh.off(s), rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{16n, rest})), eq, Ho.hold_i(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, s, fa, la, facts),
    Hm.fuel_si(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 16n, rest, s, fuel), sum, Co.new_of(e, Ff.core(z), 16n, rest, F.z_done(z), {==}, facts), (facts, runs))

def roll_i_mo(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{16n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{16n, rest}), +runs: Ff.Runs(e, ms, z0, z), +s: F.Strip, +sd: Nat, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{16n, rest})) == F.work_at(Ff.e_b(e), Sh.after(Sh.Eye{}, z, s, sd), Sh.todo_of(Sh.off(s), rest)) : B.Work}, +mo: Sh.Moves(Ff.e_q(e), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Eye{}, z, rest}, F.z_i(z), s, sd)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{16n, rest}))):
  roll_i_all(e, n, z0, z, rest, ms, gear, facts, fuel, runs, s, sd, eq, mo, left_of(Ff.e_q(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Eye{}, z, rest, s, sd, lane_i(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{16n, rest}, Co.silica(e, Ff.core(z), F.z_done(z), Con{16n, rest}, facts)), mo))

def roll_i_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{16n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{16n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Sh.Ships(Ff.e_q(e), Sh.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Eye{}, z, rest}, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{16n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{16n, rest}))):
  (+s, y) = h
  (+sd, y1) = y
  (+eq, mo) = y1
  roll_i_mo(e, n, z0, z, rest, ms, gear, facts, fuel, runs, s, sd, eq, mo)

law turn_i:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{16n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{16n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{16n, rest})))

def turn_i(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  roll_i_in(e, n, z0, z, rest, ms, gear, facts, fuel, runs, Sh.ship_goes(Ff.e_q(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), Sh.Eye{}, z, rest, Co.fit_of(e, gear), lane_i(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{16n, rest}, Co.silica(e, Ff.core(z), F.z_done(z), Con{16n, rest}, facts))))

# ---- The coal belt ----

def rest_of(+e: Ff.Env, +c: Ff.Core, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Facts(e, c, done, todo)) -> Ff.Rest(Ff.e_d(e), c, done, todo):
  (a, (b, (c1, r))) = h
  r

def kay_of(+d: Cl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Rest(d, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo)) -> Ff.Kay(d, sk):
  (a, r) = h
  a

def coal_lane(+d: Cl.Gear, +s: F.Strip, h: Ff.Kay(d, s)) -> Cl.Lane(d, s):
  (a, b) = h
  a

def coal_nap(+g: Nat, +a: Nat, +b: Nat, +n: Nat, +x: Nat, +e: {Nat.add(g, a) == b : Nat}, -X: Data, h: St.OneOf(M.Both({b == 0n : Nat}, {n == x : Nat}), M.Both(M.Both(T.Le(1n, b), {n == 0n : Nat}), X))) -> St.OneOf({a == 0n : Nat}, {n == 0n : Nat}):
  match h:
    case Inl{(z, y)}:
      Inl{A.le_zero(a, A.le_trans(a, Nat.add(g, a), 0n, A.le_add_l(g, a), A.le_of_eq(Nat.add(g, a), 0n, Equal.trans(Nat, Nat.add(g, a), b, 0n, e, z))))}
    case Inr{(y, r)}:
      (p, q) = y
      Inr{q}

def coal_low(+d: Cl.Gear, +z: F.Z, +s0: F.Strip, +s: F.Strip, +g: Nat, h: Cl.Moves(d, z, s0, s, g)) -> {F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}:
  (row, (low, r)) = h
  low

def coal_left(+d: Cl.Gear, +z: F.Z, +s0: F.Strip, +s: F.Strip, +g: Nat, h: Cl.Moves(d, z, s0, s, g)) -> Ff.Kay(d, s):
  (row, (low, (+tall, (sum, (fits, nap))))) = h
  ((row, A.le_trans(Dr.rear(F.s_due(s)), Dr.roof(Dr.many(F.s_due(s)), 12n, 5n), 1n+Dr.roof(Dr.many(F.s_due(s)), 12n, 5n), tall, A.le_succ(Dr.roof(Dr.many(F.s_due(s)), 12n, 5n)))),
    coal_nap(g, Dr.many(F.s_due(s)), Dr.many(F.s_due(s0)), F.s_nap(s), M.doze(Nat.is_lt(F.s_nap(s0), 60n), F.s_nap(s0)), sum, St.OneOf(M.Both(T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due(s0)))), Dr.Alive(F.s_due(s))), M.Both({F.s_due(s) == Dr.jam(F.s_due(s), 5n, 12n) : Dr.Due}, M.Both(T.Le(1n, Dr.many(F.s_due(s))), {Cl.takes(Cl.pour(g, z)) == False{} : Bool}))), nap))

def with_kay(+s: F.Strip, c: Ff.Core) -> Ff.Core:
  match c:
    case Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}:
      Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, s, n1, n2, u, v, ys}

# The coal belt's new state on the core; y: what the coal went into.
def core_coal(+z: F.Z, +y: F.Z, +s: F.Strip, +dn: +List<Nat>, +e: {Ff.core(y) == Ff.core(z) : Ff.Core}) -> {Ff.core(F.set_done(dn, F.set_lane(F.Kay{}, s, y))) == Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), s, F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z))} : Ff.Core}:
  Equal.cong(Ff.Core, Ff.Core, c => with_kay(s, c), Ff.core(y), Ff.core(z), e)

def coal_mo(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{13n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{13n, rest}), +runs: Ff.Runs(e, ms, z0, z), +s: F.Strip, +g: Nat, +eq: {Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{13n, rest})) == F.work_at(Ff.e_b(e), Cl.after(z, s, g), Sh.todo_of(Sh.off(s), rest)) : B.Work}, +mo: Cl.Moves(Ff.e_d(e), z, F.z_k(z), s, g)) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{13n, rest}))):
  Co.add(e, n, z0, z, ms, rest, Ff.Coal{s, g}, Sh.todo_of(Sh.off(s), rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{13n, rest})), eq,
    (%Equal.sym(Ff.Core, Ff.core(Cl.after(z, s, g)), Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), s, F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z))}, core_coal(z, Cl.pour(g, z), s, Sh.done_of(Sh.off(s), 13n, F.z_done(z)), Ff.core_pour(g, z))) : Ff.Facts(e, _, Sh.done_of(Sh.off(s), 13n, F.z_done(z)), Sh.todo_of(Sh.off(s), rest))
      Ho.hold_coal(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, s, coal_left(Ff.e_d(e), z, F.z_k(z), s, g, mo), coal_low(Ff.e_d(e), z, F.z_k(z), s, g, mo), facts)),
    (%Equal.sym(Ff.Core, Ff.core(Cl.after(z, s, g)), Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), s, F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z))}, core_coal(z, Cl.pour(g, z), s, Sh.done_of(Sh.off(s), 13n, F.z_done(z)), Ff.core_pour(g, z))) : Ff.Fuel(n, _, Sh.todo_of(Sh.off(s), rest))
      Hm.fuel_sk(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 13n, rest, s, fuel)), mo, Co.new_of(e, Ff.core(z), 13n, rest, F.z_done(z), {==}, facts), (facts, runs))

def coal_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{13n, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{13n, rest}), +runs: Ff.Runs(e, ms, z0, z), h: Cl.Coals(Ff.e_d(e), Cl.Here{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest}, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{13n, rest})))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{13n, rest}))):
  (+s, y) = h
  (+g, y1) = y
  (+eq, mo) = y1
  coal_mo(e, n, z0, z, rest, ms, gear, facts, fuel, runs, s, g, eq, mo)

law turn_coal:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{13n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{13n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{13n, rest})))

def turn_coal(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  coal_in(e, n, z0, z, rest, ms, gear, facts, fuel, runs, Cl.coal_goes(Ff.e_d(e), Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, quick_of(e, gear), coal_lane(Ff.e_d(e), F.z_k(z), kay_of(Ff.e_d(e), F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{13n, rest}, rest_of(e, Ff.core(z), F.z_done(z), Con{13n, rest}, facts)))))

# ---- The empty belts and the ways out ----

law turn_17:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{17n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{17n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{17n, rest})))

def turn_17(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  Co.add(e, n, z0, z, ms, rest, Ff.Bare{Qu.B17{}}, Sh.todo_of(Qu.rests(Qu.B17{}, z), rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{17n, rest})), Qu.bare_goes(Qu.B17{}, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest),
    Ho.hold_n1(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, Qu.dozed(F.z_n1(z)), facts), Hm.fuel_n1(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 17n, rest, Qu.dozed(F.z_n1(z)), fuel), Unit{}, Co.new_of(e, Ff.core(z), 17n, rest, F.z_done(z), {==}, facts), (facts, runs))

law turn_18:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{18n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{18n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{18n, rest})))

def turn_18(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  Co.add(e, n, z0, z, ms, rest, Ff.Bare{Qu.B18{}}, Sh.todo_of(Qu.rests(Qu.B18{}, z), rest), Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{18n, rest})), Qu.bare_goes(Qu.B18{}, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest),
    Ho.hold_n2(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, Qu.dozed(F.z_n2(z)), facts), Hm.fuel_n2(n, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), 18n, rest, Qu.dozed(F.z_n2(z)), fuel), Unit{}, Co.new_of(e, Ff.core(z), 18n, rest, F.z_done(z), {==}, facts), (facts, runs))

law turn_19:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{19n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{19n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{19n, rest})))

def turn_19(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  Co.add(e, n, z0, z, ms, rest, Ff.Outlet{Qu.O19{}}, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{19n, rest})), Qu.outlet_goes(Qu.O19{}, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest),
    Ho.hold_out19(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, facts), Hm.fuel_plain(n, Ff.core(z), 19n, rest, fuel), Unit{}, Co.new_of(e, Ff.core(z), 19n, rest, F.z_done(z), {==}, facts), (facts, runs))

law turn_20:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{20n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{20n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{20n, rest})))

def turn_20(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  Co.add(e, n, z0, z, ms, rest, Ff.Outlet{Qu.O20{}}, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{20n, rest})), Qu.outlet_goes(Qu.O20{}, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest),
    Ho.hold_out20(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, facts), Hm.fuel_plain(n, Ff.core(z), 20n, rest, fuel), Unit{}, Co.new_of(e, Ff.core(z), 20n, rest, F.z_done(z), {==}, facts), (facts, runs))

law turn_21:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{21n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{21n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{21n, rest})))

def turn_21(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  Co.add(e, n, z0, z, ms, rest, Ff.Outlet{Qu.O21{}}, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{21n, rest})), Qu.outlet_goes(Qu.O21{}, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest),
    Ho.hold_out21(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, facts), Hm.fuel_plain(n, Ff.core(z), 21n, rest, fuel), Unit{}, Co.new_of(e, Ff.core(z), 21n, rest, F.z_done(z), {==}, facts), (facts, runs))

# ---- The phase end and the phase conveyor outside ----

def core_end(+e: Ff.Env, +z: F.Z) -> {Ff.core(Ff.after(e, Ff.End{}, z)) == Ff.core(z) : Ff.Core}:
  Ff.core_eats(En5.goes(Ff.e_l(e), z), z)

def with_seen(c: Ff.Core) -> Ff.Core:
  match c:
    case Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}:
      Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, True{}}

def core_link(+e: Ff.Env, +z: F.Z) -> {Ff.core(Ff.after(e, Ff.Link{}, z)) == Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), True{}} : Ff.Core}:
  Equal.cong(Ff.Core, Ff.Core, c => with_seen(c), Ff.core(Lk.filled(Lk.sends(Ff.e_b(e), z), z)), Ff.core(z), Ff.core_filled(Lk.sends(Ff.e_b(e), z), z))

def seen_of(+d: Cl.Gear, +ma: Nat, +mr: Nat, +mh: Nat, +ml: Nat, +me: Nat, +la: Nat, +lr: Nat, +lh: Nat, +ll: Nat, +le: Nat, +pa: U32, +pr: U32, +ph: U32, +pl: U32, +pe: U32, +sc: F.Strip, +sj: F.Strip, +si: F.Strip, +sk: F.Strip, +n1: Nat, +n2: Nat, +u: F.Arm, +v: F.Arm, +ys: Bool, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Rest(d, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, done, todo)) -> {M.ones(ys) == L.count(done, 14n) : Nat}:
  (a, (b, (c, x))) = h
  c

def not_seen(b: Bool, +n: Nat, +a: {M.ones(b) == n : Nat}, +z: {n == 0n : Nat}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(A.le_of_eq(1n, 0n, Equal.trans(Nat, 1n, n, 0n, a, z))))

law turn_end:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{12n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{12n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{12n, rest})))

def turn_end(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  Co.add(e, n, z0, z, ms, rest, Ff.End{}, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{12n, rest})), En5.end_goes(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest),
    (%Equal.sym(Ff.Core, Ff.core(Ff.after(e, Ff.End{}, z)), Ff.core(z), core_end(e, z)) : Ff.Facts(e, _, Con{12n, F.z_done(z)}, rest)
      Ho.hold_end(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, facts)),
    (%Equal.sym(Ff.Core, Ff.core(Ff.after(e, Ff.End{}, z)), Ff.core(z), core_end(e, z)) : Ff.Fuel(n, _, rest)
      Hm.fuel_plain(n, Ff.core(z), 12n, rest, fuel)), Unit{}, Co.new_of(e, Ff.core(z), 12n, rest, F.z_done(z), {==}, facts), (facts, runs))

law turn_link:
  for +e: Ff.Env
  for +n: Nat
  for +z0: F.Z
  for +z: F.Z
  for +rest: +List<Nat>
  for +ms: +List<Ff.Mark>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{14n, rest})
  for +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{14n, rest})
  for +runs: Ff.Runs(e, ms, z0, z)
  Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{14n, rest})))

def turn_link(e, n, z0, z, rest, ms, gear, facts, fuel, runs):
  Co.add(e, n, z0, z, ms, rest, Ff.Link{}, rest, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{14n, rest})), Lk.link_beats(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest, Co.warm_is(e, gear), not_seen(F.k_seen(F.z_y(z)), L.count(F.z_done(z), 14n), seen_of(Ff.e_d(e), F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), Con{14n, rest}, rest_of(e, Ff.core(z), F.z_done(z), Con{14n, rest}, facts)), Co.new_of(e, Ff.core(z), 14n, rest, F.z_done(z), {==}, facts))),
    (%Equal.sym(Ff.Core, Ff.core(Ff.after(e, Ff.Link{}, z)), Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), True{}}, core_link(e, z)) : Ff.Facts(e, _, Con{14n, F.z_done(z)}, rest)
      Ho.hold_link(e, F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), F.k_seen(F.z_y(z)), F.z_done(z), rest, facts)),
    (%Equal.sym(Ff.Core, Ff.core(Ff.after(e, Ff.Link{}, z)), Ff.Core{F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), True{}}, core_link(e, z)) : Ff.Fuel(n, _, rest)
      Hm.fuel_plain(n, Ff.core(z), 14n, rest, fuel)), Unit{}, Co.new_of(e, Ff.core(z), 14n, rest, F.z_done(z), {==}, facts), (facts, runs))
