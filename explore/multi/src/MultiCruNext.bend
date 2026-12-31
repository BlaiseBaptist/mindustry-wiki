import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruFeed.bend as Fd
import ./MultiCruLoop.bend as Lc
import ./MultiCruOne.bend as Cu
import ./MultiCruOrder.bend as Or
import ./MultiCruSteps.bend as Sc
import ./MultiCruStock.bend as St
import ./MultiCruTurn.bend as Tn
import ./MultiFeed.bend as Fe
import ./MultiFill.bend as Fi
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiRows.bend as Ro
import ./MultiCruTick.bend as Tc
import ./MultiTick.bend as Tk
import ./PressClock.bend as Ck
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraPairExit.bend as Ex
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# From the state before a tick to the one after it: the 3x4 with one crucible.
# Written by explore/multi/gen_cru_next.py.
@def C = +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +Kp: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat
@def CA = tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2
@def H = +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +al: Tc.All(N, D, V, top, Kp), +ps: Tc.Per(N, D, qs, Cs, top, 6n, 5n), +pc: Tc.Per(N, D, qc, Cc, top, 4n, 3n), +py: Tc.Per(N, D, qy, Cy, top, 1n, 0n), +fi0: Tc.Fits(N, qs, ew0, gn0, gp0), +fi1: Tc.Fits(N, qc, ew1, gn1, gp1), +fi2: Tc.Fits(N, qy, ew2, gn2, gp2)
@def HA = okI, okN, iI, jI, okO, iO, jO, up, al, ps, pc, py, fi0, fi1, fi2
@def TKU = G.tick(Tc.plant(tm, late, codes, nm, a0, a1, a2), Tc.state_of(u, clock, warm))
@def AG = +a0: Bool, +a1: Bool, +a2: Bool
@def GG = +g0: Nat, +g1: Nat, +g2: Nat
@def T = B.tick_of(B.later(clock), warm)
@def KT = Cu.Kt{s, c, k, y, p, tn}
@def R1 = M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest)
@def R2 = M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest))
@def R3 = M.wake(Fe.woke(Fe.went(x2), n2), 6n, M.wake(Fe.woke(Fe.went(x1), n1), 5n, M.wake(Fe.woke(Fe.went(x0), n0), 4n, rest)))
@def SC = @AG, @GG, +clock: Nat, +warm: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +b0: Li.Pos, +low0: U32, +n0: Nat, +b1: Li.Pos, +low1: U32, +n1: Nat, +b2: Li.Pos, +low2: U32, +n2: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +l0: Nat, +l1: Nat, +l2: Nat
@def SCA = a0, a1, a2, g0, g1, g2, clock, warm, s, c, k, y, p, tn, b0, low0, n0, b1, low1, n1, b2, low2, n2, O, z0, z1, z3, rest, lag, g, j, l0, l1, l2
@def U0 = Tc.Id{s, c, k, y, p, tn, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, rest, lag, g, j, l0, l1, l2}
@def TICK = G.tick(Tc.plant(tm, late, codes, nm, a0, a1, a2), G.State{Cu.cells(@KT, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3), 0n <> rest, [l0, l1, l2], clock, warm, False{}})
@def RUN = G.run(48n, Sc.parts(tm, late, codes), @T, Cu.work(@KT, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> @R3, 0n))
@def DONE = G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], @RUN}, B.later(clock), False{})
@def F1 = Tc.till(B.later(clock))
@def F2 = Tc.till(B.later(B.later(clock)))
@def NX = Tc.Next(@CA, a0, a1, a2, @U0, clock, warm, g0, g1, g2)
@def Z0 = Cr.credit(Nat.min(Fe.level_of(x0), 5n), Tk.owes(Nat.min(Fe.level_of(x0), 5n), gn0, gp0, a0, g0), qs, ew0)
@def Z1 = Cr.credit(Nat.min(Fe.level_of(x1), 5n), Tk.owes(Nat.min(Fe.level_of(x1), 5n), gn1, gp1, a1, g1), qc, ew1)
@def Z2 = Cr.credit(Nat.min(Fe.level_of(x2), 5n), Tk.owes(Nat.min(Fe.level_of(x2), 5n), gn2, gp2, a2, g2), qy, ew2)
@def XS = +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr
@def TH = +th: {@TICK == @DONE : G.After}, +e0: T.Le(@Z0, Nat.mul(5n, qs)), +e1: T.Le(@Z1, Nat.mul(5n, qc)), +e2: T.Le(@Z2, Nat.mul(5n, qy))
@def THA = th, e0, e1, e2

def free_of(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +d: Nat, +h: T.Le(R, d), w: Lc.Way(x, ro, R, 0n)) -> Tc.Free(x, ro, d):
  match x:
    case On.Bt{+b, +low, +n}:
      (k, dr) = w
      (Ta.k_more(ro, b, low, Nat.add(R, 0n), d, k, @lin{{ R + 0 <= d ||| R <= d :: h }}), dr)

def Hop2(+j: Nat, +f: Nat, +f2: Nat) -> Data:
  Sigma<&2, &2, Nat, i => M.Both(T.Le(i, 7n), M.Both(T.Le(A.pred(St.due(j, f)), St.due(i, f2)), T.Le(1n+St.due(i, f2), St.due(j, f))))>

