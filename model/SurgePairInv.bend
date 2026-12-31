import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Or
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./SurgeBeat.bend as Be
import ./SurgeInv.bend as Io
import ./SurgeOne.bend as On
import ./SurgePair.bend as Pa
import ./SurgePairExit.bend as Ex
import ./SurgePairOrder.bend as Od
import ./SurgeSteps.bend as Se
import ./Timing.bend as T

# What is true at any time of the update loop of the 6x4 with two smelters (SurgePair.bend),
# for any neighbour orders and both timings.
# Written by explore/surge/gen/gen_pairinv.py and fill.py.
#
# N: the work asked in a tick. D: a step of work. qC to qS: what an item of copper, lead,
# titanium and silicon is worth. CC to CS: constants. lag: the work asked and not done by
# both smelters together. lagS: the same for what is sold. top: the most they may be
# behind. r0, r1: steps left of the crafts. m, e: see SurgePairExit.bend. ua to uo: visits
# still to come.

def In_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{b, low, n}:
      In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)

def slid_b(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, R, lag, a, u)) -> In_b(Se.bt(v), rs, N, q, C, E, R, lag, a, u):
  match v:
    case Li.Slid{b, low, g}:
      i

def works_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +D: Nat, +old: Nat, +old_a: Nat, i: In_b(x, rs, N, q, C, E, old, lag, old_a, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), R)))) -> In_b(x, rs, N, q, C, E, R, Nat.sub(lag, D), a, u):
  match x:
    case On.Bt{+b, +low, +n}:
      In.in_work(rs, N, q, C, E, R, lag, a, u, b, low, n, D, old, old_a, i, g)

def idle_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In_b(x, rs, N, q, C, E, R, lag, a, u), +e: T.Le(E, Nat.mul(5n, q)), +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hr: T.Le(R, most),
  +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, C))), top)) -> T.Le(lag, top):
  match x:
    case On.Bt{+b, +low, +n}:
      In.in_idle(rs, N, q, C, E, R, lag, a, u, b, low, n, i, e, few, top, most, ha, hr, h)

def naps(C: On.Bt, L: On.Bt, I: On.Bt, S: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat, j: Nat) -> Nat:
  Nat.add(Or.slept(Io.nap(C)), Nat.add(Or.slept(Io.nap(L)), Nat.add(Or.slept(Io.nap(I)), Nat.add(Or.slept(Io.nap(S)), Nat.add(Or.slept(Io.nap(O)), Nat.add(Or.slept(x), Nat.add(Or.slept(y), Nat.add(Or.slept(z), Or.slept(j)))))))))

def Cap(+c: Nat, +a: Nat, +d: Nat, +s: Nat) -> Data:
  M.Both(T.Le(c, 20n), M.Both(T.Le(a, 20n), M.Both(T.Le(d, 20n), T.Le(s, 20n))))

def cap_c(+c: Nat, +a: Nat, +d: Nat, +s: Nat, h: Cap(c, a, d, s)) -> T.Le(c, 20n):
  (h0, r0) = h
  h0

def cap_a(+c: Nat, +a: Nat, +d: Nat, +s: Nat, h: Cap(c, a, d, s)) -> T.Le(a, 20n):
  (h0, r0) = h
  (h1, r1) = r0
  h1

def cap_d(+c: Nat, +a: Nat, +d: Nat, +s: Nat, h: Cap(c, a, d, s)) -> T.Le(d, 20n):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  h2

def cap_s(+c: Nat, +a: Nat, +d: Nat, +s: Nat, h: Cap(c, a, d, s)) -> T.Le(s, 20n):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  r2

def caps_0(+c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, h: M.Both(Cap(c0, a0, d0, s0), Cap(c1, a1, d1, s1))) -> Cap(c0, a0, d0, s0):
  (x, y) = h
  x

def caps_1(+c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, h: M.Both(Cap(c0, a0, d0, s0), Cap(c1, a1, d1, s1))) -> Cap(c1, a1, d1, s1):
  (x, y) = h
  y

# n: the surge alloy on the outlet belt and in the stores.
def Sell(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat) -> Data:
  match tm:
    case M.Nominal{}:
      T.Le(Nat.add(lagS, Nat.mul(r, D)), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(148n, D))))
    case M.Float{}:
      Unit

