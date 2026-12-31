# Writes src_bend/SurgePairNext.bend: a tick takes a quiet state of the 6x4 with two smelters to a quiet state.
from gen_pairwhole import *
from gen_pairfeed import feed
I4 = range(4); XT = {'Pf': 'SurgePairFeed', 'Tp': 'SurgePairTick', 'Pw': 'SurgePairWhole', 'Pl': 'SurgePairLoop', 'Ps': 'SurgePairSoft'}
CDL = [(f'c{i}_', 'Bool') for i in I4]; GU = [z for i in I4 for z in ((f'gn{i}', 'Nat'), (f'gp{i}', 'Nat'))]
CD_, CDA, GUA = dec(CDL), arg(CDL), arg(GU)
EWA, GDA = arg(EW), arg(GD)
owe = lambda i, e: f'Wh.owes({e}, gn{i}, gp{i}, c{i}_, g{i})'
q_ = lambda i: 'q' + LET[i]; C_ = lambda i: 'C' + LET[i]; BL = [BLK[X] for X in LET]
GF = [z for i in I4 for z in ((f'fq{i}', f'T.Le({q_(i)}, Nat.mul(1n+gp{i}, ew{i}))'), (f'fg{i}', f'T.Le(Nat.mul(1n+gp{i}, ew{i}), {q_(i)})'), (f'fn{i}', f'T.Le(N, Nat.mul(gn{i}, ew{i}))'))]
HM = [('step', 'Nat'), ('sf', 'M.Yes(Sf.pages_soft(rsI, rsI, step))'), ('fN', 'T.Le(N, Nat.mul(2n, D))')] + [z for i in I4 for z in ((f'hN{i}', f'T.Le(N, {q_(i)})'), (f'hS{i}', f'T.Le(Nat.mul(step, N), {q_(i)})'))]
FACT2 = [z for z in FACT if z[0] not in ['fE' + X for X in LET] + ['fF']]
QHe = lambda gs: 'tm, ' + arg(NUMQ) + ', ' + EWA + ', ' + ', '.join(gs)
NEXT2 = lambda gs, e: f'Pw.Next({QHe(gs)}, B.later(clock), p0, p1, Nat.add(lagS, N), Nat.add(lag, N), {e})'
bt = lambda i: f'On.Bt{{b{i}, low{i}, n{i}}}'
BD = [z for i in I4 for z in ((f'b{i}', 'Li.Pos'), (f'low{i}', 'U32'), (f'n{i}', 'Nat'))]
WW = [(f'ww{i}', 'Nat') for i in I4]
OPEN = {LET[i]: bt(i) for i in I4}; FB = [f'Fe.belt_of(f{i})' for i in I4]; FED = {LET[i]: FB[i] for i in I4}
SDX = MX + [('O', 'On.Bt')] + BD + NP + [('order', '+List<Nat>')] + L3
m_ = lambda i: f'Nat.min(Fe.level_of(f{i}), 5n)'
Os = ['order']
for i in I4: Os.append(f'M.wake(Fe.woke(Fe.went(f{i}), n{i}), {BL[i]}n, {Os[-1]})')
PT = 'Pa.parts(tm, late, ca, cb)'
FEED = [feed(X, f'c{q}_') for q, X in enumerate(LET)]
TICK = f'G.tick(G.Plant{{{PT}, Tp.feeds({CDA}), 0n}}, G.State{{{cells(**OPEN)}, order, [l0, l1, l2, l3], clock, warm, False{{}}}})'
Wn = [W(**{LET[j]: (FB[j] if j < i else bt(j)) for j in I4}, todo=Os[i]) for i in range(5)]
RUN = f'G.run(68n, {PT}, {T_}, {Wn[4]})'
LSM = f"[{', '.join(m_(i) for i in I4)}]"
CLOSE = f'G.close(G.Pour{{{LSM}, {RUN}}}, B.later(clock), False{{}})'
ENVA = arg(ENV, t=T_) + ', ' + arg(MX)
def fa(i, st, name):
    o = [(FB[j] if j < i else bt(j)) for j in I4 if j != i]
    return f"Tp.{name}_{BL[i]}({ENVA}, {', '.join(o)}, O, {arg(NP)}, {Os[i]}, b{i}, low{i}, n{i}, l{i}, c{i}_, rsI, {st})"
