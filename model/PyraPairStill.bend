import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraPair.bend as Pa
import ./PyraSteps.bend as Se
import ./Timing.bend as T
import ./PyraIn.bend as In
import ./PyraLoop.bend as Lo
import ./PyraOrder.bend as Or
import ./PyraPairExit.bend as Ex
import ./PyraPairOrder.bend as Od
import ./PyraPairSteps.bend as St
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./PyraPairInv.bend as Iv
import ./PyraPairTake.bend as Tk

# The belts that bring items, and the blocks that do nothing: every visit of them
# keeps the invariant of PyraPairInv.bend.
# Written by explore/pyratite/gen_pairbelts.py and fill.py.

def vis_2(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 2n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 2n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vc, r_4) = r_3
  (vk, r_5) = r_4
  (vu, r_6) = r_5
  (vp, r_7) = r_6
  (vz, r_8) = r_7
  (vw, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, 2n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.still_2(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold), (Od.ord_go(2n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_3(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 3n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 3n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vc, r_4) = r_3
  (vk, r_5) = r_4
  (vu, r_6) = r_5
  (vp, r_7) = r_6
  (vz, r_8) = r_7
  (vw, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, 3n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.still_3(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold), (Od.ord_go(3n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_4(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 4n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 4n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vc, r_4) = r_3
  (vk, r_5) = r_4
  (vu, r_6) = r_5
  (vp, r_7) = r_6
  (vz, r_8) = r_7
  (vw, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, 4n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.still_4(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold), (Od.ord_go(4n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_5(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 5n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 5n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vc, r_4) = r_3
  (vk, r_5) = r_4
  (vu, r_6) = r_5
  (vp, r_7) = r_6
  (vz, r_8) = r_7
  (vw, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, 5n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.still_5(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold), (Od.ord_go(5n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_13(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 13n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 13n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vc, r_4) = r_3
  (vk, r_5) = r_4
  (vu, r_6) = r_5
  (vp, r_7) = r_6
  (vz, r_8) = r_7
  (vw, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, 13n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.still_13(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold), (Od.ord_go(13n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_10.at(cc: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 10n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo), +g: {Nat.is_eq(Se.tire(x), 60n) == cc : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 10n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vc, r_4) = r_3
      (vk, r_5) = r_4
      (vu, r_6) = r_5
      (vp, r_7) = r_6
      (vz, r_8) = r_7
      (vw, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, Se.tire(x), y, z, done, M.swap(todo), sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.sleep_10(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, g),
        (Od.ord_nap(10n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Iv.naps(L, S, C, O, Se.tire(x), y, z), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{4n}, T.K{1n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(z), Or.slept(x)], (Lo.slept_most(Nat.is_eq(Se.tire(x), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))
    case False{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vc, r_4) = r_3
      (vk, r_5) = r_4
      (vu, r_6) = r_5
      (vp, r_7) = r_6
      (vz, r_8) = r_7
      (vw, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, Se.tire(x), y, z, 10n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.idle_10(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, g),
        (Od.ord_less(f, 10n <> done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Iv.naps(L, S, C, O, Se.tire(x), y, z), Or.slept(Lo.nap(O)), Od.ord_go(10n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{4n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(z), Or.slept(x)], (Lo.ones_of(Nat.is_eq(Se.tire(x), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_10(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 10n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 10n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  vis_10.at(Nat.is_eq(Se.tire(x), 60n), tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv, {==})

def vis_11.at(cc: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 11n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo), +g: {Nat.is_eq(Se.tire(y), 60n) == cc : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 11n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vc, r_4) = r_3
      (vk, r_5) = r_4
      (vu, r_6) = r_5
      (vp, r_7) = r_6
      (vz, r_8) = r_7
      (vw, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, Se.tire(y), z, done, M.swap(todo), sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.sleep_11(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, g),
        (Od.ord_nap(11n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Iv.naps(L, S, C, O, x, Se.tire(y), z), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{7n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{5n}, T.K{1n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(z), Or.slept(y)], (Lo.slept_most(Nat.is_eq(Se.tire(y), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))
    case False{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vc, r_4) = r_3
      (vk, r_5) = r_4
      (vu, r_6) = r_5
      (vp, r_7) = r_6
      (vz, r_8) = r_7
      (vw, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, Se.tire(y), z, 11n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.idle_11(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, g),
        (Od.ord_less(f, 11n <> done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Iv.naps(L, S, C, O, x, Se.tire(y), z), Or.slept(Lo.nap(O)), Od.ord_go(11n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{7n}, T.V{6n}}}}}}}}, [T.Claim{T.V{5n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(z), Or.slept(y)], (Lo.ones_of(Nat.is_eq(Se.tire(y), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_11(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 11n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 11n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  vis_11.at(Nat.is_eq(Se.tire(y), 60n), tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv, {==})

def vis_12.at(cc: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 12n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo), +g: {Nat.is_eq(Se.tire(z), 60n) == cc : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 12n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vc, r_4) = r_3
      (vk, r_5) = r_4
      (vu, r_6) = r_5
      (vp, r_7) = r_6
      (vz, r_8) = r_7
      (vw, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, Se.tire(z), done, M.swap(todo), sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.sleep_12(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, g),
        (Od.ord_nap(12n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, Se.tire(z)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{7n}}}}}}}}}, [T.Claim{T.V{6n}, T.K{1n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Se.tire(z)), Or.slept(z)], (Lo.slept_most(Nat.is_eq(Se.tire(z), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))
    case False{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vc, r_4) = r_3
      (vk, r_5) = r_4
      (vu, r_6) = r_5
      (vp, r_7) = r_6
      (vz, r_8) = r_7
      (vw, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, Se.tire(z), 12n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, (St.idle_12(tm, late, ca, cb, t, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, g),
        (Od.ord_less(f, 12n <> done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, Se.tire(z)), Or.slept(Lo.nap(O)), Od.ord_go(12n, f, done, todo, ua, ub, ul, us, uc, uo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Iv.naps(L, S, C, O, x, y, z), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{7n}}}}}}}}, [T.Claim{T.V{6n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Se.tire(z)), Or.slept(z)], (Lo.ones_of(Nat.is_eq(Se.tire(z), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vc, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_12(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, 12n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 12n, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  vis_12.at(Nat.is_eq(Se.tire(z), 60n), tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv, {==})

