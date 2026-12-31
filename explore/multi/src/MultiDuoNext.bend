import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruOne.bend as Cu
import ./MultiCruTick.bend as Ct
import ./MultiCruTurn.bend as Tn
import ./MultiDuoClock.bend as Dk
import ./MultiDuoFeed.bend as Fd
import ./MultiDuoFill.bend as Fi
import ./MultiDuoLoop.bend as Lc
import ./MultiDuoOne.bend as D
import ./MultiDuoOrder.bend as Or
import ./MultiDuoRounds.bend as Fe
import ./MultiDuoSteps.bend as Sc
import ./MultiDuoStockA.bend as St
import ./MultiDuoTick.bend as Tc
import ./MultiDuoTurnA.bend as Ta1
import ./MultiDuoTurnB.bend as Tb1
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiQuickUp.bend as Qu
import ./MultiTick.bend as Tk
import ./PressClock.bend as Ck
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# From the state before a tick to the one after it: the 6x4 with two crucibles.
# Written by explore/multi/gen_duo_next.py.
@def C = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat
@def CA = tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2
@def H = +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +al: Tc.All(N, D, V), +ps: Tc.Per(N, D, qs, Cs, top, 6n, 35n), +pc: Tc.Per(N, D, qc, Cc, top, 4n, 33n), +py: Tc.Per(N, D, qy, Cy, top, 1n, 30n), +fi0: Ct.Fits(N, qs, ew0, gn0, gp0), +fi1: Ct.Fits(N, qc, ew1, gn1, gp1), +fi2: Ct.Fits(N, qy, ew2, gn2, gp2)
@def HA = okI, okN, iI, jI, okO, iO, jO, up, al, ps, pc, py, fi0, fi1, fi2
@def TKU = G.tick(Tc.plant(tm, late, na, nb, nm, a0, a1, a2), Tc.state_of(u, clock, warm))
@def AG = +a0: Bool, +a1: Bool, +a2: Bool
@def GG = +g0: Nat, +g1: Nat, +g2: Nat
@def T = B.tick_of(B.later(clock), warm)
@def KT = Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}
@def R1 = M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)
@def R2 = M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest))
@def R3 = M.wake(Fe.woke(Fe.went(x2), n2), 10n, M.wake(Fe.woke(Fe.went(x1), n1), 9n, M.wake(Fe.woke(Fe.went(x0), n0), 8n, rest)))
@def SC = @AG, @GG, +clock: Nat, +warm: Bool, +s0: Nat, +c0: Nat, +k0: Nat, +y0: Nat, +p0: U32, +t0: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +y1: Nat, +p1: U32, +t1: Nat, +b6: Li.Pos, +low6: U32, +n6: Nat, +b7: Li.Pos, +low7: U32, +n7: Nat, +b0: Li.Pos, +low0: U32, +n0: Nat, +b1: Li.Pos, +low1: U32, +n1: Nat, +b2: Li.Pos, +low2: U32, +n2: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +ga: Nat, +ja: Nat, +ra: Nat, +gb: Nat, +jb: Nat, +rb: Nat, +l0: Nat, +l1: Nat, +l2: Nat
@def U0 = Tc.Id{s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, rest, lag, ga, ja, ra, gb, jb, rb, l0, l1, l2}
@def TICK = G.tick(Tc.plant(tm, late, na, nb, nm, a0, a1, a2), G.State{D.cells(@KT, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3), 0n <> (1n <> rest), [l0, l1, l2], clock, warm, False{}})
@def RUN = G.run(64n, D.parts(tm, late, na, nb), @T, D.work(@KT, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> @R3), 0n))
@def DONE = G.close(G.Pour{[Nat.min(Fe.level_of(x0), 5n), Nat.min(Fe.level_of(x1), 5n), Nat.min(Fe.level_of(x2), 5n)], @RUN}, B.later(clock), False{})
@def SCA = a0, a1, a2, g0, g1, g2, clock, warm, s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, b6, low6, n6, b7, low7, n7, b0, low0, n0, b1, low1, n1, b2, low2, n2, z0, z1, z3, rest, lag, ga, ja, ra, gb, jb, rb, l0, l1, l2
@def SCT = a0, a1, a2, g0, g1, g2, clock, warm, s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, b0, low0, n0, b1, low1, n1, b2, low2, n2, z0, z1, z3, rest, lag, ga, ja, ra, gb, jb, rb, l0, l1, l2
@def F1 = Ct.till(B.later(clock))
@def F2 = Ct.till(B.later(B.later(clock)))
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

def way_as(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat, +v: Nat, +e: {u == v : Nat}, w: Lc.Way(x, ro, R, u)) -> Lc.Way(x, ro, R, v):
  %e : Lc.Way(x, ro, R, _)
  w

def Hop2(+j: Nat, +f: Nat, +f2: Nat) -> Data:
  Sigma<&2, &2, Nat, i => M.Both(T.Le(A.pred(St.due(j, f)), St.due(i, f2)), T.Le(1n+St.due(i, f2), St.due(j, f)))>

def hop2(+j: Nat, +clock: Nat, +h1: T.Le(1n, St.due(j, @F1))) -> Hop2(j, @F1, @F2):
  %Equal.sym(Nat, @F2, Ct.e_on(@F1), Ct.till_on(B.later(clock))) : Hop2(j, @F1, _)
  Tc.hop(j, @F1, h1)

def psi_on(+x: Nat, +a: Nat, +d: Nat, +r: Nat, +h: T.Le(1n+a, d), +p: T.Le(Nat.add(x, d), 5n+r)) -> T.Le(Nat.add(x, a), 4n+r):
  @lin{{ x + a <= 4 + r ||| 1 + a <= d :: h ||| x + d <= 5 + r :: p }}

def cold_less(on: Bool, +l: Nat, +l2: Nat, +top: Nat, +h: T.Le(l2, l), +c: Tn.Cold(on, l, top)) -> Tn.Cold(on, l2, top):
  match on:
    case True{}:
      Unit{}
    case False{}:
      A.le_trans(l2, l, top, h, c)

def turned(ds: +List<Nat>, +acc: +List<Nat>) -> {List.reverse.go(&2, Nat, Lc.tail2(ds), acc) == 0n <> (1n <> List.reverse.go(&2, Nat, ds, acc)) : +List<Nat>}:
  match ds:
    case Nil{}:
      {==}
    case Con{+i, +more}:
      turned(more, Con{i, acc})

