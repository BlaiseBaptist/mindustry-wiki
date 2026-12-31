import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiCruBelt.bend as Be
import ./MultiDuoFill.bend as Fi
import ./MultiDuoRounds.bend as Fe
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiPairFeed.bend as Fd
import ./MultiPairLoop.bend as Lc
import ./MultiPairOne.bend as D
import ./MultiPairOrder.bend as Or
import ./MultiPairSteps.bend as Sd
import ./MultiPairTick.bend as Tc
import ./MultiPairTurnA.bend as Ta1
import ./MultiPairTurnB.bend as Tb1
import ./MultiPress.bend as Pr
import ./MultiRows.bend as Ro
import ./MultiTick.bend as Tk
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# From the state before a tick to the one after it: the 6x4 with two multi-presses.
# Written by explore/multi/gen_pair_tick.py.

@def C = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat
@def CA = tm, late, na, nb, nm, rs, ro, N, D, q, V, top, ew, gn, gp
@def H = +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +nu: Tc.Nums(N, D, q, V, top)
@def HA = okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, nu
@def ID = a0: Nat, p0: U32, t0: Nat, a1: Nat, p1: U32, t1: Nat, O: On.Bt, Q: On.Bt, C: On.Bt, z: Nat, rest: +List<Nat>, lag: Nat, ca: Nat, ra: Nat, cb: Nat, rb: Nat, level: Nat
@def IDA = a0, p0, t0, a1, p1, t1, O, Q, C, z, rest, lag, ca, ra, cb, rb, level
@def SC = +came: Bool, +g: Nat, +clock: Nat, +warm: Bool, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +O: On.Bt, +Q: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +z: Nat, +rest: +List<Nat>, +lag: Nat, +ca: Nat, +ra: Nat, +cb: Nat, +rb: Nat, +level: Nat
@def SCA = came, g, clock, warm, a0, p0, t0, a1, p1, t1, O, Q, b, low, n, z, rest, lag, ca, ra, cb, rb, level
@def T = B.tick_of(B.later(clock), warm)
@def KT = D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}
@def PT = D.parts(tm, late, na, nb)
@def LV = Nat.min(Fe.level_of(x), 5n)
@def R1 = M.wake(Fe.woke(Fe.went(x), n), 6n, rest)
@def U0 = Tc.Id{a0, p0, t0, a1, p1, t1, O, Q, On.Bt{b, low, n}, z, rest, lag, ca, ra, cb, rb, level}
@def TICK = G.tick(Tc.plant(tm, late, na, nb, nm, came), G.State{D.cells(@KT, O, Q, On.Bt{b, low, n}, z), 0n <> (1n <> rest), [level], clock, warm, False{}})
@def WF = D.work(@KT, O, Q, Fe.belt_of(x), z, Nil{}, 0n <> (1n <> @R1), 0n)
@def RUN = G.run(40n, @PT, @T, @WF)
@def DONE = G.close(G.Pour{[@LV], @RUN}, B.later(clock), False{})
@def E0 = Cr.credit(level, g, q, ew)
@def OW = Tk.owes(Tk.lev(@TICK), gn, gp, came, g)
@def ZZ = Cr.credit(@LV, Tk.owes(@LV, gn, gp, came, g), q, ew)
@def WT = Nat.add(Nat.mul(1n+ca, D), Nat.mul(1n+cb, D))
@def NX = Tc.Next(@CA, came, @U0, clock, warm, g)
@def TH = +x: Fe.Fr, +th: {@TICK == @DONE : G.After}, +e5: T.Le(@ZZ, Nat.mul(5n, q))
@def THA = x, th, e5
@def BACK = List.reverse.go(&2, Nat, ds, Nil{})
@def ID4 = Tc.Id{a4, p2, t2, a5, p3, t3, O4, Q4, C4, z4, @BACK, lag3, c2, r2, c3, r3, @LV}
@def PA = +a2: Nat, +p2: U32, +t2: Nat, +O2: On.Bt, +rest2: +List<Nat>, +lag2: Nat, +c2: Nat, +r2: Nat
@def PAA = a2, p2, t2, O2, rest2, lag2, c2, r2
@def PB = +a3: Nat, +p3: U32, +t3: Nat, +Q3: On.Bt, +rest3: +List<Nat>, +lag3: Nat, +c3: Nat, +r3: Nat
@def PBA = a3, p3, t3, Q3, rest3, lag3, c3, r3
@def FA = +wd2: M.Both(Ck.Wound(tm, 1n+c2, r2, p2), T.Le(1n+c2, 30n)), +bk2: T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.mul(Lo.held(O), V), Nat.mul(1n+c2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+ca, D), Nat.mul(Lo.held(O2), V))))
@def FAA = wd2, bk2
@def FB = +wd3: M.Both(Ck.Wound(tm, 1n+c3, r3, p3), T.Le(1n+c3, 30n)), +bk3: T.Le(Nat.add(lag2, Nat.add(Nat.mul(Lo.held(Q), V), Nat.mul(1n+c3, D))), Nat.add(lag3, Nat.add(Nat.mul(1n+cb, D), Nat.mul(Lo.held(Q3), V))))
@def FBA = wd3, bk3
@def LCA = tm, late, na, nb, @T, rs, ro, N, q, 0n, @ZZ, Nat.add(Nat.mul(1n+c2, D), Nat.mul(1n+c3, D)), lag3, r2, r3, top, 15n, p2, t2, p3, t3, Nat.add(Lo.held(O2), Lo.held(Q3))
@def VIA = Sd.visit(tm, late, na, nb, @T, 0n, D.work(@KT, O, Q, Fe.belt_of(x), z, Nil{}, 1n <> @R1, 0n))
@def AFA = D.work(D.Kt{a2, p2, t2}, D.Kt{a1, p1, t1}, O2, Q, Fe.belt_of(x), z, [0n], 1n <> rest2, 0n)
@def VIB = Sd.visit(tm, late, na, nb, @T, 1n, D.work(D.Kt{a2, p2, t2}, D.Kt{a1, p1, t1}, O2, Q, Fe.belt_of(x), z, [0n], rest2, 0n))
@def AFB = D.work(D.Kt{a2, p2, t2}, D.Kt{a3, p3, t3}, O2, Q3, Fe.belt_of(x), z, [1n, 0n], rest3, 0n)
@def RN = G.run(38n, @PT, @T, @AFB)
@def WV = D.work(D.Kt{a4, p2, t2}, D.Kt{a5, p3, t3}, O4, Q4, C4, z4, Lc.tail2(ds), Nil{}, sold)

