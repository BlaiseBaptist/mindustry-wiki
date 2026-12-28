import Base
import ./Arith.bend as A
import ./Arrive.bend as Ar
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Oven.bend as Ov
import ./SixByFourCoal.bend as Co
import ./SixByFourHalf.bend as Ha
import ./SixByFourOrder.bend as O
import ./SixByFourPlant.bend as Pl
import ./SixByFourSand.bend as Sa
import ./SixByFourState.bend as S
import ./Timing.bend as T

# Visits of the 6x4 print that change little: the sinks and the empty belts outside.

def nods_one(+n: Nat, +e: {Nat.is_eq(n, 60n) == True{} : Bool}) -> {S.nods(n) == 1n : Nat}:
  Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(n, 60n), True{}, e)

def nods_none(+n: Nat, +e: {Nat.is_eq(n, 60n) == False{} : Bool}) -> {S.nods(n) == 0n : Nat}:
  Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(n, 60n), False{}, e)

def visit_14(+e: S.Env, +n: Nat, +z: S.Z, +rest: +List<Nat>, +g: S.Gear(e), +h: S.Facts(e, 1n+n, z, Con{14n, rest})) -> S.Holds(e, n, Or.next(S.plan(e), S.e_k(e), S.work_at(z, Con{14n, rest}))):
  (S.Z{S.z_a(z), S.z_d(z), S.z_c(z), S.z_e(z), S.z_f4(z), S.z_f5(z), S.z_coal(z), S.z_west(z), S.z_east(z), S.z_ends(z), S.z_n12(z), S.z_n13(z), S.z_fw(z), S.z_fe(z), Con{14n, S.z_done(z)}, S.z_sold(z)}, (rest, ({==}, (g, (S.facts_a(e, 1n+n, z, Con{14n, rest}, h), (S.facts_d(e, 1n+n, z, Con{14n, rest}, h), (S.facts_c(e, 1n+n, z, Con{14n, rest}, h), (S.facts_e(e, 1n+n, z, Con{14n, rest}, h), (S.facts_stall(e, 1n+n, z, Con{14n, rest}, h), (S.facts_heat(e, 1n+n, z, Con{14n, rest}, h), (S.facts_lane(e, 1n+n, z, Con{14n, rest}, h), (S.facts_coal(e, 1n+n, z, Con{14n, rest}, h), (S.facts_sand(e, 1n+n, z, Con{14n, rest}, h), (S.facts_west(e, 1n+n, z, Con{14n, rest}, h), (S.facts_east(e, 1n+n, z, Con{14n, rest}, h), (S.facts_kept(e, 1n+n, z, Con{14n, rest}, h), O.visit_14(n, rest, S.z_done(z), S.p_todo(S.z_a(z)), S.p_todo(S.z_d(z)), S.p_todo(S.z_c(z)), S.p_todo(S.z_e(z)), S.n_todo2(S.z_ends(z)), S.n_todo11(S.z_ends(z)), S.s_todo(S.z_coal(z)), S.s_todo(S.z_west(z)), S.s_todo(S.z_east(z)), S.s_nap(S.z_coal(z)), S.s_nap(S.z_west(z)), S.s_nap(S.z_east(z)), S.z_n12(z), S.z_n13(z), S.facts_ord(e, 1n+n, z, Con{14n, rest}, h))))))))))))))))))

def visit_15(+e: S.Env, +n: Nat, +z: S.Z, +rest: +List<Nat>, +g: S.Gear(e), +h: S.Facts(e, 1n+n, z, Con{15n, rest})) -> S.Holds(e, n, Or.next(S.plan(e), S.e_k(e), S.work_at(z, Con{15n, rest}))):
  (S.Z{S.z_a(z), S.z_d(z), S.z_c(z), S.z_e(z), S.z_f4(z), S.z_f5(z), S.z_coal(z), S.z_west(z), S.z_east(z), S.z_ends(z), S.z_n12(z), S.z_n13(z), S.z_fw(z), S.z_fe(z), Con{15n, S.z_done(z)}, S.z_sold(z)}, (rest, ({==}, (g, (S.facts_a(e, 1n+n, z, Con{15n, rest}, h), (S.facts_d(e, 1n+n, z, Con{15n, rest}, h), (S.facts_c(e, 1n+n, z, Con{15n, rest}, h), (S.facts_e(e, 1n+n, z, Con{15n, rest}, h), (S.facts_stall(e, 1n+n, z, Con{15n, rest}, h), (S.facts_heat(e, 1n+n, z, Con{15n, rest}, h), (S.facts_lane(e, 1n+n, z, Con{15n, rest}, h), (S.facts_coal(e, 1n+n, z, Con{15n, rest}, h), (S.facts_sand(e, 1n+n, z, Con{15n, rest}, h), (S.facts_west(e, 1n+n, z, Con{15n, rest}, h), (S.facts_east(e, 1n+n, z, Con{15n, rest}, h), (S.facts_kept(e, 1n+n, z, Con{15n, rest}, h), O.visit_15(n, rest, S.z_done(z), S.p_todo(S.z_a(z)), S.p_todo(S.z_d(z)), S.p_todo(S.z_c(z)), S.p_todo(S.z_e(z)), S.n_todo2(S.z_ends(z)), S.n_todo11(S.z_ends(z)), S.s_todo(S.z_coal(z)), S.s_todo(S.z_west(z)), S.s_todo(S.z_east(z)), S.s_nap(S.z_coal(z)), S.s_nap(S.z_west(z)), S.s_nap(S.z_east(z)), S.z_n12(z), S.z_n13(z), S.facts_ord(e, 1n+n, z, Con{15n, rest}, h))))))))))))))))))