# The books: the ways out sell what the crucibles put on them.
def total(+k: Nat, +l: Nat, +h: Nat, +i: Nat, +h2: Nat, +i2: Nat, +sold: Nat, +e: {Nat.add(sold, Nat.add(h, i)) == Nat.add(h2, i2) : Nat}) -> T.Le(Nat.add(Nat.add(k, h2), Nat.add(l, i2)), Nat.add(sold, Nat.add(Nat.add(k, h), Nat.add(l, i)))):
  +m = {A.le_of_eq(Nat.add(h2, i2), Nat.add(sold, Nat.add(h, i)), Equal.sym(Nat, Nat.add(sold, Nat.add(h, i)), Nat.add(h2, i2), e)) : T.Le(Nat.add(h2, i2), Nat.add(sold, Nat.add(h, i)))}
  @lin{{ (k + h2) + (l + i2) <= sold + ((k + h) + (l + i)) ||| h2 + i2 <= sold + (h + i) :: m }}

def books(+l1: Nat, +l2: Nat, +l3: Nat, +x: Nat, +y: Nat, +V: Nat, +u: Nat, +v: Nat, +a: Nat, +b: Nat, +P: Nat, +R: Nat, +t: Nat, +m: T.Le(Nat.add(P, R), t),
  +ha: T.Le(Nat.add(l1, Nat.add(Nat.mul(x, V), u)), Nat.add(l2, Nat.add(a, Nat.mul(P, V)))), +hb: T.Le(Nat.add(l2, Nat.add(Nat.mul(y, V), v)), Nat.add(l3, Nat.add(b, Nat.mul(R, V))))) ->
    T.Le(Nat.add(l1, Nat.add(Nat.mul(Nat.add(x, y), V), Nat.add(u, v))), Nat.add(l3, Nat.add(Nat.add(a, b), Nat.mul(t, V)))):
  +e1 = {A.le_of_eq(Nat.mul(Nat.add(x, y), V), Nat.add(Nat.mul(x, V), Nat.mul(y, V)), A.add_mul(x, y, V)) : T.Le(Nat.mul(Nat.add(x, y), V), Nat.add(Nat.mul(x, V), Nat.mul(y, V)))}
  +e2 = {A.le_of_eq(Nat.add(Nat.mul(P, V), Nat.mul(R, V)), Nat.mul(Nat.add(P, R), V), Equal.sym(Nat, Nat.mul(Nat.add(P, R), V), Nat.add(Nat.mul(P, V), Nat.mul(R, V)), A.add_mul(P, R, V))) : T.Le(Nat.add(Nat.mul(P, V), Nat.mul(R, V)), Nat.mul(Nat.add(P, R), V))}
  +e3 = {A.mul_le_mul_r(Nat.add(P, R), t, V, m) : T.Le(Nat.mul(Nat.add(P, R), V), Nat.mul(t, V))}
  @lin{{ l1 + (s + (u + v)) <= l3 + ((a + b) + w) ||| l1 + (xv + u) <= l2 + (a + pv) :: ha ||| l2 + (yv + v) <= l3 + (b + rv) :: hb ||| s <= xv + yv :: e1 ||| pv + rv <= z :: e2 ||| z <= w :: e3
    ||| s := Nat.mul(Nat.add(x, y), V) ||| xv := Nat.mul(x, V) ||| yv := Nat.mul(y, V) ||| pv := Nat.mul(P, V) ||| rv := Nat.mul(R, V) ||| z := Nat.mul(Nat.add(P, R), V) ||| w := Nat.mul(t, V) }}

def quiet_as(+u: Tc.Id, @C, +f: Nat, @GG, +h0: Nat, +h1: Nat, +h2: Nat, +e0: {g0 == h0 : Nat}, +e1: {g1 == h1 : Nat}, +e2: {g2 == h2 : Nat}, y: Tc.Quiet(u, @CA, f, g0, g1, g2)) -> Tc.Quiet(u, @CA, f, h0, h1, h2):
  %e0 : Tc.Quiet(u, @CA, f, _, h1, h2)
  %e1 : Tc.Quiet(u, @CA, f, g0, _, h2)
  %e2 : Tc.Quiet(u, @CA, f, g0, g1, _)
  y

@def BACK = List.reverse.go(&2, Nat, ds, Nil{})
@def LV0 = Nat.min(Fe.level_of(x0), 5n)
@def LV1 = Nat.min(Fe.level_of(x1), 5n)
@def LV2 = Nat.min(Fe.level_of(x2), 5n)
@def ID4 = Tc.Id{s4, c4, k2, y4, p2, tn2, s5, c5, k3, y5, p3, tn3, O4, Q4, S4, C4, Y4, z04, z14, z34, @BACK, lag3, gg2, j4, r2, gg3, j5, r3, @LV0, @LV1, @LV2}
# What the tick leaves when the loop is over.
def closed(+s0: Nat, +c0: Nat, +k0: Nat, +y0: Nat, +p0: U32, +t0: Nat, +s1: Nat, +c1: Nat, +k1: Nat, +y1: Nat, +p1: U32, +t1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +lag: Nat, +ga: Nat, +ja: Nat, +ra: Nat, +gb: Nat, +jb: Nat, +rb: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +sold: Nat, +clock: Nat) ->
    {G.close(G.Pour{[l0, l1, l2], D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, S, C, Y, z0, z1, z3, Lc.tail2(ds), Nil{}, sold)}, clock, False{}) == G.After{Tc.state_of(Tc.Id{s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, O, Q, S, C, Y, z0, z1, z3, List.reverse.go(&2, Nat, ds, Nil{}), lag, ga, ja, ra, gb, jb, rb, l0, l1, l2}, clock, True{}), sold} : G.After}:
  %Equal.sym(+List<Nat>, List.reverse.go(&2, Nat, Lc.tail2(ds), Nil{}), 0n <> (1n <> List.reverse.go(&2, Nat, ds, Nil{})), turned(ds, Nil{})) :
    {G.After{G.State{D.cells(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, S, C, Y, z0, z1, z3), _, [l0, l1, l2], clock, True{}, False{}}, sold} == G.After{Tc.state_of(Tc.Id{s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, O, Q, S, C, Y, z0, z1, z3, List.reverse.go(&2, Nat, ds, Nil{}), lag, ga, ja, ra, gb, jb, rb, l0, l1, l2}, clock, True{}), sold} : G.After}
  {==}

def lev_ow(@C, @SC, @XS, +i: Nat, +l: Nat, +gn: Nat, +gp: Nat, +a: Bool, +g9: Nat, +th: {@TICK == @DONE : G.After}, +e: {S.nth_nat([@LV0, @LV1, @LV2], i) == l : Nat}) -> {Tk.owes(l, gn, gp, a, g9) == Tk.owes(Ct.lev(@TICK, i), gn, gp, a, g9) : Nat}:
  Equal.cong(Nat, Nat, m => Tk.owes(m, gn, gp, a, g9), l, Ct.lev(@TICK, i), Equal.sym(Nat, Ct.lev(@TICK, i), l, Equal.trans(Nat, Ct.lev(@TICK, i), S.nth_nat([@LV0, @LV1, @LV2], i), l, Tc.lev_is(@CA, @SCT, x0, x1, x2, i, th), e)))