def turned(ds: +List<Nat>, +acc: +List<Nat>) -> {List.reverse.go(&2, Nat, Lc.tail2(ds), acc) == 0n <> (1n <> List.reverse.go(&2, Nat, ds, acc)) : +List<Nat>}:
  match ds:
    case Nil{}:
      {==}
    case Con{+i, +more}:
      turned(more, Con{i, acc})

def books(+l1: Nat, +l2: Nat, +l3: Nat, +x: Nat, +y: Nat, +V: Nat, +u: Nat, +v: Nat, +a: Nat, +b: Nat, +P: Nat, +R: Nat, +t: Nat, +m: T.Le(Nat.add(P, R), t),
  +ha: T.Le(Nat.add(l1, Nat.add(Nat.mul(x, V), u)), Nat.add(l2, Nat.add(a, Nat.mul(P, V)))), +hb: T.Le(Nat.add(l2, Nat.add(Nat.mul(y, V), v)), Nat.add(l3, Nat.add(b, Nat.mul(R, V))))) ->
    T.Le(Nat.add(l1, Nat.add(Nat.mul(Nat.add(x, y), V), Nat.add(u, v))), Nat.add(l3, Nat.add(Nat.add(a, b), Nat.mul(t, V)))):
  +e1 = {A.le_of_eq(Nat.mul(Nat.add(x, y), V), Nat.add(Nat.mul(x, V), Nat.mul(y, V)), A.add_mul(x, y, V)) : T.Le(Nat.mul(Nat.add(x, y), V), Nat.add(Nat.mul(x, V), Nat.mul(y, V)))}
  +e2 = {A.le_of_eq(Nat.add(Nat.mul(P, V), Nat.mul(R, V)), Nat.mul(Nat.add(P, R), V), Equal.sym(Nat, Nat.mul(Nat.add(P, R), V), Nat.add(Nat.mul(P, V), Nat.mul(R, V)), A.add_mul(P, R, V))) : T.Le(Nat.add(Nat.mul(P, V), Nat.mul(R, V)), Nat.mul(Nat.add(P, R), V))}
  +e3 = {A.mul_le_mul_r(Nat.add(P, R), t, V, m) : T.Le(Nat.mul(Nat.add(P, R), V), Nat.mul(t, V))}
  @lin{{ l1 + (s + (u + v)) <= l3 + ((a + b) + w) ||| l1 + (xv + u) <= l2 + (a + pv) :: ha ||| l2 + (yv + v) <= l3 + (b + rv) :: hb ||| s <= xv + yv :: e1 ||| pv + rv <= z :: e2 ||| z <= w :: e3
    ||| s := Nat.mul(Nat.add(x, y), V) ||| xv := Nat.mul(x, V) ||| yv := Nat.mul(y, V) ||| pv := Nat.mul(P, V) ||| rv := Nat.mul(R, V) ||| z := Nat.mul(Nat.add(P, R), V) ||| w := Nat.mul(t, V) }}