def hop2(+j: Nat, +clock: Nat, +h1: T.Le(1n, St.due(j, @F1)), +j7: T.Le(j, 7n)) -> Hop2(j, @F1, @F2):
  %Equal.sym(Nat, @F2, Tc.e_on(@F1), Tc.till_on(B.later(clock))) : Hop2(j, @F1, _)
  Tc.hop(j, @F1, h1, j7)

def psi_on(+l: Nat, +x: Nat, +a: Nat, +d: Nat, +N: Nat, +w: Nat, +lim: Nat, +h: T.Le(1n+a, d), +p: T.Le(Nat.add(l, Nat.add(Nat.add(x, Nat.mul(d, N)), w)), lim)) -> T.Le(Nat.add(Nat.add(l, N), Nat.add(Nat.add(x, Nat.mul(a, N)), w)), lim):
  +u = {Nat.mul(a, N) : Nat}
  +v = {Nat.mul(d, N) : Nat}
  +m = {A.mul_le_mul_r(1n+a, d, N, h) : T.Le(Nat.add(N, Nat.mul(a, N)), Nat.mul(d, N))}
  @lin{{ (l + N) + ((x + u) + w) <= lim ||| N + u <= v :: m ||| l + ((x + v) + w) <= lim :: p ||| u := Nat.mul(a, N) ||| v := Nat.mul(d, N) }}

# The books: the belt sells what the crucible put on it.
def books(+l: Nat, +x: Nat, +l2: Nat, +w: Nat, +k2: Nat, +h2: Nat, +sold: Nat, +h3: Nat, +V: Nat, +e: {Nat.add(sold, h3) == h2 : Nat}, +h: T.Le(Nat.add(l, x), Nat.add(l2, Nat.add(w, Nat.mul(Nat.add(k2, h2), V))))) -> T.Le(Nat.add(l, x), Nat.add(l2, Nat.add(w, Nat.mul(Nat.add(sold, Nat.add(k2, h3)), V)))):
  +e2 = {A.le_antisym(Nat.add(sold, Nat.add(k2, h3)), Nat.add(k2, Nat.add(sold, h3)), @lin{{ sold + (k2 + h3) <= k2 + (sold + h3) }}, @lin{{ k2 + (sold + h3) <= sold + (k2 + h3) }}) : {Nat.add(sold, Nat.add(k2, h3)) == Nat.add(k2, Nat.add(sold, h3)) : Nat}}
  %Equal.sym(Nat, Nat.add(sold, Nat.add(k2, h3)), Nat.add(k2, Nat.add(sold, h3)), e2) : T.Le(Nat.add(l, x), Nat.add(l2, Nat.add(w, Nat.mul(_, V))))
  %Equal.sym(Nat, Nat.add(sold, h3), h2, e) : T.Le(Nat.add(l, x), Nat.add(l2, Nat.add(w, Nat.mul(Nat.add(k2, _), V))))
  h

@def BACK = List.reverse.go(&2, Nat, ds, Nil{})
@def LV0 = Nat.min(Fe.level_of(x0), 5n)
@def LV1 = Nat.min(Fe.level_of(x1), 5n)
@def LV2 = Nat.min(Fe.level_of(x2), 5n)
@def ID3 = Tc.Id{s3, c3, k2, y3, p2, tn2, S3, C3, Y3, O3, z03, z13, z33, @BACK, lag2, gg, j3, @LV0, @LV1, @LV2}
# What the tick leaves when the loop is over.
def closed(+s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +sold: Nat, +clock: Nat) ->
    {G.close(G.Pour{[l0, l1, l2], Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, O, z0, z1, z3, Lo.tail(ds), Nil{}, sold)}, clock, False{}) == G.After{Tc.state_of(Tc.Id{s, c, k, y, p, tn, S, C, Y, O, z0, z1, z3, List.reverse.go(&2, Nat, ds, Nil{}), lag, g, j, l0, l1, l2}, clock, True{}), sold} : G.After}:
  %Equal.sym(+List<Nat>, List.reverse.go(&2, Nat, Lo.tail(ds), Nil{}), 0n <> List.reverse.go(&2, Nat, ds, Nil{}), Tk.turned(ds, Nil{})) :
    {G.After{G.State{Cu.cells(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, O, z0, z1, z3), _, [l0, l1, l2], clock, True{}, False{}}, sold} == G.After{Tc.state_of(Tc.Id{s, c, k, y, p, tn, S, C, Y, O, z0, z1, z3, List.reverse.go(&2, Nat, ds, Nil{}), lag, g, j, l0, l1, l2}, clock, True{}), sold} : G.After}
  {==}

def quiet_as(+u: Tc.Id, @C, +f: Nat, @GG, +h0: Nat, +h1: Nat, +h2: Nat, +e0: {g0 == h0 : Nat}, +e1: {g1 == h1 : Nat}, +e2: {g2 == h2 : Nat}, y: Tc.Quiet(u, @CA, f, g0, g1, g2)) -> Tc.Quiet(u, @CA, f, h0, h1, h2):
  %e0 : Tc.Quiet(u, @CA, f, _, h1, h2)
  %e1 : Tc.Quiet(u, @CA, f, g0, _, h2)
  %e2 : Tc.Quiet(u, @CA, f, g0, g1, _)
  y