@def PA = +s2: Nat, +c2: Nat, +k2: Nat, +y2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +rest2: +List<Nat>, +lag2: Nat, +gg2: Nat, +j2: Nat, +r2: Nat
@def PAA = s2, c2, k2, y2, p2, tn2, O2, rest2, lag2, gg2, j2, r2
@def PB = +s3: Nat, +c3: Nat, +k3: Nat, +y3: Nat, +p3: U32, +tn3: Nat, +Q3: On.Bt, +rest3: +List<Nat>, +lag3: Nat, +gg3: Nat, +j3: Nat, +r3: Nat
@def PBA = s3, c3, k3, y3, p3, tn3, Q3, rest3, lag3, gg3, j3, r3
@def FA = +wd2: M.Both(M.Both(Ck.Wound(tm, 1n+gg2, 0n, p2), Dk.Rest(tm, r2, p2)), T.Le(1n+gg2, 90n)), +psi2: T.Le(Nat.add(Nat.mul(k2, 10n), St.due(j2, @F1)), 5n+r2), +on2: T.Le(1n, St.due(j2, @F1)), +bk2: T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.mul(Nat.add(k0, Li.count(b6)), V), Nat.mul(1n+gg2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+ga, D), Nat.mul(Nat.add(k2, Lo.held(O2)), V))))
@def FAA = wd2, psi2, on2, bk2
@def FB = +wd3: M.Both(M.Both(Ck.Wound(tm, 1n+gg3, 0n, p3), Dk.Rest(tm, r3, p3)), T.Le(1n+gg3, 90n)), +psi3: T.Le(Nat.add(Nat.mul(k3, 10n), St.due(j3, @F1)), 5n+r3), +on3: T.Le(1n, St.due(j3, @F1)), +bk3: T.Le(Nat.add(lag2, Nat.add(Nat.mul(Nat.add(k1, Li.count(b7)), V), Nat.mul(1n+gg3, D))), Nat.add(lag3, Nat.add(Nat.mul(1n+gb, D), Nat.mul(Nat.add(k3, Lo.held(Q3)), V))))
@def FBA = wd3, psi3, on3, bk3
@def LCA = tm, late, na, nb, @T, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, Nat.add(Nat.mul(1n+gg2, D), Nat.mul(1n+gg3, D)), lag3, A.pred(St.due(j2, @F1)), A.pred(St.due(j3, @F1)), top, 15n, k2, p2, tn2, k3, p3, tn3, Nat.add(Lo.held(O2), Lo.held(Q3))
@def VIA = Sc.visit(tm, late, na, nb, @T, 0n, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 1n <> @R3, 0n))
@def AFA = D.work(Cu.Kt{s2, c2, k2, y2, p2, tn2}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O2, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, [0n], 1n <> rest2, 0n)
@def VIB = Sc.visit(tm, late, na, nb, @T, 1n, D.work(Cu.Kt{s2, c2, k2, y2, p2, tn2}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O2, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, [0n], rest2, 0n))
@def AFB = D.work(Cu.Kt{s2, c2, k2, y2, p2, tn2}, Cu.Kt{s3, c3, k3, y3, p3, tn3}, O2, Q3, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, [1n, 0n], rest3, 0n)
@def RN = G.run(62n, D.parts(tm, late, na, nb), @T, @AFB)
@def WV = D.work(Cu.Kt{s4, c4, k2, y4, p2, tn2}, Cu.Kt{s5, c5, k3, y5, p3, tn3}, O4, Q4, S4, C4, Y4, z04, z14, z34, Lc.tail2(ds), Nil{}, sold)
# After the loop: the state of the next tick.
def ends(v: Lc.St, @C, @SC, @XS, @TH, @PA, @FA, @PB, @FB, +lt: T.Le(lag3, top), hp: Hop2(j2, @F1, @F2), hq: Hop2(j3, @F1, @F2), +rn: {@RUN == @RN : G.Work}, +ye: {@RN == Lc.work_st(v, k2, p2, tn2, k3, p3, tn3) : G.Work}, +td: {Lc.todo_of(v) == Nil{} : +List<Nat>}, inv: Lc.Inv(v, @LCA)) -> @NX:
  match v:
    case Lc.St{+s4, +c4, +y4, +s5, +c5, +y5, +O4, +Q4, +S4, +C4, +Y4, +z04, +z14, +z34, +ds, Con{+i, +more}, +sold}:
      Empty.absurd(@NX, Tk.con_nil(i, more, td))
    case Lc.St{+s4, +c4, +y4, +s5, +c5, +y5, +O4, +Q4, +S4, +C4, +Y4, +z04, +z14, +z34, +ds, Nil{}, +sold}:
      (+j4, h1) = hp
      (+hd4, hu4) = h1
      (+j5, h2) = hq
      (+hd5, hu5) = h2
      (w6, r9) = inv
      (w7, r10) = r9
      (i8, r11) = r10
      (i9, r12) = r11
      (i10, r13) = r12
      (caps, r14) = r13
      (or, sm) = r14
      +eq = {Equal.trans(G.After, @TICK, G.close(G.Pour{[@LV0, @LV1, @LV2], @WV}, B.later(clock), False{}), G.After{Tc.state_of(@ID4, B.later(clock), True{}), sold},
        (%Equal.trans(G.Work, @RUN, @RN, @WV, rn, ye) : {@TICK == G.close(G.Pour{[@LV0, @LV1, @LV2], _}, B.later(clock), False{}) : G.After}; th),
        closed(s4, c4, k2, y4, p2, tn2, s5, c5, k3, y5, p3, tn3, O4, Q4, S4, C4, Y4, z04, z14, z34, ds, lag3, gg2, j4, r2, gg3, j5, r3, @LV0, @LV1, @LV2, sold, B.later(clock))) : {@TICK == G.After{Tc.state_of(@ID4, B.later(clock), True{}), sold} : G.After}}
      (@ID4, (sold, (eq,
        (quiet_as(@ID4, @CA, @F2, Tk.owes(@LV0, gn0, gp0, a0, g0), Tk.owes(@LV1, gn1, gp1, a1, g1), Tk.owes(@LV2, gn2, gp2, a2, g2), Tk.owes(Ct.lev(@TICK, 0n), gn0, gp0, a0, g0), Tk.owes(Ct.lev(@TICK, 1n), gn1, gp1, a1, g1), Tk.owes(Ct.lev(@TICK, 2n), gn2, gp2, a2, g2),
            lev_ow(@CA, @SCA, x0, x1, x2, 0n, @LV0, gn0, gp0, a0, g0, th, {==}), lev_ow(@CA, @SCA, x0, x1, x2, 1n, @LV1, gn1, gp1, a1, g1, th, {==}), lev_ow(@CA, @SCA, x0, x1, x2, 2n, @LV2, gn2, gp2, a2, g2, th, {==}),
            (i8, (i9, (i10, (caps, ((free_of(O4, ro, A.pred(St.due(j2, @F1)), St.due(j4, @F2), hd4, w6), free_of(Q4, ro, A.pred(St.due(j3, @F1)), St.due(j5, @F2), hd5, w7)), ((wd2, wd3), (Tc.ord_back(ds, Lo.nap(O4), Lo.nap(Q4), Lo.nap(S4), Lo.nap(C4), Lo.nap(Y4), or), (lt,
              ((psi_on(Nat.mul(k2, 10n), St.due(j4, @F2), St.due(j2, @F1), r2, hu4, psi2), psi_on(Nat.mul(k3, 10n), St.due(j5, @F2), St.due(j3, @F1), r3, hu5, psi3)), (e0, (e1, e2)))))))))))),
          books(Nat.add(lag, N), lag2, lag3, Nat.add(k0, Lo.held(On.Bt{b6, low6, n6})), Nat.add(k1, Lo.held(On.Bt{b7, low7, n7})), V, Nat.mul(1n+gg2, D), Nat.mul(1n+gg3, D), Nat.mul(1n+ga, D), Nat.mul(1n+gb, D), Nat.add(k2, Lo.held(O2)), Nat.add(k3, Lo.held(Q3)), Nat.add(sold, Nat.add(Nat.add(k2, Lo.held(O4)), Nat.add(k3, Lo.held(Q4)))),
            total(k2, k3, Lo.held(O4), Lo.held(Q4), Lo.held(O2), Lo.held(Q3), sold, sm), bk2, bk3)))))

