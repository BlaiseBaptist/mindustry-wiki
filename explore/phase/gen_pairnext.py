# Writes src_bend/WeaverPairNext.bend: a tick takes a quiet state of the 4x3 with two weavers to a quiet state.
import re
from gen_pairwhole import *
from gen_pairfeed import BE, feed
A_ = arg
CDL = [(f'c{i}_', 'Bool') for i in range(2)]; GU = [z for i in range(2) for z in ((f'gn{i}', 'Nat'), (f'gp{i}', 'Nat'))]
CD_, GUA = dec(CDL), arg(GU)
owe = lambda i, e: f'Wh.owes({e}, gn{i}, gp{i}, c{i}_, g{i})'
Q = ('q', 'qc'); C_ = ('C1', 'C2'); HO = ('a', 's'); X3 = 'LS'; BL = (6, 7)
GF = [z for i in range(2) for z in ((f'fq{i}', f'T.Le({Q[i]}, Nat.mul(1n+gp{i}, ew{i}))'), (f'fg{i}', f'T.Le(Nat.mul(1n+gp{i}, ew{i}), {Q[i]})'), (f'fn{i}', f'T.Le(N, Nat.mul(gn{i}, ew{i}))'))]
HM = [('hq', 'T.Le(N, q)'), ('hqc', 'T.Le(N, qc)'), ('gI', 'Nat'), ('skI', 'M.Yes(Sp.pages_step(rsI, rsI, gI))'), ('hmI', 'T.Le(Nat.mul(gI, N), q)'), ('hmC', 'T.Le(Nat.mul(gI, N), qc)'), ('fN', 'T.Le(N, Nat.mul(2n, D))')]
FACT2 = [z for z in FACT if z[0] not in ('fE0', 'fE1', 'fF')]
QHe = lambda gs: arg(ENV[:0]) + 'tm, ' + arg(NUMQ) + ', ' + arg(EW) + ', ' + ', '.join(gs)
NEXT2 = lambda gs, e: f'Pw.Next({QHe(gs)}, B.later(clock), p0, p1, Nat.add(lagS, N), Nat.add(lag, N), {e})'
BD = [z for i in range(2) for z in ((f'b{i}', 'Li.Pos'), (f'low{i}', 'U32'), (f'n{i}', 'Nat'))]
bt = lambda i: f'On.Bt{{b{i}, low{i}, n{i}}}'
OPEN = {X3[i]: bt(i) for i in range(2)}; FB = [f'Fe.belt_of(f{i})' for i in range(2)]; FED = {X3[i]: FB[i] for i in range(2)}
SDX = MX + [('O', 'On.Bt')] + BD + [(n, 'Nat') for n in 'xy'] + [('order', '+List<Nat>')] + L3
m_ = lambda i: f'Nat.min(Fe.level_of(f{i}), 5n)'
Os = ['order']
for i in range(2): Os.append(f'M.wake(Fe.woke(Fe.went(f{i}), n{i}), {BL[i]}n, {Os[-1]})')
PT = 'Pa.parts(tm, late, ca, cb)'
c_ = lambda s: re.sub(r'\bc([01])\b', r'c\1_', s)
FEED = [c_(feed(b[1], b[2], b[3], b[4], f'c{b[2]}')) for b in BE]
TICK = f'G.tick(G.Plant{{{PT}, Tk.feeds(c0_, c1_), 0n}}, G.State{{{cells(**OPEN)}, order, [l0, l1], clock, warm, False{{}}}})'
Wn = [W(**{X3[j]: (FB[j] if j < i else bt(j)) for j in range(2)}, todo=Os[i]) for i in range(3)]
RUN = f'G.run(48n, {PT}, {T_}, {Wn[2]})'
CLOSE = f'G.close(G.Pour{{[{m_(0)}, {m_(1)}], {RUN}}}, B.later(clock), False{{}})'
ENVA = arg(ENV, t=T_) + ', ' + arg(MX)
def fa(i, st, name):
    o = [(FB[j] if j < i else bt(j)) for j in range(2) if j != i]
    return f'Tk.{name}_{BL[i]}({ENVA}, {o[0]}, O, x, y, {Os[i]}, b{i}, low{i}, n{i}, l{i}, c{i}_, rsI, {st})'
