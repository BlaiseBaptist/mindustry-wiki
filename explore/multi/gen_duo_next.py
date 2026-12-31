#!/usr/bin/env python3
"""Writes src/MultiDuoNext.bend: from the state before a tick to the one after it (6x4 with two crucibles)."""
import os, re
H = os.path.dirname(os.path.abspath(__file__))
from gen_duo_tick import *
defs = [l for l in open(f'{H}/src/MultiDuoTick.bend').read().split('\n') if l.startswith('@def ')]
MINE = 'Hop hop Per All Id state_of lag_of left_of out_of Free Quiet plant Books Next few_left ord_back tick_is lev_is Got_8 Got_9 Got_10 got_8 got_9 got_10 owed_8 owed_9 owed_10 ord_fed_8 ord_fed_9 ord_fed_10'.split()
def q(t):
    for m in MINE: t = re.sub(rf'(?<![\w.]){m}(?=[({{])', f'Tc.{m}', t)
    return re.sub(r'(?<=[: ])Id(?=[,)])', 'Tc.Id', t)
O6, Q7 = 'On.Bt{b6, low6, n6}', 'On.Bt{b7, low7, n7}'
def opened(t): return t.replace('+O: On.Bt, +Q: On.Bt', '+b6: Li.Pos, +low6: U32, +n6: Nat, +b7: Li.Pos, +low7: U32, +n7: Nat').replace(', O, Q,', f', {O6}, {Q7},')
sca = [l for l in defs if l.startswith('@def SCA ')][0]
defs = [opened(l) for l in defs if not l.startswith('@def SCA ')] + [sca.replace(', O, Q,', ', b6, low6, n6, b7, low7, n7,'), opened(sca).replace('@def SCA', '@def SCT')]
imp = o[0][:o[0].index('# A whole tick')].replace('import ./MultiDuoStockA.bend as St\n', 'import ./MultiDuoStockA.bend as St\nimport ./MultiDuoTick.bend as Tc\n')
o = [imp + '''# From the state before a tick to the one after it: the 6x4 with two crucibles.
# Written by explore/multi/gen_duo_next.py.
''' + '\n'.join(defs)]
ZZ = lambda i, v: f'Cr.credit({LV(i)}, Tk.owes({LV(i)}, gn{i}, gp{i}, a{i}, g{i}), q{v}, ew{i})'
o.append('@def F1 = Ct.till(B.later(clock))\n@def F2 = Ct.till(B.later(B.later(clock)))\n@def NX = Next(@CA, a0, a1, a2, @U0, clock, warm, g0, g1, g2)\n' + ''.join(f'@def Z{i} = {ZZ(i, v)}\n' for k, (v, i, *_) in F.items())
 + '@def XS = +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr\n@def TH = +th: {@TICK == @DONE : G.After}, ' + three(lambda k, v, i, *_: f'+e{i}: T.Le(@Z{i}, Nat.mul(5n, q{v}))') + '\n@def THA = th, e0, e1, e2\n')