filled = lambda i: fa(i, f'Pa.quick(), mI, okI, step, sf, ww{i}, kk{i}', 'filled'); Filled = lambda i: fa(i, f'step, ww{i}', 'Filled')
wt = lambda i: f'Fe.Went(rsI, step, ww{i}, Nat.add(M.ones(c{i}_), l{i}), b{i}, low{i}, n{i}, f{i})'
call = lambda i: f'G.fill({FEED[i]}, {PT}, {T_}, l{i}, {Wn[i]})'
got = lambda i: f'G.Fill{{{m_(i)}, Fe.count_of(f{i}), {Wn[i + 1]}}}'
def motive(i):
    done = ', '.join(m_(j) for j in range(i)); acc = f'G.Pour{{[{done}], {Wn[i]}}}' if i else f'G.Pour{{Nil{{}}, {Wn[0]}}}'
    return f'{{G.close(G.ran({PT}, {T_}, G.pour([{", ".join(FEED[i + 1:])}], {PT}, {T_}, [{", ".join(f"l{j}" for j in range(i + 1, 4))}], G.absorb(_, {acc}))), B.later(clock), False{{}}) == {CLOSE} : G.After}}'
LDL = MID + [('rsI', PG), ('mI', 'Nat'), ('step', 'Nat')] + CDL + SDX + WW; LD, LA = dec(LDL), arg(LDL)
KKD = [(f'kk{i}', f'Ta.K(rsI, b{i}, low{i}, ww{i})') for i in I4]
OKD = [('okI', 'M.Yes(Ta.pages_fine(rsI, rsI, Pa.quick(), mI, True{}))'), ('sf', 'M.Yes(Sf.pages_soft(rsI, rsI, step))')] + KKD
HD, HA = dec(LDL + OKD), arg(LDL + OKD)
F = lambda i: f'+f{i}: Fe.Fr, +q{i}: {{{call(i)} == {got(i)} : G.Fill}}, +h{i}: {wt(i)}'
OWE_ = lambda e: both1([f'T.Le({owe(i, e(i))}, gp{i})' for i in I4])
def both1(xs):
    s = xs[-1]
    for x in reversed(xs[:-1]): s = f'M.Both({x}, {s})'
    return s