def rolled_12(+e: S.Env, +n: Nat, +z: S.Z, +rest: +List<Nat>, +g: S.Gear(e), +h: S.Facts(e, 1n+n, z, Con{12n, rest}), +nap: Nat, b: Bool, +en: {Nat.is_eq(nap, 60n) == b : Bool}) -> S.Holds(e, n, B.requeue(b, S.bare(nap), 12n, S.work_at(z, rest))):
  match b:
    case True{}:
      (S.Z{S.z_a(z), S.z_d(z), S.z_c(z), S.z_e(z), S.z_f4(z), S.z_f5(z), S.z_coal(z), S.z_west(z), S.z_east(z), S.z_ends(z), nap, S.z_n13(z), S.z_fw(z), S.z_fe(z), S.z_done(z), S.z_sold(z)}, (M.swap(rest), ({==}, (g, (S.facts_a(e, 1n+n, z, Con{12n, rest}, h), (S.facts_d(e, 1n+n, z, Con{12n, rest}, h), (S.facts_c(e, 1n+n, z, Con{12n, rest}, h), (S.facts_e(e, 1n+n, z, Con{12n, rest}, h), (S.facts_stall(e, 1n+n, z, Con{12n, rest}, h), (S.facts_heat(e, 1n+n, z, Con{12n, rest}, h), (S.facts_lane(e, 1n+n, z, Con{12n, rest}, h), (S.facts_coal(e, 1n+n, z, Con{12n, rest}, h), (S.facts_sand(e, 1n+n, z, Con{12n, rest}, h), (S.facts_west(e, 1n+n, z, Con{12n, rest}, h), (S.facts_east(e, 1n+n, z, Con{12n, rest}, h), (S.facts_kept(e, 1n+n, z, Con{12n, rest}, h), O.sleep_12(n, rest, S.z_done(z), S.p_todo(S.z_a(z)), S.p_todo(S.z_d(z)), S.p_todo(S.z_c(z)), S.p_todo(S.z_e(z)), S.n_todo2(S.z_ends(z)), S.n_todo11(S.z_ends(z)), S.s_todo(S.z_coal(z)), S.s_todo(S.z_west(z)), S.s_todo(S.z_east(z)), S.s_nap(S.z_coal(z)), S.s_nap(S.z_west(z)), S.s_nap(S.z_east(z)), S.z_n12(z), S.z_n13(z), nap, nods_one(nap, en), S.facts_ord(e, 1n+n, z, Con{12n, rest}, h))))))))))))))))))
    case False{}:
      (S.Z{S.z_a(z), S.z_d(z), S.z_c(z), S.z_e(z), S.z_f4(z), S.z_f5(z), S.z_coal(z), S.z_west(z), S.z_east(z), S.z_ends(z), nap, S.z_n13(z), S.z_fw(z), S.z_fe(z), Con{12n, S.z_done(z)}, S.z_sold(z)}, (rest, ({==}, (g, (S.facts_a(e, 1n+n, z, Con{12n, rest}, h), (S.facts_d(e, 1n+n, z, Con{12n, rest}, h), (S.facts_c(e, 1n+n, z, Con{12n, rest}, h), (S.facts_e(e, 1n+n, z, Con{12n, rest}, h), (S.facts_stall(e, 1n+n, z, Con{12n, rest}, h), (S.facts_heat(e, 1n+n, z, Con{12n, rest}, h), (S.facts_lane(e, 1n+n, z, Con{12n, rest}, h), (S.facts_coal(e, 1n+n, z, Con{12n, rest}, h), (S.facts_sand(e, 1n+n, z, Con{12n, rest}, h), (S.facts_west(e, 1n+n, z, Con{12n, rest}, h), (S.facts_east(e, 1n+n, z, Con{12n, rest}, h), (S.facts_kept(e, 1n+n, z, Con{12n, rest}, h), O.visit_12(n, rest, S.z_done(z), S.p_todo(S.z_a(z)), S.p_todo(S.z_d(z)), S.p_todo(S.z_c(z)), S.p_todo(S.z_e(z)), S.n_todo2(S.z_ends(z)), S.n_todo11(S.z_ends(z)), S.s_todo(S.z_coal(z)), S.s_todo(S.z_west(z)), S.s_todo(S.z_east(z)), S.s_nap(S.z_coal(z)), S.s_nap(S.z_west(z)), S.s_nap(S.z_east(z)), S.z_n12(z), S.z_n13(z), nap, nods_none(nap, en), S.facts_ord(e, 1n+n, z, Con{12n, rest}, h))))))))))))))))))