o.append('''def free_of(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +d: Nat, +h: T.Le(R, d), w: Lc.Way(x, ro, R, 0n)) -> Free(x, ro, d):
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
  hop(j, @F1, h1)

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

def quiet_as(+u: Tc.Id, @C, +f: Nat, @GG, +h0: Nat, +h1: Nat, +h2: Nat, +e0: {g0 == h0 : Nat}, +e1: {g1 == h1 : Nat}, +e2: {g2 == h2 : Nat}, y: Quiet(u, @CA, f, g0, g1, g2)) -> Quiet(u, @CA, f, h0, h1, h2):
  %e0 : Quiet(u, @CA, f, _, h1, h2)
  %e1 : Quiet(u, @CA, f, g0, _, h2)
  %e2 : Quiet(u, @CA, f, g0, g1, _)
  y
''')
UU = dict(s0='s4', c0='c4', k0='k2', y0='y4', p0='p2', t0='tn2', s1='s5', c1='c5', k1='k3', y1='y5', p1='p3', t1='tn3', O='O4', Q='Q4', S='S4', C='C4', Y='Y4', z0='z04', z1='z14', z3='z34', rest='@BACK', lag='lag3', ga='gg2', ja='j4', ra='r2', gb='gg3', jb='j5', rb='r3', l0='@LV0', l1='@LV1', l2='@LV2')
UN = idv(**UU)
W4 = 'D.work(Cu.Kt{s4, c4, k2, y4, p2, tn2}, Cu.Kt{s5, c5, k3, y5, p3, tn3}, O4, Q4, S4, C4, Y4, z04, z14, z34, Lc.tail2(ds), Nil{}, sold)'
o.append(f'@def BACK = {BK}\n' + ''.join(f'@def LV{i} = {LV(i)}\n' for i in range(3)) + f'''@def ID4 = {UN}
# What the tick leaves when the loop is over.
def closed({SCP.replace('+rest: +List<Nat>', '+ds: +List<Nat>')}, +sold: Nat, +clock: Nat) ->
    {{G.close(G.Pour{{[l0, l1, l2], D.work({KT}, O, Q, S, C, Y, {Z}, Lc.tail2(ds), Nil{{}}, sold)}}, clock, False{{}}) == G.After{{state_of({idv(rest=BK)}, clock, True{{}}), sold}} : G.After}}:
  %Equal.sym(+List<Nat>, List.reverse.go(&2, Nat, Lc.tail2(ds), Nil{{}}), 0n <> (1n <> {BK}), turned(ds, Nil{{}})) :
    {{G.After{{G.State{{D.cells({KT}, O, Q, S, C, Y, {Z}), _, [l0, l1, l2], clock, True{{}}, False{{}}}}, sold}} == G.After{{state_of({idv(rest=BK)}, clock, True{{}}), sold}} : G.After}}
  {{==}}

def lev_ow(@C, @SC, @XS, +i: Nat, +l: Nat, +gn: Nat, +gp: Nat, +a: Bool, +g9: Nat, +th: {{@TICK == @DONE : G.After}}, +e: {{S.nth_nat([@LV0, @LV1, @LV2], i) == l : Nat}}) -> {{Tk.owes(l, gn, gp, a, g9) == Tk.owes(Ct.lev(@TICK, i), gn, gp, a, g9) : Nat}}:
  Equal.cong(Nat, Nat, m => Tk.owes(m, gn, gp, a, g9), l, Ct.lev(@TICK, i), Equal.sym(Nat, Ct.lev(@TICK, i), l, Equal.trans(Nat, Ct.lev(@TICK, i), S.nth_nat([@LV0, @LV1, @LV2], i), l, lev_is(@CA, @SCT, x0, x1, x2, i, th), e)))
''')
PV = lambda n, w: f'+s{n}: Nat, +c{n}: Nat, +k{n}: Nat, +y{n}: Nat, +p{n}: U32, +tn{n}: Nat, +{w}{n}: On.Bt, +rest{n}: +List<Nat>, +lag{n}: Nat, +gg{n}: Nat, +j{n}: Nat, +r{n}: Nat'
PA = lambda n, w: f's{n}, c{n}, k{n}, y{n}, p{n}, tn{n}, {w}{n}, rest{n}, lag{n}, gg{n}, j{n}, r{n}'
KA2, KB3 = 'Cu.Kt{s2, c2, k2, y2, p2, tn2}', 'Cu.Kt{s3, c3, k3, y3, p3, tn3}'
KA0, KB1 = KS(0), KS(1)
BXS = f'{BX(0)}, {BX(1)}, {BX(2)}'
NX3 = ', '.join(f'Lo.nap({BX(i)})' for i in range(3))
AFA = f'D.work({KA2}, {KB1}, O2, {Q7}, {BXS}, {Z}, [0n], 1n <> rest2, 0n)'
AFB = f'D.work({KA2}, {KB3}, O2, Q3, {BXS}, {Z}, [1n, 0n], rest3, 0n)'
VIA = f'Sc.visit(tm, late, na, nb, @T, 0n, D.work({KA0}, {KB1}, {O6}, {Q7}, {BXS}, {Z}, Nil{{}}, 1n <> @R3, 0n))'
VIB = f'Sc.visit(tm, late, na, nb, @T, 1n, D.work({KA2}, {KB1}, O2, {Q7}, {BXS}, {Z}, [0n], rest2, 0n))'
BOOK = lambda l, k, b, n, w, g, l2: f'T.Le(Nat.add({l}, Nat.add(Nat.mul(Nat.add({k}, Li.count({b})), V), Nat.mul(1n+gg{n}, D))), Nat.add({l2}, Nat.add(Nat.mul(1n+{g}, D), Nat.mul(Nat.add(k{n}, Lo.held({w}{n})), V))))'
def fact(n, l, k, b, w, g):
    nm = [f'wd{n}', f'psi{n}', f'on{n}', f'bk{n}']
    ty = [WND(f'gg{n}', f'r{n}', f'p{n}'), f'T.Le(Nat.add(Nat.mul(k{n}, 10n), St.due(j{n}, @F1)), 5n+r{n})', f'T.Le(1n, St.due(j{n}, @F1))', BOOK(l, k, b, n, w, g, f'lag{n}')]
    return ', '.join(f'+{a}: {b_}' for a, b_ in zip(nm, ty)), ', '.join(nm)