s = f'''def Owed(+e: G.After, {dec(GU)}, {CD_}, {dec(GD)}) -> Data:
  {OWE_(lambda i: f'Ne.lev(e, {i}n)')}

def On_it(+tm: M.Timing, {dec(NUMQ)}, {dec(EW)}, {dec(GU)}, {CD_}, {dec(GD)}, +clock: Nat, +g0_: U32, +g1_: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Pw.Next(tm, {arg(NUMQ)}, {EWA}, {', '.join(owe(i, f'Ne.lev(e, {i}n)') for i in I4)}, clock, g0_, g1_, sum0, lag0, e)

# ---- The four feeds ----

# The four belts after the supply, and the tick as the update loop from there.
def Poured({LD}) -> Data:
  {''.join(f'Sigma<&2, &2, Fe.Fr, f{i} => ' for i in I4)}{both1([f'{{{TICK} == {CLOSE} : G.After}}'] + [wt(i) for i in I4])}>>>>

def poured_4({LD}, {F(0)}, {F(1)}, {F(2)}, zz: {Filled(3)}) -> Poured({LA}):
  (+f3, e3) = zz
  (+q3, +h3) = e3
  (f0, (f1, (f2, (f3, ((
''' + ''.join(f'    %Equal.sym(G.Fill, {call(i)}, {got(i)}, q{i}) : {motive(i)}\n' for i in I4) + '''    {==}), (h0, (h1, (h2, h3))))))))

'''
for i in (2, 1, 0):
    s += f'''def poured_{i + 1}({HD}, {''.join(F(j) + ', ' for j in range(i))}zz: {Filled(i)}) -> Poured({LA}):
  (+f{i}, e{i}) = zz
  (+q{i}, +h{i}) = e{i}
  poured_{i + 2}({LA if i == 2 else HA}, {', '.join(f'f{j}, q{j}, h{j}' for j in range(i + 1))}, {filled(i + 1)})

'''
s += f'''def poured({HD}) -> Poured({LA}):
  poured_1({HA}, {filled(0)})

# ---- The tick ----

'''
RL = [(n, 'Nat') for n in ('r0', 'r1', 'm', 'lag', 'lagS')]
ALLL = MID + NUMQ + EW + GU + CDL + GD + FACT2 + GF + HM + SDX + RL; ALL, ALLA = dec(ALLL), arg(ALLL)
NEW = [f'Fi.now(Fe.level_of(f{i}), gn{i}, gp{i}, c{i}_, g{i}, {q_(i)}, ew{i})' for i in I4]
AS = [f'Nat.add({STK[X]}0, {STK[X]}1)' for X in LET]; RR_ = f'Nat.mul({RSUM}, D)'
INB = lambda i: IB(LET[i], CR[i], '0n', bt=bt(i))
BB = lambda i: f'Lo.In_b({FB[i]}, rsI, N, {q_(i)}, {C_(i)}, {NEW[i]}, {RR_}, Nat.add(lag, N), {AS[i]}, Or.awake(Lo.nap({FB[i]})))'
LEF = lambda i: f'T.Le({NEW[i]}, Nat.mul(5n, {q_(i)}))'
WK = lambda i: f'Tk.woke_counts(f{i}, rsI, step, ww{i}, Nat.add(M.ones(c{i}_), l{i}), b{i}, low{i}, n{i}, h{i})'
GOAL = lambda e: f'On_it(tm, {arg(NUMQ)}, {EWA}, {GUA}, {CDA}, {GDA}, B.later(clock), p0, p1, Nat.add(lagS, N), Nat.add(lag, N), {e})'
OSL = [('cq', CAPS, ''), ('lf', LEFTS, ''), ('o', 'Ex.Out(O, rsO, m, Pw.till(clock), 0n)', ''), ('pe', 'Ex.Pend(m, Pw.till(clock), k0, k1, r0, r1, 0n, 0n)', '+'), ('ka', 'Ex.Calm(m, Pw.till(clock), 0n, k0)', '+'), ('kb', 'Ex.Calm(m, Pw.till(clock), 0n, k1)', '+'), ('lt', 'T.Le(lag, top)', '+'),
  ('cold', f'Lo.Cold(Lo.power(late, {T_}), Nat.add(lag, N), top)', ''), ('se', SELL(), '')]
