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

# What is true at any time of the update loop of the 4x3 with two mixers (PyraPair.bend),
# for any neighbour orders and both timings.
# Written by explore/pyratite/gen_pairinv.py and fill.py.
#
# N: the work asked in a tick. D: a step of work. q, qc: what a lead or sand item and
# a coal item are worth. lag: the work asked and not done by both mixers together.
# lagS: the same for what is sold. top: the most they may be behind. r0, r1: steps
# left of the crafts. m, e: see PyraPairExit.bend. ua to uo: visits still to come.

def naps(L: On.Bt, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat) -> Nat:
  Nat.add(Or.slept(Lo.nap(L)), Nat.add(Or.slept(Lo.nap(S)), Nat.add(Or.slept(Lo.nap(C)), Nat.add(Or.slept(Lo.nap(O)), Nat.add(Or.slept(x), Nat.add(Or.slept(y), Or.slept(z)))))))

def Cap(+a: Nat, +s: Nat, +c: Nat) -> Data:
  M.Both(T.Le(a, 10n), M.Both(T.Le(s, 10n), T.Le(c, 10n)))

def cap_a(+a: Nat, +s: Nat, +c: Nat, h: Cap(a, s, c)) -> T.Le(a, 10n):
  (x, r) = h
  x

def cap_s(+a: Nat, +s: Nat, +c: Nat, h: Cap(a, s, c)) -> T.Le(s, 10n):
  (x, r) = h
  (y, z) = r
  y

def cap_c(+a: Nat, +s: Nat, +c: Nat, h: Cap(a, s, c)) -> T.Le(c, 10n):
  (x, r) = h
  (y, z) = r
  z

def caps_0(+a0: Nat, +s0: Nat, +c0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, h: M.Both(Cap(a0, s0, c0), Cap(a1, s1, c1))) -> Cap(a0, s0, c0):
  (x, y) = h
  x

def caps_1(+a0: Nat, +s0: Nat, +c0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, h: M.Both(Cap(a0, s0, c0), Cap(a1, s1, c1))) -> Cap(a1, s1, c1):
  (x, y) = h
  y

# n: the pyratite on the outlet belt and in the stores.
def Sell(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat) -> Data:
  match tm:
    case M.Nominal{}:
      T.Le(Nat.add(lagS, Nat.mul(r, D)), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(158n, D))))
    case M.Float{}:
      Unit

# o: steps that the loop's fuel has to spare.
def Inv(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat) -> Data:
  M.Both(Od.Ord(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o),
    M.Both(M.Both(Cap(a0, s0, c0), Cap(a1, s1, c1)),
      M.Both(Lo.In_b(L, rsI, N, q, C1, E0, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(a0, a1), ul),
        M.Both(Lo.In_b(S, rsI, N, q, C1, E1, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(s0, s1), us),
          M.Both(Lo.In_b(C, rsI, N, qc, C2, E2, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(c0, c1), uc),
            M.Both(M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)),
              M.Both(Ex.Out(O, rsO, m, e, uo),
                M.Both(Ex.Pend(m, e, k0, k1, r0, r1, ua, ub),
                  M.Both(M.Both(Ex.Calm(m, e, ua, k0), Ex.Calm(m, e, ub, k1)),
                    M.Both(T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))),
                      M.Both(Lo.Cold(Lo.power(late, t), lag, top),
                        M.Both(Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V),
                          M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))),
                            M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(Nat.add(w0, w1), D))), M.Both(Lo.Did(ua, w0, p0, g0, tm), Lo.Did(ub, w1, p1, g1, tm))))))))))))))))

type St is Data:
  St{a0: Nat, s0: Nat, c0: Nat, k0: Nat, p0: U32, tn0: Nat, a1: Nat, s1: Nat, c1: Nat, k1: Nat, p1: U32, tn1: Nat, L: On.Bt, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, r0: Nat, r1: Nat, m: Nat, lag: Nat, lagS: Nat, w0: Nat, w1: Nat, ua: Nat, ub: Nat, ul: Nat, us: Nat, uc: Nat, uo: Nat}

def work_st(x: St) -> G.Work:
  match x:
    case St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}:
      Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold)

def Inv_st(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, x: St) -> Data:
  match x:
    case St{+a0, +s0, +c0, +k0, +p0, +tn0, +a1, +s1, +c1, +k1, +p1, +tn1, +L, +S, +C, +O, +x, +y, +z, +done, +todo, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uc, +uo}:
      Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)

# After a visit there is a state in short form again.
def Res(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({w == work_st(x) : G.Work}, Inv_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, x))>

# ---- Its parts ----