def quiet_as(+u: Tc.Id, @C, +g: Nat, +h: Nat, +e: {g == h : Nat}, y: Tc.Quiet(u, @CA, g)) -> Tc.Quiet(u, @CA, h):
  %e : Tc.Quiet(u, @CA, _)
  y

def out_as(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat, +v: Nat, +e: {u == v : Nat}, i: Ou.Out_b(x, ro, R, u)) -> Ou.Out_b(x, ro, R, v):
  %e : Ou.Out_b(x, ro, R, _)
  i

def sum_le(+a: Nat, +b: Nat, +e: {a == b : Nat}) -> T.Le(b, a):
  A.le_of_eq(b, a, Equal.sym(Nat, a, b, e))

# What the tick leaves when the loop is over.
def closed(+a4: Nat, +p2: U32, +t2: Nat, +a5: Nat, +p3: U32, +t3: Nat, +O4: On.Bt, +Q4: On.Bt, +C4: On.Bt, +z4: Nat, +ds: +List<Nat>, +lag3: Nat, +c2: Nat, +r2: Nat, +c3: Nat, +r3: Nat, +lv: Nat, +sold: Nat, +clock: Nat) ->
    {G.close(G.Pour{[lv], @WV}, clock, False{}) == G.After{Tc.state_of(Tc.Id{a4, p2, t2, a5, p3, t3, O4, Q4, C4, z4, @BACK, lag3, c2, r2, c3, r3, lv}, clock, True{}), sold} : G.After}:
  %Equal.sym(+List<Nat>, List.reverse.go(&2, Nat, Lc.tail2(ds), Nil{}), 0n <> (1n <> @BACK), turned(ds, Nil{})) :
    {G.After{G.State{D.cells(D.Kt{a4, p2, t2}, D.Kt{a5, p3, t3}, O4, Q4, C4, z4), _, [lv], clock, True{}, False{}}, sold} == G.After{Tc.state_of(Tc.Id{a4, p2, t2, a5, p3, t3, O4, Q4, C4, z4, @BACK, lag3, c2, r2, c3, r3, lv}, clock, True{}), sold} : G.After}
  {==}

