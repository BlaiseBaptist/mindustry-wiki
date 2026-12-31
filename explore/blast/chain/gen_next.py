# Writes model/BlastChainNext.bend: a tick of the 4x3 takes a quiet state to a quiet state.
from gen_whole import *
from gen_feed import feedt, INLETS
R4 = range(4)
GU = ', '.join(f'+gn{i}: Nat, +gp{i}: Nat' for i in R4); GUA = A(GU); CDD = ', '.join(f'+c{i}: Bool' for i in R4); CDA = A(CDD)
MAXW = {X: LN[X][2] for X in INL}; Q = {X: LN[X][4] for X in INL}
GF = ', '.join(f'+fq{i}: T.Le({Q[X]}, Nat.mul(1n+gp{i}, ew{i})), +fg{i}: T.Le(Nat.mul(1n+gp{i}, ew{i}), {Q[X]}), +fn{i}: T.Le(N, Nat.mul(gn{i}, ew{i})), +hq{i}: T.Le(N, {Q[X]}), +hm{i}: T.Le(Nat.mul({MAXW[X]}, N), {Q[X]})' for i, X in enumerate(INL))
FACTQ = [z for z in FACT if not z[0].startswith('fE') and z[0] != 'fg']
owe = lambda i, e: f'Pw.owes({e}, gn{i}, gp{i}, c{i}, g{i})'
OW = lambda e: both([f'T.Le({owe(i, e(i))}, gp{i})' for i in R4])
NEXTQ = lambda gs, pr, e, clk='clock': f'Wh.Next({A(ENV)}, {clk}, {NA}, Sa, m0, {EWA}, {gs}, {pr}, {e})'
P0A = 'n0P, n0B, p0P, p0B'
BD = ', '.join(f'+b{i}: Li.Pos, +low{i}: U32, +n{i}: Nat' for i in R4); bt = lambda i: f'On.Bt{{b{i}, low{i}, n{i}}}'
BTS = {X: bt(i) for i, X in enumerate(INL)}
SDT = f'{MIXD}, +O: On.Bt, {BD}, {XS}, +order: +List<Nat>, {LV}'
FB = {X: f'Fe.belt_of(f{i})' for i, X in enumerate(INL)}
stage = lambda k: {X: (FB[X] if i < k else bt(i)) for i, X in enumerate(INL)}
def OR(k): return 'order' if k == 0 else f'M.wake(Fe.woke(Fe.went(f{k-1}), n{k-1}), {IDX[INL[k-1]]}n, {OR(k-1)})'
PARTS = 'Cs.parts(tm, late, np, nb)'
TICK = f'G.tick(G.Plant{{{PARTS}, Bf.feeds({CDA}), 0n}}, G.State{{{cells(**BTS)}, order, [{LVA}], clock, warm, False{{}}}})'
Wn = [W(OR(k), **stage(k)) for k in range(5)]
m = lambda i: f'Nat.min(Fe.level_of(f{i}), 5n)'
RUN = f'G.run(60n, {PARTS}, {TK}, {Wn[4]})'; LSM = f"[{', '.join(m(i) for i in R4)}]"
CLOSE = f'G.close(G.Pour{{{LSM}, {RUN}}}, B.later(clock), False{{}})'
def FARG(i):
    X = INL[i]; st = stage(i); oth = [k for k in BELTS if k != X]
    return f"{A(ENV)}, {TK}, {A(MIXD)}, {', '.join(st.get(k, k) for k in oth)}, {A(XS)}, {OR(i)}, b{i}, low{i}, n{i}, l{i}, c{i}, {LN[X][1]}"