def after_loop(@C, @SC, @XS, @TH, @PA, @FA, @PB, @FB, +lt: T.Le(lag3, top), +va: {@VIA == @AFA : G.Work}, +vb: {@VIB == @AFB : G.Work}, lo: Lc.End(62n, @LCA, Lc.St{s2, c2, y2, s3, c3, y3, O2, Q3, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, rest3, 0n})) -> @NX:
  (+v, r) = lo
  (+ye, r8) = r
  (inv, td) = r8
  ends(v, @CA, @SCA, x0, x1, x2, @THA, @PAA, @FAA, @PBA, @FBA, lt, hop2(j2, clock, on2), hop2(j3, clock, on3),
    Equal.trans(G.Work, @RUN, G.run(63n, D.parts(tm, late, na, nb), @T, @AFA), @RN, Equal.cong(G.Work, G.Work, w => G.run(63n, D.parts(tm, late, na, nb), @T, w), @VIA, @AFA, va), Equal.cong(G.Work, G.Work, w => G.run(62n, D.parts(tm, late, na, nb), @T, w), @VIB, @AFB, vb)), ye, td, inv)

# After B's turn.
def after_b(z: Tb1.Pr, @C, @H, @SC, @XS, @TH, @PA, @FA, +cap2: Lc.Three(s2, c2, y2), +way2: Lc.Way(O2, ro, A.pred(St.due(j2, @F1)), Tu.tally(rest2, Tu.Of{6n})), +or2: Or.Ord(Nil{}, rest2, Lo.nap(O2), n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2))), +va: {@VIA == @AFA : G.Work}, f: Tb1.Fine(z, tm, late, na, nb, @T, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, top, top, @F1, s1, c1, k1, y1, p1, t1, s2, c2, k2, y2, p2, tn2, O2, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), b7, low7, n7, z0, z1, z3, [0n], rest2, lag2, gb, jb, Nat.mul(1n+gg2, D), rb)) -> @NX:
  match z:
    case Tb1.Pr{+s3, +c3, +k3, +y3, +p3, +tn3, +Q3, +rest3, +lag3, +gg3, +j3, +r3}:
      (ps1, ps2) = ps
      (ps3, ps4) = ps2
      (+hsa, ps5) = ps4
      (+hsb, ps6) = ps5
      (+hsc, hsd) = ps6
      (pc1, pc2) = pc
      (pc3, pc4) = pc2
      (+hca, pc5) = pc4
      (+hcb, pc6) = pc5
      (+hcc, hcd) = pc6
      (py1, py2) = py
      (py3, py4) = py2
      (+hya, py5) = py4
      (+hyb, py6) = py5
      (+hyc, hyd) = py6
      (+vb, f1) = f
      (it, f2) = f1
      (i8, it2) = it
      (i9, i10) = it2
      (+cap3, f3) = f2
      (wy, f4) = f3
      (+way3, on3) = wy
      (+wd3, f5) = f4
      (+or3, f6) = f5
      (ll, f7) = f6
      (+la3, lb3) = ll
      (+psi3, bk3) = f7
      +w6 = {way_as(O2, ro, A.pred(St.due(j2, @F1)), Tu.tally(rest2, Tu.Of{6n}), Tu.tally(rest3, Tu.Of{6n}), Equal.trans(Nat, Tu.tally(rest2, Tu.Of{6n}), Po.awake(Lo.nap(O2)), Tu.tally(rest3, Tu.Of{6n}), Ta1.of_6(rest2, Lo.nap(O2), n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), or2),
        Equal.sym(Nat, Tu.tally(rest3, Tu.Of{6n}), Po.awake(Lo.nap(O2)), Ta1.of_6(rest3, Lo.nap(O2), Lo.nap(Q3), Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), or3))), way2) : Lc.Way(O2, ro, A.pred(St.due(j2, @F1)), Tu.tally(rest3, Tu.Of{6n}))}
      after_loop(@CA, @SCA, x0, x1, x2, @THA, @PAA, @FAA, @PBA, @FBA, la3, va, vb,
        Lc.loop(62n, @LCA, okI, iI, jI, okO, iO, jO, Tk.more_top(lag3, top, N, la3), e0, hsa, hsb, e1, hca, hcb, e2, hya, hyb, Lc.St{s2, c2, y2, s3, c3, y3, O2, Q3, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, rest3, 0n},
          (w6, (way3, (i8, (i9, (i10, ((cap2, cap3), (or3, {==}))))))), Tc.few_left(rest3, Lo.nap(O2), Lo.nap(Q3), Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), or3)))

