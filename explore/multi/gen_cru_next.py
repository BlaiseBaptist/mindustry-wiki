#!/usr/bin/env python3
"""Writes src/MultiCruNext.bend: from the state before a tick to the one after it (3x4 with one crucible)."""
import os, re
H = os.path.dirname(os.path.abspath(__file__))
exec(open(f'{H}/gen_cru_tick.py').read())
defs = [l for l in open(f'{H}/src/MultiCruTick.bend').read().split('\n') if l.startswith('@def ')]
MINE = 'till e_on till_on till_fire till_four Hop hop Per All Fits Id state_of lag_of left_of out_of Free Quiet plant lev Books Next few_left ord_back tick_is lev_is Got_4 Got_5 Got_6 got_4 got_5 got_6 owed_4 owed_5 owed_6 ord_fed_4 ord_fed_5 ord_fed_6'.split()
def q(t):
    for m in MINE: t = re.sub(rf'(?<![\w.]){m}(?=[({{])', f'Tc.{m}', t)
    return re.sub(r'(?<=[: ])Id(?=[,)])', 'Tc.Id', t)
imp = o[0][:o[0].index('# A whole tick')].replace('import ./MultiTick.bend as Tk\n', 'import ./MultiCruTick.bend as Tc\nimport ./MultiTick.bend as Tk\n')
o = [imp + '''# From the state before a tick to the one after it: the 3x4 with one crucible.
# Written by explore/multi/gen_cru_next.py.
''' + '\n'.join(defs)]
ZZ = lambda i, v: f'Cr.credit({LV(i)}, Tk.owes({LV(i)}, gn{i}, gp{i}, a{i}, g{i}), q{v}, ew{i})'
XS = '+x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr'
o.append('@def F1 = Tc.till(B.later(clock))\n@def F2 = Tc.till(B.later(B.later(clock)))\n@def NX = Next(@CA, a0, a1, a2, @U0, clock, warm, g0, g1, g2)\n' + ''.join(f'@def Z{i} = {ZZ(i, v)}\n' for k, (v, i, *_ ) in F.items())
 + f'@def XS = {XS}\n@def TH = +th: {{@TICK == @DONE : G.After}}, ' + three(lambda k, v, i, *_: f'+e{i}: T.Le(@Z{i}, Nat.mul(5n, q{v}))') + '\n@def THA = th, e0, e1, e2\n')