FILL = [f'Bf.Filled_{IDX[X]}({FARG(i)}, {MAXW[X]})' for i, X in enumerate(INL)]
FD = [f'Bf.filled_{IDX[X]}({FARG(i)}, {LN[X][3]}, {MAXW[X]}, ok{LN[X][1][2]}, w{i}, k{i})' for i, X in enumerate(INL)]
wt = lambda i: f'Fe.Went({LN[INL[i]][1]}, {MAXW[INL[i]]}, Nat.add(M.ones(c{i}), l{i}), b{i}, low{i}, n{i}, f{i})'
BK = dict(INLETS); feed = lambda i: feedt(INL[i], BK[INL[i]], f'R.Rate{{M.ones(c{i}), 0n}}')
call = lambda i: f'G.fill({feed(i)}, {PARTS}, {TK}, l{i}, {Wn[i]})'
got = lambda i: f'G.Fill{{{m(i)}, Fe.count_of(f{i}), {Wn[i + 1]}}}'
def motive(i):
    # G.pour keeps the levels reversed or not: like BlastNext, through absorb
    acc = f"G.Pour{{[{', '.join(m(j) for j in range(i))}], {Wn[i]}}}"
    return f'{{G.close(G.ran({PARTS}, {TK}, G.pour([{", ".join(feed(j) for j in range(i+1, 4))}], {PARTS}, {TK}, [{", ".join(f"l{j}" for j in range(i+1, 4))}], G.absorb(_, {acc}))), B.later(clock), False{{}}) == {CLOSE} : G.After}}'