FA, FAA = fact(2, 'Nat.add(lag, N)', 'k0', 'b6', 'O', 'ga'); FB, FBA = fact(3, 'lag2', 'k1', 'b7', 'Q', 'gb')
W23 = 'Nat.add(Nat.mul(1n+gg2, D), Nat.mul(1n+gg3, D))'
LCA = f'tm, late, na, nb, @T, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, {W23}, lag3, A.pred(St.due(j2, @F1)), A.pred(St.due(j3, @F1)), top, 15n, k2, p2, tn2, k3, p3, tn3, Nat.add(Lo.held(O2), Lo.held(Q3))'
SX = f'Lc.St{{s2, c2, y2, s3, c3, y3, O2, Q3, {BXS}, {Z}, Nil{{}}, rest3, 0n}}'
own = lambda k: ', '.join(f'Tk.owes(@LV{i}, gn{i}, gp{i}, a{i}, g{i})' for i in range(3)) if k else ', '.join(f'Tk.owes(Ct.lev(@TICK, {i}n), gn{i}, gp{i}, a{i}, g{i})' for i in range(3))
STV = '+s4, +c4, +y4, +s5, +c5, +y5, +O4, +Q4, +S4, +C4, +Y4, +z04, +z14, +z34, +ds'
o.append(f'''@def PA = {PV(2, 'O')}
@def PAA = {PA(2, 'O')}
@def PB = {PV(3, 'Q')}
@def PBA = {PA(3, 'Q')}
@def FA = {FA}
@def FAA = {FAA}
@def FB = {FB}
@def FBA = {FBA}
@def LCA = {LCA}
@def VIA = {VIA}
@def AFA = {AFA}
@def VIB = {VIB}
@def AFB = {AFB}
@def RN = G.run(62n, {PT}, @T, @AFB)
@def WV = {W4}
# After the loop: the state of the next tick.
def ends(v: Lc.St, @C, @SC, @XS, @TH, @PA, @FA, @PB, @FB, +lt: T.Le(lag3, top), hp: Hop2(j2, @F1, @F2), hq: Hop2(j3, @F1, @F2), +rn: {{@RUN == @RN : G.Work}}, +ye: {{@RN == Lc.work_st(v, k2, p2, tn2, k3, p3, tn3) : G.Work}}, +td: {{Lc.todo_of(v) == Nil{{}} : +List<Nat>}}, inv: Lc.Inv(v, @LCA)) -> @NX:
  match v:
    case Lc.St{{{STV}, Con{{+i, +more}}, +sold}}:
      Empty.absurd(@NX, Tk.con_nil(i, more, td))
    case Lc.St{{{STV}, Nil{{}}, +sold}}:
      (+j4, h1) = hp
      (+hd4, +hu4) = h1
      (+j5, h2) = hq
      (+hd5, +hu5) = h2
      (w6, r9) = inv
      (w7, r10) = r9
      (i8, r11) = r10
      (i9, r12) = r11
      (i10, r13) = r12
      (caps, r14) = r13
      (or, +sm) = r14
      +eq = {{Equal.trans(G.After, @TICK, G.close(G.Pour{{[@LV0, @LV1, @LV2], @WV}}, B.later(clock), False{{}}), G.After{{state_of(@ID4, B.later(clock), True{{}}), sold}},
        (%Equal.trans(G.Work, @RUN, @RN, @WV, rn, ye) : {{@TICK == G.close(G.Pour{{[@LV0, @LV1, @LV2], _}}, B.later(clock), False{{}}) : G.After}}; th),
        closed({UN[3:-1].replace('@BACK', 'ds')}, sold, B.later(clock))) : {{@TICK == G.After{{state_of(@ID4, B.later(clock), True{{}}), sold}} : G.After}}}}
      (@ID4, (sold, (eq,
        (quiet_as(@ID4, @CA, @F2, {own(1)}, {own(0)},
            {', '.join(f'lev_ow(@CA, @SCA, x0, x1, x2, {i}n, @LV{i}, gn{i}, gp{i}, a{i}, g{i}, th, {{==}})' for i in range(3))},
            (i8, (i9, (i10, (caps, ((free_of(O4, ro, A.pred(St.due(j2, @F1)), St.due(j4, @F2), hd4, w6), free_of(Q4, ro, A.pred(St.due(j3, @F1)), St.due(j5, @F2), hd5, w7)), ((wd2, wd3), (ord_back(ds, Lo.nap(O4), Lo.nap(Q4), Lo.nap(S4), Lo.nap(C4), Lo.nap(Y4), or), (lt,
              ((psi_on(Nat.mul(k2, 10n), St.due(j4, @F2), St.due(j2, @F1), r2, hu4, psi2), psi_on(Nat.mul(k3, 10n), St.due(j5, @F2), St.due(j3, @F1), r3, hu5, psi3)), (e0, (e1, e2)))))))))))),
          books(Nat.add(lag, N), lag2, lag3, Nat.add(k0, Lo.held({O6})), Nat.add(k1, Lo.held({Q7})), V, Nat.mul(1n+gg2, D), Nat.mul(1n+gg3, D), Nat.mul(1n+ga, D), Nat.mul(1n+gb, D), Nat.add(k2, Lo.held(O2)), Nat.add(k3, Lo.held(Q3)), Nat.add(sold, Nat.add(Nat.add(k2, Lo.held(O4)), Nat.add(k3, Lo.held(Q4)))),
            total(k2, k3, Lo.held(O4), Lo.held(Q4), Lo.held(O2), Lo.held(Q3), sold, sm), bk2, bk3)))))

def after_loop(@C, @SC, @XS, @TH, @PA, @FA, @PB, @FB, +lt: T.Le(lag3, top), +va: {{@VIA == @AFA : G.Work}}, +vb: {{@VIB == @AFB : G.Work}}, lo: Lc.End(62n, @LCA, {SX})) -> @NX:
  (+v, r) = lo
  (+ye, r8) = r
  (inv, td) = r8
  ends(v, @CA, @SCA, x0, x1, x2, @THA, @PAA, @FAA, @PBA, @FBA, lt, hop2(j2, clock, on2), hop2(j3, clock, on3),
    Equal.trans(G.Work, @RUN, G.run(63n, {PT}, @T, @AFA), @RN, Equal.cong(G.Work, G.Work, w => G.run(63n, {PT}, @T, w), @VIA, @AFA, va), Equal.cong(G.Work, G.Work, w => G.run(62n, {PT}, @T, w), @VIB, @AFB, vb)), ye, td, inv)
''')
THREE = lambda a: f'Lc.Three(s{a}, c{a}, y{a})'
OR2 = f'Or.Ord(Nil{{}}, rest2, Lo.nap(O2), n7, {NX3})'
OR3 = f'Or.Ord(Nil{{}}, @R3, n6, n7, {NX3})'
CB = 'tm, late, na, nb, @T, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, @Z0, @Z1, @Z2, top'
TBA = f'{CB}, top, @F1'; TAA = f'{CB}, Nat.add(top, D), @F1'
SBA = f's1, c1, k1, y1, p1, t1, {PA(2,"O").split(", O2")[0]}, O2, {BXS}, b7, low7, n7, {Z}, [0n], rest2, lag2, gb, jb, Nat.mul(1n+gg2, D), rb'
SAA = f's0, c0, k0, y0, p0, t0, s1, c1, k1, y1, p1, t1, {Q7}, {BXS}, b6, low6, n6, {Z}, Nil{{}}, @R3, Nat.add(lag, N), ga, ja, Nat.mul(1n+gb, D), ra'
split = '''      (ps1, ps2) = ps
      (ps3, ps4) = ps2
      (+hsa, ps5) = ps4
      (+hsb, ps6) = ps5
      (+hsc, +hsd) = ps6
      (pc1, pc2) = pc
      (pc3, pc4) = pc2
      (+hca, pc5) = pc4
      (+hcb, pc6) = pc5
      (+hcc, +hcd) = pc6
      (py1, py2) = py
      (py3, py4) = py2
      (+hya, py5) = py4
      (+hyb, py6) = py5
      (+hyc, +hyd) = py6
'''
fine = lambda n, x='': f'''      (+v{x}, f1) = f
      (it, f2) = f1
      (i8, it2) = it
      (i9, i10) = it2
      (+cap{n}, f3) = f2
      (wy, f4) = f3
      (+way{n}, +on{n}) = wy
      (+wd{n}, f5) = f4
      (+or{n}, f6) = f5
      (ll, f7) = f6
      (+la{n}, +lb{n}) = ll
      (+psi{n}, +bk{n}) = f7
'''
i3 = lambda W_, lg, st, td: ', '.join(f'+i{k}: Be.In_b({BX(i)}, rs, N, q{v}, C{v}, @Z{i}, {W_}, {lg}, {st(v)}, Tu.tally({td}, Tu.Of{{{k}n}}))' for k, (v, i, *_) in F.items())
o.append(f'''# After B's turn.
def after_b(z: Tb1.Pr, @C, @H, @SC, @XS, @TH, @PA, @FA, +cap2: {THREE(2)}, +way2: Lc.Way(O2, ro, A.pred(St.due(j2, @F1)), Tu.tally(rest2, Tu.Of{{6n}})), +or2: {OR2}, +va: {{@VIA == @AFA : G.Work}}, f: Tb1.Fine(z, {TBA}, {SBA})) -> @NX:
  match z:
    case Tb1.Pr{{+s3, +c3, +k3, +y3, +p3, +tn3, +Q3, +rest3, +lag3, +gg3, +j3, +r3}}:
{split}{fine(3, 'b')}      +w6 = {{way_as(O2, ro, A.pred(St.due(j2, @F1)), Tu.tally(rest2, Tu.Of{{6n}}), Tu.tally(rest3, Tu.Of{{6n}}), Equal.trans(Nat, Tu.tally(rest2, Tu.Of{{6n}}), Po.awake(Lo.nap(O2)), Tu.tally(rest3, Tu.Of{{6n}}), Ta1.of_6(rest2, Lo.nap(O2), n7, {NX3}, or2),
        Equal.sym(Nat, Tu.tally(rest3, Tu.Of{{6n}}), Po.awake(Lo.nap(O2)), Ta1.of_6(rest3, Lo.nap(O2), Lo.nap(Q3), {NX3}, or3))), way2) : Lc.Way(O2, ro, A.pred(St.due(j2, @F1)), Tu.tally(rest3, Tu.Of{{6n}}))}}
      after_loop(@CA, @SCA, x0, x1, x2, @THA, @PAA, @FAA, @PBA, @FBA, la3, va, vb,
        Lc.loop(62n, @LCA, okI, iI, jI, okO, iO, jO, Tk.more_top(lag3, top, N, la3), e0, hsa, hsb, e1, hca, hcb, e2, hya, hyb, {SX},
          (w6, (way3, (i8, (i9, (i10, ((cap2, cap3), (or3, {{==}}))))))), few_left(rest3, Lo.nap(O2), Lo.nap(Q3), {NX3}, or3)))

def after_b.of(@C, @H, @SC, @XS, @TH, @PA, @FA, +cap2: {THREE(2)}, +way2: Lc.Way(O2, ro, A.pred(St.due(j2, @F1)), Tu.tally(rest2, Tu.Of{{6n}})), +or2: {OR2}, +va: {{@VIA == @AFA : G.Work}}, tu: Tb1.Turn({TBA}, {SBA})) -> @NX:
  (z, f) = tu
  after_b(z, @CA, @HA, @SCA, x0, x1, x2, @THA, @PAA, @FAA, cap2, way2, or2, va, f)

def less_hl(+l: Nat, +top: Nat, +D: Nat, +h: T.Le(l, Nat.add(top, D))) -> T.Le(l, Nat.add(D, top)):
  @lin{{{{ l <= D + top ||| l <= top + D :: h }}}}

def first_hl(+l: Nat, +N: Nat, +top: Nat, +D: Nat, +h: T.Le(l, top), +hN: T.Le(N, Nat.mul(2n, D))) -> T.Le(Nat.add(l, N), Nat.add(D, Nat.add(top, D))):
  @lin{{{{ l + N <= D + (top + D) ||| l <= top :: h ||| N <= 2*D :: hN }}}}

def nineties(+tm: M.Timing, +g: Nat, +r: Nat, +p: U32, +D: Nat, +w: {WND('g', 'r', 'p')}) -> T.Le(Nat.mul(1n+g, D), Nat.mul(90n, D)):
  (w1, +g90) = w
  A.mul_le_mul_r(1n+g, 90n, D, g90)

# What a crucible brings to its turn.
@def QB = +cap1: {THREE(1)}, +fq: Free({Q7}, ro, St.due(jb, @F1)), +wdb: {WND('gb', 'rb', 'p1')}, +psb: {PSI('k1', 'jb', 'rb', '@F1')}
@def QBA = cap1, fq, wdb, psb
@def QA = +cap0: {THREE(0)}, +fo: Free({O6}, ro, St.due(ja, @F1)), +wda: {WND('ga', 'ra', 'p0')}, +psa: {PSI('k0', 'ja', 'ra', '@F1')}
@def QAA = cap0, fo, wda, psa
@def COLD = +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag, N), top)
# After A's turn it is B's.
def after_a(z: Ta1.Pr, @C, @H, @SC, @XS, @TH, @QB, @COLD, f: Ta1.Fine(z, {TAA}, {SAA})) -> @NX:
  match z:
    case Ta1.Pr{{+s2, +c2, +k2, +y2, +p2, +tn2, +O2, +rest2, +lag2, +gg2, +j2, +r2}}:
      (+hN, +v1) = al
{split}      (+kq, +dq) = fq
      (wdb1, +g90) = wdb
      (+wb, +rb1) = wdb1
{fine(2, 'a')}      after_b.of(@CA, @HA, @SCA, x0, x1, x2, @THA, @PAA, @FAA, cap2, way2, or2, va,
        Tb1.turn({TBA}, okO, iO, jO, up, v1, e0, e1, e2, hsc, hcc, hyc, hsd, hcd, hyd, A.le_refl(top), Ct.till_fire(clock, warm), {SBA},
          i8, i9, i10, cap1, kq, dq, wb, rb1, g90, or2, less_hl(lag2, top, D, la2), psb, cap2, nineties(tm, gg2, r2, p2, D, wd2), cold_less(Tn.power(late, @T), Nat.add(lag, N), lag2, top, lb2, cold)))

def after_a.of(@C, @H, @SC, @XS, @TH, @QB, @COLD, tu: Ta1.Turn({TAA}, {SAA})) -> @NX:
  (z, f) = tu
  after_a(z, @CA, @HA, @SCA, x0, x1, x2, @THA, @QBA, cold, f)

# A's turn after the feeds.
def turn_a(@C, @H, @SC, @XS, @TH, @QA, @QB, +lt: T.Le(lag, top), +or: {OR3}, {i3(WT, 'Nat.add(lag, N)', SU, '@R3')}, @COLD) -> @NX:
  (+hN, +v1) = al
{split.replace('      ', '  ')}  (+ko, +dr) = fo
  (wda1, +g90) = wda
  (+wa, +ra1) = wda1
  after_a.of(@CA, @HA, @SCA, x0, x1, x2, @THA, @QBA, cold,
    Ta1.turn({TAA}, okO, iO, jO, up, v1, e0, e1, e2, hsc, hcc, hyc, hsd, hcd, hyd, @lin{{{{ top <= top + D }}}}, Ct.till_fire(clock, warm), {SAA},
      i8, i9, i10, cap0, ko, dr, wa, ra1, g90, or, first_hl(lag, N, top, D, lt, hN), psa, cap1, nineties(tm, gb, rb, p1, D, wdb), cold))
''')
# ---- the feeds
def inn(i, k, v): return f'Be.In_b({BX(i)}, rs, N, q{v}, C{v}, @Z{i}, {WT}, Nat.add(lag, N), {SU(v)}, Tu.tally(@R3, Tu.Of{{{k}n}}))'
def itm(i, v): return f'+wt{i}: Nat, +kw{i}: Ta.K(rs, b{i}, low{i}, wt{i}), +iw{i}: Su.Item(N, q{v}, C{v}, {cred(i, v)}, {WT}, {SU(v)}, Li.count(b{i}), lag, wt{i}, 0n), +dw{i}: In.Dry(b{i}, low{i}, n{i}), +ee{i}: T.Le({cred(i, v)}, Nat.mul(5n, q{v})), +ow{i}: T.Le(Tk.owes(Ct.lev(@TICK, {i}n), gn{i}, gp{i}, a{i}, g{i}), gp{i})'
IW = ', '.join(itm(i, v) for k, (v, i, *_) in F.items()); IWA = ', '.join(f'wt{i}, kw{i}, iw{i}, dw{i}, ee{i}, ow{i}' for i in range(3))
WN = lambda i: f'+wn{i}: Fe.Went(rs, wt{i}, Nat.add(M.ones(a{i}), l{i}), b{i}, low{i}, n{i}, x{i})'
EQ = {k: opened(EQ[k]) for k in EQ}
OR0 = 'Or.Ord(Nil{}, rest, n6, n7, n0, n1, n2)'
o.append(f'''@def IW = {IW}
@def IWA = {IWA}
@def LAST = @QA, @QB, +lt: T.Le(lag, top), +or: {OR0}, @COLD
@def LASTA = @QAA, @QBA, lt, or, cold
def pair3(@C, @H, @SC, @XS, +th: {{@TICK == @DONE : G.After}}, @QA, @QB, +lt: T.Le(lag, top), +or: {OR3}, @COLD,
  {', '.join(f"b{k}x: M.Both({inn(i, k, v)}, T.Le(@Z{i}, Nat.mul(5n, q{v})))" for k, (v, i, *_) in F.items())}) -> @NX:
  (+i8, +e0) = b8x
  (+i9, +e1) = b9x
  (+i10, +e2) = b10x
  turn_a(@CA, @HA, @SCA, x0, x1, x2, th, e0, e1, e2, @QAA, @QBA, lt, or, i8, i9, i10, cold)

# One belt after its feed.''')
for k, (v, i, *_) in F.items():
    o.append(f'''def belt_{k}(@C, @H, @SC, @XS, +th: {{@TICK == @DONE : G.After}}, {itm(i, v)}, {WN(i)}, +e: {{Tu.tally(@R3, Tu.Of{{{k}n}}) == Po.awake(Lo.nap({BX(i)})) : Nat}}) -> M.Both({inn(i, k, v)}, T.Le(@Z{i}, Nat.mul(5n, q{v}))):
  (+pn1, pn2) = p{v}
  (+pn3, pn4) = pn2
  (+pn5, pn6) = pn4
  (+f1, f2) = fi{i}
  (+f3, +f4) = f2
  owed_{k}(x{i}, rs, N, q{v}, C{v}, ew{i}, gn{i}, gp{i}, g{i}, a{i}, {WT}, Nat.add(lag, N), {SU(v)}, @R3,
    Fi.fill_in(x{i}, rs, On.quick(), 15n, okI, iI, jI, gn{i}, gp{i}, g{i}, q{v}, ew{i}, N, f1, f3, f4, pn1, pn3, pn5, C{v}, {WT}, {SU(v)}, lag, l{i}, a{i}, b{i}, low{i}, n{i},
      (%Equal.sym(Nat, Tk.owes(@LV{i}, gn{i}, gp{i}, a{i}, g{i}), Tk.owes(Ct.lev(@TICK, {i}n), gn{i}, gp{i}, a{i}, g{i}), lev_ow(@CA, @SCA, x0, x1, x2, {i}n, @LV{i}, gn{i}, gp{i}, a{i}, g{i}, th, {{==}})) : T.Le(_, gp{i}); ow{i}), ee{i}, wt{i}, kw{i}, iw{i}, dw{i}, wn{i}), e)
''')
GTY = {k: opened(f'Got_{k}({got(k)}, rs, wt{F[k][1]})') for k in F}
def gcall(k): i = F[k][1]; return opened(f'got_{k}({got(k)}, rs, wt{i}, okI, okN, kw{i})')
o.append(f'''@def HH0 = +h0: {EQ[8]}, {WN(0)}
@def HH1 = +h1: {EQ[9]}, {WN(1)}
@def HH2 = +h2: {EQ[10]}, {WN(2)}
def fed(@C, @H, @SC, @XS, @IW, @HH0, @HH1, @HH2, @LAST) -> @NX:
  +or3 = {{ord_fed_10(x2, rs, wt2, Nat.add(M.ones(a2), l2), b2, low2, n2, @R2, n6, n7, Lo.nap({BX(0)}), Lo.nap({BX(1)}), wn2, ord_fed_9(x1, rs, wt1, Nat.add(M.ones(a1), l1), b1, low1, n1, @R1, n6, n7, Lo.nap({BX(0)}), n2, wn1, ord_fed_8(x0, rs, wt0, Nat.add(M.ones(a0), l0), b0, low0, n0, rest, n6, n7, n1, n2, wn0, or))) : {OR3}}}
  +th = {{tick_is(@CA, @SCT, x0, x1, x2, h0, h1, h2) : {{@TICK == @DONE : G.After}}}}
  pair3(@CA, @HA, @SCA, x0, x1, x2, th, @QAA, @QBA, lt, or3, cold,
    {', '.join(f"belt_{k}(@CA, @HA, @SCA, x0, x1, x2, th, wt{i}, kw{i}, iw{i}, dw{i}, ee{i}, ow{i}, wn{i}, Ta1.of_{k}(@R3, n6, n7, {NX3}, or3))" for k, (v, i, *_) in F.items())})

def feed_10(@C, @H, @SC, +x0: Fe.Fr, +x1: Fe.Fr, @IW, @HH0, @HH1, @LAST, gt: {GTY[10]}) -> @NX:
  (+x2, r) = gt
  (+h2, +wn2) = r
  fed(@CA, @HA, @SCA, x0, x1, x2, @IWA, h0, wn0, h1, wn1, h2, wn2, @LASTA)

def feed_9(@C, @H, @SC, +x0: Fe.Fr, @IW, @HH0, @LAST, gt: {GTY[9]}) -> @NX:
  (+x1, r) = gt
  (+h1, +wn1) = r
  feed_10(@CA, @HA, @SCA, x0, x1, @IWA, h0, wn0, h1, wn1, @LASTA, {gcall(10)})

def feed_8(@C, @H, @SC, @IW, @LAST, gt: {GTY[8]}) -> @NX:
  (+x0, r) = gt
  (+h0, +wn0) = r
  feed_9(@CA, @HA, @SCA, x0, @IWA, h0, wn0, @LASTA, {gcall(9)})

# THE NEXT TICK, whatever arrives. ow: the supplies keep their guarantee.
def next_b(@C, @H, @SC, {', '.join(f"+ow{i}: T.Le(Tk.owes(Ct.lev(@TICK, {i}n), gn{i}, gp{i}, a{i}, g{i}), gp{i})" for i in range(3))}, @COLD, qu: Quiet(@U0, @CA, @F1, g0, g1, g2)) -> @NX:
''' + '\n'.join(f'''  (x{i}s, qq{i}) = {f"qq{i-1}" if i else "qu"}
  (+wt{i}, x{i}t) = x{i}s
  (+kw{i}, x{i}u) = x{i}t
  (+iw{i}, +dw{i}) = x{i}u''' for i in range(3)) + f'''
  (cps, q4) = qq2
  (+cap0, +cap1) = cps
  (frs, q5) = q4
  (+fo, +fq) = frs
  (wds, q6) = q5
  (+wda, +wdb) = wds
  (+or, q7) = q6
  (+lt, q8) = q7
  (pss, q9) = q8
  (+psa, +psb) = pss
  (+ee0, q10) = q9
  (+ee1, +ee2) = q10
  feed_8(@CA, @HA, @SCA, @IWA, @LASTA, {gcall(8)})
''')
IDPAT = SCP and ', '.join({'O': 'On.Bt{+b6, +low6, +n6}', 'Q': 'On.Bt{+b7, +low7, +n7}', 'S': 'On.Bt{+b0, +low0, +n0}', 'C': 'On.Bt{+b1, +low1, +n1}', 'Y': 'On.Bt{+b2, +low2, +n2}'}.get(n, '+' + n) for n in names)
o.append(f'''def next(u: Tc.Id, @C, @H, @AG, +clock: Nat, +warm: Bool, @GG, {', '.join(f"+ow{i}: T.Le(Tk.owes(Ct.lev(@TKU, {i}n), gn{i}, gp{i}, a{i}, g{i}), gp{i})" for i in range(3))}, +cold: Tn.Cold(Tn.power(late, @T), Nat.add(lag_of(u), N), top), qu: Quiet(u, @CA, @F1, g0, g1, g2)) -> Next(@CA, a0, a1, a2, u, clock, warm, g0, g1, g2):
  match u:
    case Tc.Id{{{IDPAT}}}:
      next_b(@CA, @HA, @SCA, ow0, ow1, ow2, cold, qu)
''')
t = '\n'.join(o)
# a last part of a pair takes no +
t = re.sub(r'^( +)\((.*), \+(\w+)\) = ', r'\1(\2, \3) = ', t, flags=re.M)
i = t.index('# From the state before a tick')
open(f'{H}/src/MultiDuoNext.bend', 'w').write(t[:i] + q(t[i:]))