# After the loop: the state of the next tick.
def ends(v: Lc.St, @C, @SC, @TH, @PA, @FA, @PB, @FB, +lt: T.Le(lag3, top), +rn: {@RUN == @RN : G.Work}, +ye: {@RN == Lc.work_st(v, p2, t2, p3, t3) : G.Work}, +td: {Lc.todo_of(v) == Nil{} : +List<Nat>}, inv: Lc.Inv(v, @LCA)) -> @NX:
  match v:
    case Lc.St{+a4, +a5, +O4, +Q4, +C4, +z4, +ds, Con{+i, +more}, +sold}:
      Empty.absurd(@NX, Tk.con_nil(i, more, td))
    case Lc.St{+a4, +a5, +O4, +Q4, +C4, +z4, +ds, Nil{}, +sold}:
      (w4, r9) = inv
      (w5, r10) = r9
      (i6, r11) = r10
      (caps, r12) = r11
      (or, sm) = r12
      +eq = {Equal.trans(G.After, @TICK, G.close(G.Pour{[@LV], @WV}, B.later(clock), False{}), G.After{Tc.state_of(@ID4, B.later(clock), True{}), sold},
        (%Equal.trans(G.Work, @RUN, @RN, @WV, rn, ye) : {@TICK == G.close(G.Pour{[@LV], _}, B.later(clock), False{}) : G.After}; th),
        closed(a4, p2, t2, a5, p3, t3, O4, Q4, C4, z4, ds, lag3, c2, r2, c3, r3, @LV, sold, B.later(clock))) : {@TICK == G.After{Tc.state_of(@ID4, B.later(clock), True{}), sold} : G.After}}
      (@ID4, (sold, (eq,
        (quiet_as(@ID4, @CA, Tk.owes(@LV, gn, gp, came, g), @OW, Equal.cong(Nat, Nat, m => Tk.owes(m, gn, gp, came, g), @LV, Tk.lev(@TICK), Equal.sym(Nat, Tk.lev(@TICK), @LV, Tc.lev_is(@CA, @SCA, x, th))),
            (i6, (caps, ((w4, w5), ((wd2, wd3), (Tc.ord_back(ds, Lo.nap(O4), Lo.nap(Q4), Lo.nap(C4), or), (lt, e5))))))),
          books(Nat.add(lag, N), lag2, lag3, Lo.held(O), Lo.held(Q), V, Nat.mul(1n+c2, D), Nat.mul(1n+c3, D), Nat.mul(1n+ca, D), Nat.mul(1n+cb, D), Lo.held(O2), Lo.held(Q3), Nat.add(sold, Nat.add(Lo.held(O4), Lo.held(Q4))),
            sum_le(Nat.add(sold, Nat.add(Lo.held(O4), Lo.held(Q4))), Nat.add(Lo.held(O2), Lo.held(Q3)), sm), bk2, bk3)))))

def after_loop(@C, @SC, @TH, @PA, @FA, @PB, @FB, +lt: T.Le(lag3, top), +va: {@VIA == @AFA : G.Work}, +vb: {@VIB == @AFB : G.Work}, lo: Lc.End(38n, @LCA, Lc.St{a2, a3, O2, Q3, Fe.belt_of(x), z, Nil{}, rest3, 0n})) -> @NX:
  (+v, r) = lo
  (+ye, r8) = r
  (inv, td) = r8
  ends(v, @CA, @SCA, @THA, @PAA, @FAA, @PBA, @FBA, lt,
    Equal.trans(G.Work, @RUN, G.run(39n, @PT, @T, @AFA), @RN, Equal.cong(G.Work, G.Work, w => G.run(39n, @PT, @T, w), @VIA, @AFA, va), Equal.cong(G.Work, G.Work, w => G.run(38n, @PT, @T, w), @VIB, @AFB, vb)), ye, td, inv)