def lev_ow(@C, @SC, @XS, +i: Nat, +l: Nat, +gn: Nat, +gp: Nat, +a: Bool, +g9: Nat, +th: {@TICK == @DONE : G.After}, +e: {S.nth_nat([@LV0, @LV1, @LV2], i) == l : Nat}) -> {Tk.owes(l, gn, gp, a, g9) == Tk.owes(Tc.lev(@TICK, i), gn, gp, a, g9) : Nat}:
  Equal.cong(Nat, Nat, m => Tk.owes(m, gn, gp, a, g9), l, Tc.lev(@TICK, i), Equal.sym(Nat, Tc.lev(@TICK, i), l, Equal.trans(Nat, Tc.lev(@TICK, i), S.nth_nat([@LV0, @LV1, @LV2], i), l, Tc.lev_is(@CA, @SCA, x0, x1, x2, i, th), e)))

@def TV = +s2: Nat, +c2: Nat, +k2: Nat, +y2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +rest2: +List<Nat>, +lag2: Nat, +gg: Nat, +j2: Nat
@def TVA = s2, c2, k2, y2, p2, tn2, O2, rest2, lag2, gg, j2
@def AF = Cu.work(Cu.Kt{s2, c2, k2, y2, p2, tn2}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O2, z0, z1, z3, [0n], rest2, 0n)
@def RN = G.run(47n, Sc.parts(tm, late, codes), @T, @AF)
@def LCA = tm, late, codes, @T, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, Nat.mul(1n+gg, D), lag2, A.pred(St.due(j2, @F1)), top, 15n, k2, p2, tn2, Lo.held(O2)
@def FACT = +wd: Ck.Wound(tm, 1n+gg, 0n, p2), +g90: T.Le(1n+gg, 90n), +lt: T.Le(lag2, top), +psi: T.Le(Nat.add(lag2, Nat.add(Nat.add(Nat.mul(k2, V), Nat.mul(St.due(j2, @F1), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+gg, D))), +bk: T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.mul(Nat.add(k, Lo.held(O)), V), Nat.mul(1n+gg, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(Nat.add(k2, Lo.held(O2)), V))))
@def FACTA = wd, g90, lt, psi, bk
@def WV = Cu.work(Cu.Kt{s3, c3, k2, y3, p2, tn2}, S3, C3, Y3, O3, z03, z13, z33, Lo.tail(ds), Nil{}, sold)
# After the loop: the state of the next tick.
def ends(v: Lc.St, @C, @SC, @XS, @TH, @TV, @FACT, hp: Hop2(j2, @F1, @F2), +rn: {@RUN == @RN : G.Work}, +ye: {@RN == Lc.work_st(v, k2, p2, tn2) : G.Work}, +td: {Lc.todo_of(v) == Nil{} : +List<Nat>}, inv: Lc.Inv(v, @LCA)) -> @NX:
  match v:
    case Lc.St{+s3, +c3, +y3, +S3, +C3, +Y3, +O3, +z03, +z13, +z33, +ds, Con{+i, +more}, +sold}:
      Empty.absurd(@NX, Tk.con_nil(i, more, td))
    case Lc.St{+s3, +c3, +y3, +S3, +C3, +Y3, +O3, +z03, +z13, +z33, +ds, Nil{}, +sold}:
      (+j3, h1) = hp
      (+j7, h2) = h1
      (+hd, hu) = h2
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      +eq = {Equal.trans(G.After, @TICK, G.close(G.Pour{[@LV0, @LV1, @LV2], @WV}, B.later(clock), False{}), G.After{Tc.state_of(@ID3, B.later(clock), True{}), sold},
        (%Equal.trans(G.Work, @RUN, @RN, @WV, rn, ye) : {@TICK == G.close(G.Pour{[@LV0, @LV1, @LV2], _}, B.later(clock), False{}) : G.After}; th),
        closed(s3, c3, k2, y3, p2, tn2, S3, C3, Y3, O3, z03, z13, z33, ds, lag2, gg, j3, @LV0, @LV1, @LV2, sold, B.later(clock))) : {@TICK == G.After{Tc.state_of(@ID3, B.later(clock), True{}), sold} : G.After}}
      (@ID3, (sold, (eq,
        (quiet_as(@ID3, @CA, @F2, Tk.owes(@LV0, gn0, gp0, a0, g0), Tk.owes(@LV1, gn1, gp1, a1, g1), Tk.owes(@LV2, gn2, gp2, a2, g2), Tk.owes(Tc.lev(@TICK, 0n), gn0, gp0, a0, g0), Tk.owes(Tc.lev(@TICK, 1n), gn1, gp1, a1, g1), Tk.owes(Tc.lev(@TICK, 2n), gn2, gp2, a2, g2),
            lev_ow(@CA, @SCA, x0, x1, x2, 0n, @LV0, gn0, gp0, a0, g0, th, {==}), lev_ow(@CA, @SCA, x0, x1, x2, 1n, @LV1, gn1, gp1, a1, g1, th, {==}), lev_ow(@CA, @SCA, x0, x1, x2, 2n, @LV2, gn2, gp2, a2, g2, th, {==}),
            (i4, (i5, (i6, (free_of(O3, ro, A.pred(St.due(j2, @F1)), St.due(j3, @F2), hd, w7), (j7, ((wd, g90), (Tc.ord_back(ds, Lo.nap(S3), Lo.nap(C3), Lo.nap(Y3), Lo.nap(O3), or), (lt,
              (psi_on(lag2, Nat.mul(k2, V), St.due(j3, @F2), St.due(j2, @F1), N, Nat.mul(90n, D), Nat.add(Kp, Nat.mul(1n+gg, D)), hu, psi), (e0, (e1, e2)))))))))))),
          books(Nat.add(lag, N), Nat.add(Nat.mul(Nat.add(k, Lo.held(O)), V), Nat.mul(1n+gg, D)), lag2, Nat.mul(1n+g, D), k2, Lo.held(O2), sold, Lo.held(O3), V, sm, bk)))))