went_ = lambda i: f'Fe.Went(rsI, mI, gI, z{i}, Nat.add(M.ones(c{i}_), l{i}), b{i}, low{i}, n{i}, f{i})'
wt = lambda i: f'M.Both({went_(i)}, T.Le(Pc.lead_of({FB[i]}), Pc.lead(b{i})))'
call = lambda i: f'G.fill({FEED[i]}, {PT}, {T_}, l{i}, {Wn[i]})'
got = lambda i: f'G.Fill{{{m_(i)}, Fe.count_of(f{i}), {Wn[i + 1]}}}'
def motive(i):
    done = ', '.join(m_(j) for j in range(i)); acc = f'G.Pour{{[{done}], {Wn[i]}}}' if i else f'G.Pour{{Nil{{}}, {Wn[0]}}}'
    return f'{{G.close(G.ran({PT}, {T_}, G.pour([{", ".join(FEED[i + 1:])}], {PT}, {T_}, [{", ".join(f"l{j}" for j in range(i + 1, 2))}], G.absorb(_, {acc}))), B.later(clock), False{{}}) == {CLOSE} : G.After}}'
LDL = MID + [('rsI', PG), ('mI', 'Nat'), ('gI', 'Nat'), ('z0', 'Nat'), ('z1', 'Nat')] + CDL + SDX; LD, LA = dec(LDL), arg(LDL)
OKD = [('okI', 'M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{}))'), ('paI', 'M.Yes(Pc.pages_pace(rsI, On.quick()))'), ('skI', 'M.Yes(Sp.pages_step(rsI, rsI, gI))')]
KD = [(f'k{i}_', f'Ta.K(rsI, b{i}, low{i}, z{i})') for i in range(2)]
HD, HA = dec(LDL + OKD + KD), arg(LDL + OKD + KD)
F = lambda i: f'+f{i}: Fe.Fr, +q{i}: {{{call(i)} == {got(i)} : G.Fill}}, +h{i}: {wt(i)}'
HEAD = out[:out.index('# From the state of the 4x3')].replace('import ./WeaverPairTick', 'import ./WeaverPairWhole.bend as Pw\nimport ./WeaverNext.bend as Ne\nimport ./Rate.bend as R\nimport ./WeaverStep.bend as Sp\nimport ./WeaverPairTick')
s = HEAD + f'''# A tick of the 4x3 with two weavers from a quiet state gives a quiet state, when each
# inlet brings what it owes.
# Written by explore/phase/gen_pairnext.py and fill.py.

def Owed(+e: G.After, {dec(GU)}, {CD_}, {dec(GD)}) -> Data:
  M.Both(T.Le({owe(0, 'Ne.lev(e, 0n)')}, gp0), T.Le({owe(1, 'Ne.lev(e, 1n)')}, gp1))

def On_it(+tm: M.Timing, {dec(NUMQ)}, {dec(EW)}, {dec(GU)}, {CD_}, {dec(GD)}, +clock: Nat, +g0_: U32, +g1_: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Pw.Next(tm, {arg(NUMQ)}, ew0, ew1, {', '.join(owe(i, f'Ne.lev(e, {i}n)') for i in range(2))}, clock, g0_, g1_, sum0, lag0, e)

# ---- The two feeds ----

# The two belts after the supply, and the tick as the update loop from there.
def Poured({LD}) -> Data:
  Sigma<&2, &2, Fe.Fr, f0 => Sigma<&2, &2, Fe.Fr, f1 => M.Both({{{TICK} == {CLOSE} : G.After}}, M.Both({wt(0)}, {wt(1)}))>>

def poured_2({LD}, {F(0)}, zz: {fa(1, 'mI, gI, z1', 'Filled')}) -> Poured({LA}):
  (+f1, e1) = zz
  (+q1, +h1) = e1
  (f0, (f1, ((
    %Equal.sym(G.Fill, {call(0)}, {got(0)}, q0) : {motive(0)}
    %Equal.sym(G.Fill, {call(1)}, {got(1)}, q1) : {motive(1)}
    {{==}}), (h0, h1))))

def poured_1({HD}, zz: {fa(0, 'mI, gI, z0', 'Filled')}) -> Poured({LA}):
  (+f0, e0) = zz
  (+q0, +h0) = e0
  poured_2({LA}, f0, q0, h0, {fa(1, 'On.quick(), mI, okI, paI, gI, skI, z1, k1_', 'filled')})

def poured({HD}) -> Poured({LA}):
  poured_1({HA}, {fa(0, 'On.quick(), mI, okI, paI, gI, skI, z0, k0_', 'filled')})

# ---- The tick ----

'''
RL = [(n, 'Nat') for n in ('r0', 'r1', 'm', 'lag', 'lagS')]
ALLL = MID + NUMQ + EW + GU + CDL + GD + FACT2 + GF + HM + SDX + RL; ALL, ALLA = dec(ALLL), arg(ALLL)
E0_ = CR; NEW = [f'Fi.now(Fe.level_of(f{i}), gn{i}, gp{i}, c{i}_, g{i}, {Q[i]}, ew{i})' for i in range(2)]
AS = [f'Nat.add({h}0, {h}1)' for h in HO]; RR_ = f'Nat.mul({RSUM}, D)'
INB = lambda i: f'In.In(rsI, N, {Q[i]}, {C_[i]}, {E0_[i]}, {RR_}, lag, {AS[i]}, 0n, b{i}, low{i}, n{i})'
BB = lambda i: f'Lo.In_b({FB[i]}, rsI, N, {Q[i]}, {C_[i]}, {NEW[i]}, {RR_}, Nat.add(lag, N), {AS[i]}, Or.awake(Lo.nap({FB[i]})))'
LEF = lambda i: f'T.Le({NEW[i]}, Nat.mul(5n, {Q[i]}))'
OW = lambda e: f'M.Both(T.Le({owe(0, e(0))}, gp0), T.Le({owe(1, e(1))}, gp1))'
WK = lambda i: f'Tkk.woke_counts(f{i}, rsI, mI, gI, z{i}, Nat.add(M.ones(c{i}_), l{i}), b{i}, low{i}, n{i}, w{i}_)'
GOAL = lambda e: f'On_it(tm, {arg(NUMQ)}, ew0, ew1, {GUA}, c0_, c1_, g0, g1, B.later(clock), p0, p1, Nat.add(lagS, N), Nat.add(lag, N), {e})'
BL0 = bt(0)
WT_ = lambda i: f'Ne.wait_of(b{i}, low{i}, n{i}, rsI, N, {Q[i]}, {C_[i]}, {E0_[i]}, {RR_}, lag, {AS[i]}, i{i})'
OSL = [('cq', CAPS, ''), ('lf', LEFTS, ''), ('o', f'Ex.Out(O, rsO, m, Pw.till(clock), 0n)', ''), ('pe', 'Ex.Pend(m, Pw.till(clock), k0, k1, r0, r1, 0n, 0n)', '+'), ('ka', 'Ex.Calm(m, Pw.till(clock), 0n, k0)', '+'), ('kb', 'Ex.Calm(m, Pw.till(clock), 0n, k1)', '+'), ('lt', 'T.Le(lag, top)', '+'),
  ('fr', FRS(L=BL0), ''), ('cold', f'Lo.Cold(Lo.power(late, {T_}), Nat.add(lag, N), tq)', ''), ('se', SELL(), '')]
