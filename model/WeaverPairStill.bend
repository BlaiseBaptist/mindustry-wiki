import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./WeaverPair.bend as Pa
import ./WeaverSteps.bend as Se
import ./Timing.bend as T
import ./PyraIn.bend as In
import ./WeaverLoop.bend as Lo
import ./WeaverOrder.bend as Or
import ./WeaverPace.bend as Pc
import ./WeaverPairExit.bend as Ex
import ./WeaverPairOrder.bend as Od
import ./WeaverPairSteps.bend as St
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./WeaverPairInv.bend as Iv
import ./WeaverPairTake.bend as Tk

# The belts that bring items, and the blocks that do nothing: every visit of them
# keeps the invariant of WeaverPairInv.bend.
# Written by explore/phase/gen_pairbelts.py and fill.py.

def vis_2(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, 2n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 2n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, 2n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo}, (St.still_2(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold), (Od.ord_go(2n, f, done, todo, ua, ub, ul, us, uo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vk, (vu, (vp, (vz, (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_3(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, 3n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 3n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, 3n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo}, (St.still_3(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold), (Od.ord_go(3n, f, done, todo, ua, ub, ul, us, uo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vk, (vu, (vp, (vz, (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_4(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, 4n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 4n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, 4n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo}, (St.still_4(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold), (Od.ord_go(4n, f, done, todo, ua, ub, ul, us, uo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vk, (vu, (vp, (vz, (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_5(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, 5n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 5n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, 5n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo}, (St.still_5(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold), (Od.ord_go(5n, f, done, todo, ua, ub, ul, us, uo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vk, (vu, (vp, (vz, (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_11(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, 11n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 11n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, 11n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo}, (St.still_11(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold), (Od.ord_go(11n, f, done, todo, ua, ub, ul, us, uo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vk, (vu, (vp, (vz, (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_9.at(cc: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, 9n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +g: {Nat.is_eq(Se.tire(x), 60n) == cc : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 9n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vk, r_4) = r_3
      (vu, r_5) = r_4
      (vp, r_6) = r_5
      (vz, r_7) = r_6
      (vw, r_8) = r_7
      (vx, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, Se.tire(x), y, done, M.swap(todo), sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo}, (St.sleep_9(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, g),
        (Od.ord_nap(9n, f, done, todo, ua, ub, ul, us, uo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Iv.naps(L, S, O, Se.tire(x), y), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{4n}}}}}}}, [T.Claim{T.V{3n}, T.K{1n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(O)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(x)], (Lo.slept_most(Nat.is_eq(Se.tire(x), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vk, (vu, (vp, (vz, (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))
    case False{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vk, r_4) = r_3
      (vu, r_5) = r_4
      (vp, r_6) = r_5
      (vz, r_7) = r_6
      (vw, r_8) = r_7
      (vx, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, Se.tire(x), y, 9n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo}, (St.idle_9(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, g),
        (Od.ord_less(f, 9n <> done, todo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Iv.naps(L, S, O, Se.tire(x), y), Or.slept(Lo.nap(O)), Od.ord_go(9n, f, done, todo, ua, ub, ul, us, uo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{4n}}}}}}, [T.Claim{T.V{3n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(O)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(x)], (Lo.ones_of(Nat.is_eq(Se.tire(x), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vk, (vu, (vp, (vz, (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_9(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, 9n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 9n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))):
  vis_9.at(Nat.is_eq(Se.tire(x), 60n), tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv, {==})

def vis_10.at(cc: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, 10n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +g: {Nat.is_eq(Se.tire(y), 60n) == cc : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 10n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vk, r_4) = r_3
      (vu, r_5) = r_4
      (vp, r_6) = r_5
      (vz, r_7) = r_6
      (vw, r_8) = r_7
      (vx, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, Se.tire(y), done, M.swap(todo), sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo}, (St.sleep_10(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, g),
        (Od.ord_nap(10n, f, done, todo, ua, ub, ul, us, uo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Iv.naps(L, S, O, x, Se.tire(y)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}}, [T.Claim{T.V{4n}, T.K{1n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(y)], (Lo.slept_most(Nat.is_eq(Se.tire(y), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vk, (vu, (vp, (vz, (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))
    case False{}:
      (vo, r_0) = inv
      (vq, r_1) = r_0
      (vl, r_2) = r_1
      (vs, r_3) = r_2
      (vk, r_4) = r_3
      (vu, r_5) = r_4
      (vp, r_6) = r_5
      (vz, r_7) = r_6
      (vw, r_8) = r_7
      (vx, r_9) = r_8
      (vh, r_10) = r_9
      (ve, r_11) = r_10
      (vm, r_12) = r_11
      (vn, vd) = r_12
      (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, Se.tire(y), 10n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo}, (St.idle_10(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, g),
        (Od.ord_less(f, 10n <> done, todo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Iv.naps(L, S, O, x, Se.tire(y)), Or.slept(Lo.nap(O)), Od.ord_go(10n, f, done, todo, ua, ub, ul, us, uo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, A.le_succ(Or.slept(Lo.nap(O)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}, [T.Claim{T.V{4n}, T.K{0n}}], [Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(y)], (Lo.ones_of(Nat.is_eq(Se.tire(y), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O)))), (vq, (vl, (vs, (vk, (vu, (vp, (vz, (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))

def vis_10(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, 10n <> todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 10n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold))):
  vis_10.at(Nat.is_eq(Se.tire(y), 60n), tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv, {==})

