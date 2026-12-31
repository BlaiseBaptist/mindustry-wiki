# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_next.py.
# Writes explore/phase/src_bend/WeaverNext.bend: a tick takes a quiet state to a quiet state.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
g = {'__file__': f'{HERE}/gen_whole.py'}
exec(open(f'{HERE}/gen_whole.py').read(), g)
globals().update({k: g[k] for k in ('CTX', 'FACTS2', 'BE', 'names', 'A', 'NUM', 'ENV', 'EW', 'GD', 'MX', 'W', 'cells', 'ORD', 'AW', 'NAPS', 'LOOPN', 'BO', 'ORDER3', 'INV') if k in g})
LOOPN = g['g']['LOOPN']; feed = g['g']['feed']
s = open(f'{HERE}/src_bend/WeaverWhole.bend').read()
s = s[:s.index('# From the state')].replace('import ./Rate', 'import ./WeaverWhole.bend as Wh\nimport ./Rate') + '''# A tick of the 4x2 from a quiet state gives a quiet state, when each inlet brings
# what it owes. Written by explore/phase/gen_next.py and fill.py.

# What each inlet owes after the tick e, given that it owed g0, g1 before.
def lev(e: G.After, i: Nat) -> Nat:
  match e:
    case G.After{q, sold}:
      S.nth_nat(L.levels_of(q), i)

'''
GU = ', '.join(f'+gn{i}: Nat, +gp{i}: Nat' for i in range(2)); GUA = A(GU)
CD = '+c0: Bool, +c1: Bool'
GF = ', '.join(f'+fq{i}: T.Le({q}, Nat.mul(1n+gp{i}, ew{i})), +fg{i}: T.Le(Nat.mul(1n+gp{i}, ew{i}), {q}), +fn{i}: T.Le(N, Nat.mul(gn{i}, ew{i}))' for i, q in enumerate(('q', 'qc')))
HM = '+gI: Nat, +gS: Nat, +skI: M.Yes(St.pages_step(rsI, rsI, gI)), +skS: M.Yes(St.pages_step(rsS, rsS, gS)), +hq: T.Le(N, q), +hqc: T.Le(N, qc), +hgI: T.Le(Nat.mul(gI, N), q), +hgS: T.Le(Nat.mul(gS, N), qc)'
owe = lambda i, e: f'Wh.owes({e}, gn{i}, gp{i}, c{i}, g{i})'
s += f'''def Owed(+e: G.After, {GU}, {CD}, {GD}) -> Data:
  M.Both(T.Le({owe(0, 'lev(e, 0n)')}, gp0), T.Le({owe(1, 'lev(e, 1n)')}, gp1))

def On_it(+tm: M.Timing, {NUM}, {EW}, {GU}, {CD}, {GD}, +clock: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Wh.Next(tm, {A(NUM)}, ew0, ew1, {', '.join(owe(i, f'lev(e, {i}n)') for i in range(2))}, clock, p0, sum0, lag0, e)

'''
TK = 'B.tick_of(B.later(clock), warm)'
# ---- the state with its three inlet belts open ----
BD = ', '.join(f'+b{i}: Li.Pos, +low{i}: U32, +n{i}: Nat' for i in range(2))
bt = lambda i: f'On.Bt{{b{i}, low{i}, n{i}}}'
OPEN = dict(S=bt(1), L=bt(0))
SD = f'{MX}, +O: On.Bt, {BD}, +x: Nat, +y: Nat, +order: +List<Nat>, +l0: Nat, +l1: Nat'
FED = dict(S='Fe.belt_of(f1)', L='Fe.belt_of(f0)')
O1 = 'M.wake(Fe.woke(Fe.went(f0), n0), 2n, order)'; O2 = f'M.wake(Fe.woke(Fe.went(f1), n1), 1n, {O1})'
m = lambda i: f'Nat.min(Fe.level_of(f{i}), 5n)'
PARTS = 'Se.parts(tm, late, codes)'
TICK = f'G.tick(G.Plant{{{PARTS}, Tk.feeds(c0, c1), 0n}}, G.State{{{cells(**OPEN)}, order, [l0, l1], clock, warm, False{{}}}})'
CLOSE = f'G.close(G.Pour{{[{m(0)}, {m(1)}], G.run(32n, {PARTS}, {TK}, {W(FED["S"], FED["L"], O2)})}}, B.later(clock), False{{}})'
ENVA = f'tm, late, codes, {TK}, a, s, p, tn'
FILL = {0: f'Tk.Filled_2({ENVA}, {bt(1)}, O, x, y, order, b0, low0, n0, l0, c0, rsI, mI, gI, w0)',
        1: f'Tk.Filled_1({ENVA}, O, {FED["L"]}, x, y, {O1}, b1, low1, n1, l1, c1, rsS, mS, gS, w1)'}