def next_12(+e: S.Env, +z: S.Z, +rest: +List<Nat>) -> {Or.next(S.plan(e), S.e_k(e), S.work_at(z, Con{12n, rest})) == B.requeue(Nat.is_eq(M.doze(Nat.is_lt(S.z_n12(z), 60n), S.z_n12(z)), 60n), S.bare(M.doze(Nat.is_lt(S.z_n12(z), 60n), S.z_n12(z))), 12n, S.work_at(z, rest)) : B.Work}:
  {==}

def visit_12(+e: S.Env, +n: Nat, +z: S.Z, +rest: +List<Nat>, +g: S.Gear(e), +h: S.Facts(e, 1n+n, z, Con{12n, rest})) -> S.Holds(e, n, Or.next(S.plan(e), S.e_k(e), S.work_at(z, Con{12n, rest}))):
  %Equal.sym(B.Work, Or.next(S.plan(e), S.e_k(e), S.work_at(z, Con{12n, rest})), B.requeue(Nat.is_eq(M.doze(Nat.is_lt(S.z_n12(z), 60n), S.z_n12(z)), 60n), S.bare(M.doze(Nat.is_lt(S.z_n12(z), 60n), S.z_n12(z))), 12n, S.work_at(z, rest)), next_12(e, z, rest)) : S.Holds(e, n, _)
  rolled_12(e, n, z, rest, g, h, M.doze(Nat.is_lt(S.z_n12(z), 60n), S.z_n12(z)), Nat.is_eq(M.doze(Nat.is_lt(S.z_n12(z), 60n), S.z_n12(z)), 60n), {==})

