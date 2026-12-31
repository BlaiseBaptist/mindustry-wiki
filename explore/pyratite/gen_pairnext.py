# Writes src_bend/PyraPairNext.bend: a tick takes a quiet state of the 4x3 with two mixers to a quiet state.
import re
from gen_pairwhole import *
from gen_pairfeed import BE, feed
A_ = arg
CDL = [(f'c{i}_', 'Bool') for i in range(3)]; GU = [z for i in range(3) for z in ((f'gn{i}', 'Nat'), (f'gp{i}', 'Nat'))]
CD_, GUA = dec(CDL), arg(GU)
owe = lambda i, e: f'Wh.owes({e}, gn{i}, gp{i}, c{i}_, g{i})'
Q = ('q', 'q', 'qc'); C_ = ('C1', 'C1', 'C2'); HO = ('a', 's', 'c'); X3 = 'LSC'; BL = (6, 7, 8)
GF = [z for i in range(3) for z in ((f'fq{i}', f'T.Le({Q[i]}, Nat.mul(1n+gp{i}, ew{i}))'), (f'fg{i}', f'T.Le(Nat.mul(1n+gp{i}, ew{i}), {Q[i]})'), (f'fn{i}', f'T.Le(N, Nat.mul(gn{i}, ew{i}))'))]
HM = [('hq', 'T.Le(N, q)'), ('hqc', 'T.Le(N, qc)'), ('hmI', 'T.Le(Nat.mul(mI, N), q)'), ('hmC', 'T.Le(Nat.mul(mI, N), qc)'), ('fN', 'T.Le(N, Nat.mul(2n, D))')]
FACT2 = [z for z in FACT if z[0] not in ('fE0', 'fE1', 'fE2', 'fF')]
QHe = lambda gs: arg(ENV[:0]) + 'tm, ' + arg(NUMQ) + ', ' + arg(EW) + ', ' + ', '.join(gs)
NEXT2 = lambda gs, e: f'Pw.Next({QHe(gs)}, B.later(clock), p0, p1, Nat.add(lagS, N), Nat.add(lag, N), {e})'
BD = [z for i in range(3) for z in ((f'b{i}', 'Li.Pos'), (f'low{i}', 'U32'), (f'n{i}', 'Nat'))]
bt = lambda i: f'On.Bt{{b{i}, low{i}, n{i}}}'
OPEN = {X3[i]: bt(i) for i in range(3)}; FB = [f'Fe.belt_of(f{i})' for i in range(3)]; FED = {X3[i]: FB[i] for i in range(3)}
SDX = MX + [('O', 'On.Bt')] + BD + [(n, 'Nat') for n in 'xyz'] + [('order', '+List<Nat>')] + L3
m_ = lambda i: f'Nat.min(Fe.level_of(f{i}), 5n)'
Os = ['order']
for i in range(3): Os.append(f'M.wake(Fe.woke(Fe.went(f{i}), n{i}), {BL[i]}n, {Os[-1]})')
PT = 'Pa.parts(tm, late, ca, cb)'
c_ = lambda s: re.sub(r'\bc([012])\b', r'c\1_', s)
FEED = [c_(feed(b[1], b[2], b[3], b[4], f'c{b[2]}')) for b in BE]
TICK = f'G.tick(G.Plant{{{PT}, Tk.feeds(c0_, c1_, c2_), 0n}}, G.State{{{cells(**OPEN)}, order, [l0, l1, l2], clock, warm, False{{}}}})'
Wn = [W(**{X3[j]: (FB[j] if j < i else bt(j)) for j in range(3)}, todo=Os[i]) for i in range(4)]
RUN = f'G.run(56n, {PT}, {T_}, {Wn[3]})'
CLOSE = f'G.close(G.Pour{{[{m_(0)}, {m_(1)}, {m_(2)}], {RUN}}}, B.later(clock), False{{}})'
ENVA = arg(ENV, t=T_) + ', ' + arg(MX)
def fa(i, st, name):
    o = [(FB[j] if j < i else bt(j)) for j in range(3) if j != i]
    return f'Tk.{name}_{BL[i]}({ENVA}, {o[0]}, {o[1]}, O, x, y, z, {Os[i]}, b{i}, low{i}, n{i}, l{i}, c{i}_, rsI, {st})'