def after_b.of(@C, @H, @SC, @XS, @TH, @PA, @FA, +cap2: Lc.Three(s2, c2, y2), +way2: Lc.Way(O2, ro, A.pred(St.due(j2, @F1)), Tu.tally(rest2, Tu.Of{6n})), +or2: Or.Ord(Nil{}, rest2, Lo.nap(O2), n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2))), +va: {@VIA == @AFA : G.Work}, tu: Tb1.Turn(tm, late, na, nb, @T, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, top, top, @F1, s1, c1, k1, y1, p1, t1, s2, c2, k2, y2, p2, tn2, O2, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), b7, low7, n7, z0, z1, z3, [0n], rest2, lag2, gb, jb, Nat.mul(1n+gg2, D), rb)) -> @NX:
  (z, f) = tu
  after_b(z, @CA, @HA, @SCA, x0, x1, x2, @THA, @PAA, @FAA, cap2, way2, or2, va, f)

def less_hl(+l: Nat, +top: Nat, +D: Nat, +h: T.Le(l, Nat.add(top, D))) -> T.Le(l, Nat.add(D, top)):
  @lin{{ l <= D + top ||| l <= top + D :: h }}

def first_hl(+l: Nat, +N: Nat, +top: Nat, +D: Nat, +h: T.Le(l, top), +hN: T.Le(N, Nat.mul(2n, D))) -> T.Le(Nat.add(l, N), Nat.add(D, Nat.add(top, D))):
  @lin{{ l + N <= D + (top + D) ||| l <= top :: h ||| N <= 2*D :: hN }}

def nineties(+tm: M.Timing, +g: Nat, +r: Nat, +p: U32, +D: Nat, +w: M.Both(M.Both(Ck.Wound(tm, 1n+g, 0n, p), Dk.Rest(tm, r, p)), T.Le(1n+g, 90n))) -> T.Le(Nat.mul(1n+g, D), Nat.mul(90n, D)):
  (w1, g90) = w
  A.mul_le_mul_r(1n+g, 90n, D, g90)

# What a crucible brings to its turn.
@def QB = +cap1: Lc.Three(s1, c1, y1), +fq: Tc.Free(On.Bt{b7, low7, n7}, ro, St.due(jb, @F1)), +wdb: M.Both(M.Both(Ck.Wound(tm, 1n+gb, 0n, p1), Dk.Rest(tm, rb, p1)), T.Le(1n+gb, 90n)), +psb: T.Le(Nat.add(Nat.mul(k1, 10n), St.due(jb, @F1)), 4n+rb)
@def QBA = cap1, fq, wdb, psb
@def QA = +cap0: Lc.Three(s0, c0, y0), +fo: Tc.Free(On.Bt{b6, low6, n6}, ro, St.due(ja, @F1)), +wda: M.Both(M.Both(Ck.Wound(tm, 1n+ga, 0n, p0), Dk.Rest(tm, ra, p0)), T.Le(1n+ga, 90n)), +psa: T.Le(Nat.add(Nat.mul(k0, 10n), St.due(ja, @F1)), 4n+ra)
@def QAA = cap0, fo, wda, psa
@def COLD = +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top)
# After A's turn it is B's.
def after_a(z: Ta1.Pr, @C, @H, @SC, @XS, @TH, @QB, @COLD, f: Ta1.Fine(z, tm, late, na, nb, @T, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, top, Nat.add(top, D), @F1, s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), b6, low6, n6, z0, z1, z3, Nil{}, @R3, Nat.add(lag, N), ga, ja, Nat.mul(1n+gb, D), ra)) -> @NX:
  match z:
    case Ta1.Pr{+s2, +c2, +k2, +y2, +p2, +tn2, +O2, +rest2, +lag2, +gg2, +j2, +r2}:
      (+hN, v1) = al
      (ps1, ps2) = ps
      (ps3, ps4) = ps2
      (+hsa, ps5) = ps4
      (+hsb, ps6) = ps5
      (+hsc, hsd) = ps6
      (pc1, pc2) = pc
      (pc3, pc4) = pc2
      (+hca, pc5) = pc4
      (+hcb, pc6) = pc5
      (+hcc, hcd) = pc6
      (py1, py2) = py
      (py3, py4) = py2
      (+hya, py5) = py4
      (+hyb, py6) = py5
      (+hyc, hyd) = py6
      (+kq, dq) = fq
      (wdb1, g90) = wdb
      (+wb, rb1) = wdb1
      (+va, f1) = f
      (it, f2) = f1
      (i8, it2) = it
      (i9, i10) = it2
      (+cap2, f3) = f2
      (wy, f4) = f3
      (+way2, on2) = wy
      (+wd2, f5) = f4
      (+or2, f6) = f5
      (ll, f7) = f6
      (+la2, lb2) = ll
      (+psi2, bk2) = f7
      after_b.of(@CA, @HA, @SCA, x0, x1, x2, @THA, @PAA, @FAA, cap2, way2, or2, va,
        Tb1.turn(tm, late, na, nb, @T, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, top, top, @F1, okO, iO, jO, up, v1, e0, e1, e2, hsc, hcc, hyc, hsd, hcd, hyd, A.le_refl(top), Ct.till_fire(clock, warm), s1, c1, k1, y1, p1, t1, s2, c2, k2, y2, p2, tn2, O2, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), b7, low7, n7, z0, z1, z3, [0n], rest2, lag2, gb, jb, Nat.mul(1n+gg2, D), rb,
          i8, i9, i10, cap1, kq, dq, wb, rb1, g90, or2, less_hl(lag2, top, D, la2), psb, cap2, nineties(tm, gg2, r2, p2, D, wd2), cold_less(Tn.power(late, @T), Nat.add(lag, N), lag2, top, lb2, cold)))

def after_a.of(@C, @H, @SC, @XS, @TH, @QB, @COLD, tu: Ta1.Turn(tm, late, na, nb, @T, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, top, Nat.add(top, D), @F1, s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), b6, low6, n6, z0, z1, z3, Nil{}, @R3, Nat.add(lag, N), ga, ja, Nat.mul(1n+gb, D), ra)) -> @NX:
  (z, f) = tu
  after_a(z, @CA, @HA, @SCA, x0, x1, x2, @THA, @QBA, cold, f)