wt = lambda i: f'Fe.Went({"rsS" if i == 1 else "rsI"}, {"mS" if i == 1 else "mI"}, {"gS" if i == 1 else "gI"}, w{i}, Nat.add(M.ones(c{i}), l{i}), b{i}, low{i}, n{i}, f{i})'
FEED = [feed(b[1], b[2], b[3], b[4], f'c{b[2]}') for b in BE]
Wn = [W(OPEN['S'], OPEN['L'], 'order'), W(OPEN['S'], FED['L'], O1), W(FED['S'], FED['L'], O2)]
call = lambda i: f'G.fill({FEED[i]}, {PARTS}, {TK}, l{i}, {Wn[i]})'
got = lambda i: f'G.Fill{{{m(i)}, Fe.count_of(f{i}), {Wn[i + 1]}}}'
def motive(i):
    done = ', '.join(m(j) for j in range(i)); acc = f'G.Pour{{[{done}], {Wn[i]}}}' if i else f'G.Pour{{Nil{{}}, {Wn[0]}}}'
    return f'{{G.close(G.ran({PARTS}, {TK}, G.pour([{", ".join(FEED[i + 1:])}], {PARTS}, {TK}, [{", ".join(f"l{j}" for j in range(i + 1, 2))}], G.absorb(_, {acc}))), B.later(clock), False{{}}) == {CLOSE} : G.After}}'
LD = f'{ENV}, +clock: Nat, +warm: Bool, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +mI: Nat, +mS: Nat, +gI: Nat, +gS: Nat, +w0: Nat, +w1: Nat, {CD}, {SD}'; LA = A(LD)
OKD = '+okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +skI: M.Yes(St.pages_step(rsI, rsI, gI)), +skS: M.Yes(St.pages_step(rsS, rsS, gS))'
KD = '+k0: Ta.K(rsI, b0, low0, w0), +k1: Ta.K(rsS, b1, low1, w1)'
HD = f'{LD}, {OKD}, {KD}'; HA = A(HD)
F = lambda i: f'+f{i}: Fe.Fr, +q{i}: {{{call(i)} == {got(i)} : G.Fill}}, +h{i}: {wt(i)}'
s += f'''# ---- The two feeds ----

# The two belts after the supply, and the tick as the update loop from there.
def Poured({LD}) -> Data:
  Sigma<&2, &2, Fe.Fr, f0 => Sigma<&2, &2, Fe.Fr, f1 => M.Both({{{TICK} == {CLOSE} : G.After}}, M.Both({wt(0)}, {wt(1)}))>>

def poured_2({LD}, {F(0)}, z1: {FILL[1]}) -> Poured({LA}):
  (+f1, e1) = z1
  (+q1, +h1) = e1
  (f0, (f1, ((
    %Equal.sym(G.Fill, {call(0)}, {got(0)}, q0) : {motive(0)}
    %Equal.sym(G.Fill, {call(1)}, {got(1)}, q1) : {motive(1)}
    {{==}}), (h0, h1))))

def poured_1({HD}, z0: {FILL[0]}) -> Poured({LA}):
  (+f0, e0) = z0
  (+q0, +h0) = e0
  poured_2({LA}, f0, q0, h0, Tk.filled_1({ENVA}, O, {FED["L"]}, x, y, {O1}, b1, low1, n1, l1, c1, rsS, On.slow(), mS, okS, gS, skS, w1, k1))

def poured({HD}) -> Poured({LA}):
  poured_1({HA}, Tk.filled_2({ENVA}, {bt(1)}, O, x, y, order, b0, low0, n0, l0, c0, rsI, On.quick(), mI, okI, gI, skI, w0, k0))

'''