def rolled_13(+e: S.Env, +n: Nat, +z: S.Z, +rest: +List<Nat>, +g: S.Gear(e), +h: S.Facts(e, 1n+n, z, Con{13n, rest}), +nap: Nat, b: Bool, +en: {Nat.is_eq(nap, 60n) == b : Bool}) -> S.Holds(e, n, B.requeue(b, S.bare(nap), 13n, S.work_at(z, rest))):
  match b:
    case True{}:
      (S.Z{S.z_a(z), S.z_d(z), S.z_c(z), S.z_e(z), S.z_f4(z), S.z_f5(z), S.z_coal(z), S.z_west(z), S.z_east(z), S.z_ends(z), S.z_n12(z), nap, S.z_fw(z), S.z_fe(z), S.z_done(z), S.z_sold(z)}, (M.swap(rest), ({==}, (g, (S.facts_a(e, 1n+n, z, Con{13n, rest}, h), (S.facts_d(e, 1n+n, z, Con{13n, rest}, h), (S.facts_c(e, 1n+n, z, Con{13n, rest}, h), (S.facts_e(e, 1n+n, z, Con{13n, rest}, h), (S.facts_stall(e, 1n+n, z, Con{13n, rest}, h), (S.facts_heat(e, 1n+n, z, Con{13n, rest}, h), (S.facts_lane(e, 1n+n, z, Con{13n, rest}, h), (S.facts_coal(e, 1n+n, z, Con{13n, rest}, h), (S.facts_sand(e, 1n+n, z, Con{13n, rest}, h), (S.facts_west(e, 1n+n, z, Con{13n, rest}, h), (S.facts_east(e, 1n+n, z, Con{13n, rest}, h), (S.facts_kept(e, 1n+n, z, Con{13n, rest}, h), O.sleep_13(n, rest, S.z_done(z), S.p_todo(S.z_a(z)), S.p_todo(S.z_d(z)), S.p_todo(S.z_c(z)), S.p_todo(S.z_e(z)), S.n_todo2(S.z_ends(z)), S.n_todo11(S.z_ends(z)), S.s_todo(S.z_coal(z)), S.s_todo(S.z_west(z)), S.s_todo(S.z_east(z)), S.s_nap(S.z_coal(z)), S.s_nap(S.z_west(z)), S.s_nap(S.z_east(z)), S.z_n12(z), S.z_n13(z), nap, nods_one(nap, en), S.facts_ord(e, 1n+n, z, Con{13n, rest}, h))))))))))))))))))
    case False{}:
      (S.Z{S.z_a(z), S.z_d(z), S.z_c(z), S.z_e(z), S.z_f4(z), S.z_f5(z), S.z_coal(z), S.z_west(z), S.z_east(z), S.z_ends(z), S.z_n12(z), nap, S.z_fw(z), S.z_fe(z), Con{13n, S.z_done(z)}, S.z_sold(z)}, (rest, ({==}, (g, (S.facts_a(e, 1n+n, z, Con{13n, rest}, h), (S.facts_d(e, 1n+n, z, Con{13n, rest}, h), (S.facts_c(e, 1n+n, z, Con{13n, rest}, h), (S.facts_e(e, 1n+n, z, Con{13n, rest}, h), (S.facts_stall(e, 1n+n, z, Con{13n, rest}, h), (S.facts_heat(e, 1n+n, z, Con{13n, rest}, h), (S.facts_lane(e, 1n+n, z, Con{13n, rest}, h), (S.facts_coal(e, 1n+n, z, Con{13n, rest}, h), (S.facts_sand(e, 1n+n, z, Con{13n, rest}, h), (S.facts_west(e, 1n+n, z, Con{13n, rest}, h), (S.facts_east(e, 1n+n, z, Con{13n, rest}, h), (S.facts_kept(e, 1n+n, z, Con{13n, rest}, h), O.visit_13(n, rest, S.z_done(z), S.p_todo(S.z_a(z)), S.p_todo(S.z_d(z)), S.p_todo(S.z_c(z)), S.p_todo(S.z_e(z)), S.n_todo2(S.z_ends(z)), S.n_todo11(S.z_ends(z)), S.s_todo(S.z_coal(z)), S.s_todo(S.z_west(z)), S.s_todo(S.z_east(z)), S.s_nap(S.z_coal(z)), S.s_nap(S.z_west(z)), S.s_nap(S.z_east(z)), S.z_n12(z), S.z_n13(z), nap, nods_none(nap, en), S.facts_ord(e, 1n+n, z, Con{13n, rest}, h))))))))))))))))))

def next_13(+e: S.Env, +z: S.Z, +rest: +List<Nat>) -> {Or.next(S.plan(e), S.e_k(e), S.work_at(z, Con{13n, rest})) == B.requeue(Nat.is_eq(M.doze(Nat.is_lt(S.z_n13(z), 60n), S.z_n13(z)), 60n), S.bare(M.doze(Nat.is_lt(S.z_n13(z), 60n), S.z_n13(z))), 13n, S.work_at(z, rest)) : B.Work}:
  {==}

def visit_13(+e: S.Env, +n: Nat, +z: S.Z, +rest: +List<Nat>, +g: S.Gear(e), +h: S.Facts(e, 1n+n, z, Con{13n, rest})) -> S.Holds(e, n, Or.next(S.plan(e), S.e_k(e), S.work_at(z, Con{13n, rest}))):
  %Equal.sym(B.Work, Or.next(S.plan(e), S.e_k(e), S.work_at(z, Con{13n, rest})), B.requeue(Nat.is_eq(M.doze(Nat.is_lt(S.z_n13(z), 60n), S.z_n13(z)), 60n), S.bare(M.doze(Nat.is_lt(S.z_n13(z), 60n), S.z_n13(z))), 13n, S.work_at(z, rest)), next_13(e, z, rest)) : S.Holds(e, n, _)
  rolled_13(e, n, z, rest, g, h, M.doze(Nat.is_lt(S.z_n13(z), 60n), S.z_n13(z)), Nat.is_eq(M.doze(Nat.is_lt(S.z_n13(z), 60n), S.z_n13(z)), 60n), {==})