def get_vo(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Od.Ord(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o):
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
  vo

def get_vq(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> M.Both(Cap(a0, s0, c0), Cap(a1, s1, c1)):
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
  vq

def get_vl(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Lo.In_b(L, rsI, N, q, C1, E0, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(a0, a1), ul):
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
  vl

def get_vs(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Lo.In_b(S, rsI, N, q, C1, E1, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(s0, s1), us):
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
  vs

def get_vc(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Lo.In_b(C, rsI, N, qc, C2, E2, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(c0, c1), uc):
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
  vc

def get_vk(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)):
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
  vk

def get_vu(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Ex.Out(O, rsO, m, e, uo):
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
  vu

def get_vp(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Ex.Pend(m, e, k0, k1, r0, r1, ua, ub):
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
  vp

def get_vw(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))):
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
  vw

def get_vh(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Lo.Cold(Lo.power(late, t), lag, top):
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
  vh

def get_ve(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V):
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
  ve

def get_vm(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))):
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
  vm

def get_vd(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> M.Both(Lo.Did(ua, w0, p0, g0, tm), Lo.Did(ub, w1, p1, g1, tm)):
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
  vd

def seat_0(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Or.Seat(Tu.Of{0n}, done, todo, 1n, ua):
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
  Od.seat_0(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o, vo)

def seat_1(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Or.Seat(Tu.Of{1n}, done, todo, 1n, ub):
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
  Od.seat_1(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o, vo)

def seat_6(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Or.Seat(Tu.Of{6n}, done, todo, Or.awake(Lo.nap(L)), ul):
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
  Od.seat_6(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o, vo)

def seat_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Or.Seat(Tu.Of{7n}, done, todo, Or.awake(Lo.nap(S)), us):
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
  Od.seat_7(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o, vo)

def seat_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Or.Seat(Tu.Of{8n}, done, todo, Or.awake(Lo.nap(C)), uc):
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
  Od.seat_8(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o, vo)

def seat_9(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Or.Seat(Tu.Of{9n}, done, todo, Or.awake(Lo.nap(O)), uo):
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
  Od.seat_9(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o, vo)

def past_of(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Or.Cnt(Tu.Past{14n}, done, todo, 0n):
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
  Od.ord_past(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o, vo)

def fuel_of(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Or.Fuel(todo, o, f):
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
  Od.ord_fuel(f, done, todo, ua, ub, ul, us, uc, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(L, S, C, O, x, y, z), o, vo)

def two_visits(+ua: Nat, +ub: Nat, +D: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))), +ha: T.Le(ua, 1n), +hb: T.Le(ub, 1n)) -> T.Le(lag, Nat.add(top, Nat.mul(2n, D))):
  +s = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ua, ub], (ha, (hb, Unit{})), {==}) : T.Le(Nat.add(ua, ub), 2n)}
  +m = {A.mul_le_mul_r(Nat.add(ua, ub), 2n, D, s) : T.Le(Nat.mul(Nat.add(ua, ub), D), Nat.mul(2n, D))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{2n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [lag, top, D, Nat.mul(Nat.add(ua, ub), D)], (h, (m, Unit{})), {==})

# The mixers are at most two steps more behind than top.
def behind(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> T.Le(lag, Nat.add(top, Nat.mul(2n, D))):
  two_visits(ua, ub, D, lag, top, get_vw(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv), Lo.seat_most(Tu.Of{0n}, done, todo, 1n, ua, 1n, seat_0(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv), {==}), Lo.seat_most(Tu.Of{1n}, done, todo, 1n, ub, 1n, seat_1(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, o, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv), {==}))

# ---- Both mixers are full ----

def item_full(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, 1n+n, lag, w, 1n+u),
  +hi: Nat, +most: Nat, +full: T.Le(20n, a), +t: T.Le(lag, hi), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(hi, Nat.mul(most, N)), Nat.add(Nat.mul(26n, q), C))) -> Su.Item(N, q, C, E, R, a, 1n+n, lag, most, u):
  (+i1, r) = i
  +ma = {A.mul_le_mul_r(20n, a, q, full) : T.Le(Nat.mul(20n, q), Nat.mul(a, q))}
  (i1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{3n}}, T.V{7n}}}}, [T.Claim{T.V{0n}, T.V{8n}}, T.Claim{T.Times{20n, T.V{3n}}, T.V{2n}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.Times{26n, T.V{3n}}, T.V{6n}}}], [lag, Nat.mul(most, N), Nat.mul(a, q), q, Nat.mul(n, q), R, C, Nat.mul(u, N), hi], (t, (ma, (h4, Unit{}))), {==}), h5))

def in_full(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  i: In.In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +n: M.Yes(Li.some(b)), +full: T.Le(20n, a), +hi: Nat, +t: T.Le(lag, hi),
  +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(hi, Nat.mul(most, N)), Nat.add(Nat.mul(26n, q), C))) -> In.In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  In.in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, most, Li.count(b), Ta.k_held(rs, speed, most, True{}, ok, b, low, w, k, {==}), In.stay_left(b, speed), In.clear_stay(b, speed),
    (%Equal.sym(Nat, Li.count(b), 1n+A.pred(Li.count(b)), In.full_count(b, n)) : Su.Item(N, q, C, E, R, a, _, lag, most, u);
      item_full(N, q, C, E, R, a, A.pred(Li.count(b)), lag, w, u, (%In.full_count(b, n) : Su.Item(N, q, C, E, R, a, _, lag, w, 1n+u); it), hi, most, full, t, h5, h4)))

def both_ten(+a: Nat, +b: Nat, +h: T.Le(10n, a), +g: T.Le(10n, b)) -> T.Le(20n, Nat.add(a, b)):
  T.lin(T.Claim{T.K{20n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{1n}}], [a, b], (h, (g, Unit{})), {==})
