# Makes gen_runs.py, gen_start.py and gen_any.py from those of explore/pyratite (1697f3a6): port_runs.py PATH
import re, sys, os
P = sys.argv[1]; HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(f'{HERE}/port_tick.py').read().split("UNP = ")[0].replace('port_tick.py PATH', ''))
def r(a, b, n=1):
    global s
    c = s.count(a); assert (c == n if n else c), (c, a); s = s.replace(a, b)
def more():
    global s
    s = re.sub(r'\b9n\)', '6n)', s)
    common()
    for k in ('Next', 'Runs', 'Start', 'Close', 'Any', 'Clock'): s = s.replace('Pyra' + k, 'Weaver' + k)
    s = s.replace('13421773', '8947849').replace('ew0, ew1, ew2', 'ew0, ew1').replace('g0, g1, g2', 'g0, g1').replace('l0, l1, l2', 'l0, l1').replace('r0, r1, r2', 'r0, r1').replace('+r1: R.Rate, +r2: R.Rate', '+r1: R.Rate').replace('for i in range(3)', 'for i in range(2)').replace(', 9n)', ', 6n)').replace(', 9n,', ', 6n,').replace('True{{}}), 7n)', 'True{{}}), 6n)').replace('_)), 7n)', '_)), 6n)').replace("'9n'", "'6n'")
s = open(f'{P}/gen_runs.py').read(); more()
i = s.index("def b2_of("); j = s.index("# What an inlet's count")
s = s[:i] + '''def bits(+bs: +List<Bool>) -> M.Both({S.nth_bool(bs, 0n) == S.head_bool(bs) : Bool}, {S.nth_bool(bs, 1n) == S.head_bool(S.tail_bool(bs)) : Bool}):
  match bs:
    case Nil{}:
      ({==}, {==})
    case Con{a, Nil{}}:
      ({==}, {==})
    case Con{a, Con{b, r}}:
      ({==}, {==})

''' + s[j:]
r("Tk.feeds(b0_of(h), b1_of(h), b2_of(h))", "Tk.feeds(b0_of(h), b1_of(h))")
r("OP = 'Wh.Id{a, s, p, tn, On.Bt{b1, low1, n1}, O, On.Bt{b0, low0, n0}, On.Bt{b2, low2, n2}, x, y, order", "OP = 'Wh.Id{a, s, p, tn, On.Bt{b1, low1, n1}, O, On.Bt{b0, low0, n0}, x, y, order")
r("OPD = 'Wh.Id{+a, +s, +c, +p, +tn, On.Bt{+b1, +low1, +n1}, +O, On.Bt{+b0, +low0, +n0}, On.Bt{+b2, +low2, +n2}, +x, +y, +z, +order, +r, +lag, +lagS, +l0, +l1, +l2}'", "OPD = 'Wh.Id{+a, +s, +p, +tn, On.Bt{+b1, +low1, +n1}, +O, On.Bt{+b0, +low0, +n0}, +x, +y, +order, +r, +lag, +lagS, +l0, +l1}'")
r(", 'c1': 'b1_of(h)', 'c2': 'b2_of(h)'}", ", 'c1': 'b1_of(h)'}"); r("b0_of(h), b1_of(h), b2_of(h), g0", "b0_of(h), b1_of(h), g0")
r("M.Both({{S.nth_bool(S.brings_of(h), 1n) == b1_of(h) : Bool}}, {{S.nth_bool(S.brings_of(h), 2n) == b2_of(h) : Bool}}))}}", "{{S.nth_bool(S.brings_of(h), 1n) == b1_of(h) : Bool}})}}")
r("', '.join(('(' if i == 1 else '') + f\"M.fst", "', '.join(f\"M.fst"); r("for i in range(2))}))),\n", "for i in range(2))})),\n")
r("'+c0: Bool, +c1: Bool, +c2: Bool'", "'+c0: Bool, +c1: Bool'"); r("not in ('tm', 'c0', 'c1', 'c2')", "not in ('tm', 'c0', 'c1')")
r("b: M.Both({{S.nth_bool(bs, 0n) == S.head_bool(bs) : Bool}}, M.Both({{S.nth_bool(bs, 1n) == S.head_bool(S.tail_bool(bs)) : Bool}}, {{S.nth_bool(bs, 2n) == S.head_bool(S.tail_bool(S.tail_bool(bs))) : Bool}})))", "b: M.Both({{S.nth_bool(bs, 0n) == S.head_bool(bs) : Bool}}, {{S.nth_bool(bs, 1n) == S.head_bool(S.tail_bool(bs)) : Bool}}))")
r("  (x0, r) = b\n  (x1, x2) = r\n", "  (x0, x1) = b\n")
r("a, s, p, tn, On.Bt{{b1, low1, n1}}, O, On.Bt{{b0, low0, n0}}, On.Bt{{b2, low2, n2}}, x, y,", "a, s, p, tn, On.Bt{{b1, low1, n1}}, O, On.Bt{{b0, low0, n0}}, x, y,")
r("+s2, +c2, +p2, +tn2, +S2, +O2, +L2, +C2, +x2, +y2, +z2, +order2, +rr2, +lag2, +lagS2, +m0, +m1, +m2}}", "+s2, +p2, +tn2, +S2, +O2, +L2, +x2, +y2, +order2, +rr2, +lag2, +lagS2, +m0, +m1}}")
r("match S2 O2 L2 C2 S O L C:", "match S2 O2 L2 S O L:"); r(" On.Bt{{b7, w7, n7}} On.Bt{{b8, w8, n8}}:", ":")
r("+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +order, +r, +lag, +lagS, +l0, +l1, +l2}", "+a, +s, +p, +tn, +S, +O, +L, +x, +y, +order, +r, +lag, +lagS, +l0, +l1}")
r("      (i2, x3) = x2\n      (lf, x4) = x3\n", "      (lf, x4) = x2\n")
open(f'{HERE}/gen_runs.py', 'w').write('# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_runs.py.\n' + s)