OS = ', '.join(f'{p}{n}: {t}' for n, t, p in OSL); OS_F = OS.replace(FRS(L=BL0), FRS(L=FB[0])); assert OS_F != OS; OSA = ', '.join(n for n, _, _ in OSL)
NGL = [owe(i, m_(i)) for i in range(2)]
LSM = f'[{m_(0)}, {m_(1)}]'
LC = lambda i: f'Ne.lev({CLOSE}, {i}n)'
LQ = lambda i: f'Ne.lev_eq({RUN}, {LSM}, B.later(clock), {i}n)'
EN2 = 'Pw.till(B.later(clock))'
CTX3 = arg(ENV + NUM, t=T_, e=EN2, E0=NEW[0], E1=NEW[1], g0='p0', g1='p1', sum0='Nat.add(lagS, N)', lag0='Nat.add(lag, N)')
FAC3 = arg(FACT, fE0='y0', fE1='y1', fF='Pw.till_fire(clock, warm)')
ST3 = 'Iv.St{' + arg(ST, L=FB[0], S=FB[1], done='Nil{}', todo=Os[2], sold='0n', m='Pw.m_on(m, Pw.till(clock))', lag='Nat.add(lag, N)', lagS='Nat.add(lagS, N)', w0='0n', w1='0n', ua='1n', ub='1n', ul=f'Or.awake(Lo.nap({FB[0]}))', us=f'Or.awake(Lo.nap({FB[1]}))', uo='Or.awake(Lo.nap(O))') + '}'
FL = lambda i: f"Pc.fresh_lead(D, tq, lag, a{i}, r{i}, Pc.lead(b0), Pc.lead_of({FB[0]}), 0n, 0n, ld, {'fa' if i == 0 else 'fb'})"
OSA_F = OSA.replace('fr', f'({FL(0)}, {FL(1)})'); assert OSA_F != OSA
ITM = ', '.join(f'+t{i}: Su.Item(N, {Q[i]}, {C_[i]}, {E0_[i]}, {RR_}, {AS[i]}, Li.count(b{i}), lag, z{i}, 0n)' for i in range(2))
EEL = ', '.join(f'+e{i}: T.Le({E0_[i]}, Nat.mul(5n, {Q[i]}))' for i in range(2))
s += f"""def next_loop({ALL}, +f0: Fe.Fr, +f1: Fe.Fr, od: {ORD(Os[2], **FED)}, i0: M.Both({BB(0)}, {LEF(0)}), i1: M.Both({BB(1)}, {LEF(1)}), {OS_F}) -> {NEXT2(NGL, CLOSE)}:
  (j0, y00) = i0
  (j1, y11) = i1
  +y0 = {{y00 : {LEF(0)}}}
  +y1 = {{y11 : {LEF(1)}}}
  Pw.ended({arg(ENV, t=T_)}, {arg(NUMQ)}, ew0, ew1, {', '.join(NGL)}, p0, p1, Nat.add(lagS, N), Nat.add(lag, N), B.later(clock), {m_(0)}, {m_(1)}, y0, y1, {RUN},
    Pl.loop(48n, {CTX3}, {FAC3}, {ST3},
      Pw.begun({arg(MID + NUMQ)}, {', '.join(NEW)}, {arg(QB, L=FB[0], S=FB[1], order=Os[2])}, iO, jO, fN, od, cq, j0, j1, fr, lf, o, pe, ka, kb, lt, cold, se)))

def next_from({ALL}, +f0: Fe.Fr, +z0: Nat, +z1: Nat, +f1: Fe.Fr, +w0_: {went_(0)}, +w1_: {went_(1)}, +ld: T.Le(Pc.lead_of({FB[0]}), Pc.lead(b0)), ow: {OW(m_)},
  od: {ORD('order', **OPEN)}, i0: {INB(0)}, i1: {INB(1)}, {ITM}, {OS}, {EEL}) -> {NEXT2(NGL, CLOSE)}:
  (o0, o1) = ow
  (fa, fb) = fr
  next_loop({ALLA}, f0, f1,
    Pw.ord_fed_7(f1, {Os[1]}, {FB[0]}, O, b1, low1, n1, x, y, {WK(1)},
      Pw.ord_fed_6(f0, order, {bt(1)}, O, b0, low0, n0, x, y, {WK(0)}, od)),
""" + ''.join(f"    Wh.in_belt(f{i}, rsI, N, {Q[i]}, {C_[i]}, ew{i}, gn{i}, gp{i}, g{i}, c{i}_, {RR_}, Nat.add(lag, N), {AS[i]}, Fi.fill_in(f{i}, rsI, On.quick(), mI, gI, okI, iI, jI, gn{i}, gp{i}, g{i}, {Q[i]}, ew{i}, N, fq{i}, fg{i}, fn{i}, {('hq', 'hqc')[i]}, {('hmI', 'hmC')[i]}, {('f5', 'f5C')[i]}, {C_[i]}, {RR_}, {AS[i]}, lag, l{i}, c{i}_, b{i}, low{i}, n{i}, o{i}, e{i}, z{i}, i{i}, t{i}, w{i}_)),\n" for i in range(2)) + f"""    {OSA_F})

def next_with({ALL}, +z0: Nat, +z1: Nat, pd: Poured({LA}), ow: Owed({TICK}, {GUA}, c0_, c1_, g0, g1),
  od: {ORD('order', **OPEN)}, i0: {INB(0)}, i1: {INB(1)}, {ITM}, {OS}, {EEL}) -> {GOAL(TICK)}:
  (+f0, v0) = pd
  (+f1, v2) = v0
  (+eq, v3) = v2
  (h0, h1) = v3
  (w0_, ld) = h0
  (w1_, ld1) = h1
  %Equal.sym(G.After, {TICK}, {CLOSE}, eq) : {GOAL('_')}
  %Equal.sym(Nat, {LC(0)}, {m_(0)}, {LQ(0)}) : {NEXT2([owe(0, '_'), owe(1, LC(1))], CLOSE)}
  %Equal.sym(Nat, {LC(1)}, {m_(1)}, {LQ(1)}) : {NEXT2([owe(0, m_(0)), owe(1, '_')], CLOSE)}
  next_from({ALLA}, f0, z0, z1, f1, w0_, w1_, ld,
    (%{LQ(0)} : {OW(lambda i: ['_', m_(1)][i])}
     %{LQ(1)} : {OW(lambda i: [LC(0), '_'][i])}
     %eq : Owed(_, {GUA}, c0_, c1_, g0, g1)
     ow), od, i0, i1, t0, t1, {OSA}, e0, e1)

# ONE TICK OF THE 4x3. The state before is quiet; every inlet owes at most gp afterwards.
def next({ALL}, +qu: Pw.Quiet(tm, {arg(NUMQ)}, ew0, ew1, g0, g1, clock, {arg(QD, **OPEN)}),
  cold: Lo.Cold(Lo.power(late, {T_}), Nat.add(lag, N), tq), ow: Owed({TICK}, {GUA}, c0_, c1_, g0, g1)) -> {GOAL(TICK)}:
  (od, v0) = qu
  (cq, v1) = v0
  (+i0, v2) = v1
  (+i1, v3) = v2
  (lf, v5) = v3
  (o, v6) = v5
  (+pe, v7) = v6
  (kz, v8) = v7
  (+ka, +kb) = kz
  (+lt, v9) = v8
  (fr, v9b) = v9
  (se, v10) = v9b
  (+e0, +e1) = v10
  next_with({ALLA}, {WT_(0)}, {WT_(1)}, poured({arg(LDL, z0=WT_(0), z1=WT_(1))}, okI, paI, skI,
      {', '.join(f'Ne.place_of(b{i}, low{i}, n{i}, rsI, N, {Q[i]}, {C_[i]}, {E0_[i]}, {RR_}, lag, {AS[i]}, i{i})' for i in range(2))}),
    ow, od, i0, i1, {WT_(0).replace('wait_of', 'item_of')}, {WT_(1).replace('wait_of', 'item_of')}, {OSA}, e0, e1)
"""
s = s.replace("  (kz, v8) = v7\n  (+ka, +kb) = kz\n", "  (kz, v8) = v7\n  (+ka, +kb) = kz\n")
if __name__ == '__main__': open('explore/phase/src_bend/WeaverPairNext.bend', 'w').write(s)