OS = ', '.join(f'{p}{n}: {t}' for n, t, p in OSL); OSA = ', '.join(n for n, _, _ in OSL)
ITL = [z for i in I4 for z in ((f'+kk{i}', f'Ta.K(rsI, b{i}, low{i}, ww{i})'), (f'+it{i}', f'Su.Item(N, {q_(i)}, {C_(i)}, {CR[i]}, {RR_}, {AS[i]}, Li.count(b{i}), lag, ww{i}, 0n)'), (f'dr{i}', f'In.Dry(b{i}, low{i}, n{i})'))]
ITD = ', '.join(f'{n}: {t}' for n, t in ITL); ITA = ', '.join(n.strip('+') for n, _ in ITL); WWA = arg(WW)
NGL = [owe(i, m_(i)) for i in I4]
LC = lambda i: f'Ne.lev({CLOSE}, {i}n)'
LQ = lambda i: f'Ne.lev_eq({RUN}, {LSM}, B.later(clock), {i}n)'
CTX3 = arg(ENV + NUM, t=T_, e='Pw.till(B.later(clock))', g0='p0', g1='p1', sum0='Nat.add(lagS, N)', lag0='Nat.add(lag, N)', **{'E' + X: NEW[i] for i, X in enumerate(LET)})
FAC3 = arg(FACT, fF='Pw.till_fire(clock, warm)', **{'fE' + X: f'y{i}' for i, X in enumerate(LET)})
ST3 = 'Iv.St{' + arg(ST, done='Nil{}', todo=Os[4], sold='0n', m='Pw.m_on(m, Pw.till(clock))', lag='Nat.add(lag, N)', lagS='Nat.add(lagS, N)', w0='0n', w1='0n', ua='1n', ub='1n', uo='Or.awake(Lo.nap(O))', **FED, **{'u' + X.lower(): f'Or.awake(Lo.nap({FB[i]}))' for i, X in enumerate(LET)}) + '}'
EEL = ', '.join(f'+e{i}: T.Le({CR[i]}, Nat.mul(5n, {q_(i)}))' for i in I4)
FN = ', '.join(f'f{i}' for i in I4); FT = ', '.join(f'+f{i}: Fe.Fr' for i in I4)
FED_O = 'od'
for i in I4:
    o = [(FB[j] if j < i else bt(j)) for j in I4 if j != i]
    FED_O = f"Pw.ord_fed_{BL[i]}(f{i}, {Os[i]}, {', '.join(o)}, O, b{i}, low{i}, n{i}, {arg(NP)}, {WK(i)}, {FED_O})"