# After B's turn.
@def OR2 = Or.Ord(Nil{}, rest2, Lo.nap(O2), Lo.nap(Q), Lo.nap(Fe.belt_of(x)))
def after_b(v: Tb1.Nw, @C, @H, @SC, @TH, @PA, @FA, +cap2: T.Le(a2, 20n), +way2: Ou.Out_b(O2, ro, r2, Tu.tally(rest2, Tu.Of{4n})), +or2: @OR2, +va: {@VIA == @AFA : G.Work}, f: Tb1.Fine(v, tm, late, na, nb, @T, rs, ro, N, D, q, V, 0n, @ZZ, top, top, a1, p1, t1, a2, p2, t2, O2, Fe.belt_of(x), Q, z, [0n], rest2, lag2, Nat.mul(1n+c2, D), cb, rb)) -> @NX:
  match v:
    case Tb1.Nw{+a3, +p3, +t3, +Q3, +rest3, +lag3, +c3, +r3}:
      (+n1, u1) = nu
      (+n2, u2) = u1
      (+n3, u3) = u2
      (+n4, u4) = u3
      (+n5, u5) = u4
      (+n6, u6) = u5
      (+n7, n8) = u6
      (+v3, f1) = f
      (+i3, f2) = f1
      (+o3, f3) = f2
      (+w3, f4) = f3
      (cc, f5) = f4
      (+c303, aa) = cc
      (+or3, f6) = f5
      (ll, bk3) = f6
      (+la3, lb3) = ll
      +a203 = {aa : T.Le(a3, 20n)}
      +w4 = {out_as(O2, ro, r2, Tu.tally(rest2, Tu.Of{4n}), Tu.tally(rest3, Tu.Of{4n}), Equal.trans(Nat, Tu.tally(rest2, Tu.Of{4n}), Po.awake(Lo.nap(O2)), Tu.tally(rest3, Tu.Of{4n}), Or.of_4(Nil{}, rest2, Lo.nap(O2), Lo.nap(Q), Lo.nap(Fe.belt_of(x)), {==}, or2),
        Equal.sym(Nat, Tu.tally(rest3, Tu.Of{4n}), Po.awake(Lo.nap(O2)), Or.of_4(Nil{}, rest3, Lo.nap(O2), Lo.nap(Q3), Lo.nap(Fe.belt_of(x)), {==}, or3))), way2) : Ou.Out_b(O2, ro, r2, Tu.tally(rest3, Tu.Of{4n}))}
      after_loop(@CA, @SCA, @THA, @PAA, @FAA, @PBA, (w3, c303), bk3, la3, va, v3,
        Lc.loop(38n, @LCA, okI, iI, jI, okO, iO, jO, Tk.more_top(lag3, top, N, la3), e5, n4, n5, Lc.St{a2, a3, O2, Q3, Fe.belt_of(x), z, Nil{}, rest3, 0n},
          (w4, (o3, (i3, ((cap2, a203), (or3, {==}))))), Tc.few_left(rest3, Lo.nap(O2), Lo.nap(Q3), Lo.nap(Fe.belt_of(x)), or3)))

def after_b.of(@C, @H, @SC, @TH, @PA, @FA, +cap2: T.Le(a2, 20n), +way2: Ou.Out_b(O2, ro, r2, Tu.tally(rest2, Tu.Of{4n})), +or2: @OR2, +va: {@VIA == @AFA : G.Work}, tu: Tb1.Turn(tm, late, na, nb, @T, rs, ro, N, D, q, V, 0n, @ZZ, top, top, a1, p1, t1, a2, p2, t2, O2, Fe.belt_of(x), Q, z, [0n], rest2, lag2, Nat.mul(1n+c2, D), cb, rb)) -> @NX:
  (v, f) = tu
  after_b(v, @CA, @HA, @SCA, @THA, @PAA, @FAA, cap2, way2, or2, va, f)

def cold_less(on: Bool, +l: Nat, +l2: Nat, +top: Nat, +h: T.Le(l2, l), +c: Pr.Cold(on, l, top)) -> Pr.Cold(on, l2, top):
  match on:
    case True{}:
      Unit{}
    case False{}:
      A.le_trans(l2, l, top, h, c)

# What press B brings to its turn.
@def QB = +cap1: T.Le(a1, 20n), +oq: Ou.Out_b(Q, ro, rb, 0n), +wb: Ck.Wound(tm, 1n+cb, rb, p1), +cb30: T.Le(1n+cb, 30n)
@def QBA = cap1, oq, wb, cb30
@def COLD = +cold: Pr.Cold(Pr.power(late, @T), Nat.add(lag, N), top)
# After A's turn it is B's.
def after_a(v: Ta1.Nw, @C, @H, @SC, @TH, @QB, @COLD, f: Ta1.Fine(v, tm, late, na, nb, @T, rs, ro, N, D, q, V, 0n, @ZZ, top, Nat.add(top, D), a0, p0, t0, a1, p1, t1, Q, Fe.belt_of(x), O, z, Nil{}, @R1, Nat.add(lag, N), Nat.mul(1n+cb, D), ca, ra)) -> @NX:
  match v:
    case Ta1.Nw{+a2, +p2, +t2, +O2, +rest2, +lag2, +c2, +r2}:
      (+n1, u1) = nu
      (+n2, u2) = u1
      (+n3, u3) = u2
      (+n4, u4) = u3
      (+n5, u5) = u4
      (+n6, u6) = u5
      (+n7, n8) = u6
      (+v2, f1) = f
      (+i2, f2) = f1
      (+o2, f3) = f2
      (+w2, f4) = f3
      (cc, f5) = f4
      (+c302, aa) = cc
      (+or2, f6) = f5
      (ll, bk2) = f6
      (+la2, lb2) = ll
      +a202 = {aa : T.Le(a2, 20n)}
      after_b.of(@CA, @HA, @SCA, @THA, @PAA, (w2, c302), bk2, a202, o2, or2, v2,
        Tb1.press(tm, late, na, nb, @T, rs, ro, N, D, q, V, 0n, @ZZ, top, top, okO, iO, jO, e5, n6, n7, n8, A.le_refl(top), a1, p1, t1, a2, p2, t2, O2, Fe.belt_of(x), Q, z, [0n], rest2, lag2, Nat.mul(1n+c2, D), cb, rb,
          i2, oq, wb, cb30, cap1, or2, @lin{{ lag2 <= D + top ||| lag2 <= top + D :: la2 }}, a202, A.mul_le_mul_r(1n+c2, 30n, D, c302), cold_less(Pr.power(late, @T), Nat.add(lag, N), lag2, top, lb2, cold)))