# o: steps that the loop's fuel has to spare.
def Inv(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat) -> Data:
  M.Both(Od.Ord(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o),
  M.Both(M.Both(Cap(c0, a0, d0, s0), Cap(c1, a1, d1, s1)),
  M.Both(In_b(C, rsI, N, qC, CC, EC, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(c0, c1), uc),
  M.Both(In_b(L, rsI, N, qL, CL, EL, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(a0, a1), ul),
  M.Both(In_b(I, rsI, N, qI, CI, EI, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(d0, d1), ui),
  M.Both(In_b(S, rsI, N, qS, CS, ES, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(s0, s1), us),
  M.Both(M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)),
  M.Both(Ex.Out(O, rsO, m, e, uo),
  M.Both(Ex.Pend(m, e, k0, k1, r0, r1, ua, ub),
  M.Both(M.Both(Ex.Calm(m, e, ua, k0), Ex.Calm(m, e, ub, k1)),
  M.Both(T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))),
  M.Both(Io.Cold(Io.power(late, t), lag, top),
  M.Both(Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Io.held(O), Nat.add(k0, k1)), V),
  M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))),
  M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(Nat.add(w0, w1), D))),
  M.Both(Io.Did(ua, w0, p0, g0, tm), Io.Did(ub, w1, p1, g1, tm)))))))))))))))))

type St is Data:
  St{c0: Nat, a0: Nat, d0: Nat, s0: Nat, k0: Nat, p0: U32, tn0: Nat, c1: Nat, a1: Nat, d1: Nat, s1: Nat, k1: Nat, p1: U32, tn1: Nat, C: On.Bt, L: On.Bt, I: On.Bt, S: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat, j: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, r0: Nat, r1: Nat, m: Nat, lag: Nat, lagS: Nat, w0: Nat, w1: Nat, ua: Nat, ub: Nat, uc: Nat, ul: Nat, ui: Nat, us: Nat, uo: Nat}

def work_st(x: St) -> G.Work:
  match x:
    case St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}:
      Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold)

def Inv_st(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, x: St) -> Data:
  match x:
    case St{+c0, +a0, +d0, +s0, +k0, +p0, +tn0, +c1, +a1, +d1, +s1, +k1, +p1, +tn1, +C, +L, +I, +S, +O, +x, +y, +z, +j, +done, +todo, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +uc, +ul, +ui, +us, +uo}:
      Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)

# After a visit there is a state in short form again.
def Res(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({w == work_st(x) : G.Work}, Inv_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, x))>

# ---- Its parts ----