@def VI = Sc.visit(tm, late, codes, @T, 0n, Cu.work(@KT, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, @R3, 0n))
def after_loop(@C, @SC, @XS, @TH, @TV, @FACT, +h1: T.Le(1n, St.due(j2, @F1)), +j7: T.Le(j2, 7n), +ve: {@VI == @AF : G.Work}, lo: Lc.End(47n, @LCA, Lc.St{s2, c2, y2, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O2, z0, z1, z3, Nil{}, rest2, 0n})) -> @NX:
  (+v, r) = lo
  (+ye, r2) = r
  (inv, td) = r2
  ends(v, @CA, @SCA, x0, x1, x2, @THA, @TVA, @FACTA, hop2(j2, clock, h1, j7), Equal.cong(G.Work, G.Work, w => G.run(47n, Sc.parts(tm, late, codes), @T, w), @VI, @AF, ve), ye, td, inv)

@def TNA = tm, late, codes, @T, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, top, Kp, @F1
def after_turn(z: Tn.Pr, @C, @H, @SC, @XS, @TH, +b7: Li.Pos, +low7: U32, +n7: Nat, +eO: {O == On.Bt{b7, low7, n7} : On.Bt}, f: Tn.Fine(z, @TNA, s, c, k, y, p, tn, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), b7, low7, n7, z0, z1, z3, @R3, Nat.add(lag, N), g, j)) -> @NX:
  match z:
    case Tn.Pr{+s2, +c2, +k2, +y2, +p2, +tn2, +O2, +rest2, +lag2, +gg, +j2}:
      (pn1, pn2) = ps
      (pn3, pn4) = pn2
      (hsa, pn5) = pn4
      (hsb, pn6) = pn5
      (m1, m2) = pc
      (m3, m4) = m2
      (hca, m5) = m4
      (hcb, m6) = m5
      (q1, q2) = py
      (q3, q4) = q2
      (hya, q5) = q4
      (hyb, q6) = q5
      (+ve, f1) = f
      (i4, f2) = f1
      (i5, f3) = f2
      (i6, f4) = f3
      (wa, f5) = f4
      (w7, wb) = wa
      (+h1, j7) = wb
      (wg, f6) = f5
      (+wd, g90) = wg
      (+or, f7) = f6
      (+lt, f8) = f7
      (+psi, bk) = f8
      after_loop(@CA, @SCA, x0, x1, x2, @THA, @TVA, wd, g90, lt, psi, (%Equal.sym(On.Bt, O, On.Bt{b7, low7, n7}, eO) : T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.mul(Nat.add(k, Lo.held(_)), V), Nat.mul(1n+gg, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(Nat.add(k2, Lo.held(O2)), V)))); bk), h1, j7, (%Equal.sym(On.Bt, O, On.Bt{b7, low7, n7}, eO) : {Sc.visit(tm, late, codes, @T, 0n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), _, z0, z1, z3, Nil{}, @R3, 0n)) == @AF : G.Work}; ve),
        Lc.loop(47n, @LCA, okI, iI, jI, okO, iO, jO, Tk.more_top(lag2, top, N, lt), e0, hsa, hsb, e1, hca, hcb, e2, hya, hyb, Lc.St{s2, c2, y2, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O2, z0, z1, z3, Nil{}, rest2, 0n}, (i4, (i5, (i6, (w7, (or, {==}))))), Tc.few_left(rest2, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), Lo.nap(O2), or)))

def after_turn.of(@C, @H, @SC, @XS, @TH, +b7: Li.Pos, +low7: U32, +n7: Nat, +eO: {O == On.Bt{b7, low7, n7} : On.Bt}, tu: Tn.Turn(@TNA, s, c, k, y, p, tn, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), b7, low7, n7, z0, z1, z3, @R3, Nat.add(lag, N), g, j)) -> @NX:
  (z, f) = tu
  after_turn(z, @CA, @HA, @SCA, x0, x1, x2, @THA, b7, low7, n7, eO, f)