wt = lambda i: f'Fe.Went(rsI, mI, Nat.add(M.ones(c{i}_), l{i}), b{i}, low{i}, n{i}, f{i})'
call = lambda i: f'G.fill({FEED[i]}, {PT}, {T_}, l{i}, {Wn[i]})'
got = lambda i: f'G.Fill{{{m_(i)}, Fe.count_of(f{i}), {Wn[i + 1]}}}'
def motive(i):
    done = ', '.join(m_(j) for j in range(i)); acc = f'G.Pour{{[{done}], {Wn[i]}}}' if i else f'G.Pour{{Nil{{}}, {Wn[0]}}}'
    return f'{{G.close(G.ran({PT}, {T_}, G.pour([{", ".join(FEED[i + 1:])}], {PT}, {T_}, [{", ".join(f"l{j}" for j in range(i + 1, 3))}], G.absorb(_, {acc}))), B.later(clock), False{{}}) == {CLOSE} : G.After}}'
LDL = MID + [('rsI', PG), ('mI', 'Nat')] + CDL + SDX; LD, LA = dec(LDL), arg(LDL)
OKD = [('okI', 'M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{}))')]
KD = [(f'z{i}', 'Nat') for i in range(3)] + [(f'k{i}_', f'Ta.K(rsI, b{i}, low{i}, z{i})') for i in range(3)]
HD, HA = dec(LDL + OKD + KD), arg(LDL + OKD + KD)
F = lambda i: f'+f{i}: Fe.Fr, +q{i}: {{{call(i)} == {got(i)} : G.Fill}}, +h{i}: {wt(i)}'
HEAD = out[:out.index('# From the state of the 4x3')].replace('import ./PyraPairTick', 'import ./PyraPairWhole.bend as Pw\nimport ./PyraNext.bend as Ne\nimport ./Rate.bend as R\nimport ./PyraPairTick')
s = HEAD + f'''# A tick of the 4x3 with two mixers from a quiet state gives a quiet state, when each
# inlet brings what it owes.
# Written by explore/pyratite/gen_pairnext.py and fill.py.

def Owed(+e: G.After, {dec(GU)}, {CD_}, {dec(GD)}) -> Data:
  M.Both(T.Le({owe(0, 'Ne.lev(e, 0n)')}, gp0), M.Both(T.Le({owe(1, 'Ne.lev(e, 1n)')}, gp1), T.Le({owe(2, 'Ne.lev(e, 2n)')}, gp2)))

def On_it(+tm: M.Timing, {dec(NUMQ)}, {dec(EW)}, {dec(GU)}, {CD_}, {dec(GD)}, +clock: Nat, +g0_: U32, +g1_: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Pw.Next(tm, {arg(NUMQ)}, ew0, ew1, ew2, {', '.join(owe(i, f'Ne.lev(e, {i}n)') for i in range(3))}, clock, g0_, g1_, sum0, lag0, e)

# ---- The three feeds ----

# The three belts after the supply, and the tick as the update loop from there.
def Poured({LD}) -> Data:
  Sigma<&2, &2, Fe.Fr, f0 => Sigma<&2, &2, Fe.Fr, f1 => Sigma<&2, &2, Fe.Fr, f2 => M.Both({{{TICK} == {CLOSE} : G.After}}, M.Both({wt(0)}, M.Both({wt(1)}, {wt(2)})))>>>

def poured_3({LD}, {F(0)}, {F(1)}, zz: {fa(2, 'mI', 'Filled')}) -> Poured({LA}):
  (+f2, e2) = zz
  (+q2, +h2) = e2
  (f0, (f1, (f2, ((
    %Equal.sym(G.Fill, {call(0)}, {got(0)}, q0) : {motive(0)}
    %Equal.sym(G.Fill, {call(1)}, {got(1)}, q1) : {motive(1)}
    %Equal.sym(G.Fill, {call(2)}, {got(2)}, q2) : {motive(2)}
    {{==}}), (h0, (h1, h2))))))

def poured_2({HD}, {F(0)}, zz: {fa(1, 'mI', 'Filled')}) -> Poured({LA}):
  (+f1, e1) = zz
  (+q1, +h1) = e1
  poured_3({LA}, f0, q0, h0, f1, q1, h1, {fa(2, 'On.quick(), mI, okI, z2, k2_', 'filled')})

def poured_1({HD}, zz: {fa(0, 'mI', 'Filled')}) -> Poured({LA}):
  (+f0, e0) = zz
  (+q0, +h0) = e0
  poured_2({HA}, f0, q0, h0, {fa(1, 'On.quick(), mI, okI, z1, k1_', 'filled')})

def poured({HD}) -> Poured({LA}):
  poured_1({HA}, {fa(0, 'On.quick(), mI, okI, z0, k0_', 'filled')})

# ---- The tick ----

'''
RL = [(n, 'Nat') for n in ('r0', 'r1', 'm', 'lag', 'lagS')]
ALLL = MID + NUMQ + EW + GU + CDL + GD + FACT2 + GF + HM + SDX + RL; ALL, ALLA = dec(ALLL), arg(ALLL)
E0_ = CR; NEW = [f'Fi.now(Fe.level_of(f{i}), gn{i}, gp{i}, c{i}_, g{i}, {Q[i]}, ew{i})' for i in range(3)]
AS = [f'Nat.add({h}0, {h}1)' for h in HO]; RR_ = f'Nat.mul({RSUM}, D)'
INB = lambda i: f'In.In(rsI, N, {Q[i]}, {C_[i]}, {E0_[i]}, {RR_}, lag, {AS[i]}, 0n, b{i}, low{i}, n{i})'
BB = lambda i: f'Lo.In_b({FB[i]}, rsI, N, {Q[i]}, {C_[i]}, {NEW[i]}, {RR_}, Nat.add(lag, N), {AS[i]}, Or.awake(Lo.nap({FB[i]})))'
LEF = lambda i: f'T.Le({NEW[i]}, Nat.mul(5n, {Q[i]}))'
OW = lambda e: f'M.Both(T.Le({owe(0, e(0))}, gp0), M.Both(T.Le({owe(1, e(1))}, gp1), T.Le({owe(2, e(2))}, gp2)))'
WK = lambda i: f'Tkk.woke_counts(f{i}, rsI, mI, Nat.add(M.ones(c{i}_), l{i}), b{i}, low{i}, n{i}, h{i})'
GOAL = lambda e: f'On_it(tm, {arg(NUMQ)}, ew0, ew1, ew2, {GUA}, c0_, c1_, c2_, g0, g1, g2, B.later(clock), p0, p1, Nat.add(lagS, N), Nat.add(lag, N), {e})'
OSL = [('cq', CAPS, ''), ('lf', LEFTS, ''), ('o', f'Ex.Out(O, rsO, m, Pw.till(clock), 0n)', ''), ('pe', 'Ex.Pend(m, Pw.till(clock), k0, k1, r0, r1, 0n, 0n)', '+'), ('ka', 'Ex.Calm(m, Pw.till(clock), 0n, k0)', '+'), ('kb', 'Ex.Calm(m, Pw.till(clock), 0n, k1)', '+'), ('lt', 'T.Le(lag, top)', '+'),
  ('cold', f'Lo.Cold(Lo.power(late, {T_}), Nat.add(lag, N), top)', ''), ('se', SELL(), '')]