def get_vo(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Od.Ord(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o):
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
  vo

def get_vq(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> M.Both(Cap(c0, a0, d0, s0), Cap(c1, a1, d1, s1)):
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
  vq

def get_vc(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> In_b(C, rsI, N, qC, CC, EC, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(c0, c1), uc):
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
  vc

def get_vl(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> In_b(L, rsI, N, qL, CL, EL, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(a0, a1), ul):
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
  vl

def get_vi(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> In_b(I, rsI, N, qI, CI, EI, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(d0, d1), ui):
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
  vi

def get_vs(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> In_b(S, rsI, N, qS, CS, ES, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(s0, s1), us):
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
  vs

def get_vk(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)):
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
  vk

def get_vu(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Ex.Out(O, rsO, m, e, uo):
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
  vu

def get_vp(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Ex.Pend(m, e, k0, k1, r0, r1, ua, ub):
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
  vp

def get_vw(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))):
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
  vw

def get_vh(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Io.Cold(Io.power(late, t), lag, top):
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
  vh

def get_ve(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Io.held(O), Nat.add(k0, k1)), V):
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
  ve

def get_vm(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))):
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
  vm

def get_vd(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> M.Both(Io.Did(ua, w0, p0, g0, tm), Io.Did(ub, w1, p1, g1, tm)):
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
  vd

def seat_0(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Or.Seat(Tu.Of{0n}, done, todo, 1n, ua):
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
  Od.seat_0(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o, vo)

def seat_1(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Or.Seat(Tu.Of{1n}, done, todo, 1n, ub):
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
  Od.seat_1(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o, vo)

def seat_8(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Or.Seat(Tu.Of{8n}, done, todo, Or.awake(Io.nap(C)), uc):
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
  Od.seat_8(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o, vo)

def seat_9(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Or.Seat(Tu.Of{9n}, done, todo, Or.awake(Io.nap(L)), ul):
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
  Od.seat_9(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o, vo)

def seat_7(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Or.Seat(Tu.Of{7n}, done, todo, Or.awake(Io.nap(I)), ui):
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
  Od.seat_7(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o, vo)

def seat_10(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Or.Seat(Tu.Of{10n}, done, todo, Or.awake(Io.nap(S)), us):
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
  Od.seat_10(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o, vo)

def seat_11(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Or.Seat(Tu.Of{11n}, done, todo, Or.awake(Io.nap(O)), uo):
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
  Od.seat_11(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o, vo)

def past_of(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Or.Cnt(Tu.Past{17n}, done, todo, 0n):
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
  Od.ord_past(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o, vo)

def fuel_of(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Or.Fuel(todo, o, f):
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
  Od.ord_fuel(f, done, todo, ua, ub, uc, ul, ui, us, uo, Or.awake(Io.nap(C)), Or.awake(Io.nap(L)), Or.awake(Io.nap(I)), Or.awake(Io.nap(S)), Or.awake(Io.nap(O)), naps(C, L, I, S, O, x, y, z, j), o, vo)

def two_visits(+ua: Nat, +ub: Nat, +D: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))), +ha: T.Le(ua, 1n), +hb: T.Le(ub, 1n)) -> T.Le(lag, Nat.add(top, Nat.mul(2n, D))):
  +s = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [ua, ub], (ha, (hb, Unit{})), {==}) : T.Le(Nat.add(ua, ub), 2n)}
  +m = {A.mul_le_mul_r(Nat.add(ua, ub), 2n, D, s) : T.Le(Nat.mul(Nat.add(ua, ub), D), Nat.mul(2n, D))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{2n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [lag, top, D, Nat.mul(Nat.add(ua, ub), D)], (h, (m, Unit{})), {==})

# The smelters are at most two steps more behind than top.
def behind(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +o: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, +inv: Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> T.Le(lag, Nat.add(top, Nat.mul(2n, D))):
  two_visits(ua, ub, D, lag, top, get_vw(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv), Io.seat_most(Tu.Of{0n}, done, todo, 1n, ua, 1n, seat_0(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv), {==}), Io.seat_most(Tu.Of{1n}, done, todo, 1n, ub, 1n, seat_1(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, o, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv), {==}))

# ---- Both smelters are full ----

def item_full(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, 1n+n, lag, w, 1n+u),
  +hi: Nat, +most: Nat, +full: T.Le(40n, a), +t: T.Le(lag, hi), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(hi, Nat.mul(most, N)), Nat.add(Nat.mul(46n, q), C))) -> Su.Item(N, q, C, E, R, a, 1n+n, lag, most, u):
  (+i1, r) = i
  +ma = {A.mul_le_mul_r(40n, a, q, full) : T.Le(Nat.mul(40n, q), Nat.mul(a, q))}
  (i1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{3n}}, T.V{7n}}}}, [T.Claim{T.V{0n}, T.V{8n}}, T.Claim{T.Times{40n, T.V{3n}}, T.V{2n}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.Times{46n, T.V{3n}}, T.V{6n}}}], [lag, Nat.mul(most, N), Nat.mul(a, q), q, Nat.mul(n, q), R, C, Nat.mul(u, N), hi], (t, (ma, (h4, Unit{}))), {==}), h5))

def in_full(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  i: In.In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +n: M.Yes(Li.some(b)), +full: T.Le(40n, a), +hi: Nat, +t: T.Le(lag, hi),
  +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(hi, Nat.mul(most, N)), Nat.add(Nat.mul(46n, q), C))) -> In.In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  In.in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, most, Li.count(b), Ta.k_held(rs, speed, most, True{}, ok, b, low, w, k, {==}), In.stay_left(b, speed), In.clear_stay(b, speed),
    (%Equal.sym(Nat, Li.count(b), 1n+A.pred(Li.count(b)), In.full_count(b, n)) : Su.Item(N, q, C, E, R, a, _, lag, most, u);
      item_full(N, q, C, E, R, a, A.pred(Li.count(b)), lag, w, u, (%In.full_count(b, n) : Su.Item(N, q, C, E, R, a, _, lag, w, 1n+u); it), hi, most, full, t, h5, h4)))

def both_full(+a: Nat, +b: Nat, +h: T.Le(20n, a), +g: T.Le(20n, b)) -> T.Le(40n, Nat.add(a, b)):
  T.lin(T.Claim{T.K{40n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{20n}, T.V{0n}}, T.Claim{T.K{20n}, T.V{1n}}], [a, b], (h, (g, Unit{})), {==})