o.append('''def free_of(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +d: Nat, +h: T.Le(R, d), w: Lc.Way(x, ro, R, 0n)) -> Free(x, ro, d):
  match x:
    case On.Bt{+b, +low, +n}:
      (k, dr) = w
      (Ta.k_more(ro, b, low, Nat.add(R, 0n), d, k, @lin{{ R + 0 <= d ||| R <= d :: h }}), dr)

def Hop2(+j: Nat, +f: Nat, +f2: Nat) -> Data:
  Sigma<&2, &2, Nat, i => M.Both(T.Le(i, 7n), M.Both(T.Le(A.pred(St.due(j, f)), St.due(i, f2)), T.Le(1n+St.due(i, f2), St.due(j, f))))>

def hop2(+j: Nat, +clock: Nat, +h1: T.Le(1n, St.due(j, @F1)), +j7: T.Le(j, 7n)) -> Hop2(j, @F1, @F2):
  %Equal.sym(Nat, @F2, e_on(@F1), till_on(B.later(clock))) : Hop2(j, @F1, _)
  hop(j, @F1, h1, j7)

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
''')
IDN = 's3, c3, k2, y3, p2, tn2, S3, C3, Y3, O3, z03, z13, z33, @BACK, lag2, gg, j3, @LV0, @LV1, @LV2'
o.append(f'@def BACK = {BK}\n' + ''.join(f'@def LV{i} = {LV(i)}\n' for i in range(3)) + f'''@def ID3 = Tc.Id{{{IDN}}}
# What the tick leaves when the loop is over.
def closed({SCP.replace('+rest: +List<Nat>', '+ds: +List<Nat>')}, +sold: Nat, +clock: Nat) ->
    {{G.close(G.Pour{{[l0, l1, l2], Cu.work({KT}, S, C, Y, O, z0, z1, z3, Lo.tail(ds), Nil{{}}, sold)}}, clock, False{{}}) == G.After{{state_of({idv(rest=BK)}, clock, True{{}}), sold}} : G.After}}:
  %Equal.sym(+List<Nat>, List.reverse.go(&2, Nat, Lo.tail(ds), Nil{{}}), 0n <> {BK}, Tk.turned(ds, Nil{{}})) :
    {{G.After{{G.State{{Cu.cells({KT}, S, C, Y, O, z0, z1, z3), _, [l0, l1, l2], clock, True{{}}, False{{}}}}, sold}} == G.After{{state_of({idv(rest=BK)}, clock, True{{}}), sold}} : G.After}}
  {{==}}

def quiet_as(+u: Tc.Id, @C, +f: Nat, @GG, +h0: Nat, +h1: Nat, +h2: Nat, +e0: {{g0 == h0 : Nat}}, +e1: {{g1 == h1 : Nat}}, +e2: {{g2 == h2 : Nat}}, y: Quiet(u, @CA, f, g0, g1, g2)) -> Quiet(u, @CA, f, h0, h1, h2):
  %e0 : Quiet(u, @CA, f, _, h1, h2)
  %e1 : Quiet(u, @CA, f, g0, _, h2)
  %e2 : Quiet(u, @CA, f, g0, g1, _)
  y

def lev_ow(@C, @SC, @XS, +i: Nat, +l: Nat, +gn: Nat, +gp: Nat, +a: Bool, +g9: Nat, +th: {{@TICK == @DONE : G.After}}, +e: {{S.nth_nat([@LV0, @LV1, @LV2], i) == l : Nat}}) -> {{Tk.owes(l, gn, gp, a, g9) == Tk.owes(lev(@TICK, i), gn, gp, a, g9) : Nat}}:
  Equal.cong(Nat, Nat, m => Tk.owes(m, gn, gp, a, g9), l, lev(@TICK, i), Equal.sym(Nat, lev(@TICK, i), l, Equal.trans(Nat, lev(@TICK, i), S.nth_nat([@LV0, @LV1, @LV2], i), l, lev_is(@CA, @SCA, x0, x1, x2, i, th), e)))
''')
TV = '+s2: Nat, +c2: Nat, +k2: Nat, +y2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +rest2: +List<Nat>, +lag2: Nat, +gg: Nat, +j2: Nat'
TVA = 's2, c2, k2, y2, p2, tn2, O2, rest2, lag2, gg, j2'
AF = f'Cu.work(Cu.Kt{{s2, c2, k2, y2, p2, tn2}}, {BX(0)}, {BX(1)}, {BX(2)}, O2, {Z}, [0n], rest2, 0n)'
o.append(f'''@def TV = {TV}
@def TVA = {TVA}
@def AF = {AF}
@def RN = G.run(47n, {PT}, @T, @AF)
@def LCA = tm, late, codes, @T, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, Nat.mul(1n+gg, D), lag2, A.pred(St.due(j2, @F1)), top, 15n, k2, p2, tn2, Lo.held(O2)
@def FACT = +wd: Ck.Wound(tm, 1n+gg, 0n, p2), +g90: T.Le(1n+gg, 90n), +lt: T.Le(lag2, top), +psi: T.Le(Nat.add(lag2, Nat.add(Nat.add(Nat.mul(k2, V), Nat.mul(St.due(j2, @F1), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+gg, D))), +bk: T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.mul(Nat.add(k, Lo.held(O)), V), Nat.mul(1n+gg, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(Nat.add(k2, Lo.held(O2)), V))))
@def FACTA = wd, g90, lt, psi, bk
@def WV = Cu.work(Cu.Kt{{s3, c3, k2, y3, p2, tn2}}, S3, C3, Y3, O3, z03, z13, z33, Lo.tail(ds), Nil{{}}, sold)
# After the loop: the state of the next tick.
def ends(v: Lc.St, @C, @SC, @XS, @TH, @TV, @FACT, hp: Hop2(j2, @F1, @F2), +rn: {{@RUN == @RN : G.Work}}, +ye: {{@RN == Lc.work_st(v, k2, p2, tn2) : G.Work}}, +td: {{Lc.todo_of(v) == Nil{{}} : +List<Nat>}}, inv: Lc.Inv(v, @LCA)) -> @NX:
  match v:
    case Lc.St{{+s3, +c3, +y3, +S3, +C3, +Y3, +O3, +z03, +z13, +z33, +ds, Con{{+i, +more}}, +sold}}:
      Empty.absurd(@NX, Tk.con_nil(i, more, td))
    case Lc.St{{+s3, +c3, +y3, +S3, +C3, +Y3, +O3, +z03, +z13, +z33, +ds, Nil{{}}, +sold}}:
      (+j3, h1) = hp
      (+j7, h2) = h1
      (+hd, hu) = h2
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      +eq = {{Equal.trans(G.After, @TICK, G.close(G.Pour{{[@LV0, @LV1, @LV2], @WV}}, B.later(clock), False{{}}), G.After{{state_of(@ID3, B.later(clock), True{{}}), sold}},
        (%Equal.trans(G.Work, @RUN, @RN, @WV, rn, ye) : {{@TICK == G.close(G.Pour{{[@LV0, @LV1, @LV2], _}}, B.later(clock), False{{}}) : G.After}}; th),
        closed({IDN.replace('@BACK', 'ds')}, sold, B.later(clock))) : {{@TICK == G.After{{state_of(@ID3, B.later(clock), True{{}}), sold}} : G.After}}}}
      (@ID3, (sold, (eq,
        (quiet_as(@ID3, @CA, @F2, {', '.join(f'Tk.owes(@LV{i}, gn{i}, gp{i}, a{i}, g{i})' for i in range(3))}, {', '.join(f'Tk.owes(lev(@TICK, {i}n), gn{i}, gp{i}, a{i}, g{i})' for i in range(3))},
            {', '.join(f'lev_ow(@CA, @SCA, x0, x1, x2, {i}n, @LV{i}, gn{i}, gp{i}, a{i}, g{i}, th, {{==}})' for i in range(3))},
            (i4, (i5, (i6, (free_of(O3, ro, A.pred(St.due(j2, @F1)), St.due(j3, @F2), hd, w7), (j7, ((wd, g90), (ord_back(ds, Lo.nap(S3), Lo.nap(C3), Lo.nap(Y3), Lo.nap(O3), or), (lt,
              (psi_on(lag2, Nat.mul(k2, V), St.due(j3, @F2), St.due(j2, @F1), N, Nat.mul(90n, D), Nat.add(Kp, Nat.mul(1n+gg, D)), hu, psi), (e0, (e1, e2)))))))))))),
          books(Nat.add(lag, N), Nat.add(Nat.mul(Nat.add(k, Lo.held(O)), V), Nat.mul(1n+gg, D)), lag2, Nat.mul(1n+g, D), k2, Lo.held(O2), sold, Lo.held(O3), V, sm, bk)))))

@def VI = Sc.visit(tm, late, codes, @T, 0n, {w_(BX(0), BX(1), BX(2), '@R3')})
def after_loop(@C, @SC, @XS, @TH, @TV, @FACT, +h1: T.Le(1n, St.due(j2, @F1)), +j7: T.Le(j2, 7n), +ve: {{@VI == @AF : G.Work}}, lo: Lc.End(47n, @LCA, Lc.St{{s2, c2, y2, {BX(0)}, {BX(1)}, {BX(2)}, O2, {Z}, Nil{{}}, rest2, 0n}})) -> @NX:
  (+v, r) = lo
  (+ye, r2) = r
  (inv, td) = r2
  ends(v, @CA, @SCA, x0, x1, x2, @THA, @TVA, @FACTA, hop2(j2, clock, h1, j7), Equal.cong(G.Work, G.Work, w => G.run(47n, {PT}, @T, w), @VI, @AF, ve), ye, td, inv)

@def TNA = tm, late, codes, @T, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, top, Kp, @F1
def after_turn(z: Tn.Pr, @C, @H, @SC, @XS, @TH, +b7: Li.Pos, +low7: U32, +n7: Nat, +eO: {{O == On.Bt{{b7, low7, n7}} : On.Bt}}, f: Tn.Fine(z, @TNA, s, c, k, y, p, tn, {BX(0)}, {BX(1)}, {BX(2)}, b7, low7, n7, {Z}, @R3, Nat.add(lag, N), g, j)) -> @NX:
  match z:
    case Tn.Pr{{+s2, +c2, +k2, +y2, +p2, +tn2, +O2, +rest2, +lag2, +gg, +j2}}:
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
      after_loop(@CA, @SCA, x0, x1, x2, @THA, @TVA, wd, g90, lt, psi, (%Equal.sym(On.Bt, O, On.Bt{{b7, low7, n7}}, eO) : T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.mul(Nat.add(k, Lo.held(_)), V), Nat.mul(1n+gg, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(Nat.add(k2, Lo.held(O2)), V)))); bk), h1, j7, (%Equal.sym(On.Bt, O, On.Bt{{b7, low7, n7}}, eO) : {{Sc.visit(tm, late, codes, @T, 0n, Cu.work({KT}, {BX(0)}, {BX(1)}, {BX(2)}, _, {Z}, Nil{{}}, @R3, 0n)) == @AF : G.Work}}; ve),
        Lc.loop(47n, @LCA, okI, iI, jI, okO, iO, jO, Tk.more_top(lag2, top, N, lt), e0, hsa, hsb, e1, hca, hcb, e2, hya, hyb, Lc.St{{s2, c2, y2, {BX(0)}, {BX(1)}, {BX(2)}, O2, {Z}, Nil{{}}, rest2, 0n}}, (i4, (i5, (i6, (w7, (or, {{==}}))))), few_left(rest2, Lo.nap({BX(0)}), Lo.nap({BX(1)}), Lo.nap({BX(2)}), Lo.nap(O2), or)))
''')
def inn(i, k, v, B_, W_='Nat.mul(1n+g, D)'): return f'Be.In_b({B_}, rs, N, q{v}, C{v}, @Z{i}, {W_}, Nat.add(lag, N), {v}, Tu.tally(@R3, Tu.Of{{{k}n}}))'
OQ = '+j7: T.Le(j, 7n), +wd: Ck.Wound(tm, 1n+g, 0n, p), +g90: T.Le(1n+g, 90n), +lt: T.Le(lag, top), +psi: ' + psi('lag', 'k', 'St.due(j, @F1)', 'g')
ob = 'Nil{}'
o.append(f'''def after_turn.of(@C, @H, @SC, @XS, @TH, +b7: Li.Pos, +low7: U32, +n7: Nat, +eO: {{O == On.Bt{{b7, low7, n7}} : On.Bt}}, tu: Tn.Turn(@TNA, s, c, k, y, p, tn, {BX(0)}, {BX(1)}, {BX(2)}, b7, low7, n7, {Z}, @R3, Nat.add(lag, N), g, j)) -> @NX:
  (z, f) = tu
  after_turn(z, @CA, @HA, @SCA, x0, x1, x2, @THA, b7, low7, n7, eO, f)

@def OQ = {OQ}
# The crucible's turn after the feeds.
def turned(X: On.Bt, @C, @H, @SC, @XS, @TH, +eO: {{O == X : On.Bt}}, fr: Free(X, ro, St.due(j, @F1)), @OQ, or: Or.Ord(Nil{{}}, @R3, Lo.nap({BX(0)}), Lo.nap({BX(1)}), Lo.nap({BX(2)}), Lo.nap(X)),
  +i4: {inn(0, 4, 's', BX(0))}, +i5: {inn(1, 5, 'c', BX(1))}, +i6: {inn(2, 6, 'y', BX(2))}, +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top)) -> @NX:
  match X:
    case On.Bt{{+b7, +low7, +n7}}:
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
      +or3 = {{or : Or.Ord(Nil{{}}, @R3, Lo.nap({BX(0)}), Lo.nap({BX(1)}), Lo.nap({BX(2)}), n7)}}
      after_turn.of(@CA, @HA, @SCA, x0, x1, x2, @THA, b7, low7, n7, eO,
        Tn.turn(@TNA, okO, iO, jO, up, hN, hV, v1, v2, e0, e1, e2, pn7a, m7, q7, pn8, m8, q8, hk, hs, hr, till_fire(clock, warm), till_four(B.later(clock)), s, c, k, y, p, tn, {BX(0)}, {BX(1)}, {BX(2)}, b7, low7, n7, {Z}, @R3, Nat.add(lag, N), g, j,
          i4, i5, i6, ko, dr, j7, wd, g90, or3, A.add_le_add_r(lag, top, N, lt), psi, cold))
''')
def itm(i, v): return f'+wt{i}: Nat, +kw{i}: Ta.K(rs, b{i}, low{i}, wt{i}), +iw{i}: Su.Item(N, q{v}, C{v}, {cred(i, v)}, Nat.mul(1n+g, D), {v}, Li.count(b{i}), lag, wt{i}, 0n), +dw{i}: In.Dry(b{i}, low{i}, n{i}), +ee{i}: T.Le({cred(i, v)}, Nat.mul(5n, q{v})), +ow{i}: T.Le(Tk.owes(lev(@TICK, {i}n), gn{i}, gp{i}, a{i}, g{i}), gp{i})'
IW = ', '.join(itm(i, v) for k, (v, i, *_) in F.items()); IWA = ', '.join(f'wt{i}, kw{i}, iw{i}, dw{i}, ee{i}, ow{i}' for i in range(3))
WN = lambda i: f'+wn{i}: Fe.Went(rs, wt{i}, Nat.add(M.ones(a{i}), l{i}), b{i}, low{i}, n{i}, x{i})'
nx = ', '.join(f'Lo.nap({BX(i)})' for i in range(3))
o.append(f'''@def IW = {IW}
@def IWA = {IWA}
@def LAST = fr: Free(O, ro, St.due(j, @F1)), @OQ, or: Or.Ord(Nil{{}}, rest, n0, n1, n2, Lo.nap(O)), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top)
@def LASTA = fr, j7, wd, g90, lt, psi, or, cold
def pair3(@C, @H, @SC, @XS, +th: {{@TICK == @DONE : G.After}}, fr: Free(O, ro, St.due(j, @F1)), @OQ, or: Or.Ord(Nil{{}}, @R3, {nx}, Lo.nap(O)), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top),
  i0: M.Both({inn(0, 4, 's', BX(0))}, T.Le(@Z0, Nat.mul(5n, qs))), i1: M.Both({inn(1, 5, 'c', BX(1))}, T.Le(@Z1, Nat.mul(5n, qc))), i2: M.Both({inn(2, 6, 'y', BX(2))}, T.Le(@Z2, Nat.mul(5n, qy)))) -> @NX:
  (i4, e0) = i0
  (i5, e1) = i1
  (i6, e2) = i2
  turned(O, @CA, @HA, @SCA, x0, x1, x2, th, e0, e1, e2, {{==}}, fr, j7, wd, g90, lt, psi, or, i4, i5, i6, cold)

# One belt after its feed.''')
for k, (v, i, *_) in F.items():
    o.append(f'''def belt_{k}(@C, @H, @SC, @XS, +th: {{@TICK == @DONE : G.After}}, {itm(i, v)}, {WN(i)}, +e: {{Tu.tally(@R3, Tu.Of{{{k}n}}) == Po.awake(Lo.nap({BX(i)})) : Nat}}) -> M.Both({inn(i, k, v, BX(i))}, T.Le(@Z{i}, Nat.mul(5n, q{v}))):
  (pn1, pn2) = p{v}
  (pn3, pn4) = pn2
  (pn5, pn6) = pn4
  (f1, f2) = fi{i}
  (f3, f4) = f2
  owed_{k}(x{i}, rs, N, q{v}, C{v}, ew{i}, gn{i}, gp{i}, g{i}, a{i}, Nat.mul(1n+g, D), Nat.add(lag, N), {v}, @R3,
    Fi.fill_in(x{i}, rs, On.quick(), 15n, okI, iI, jI, gn{i}, gp{i}, g{i}, q{v}, ew{i}, N, f1, f3, f4, pn1, pn3, pn5, C{v}, Nat.mul(1n+g, D), {v}, lag, l{i}, a{i}, b{i}, low{i}, n{i},
      (%Equal.sym(Nat, Tk.owes(@LV{i}, gn{i}, gp{i}, a{i}, g{i}), Tk.owes(lev(@TICK, {i}n), gn{i}, gp{i}, a{i}, g{i}), lev_ow(@CA, @SCA, x0, x1, x2, {i}n, @LV{i}, gn{i}, gp{i}, a{i}, g{i}, th, {{==}})) : T.Le(_, gp{i}); ow{i}), ee{i}, wt{i}, kw{i}, iw{i}, dw{i}, wn{i}), e)
''')
GTY = {k: f'Got_{k}({got(k)}, rs, wt{F[k][1]})' for k in F}
def gcall(k): i = F[k][1]; return f'got_{k}({got(k)}, rs, wt{i}, okI, okN, kw{i})'
nn = 'n0, n1, n2, Lo.nap(O)'
o.append(f'''@def HH0 = +h0: {EQ[4]}, {WN(0)}
@def HH1 = +h1: {EQ[5]}, {WN(1)}
@def HH2 = +h2: {EQ[6]}, {WN(2)}
def fed(@C, @H, @SC, @XS, @IW, @HH0, @HH1, @HH2, fr: Free(O, ro, St.due(j, @F1)), @OQ, or: Or.Ord(Nil{{}}, rest, n0, n1, n2, Lo.nap(O)), +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top)) -> @NX:
  +or3 = {{ord_fed_6(x2, rs, wt2, Nat.add(M.ones(a2), l2), b2, low2, n2, @R2, Lo.nap({BX(0)}), Lo.nap({BX(1)}), Lo.nap(O), wn2, ord_fed_5(x1, rs, wt1, Nat.add(M.ones(a1), l1), b1, low1, n1, @R1, Lo.nap({BX(0)}), n2, Lo.nap(O), wn1, ord_fed_4(x0, rs, wt0, Nat.add(M.ones(a0), l0), b0, low0, n0, rest, n1, n2, Lo.nap(O), wn0, or))) : Or.Ord(Nil{{}}, @R3, {nx}, Lo.nap(O))}}
  +th = {{tick_is(@CA, @SCA, x0, x1, x2, h0, h1, h2) : {{@TICK == @DONE : G.After}}}}
  pair3(@CA, @HA, @SCA, x0, x1, x2, th, fr, j7, wd, g90, lt, psi, or3, cold,
    {', '.join(f"belt_{k}(@CA, @HA, @SCA, x0, x1, x2, th, wt{i}, kw{i}, iw{i}, dw{i}, ee{i}, ow{i}, wn{i}, Tn.of_{k}(@R3, {nx}, Lo.nap(O), or3))" for k, (v, i, *_) in F.items())})

def feed_6(@C, @H, @SC, +x0: Fe.Fr, +x1: Fe.Fr, @IW, @HH0, @HH1, @LAST, gt: {GTY[6]}) -> @NX:
  (+x2, r) = gt
  (+h2, wn2) = r
  fed(@CA, @HA, @SCA, x0, x1, x2, @IWA, h0, wn0, h1, wn1, h2, wn2, fr, j7, wd, g90, lt, psi,
    or, cold)

def feed_5(@C, @H, @SC, +x0: Fe.Fr, @IW, @HH0, @LAST, gt: {GTY[5]}) -> @NX:
  (+x1, r) = gt
  (+h1, wn1) = r
  feed_6(@CA, @HA, @SCA, x0, x1, @IWA, h0, wn0, h1, wn1, @LASTA, {gcall(6)})

def feed_4(@C, @H, @SC, @IW, @LAST, gt: {GTY[4]}) -> @NX:
  (+x0, r) = gt
  (+h0, wn0) = r
  feed_5(@CA, @HA, @SCA, x0, @IWA, h0, wn0, @LASTA, {gcall(5)})

# THE NEXT TICK, whatever arrives. ow: the supplies keep their guarantee.
def next_b(@C, @H, @SC, {', '.join(f"+ow{i}: T.Le(Tk.owes(lev(@TICK, {i}n), gn{i}, gp{i}, a{i}, g{i}), gp{i})" for i in range(3))}, +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top), qu: Quiet(@U0, @CA, @F1, g0, g1, g2)) -> @NX:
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
  feed_4(@CA, @HA, @SCA, @IWA, @LASTA, {gcall(4)})

def next(u: Tc.Id, @C, @H, @AG, +clock: Nat, +warm: Bool, @GG, {', '.join(f"+ow{i}: T.Le(Tk.owes(lev(G.tick(plant(tm, late, codes, nm, a0, a1, a2), state_of(u, clock, warm)), {i}n), gn{i}, gp{i}, a{i}, g{i}), gp{i})" for i in range(3))}, +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag_of(u), N), top), qu: Quiet(u, @CA, @F1, g0, g1, g2)) -> Next(@CA, a0, a1, a2, u, clock, warm, g0, g1, g2):
  match u:
    case Tc.Id{{+s, +c, +k, +y, +p, +tn, On.Bt{{+b0, +low0, +n0}}, On.Bt{{+b1, +low1, +n1}}, On.Bt{{+b2, +low2, +n2}}, +O, +z0, +z1, +z3, +rest, +lag, +g, +j, +l0, +l1, +l2}}:
      next_b(@CA, @HA, @SCA, ow0, ow1, ow2, cold, qu)
''')
t = '\n'.join(o)
i = t.index('# From the state before a tick')
open(f'{H}/src/MultiCruNext.bend', 'w').write(t[:i] + q(t[i:]))