@def OQ = +j7: T.Le(j, 7n), +wd: Ck.Wound(tm, 1n+g, 0n, p), +g90: T.Le(1n+g, 90n), +lt: T.Le(lag, top), +psi: T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, @F1), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D)))
# The crucible's turn after the feeds.
def turned(X: On.Bt, @C, @H, @SC, @XS, @TH, +eO: {O == X : On.Bt}, fr: Tc.Free(X, ro, St.due(j, @F1)), @OQ, or: Or.Ord(Nil{}, @R3, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), Lo.nap(X)),
  +i4: Be.In_b(Fe.belt_of(x0), rs, N, qs, Cs, @Z0, Nat.mul(1n+g, D), Nat.add(lag, N), s, Tu.tally(@R3, Tu.Of{4n})), +i5: Be.In_b(Fe.belt_of(x1), rs, N, qc, Cc, @Z1, Nat.mul(1n+g, D), Nat.add(lag, N), c, Tu.tally(@R3, Tu.Of{5n})), +i6: Be.In_b(Fe.belt_of(x2), rs, N, qy, Cy, @Z2, Nat.mul(1n+g, D), Nat.add(lag, N), y, Tu.tally(@R3, Tu.Of{6n})), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top)) -> @NX:
  match X:
    case On.Bt{+b7, +low7, +n7}:
      (+hN, u1) = al
      (+hV, u2) = u1
      (+v1, u3) = u2
      (+v2, u4) = u3
      (+hk, u5) = u4
      (+hs, hr) = u5
      (pn1, pn2) = ps
      (pn3, pn4) = pn2
      (hsa, pn5) = pn4
      (hsb, pn6) = pn5
      (pn7a, pn8) = pn6
      (m1, m2) = pc
      (m3, m4) = m2
      (hca, m5) = m4
      (hcb, m6) = m5
      (m7, m8) = m6
      (q1, q2) = py
      (q3, q4) = q2
      (hya, q5) = q4
      (hyb, q6) = q5
      (q7, q8) = q6
      (+ko, dr) = fr
      +or3 = {or : Or.Ord(Nil{}, @R3, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), n7)}
      after_turn.of(@CA, @HA, @SCA, x0, x1, x2, @THA, b7, low7, n7, eO,
        Tn.turn(@TNA, okO, iO, jO, up, hN, hV, v1, v2, e0, e1, e2, pn7a, m7, q7, pn8, m8, q8, hk, hs, hr, Tc.till_fire(clock, warm), Tc.till_four(B.later(clock)), s, c, k, y, p, tn, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), b7, low7, n7, z0, z1, z3, @R3, Nat.add(lag, N), g, j,
          i4, i5, i6, ko, dr, j7, wd, g90, or3, A.add_le_add_r(lag, top, N, lt), psi, cold))

@def IW = +wt0: Nat, +kw0: Ta.K(rs, b0, low0, wt0), +iw0: Su.Item(N, qs, Cs, Cr.credit(l0, g0, qs, ew0), Nat.mul(1n+g, D), s, Li.count(b0), lag, wt0, 0n), +dw0: In.Dry(b0, low0, n0), +ee0: T.Le(Cr.credit(l0, g0, qs, ew0), Nat.mul(5n, qs)), +ow0: T.Le(Tk.owes(Tc.lev(@TICK, 0n), gn0, gp0, a0, g0), gp0), +wt1: Nat, +kw1: Ta.K(rs, b1, low1, wt1), +iw1: Su.Item(N, qc, Cc, Cr.credit(l1, g1, qc, ew1), Nat.mul(1n+g, D), c, Li.count(b1), lag, wt1, 0n), +dw1: In.Dry(b1, low1, n1), +ee1: T.Le(Cr.credit(l1, g1, qc, ew1), Nat.mul(5n, qc)), +ow1: T.Le(Tk.owes(Tc.lev(@TICK, 1n), gn1, gp1, a1, g1), gp1), +wt2: Nat, +kw2: Ta.K(rs, b2, low2, wt2), +iw2: Su.Item(N, qy, Cy, Cr.credit(l2, g2, qy, ew2), Nat.mul(1n+g, D), y, Li.count(b2), lag, wt2, 0n), +dw2: In.Dry(b2, low2, n2), +ee2: T.Le(Cr.credit(l2, g2, qy, ew2), Nat.mul(5n, qy)), +ow2: T.Le(Tk.owes(Tc.lev(@TICK, 2n), gn2, gp2, a2, g2), gp2)
@def IWA = wt0, kw0, iw0, dw0, ee0, ow0, wt1, kw1, iw1, dw1, ee1, ow1, wt2, kw2, iw2, dw2, ee2, ow2
@def LAST = fr: Tc.Free(O, ro, St.due(j, @F1)), @OQ, or: Or.Ord(Nil{}, rest, n0, n1, n2, Lo.nap(O)), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top)
@def LASTA = fr, j7, wd, g90, lt, psi, or, cold
def pair3(@C, @H, @SC, @XS, +th: {@TICK == @DONE : G.After}, fr: Tc.Free(O, ro, St.due(j, @F1)), @OQ, or: Or.Ord(Nil{}, @R3, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), Lo.nap(O)), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top),
  i0: M.Both(Be.In_b(Fe.belt_of(x0), rs, N, qs, Cs, @Z0, Nat.mul(1n+g, D), Nat.add(lag, N), s, Tu.tally(@R3, Tu.Of{4n})), T.Le(@Z0, Nat.mul(5n, qs))), i1: M.Both(Be.In_b(Fe.belt_of(x1), rs, N, qc, Cc, @Z1, Nat.mul(1n+g, D), Nat.add(lag, N), c, Tu.tally(@R3, Tu.Of{5n})), T.Le(@Z1, Nat.mul(5n, qc))), i2: M.Both(Be.In_b(Fe.belt_of(x2), rs, N, qy, Cy, @Z2, Nat.mul(1n+g, D), Nat.add(lag, N), y, Tu.tally(@R3, Tu.Of{6n})), T.Le(@Z2, Nat.mul(5n, qy)))) -> @NX:
  (i4, e0) = i0
  (i5, e1) = i1
  (i6, e2) = i2
  turned(O, @CA, @HA, @SCA, x0, x1, x2, th, e0, e1, e2, {==}, fr, j7, wd, g90, lt, psi, or, i4, i5, i6, cold)