# A's turn after the feeds.
def turn_a(@C, @H, @SC, @XS, @TH, @QA, @QB, +lt: T.Le(lag, top), +or: Or.Ord(Nil{}, @R3, n6, n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2))), +i8: Be.In_b(Fe.belt_of(x0), rs, N, qs, Cs, @Z0, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(s0, s1), Tu.tally(@R3, Tu.Of{8n})), +i9: Be.In_b(Fe.belt_of(x1), rs, N, qc, Cc, @Z1, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(c0, c1), Tu.tally(@R3, Tu.Of{9n})), +i10: Be.In_b(Fe.belt_of(x2), rs, N, qy, Cy, @Z2, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(y0, y1), Tu.tally(@R3, Tu.Of{10n})), @COLD) -> @NX:
  (+hN, v1) = al
  (ps1, ps2) = ps
  (ps3, ps4) = ps2
  (+hsa, ps5) = ps4
  (+hsb, ps6) = ps5
  (+hsc, hsd) = ps6
  (pc1, pc2) = pc
  (pc3, pc4) = pc2
  (+hca, pc5) = pc4
  (+hcb, pc6) = pc5
  (+hcc, hcd) = pc6
  (py1, py2) = py
  (py3, py4) = py2
  (+hya, py5) = py4
  (+hyb, py6) = py5
  (+hyc, hyd) = py6
  (+ko, dr) = fo
  (wda1, g90) = wda
  (+wa, ra1) = wda1
  after_a.of(@CA, @HA, @SCA, x0, x1, x2, @THA, @QBA, cold,
    Ta1.turn(tm, late, na, nb, @T, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, top, Nat.add(top, D), @F1, okO, iO, jO, up, v1, e0, e1, e2, hsc, hcc, hyc, hsd, hcd, hyd, @lin{{ top <= top + D }}, Ct.till_fire(clock, warm), s0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), b6, low6, n6, z0, z1, z3, Nil{}, @R3, Nat.add(lag, N), ga, ja, Nat.mul(1n+gb, D), ra,
      i8, i9, i10, cap0, ko, dr, wa, ra1, g90, or, first_hl(lag, N, top, D, lt, hN), psa, cap1, nineties(tm, gb, rb, p1, D, wdb), cold))

@def IW = +wt0: Nat, +kw0: Ta.K(rs, b0, low0, wt0), +iw0: Su.Item(N, qs, Cs, Cr.credit(l0, g0, qs, ew0), Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(s0, s1), Li.count(b0), lag, wt0, 0n), +dw0: In.Dry(b0, low0, n0), +ee0: T.Le(Cr.credit(l0, g0, qs, ew0), Nat.mul(5n, qs)), +ow0: T.Le(Tk.owes(Ct.lev(@TICK, 0n), gn0, gp0, a0, g0), gp0), +wt1: Nat, +kw1: Ta.K(rs, b1, low1, wt1), +iw1: Su.Item(N, qc, Cc, Cr.credit(l1, g1, qc, ew1), Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(c0, c1), Li.count(b1), lag, wt1, 0n), +dw1: In.Dry(b1, low1, n1), +ee1: T.Le(Cr.credit(l1, g1, qc, ew1), Nat.mul(5n, qc)), +ow1: T.Le(Tk.owes(Ct.lev(@TICK, 1n), gn1, gp1, a1, g1), gp1), +wt2: Nat, +kw2: Ta.K(rs, b2, low2, wt2), +iw2: Su.Item(N, qy, Cy, Cr.credit(l2, g2, qy, ew2), Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(y0, y1), Li.count(b2), lag, wt2, 0n), +dw2: In.Dry(b2, low2, n2), +ee2: T.Le(Cr.credit(l2, g2, qy, ew2), Nat.mul(5n, qy)), +ow2: T.Le(Tk.owes(Ct.lev(@TICK, 2n), gn2, gp2, a2, g2), gp2)
@def IWA = wt0, kw0, iw0, dw0, ee0, ow0, wt1, kw1, iw1, dw1, ee1, ow1, wt2, kw2, iw2, dw2, ee2, ow2
@def LAST = @QA, @QB, +lt: T.Le(lag, top), +or: Or.Ord(Nil{}, rest, n6, n7, n0, n1, n2), @COLD
@def LASTA = @QAA, @QBA, lt, or, cold
def pair3(@C, @H, @SC, @XS, +th: {@TICK == @DONE : G.After}, @QA, @QB, +lt: T.Le(lag, top), +or: Or.Ord(Nil{}, @R3, n6, n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2))), @COLD,
  b8x: M.Both(Be.In_b(Fe.belt_of(x0), rs, N, qs, Cs, @Z0, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(s0, s1), Tu.tally(@R3, Tu.Of{8n})), T.Le(@Z0, Nat.mul(5n, qs))), b9x: M.Both(Be.In_b(Fe.belt_of(x1), rs, N, qc, Cc, @Z1, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(c0, c1), Tu.tally(@R3, Tu.Of{9n})), T.Le(@Z1, Nat.mul(5n, qc))), b10x: M.Both(Be.In_b(Fe.belt_of(x2), rs, N, qy, Cy, @Z2, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(y0, y1), Tu.tally(@R3, Tu.Of{10n})), T.Le(@Z2, Nat.mul(5n, qy)))) -> @NX:
  (+i8, e0) = b8x
  (+i9, e1) = b9x
  (+i10, e2) = b10x
  turn_a(@CA, @HA, @SCA, x0, x1, x2, th, e0, e1, e2, @QAA, @QBA, lt, or, i8, i9, i10, cold)

# One belt after its feed.
def belt_8(@C, @H, @SC, @XS, +th: {@TICK == @DONE : G.After}, +wt0: Nat, +kw0: Ta.K(rs, b0, low0, wt0), +iw0: Su.Item(N, qs, Cs, Cr.credit(l0, g0, qs, ew0), Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(s0, s1), Li.count(b0), lag, wt0, 0n), +dw0: In.Dry(b0, low0, n0), +ee0: T.Le(Cr.credit(l0, g0, qs, ew0), Nat.mul(5n, qs)), +ow0: T.Le(Tk.owes(Ct.lev(@TICK, 0n), gn0, gp0, a0, g0), gp0), +wn0: Fe.Went(rs, wt0, Nat.add(M.ones(a0), l0), b0, low0, n0, x0), +e: {Tu.tally(@R3, Tu.Of{8n}) == Po.awake(Lo.nap(Fe.belt_of(x0))) : Nat}) -> M.Both(Be.In_b(Fe.belt_of(x0), rs, N, qs, Cs, @Z0, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(s0, s1), Tu.tally(@R3, Tu.Of{8n})), T.Le(@Z0, Nat.mul(5n, qs))):
  (+pn1, pn2) = ps
  (+pn3, pn4) = pn2
  (+pn5, pn6) = pn4
  (+f1, f2) = fi0
  (+f3, f4) = f2
  Tc.owed_8(x0, rs, N, qs, Cs, ew0, gn0, gp0, g0, a0, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(s0, s1), @R3,
    Fi.fill_in(x0, rs, On.quick(), 15n, okI, iI, jI, gn0, gp0, g0, qs, ew0, N, f1, f3, f4, pn1, pn3, pn5, Cs, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(s0, s1), lag, l0, a0, b0, low0, n0,
      (%Equal.sym(Nat, Tk.owes(@LV0, gn0, gp0, a0, g0), Tk.owes(Ct.lev(@TICK, 0n), gn0, gp0, a0, g0), lev_ow(@CA, @SCA, x0, x1, x2, 0n, @LV0, gn0, gp0, a0, g0, th, {==})) : T.Le(_, gp0); ow0), ee0, wt0, kw0, iw0, dw0, wn0), e)