def after_a.of(@C, @H, @SC, @TH, @QB, @COLD, tu: Ta1.Turn(tm, late, na, nb, @T, rs, ro, N, D, q, V, 0n, @ZZ, top, Nat.add(top, D), a0, p0, t0, a1, p1, t1, Q, Fe.belt_of(x), O, z, Nil{}, @R1, Nat.add(lag, N), Nat.mul(1n+cb, D), ca, ra)) -> @NX:
  (v, f) = tu
  after_a(v, @CA, @HA, @SCA, @THA, @QBA, cold, f)

# A's turn after the feed.
@def QA = +cap0: T.Le(a0, 20n), +oo: Ou.Out_b(O, ro, ra, 0n), +wa: Ck.Wound(tm, 1n+ca, ra, p0), +ca30: T.Le(1n+ca, 30n)
@def QAA = cap0, oo, wa, ca30
@def LAST = @QA, @QB, +lt: T.Le(lag, top), @COLD
@def LASTA = @QAA, @QBA, lt, cold
def turn_a(@C, @H, @SC, @TH, @LAST, +or: Or.Ord(Nil{}, @R1, Lo.nap(O), Lo.nap(Q), Lo.nap(Fe.belt_of(x))), +i: Be.In_b(Fe.belt_of(x), rs, N, q, 0n, @ZZ, @WT, Nat.add(lag, N), Nat.add(a0, a1), Tu.tally(@R1, Tu.Of{6n}))) -> @NX:
  (+n1, u1) = nu
  (+n2, u2) = u1
  (+n3, u3) = u2
  (+n4, u4) = u3
  (+n5, u5) = u4
  (+n6, u6) = u5
  (+n7, n8) = u6
  after_a.of(@CA, @HA, @SCA, @THA, @QBA, cold,
    Ta1.press(tm, late, na, nb, @T, rs, ro, N, D, q, V, 0n, @ZZ, top, Nat.add(top, D), okO, iO, jO, e5, n6, n7, n8, A.le_add_r(top, D), a0, p0, t0, a1, p1, t1, Q, Fe.belt_of(x), O, z, Nil{}, @R1, Nat.add(lag, N), Nat.mul(1n+cb, D), ca, ra,
      i, oo, wa, ca30, cap0, or, @lin{{ lag + N <= D + (top + D) ||| lag <= top :: lt ||| N <= 2 * D :: n1 }}, cap1, A.mul_le_mul_r(1n+cb, 30n, D, cb30), cold))

def turn_a.of(@C, @H, @SC, +x: Fe.Fr, +th: {@TICK == @DONE : G.After}, @LAST, +or: Or.Ord(Nil{}, @R1, Lo.nap(O), Lo.nap(Q), Lo.nap(Fe.belt_of(x))), i: M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, 0n, @ZZ, @WT, Nat.add(lag, N), Nat.add(a0, a1), Tu.tally(@R1, Tu.Of{6n})), T.Le(@ZZ, Nat.mul(5n, q)))) -> @NX:
  (i1, e5) = i
  turn_a(@CA, @HA, @SCA, @THA, @LASTA, or, i1)

# ---- The feed ----