# One belt after its feed.
def belt_4(@C, @H, @SC, @XS, +th: {@TICK == @DONE : G.After}, +wt0: Nat, +kw0: Ta.K(rs, b0, low0, wt0), +iw0: Su.Item(N, qs, Cs, Cr.credit(l0, g0, qs, ew0), Nat.mul(1n+g, D), s, Li.count(b0), lag, wt0, 0n), +dw0: In.Dry(b0, low0, n0), +ee0: T.Le(Cr.credit(l0, g0, qs, ew0), Nat.mul(5n, qs)), +ow0: T.Le(Tk.owes(Tc.lev(@TICK, 0n), gn0, gp0, a0, g0), gp0), +wn0: Fe.Went(rs, wt0, Nat.add(M.ones(a0), l0), b0, low0, n0, x0), +e: {Tu.tally(@R3, Tu.Of{4n}) == Po.awake(Lo.nap(Fe.belt_of(x0))) : Nat}) -> M.Both(Be.In_b(Fe.belt_of(x0), rs, N, qs, Cs, @Z0, Nat.mul(1n+g, D), Nat.add(lag, N), s, Tu.tally(@R3, Tu.Of{4n})), T.Le(@Z0, Nat.mul(5n, qs))):
  (pn1, pn2) = ps
  (pn3, pn4) = pn2
  (pn5, pn6) = pn4
  (f1, f2) = fi0
  (f3, f4) = f2
  Tc.owed_4(x0, rs, N, qs, Cs, ew0, gn0, gp0, g0, a0, Nat.mul(1n+g, D), Nat.add(lag, N), s, @R3,
    Fi.fill_in(x0, rs, On.quick(), 15n, okI, iI, jI, gn0, gp0, g0, qs, ew0, N, f1, f3, f4, pn1, pn3, pn5, Cs, Nat.mul(1n+g, D), s, lag, l0, a0, b0, low0, n0,
      (%Equal.sym(Nat, Tk.owes(@LV0, gn0, gp0, a0, g0), Tk.owes(Tc.lev(@TICK, 0n), gn0, gp0, a0, g0), lev_ow(@CA, @SCA, x0, x1, x2, 0n, @LV0, gn0, gp0, a0, g0, th, {==})) : T.Le(_, gp0); ow0), ee0, wt0, kw0, iw0, dw0, wn0), e)

def belt_5(@C, @H, @SC, @XS, +th: {@TICK == @DONE : G.After}, +wt1: Nat, +kw1: Ta.K(rs, b1, low1, wt1), +iw1: Su.Item(N, qc, Cc, Cr.credit(l1, g1, qc, ew1), Nat.mul(1n+g, D), c, Li.count(b1), lag, wt1, 0n), +dw1: In.Dry(b1, low1, n1), +ee1: T.Le(Cr.credit(l1, g1, qc, ew1), Nat.mul(5n, qc)), +ow1: T.Le(Tk.owes(Tc.lev(@TICK, 1n), gn1, gp1, a1, g1), gp1), +wn1: Fe.Went(rs, wt1, Nat.add(M.ones(a1), l1), b1, low1, n1, x1), +e: {Tu.tally(@R3, Tu.Of{5n}) == Po.awake(Lo.nap(Fe.belt_of(x1))) : Nat}) -> M.Both(Be.In_b(Fe.belt_of(x1), rs, N, qc, Cc, @Z1, Nat.mul(1n+g, D), Nat.add(lag, N), c, Tu.tally(@R3, Tu.Of{5n})), T.Le(@Z1, Nat.mul(5n, qc))):
  (pn1, pn2) = pc
  (pn3, pn4) = pn2
  (pn5, pn6) = pn4
  (f1, f2) = fi1
  (f3, f4) = f2
  Tc.owed_5(x1, rs, N, qc, Cc, ew1, gn1, gp1, g1, a1, Nat.mul(1n+g, D), Nat.add(lag, N), c, @R3,
    Fi.fill_in(x1, rs, On.quick(), 15n, okI, iI, jI, gn1, gp1, g1, qc, ew1, N, f1, f3, f4, pn1, pn3, pn5, Cc, Nat.mul(1n+g, D), c, lag, l1, a1, b1, low1, n1,
      (%Equal.sym(Nat, Tk.owes(@LV1, gn1, gp1, a1, g1), Tk.owes(Tc.lev(@TICK, 1n), gn1, gp1, a1, g1), lev_ow(@CA, @SCA, x0, x1, x2, 1n, @LV1, gn1, gp1, a1, g1, th, {==})) : T.Le(_, gp1); ow1), ee1, wt1, kw1, iw1, dw1, wn1), e)

