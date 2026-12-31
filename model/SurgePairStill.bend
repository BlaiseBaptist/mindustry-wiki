import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./PyraOrder.bend as Or
import ./PyraTable.bend as Ta
import ./SurgeInv.bend as Io
import ./SurgeOne.bend as On
import ./SurgePair.bend as Pa
import ./SurgePairInv.bend as Iv
import ./SurgePairOrder.bend as Od
import ./SurgePairSteps.bend as St
import ./SurgeSteps.bend as Se
import ./Timing.bend as T

# The blocks that do nothing, and the belts of the supply: every visit of them keeps the
# invariant of SurgePairInv.bend. Written by explore/surge/gen/gen_pairbelts.py and fill.py.

def vis_2(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 2n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 2n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vc, r_2) = r_1
  (vl, r_3) = r_2
  (vi, r_4) = r_3
  (vs, r_5) = r_4
  (vk, r_6) = r_5
  (vu, r_7) = r_6
  (vp, r_8) = r_7
  (vz, r_9) = r_8
  (vw, r_10) = r_9
  (vh, r_11) = r_10
  (ve, r_12) = r_11
  (vm, r_13) = r_12
  (vn, vd) = r_13
  (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, 2n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.still_2(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold), (Od.ord_go(2n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_3(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 3n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 3n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vc, r_2) = r_1
  (vl, r_3) = r_2
  (vi, r_4) = r_3
  (vs, r_5) = r_4
  (vk, r_6) = r_5
  (vu, r_7) = r_6
  (vp, r_8) = r_7
  (vz, r_9) = r_8
  (vw, r_10) = r_9
  (vh, r_11) = r_10
  (ve, r_12) = r_11
  (vm, r_13) = r_12
  (vn, vd) = r_13
  (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, 3n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.still_3(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold), (Od.ord_go(3n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_4(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 4n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 4n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vc, r_2) = r_1
  (vl, r_3) = r_2
  (vi, r_4) = r_3
  (vs, r_5) = r_4
  (vk, r_6) = r_5
  (vu, r_7) = r_6
  (vp, r_8) = r_7
  (vz, r_9) = r_8
  (vw, r_10) = r_9
  (vh, r_11) = r_10
  (ve, r_12) = r_11
  (vm, r_13) = r_12
  (vn, vd) = r_13
  (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, 4n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.still_4(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold), (Od.ord_go(4n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_5(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 5n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 5n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vc, r_2) = r_1
  (vl, r_3) = r_2
  (vi, r_4) = r_3
  (vs, r_5) = r_4
  (vk, r_6) = r_5
  (vu, r_7) = r_6
  (vp, r_8) = r_7
  (vz, r_9) = r_8
  (vw, r_10) = r_9
  (vh, r_11) = r_10
  (ve, r_12) = r_11
  (vm, r_13) = r_12
  (vn, vd) = r_13
  (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, 5n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.still_5(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold), (Od.ord_go(5n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 6n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 6n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vc, r_2) = r_1
  (vl, r_3) = r_2
  (vi, r_4) = r_3
  (vs, r_5) = r_4
  (vk, r_6) = r_5
  (vu, r_7) = r_6
  (vp, r_8) = r_7
  (vz, r_9) = r_8
  (vw, r_10) = r_9
  (vh, r_11) = r_10
  (ve, r_12) = r_11
  (vm, r_13) = r_12
  (vn, vd) = r_13
  (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, 6n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.still_6(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold), (Od.ord_go(6n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_16(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 16n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 16n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vc, r_2) = r_1
  (vl, r_3) = r_2
  (vi, r_4) = r_3
  (vs, r_5) = r_4
  (vk, r_6) = r_5
  (vu, r_7) = r_6
  (vp, r_8) = r_7
  (vz, r_9) = r_8
  (vw, r_10) = r_9
  (vh, r_11) = r_10
  (ve, r_12) = r_11
  (vm, r_13) = r_12
  (vn, vd) = r_13
  (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, 16n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.still_16(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold), (Od.ord_go(16n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_12.at(cc: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 12n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo), +g: {Nat.is_eq(Se.tire(x), 60n) == cc : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 12n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vc, r_2) = r_1
      (vl, r_3) = r_2
      (vi, r_4) = r_3
      (vs, r_5) = r_4
      (vk, r_6) = r_5
      (vu, r_7) = r_6
      (vp, r_8) = r_7
      (vz, r_9) = r_8
      (vw, r_10) = r_9
      (vh, r_11) = r_10
      (ve, r_12) = r_11
      (vm, r_13) = r_12
      (vn, vd) = r_13
      (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, Se.tire(x), y, z, j, done, M.swap(todo), sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.sleep_12(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, g),
        (Od.ord_nap(12n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Iv.naps(C, L, I, S, O, Se.tire(x), y, z, j), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{9n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}}}, [T.Claim{T.V{5n}, T.K{1n}}], [Or.slept(Io.nap(C)), Or.slept(Io.nap(L)), Or.slept(Io.nap(I)), Or.slept(Io.nap(S)), Or.slept(Io.nap(O)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(z), Or.slept(j), Or.slept(x)], (Io.slept_most(Nat.is_eq(Se.tire(x), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))
    case False{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vc, r_2) = r_1
      (vl, r_3) = r_2
      (vi, r_4) = r_3
      (vs, r_5) = r_4
      (vk, r_6) = r_5
      (vu, r_7) = r_6
      (vp, r_8) = r_7
      (vz, r_9) = r_8
      (vw, r_10) = r_9
      (vh, r_11) = r_10
      (ve, r_12) = r_11
      (vm, r_13) = r_12
      (vn, vd) = r_13
      (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, Se.tire(x), y, z, j, 12n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.idle_12(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, g),
        (Od.ord_less(f, 12n <> done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Iv.naps(C, L, I, S, O, Se.tire(x), y, z, j), Or.slept(Io.nap(O)), Od.ord_go(12n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{9n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}}, [T.Claim{T.V{5n}, T.K{0n}}], [Or.slept(Io.nap(C)), Or.slept(Io.nap(L)), Or.slept(Io.nap(I)), Or.slept(Io.nap(S)), Or.slept(Io.nap(O)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(z), Or.slept(j), Or.slept(x)], (Io.ones_of(Nat.is_eq(Se.tire(x), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_12(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 12n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 12n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  vis_12.at(Nat.is_eq(Se.tire(x), 60n), tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv, {==})

def vis_13.at(cc: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 13n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo), +g: {Nat.is_eq(Se.tire(y), 60n) == cc : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 13n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vc, r_2) = r_1
      (vl, r_3) = r_2
      (vi, r_4) = r_3
      (vs, r_5) = r_4
      (vk, r_6) = r_5
      (vu, r_7) = r_6
      (vp, r_8) = r_7
      (vz, r_9) = r_8
      (vw, r_10) = r_9
      (vh, r_11) = r_10
      (ve, r_12) = r_11
      (vm, r_13) = r_12
      (vn, vd) = r_13
      (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, Se.tire(y), z, j, done, M.swap(todo), sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.sleep_13(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, g),
        (Od.ord_nap(13n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Iv.naps(C, L, I, S, O, x, Se.tire(y), z, j), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{9n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}}}, [T.Claim{T.V{6n}, T.K{1n}}], [Or.slept(Io.nap(C)), Or.slept(Io.nap(L)), Or.slept(Io.nap(I)), Or.slept(Io.nap(S)), Or.slept(Io.nap(O)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(z), Or.slept(j), Or.slept(y)], (Io.slept_most(Nat.is_eq(Se.tire(y), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))
    case False{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vc, r_2) = r_1
      (vl, r_3) = r_2
      (vi, r_4) = r_3
      (vs, r_5) = r_4
      (vk, r_6) = r_5
      (vu, r_7) = r_6
      (vp, r_8) = r_7
      (vz, r_9) = r_8
      (vw, r_10) = r_9
      (vh, r_11) = r_10
      (ve, r_12) = r_11
      (vm, r_13) = r_12
      (vn, vd) = r_13
      (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, Se.tire(y), z, j, 13n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.idle_13(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, g),
        (Od.ord_less(f, 13n <> done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Iv.naps(C, L, I, S, O, x, Se.tire(y), z, j), Or.slept(Io.nap(O)), Od.ord_go(13n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{9n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}}, [T.Claim{T.V{6n}, T.K{0n}}], [Or.slept(Io.nap(C)), Or.slept(Io.nap(L)), Or.slept(Io.nap(I)), Or.slept(Io.nap(S)), Or.slept(Io.nap(O)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(z), Or.slept(j), Or.slept(y)], (Io.ones_of(Nat.is_eq(Se.tire(y), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_13(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 13n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 13n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  vis_13.at(Nat.is_eq(Se.tire(y), 60n), tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv, {==})

def vis_14.at(cc: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 14n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo), +g: {Nat.is_eq(Se.tire(z), 60n) == cc : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 14n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vc, r_2) = r_1
      (vl, r_3) = r_2
      (vi, r_4) = r_3
      (vs, r_5) = r_4
      (vk, r_6) = r_5
      (vu, r_7) = r_6
      (vp, r_8) = r_7
      (vz, r_9) = r_8
      (vw, r_10) = r_9
      (vh, r_11) = r_10
      (ve, r_12) = r_11
      (vm, r_13) = r_12
      (vn, vd) = r_13
      (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, Se.tire(z), j, done, M.swap(todo), sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.sleep_14(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, g),
        (Od.ord_nap(14n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, Se.tire(z), j), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{9n}, T.V{8n}}}}}}}}}}}, [T.Claim{T.V{7n}, T.K{1n}}], [Or.slept(Io.nap(C)), Or.slept(Io.nap(L)), Or.slept(Io.nap(I)), Or.slept(Io.nap(S)), Or.slept(Io.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Se.tire(z)), Or.slept(j), Or.slept(z)], (Io.slept_most(Nat.is_eq(Se.tire(z), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))
    case False{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vc, r_2) = r_1
      (vl, r_3) = r_2
      (vi, r_4) = r_3
      (vs, r_5) = r_4
      (vk, r_6) = r_5
      (vu, r_7) = r_6
      (vp, r_8) = r_7
      (vz, r_9) = r_8
      (vw, r_10) = r_9
      (vh, r_11) = r_10
      (ve, r_12) = r_11
      (vm, r_13) = r_12
      (vn, vd) = r_13
      (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, Se.tire(z), j, 14n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.idle_14(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, g),
        (Od.ord_less(f, 14n <> done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, Se.tire(z), j), Or.slept(Io.nap(O)), Od.ord_go(14n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{9n}, T.V{8n}}}}}}}}}}, [T.Claim{T.V{7n}, T.K{0n}}], [Or.slept(Io.nap(C)), Or.slept(Io.nap(L)), Or.slept(Io.nap(I)), Or.slept(Io.nap(S)), Or.slept(Io.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Se.tire(z)), Or.slept(j), Or.slept(z)], (Io.ones_of(Nat.is_eq(Se.tire(z), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_14(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 14n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 14n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  vis_14.at(Nat.is_eq(Se.tire(z), 60n), tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv, {==})

def vis_15.at(cc: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 15n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo), +g: {Nat.is_eq(Se.tire(j), 60n) == cc : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 15n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vc, r_2) = r_1
      (vl, r_3) = r_2
      (vi, r_4) = r_3
      (vs, r_5) = r_4
      (vk, r_6) = r_5
      (vu, r_7) = r_6
      (vp, r_8) = r_7
      (vz, r_9) = r_8
      (vw, r_10) = r_9
      (vh, r_11) = r_10
      (ve, r_12) = r_11
      (vm, r_13) = r_12
      (vn, vd) = r_13
      (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, Se.tire(j), done, M.swap(todo), sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.sleep_15(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, g),
        (Od.ord_nap(15n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, Se.tire(j)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{9n}}}}}}}}}}}, [T.Claim{T.V{8n}, T.K{1n}}], [Or.slept(Io.nap(C)), Or.slept(Io.nap(L)), Or.slept(Io.nap(I)), Or.slept(Io.nap(S)), Or.slept(Io.nap(O)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(Se.tire(j)), Or.slept(j)], (Io.slept_most(Nat.is_eq(Se.tire(j), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))
    case False{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vc, r_2) = r_1
      (vl, r_3) = r_2
      (vi, r_4) = r_3
      (vs, r_5) = r_4
      (vk, r_6) = r_5
      (vu, r_7) = r_6
      (vp, r_8) = r_7
      (vz, r_9) = r_8
      (vw, r_10) = r_9
      (vh, r_11) = r_10
      (ve, r_12) = r_11
      (vm, r_13) = r_12
      (vn, vd) = r_13
      (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, Se.tire(j), 15n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, (St.idle_15(tm, late, ca, cb, t, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, g),
        (Od.ord_less(f, 15n <> done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, Se.tire(j)), Or.slept(Io.nap(O)), Od.ord_go(15n, f, done, todo, ua, ub, uc, ul, ui, us, uo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), Iv.naps(C, L, I, S, O, x, y, z, j), Or.slept(Io.nap(O)), Or.slept(Io.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Io.nap(O)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{9n}}}}}}}}}}, [T.Claim{T.V{8n}, T.K{0n}}], [Or.slept(Io.nap(C)), Or.slept(Io.nap(L)), Or.slept(Io.nap(I)), Or.slept(Io.nap(S)), Or.slept(Io.nap(O)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(Se.tire(j)), Or.slept(j)], (Io.ones_of(Nat.is_eq(Se.tire(j), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Io.nap(O)))), (vq, (vc, (vl, (vi, (vs, (vk, (vu, (vp, (vz, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))))))

def vis_15(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, 15n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 15n, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  vis_15.at(Nat.is_eq(Se.tire(j), 60n), tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv, {==})
