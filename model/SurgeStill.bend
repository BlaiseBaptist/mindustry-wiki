import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Oc
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./SurgeBeat.bend as Be
import ./SurgeInv.bend as Iv
import ./SurgeOne.bend as On
import ./SurgeOrder.bend as Or
import ./SurgeSteps.bend as Se
import ./Timing.bend as T

# The node, the sink and the supply's empty belts keep the invariant of SurgeInv.bend.
# Written by explore/surge/gen/gen_belts.py and fill.py.

def vis_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  (vo, y0) = inv
  (i1, y1) = y0
  (i2, y2) = y1
  (i3, y3) = y2
  (i4, y4) = y3
  (vk, y5) = y4
  (vu, y6) = y5
  (vw, y7) = y6
  (vh, y8) = y7
  (ve, y9) = y8
  (vm, y10) = y9
  (vn, vd) = y10
  (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, 6n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.still_6(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold),
    (Or.ord_go(6n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))

def vis_11(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 11n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 11n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  (vo, y0) = inv
  (i1, y1) = y0
  (i2, y2) = y1
  (i3, y3) = y2
  (i4, y4) = y3
  (vk, y5) = y4
  (vu, y6) = y5
  (vw, y7) = y6
  (vh, y8) = y7
  (ve, y9) = y8
  (vm, y10) = y9
  (vn, vd) = y10
  (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, 11n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.still_11(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold),
    (Or.ord_go(11n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))

def vis_7.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 7n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5), +g: {Nat.is_eq(Se.tire(x1), 60n) == cc : Bool}) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 7n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  match cc:
    case True{}:
      (vo, y0) = inv
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (vk, y5) = y4
      (vu, y6) = y5
      (vw, y7) = y6
      (vh, y8) = y7
      (ve, y9) = y8
      (vm, y10) = y9
      (vn, vd) = y10
      (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, Se.tire(x1), x2, x3, x4, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.sleep_7(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, g),
        (Or.ord_nap(7n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, Se.tire(x1), x2, x3, x4), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{9n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}}}, [T.Claim{T.V{5n}, T.K{1n}}], [Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(Se.tire(x1)), Oc.slept(x2), Oc.slept(x3), Oc.slept(x4), Oc.slept(x1)], (Iv.slept_most(Nat.is_eq(Se.tire(x1), 60n)), Unit{}), {==}), A.le_succ(Oc.slept(Iv.nap(O)))), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))
    case False{}:
      (vo, y0) = inv
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (vk, y5) = y4
      (vu, y6) = y5
      (vw, y7) = y6
      (vh, y8) = y7
      (ve, y9) = y8
      (vm, y10) = y9
      (vn, vd) = y10
      (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, Se.tire(x1), x2, x3, x4, 7n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.idle_7(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, g),
        (Iv.ord_less(f, 7n <> done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, Se.tire(x1), x2, x3, x4), Oc.slept(Iv.nap(O)), Or.ord_go(7n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{9n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}}, [T.Claim{T.V{5n}, T.K{0n}}], [Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(Se.tire(x1)), Oc.slept(x2), Oc.slept(x3), Oc.slept(x4), Oc.slept(x1)], (Iv.ones_of(Nat.is_eq(Se.tire(x1), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Oc.slept(Iv.nap(O)))), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))

def vis_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 7n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 7n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  vis_7.at(Nat.is_eq(Se.tire(x1), 60n), tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5, inv, {==})

def vis_8.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 8n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5), +g: {Nat.is_eq(Se.tire(x2), 60n) == cc : Bool}) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 8n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  match cc:
    case True{}:
      (vo, y0) = inv
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (vk, y5) = y4
      (vu, y6) = y5
      (vw, y7) = y6
      (vh, y8) = y7
      (ve, y9) = y8
      (vm, y10) = y9
      (vn, vd) = y10
      (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, Se.tire(x2), x3, x4, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.sleep_8(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, g),
        (Or.ord_nap(8n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, Se.tire(x2), x3, x4), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{9n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}}}, [T.Claim{T.V{6n}, T.K{1n}}], [Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(Se.tire(x2)), Oc.slept(x3), Oc.slept(x4), Oc.slept(x2)], (Iv.slept_most(Nat.is_eq(Se.tire(x2), 60n)), Unit{}), {==}), A.le_succ(Oc.slept(Iv.nap(O)))), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))
    case False{}:
      (vo, y0) = inv
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (vk, y5) = y4
      (vu, y6) = y5
      (vw, y7) = y6
      (vh, y8) = y7
      (ve, y9) = y8
      (vm, y10) = y9
      (vn, vd) = y10
      (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, Se.tire(x2), x3, x4, 8n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.idle_8(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, g),
        (Iv.ord_less(f, 8n <> done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, Se.tire(x2), x3, x4), Oc.slept(Iv.nap(O)), Or.ord_go(8n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{9n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}}, [T.Claim{T.V{6n}, T.K{0n}}], [Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(Se.tire(x2)), Oc.slept(x3), Oc.slept(x4), Oc.slept(x2)], (Iv.ones_of(Nat.is_eq(Se.tire(x2), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Oc.slept(Iv.nap(O)))), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))

def vis_8(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 8n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 8n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  vis_8.at(Nat.is_eq(Se.tire(x2), 60n), tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5, inv, {==})

def vis_9.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 9n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5), +g: {Nat.is_eq(Se.tire(x3), 60n) == cc : Bool}) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 9n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  match cc:
    case True{}:
      (vo, y0) = inv
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (vk, y5) = y4
      (vu, y6) = y5
      (vw, y7) = y6
      (vh, y8) = y7
      (ve, y9) = y8
      (vm, y10) = y9
      (vn, vd) = y10
      (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, Se.tire(x3), x4, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.sleep_9(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, g),
        (Or.ord_nap(9n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, Se.tire(x3), x4), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{9n}, T.V{8n}}}}}}}}}}}, [T.Claim{T.V{7n}, T.K{1n}}], [Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(x2), Oc.slept(Se.tire(x3)), Oc.slept(x4), Oc.slept(x3)], (Iv.slept_most(Nat.is_eq(Se.tire(x3), 60n)), Unit{}), {==}), A.le_succ(Oc.slept(Iv.nap(O)))), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))
    case False{}:
      (vo, y0) = inv
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (vk, y5) = y4
      (vu, y6) = y5
      (vw, y7) = y6
      (vh, y8) = y7
      (ve, y9) = y8
      (vm, y10) = y9
      (vn, vd) = y10
      (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, Se.tire(x3), x4, 9n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.idle_9(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, g),
        (Iv.ord_less(f, 9n <> done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, Se.tire(x3), x4), Oc.slept(Iv.nap(O)), Or.ord_go(9n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{9n}, T.V{8n}}}}}}}}}}, [T.Claim{T.V{7n}, T.K{0n}}], [Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(x2), Oc.slept(Se.tire(x3)), Oc.slept(x4), Oc.slept(x3)], (Iv.ones_of(Nat.is_eq(Se.tire(x3), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Oc.slept(Iv.nap(O)))), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))