PGS = '+rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +mS: Nat, +mK: Nat'
LD = f'{ENV}, +clock: Nat, +warm: Bool, {PGS}, {CDD}, {SDT}'; LA = A(LD)
KD = ', '.join(f'+w{i}: Nat' for i in R4) + ', ' + ', '.join(f'+k{i}: Ta.K({LN[X][1]}, b{i}, low{i}, w{i})' for i, X in enumerate(INL))
OKD = '+okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okK: M.Yes(Ta.pages_fine(rsK, rsK, On.quick(), mK, True{}))'
HD = f'{LD}, {OKD}, {KD}'; HA = A(HD)
PRE = f'{ENV}, +clock: Nat, +warm: Bool, {NUM}, +Sa: Nat, +m0: Nat, {EW}, {GU}, {CDD}, {GD}'
ALL = f'{PRE}, {dc(FACTQ)}, {GF}, {SDT}, {GH}'; ALLA = A(ALL)
if __name__ == '__main__':
    s = IMP.replace('IMPORTS', 'import ./BlastChainWhole.bend as Wh') + f'''# A tick of the 4x3 of BlastChainPlant.bend from a quiet state gives a quiet state, when each
# inlet brings what it owes. Written by explore/blast/chain/gen_next.py.

def Owed(+e: G.After, {GU}, {CDD}, {GD}) -> Data:
  {OW(lambda i: f'Pn.lev(e, {i}n)')}

def On_it({ENV}, +clock: Nat, {NUM}, +Sa: Nat, +m0: Nat, {EW}, {GU}, {CDD}, {GD}, +n0P: Nat, +n0B: Nat, +p0P: U32, +p0B: U32, +e: G.After) -> Data:
  {NEXTQ(', '.join(owe(i, f'Pn.lev(e, {i}n)') for i in R4), P0A, 'e')}

# ---- The four feeds ----

# The belts after the supply, and the tick as the update loop from there.
def Poured({LD}) -> Data:
  {''.join(f'Sigma<&2, &2, Fe.Fr, f{i} => ' for i in R4)}{both([f'{{{TICK} == {CLOSE} : G.After}}'] + [wt(i) for i in R4])}>>>>

'''
    pre = lambda k: ''.join(f', +f{j}: Fe.Fr, +q{j}: {{{call(j)} == {got(j)} : G.Fill}}, +h{j}: {wt(j)}' for j in range(k)); prea = lambda k: ''.join(f', f{j}, q{j}, h{j}' for j in range(k))
    for k in (3, 2, 1, 0):
        s += f'''def poured_{k}({HD}{pre(k)}, z: {FILL[k]}) -> Poured({LA}):
  (+f{k}, zz) = z
  (+q{k}, +h{k}) = zz
'''
        if k == 3:
            s += '  (f0, (f1, (f2, (f3, ((\n' + ''.join(f'    %Equal.sym(G.Fill, {call(i)}, {got(i)}, q{i}) : {motive(i)}\n' for i in R4) + '    {==}), (h0, (h1, (h2, h3))))))))\n\n'
        else: s += f'  poured_{k+1}({HA}{prea(k+1)}, {FD[k+1]})\n\n'
    s += f'def poured({HD}) -> Poured({LA}):\n  poured_0({HA}, {FD[0]})\n\n'
    NEW = lambda i: f'Fi.now(Fe.level_of(f{i}), gn{i}, gp{i}, c{i}, g{i}, {Q[INL[i]]}, ew{i})'
    LG = lambda k: f'Nat.add({lag(k)}, N)'
    INN = lambda i: (lambda X: f'In.In({LN[X][1]}, N, {Q[X]}, {LN[X][5]}, {CR(X)}, Nat.mul(r{LN[X][7]}, J), {lag(LN[X][7])}, {LN[X][0]}, 0n, b{i}, low{i}, n{i})')(INL[i])
    BB = lambda i: INB(INL[i], NEW(i), LG(LN[INL[i]][7]), f'Or.awake(Lo.nap({FB[INL[i]]}))', FB[INL[i]])
    LEF = lambda i: f'T.Le({NEW(i)}, {Q5(INL[i])})'
    PR = 'nP, nB, pP, pB'
    WK = lambda i: f'Tk.woke_counts(f{i}, {LN[INL[i]][1]}, {MAXW[INL[i]]}, Nat.add(M.ones(c{i}), l{i}), b{i}, low{i}, n{i}, h{i})'
    GOAL = lambda e: f"On_it({A(ENV)}, clock, {NA}, Sa, m0, {EWA}, {GUA}, {CDA}, {GDA}, {PR}, {e})"
    GOALM = lambda gs: NEXTQ(', '.join(gs), PR, CLOSE)
    NGL = [owe(i, m(i)) for i in R4]; LC = lambda i: f'Pn.lev({CLOSE}, {i}n)'; LQ = lambda i: f'Pn.lev_eq({RUN}, {LSM}, B.later(clock), {i}n)'
    q = QUIET()
    OS = f"hgP: {GHO[0]}, hgB: {GHO[1]}, +tP1: {q[7]}, +tB1: {q[8]}, hc: {q[9]}, hk: {q[10]}, hp: {q[11]}, ho: {q[12]}, hd: {q[13]}, hcP: Lo.Cold(Lo.power(late, {TK}), {lag('P', SN)}, topP), hcB: Lo.Cold(Lo.power(late, {TK}), {lag('B', SN)}, topB)"; OSA = 'hgP, hgB, tP1, tB1, hc, hk, hp, ho, hd, hcP, hcB'
    EB = ', '.join(f'+ee{i}: T.Le({CR(X)}, {Q5(X)})' for i, X in enumerate(INL))
    E_ = {f'E{X}': NEW(i) for i, X in enumerate(INL)}
    LPN = LP(**E_, **STARTG)
    FAN = ', '.join({**{f'fE{X}': f'z{i}' for i, X in enumerate(INL)}, 'fg': 'Ws.dial_low(clock)'}.get(n, n) for n, _ in FACT)
    CTA = A(CTX)
    s += f'''# ---- The tick ----

def next_loop({ALL}, {', '.join(f'+f{i}: Fe.Fr' for i in R4)}, od: {ORD(OR(4), **FB)}, {', '.join(f'j{i}: M.Both({BB(i)}, {LEF(i)})' for i in R4)}, {OS}) -> {GOALM(NGL)}:
''' + ''.join(f'  (y{i}, zz{i}) = j{i}\n' for i in R4) + ''.join(f'  +z{i} = {{zz{i} : {LEF(i)}}}\n' for i in R4) + f'''  Wh.ended({CTA}, {EWA}, {', '.join(NGL)}, {PR}, {', '.join(m(i) for i in R4)}, z0, z1, z2, z3, {RUN},
    Bm.loop(60n, {LPN}, {FAN}, {ST(OR(4), **FB)},
      Wh.begun({CTA}, {', '.join(E_['E' + X] for X in 'SKLD')}, {', '.join({**FB, 'todo': OR(4)}.get(n, n) for n in names(f'{MIXD}, {BT}, {XS}, +todo: +List<Nat>, {GH}'))}, od, y0, y1, y2, y3, hgP, hgB, tP1, tB1, hcP, hcB, hc, hk, hp, ho, hd)))

def next_from({ALL}, {', '.join(f'+f{i}: Fe.Fr' for i in R4)}, {', '.join(f'+h{i}: {wt(i)}' for i in R4)}, ow: {OW(m)},
  od: {ORD('order', **BTS)}, {', '.join(f'i{i}: {INN(i)}' for i in R4)}, {OS}, {EB}) -> {GOALM(NGL)}:
  (o0, oo1) = ow
  (o1, oo2) = oo1
  (o2, o3) = oo2
  next_loop({ALLA}, f0, f1, f2, f3,
'''
    def fed(k):
        if k < 0: return 'od'
        X = INL[k]; st = stage(k); oth = [z for z in BELTS if z != X]
        return f"Wh.ord_fed_{IDX[X]}(f{k}, {OR(k)}, {', '.join(st.get(z, z) for z in oth)}, {A(XS)}, b{k}, low{k}, n{k}, {WK(k)},\n      {fed(k-1)})"
    s += f'    {fed(3)},\n'
    for i, X in enumerate(INL):
        c, rs, mx, sp, q_, C, E, mk = LN[X]; T_ = rs[2]
        s += f"    Pw.in_belt(f{i}, {rs}, N, {q_}, {C}, ew{i}, gn{i}, gp{i}, g{i}, c{i}, Nat.mul(r{mk}, J), {LG(mk)}, {c}, Fi.fill_in(f{i}, {rs}, {sp}, {mx}, ok{T_}, i{T_}, j{T_}, gn{i}, gp{i}, g{i}, {q_}, ew{i}, N, fq{i}, fg{i}, fn{i}, hq{i}, hm{i}, {C}, Nat.mul(r{mk}, J), {c}, {lag(mk)}, l{i}, c{i}, b{i}, low{i}, n{i}, o{i}, ee{i}, i{i}, h{i})),\n"
    s += f'    {OSA})\n\n'
    ln_ = lambda i, mk: None
    s += f'''def next_with({ALL}, pd: Poured({LA}), ow: Owed({TICK}, {GUA}, {CDA}, {GDA}), od: {ORD('order', **BTS)}, {', '.join(f'i{i}: {INN(i)}' for i in R4)}, {OS}, {EB}) -> {GOAL(TICK)}:
  (+f0, r0) = pd
  (+f1, r1) = r0
  (+f2, r2) = r1
  (+f3, r3) = r2
  (+eq, r4) = r3
  (h0, r5) = r4
  (h1, r6) = r5
  (h2, h3) = r6
  %Equal.sym(G.After, {TICK}, {CLOSE}, eq) : {GOAL('_')}
''' + ''.join(f"  %Equal.sym(Nat, {LC(i)}, {m(i)}, {LQ(i)}) : {GOALM([owe(j, m(j) if j < i else '_' if j == i else LC(j)) for j in R4])}\n" for i in R4) + f'''  next_from({ALLA}, f0, f1, f2, f3, h0, h1, h2, h3,
    (''' + ''.join(f"%{LQ(i)} : {OW(lambda j: LC(j) if j < i else '_' if j == i else m(j))}\n     " for i in R4) + f'''%eq : Owed(_, {GUA}, {CDA}, {GDA})
     ow), od, i0, i1, i2, i3, {OSA}, ee0, ee1, ee2, ee3)

# ONE TICK OF THE 4x3. The state before is quiet; every inlet owes at most gp afterwards.
def next({ALL}, +qu: Wh.Quiet(tm, {NA}, {EWA}, {GDA}, Sa, m0, clock, {', '.join(BTS.get(n, n) for n in names(QD))}),
  hcP: Lo.Cold(Lo.power(late, {TK}), {lag('P', SN)}, topP), hcB: Lo.Cold(Lo.power(late, {TK}), {lag('B', SN)}, topB), ow: Owed({TICK}, {GUA}, {CDA}, {GDA})) -> {GOAL(TICK)}:
{opn('qu', ['od', '+i0', '+i1', '+i2', '+i3', 'hgP', 'hgB', '+tP1', '+tB1', 'hc', 'hk', 'hp', 'ho', 'hd', '+ee0', '+ee1', '+ee2', 'ee3'])}  next_with({ALLA}, poured({LA}, okS, okK, '''
    ar4 = lambda i: (lambda X: f'b{i}, low{i}, n{i}, {LN[X][1]}, N, {Q[X]}, {LN[X][5]}, {CR(X)}, Nat.mul(r{LN[X][7]}, J), {lag(LN[X][7])}, {LN[X][0]}, i{i}')(INL[i])
    s += ', '.join(f'Pn.wait_of({ar4(i)})' for i in R4) + ', ' + ', '.join(f'Pn.place_of({ar4(i)})' for i in R4) + f'''),
    ow, od, i0, i1, i2, i3, {OSA}, ee0, ee1, ee2, ee3)
'''
    write('BlastChainNext', s)
