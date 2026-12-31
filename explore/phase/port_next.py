# Makes gen_next.py from that of explore/pyratite (1697f3a6): port_next.py PATH
import re, sys, os
P = sys.argv[1]; HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(f'{HERE}/port_tick.py').read().split("UNP = ")[0].replace('port_tick.py PATH', ''))
def r(a, b, n=1):
    global s
    c = s.count(a); assert (c == n if n else c), (c, a); s = s.replace(a, b)
s = open(f'{P}/gen_next.py').read(); common(); s = s.replace('PyraNext', 'WeaverNext')
r("g0, g1, g2 before", "g0, g1 before")
r("for i in range(3)); GUA", "for i in range(2)); GUA"); r("CD = '+c0: Bool, +c1: Bool, +c2: Bool'", "CD = '+c0: Bool, +c1: Bool'"); r("enumerate(('q', 'q', 'qc')))", "enumerate(('q', 'qc')))")
r("HM = '+hq: T.Le(N, q), +hqc: T.Le(N, qc), +hmI: T.Le(Nat.mul(mI, N), q), +hmS: T.Le(Nat.mul(mS, N), q), +hmC: T.Le(Nat.mul(mI, N), qc)'",
  "HM = '+gI: Nat, +gS: Nat, +skI: M.Yes(St.pages_step(rsI, rsI, gI)), +skS: M.Yes(St.pages_step(rsS, rsS, gS)), +hq: T.Le(N, q), +hqc: T.Le(N, qc), +hgI: T.Le(Nat.mul(gI, N), q), +hgS: T.Le(Nat.mul(gS, N), qc)'")