def vis_9(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 9n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 9n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  vis_9.at(Nat.is_eq(Se.tire(x3), 60n), tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5, inv, {==})

def vis_10.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 10n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5), +g: {Nat.is_eq(Se.tire(x4), 60n) == cc : Bool}) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 10n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  match cc:
    case True{}:
      (vo, y0) = inv
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (vk, y5) = y4
      (vu, y6) = y5
      (vw, y7) = y6
      (vh, y8) = y7
      (ve, y9) = y8
      (vm, y10) = y9
      (vn, vd) = y10
      (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, Se.tire(x4), done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.sleep_10(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, g),
        (Or.ord_nap(10n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, Se.tire(x4)), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{9n}}}}}}}}}}}, [T.Claim{T.V{8n}, T.K{1n}}], [Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(x2), Oc.slept(x3), Oc.slept(Se.tire(x4)), Oc.slept(x4)], (Iv.slept_most(Nat.is_eq(Se.tire(x4), 60n)), Unit{}), {==}), A.le_succ(Oc.slept(Iv.nap(O)))), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))
    case False{}:
      (vo, y0) = inv
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (vk, y5) = y4
      (vu, y6) = y5
      (vw, y7) = y6
      (vh, y8) = y7
      (ve, y9) = y8
      (vm, y10) = y9
      (vn, vd) = y10
      (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, Se.tire(x4), 10n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}, (Se.idle_10(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, g),
        (Iv.ord_less(f, 10n <> done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, Se.tire(x4)), Oc.slept(Iv.nap(O)), Or.ord_go(10n, f, done, todo, u0, u1, u2, u3, u4, u5, u0, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{9n}}}}}}}}}}, [T.Claim{T.V{8n}, T.K{0n}}], [Oc.slept(Iv.nap(B1)), Oc.slept(Iv.nap(B2)), Oc.slept(Iv.nap(B3)), Oc.slept(Iv.nap(B4)), Oc.slept(Iv.nap(O)), Oc.slept(x1), Oc.slept(x2), Oc.slept(x3), Oc.slept(Se.tire(x4)), Oc.slept(x4)], (Iv.ones_of(Nat.is_eq(Se.tire(x4), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Oc.slept(Iv.nap(O)))), (i1, (i2, (i3, (i4, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))))

def vis_10(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 10n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 10n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  vis_10.at(Nat.is_eq(Se.tire(x4), 60n), tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5, inv, {==})