def belt_9(@C, @H, @SC, @XS, +th: {@TICK == @DONE : G.After}, +wt1: Nat, +kw1: Ta.K(rs, b1, low1, wt1), +iw1: Su.Item(N, qc, Cc, Cr.credit(l1, g1, qc, ew1), Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(c0, c1), Li.count(b1), lag, wt1, 0n), +dw1: In.Dry(b1, low1, n1), +ee1: T.Le(Cr.credit(l1, g1, qc, ew1), Nat.mul(5n, qc)), +ow1: T.Le(Tk.owes(Ct.lev(@TICK, 1n), gn1, gp1, a1, g1), gp1), +wn1: Fe.Went(rs, wt1, Nat.add(M.ones(a1), l1), b1, low1, n1, x1), +e: {Tu.tally(@R3, Tu.Of{9n}) == Po.awake(Lo.nap(Fe.belt_of(x1))) : Nat}) -> M.Both(Be.In_b(Fe.belt_of(x1), rs, N, qc, Cc, @Z1, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(c0, c1), Tu.tally(@R3, Tu.Of{9n})), T.Le(@Z1, Nat.mul(5n, qc))):
  (+pn1, pn2) = pc
  (+pn3, pn4) = pn2
  (+pn5, pn6) = pn4
  (+f1, f2) = fi1
  (+f3, f4) = f2
  Tc.owed_9(x1, rs, N, qc, Cc, ew1, gn1, gp1, g1, a1, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(c0, c1), @R3,
    Fi.fill_in(x1, rs, On.quick(), 15n, okI, iI, jI, gn1, gp1, g1, qc, ew1, N, f1, f3, f4, pn1, pn3, pn5, Cc, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(c0, c1), lag, l1, a1, b1, low1, n1,
      (%Equal.sym(Nat, Tk.owes(@LV1, gn1, gp1, a1, g1), Tk.owes(Ct.lev(@TICK, 1n), gn1, gp1, a1, g1), lev_ow(@CA, @SCA, x0, x1, x2, 1n, @LV1, gn1, gp1, a1, g1, th, {==})) : T.Le(_, gp1); ow1), ee1, wt1, kw1, iw1, dw1, wn1), e)

def belt_10(@C, @H, @SC, @XS, +th: {@TICK == @DONE : G.After}, +wt2: Nat, +kw2: Ta.K(rs, b2, low2, wt2), +iw2: Su.Item(N, qy, Cy, Cr.credit(l2, g2, qy, ew2), Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(y0, y1), Li.count(b2), lag, wt2, 0n), +dw2: In.Dry(b2, low2, n2), +ee2: T.Le(Cr.credit(l2, g2, qy, ew2), Nat.mul(5n, qy)), +ow2: T.Le(Tk.owes(Ct.lev(@TICK, 2n), gn2, gp2, a2, g2), gp2), +wn2: Fe.Went(rs, wt2, Nat.add(M.ones(a2), l2), b2, low2, n2, x2), +e: {Tu.tally(@R3, Tu.Of{10n}) == Po.awake(Lo.nap(Fe.belt_of(x2))) : Nat}) -> M.Both(Be.In_b(Fe.belt_of(x2), rs, N, qy, Cy, @Z2, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(y0, y1), Tu.tally(@R3, Tu.Of{10n})), T.Le(@Z2, Nat.mul(5n, qy))):
  (+pn1, pn2) = py
  (+pn3, pn4) = pn2
  (+pn5, pn6) = pn4
  (+f1, f2) = fi2
  (+f3, f4) = f2
  Tc.owed_10(x2, rs, N, qy, Cy, ew2, gn2, gp2, g2, a2, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(lag, N), Nat.add(y0, y1), @R3,
    Fi.fill_in(x2, rs, On.quick(), 15n, okI, iI, jI, gn2, gp2, g2, qy, ew2, N, f1, f3, f4, pn1, pn3, pn5, Cy, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), Nat.add(y0, y1), lag, l2, a2, b2, low2, n2,
      (%Equal.sym(Nat, Tk.owes(@LV2, gn2, gp2, a2, g2), Tk.owes(Ct.lev(@TICK, 2n), gn2, gp2, a2, g2), lev_ow(@CA, @SCA, x0, x1, x2, 2n, @LV2, gn2, gp2, a2, g2, th, {==})) : T.Le(_, gp2); ow2), ee2, wt2, kw2, iw2, dw2, wn2), e)

@def HH0 = +h0: {G.fill(G.Feed{Some{8n}, Game.South{}, 11n, 0n, R.Rate{M.ones(a0), 0n}}, D.parts(tm, late, na, nb), @T, l0, D.work(@KT, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> rest), 0n)) == G.Fill{Nat.min(Fe.level_of(x0), 5n), Fe.count_of(x0), D.work(@KT, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> @R1), 0n)} : G.Fill}, +wn0: Fe.Went(rs, wt0, Nat.add(M.ones(a0), l0), b0, low0, n0, x0)
@def HH1 = +h1: {G.fill(G.Feed{Some{9n}, Game.North{}, 12n, 1n, R.Rate{M.ones(a1), 0n}}, D.parts(tm, late, na, nb), @T, l1, D.work(@KT, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, Fe.belt_of(x0), On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> @R1), 0n)) == G.Fill{Nat.min(Fe.level_of(x1), 5n), Fe.count_of(x1), D.work(@KT, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> @R2), 0n)} : G.Fill}, +wn1: Fe.Went(rs, wt1, Nat.add(M.ones(a1), l1), b1, low1, n1, x1)
@def HH2 = +h2: {G.fill(G.Feed{Some{10n}, Game.North{}, 13n, 3n, R.Rate{M.ones(a2), 0n}}, D.parts(tm, late, na, nb), @T, l2, D.work(@KT, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b2, low2, n2}, z0, z1, z3, Nil{}, 0n <> (1n <> @R2), 0n)) == G.Fill{Nat.min(Fe.level_of(x2), 5n), Fe.count_of(x2), D.work(@KT, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, Fe.belt_of(x0), Fe.belt_of(x1), Fe.belt_of(x2), z0, z1, z3, Nil{}, 0n <> (1n <> @R3), 0n)} : G.Fill}, +wn2: Fe.Went(rs, wt2, Nat.add(M.ones(a2), l2), b2, low2, n2, x2)
def fed(@C, @H, @SC, @XS, @IW, @HH0, @HH1, @HH2, @LAST) -> @NX:
  +or3 = {Tc.ord_fed_10(x2, rs, wt2, Nat.add(M.ones(a2), l2), b2, low2, n2, @R2, n6, n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), wn2, Tc.ord_fed_9(x1, rs, wt1, Nat.add(M.ones(a1), l1), b1, low1, n1, @R1, n6, n7, Lo.nap(Fe.belt_of(x0)), n2, wn1, Tc.ord_fed_8(x0, rs, wt0, Nat.add(M.ones(a0), l0), b0, low0, n0, rest, n6, n7, n1, n2, wn0, or))) : Or.Ord(Nil{}, @R3, n6, n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)))}
  +th = {Tc.tick_is(@CA, @SCT, x0, x1, x2, h0, h1, h2) : {@TICK == @DONE : G.After}}
  pair3(@CA, @HA, @SCA, x0, x1, x2, th, @QAA, @QBA, lt, or3, cold,
    belt_8(@CA, @HA, @SCA, x0, x1, x2, th, wt0, kw0, iw0, dw0, ee0, ow0, wn0, Ta1.of_8(@R3, n6, n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), or3)), belt_9(@CA, @HA, @SCA, x0, x1, x2, th, wt1, kw1, iw1, dw1, ee1, ow1, wn1, Ta1.of_9(@R3, n6, n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), or3)), belt_10(@CA, @HA, @SCA, x0, x1, x2, th, wt2, kw2, iw2, dw2, ee2, ow2, wn2, Ta1.of_10(@R3, n6, n7, Lo.nap(Fe.belt_of(x0)), Lo.nap(Fe.belt_of(x1)), Lo.nap(Fe.belt_of(x2)), or3)))