r("M.Both(T.Le({owe(1, 'lev(e, 1n)')}, gp1), T.Le({owe(2, 'lev(e, 2n)')}, gp2)))", "T.Le({owe(1, 'lev(e, 1n)')}, gp1))")
r("ew0, ew1, ew2, {', '.join(owe(i, f'lev(e, {i}n)') for i in range(3))}", "ew0, ew1, {', '.join(owe(i, f'lev(e, {i}n)') for i in range(2))}")
r("+n{i}: Nat' for i in range(3))", "+n{i}: Nat' for i in range(2))"); r("OPEN = dict(S=bt(1), L=bt(0), C=bt(2))", "OPEN = dict(S=bt(1), L=bt(0))"); r(", +l1: Nat, +l2: Nat'", ", +l1: Nat'")
r("FED = dict(S='Fe.belt_of(f1)', L='Fe.belt_of(f0)', C='Fe.belt_of(f2)')", "FED = dict(S='Fe.belt_of(f1)', L='Fe.belt_of(f0)')")
r("5n, order)'; O2", "2n, order)'; O2"); r("; O3 = f'M.wake(Fe.woke(Fe.went(f2), n2), 6n, {O2})'", '')
r("Tk.feeds(c0, c1, c2)", "Tk.feeds(c0, c1)"); r("[l0, l1, l2], clock", "[l0, l1], clock")
r('[{m(0)}, {m(1)}, {m(2)}], G.run(32n, {PARTS}, {TK}, {W(FED["S"], FED["L"], FED["C"], O3)})', '[{m(0)}, {m(1)}], G.run(32n, {PARTS}, {TK}, {W(FED["S"], FED["L"], O2)})')
i = s.index("FILL = {0:"); j = s.index("wt = lambda i:")
s = s[:i] + """FILL = {0: f'Tk.Filled_2({ENVA}, {bt(1)}, O, x, y, order, b0, low0, n0, l0, c0, rsI, mI, gI, w0)',
        1: f'Tk.Filled_1({ENVA}, O, {FED["L"]}, x, y, {O1}, b1, low1, n1, l1, c1, rsS, mS, gS, w1)'}
""" + s[j:]
r("""{"mS" if i == 1 else "mI"}, Nat.add""", """{"mS" if i == 1 else "mI"}, {"gS" if i == 1 else "gI"}, w{i}, Nat.add""")
r("Wn = [W(OPEN['S'], OPEN['L'], OPEN['C'], 'order'), W(OPEN['S'], FED['L'], OPEN['C'], O1), W(FED['S'], FED['L'], OPEN['C'], O2), W(FED['S'], FED['L'], FED['C'], O3)]", "Wn = [W(OPEN['S'], OPEN['L'], 'order'), W(OPEN['S'], FED['L'], O1), W(FED['S'], FED['L'], O2)]")
r("for j in range(i + 1, 3))", "for j in range(i + 1, 2))")
r("+mI: Nat, +mS: Nat, {CD}, {SD}'; LA = A(LD)", "+mI: Nat, +mS: Nat, +gI: Nat, +gS: Nat, +w0: Nat, +w1: Nat, {CD}, {SD}'; LA = A(LD)")
r("mS, True{}))'\nKD", "mS, True{})), +skI: M.Yes(St.pages_step(rsI, rsI, gI)), +skS: M.Yes(St.pages_step(rsS, rsS, gS))'\nKD")
r("KD = '+w0: Nat, +w1: Nat, +w2: Nat, +k0: Ta.K(rsI, b0, low0, w0), +k1: Ta.K(rsS, b1, low1, w1), +k2: Ta.K(rsI, b2, low2, w2)'", "KD = '+k0: Ta.K(rsI, b0, low0, w0), +k1: Ta.K(rsS, b1, low1, w1)'")
i = s.index("s += f'''# ---- The three feeds"); j = s.index("# ---- The tick ----\nPRE")
s = s[:i] + """s += f'''# ---- The two feeds ----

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

""" + s[j:]
i = s.index("Q = ('q', 'q', 'qc')"); j = s.index("E0_ = [")
s = s[:i] + """Q = ('q', 'qc'); C_ = ('C1', 'C2'); RS = ('rsI', 'rsS'); MS = ('mI', 'mS'); GS_ = ('gI', 'gS'); SK = ('skI', 'skS'); SPD = ('On.quick()', 'On.slow()'); OK = ('okI', 'okS'); II = ('iI', 'iS'); JJ = ('jI', 'jS'); HO = ('a', 's'); HQ = ('hq', 'hqc'); HMM = ('hgI', 'hgS'); H5 = ('f5I', 'f5S')
""" + s[j:]
s = s.replace("for i in range(3)", "for i in range(2)")
r("M.Both(T.Le({owe(1, e(1))}, gp1), T.Le({owe(2, e(2))}, gp2)))'", "T.Le({owe(1, e(1))}, gp1))'")
r("WK = lambda i: f'Tk.woke_counts(f{i}, {RS[i]}, {MS[i]}, Nat", "WAIT = lambda i: f'wait_of(b{i}, low{i}, n{i}, {RS[i]}, N, {Q[i]}, {C_[i]}, {E0_[i]}, Nat.mul(r, D), lag, {HO[i]}, i{i})'\nWK = lambda i: f'Tk.woke_counts(f{i}, {RS[i]}, {MS[i]}, {GS_[i]}, w{i}, Nat")
r("ew0, ew1, ew2, {GUA}, c0, c1, c2, g0, g1, g2, B.later", "ew0, ew1, {GUA}, c0, c1, g0, g1, B.later")
r("'E1': NEW[1], 'E2': NEW[2], ", "'E1': NEW[1], "); r("'fE1': 'z1', 'fE2': 'z2'}", "'fE1': 'z1'}")
i = s.index("STATE3 = "); j = s.index("NGL = [")
s = s[:i] + "STATE3 = f'Lo.St{{a, s, p, tn, {FB[1]}, O, {FB[0]}, x, y, Nil{{}}, {O2}, 0n, r, Nat.add(lag, N), Nat.add(lagS, N), 0n, 1n, Or.awake(Lo.nap({FB[1]})), Or.awake(Lo.nap({FB[0]})), Or.awake(Lo.nap(O))}}'\n" + s[j:]
r("ew0, ew1, ew2, {\", \".join(gs)}", "ew0, ew1, {\", \".join(gs)}")
r("{Wn[3]})'\nLSM = f'[{m(0)}, {m(1)}, {m(2)}]'", "{Wn[2]})'\nLSM = f'[{m(0)}, {m(1)}]'")
i = s.index("def next_loop({ALL}"); j = s.index("WP = '+b: Li.Pos")
s = s[:i] + """def next_loop({ALL}, +f0: Fe.Fr, +f1: Fe.Fr, od: {ORD(O2, S=FB[1], L=FB[0])},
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
\""" + ''.join(f"    Wh.in_belt(f{i}, {RS[i]}, N, {Q[i]}, {C_[i]}, ew{i}, gn{i}, gp{i}, g{i}, c{i}, Nat.mul(r, D), Nat.add(lag, N), {HO[i]}, Fi.fill_in(f{i}, {RS[i]}, {SPD[i]}, {MS[i]}, {GS_[i]}, {OK[i]}, {II[i]}, {JJ[i]}, gn{i}, gp{i}, g{i}, {Q[i]}, ew{i}, N, fq{i}, fg{i}, fn{i}, {HQ[i]}, {HMM[i]}, {H5[i]}, {C_[i]}, Nat.mul(r, D), {HO[i]}, lag, l{i}, c{i}, b{i}, low{i}, n{i}, {('o0', 'oo1')[i]}, e{i}, w{i}, i{i}, t{i}, h{i})),\\n" for i in range(2)) + f\"""    lf, o1, lt, cold, se)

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

\"""
""" + s[j:]
r("GOALM = lambda gs:", "ITM = lambda i: f'Su.Item(N, {Q[i]}, {C_[i]}, {E0_[i]}, Nat.mul(r, D), {HO[i]}, Li.count(b{i}), lag, w{i}, 0n)'\nLAW = ', '.join(WAIT(int(n[1])) if n in ('w0', 'w1') else n for n in names(LD))\nGOALM = lambda gs:")
r("""  k

def next_loop(""", """  k

def item_of({WP.replace(', i: In', ', +i: In')}) -> Su.Item(N, q, C, E, R, a, Li.count(b), lag, wait_of(b, low, n, rs, N, q, C, E, R, lag, a, i), 0n):
  (+w, h) = i
  (k, h2) = h
  (it, d) = h2
  it

def next_loop(""")
r("M.Both(' + f'T.Le", "M.Both(' + f'T.Le", 0)
open(f'{HERE}/gen_next.py', 'w').write('# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_next.py.\n' + s)