def belt_6(@C, @H, @SC, @XS, +th: {@TICK == @DONE : G.After}, +wt2: Nat, +kw2: Ta.K(rs, b2, low2, wt2), +iw2: Su.Item(N, qy, Cy, Cr.credit(l2, g2, qy, ew2), Nat.mul(1n+g, D), y, Li.count(b2), lag, wt2, 0n), +dw2: In.Dry(b2, low2, n2), +ee2: T.Le(Cr.credit(l2, g2, qy, ew2), Nat.mul(5n, qy)), +ow2: T.Le(Tk.owes(Tc.lev(@TICK, 2n), gn2, gp2, a2, g2), gp2), +wn2: Fe.Went(rs, wt2, Nat.add(M.ones(a2), l2), b2, low2, n2, x2), +e: {Tu.tally(@R3, Tu.Of{6n}) == Po.awake(Lo.nap(Fe.belt_of(x2))) : Nat}) -> M.Both(Be.In_b(Fe.belt_of(x2), rs, N, qy, Cy, @Z2, Nat.mul(1n+g, D), Nat.add(lag, N), y, Tu.tally(@R3, Tu.Of{6n})), T.Le(@Z2, Nat.mul(5n, qy))):
  (pn1, pn2) = py
  (pn3, pn4) = pn2
  (pn5, pn6) = pn4
  (f1, f2) = fi2
  (f3, f4) = f2
  Tc.owed_6(x2, rs, N, qy, Cy, ew2, gn2, gp2, g2, a2, Nat.mul(1n+g, D), Nat.add(lag, N), y, @R3,
    Fi.fill_in(x2, rs, On.quick(), 15n, okI, iI, jI, gn2, gp2, g2, qy, ew2, N, f1, f3, f4, pn1, pn3, pn5, Cy, Nat.mul(1n+g, D), y, lag, l2, a2, b2, low2, n2,
      (%Equal.sym(Nat, Tk.owes(@LV2, gn2, gp2, a2, g2), Tk.owes(Tc.lev(@TICK, 2n), gn2, gp2, a2, g2), lev_ow(@CA, @SCA, x0, x1, x2, 2n, @LV2, gn2, gp2, a2, g2, th, {==})) : T.Le(_, gp2); ow2), ee2, wt2, kw2, iw2, dw2, wn2), e)

@def HH0 = +h0: {G.fill(G.Feed{Some{4n}, Game.South{}, 8n, 0n, R.Rate{M.ones(a0), 0n}}, Sc.parts(tm, late, codes), @T, l0, Cu.work(@KT, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> rest, 0n)) == G.Fill{Nat.min(Fe.level_of(x0), 5n), Fe.count_of(x0), Cu.work(@KT, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> @R1, 0n)} : G.Fill}, +wn0: Fe.Went(rs, wt0, Nat.add(M.ones(a0), l0), b0, low0, n0, x0)
@def HH1 = +h1: {G.fill(G.Feed{Some{5n}, Game.South{}, 9n, 1n, R.Rate{M.ones(a1), 0n}}, Sc.parts(tm, late, codes), @T, l1, Cu.work(@KT, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> @R1, 0n)) == G.Fill{Nat.min(Fe.level_of(x1), 5n), Fe.count_of(x1), Cu.work(@KT, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> @R2, 0n)} : G.Fill}, +wn1: Fe.Went(rs, wt1, Nat.add(M.ones(a1), l1), b1, low1, n1, x1)
@def HH2 = +h2: {G.fill(G.Feed{Some{6n}, Game.West{}, 10n, 3n, R.Rate{M.ones(a2), 0n}}, Sc.parts(tm, late, codes), @T, l2, Cu.work(@KT, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, O, z0, z1, z3, Nil{}, 0n <> @R2, 0n)) == G.Fill{Nat.min(Fe.level_of(x2), 5n), Fe.count_of(x2), Cu.work(@KT, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), O, z0, z1, z3, Nil{}, 0n <> @R3, 0n)} : G.Fill}, +wn2: Fe.Went(rs, wt2, Nat.add(M.ones(a2), l2), b2, low2, n2, x2)
def fed(@C, @H, @SC, @XS, @IW, @HH0, @HH1, @HH2, fr: Tc.Free(O, ro, St.due(j, @F1)), @OQ, or: Or.Ord(Nil{}, rest, n0, n1, n2, Lo.nap(O)), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top)) -> @NX:
  +or3 = {Tc.ord_fed_6(x2, rs, wt2, Nat.add(M.ones(a2), l2), b2, low2, n2, @R2, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(O), wn2, Tc.ord_fed_5(x1, rs, wt1, Nat.add(M.ones(a1), l1), b1, low1, n1, @R1, Lo.nap(Fe.belt_of(x0)), n2, Lo.nap(O), wn1, Tc.ord_fed_4(x0, rs, wt0, Nat.add(M.ones(a0), l0), b0, low0, n0, rest, n1, n2, Lo.nap(O), wn0, or))) : Or.Ord(Nil{}, @R3, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), Lo.nap(O))}
  +th = {Tc.tick_is(@CA, @SCA, x0, x1, x2, h0, h1, h2) : {@TICK == @DONE : G.After}}
  pair3(@CA, @HA, @SCA, x0, x1, x2, th, fr, j7, wd, g90, lt, psi, or3, cold,
    belt_4(@CA, @HA, @SCA, x0, x1, x2, th, wt0, kw0, iw0, dw0, ee0, ow0, wn0, Tn.of_4(@R3, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), Lo.nap(O), or3)), belt_5(@CA, @HA, @SCA, x0, x1, x2, th, wt1, kw1, iw1, dw1, ee1, ow1, wn1, Tn.of_5(@R3, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), Lo.nap(O), or3)), belt_6(@CA, @HA, @SCA, x0, x1, x2, th, wt2, kw2, iw2, dw2, ee2, ow2, wn2, Tn.of_6(@R3, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), Lo.nap(O), or3)))