def feed_10(@C, @H, @SC, +x0: Fe.Fr, +x1: Fe.Fr, @IW, @HH0, @HH1, @LAST, gt: Tc.Got_10(tm, late, na, nb, @T, a2, @KT, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, z0, z1, z3, @R2, b2, low2, n2, l2, rs, wt2)) -> @NX:
  (+x2, r) = gt
  (+h2, wn2) = r
  fed(@CA, @HA, @SCA, x0, x1, x2, @IWA, h0, wn0, h1, wn1, h2, wn2, @LASTA)

def feed_9(@C, @H, @SC, +x0: Fe.Fr, @IW, @HH0, @LAST, gt: Tc.Got_9(tm, late, na, nb, @T, a1, @KT, Fe.belt_of(x0), On.Bt{b2, low2, n2}, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, z0, z1, z3, @R1, b1, low1, n1, l1, rs, wt1)) -> @NX:
  (+x1, r) = gt
  (+h1, wn1) = r
  feed_10(@CA, @HA, @SCA, x0, x1, @IWA, h0, wn0, h1, wn1, @LASTA, Tc.got_10(tm, late, na, nb, @T, a2, @KT, Fe.belt_of(x0), Fe.belt_of(x1), On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, z0, z1, z3, @R2, b2, low2, n2, l2, rs, wt2, okI, okN, kw2))

def feed_8(@C, @H, @SC, @IW, @LAST, gt: Tc.Got_8(tm, late, na, nb, @T, a0, @KT, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, z0, z1, z3, rest, b0, low0, n0, l0, rs, wt0)) -> @NX:
  (+x0, r) = gt
  (+h0, wn0) = r
  feed_9(@CA, @HA, @SCA, x0, @IWA, h0, wn0, @LASTA, Tc.got_9(tm, late, na, nb, @T, a1, @KT, Fe.belt_of(x0), On.Bt{b2, low2, n2}, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, z0, z1, z3, @R1, b1, low1, n1, l1, rs, wt1, okI, okN, kw1))

# THE NEXT TICK, whatever arrives. ow: the supplies keep their guarantee.
def next_b(@C, @H, @SC, +ow0: T.Le(Tk.owes(Ct.lev(@TICK, 0n), gn0, gp0, a0, g0), gp0), +ow1: T.Le(Tk.owes(Ct.lev(@TICK, 1n), gn1, gp1, a1, g1), gp1), +ow2: T.Le(Tk.owes(Ct.lev(@TICK, 2n), gn2, gp2, a2, g2), gp2), @COLD, qu: Tc.Quiet(@U0, @CA, @F1, g0, g1, g2)) -> @NX:
  (x0s, qq0) = qu
  (+wt0, x0t) = x0s
  (+kw0, x0u) = x0t
  (+iw0, dw0) = x0u
  (x1s, qq1) = qq0
  (+wt1, x1t) = x1s
  (+kw1, x1u) = x1t
  (+iw1, dw1) = x1u
  (x2s, qq2) = qq1
  (+wt2, x2t) = x2s
  (+kw2, x2u) = x2t
  (+iw2, dw2) = x2u
  (cps, q4) = qq2
  (+cap0, cap1) = cps
  (frs, q5) = q4
  (+fo, fq) = frs
  (wds, q6) = q5
  (+wda, wdb) = wds
  (+or, q7) = q6
  (+lt, q8) = q7
  (pss, q9) = q8
  (+psa, psb) = pss
  (+ee0, q10) = q9
  (+ee1, ee2) = q10
  feed_8(@CA, @HA, @SCA, @IWA, @LASTA, Tc.got_8(tm, late, na, nb, @T, a0, @KT, On.Bt{b1, low1, n1}, On.Bt{b2, low2, n2}, On.Bt{b6, low6, n6}, On.Bt{b7, low7, n7}, z0, z1, z3, rest, b0, low0, n0, l0, rs, wt0, okI, okN, kw0))

def next(u: Tc.Id, @C, @H, @AG, +clock: Nat, +warm: Bool, @GG, +ow0: T.Le(Tk.owes(Ct.lev(@TKU, 0n), gn0, gp0, a0, g0), gp0), +ow1: T.Le(Tk.owes(Ct.lev(@TKU, 1n), gn1, gp1, a1, g1), gp1), +ow2: T.Le(Tk.owes(Ct.lev(@TKU, 2n), gn2, gp2, a2, g2), gp2), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(Tc.lag_of(u), N), top), qu: Tc.Quiet(u, @CA, @F1, g0, g1, g2)) -> Tc.Next(@CA, a0, a1, a2, u, clock, warm, g0, g1, g2):
  match u:
    case Tc.Id{+s0, +c0, +k0, +y0, +p0, +t0, +s1, +c1, +k1, +y1, +p1, +t1, On.Bt{+b6, +low6, +n6}, On.Bt{+b7, +low7, +n7}, On.Bt{+b0, +low0, +n0}, On.Bt{+b1, +low1, +n1}, On.Bt{+b2, +low2, +n2}, +z0, +z1, +z3, +rest, +lag, +ga, +ja, +ra, +gb, +jb, +rb, +l0, +l1, +l2}:
      next_b(@CA, @HA, @SCA, ow0, ow1, ow2, cold, qu)