# ---- The tick ----
PRE = f'{ENV}, +clock: Nat, +warm: Bool, {NUM}, {EW}, {GU}, {CD}, {GD}'
ALL = f'{PRE}, {FACTS2}, {GF}, {HM}, {SD}, +r: Nat, +lag: Nat, +lagS: Nat'; ALLA = A(ALL)
Q = ('q', 'qc'); C_ = ('C1', 'C2'); RS = ('rsI', 'rsS'); MS = ('mI', 'mS'); GS_ = ('gI', 'gS'); SK = ('skI', 'skS'); SPD = ('On.quick()', 'On.slow()'); OK = ('okI', 'okS'); II = ('iI', 'iS'); JJ = ('jI', 'jS'); HO = ('a', 's'); HQ = ('hq', 'hqc'); HMM = ('hgI', 'hgS'); H5 = ('f5I', 'f5S')
E0_ = [f'Cr.credit(l{i}, g{i}, {Q[i]}, ew{i})' for i in range(2)]
NEW = [f'Fi.now(Fe.level_of(f{i}), gn{i}, gp{i}, c{i}, g{i}, {Q[i]}, ew{i})' for i in range(2)]
INB = lambda i: f'In.In({RS[i]}, N, {Q[i]}, {C_[i]}, {E0_[i]}, Nat.mul(r, D), lag, {HO[i]}, 0n, b{i}, low{i}, n{i})'
FB = [f'Fe.belt_of(f{i})' for i in range(2)]
BB = lambda i: f'Lo.In_b({FB[i]}, {RS[i]}, N, {Q[i]}, {C_[i]}, {NEW[i]}, Nat.mul(r, D), Nat.add(lag, N), {HO[i]}, Or.awake(Lo.nap({FB[i]})))'
LEF = lambda i: f'T.Le({NEW[i]}, Nat.mul(5n, {Q[i]}))'
OW = lambda e: 'M.Both(' + f'T.Le({owe(0, e(0))}, gp0), T.Le({owe(1, e(1))}, gp1))'
ORD0 = ORD('order', **OPEN)
WAIT = lambda i: f'wait_of(b{i}, low{i}, n{i}, {RS[i]}, N, {Q[i]}, {C_[i]}, {E0_[i]}, Nat.mul(r, D), lag, {HO[i]}, i{i})'
WK = lambda i: f'Tk.woke_counts(f{i}, {RS[i]}, {MS[i]}, {GS_[i]}, w{i}, Nat.add(M.ones(c{i}), l{i}), b{i}, low{i}, n{i}, h{i})'
GOAL = lambda e: f'On_it(tm, {A(NUM)}, ew0, ew1, {GUA}, c0, c1, g0, g1, B.later(clock), p, Nat.add(lagS, N), Nat.add(lag, N), {e})'
OS = f'o1: Lo.Out(O, rsO, r, 0n, 0n), +lt: T.Le(lag, top), cold: Lo.Cold(Lo.power(late, {TK}), Nat.add(lag, N), top), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V)'
LOOPARG = {'t': TK, 'E0': NEW[0], 'E1': NEW[1], 'p0': 'p', 'sum0': 'Nat.add(lagS, N)', 'lag0': 'Nat.add(lag, N)', 'fE0': 'z0', 'fE1': 'z1'}
LA_ = ', '.join(LOOPARG.get(n, n) for n in LOOPN)
CTXT = ', '.join(TK if n == 't' else n for n in names(CTX))
NG = ', '.join(owe(i, m(i)) for i in range(2))
STATE3 = f'Lo.St{{a, s, p, tn, {FB[1]}, O, {FB[0]}, x, y, Nil{{}}, {O2}, 0n, r, Nat.add(lag, N), Nat.add(lagS, N), 0n, 1n, Or.awake(Lo.nap({FB[1]})), Or.awake(Lo.nap({FB[0]})), Or.awake(Lo.nap(O))}}'
NGL = [owe(i, m(i)) for i in range(2)]
ITM = lambda i: f'Su.Item(N, {Q[i]}, {C_[i]}, {E0_[i]}, Nat.mul(r, D), {HO[i]}, Li.count(b{i}), lag, w{i}, 0n)'
LAW = ', '.join(WAIT(int(n[1])) if n in ('w0', 'w1') else n for n in names(LD))
GOALM = lambda gs: f'Wh.Next(tm, {A(NUM)}, ew0, ew1, {", ".join(gs)}, B.later(clock), p, Nat.add(lagS, N), Nat.add(lag, N), {CLOSE})'
RUN = f'G.run(32n, {PARTS}, {TK}, {Wn[2]})'
LSM = f'[{m(0)}, {m(1)}]'
LC = lambda i: f'lev({CLOSE}, {i}n)'
LQ = lambda i: f'lev_eq({RUN}, {LSM}, B.later(clock), {i}n)'
s += f"""# ---- The tick ----

def lev_eq(w: G.Work, +ls: +List<Nat>, +clock: Nat, +i: Nat) -> {{lev(G.close(G.Pour{{ls, w}}, clock, False{{}}), i) == S.nth_nat(ls, i) : Nat}}:
  match w:
    case G.Work{{cells, done, todo, sold, wrong, lost}}:
      {{==}}

def next_loop({ALL}, +f0: Fe.Fr, +f1: Fe.Fr, od: {ORD(O2, S=FB[1], L=FB[0])},
  i0: M.Both({BB(0)}, {LEF(0)}), i1: M.Both({BB(1)}, {LEF(1)}), lf: Be.Left(tm, r, p), {OS}) -> {GOALM(NGL)}:
  (j0, z00) = i0
  (j1, z11) = i1
  +z0 = {{z00 : {LEF(0)}}}
  +z1 = {{z11 : {LEF(1)}}}
  Wh.ended({CTXT}, ew0, ew1, {NG}, p, Nat.add(lagS, N), Nat.add(lag, N), B.later(clock), {m(0)}, {m(1)}, z0, z1,
    G.run(32n, {PARTS}, {TK}, {Wn[2]}),
    Lo.loop(32n, {LA_}, {STATE3},
      Wh.begun({CTXT}, {', '.join(NEW)}, a, s, p, tn, {FB[1]}, O, {FB[0]}, x, y, {O2}, r, lag, lagS, od, j0, j1, lf, o1, lt, cold, se)))

def next_from({ALL}, +w0: Nat, +w1: Nat, +f0: Fe.Fr, +f1: Fe.Fr, +h0: {wt(0)}, +h1: {wt(1)}, ow: {OW(m)},
  od: {ORD0}, i0: {INB(0)}, i1: {INB(1)}, +t0: {ITM(0)}, +t1: {ITM(1)}, lf: Be.Left(tm, r, p), {OS}, +e0: T.Le({E0_[0]}, Nat.mul(5n, q)), +e1: T.Le({E0_[1]}, Nat.mul(5n, qc))) -> {GOALM(NGL)}:
  (o0, oo1) = ow
  next_loop({ALLA}, f0, f1,
    Wh.ord_fed_1(f1, {O1}, {FB[0]}, O, b1, low1, n1, x, y, {WK(1)},
      Wh.ord_fed_2(f0, order, {bt(1)}, O, b0, low0, n0, x, y, {WK(0)}, od)),
""" + ''.join(f"    Wh.in_belt(f{i}, {RS[i]}, N, {Q[i]}, {C_[i]}, ew{i}, gn{i}, gp{i}, g{i}, c{i}, Nat.mul(r, D), Nat.add(lag, N), {HO[i]}, Fi.fill_in(f{i}, {RS[i]}, {SPD[i]}, {MS[i]}, {GS_[i]}, {OK[i]}, {II[i]}, {JJ[i]}, gn{i}, gp{i}, g{i}, {Q[i]}, ew{i}, N, fq{i}, fg{i}, fn{i}, {HQ[i]}, {HMM[i]}, {H5[i]}, {C_[i]}, Nat.mul(r, D), {HO[i]}, lag, l{i}, c{i}, b{i}, low{i}, n{i}, {('o0', 'oo1')[i]}, e{i}, w{i}, i{i}, t{i}, h{i})),\n" for i in range(2)) + f"""    lf, o1, lt, cold, se)

def next_with({ALL}, +w0: Nat, +w1: Nat, pd: Poured({LA}), ow: Owed({TICK}, {GUA}, c0, c1, g0, g1),
  od: {ORD0}, i0: {INB(0)}, i1: {INB(1)}, +t0: {ITM(0)}, +t1: {ITM(1)}, lf: Be.Left(tm, r, p), {OS}, +e0: T.Le({E0_[0]}, Nat.mul(5n, q)), +e1: T.Le({E0_[1]}, Nat.mul(5n, qc))) -> {GOAL(TICK)}:
  (+f0, r0) = pd
  (+f1, r1) = r0
  (+eq, r3) = r1
  (h0, h1) = r3
  %Equal.sym(G.After, {TICK}, {CLOSE}, eq) : {GOAL('_')}
  %Equal.sym(Nat, {LC(0)}, {m(0)}, {LQ(0)}) : {GOALM([owe(0, '_'), owe(1, LC(1))])}
  %Equal.sym(Nat, {LC(1)}, {m(1)}, {LQ(1)}) : {GOALM([owe(0, m(0)), owe(1, '_')])}
  next_from({ALLA}, w0, w1, f0, f1, h0, h1,
    (%{LQ(0)} : {OW(lambda i: ['_', m(1)][i])}
     %{LQ(1)} : {OW(lambda i: [LC(0), '_'][i])}
     %eq : Owed(_, {GUA}, c0, c1, g0, g1)
     ow), od, i0, i1, t0, t1, lf, o1, lt, cold, se, e0, e1)

# ONE TICK OF THE 4x2. w: the state before, quiet; every inlet owes at most gp afterwards.
def next({ALL}, +qu: Wh.Quiet(tm, {A(NUM)}, ew0, ew1, g0, g1, a, s, p, tn, {bt(1)}, O, {bt(0)}, x, y, order, r, lag, lagS, l0, l1),
  cold: Lo.Cold(Lo.power(late, {TK}), Nat.add(lag, N), top), ow: Owed({TICK}, {GUA}, c0, c1, g0, g1)) -> {GOAL(TICK)}:
  (od, x0) = qu
  (+i0, x1) = x0
  (+i1, x2) = x1
  (lf, x4) = x2
  (o1, x5) = x4
  (+lt, x6) = x5
  (se, x7) = x6
  (+e0, +e1) = x7
  next_with({ALLA}, {WAIT(0)}, {WAIT(1)}, poured({LAW}, okI, okS, skI, skS, {WAIT(0).replace('wait_of', 'place_of')}, {WAIT(1).replace('wait_of', 'place_of')}),
    ow, od, i0, i1, {WAIT(0).replace('wait_of', 'item_of')}, {WAIT(1).replace('wait_of', 'item_of')}, lf, o1, lt, cold, se, e0, e1)

"""
WP = '+b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, i: In.In(rs, N, q, C, E, R, lag, a, 0n, b, low, n)'
s = s.replace('def next_loop(', f"""def wait_of({WP}) -> Nat:
  (w, h) = i
  w

def place_of({WP.replace(', i: In', ', +i: In')}) -> Ta.K(rs, b, low, wait_of(b, low, n, rs, N, q, C, E, R, lag, a, i)):
  (+w, h) = i
  (k, h2) = h
  k

def item_of({WP.replace(', i: In', ', +i: In')}) -> Su.Item(N, q, C, E, R, a, Li.count(b), lag, wait_of(b, low, n, rs, N, q, C, E, R, lag, a, i), 0n):
  (+w, h) = i
  (k, h2) = h
  (it, d) = h2
  it

def next_loop(""", 1)
open(f'{HERE}/src_bend/WeaverNext.bend', 'w').write(s)