# ---- The claim ----
s = open(f'{P}/gen_any.py').read(); more()
s = s.replace('719', '449').replace('1040', '960').replace('mixer', 'weaver').replace('80n', '120n').replace('Rs.pyratite()', 'Rs.phase_fabric()').replace('80 * ', '120 * ')
s = s.replace('cancel(79n', 'cancel(119n').replace('13n, X', '8n, X').replace('13*X', '8*X').replace('80*xu', '120*xu').replace('79*xu', '119*xu').replace('80*z', '120*z').replace('80*y', '120*y').replace('80*(y', '120*(y').replace("'G.report', 80, XS", "'G.report', 120, XS").replace("'a', None, 13", "'a', None, 8").replace("'G.report', 'a', 13", "'G.report', 'a', 8").replace('k = 80 / m', 'k = 120 / m').replace('and 80 as well', 'and 120 as well')
r("(8 tiles, cost 89)", "(8 tiles, cost 338)", 2); r("U.Print{{8n, 89n,", "U.Print{{8n, 338n,"); r("cost 89.", "cost 338."); s = s.replace('3/4 PYRATITE', '1/2 PHASE FABRIC').replace('PYRATITE MIXER', 'PHASE WEAVER').replace('for the recipe pyratite', 'for the recipe phase_fabric').replace('lead, sand and coal', 'sand and thorium').replace('the pyratite,', 'the phase fabric,')
r("import ./WeaverStart.bend as St\n", "import ./WeaverStart.bend as St\nimport ./WeaverStep.bend as Sp\n")
# numbers
r("At most 3/4 a second keeps the weaver", "At most 1/2 a second keeps the weaver"); s = s.replace('R.Rate{3n, 3n}', 'R.Rate{1n, 1n}').replace('R.Rate{{3n, 3n}}', 'R.Rate{{1n, 1n}}')
r("(%A.mul_comm(a, 4n) : T.Le(_, Nat.mul(3n, 1n+p)); le) : T.Le(Nat.mul(4n, a), Nat.mul(3n, 1n+p))", "(%A.mul_comm(a, 2n) : T.Le(_, Nat.mul(1n, 1n+p)); le) : T.Le(Nat.mul(2n, a), Nat.mul(1n, 1n+p))")
r("80*a <= 60*(1+p) ||| 4*a <= 3*(1+p) :: l", "120*a <= 60*(1+p) ||| 2*a <= 1*(1+p) :: l")
i = s.index("QV = {'q'"); j = s.index("GU = ns['GU']")
s = s[:i] + """QV = {'q': 'Nat.mul(12n, D)', 'qc': 'Nat.mul(30n, D)', 'C1': 'Nat.mul(60n, D)', 'C2': '0n', 'V': 'Nat.mul(120n, D)', 'top': 'Nat.mul(449n, D)', 'mI': '15n', 'mS': '35n', 'mO': '29n', 'gI': '5n', 'gS': '12n',
      'late': 'True{}', 'fO': '{==}'}
L_ = lambda g_: '@lin{{ ' + g_ + ' ||| N <= D :: fD }}'
L0 = lambda g_: '@lin{{ ' + g_ + ' }}'
QV.update(f5I=L_('15*N <= 5*(12*D)'), f5S=L_('35*N <= 5*(30*D)'), f4I=L_('449*D + (N + 15*N) <= 36*(12*D) + 60*D'), f4S=L_('449*D + (N + 35*N) <= 36*(30*D) + 0'),
          f9=L0('9*(12*D) + (8*(12*D) + (119*D + 60*D)) <= 449*D'), f9C=L0('3*(30*D) + (8*(30*D) + (119*D + 0)) <= 449*D'), fq=L0('10*(12*D) <= 120*D'), fc=L0('4*(30*D) <= 120*D'), fV=L0('120*D <= 120*D'),
          hq=L_('N <= 12*D'), hqc=L_('N <= 30*D'), hgI=L_('5*N <= 12*D'), hgS=L_('12*N <= 30*D'))
""" + s[j:]
r("replace('mO, False', '29n, False')", "replace('mO, False', '29n, False') + ', +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n))'")
r("32n, Nil{{}}, [0n, 1n, 3n, 5n, 6n, 7n, 8n, 6n, 10n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n)", "32n, Nil{{}}, [0n, 1n, 2n, 3n, 5n, 6n, 7n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n)")
i = s.index("  ({', '.join(['(({==}, {==})']"); j = s.index("\n", i)
s = s[:i] + "  (" + "(({{==}}, {{==}}), " * 5 + "({{==}}, {{==}})" + ")" * 5 + ")" + s[j:]
r("ew0, ew1, 0n, 0n, 0n, St.fresh()", "ew0, ew1, 0n, 0n, St.fresh()")
r("quiet_belt(rsI, N, Nat.mul(40n, D), Nat.mul(150n, D), ew0", "quiet_belt(rsI, N, Nat.mul(12n, D), Nat.mul(60n, D), ew0"); r("(quiet_belt(rsS, N, Nat.mul(40n, D), Nat.mul(150n, D), ew1, Nat.mul(119n, D), iS, jS), (quiet_belt(rsI, N, Nat.mul(120n, D), 0n, ew2, Nat.mul(119n, D), iI, jI), (quiet_craft", "(quiet_belt(rsS, N, Nat.mul(30n, D), 0n, ew1, Nat.mul(119n, D), iS, jS), (quiet_craft")
r("(A.zero_le(Nat.mul(5n, Nat.mul(40n, D))), (A.zero_le(Nat.mul(5n, Nat.mul(40n, D))), A.zero_le(Nat.mul(5n, Nat.mul(120n, D))))))))))))", "(A.zero_le(Nat.mul(5n, Nat.mul(12n, D))), A.zero_le(Nat.mul(5n, Nat.mul(30n, D)))))))))))")
r("{call}, 0n, 0n, 0n, 0n, False{{}}", "{call}, 0n, 0n, 0n, False{{}}"); r("False{{}}, St.fresh(), quiet", "False{{}}, St.fresh(), quiet", 1); r("e0, e1, e2)\n", "e0, e1)\n")
i = s.index("# Fair can be used once only"); j = s.index("'''\n# ---- the claim ----")
s = s[:i] + """# Fair can be used once only, so the two counts are read off it by cases.
def two_settle(a: Bool, b: Bool, +r0: R.Rate, +r1: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  +e0: {S.settles(L.seen(w, 0n, m, s), r0, 0n) == a : Bool}, +e1: {S.settles(L.seen(w, 1n, m, s), r1, 0n) == b : Bool}, fair: L.Fair([r0, r1], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case False{} b:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), S.broke_never(r0, L.seen(w, 0n, m, s), e0, fair(0n)))
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), S.broke_never(r1, L.seen(w, 1n, m, s), e1, fair(1n)))
    case True{} True{}:
      ({==}, {==})

""" + s[j:]
r("P0, P1, P2 = '1n+sixty(d0)', '1n+sixty(d1)', '1n+sixty(d2)'", "P0, P1 = '1n+sixty(d0)', '1n+sixty(d1)'"); r("UU = mul(P0, P1, P2)", "UU = mul(P0, P1)")
r("EWV = {'ew0': mul('40n', X, P1, P2), 'ew1': mul('40n', X, P0, P2), 'ew2': mul('120n', X, P0, P1)}", "EWV = {'ew0': mul('12n', X, P1), 'ew1': mul('30n', X, P0)}")
r(", +e2: Nat, +d2: Nat'", "'"); r("Nat.mul(Nat.mul(2n, a), 1n+d0)", "Nat.mul(Nat.mul(10n, a), 1n+d0)"); r("Nat.mul(Nat.mul(2n, a), 1n+d1)", "Nat.mul(Nat.mul(4n, a), 1n+d1)"); r(", +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 1n+p))", "")
i = s.index("def above("); j = s.index("'''\ndef q_eq(")
s = s[:i] + """def above(+x: Nat, +y: Nat) -> T.Le(1n, Nat.mul(1n+x, 1n+y)):
  A.zero_le(Nat.add(y, Nat.mul(x, 1n+y)))

""" + s[j:]
i = s.index("def q_eq("); j = s.index("lets = ''.join(")
s = s[:i] + """KK = ('12n', '30n'); MM = ('10n', '4n'); PB = [(P0, P1), (P1, P0)]
def q_eq(i):   # {k (X U) == P_i ew_i}
    k = KK[i]; P, B = PB[i]; t = f'turn({k}, {X}, {P}, {B})'
    if i == 0: return t
    return f'(%Equal.sym(Nat, {UU}, {mul(P, B)}, A.mul_comm({P0}, {P1})) : {{Nat.mul({k}, Nat.mul({X}, _)) == Nat.mul({P}, {EWV[f"ew{i}"]}) : Nat}}; {t})'
def sup(i):
    P, B = PB[i]; t = f'supply(120n, {MM[i]}, {KK[i]}, a, p, e{i}, d{i}, {B}, h{i}, {{==}})'
    if i == 0: return t
    return f'(%Equal.sym(Nat, {UU}, {mul(P, B)}, A.mul_comm({P0}, {P1})) : T.Le(Nat.mul(Nat.mul(120n, a), _), Nat.mul(e{i}, {EWV[f"ew{i}"]})); {t})'
qk = lambda i: f'Nat.mul({KK[i]}, {DD})'
""" + s[j:]
s = s.replace('[P0, P1, P2][i]', '[P0, P1][i]'); r("above(sixty(d0), sixty(d1), sixty(d2))", "above(sixty(d0), sixty(d1))")
r("{EWV['ew0']}, {EWV['ew1']}, {EWV['ew2']}, e0, sixty(d0), e1, sixty(d1), e2, sixty(d2), r0", "{EWV['ew0']}, {EWV['ew1']}, e0, sixty(d0), e1, sixty(d1), r0"); r("{gf}, s0, s1, s2)", "{gf}, s0, s1)")
r(", +c2: Nat, +b2: Nat'", "'"); r(", R.per_tick(R.Rate{c2, b2})'", "'")
r("M.Both(M.Yes(S.settles(L.seen(w, 1n, {pl_}, {st}), R.Rate{{e1, sixty(d1)}}, 0n)), M.Yes(S.settles(L.seen(w, 2n, {pl_}, {st}), R.Rate{{e2, sixty(d2)}}, 0n))))) ->", "M.Yes(S.settles(L.seen(w, 1n, {pl_}, {st}), R.Rate{{e1, sixty(d1)}}, 0n)))) ->")
r("  (s0, z1) = z\n  (s1, s2) = z1\n", "  (s0, s1) = z\n"); s = s.replace("h0, h1, h2, le", "h0, h1, le"); r("le, s0, s1, s2)", "le, s0, s1)")
r("three_settle(", "two_settle("); r(""", S.settles(L.seen(w, 2n, {pl_.replace('codes', 'St.codes_of(l)')}, {st}), R.Rate{{e2, sixty(d2)}}, 0n)""", ""); r("R.Rate{{e1, sixty(d1)}}, R.Rate{{e2, sixty(d2)}}, w,", "R.Rate{{e1, sixty(d1)}}, w,"); r("{st}, {{==}}, {{==}}, {{==}}, fair)", "{st}, {{==}}, {{==}}, fair)")
s = s.replace(", R.Rate{{c2, b2}})", ")")
r("St.p4x2(R.Rate{{3n, 1n}}, R.Rate{{3n, 1n}}, R.Rate{{1n, 1n}})", "St.p4x2(R.Rate{{5n, 0n}}, R.Rate{{2n, 0n}})")
i = s.index("def held3("); j = s.index('"""\ndef balance(')
s = s[:i] + """def held2({TB}, r: R.Rate, x0: R.Rate, x1: R.Rate, y0: R.Rate, y1: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{1n, 1n}}), +h: Fits([x0, x1], r), +g: Fits([y0, y1], r)) -> Held([x0, x1], [y0, y1], r, l):
  match r x0 x1 y0 y1:
    case R.Rate{{+a, +p}} R.Rate{{+c0, +b0}} R.Rate{{+c1, +b1}} R.Rate{{+e0, +d0}} R.Rate{{+e1, +d1}}:
      (+g1, +g2) = g
      (+h0, +k0) = g1
      (+g3, +g4) = g2
      (+h1, +k1) = g3
      ((%Equal.sym(G.Live, {JB('M.Nominal{}')}, {LV('M.Nominal{}')}, St.begin_eq(M.Nominal{{}}, l, {A(CD)})) : L.sure_from(~G.report, R.Rate{{a, sixty(p)}}, 1n, {GS}, _)
        sales({TA_}, l, {A(CD)}, {A(RT)}, h0, h1, le)),
       ((%Equal.sym(G.Live, {JB('M.Float{}')}, {LV('M.Float{}')}, St.begin_eq(M.Float{{}}, l, {A(CD)})) : L.sure_from(~(q => L.work(q)), R.Rate{{Nat.mul(120n, a), sixty(p)}}, 1n, {GS}, G.aim(6n, _))
        toil({TA_}, l, {A(CD)}, {A(RT)}, h0, h1, le)), Unit{{}}))

def no_way(-X: Type, e: {{True{{}} == False{{}} : Bool}}) -> X:
  Empty.absurd(X, A.true_false(e))

def held.gs({TB}, +x0: R.Rate, +x1: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{1n, 1n}}), +h: Fits([x0, x1], r), +g: Fits(gs, r)) -> Held([x0, x1], gs, r, l):
  match gs:
    case Nil{{}}:
      no_way(Held([x0, x1], Nil{{}}, r, l), g)
    case Con{{y0, Nil{{}}}}:
      (+g1, +g2) = g
      no_way(Held([x0, x1], [y0], r, l), g2)
    case Con{{y0, Con{{y1, Con{{z, more}}}}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      no_way(Held([x0, x1], Con{{y0, Con{{y1, Con{{z, more}}}}}}, r, l), g4)
    case Con{{y0, Con{{y1, Nil{{}}}}}}:
      held2({TA_}, r, x0, x1, y0, y1, l, le, h, g)

def held({TB}, rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{1n, 1n}}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{{}}:
      no_way(Held(Nil{{}}, gs, r, l), h)
    case Con{{x0, Nil{{}}}}:
      (+h1, +h2) = h
      no_way(Held([x0], gs, r, l), h2)
    case Con{{x0, Con{{x1, Con{{z, more}}}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      no_way(Held(Con{{x0, Con{{x1, Con{{z, more}}}}}}, gs, r, l), h4)
    case Con{{x0, Con{{x1, Nil{{}}}}}}:
      held.gs({TA_}, x0, x1, gs, r, l, le, h, g)
""" + s[j:]
r("law pyra_any:", "law weaver_any:"); r("def pyra_any():", "def weaver_any():"); r("import ./PyraSlow.bend as Ts\n", "import ./PyraSlow.bend as Ts\nimport ./WeaverQuick.bend as Q\nimport ./WeaverSlow.bend as W\n")
r("{==}, {==}, {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)", "{==}, {==}, {==}, {==}, {==}, {==}, Q.ins_step(), W.slow_step(), rs, gs, r, l, le, h, g)")
r("[:s.index('# The 4x2 over any')]", "[:s.index('# The 4x2 over any')].replace('import ./WeaverStep.bend as St\\n', '')")
# the kernel must not run a table's check to compare two forms of a speed: exchange them by an equation (as bf788717 does)
r("import ./PyraLast.bend as Tl\n", "import ./Machine.bend as M\nimport ./PyraLast.bend as Tl\nimport ./PyraTable.bend as Ta\nimport ./WeaverOne.bend as On\n")
r("# THE 4x2 FOR ONE PHASE WEAVER (8 tiles, cost 338) KEEPS UP AT EVERY RATE UP TO\n# 1/2 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in as", """# The tables are checked for the speeds as numbers. The kernel must not compare the two
# forms inside the check of a table (it would run the check), so the speeds are
# exchanged by an equation.
def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def quick_is() -> {On.quick() == 43003360 : U32}:
  {==}

def ins_ok() -> M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), On.quick(), 15n, True{})):
  %Equal.sym(U32, On.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), _, 15n, True{}))
  Tb.ins_closed()

def slow_ok() -> M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), _, 35n, True{}))
  Ts.slow_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), _, 29n, False{}))
  Tl.outs_closed()

# THE 4x2 FOR ONE PHASE WEAVER (8 tiles, cost 338) KEEPS UP AT EVERY RATE UP TO
# 1/2 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in as""")
r("Tb.ins_closed(), Ts.slow_closed(), Tl.outs_closed(), {==}", "ins_ok(), slow_ok(), outs_ok(), {==}")
open(f'{HERE}/gen_any.py', 'w').write('# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_runs.py.\n' + s)
