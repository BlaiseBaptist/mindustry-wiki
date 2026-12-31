import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Or
import ./PyraTable.bend as Ta
import ./SurgeInv.bend as Io
import ./SurgeOne.bend as On
import ./SurgePair.bend as Pa
import ./SurgePairCookA.bend as Ca
import ./SurgePairCookB.bend as Cb
import ./SurgePairCopper.bend as Bc
import ./SurgePairExit.bend as Ex
import ./SurgePairInv.bend as Iv
import ./SurgePairLead.bend as Bl
import ./SurgePairOutlet.bend as Oo
import ./SurgePairSilicon.bend as Bs
import ./SurgePairSteps.bend as St
import ./SurgePairStill.bend as Sp
import ./SurgePairTitanium.bend as Bi
import ./Timing.bend as T

# Every visit keeps the invariant of SurgePairInv.bend, and so does the whole update loop of a tick.
# Written by explore/surge/gen/gen_pairend.py and fill.py.

def any_visit(i: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, Pa.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fEC: T.Le(EC, Nat.mul(5n, qC)), +fEL: T.Le(EL, Nat.mul(5n, qL)), +fEI: T.Le(EI, Nat.mul(5n, qI)), +fES: T.Le(ES, Nat.mul(5n, qS)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qC)), +f5L: T.Le(Nat.mul(mI, N), Nat.mul(5n, qL)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, qI)), +f5S: T.Le(Nat.mul(mI, N), Nat.mul(5n, qS)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(46n, qC), CC)), +f4L: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(46n, qL), CL)), +f4I: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(46n, qI), CI)), +f4S: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(46n, qS), CS)), +f9C: T.Le(Nat.add(Nat.mul(22n, qC), Nat.add(Nat.mul(8n, qC), Nat.add(Nat.mul(148n, D), CC))), top), +f9L: T.Le(Nat.add(Nat.mul(23n, qL), Nat.add(Nat.mul(8n, qL), Nat.add(Nat.mul(148n, D), CL))), top), +f9I: T.Le(Nat.add(Nat.mul(21n, qI), Nat.add(Nat.mul(8n, qI), Nat.add(Nat.mul(148n, D), CI))), top), +f9S: T.Le(Nat.add(Nat.mul(22n, qS), Nat.add(Nat.mul(8n, qS), Nat.add(Nat.mul(148n, D), CS))), top), +fqC: T.Le(Nat.mul(3n, qC), Nat.mul(75n, D)), +fqL: T.Le(Nat.mul(4n, qL), Nat.mul(75n, D)), +fqI: T.Le(Nat.mul(2n, qI), Nat.mul(75n, D)), +fqS: T.Le(Nat.mul(3n, qS), Nat.mul(75n, D)), +fV: T.Le(Nat.mul(75n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +c0: Nat, +a0: Nat, +d0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +c1: Nat, +a1: Nat, +d1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +C: On.Bt, +L: On.Bt, +I: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +j: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +uc: Nat, +ul: Nat, +ui: Nat, +us: Nat, +uo: Nat, +inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, Con{i, todo}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, i, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))):
  match i:
    case 0n:
      Ca.vis_0(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fEC, fEL, fEI, fES, f5C, f5L, f5I, f5S, f4C, f4L, f4I, f4S, f9C, f9L, f9I, f9S, fqC, fqL, fqI, fqS, fV, fF, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 1n:
      Cb.vis_1(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fEC, fEL, fEI, fES, f5C, f5L, f5I, f5S, f4C, f4L, f4I, f4S, f9C, f9L, f9I, f9S, fqC, fqL, fqI, fqS, fV, fF, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 2n:
      Sp.vis_2(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 3n:
      Sp.vis_3(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 4n:
      Sp.vis_4(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 5n:
      Sp.vis_5(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 6n:
      Sp.vis_6(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 7n:
      Bi.vis_7(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fEC, fEL, fEI, fES, f5C, f5L, f5I, f5S, f4C, f4L, f4I, f4S, f9C, f9L, f9I, f9S, fqC, fqL, fqI, fqS, fV, fF, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 8n:
      Bc.vis_8(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fEC, fEL, fEI, fES, f5C, f5L, f5I, f5S, f4C, f4L, f4I, f4S, f9C, f9L, f9I, f9S, fqC, fqL, fqI, fqS, fV, fF, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 9n:
      Bl.vis_9(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fEC, fEL, fEI, fES, f5C, f5L, f5I, f5S, f4C, f4L, f4I, f4S, f9C, f9L, f9I, f9S, fqC, fqL, fqI, fqS, fV, fF, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 10n:
      Bs.vis_10(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fEC, fEL, fEI, fES, f5C, f5L, f5I, f5S, f4C, f4L, f4I, f4S, f9C, f9L, f9I, f9S, fqC, fqL, fqI, fqS, fV, fF, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 11n:
      Oo.vis_11(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fEC, fEL, fEI, fES, f5C, f5L, f5I, f5S, f4C, f4L, f4I, f4S, f9C, f9L, f9I, f9S, fqC, fqL, fqI, fqS, fV, fF, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 12n:
      Sp.vis_12(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 13n:
      Sp.vis_13(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 14n:
      Sp.vis_14(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 15n:
      Sp.vis_15(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 16n:
      Sp.vis_16(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)
    case 17n++i_:
      Empty.absurd(Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 17n+i_, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, todo, sold))), Or.in_range(17n+i_, 17n, done, todo, Iv.past_of(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 1n+f, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, Con{17n+i_, todo}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv), A.zero_le(i_)))

def empty(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

def todo_of(x: Iv.St) -> +List<Nat>:
  match x:
    case Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}:
      todo

def End(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, Iv.St, x => M.Both({w == Iv.work_st(x) : G.Work}, M.Both(M.Yes(empty(todo_of(x))), Iv.Inv_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, x)))>>

def onward(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +w: G.Work, rs2: Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, w), k: @+x: Iv.St -> @+h: Iv.Inv_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, f, x) -> End(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, G.run(f, Pa.parts(tm, late, ca, cb), t, Iv.work_st(x)))) -> End(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, G.run(f, Pa.parts(tm, late, ca, cb), t, w)):
  (+x, eh) = rs2
  (+e_, +h) = eh
  %Equal.sym(G.Work, w, Iv.work_st(x), e_) : End(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, G.run(f, Pa.parts(tm, late, ca, cb), t, _))
  k(x, h)

# THE UPDATE LOOP COMES TO ITS END WITH THE INVARIANT.
def loop(ff: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +qC: Nat, +qL: Nat, +qI: Nat, +qS: Nat, +CC: Nat, +CL: Nat, +CI: Nat, +CS: Nat, +V: Nat, +top: Nat, +EC: Nat, +EL: Nat, +EI: Nat, +ES: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, Pa.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fEC: T.Le(EC, Nat.mul(5n, qC)), +fEL: T.Le(EL, Nat.mul(5n, qL)), +fEI: T.Le(EI, Nat.mul(5n, qI)), +fES: T.Le(ES, Nat.mul(5n, qS)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qC)), +f5L: T.Le(Nat.mul(mI, N), Nat.mul(5n, qL)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, qI)), +f5S: T.Le(Nat.mul(mI, N), Nat.mul(5n, qS)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(46n, qC), CC)), +f4L: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(46n, qL), CL)), +f4I: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(46n, qI), CI)), +f4S: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(46n, qS), CS)), +f9C: T.Le(Nat.add(Nat.mul(22n, qC), Nat.add(Nat.mul(8n, qC), Nat.add(Nat.mul(148n, D), CC))), top), +f9L: T.Le(Nat.add(Nat.mul(23n, qL), Nat.add(Nat.mul(8n, qL), Nat.add(Nat.mul(148n, D), CL))), top), +f9I: T.Le(Nat.add(Nat.mul(21n, qI), Nat.add(Nat.mul(8n, qI), Nat.add(Nat.mul(148n, D), CI))), top), +f9S: T.Le(Nat.add(Nat.mul(22n, qS), Nat.add(Nat.mul(8n, qS), Nat.add(Nat.mul(148n, D), CS))), top), +fqC: T.Le(Nat.mul(3n, qC), Nat.mul(75n, D)), +fqL: T.Le(Nat.mul(4n, qL), Nat.mul(75n, D)), +fqI: T.Le(Nat.mul(2n, qI), Nat.mul(75n, D)), +fqS: T.Le(Nat.mul(3n, qS), Nat.mul(75n, D)), +fV: T.Le(Nat.mul(75n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, xx: Iv.St, +inv: Iv.Inv_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, ff, xx)) -> End(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, G.run(ff, Pa.parts(tm, late, ca, cb), t, Iv.work_st(xx))):
  match ff xx:
    case 0n Iv.St{+c0, +a0, +d0, +s0, +k0, +p0, +tn0, +c1, +a1, +d1, +s1, +k1, +p1, +tn1, +C, +L, +I, +S, +O, +x, +y, +z, +j, +done, Nil{}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +uc, +ul, +ui, +us, +uo}:
      (0n, (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, Nil{}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, ({==}, ({==}, inv))))
    case 0n Iv.St{+c0, +a0, +d0, +s0, +k0, +p0, +tn0, +c1, +a1, +d1, +s1, +k1, +p1, +tn1, +C, +L, +I, +S, +O, +x, +y, +z, +j, +done, Con{+i, +rest}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +uc, +ul, +ui, +us, +uo}:
      Empty.absurd(End(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, G.run(0n, Pa.parts(tm, late, ca, cb), t, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, Con{i, rest}, sold))), M.clash(Iv.fuel_of(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, 0n, Or.slept(Io.nap(O)), c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, Con{i, rest}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv)))
    case 1n++g Iv.St{+c0, +a0, +d0, +s0, +k0, +p0, +tn0, +c1, +a1, +d1, +s1, +k1, +p1, +tn1, +C, +L, +I, +S, +O, +x, +y, +z, +j, +done, Nil{}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +uc, +ul, +ui, +us, +uo}:
      (1n+g, (Iv.St{c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, Nil{}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo}, ({==}, ({==}, inv))))
    case 1n++g Iv.St{+c0, +a0, +d0, +s0, +k0, +p0, +tn0, +c1, +a1, +d1, +s1, +k1, +p1, +tn1, +C, +L, +I, +S, +O, +x, +y, +z, +j, +done, Con{+i, +rest}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +uc, +ul, +ui, +us, +uo}:
      onward(tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, g, St.visit(tm, late, ca, cb, t, i, Pa.work(Pa.Mx{c0, a0, d0, s0, k0, p0, tn0}, Pa.Mx{c1, a1, d1, s1, k1, p1, tn1}, C, L, I, S, O, x, y, z, j, done, rest, sold)), any_visit(i, tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fEC, fEL, fEI, fES, f5C, f5L, f5I, f5S, f4C, f4L, f4I, f4S, f9C, f9L, f9I, f9S, fqC, fqL, fqI, fqS, fV, fF, g, c0, a0, d0, s0, k0, p0, tn0, c1, a1, d1, s1, k1, p1, tn1, C, L, I, S, O, x, y, z, j, done, rest, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, uc, ul, ui, us, uo, inv), x2 => h => loop(g, tm, late, ca, cb, t, rsI, rsO, e, N, D, qC, qL, qI, qS, CC, CL, CI, CS, V, top, EC, EL, EI, ES, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fEC, fEL, fEI, fES, f5C, f5L, f5I, f5S, f4C, f4L, f4I, f4S, f9C, f9L, f9I, f9S, fqC, fqL, fqI, fqS, fV, fF, x2, h))