def feed_6(@C, @H, @SC, +x0: Fe.Fr, +x1: Fe.Fr, @IW, @HH0, @HH1, @LAST, gt: Tc.Got_6(tm, late, codes, @T, a2, @KT, Fe.belt_of(x0), Fe.belt_of(x1), O, z0, z1, z3, @R2, b2, low2, n2, l2, rs, wt2)) -> @NX:
  (+x2, r) = gt
  (+h2, wn2) = r
  fed(@CA, @HA, @SCA, x0, x1, x2, @IWA, h0, wn0, h1, wn1, h2, wn2, fr, j7, wd, g90, lt, psi,
    or, cold)

def feed_5(@C, @H, @SC, +x0: Fe.Fr, @IW, @HH0, @LAST, gt: Tc.Got_5(tm, late, codes, @T, a1, @KT, Fe.belt_of(x0), On.Bt{b2, low2, n2}, O, z0, z1, z3, @R1, b1, low1, n1, l1, rs, wt1)) -> @NX:
  (+x1, r) = gt
  (+h1, wn1) = r
  feed_6(@CA, @HA, @SCA, x0, x1, @IWA, h0, wn0, h1, wn1, @LASTA, Tc.got_6(tm, late, codes, @T, a2, @KT, Fe.belt_of(x0), Fe.belt_of(x1), O, z0, z1, z3, @R2, b2, low2, n2, l2, rs, wt2, okI, okN, kw2))

def feed_4(@C, @H, @SC, @IW, @LAST, gt: Tc.Got_4(tm, late, codes, @T, a0, @KT, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, rest, b0, low0, n0, l0, rs, wt0)) -> @NX:
  (+x0, r) = gt
  (+h0, wn0) = r
  feed_5(@CA, @HA, @SCA, x0, @IWA, h0, wn0, @LASTA, Tc.got_5(tm, late, codes, @T, a1, @KT, Fe.belt_of(x0), On.Bt{b2, low2, n2}, O, z0, z1, z3, @R1, b1, low1, n1, l1, rs, wt1, okI, okN, kw1))

# THE NEXT TICK, whatever arrives. ow: the supplies keep their guarantee.
def next_b(@C, @H, @SC, +ow0: T.Le(Tk.owes(Tc.lev(@TICK, 0n), gn0, gp0, a0, g0), gp0), +ow1: T.Le(Tk.owes(Tc.lev(@TICK, 1n), gn1, gp1, a1, g1), gp1), +ow2: T.Le(Tk.owes(Tc.lev(@TICK, 2n), gn2, gp2, a2, g2), gp2), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top), qu: Tc.Quiet(@U0, @CA, @F1, g0, g1, g2)) -> @NX:
  (s0, r1) = qu
  (+wt0, t0) = s0
  (+kw0, t0a) = t0
  (+iw0, dw0) = t0a
  (s1, r2) = r1
  (+wt1, t1) = s1
  (+kw1, t1a) = t1
  (+iw1, dw1) = t1a
  (s2, r3) = r2
  (+wt2, t2) = s2
  (+kw2, t2a) = t2
  (+iw2, dw2) = t2a
  (fr, r4) = r3
  (+j7, r5) = r4
  (wg, r6) = r5
  (+wd, g90) = wg
  (or, r7) = r6
  (+lt, r8) = r7
  (+psi, r9) = r8
  (+ee0, r10) = r9
  (+ee1, ee2) = r10
  feed_4(@CA, @HA, @SCA, @IWA, @LASTA, Tc.got_4(tm, late, codes, @T, a0, @KT, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, O, z0, z1, z3, rest, b0, low0, n0, l0, rs, wt0, okI, okN, kw0))

def next(u: Tc.Id, @C, @H, @AG, +clock: Nat, +warm: Bool, @GG, +ow0: T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, a0, a1, a2), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, a0, g0), gp0), +ow1: T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, a0, a1, a2), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, a1, g1), gp1), +ow2: T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, a0, a1, a2), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, a2, g2), gp2), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(Tc.lag_of(u), N), top), qu: Tc.Quiet(u, @CA, @F1, g0, g1, g2)) -> Tc.Next(@CA, a0, a1, a2, u, clock, warm, g0, g1, g2):
  match u:
    case Tc.Id{+s, +c, +k, +y, +p, +tn, On.Bt{+b0, +low0, +n0}, On.Bt{+b1, +low1, +n1}, On.Bt{+b2, +low2, +n2}, +O, +z0, +z1, +z3, +rest, +lag, +g, +j, +l0, +l1, +l2}:
      next_b(@CA, @HA, @SCA, ow0, ow1, ow2, cold, qu)
