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
import ./PyraPairCookA.bend as Ca
import ./PyraPairCookB.bend as Cb
import ./PyraPairCoal.bend as Co
import ./PyraPairLead.bend as Le
import ./PyraPairOutlet.bend as Ot
import ./PyraPairSand.bend as Sa
import ./PyraPairStill.bend as Sl

# Every visit keeps the invariant of PyraPairInv.bend, and so does the whole update loop of a tick.
# Written by explore/pyratite/gen_pairend.py and fill.py.

def any_visit(i: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(26n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(26n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(11n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(158n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(10n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(158n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +a0: Nat, +s0: Nat, +c0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +inv: Iv.Inv(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, Con{i, todo}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo)) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, i, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))):
  match i:
    case 0n:
      Ca.vis_0(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fE0, fE1, fE2, f5, f5C, f4, f4C, f9, f9C, fq, fc, fV, fF, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 1n:
      Cb.vis_1(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fE0, fE1, fE2, f5, f5C, f4, f4C, f9, f9C, fq, fc, fV, fF, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 2n:
      Sl.vis_2(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 3n:
      Sl.vis_3(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 4n:
      Sl.vis_4(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 5n:
      Sl.vis_5(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 6n:
      Le.vis_6(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fE0, fE1, fE2, f5, f5C, f4, f4C, f9, f9C, fq, fc, fV, fF, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 7n:
      Sa.vis_7(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fE0, fE1, fE2, f5, f5C, f4, f4C, f9, f9C, fq, fc, fV, fF, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 8n:
      Co.vis_8(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fE0, fE1, fE2, f5, f5C, f4, f4C, f9, f9C, fq, fc, fV, fF, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 9n:
      Ot.vis_9(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fE0, fE1, fE2, f5, f5C, f4, f4C, f9, f9C, fq, fc, fV, fF, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 10n:
      Sl.vis_10(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 11n:
      Sl.vis_11(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 12n:
      Sl.vis_12(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 13n:
      Sl.vis_13(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)
    case 14n++j:
      Empty.absurd(Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, St.visit(tm, late, ca, cb, t, 14n+j, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, todo, sold))), Or.in_range(14n+j, 14n, done, todo, Iv.past_of(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 1n+f, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, Con{14n+j, todo}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv), A.zero_le(j)))

def empty(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

def todo_of(x: Iv.St) -> +List<Nat>:
  match x:
    case Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}:
      todo

def End(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, Iv.St, x => M.Both({w == Iv.work_st(x) : G.Work}, M.Both(M.Yes(empty(todo_of(x))), Iv.Inv_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, x)))>>

def onward(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +w: G.Work, rs2: Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, w), k: @+x: Iv.St -> @+h: Iv.Inv_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, f, x) -> End(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, G.run(f, Pa.parts(tm, late, ca, cb), t, Iv.work_st(x)))) -> End(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, G.run(f, Pa.parts(tm, late, ca, cb), t, w)):
  (+x, eh) = rs2
  (+e_, +h) = eh
  %Equal.sym(G.Work, w, Iv.work_st(x), e_) : End(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, G.run(f, Pa.parts(tm, late, ca, cb), t, _))
  k(x, h)

# THE UPDATE LOOP COMES TO ITS END WITH THE INVARIANT.
def loop(ff: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(26n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(26n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(11n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(158n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(10n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(158n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, xx: Iv.St, +inv: Iv.Inv_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, ff, xx)) -> End(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, G.run(ff, Pa.parts(tm, late, ca, cb), t, Iv.work_st(xx))):
  match ff xx:
    case 0n Iv.St{+a0, +s0, +c0, +k0, +p0, +tn0, +a1, +s1, +c1, +k1, +p1, +tn1, +L, +S, +C, +O, +x, +y, +z, +done, Nil{}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uc, +uo}:
      (0n, (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, Nil{}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, ({==}, ({==}, inv))))
    case 0n Iv.St{+a0, +s0, +c0, +k0, +p0, +tn0, +a1, +s1, +c1, +k1, +p1, +tn1, +L, +S, +C, +O, +x, +y, +z, +done, Con{+i, +rest}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uc, +uo}:
      Empty.absurd(End(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, G.run(0n, Pa.parts(tm, late, ca, cb), t, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, Con{i, rest}, sold))), M.clash(Iv.fuel_of(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, 0n, Or.slept(Lo.nap(O)), a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, Con{i, rest}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv)))
    case 1n++g Iv.St{+a0, +s0, +c0, +k0, +p0, +tn0, +a1, +s1, +c1, +k1, +p1, +tn1, +L, +S, +C, +O, +x, +y, +z, +done, Nil{}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uc, +uo}:
      (1n+g, (Iv.St{a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, Nil{}, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo}, ({==}, ({==}, inv))))
    case 1n++g Iv.St{+a0, +s0, +c0, +k0, +p0, +tn0, +a1, +s1, +c1, +k1, +p1, +tn1, +L, +S, +C, +O, +x, +y, +z, +done, Con{+i, +rest}, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uc, +uo}:
      onward(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, g, St.visit(tm, late, ca, cb, t, i, Pa.work(Pa.Mx{a0, s0, c0, k0, p0, tn0}, Pa.Mx{a1, s1, c1, k1, p1, tn1}, L, S, C, O, x, y, z, done, rest, sold)), any_visit(i, tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fE0, fE1, fE2, f5, f5C, f4, f4C, f9, f9C, fq, fc, fV, fF, g, a0, s0, c0, k0, p0, tn0, a1, s1, c1, k1, p1, tn1, L, S, C, O, x, y, z, done, rest, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uc, uo, inv), x2 => h => loop(g, tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, E0, E1, E2, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, iI, iO, jI, jO, fE0, fE1, fE2, f5, f5C, f4, f4C, f9, f9C, fq, fc, fV, fF, x2, h))