OS = ', '.join(f'{p}{n}: {t}' for n, t, p in OSL); OSA = ', '.join(n for n, _, _ in OSL)
NGL = [owe(i, m_(i)) for i in range(3)]
LSM = f'[{m_(0)}, {m_(1)}, {m_(2)}]'
LC = lambda i: f'Ne.lev({CLOSE}, {i}n)'
LQ = lambda i: f'Ne.lev_eq({RUN}, {LSM}, B.later(clock), {i}n)'
EN2 = 'Pw.till(B.later(clock))'
CTX3 = arg(ENV + NUM, t=T_, e=EN2, E0=NEW[0], E1=NEW[1], E2=NEW[2], g0='p0', g1='p1', sum0='Nat.add(lagS, N)', lag0='Nat.add(lag, N)')
FAC3 = arg(FACT, fE0='y0', fE1='y1', fE2='y2', fF='Pw.till_fire(clock, warm)')
ST3 = 'Iv.St{' + arg(ST, L=FB[0], S=FB[1], C=FB[2], done='Nil{}', todo=Os[3], sold='0n', m='Pw.m_on(m, Pw.till(clock))', lag='Nat.add(lag, N)', lagS='Nat.add(lagS, N)', w0='0n', w1='0n', ua='1n', ub='1n', ul=f'Or.awake(Lo.nap({FB[0]}))', us=f'Or.awake(Lo.nap({FB[1]}))', uc=f'Or.awake(Lo.nap({FB[2]}))', uo='Or.awake(Lo.nap(O))') + '}'
EEL = ', '.join(f'+e{i}: T.Le({E0_[i]}, Nat.mul(5n, {Q[i]}))' for i in range(3))
s += f"""def next_loop({ALL}, +f0: Fe.Fr, +f1: Fe.Fr, +f2: Fe.Fr, od: {ORD(Os[3], **FED)}, i0: M.Both({BB(0)}, {LEF(0)}), i1: M.Both({BB(1)}, {LEF(1)}), i2: M.Both({BB(2)}, {LEF(2)}), {OS}) -> {NEXT2(NGL, CLOSE)}:
  (j0, y00) = i0
  (j1, y11) = i1
  (j2, y22) = i2
  +y0 = {{y00 : {LEF(0)}}}
  +y1 = {{y11 : {LEF(1)}}}
  +y2 = {{y22 : {LEF(2)}}}
  Pw.ended({arg(ENV, t=T_)}, {arg(NUMQ)}, ew0, ew1, ew2, {', '.join(NGL)}, p0, p1, Nat.add(lagS, N), Nat.add(lag, N), B.later(clock), {m_(0)}, {m_(1)}, {m_(2)}, y0, y1, y2, {RUN},
    Pl.loop(56n, {CTX3}, {FAC3}, {ST3},
      Pw.begun({arg(MID + NUMQ)}, {', '.join(NEW)}, {arg(QB, L=FB[0], S=FB[1], C=FB[2], order=Os[3])}, iO, jO, fN, od, cq, j0, j1, j2, lf, o, pe, ka, kb, lt, cold, se)))

def next_from({ALL}, +f0: Fe.Fr, +f1: Fe.Fr, +f2: Fe.Fr, +h0: {wt(0)}, +h1: {wt(1)}, +h2: {wt(2)}, ow: {OW(m_)},
  od: {ORD('order', **OPEN)}, i0: {INB(0)}, i1: {INB(1)}, i2: {INB(2)}, {OS}, {EEL}) -> {NEXT2(NGL, CLOSE)}:
  (o0, r1_) = ow
  (o1, o2) = r1_
  next_loop({ALLA}, f0, f1, f2,
    Pw.ord_fed_8(f2, {Os[2]}, {FB[0]}, {FB[1]}, O, b2, low2, n2, x, y, z, {WK(2)},
      Pw.ord_fed_7(f1, {Os[1]}, {FB[0]}, {bt(2)}, O, b1, low1, n1, x, y, z, {WK(1)},
        Pw.ord_fed_6(f0, order, {bt(1)}, {bt(2)}, O, b0, low0, n0, x, y, z, {WK(0)}, od))),
""" + ''.join(f"    Wh.in_belt(f{i}, rsI, N, {Q[i]}, {C_[i]}, ew{i}, gn{i}, gp{i}, g{i}, c{i}_, {RR_}, Nat.add(lag, N), {AS[i]}, Fi.fill_in(f{i}, rsI, On.quick(), mI, okI, iI, jI, gn{i}, gp{i}, g{i}, {Q[i]}, ew{i}, N, fq{i}, fg{i}, fn{i}, {('hq', 'hq', 'hqc')[i]}, {('hmI', 'hmI', 'hmC')[i]}, {C_[i]}, {RR_}, {AS[i]}, lag, l{i}, c{i}_, b{i}, low{i}, n{i}, o{i}, e{i}, i{i}, h{i})),\n" for i in range(3)) + f"""    {OSA})

def next_with({ALL}, pd: Poured({LA}), ow: Owed({TICK}, {GUA}, c0_, c1_, c2_, g0, g1, g2),
  od: {ORD('order', **OPEN)}, i0: {INB(0)}, i1: {INB(1)}, i2: {INB(2)}, {OS}, {EEL}) -> {GOAL(TICK)}:
  (+f0, v0) = pd
  (+f1, v1) = v0
  (+f2, v2) = v1
  (+eq, v3) = v2
  (h0, v4) = v3
  (h1, h2) = v4
  %Equal.sym(G.After, {TICK}, {CLOSE}, eq) : {GOAL('_')}
  %Equal.sym(Nat, {LC(0)}, {m_(0)}, {LQ(0)}) : {NEXT2([owe(0, '_'), owe(1, LC(1)), owe(2, LC(2))], CLOSE)}
  %Equal.sym(Nat, {LC(1)}, {m_(1)}, {LQ(1)}) : {NEXT2([owe(0, m_(0)), owe(1, '_'), owe(2, LC(2))], CLOSE)}
  %Equal.sym(Nat, {LC(2)}, {m_(2)}, {LQ(2)}) : {NEXT2([owe(0, m_(0)), owe(1, m_(1)), owe(2, '_')], CLOSE)}
  next_from({ALLA}, f0, f1, f2, h0, h1, h2,
    (%{LQ(0)} : {OW(lambda i: ['_', m_(1), m_(2)][i])}
     %{LQ(1)} : {OW(lambda i: [LC(0), '_', m_(2)][i])}
     %{LQ(2)} : {OW(lambda i: [LC(0), LC(1), '_'][i])}
     %eq : Owed(_, {GUA}, c0_, c1_, c2_, g0, g1, g2)
     ow), od, i0, i1, i2, {OSA}, e0, e1, e2)

# ONE TICK OF THE 4x3. The state before is quiet; every inlet owes at most gp afterwards.
def next({ALL}, +qu: Pw.Quiet(tm, {arg(NUMQ)}, ew0, ew1, ew2, g0, g1, g2, clock, {arg(QD, **OPEN)}),
  cold: Lo.Cold(Lo.power(late, {T_}), Nat.add(lag, N), top), ow: Owed({TICK}, {GUA}, c0_, c1_, c2_, g0, g1, g2)) -> {GOAL(TICK)}:
  (od, v0) = qu
  (cq, v1) = v0
  (+i0, v2) = v1
  (+i1, v3) = v2
  (+i2, v4) = v3
  (lf, v5) = v4
  (o, v6) = v5
  (+pe, v7) = v6
  (kz, v8) = v7
  (+ka, +kb) = kz
  (+lt, v9) = v8
  (se, v10) = v9
  (+e0, v11) = v10
  (+e1, +e2) = v11
  next_with({ALLA}, poured({LA}, okI, {', '.join(f'Ne.wait_of(b{i}, low{i}, n{i}, rsI, N, {Q[i]}, {C_[i]}, {E0_[i]}, {RR_}, lag, {AS[i]}, i{i})' for i in range(3))},
      {', '.join(f'Ne.place_of(b{i}, low{i}, n{i}, rsI, N, {Q[i]}, {C_[i]}, {E0_[i]}, {RR_}, lag, {AS[i]}, i{i})' for i in range(3))}),
    ow, od, i0, i1, i2, {OSA}, e0, e1, e2)
"""
s = s.replace("  (kz, v8) = v7\n  (+ka, +kb) = kz\n", "  (kz, v8) = v7\n  (+ka, +kb) = kz\n")
if __name__ == '__main__': open('explore/pyratite/src_bend/PyraPairNext.bend', 'w').write(s)