@def IW = +ow: T.Le(@OW, gp), +ee: T.Le(@E0, Nat.mul(5n, q)), +wt: Nat, +kw: Ta.K(rs, b, low, wt), +iw: Su.Item(N, q, 0n, @E0, @WT, Nat.add(a0, a1), Li.count(b), lag, wt, 0n), +dw: In.Dry(b, low, n)
@def IWA = ow, ee, wt, kw, iw, dw
def fed(@C, @H, @SC, +x: Fe.Fr, +th: {@TICK == @DONE : G.After}, @LAST, +or: Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(Q), n), @IW, +wn: Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x)) -> @NX:
  (+n1, u1) = nu
  (+n2, u2) = u1
  (+n3, u3) = u2
  (+n4, u4) = u3
  (+n5, u5) = u4
  (+n6, u6) = u5
  (+n7, n8) = u6
  +or2 = {Tc.ord_fed(x, rs, wt, Nat.add(M.ones(came), level), b, low, n, rest, Lo.nap(O), Lo.nap(Q), wn, or) : Or.Ord(Nil{}, @R1, Lo.nap(O), Lo.nap(Q), Lo.nap(Fe.belt_of(x)))}
  +ow2 = {(%Tc.lev_is(@CA, @SCA, x, th) : T.Le(Tk.owes(_, gn, gp, came, g), gp); ow) : T.Le(Tk.owes(@LV, gn, gp, came, g), gp)}
  turn_a.of(@CA, @HA, @SCA, x, th, @LASTA, or2,
    Tc.owed(x, rs, N, q, ew, gn, gp, g, came, @WT, Nat.add(lag, N), Nat.add(a0, a1), @R1,
      Fi.fill_in(x, rs, On.quick(), 15n, okI, iI, jI, gn, gp, g, q, ew, N, fq, fg, fn, n2, n3, n4, 0n, @WT, Nat.add(a0, a1), lag, level, came, b, low, n, ow2, ee, wt, kw, iw, dw, wn), Or.of_6(Nil{}, @R1, Lo.nap(O), Lo.nap(Q), Lo.nap(Fe.belt_of(x)), {==}, or2)))

def poured(@C, @H, @SC, @LAST, +or: Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(Q), n), @IW, fr: Fd.End_6(6n, tm, late, na, nb, @T, @KT, O, Q, z, Nil{}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)) -> @NX:
  (+x, r) = fr
  (+h, wn) = r
  fed(@CA, @HA, @SCA, x, Tc.tick_is(@CA, @SCA, x, h), @LASTA, or, @IWA, wn)

# THE NEXT TICK, whatever arrives. ow: the supply keeps its guarantee.
def next_b(@C, @H, @SC, +ow: T.Le(@OW, gp), @COLD, qu: Tc.Quiet(@U0, @CA, g)) -> @NX:
  (i, q1) = qu
  (+wt, i1) = i
  (+kw, i2) = i1
  (+iw, dw) = i2
  (cps, q2) = q1
  (+cap0, cap1) = cps
  (ws, q3) = q2
  (+oo, oq) = ws
  (wds, q4) = q3
  (wd0, wd1) = wds
  (+wa, ca30) = wd0
  (+wb, cb30) = wd1
  (+or, q5) = q4
  (+lt, ee) = q5
  poured(@CA, @HA, @SCA, @LASTA, or, @IWA,
    Fd.rounds_6.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, na, nb, @T, @KT, O, Q, z, Nil{}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {==}))

def next(u: Tc.Id, @C, @H, +came: Bool, +clock: Nat, +warm: Bool, +g: Nat, +ow: T.Le(Tk.owes(Tk.lev(G.tick(Tc.plant(tm, late, na, nb, nm, came), Tc.state_of(u, clock, warm))), gn, gp, came, g), gp), +cold: Pr.Cold(Pr.power(late, @T), Nat.add(Tc.lag_of(u), N), top), qu: Tc.Quiet(u, @CA, g)) -> Tc.Next(@CA, came, u, clock, warm, g):
  match u:
    case Tc.Id{+a0, +p0, +t0, +a1, +p1, +t1, +O, +Q, On.Bt{+b, +low, +n}, +z, +rest, +lag, +ca, +ra, +cb, +rb, +level}:
      next_b(@CA, @HA, @SCA, ow, cold, qu)