opw = ''.join(f"  ({f'o{i}'}, {'o3' if i == 2 else f'r{i}_'}) = {'ow' if i == 0 else f'r{i - 1}_'}\n" for i in range(3))
s += f"""# Wh.in_belt with the constant C.
def in_belt(f: Fe.Fr, +rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +R: Nat, +lag: Nat, +a: Nat, h: Fi.In_of(f, rs, N, q, C, ew, gn, gp, g, came, R, lag, a)) ->
    M.Both(Lo.In_b(Fe.belt_of(f), rs, N, q, C, Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), R, lag, a, Or.awake(Lo.nap(Fe.belt_of(f)))), T.Le(Fi.now(Fe.level_of(f), gn, gp, came, g, q, ew), Nat.mul(5n, q))):
  match f:
    case Fe.Fr{{lv, count, b, low, n, k}}:
      h

def next_loop({ALL}, {FT}, od: {ORD(Os[4], **FED)}, {', '.join(f'i{i}: M.Both({BB(i)}, {LEF(i)})' for i in I4)}, {OS}) -> {NEXT2(NGL, CLOSE)}:
""" + ''.join(f'  (j{i}, y{i}_) = i{i}\n' for i in I4) + ''.join(f'  +y{i} = {{y{i}_ : {LEF(i)}}}\n' for i in I4) + f"""  Pw.ended({arg(ENV, t=T_)}, {arg(NUMQ)}, {EWA}, {', '.join(NGL)}, p0, p1, Nat.add(lagS, N), Nat.add(lag, N), B.later(clock), {', '.join(m_(i) for i in I4)}, y0, y1, y2, y3, {RUN},
    Pl.loop(68n, {CTX3}, {FAC3}, {ST3},
      Pw.begun({arg(MID + NUMQ)}, {', '.join(NEW)}, {arg(QB, order=Os[4], **FED)}, iO, jO, fN, od, cq, j0, j1, j2, j3, lf, o, pe, ka, kb, lt, cold, se)))

def next_from({ALL}, {dec(WW)}, {FT}, {', '.join(f'+h{i}: {wt(i)}' for i in I4)}, ow: {OWE_(m_)},
  od: {ORD('order', **OPEN)}, {ITD}, {OS}, {EEL}) -> {NEXT2(NGL, CLOSE)}:
{opw}  next_loop({ALLA}, {FN},
    {FED_O},
""" + ''.join(f"    in_belt(f{i}, rsI, N, {q_(i)}, {C_(i)}, ew{i}, gn{i}, gp{i}, g{i}, c{i}_, {RR_}, Nat.add(lag, N), {AS[i]}, Fi.fill_in(f{i}, rsI, Pa.quick(), mI, okI, iI, jI, step, sf, gn{i}, gp{i}, g{i}, {q_(i)}, ew{i}, N, fq{i}, fg{i}, fn{i}, hN{i}, hS{i}, f5{LET[i]}, {C_(i)}, {RR_}, {AS[i]}, lag, l{i}, c{i}_, b{i}, low{i}, n{i}, o{i}, e{i}, ww{i}, kk{i}, it{i}, dr{i}, h{i})),\n" for i in I4) + f"""    {OSA})

def next_with({ALL}, {dec(WW)}, pd: Poured({LA}), ow: Owed({TICK}, {GUA}, {CDA}, {GDA}),
  od: {ORD('order', **OPEN)}, {ITD}, {OS}, {EEL}) -> {GOAL(TICK)}:
  (+f0, v0) = pd
  (+f1, v1) = v0
  (+f2, v2) = v1
  (+f3, v3) = v2
  (+eq, v4) = v3
  (h0, v5) = v4
  (h1, v6) = v5
  (h2, h3) = v6
  %Equal.sym(G.After, {TICK}, {CLOSE}, eq) : {GOAL('_')}
""" + ''.join(f"  %Equal.sym(Nat, {LC(i)}, {m_(i)}, {LQ(i)}) : {NEXT2([owe(j, m_(j) if j < i else '_' if j == i else LC(j)) for j in I4], CLOSE)}\n" for i in I4) + f"""  next_from({ALLA}, {WWA}, {FN}, h0, h1, h2, h3,
    (""" + '\n     '.join(f"%{LQ(i)} : {OWE_(lambda j: LC(j) if j < i else '_' if j == i else m_(j))}" for i in I4) + f"""
     %eq : Owed(_, {GUA}, {CDA}, {GDA})
     ow), od, {ITA}, {OSA}, e0, e1, e2, e3)

# ONE TICK OF THE 6x4. The state before is quiet; every inlet owes at most gp afterwards.
def next({ALL}, +qu: Pw.Quiet(tm, {arg(NUMQ)}, {EWA}, {GDA}, clock, {arg(QD, **OPEN)}),
  cold: Lo.Cold(Lo.power(late, {T_}), Nat.add(lag, N), top), ow: Owed({TICK}, {GUA}, {CDA}, {GDA})) -> {GOAL(TICK)}:
  (od, v0) = qu
  (cq, v1) = v0
""" + ''.join(f'  (i{i}, v{i + 2}) = v{i + 1}\n  (+ww{i}, a{i}_) = i{i}\n  (+kk{i}, b{i}_) = a{i}_\n  (+it{i}, dr{i}) = b{i}_\n' for i in I4) + f"""  (lf, v6) = v5
  (o, v7) = v6
  (+pe, v8) = v7
  (kz, v9) = v8
  (+ka, +kb) = kz
  (+lt, v10) = v9
  (se, v11) = v10
  (+e0, v12) = v11
  (+e1, v13) = v12
  (+e2, +e3) = v13
  next_with({ALLA}, {WWA}, poured({arg(LDL)}, okI, sf, kk0, kk1, kk2, kk3), ow, od, {ITA}, {OSA}, e0, e1, e2, e3)
"""
if __name__ == '__main__': write('SurgePairNext', '''
# A tick of the 6x4 with two smelters from a quiet state gives a quiet state, when each
# inlet brings what it owes.
# Written by explore/surge/gen/gen_pairnext.py and fill.py.''', s, extra=XT)
