# Makes gen_loop.py (the weaver's loop) from the seven gen_loop files of explore/pyratite (1697f3a6): port_loop.py PATH
import re, sys, os
P = sys.argv[1]; HERE = os.path.dirname(os.path.abspath(__file__))
s = ''
for k in ('', 2, 3, 4, 5, 6, 7): s += open(f'{P}/gen_loop{k}.py').read() + '\n'
s = re.sub(r"^exec\(open\(f'\{HERE\}/gen_loop\d.*\n", '', s, flags=re.M)
w = "open(f'{HERE}/src_bend/PyraLoop.bend', 'w').write(out)"
def r(a, b, n=1):
    global s
    c = s.count(a); assert (c == n if n else c), (c, a); s = s.replace(a, b)
r(w, ''); s += w + '\n'
# ---- names and numbers ----
for a, b in (('PyraLoop', 'WeaverLoop'), ('PyraBeat', 'WeaverBeat'), ('PyraOne', 'WeaverOne'), ('PyraOrder', 'WeaverOrder'), ('PyraSteps', 'WeaverSteps'), ('explore/pyratite', 'explore/phase')): r(a, b, 0)
r('import ./PyraSums.bend as Su\n', 'import ./PyraSums.bend as Su\nimport ./WeaverStep.bend as Sp\n')
s = re.sub(r'\b79n\b', '119n', s); s = re.sub(r'\b80n\b', '120n', s); s = re.sub(r'\b79\*D', '119*D', s); s = re.sub(r'\b80\*D', '120*D', s)
r('m + 0 <= 79 + u ||| m <= 79 :: h', 'm + 0 <= 119 + u ||| m <= 119 :: h'); r('its 79 steps', 'its 119 steps')
s = s.replace('mixer', 'weaver')
# ---- the state ----
r("('a','Nat'),('s','Nat'),('c','Nat'),", "('a','Nat'),('s','Nat'),"); r("('L','On.Bt'),('C','On.Bt'),('x','Nat'),('y','Nat'),('z','Nat'),", "('L','On.Bt'),('x','Nat'),('y','Nat'),")
r("('u0','Nat'),('u1','Nat'),('u3','Nat'),('u5','Nat'),('u6','Nat')", "('u0','Nat'),('u1','Nat'),('u2','Nat'),('u3','Nat')")
r("'N D q qc C1 C2 V top E0 E1 E2'", "'N D q qc C1 C2 V top E0 E1'")
r("('fE1','T.Le(E1, Nat.mul(5n, q))'),('fE2','T.Le(E2, Nat.mul(5n, qc))'),", "('fE1','T.Le(E1, Nat.mul(5n, qc))'),")
r("('f5S','T.Le(Nat.mul(mS, N), Nat.mul(5n, q))'),('f5C','T.Le(Nat.mul(mI, N), Nat.mul(5n, qc))'),", "('f5S','T.Le(Nat.mul(mS, N), Nat.mul(5n, qc))'),")
r("Nat.add(Nat.mul(16n, q), C1))'),('f4S','T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1))'),\n  ('f4C','T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2))'),",
  "Nat.add(Nat.mul(36n, q), C1))'),('f4S','T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(36n, qc), C2))'),")
r("Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q)", "Nat.add(Nat.mul(9n, q), Nat.add(Nat.mul(8n, q)"); r("Nat.add(Nat.mul(0n, qc)", "Nat.add(Nat.mul(3n, qc)")
r("('fq','T.Le(Nat.mul(2n, q)", "('fq','T.Le(Nat.mul(10n, q)"); r("('fc','T.Le(Nat.mul(1n, qc)", "('fc','T.Le(Nat.mul(4n, qc)")
r("for n in ('a','s','c','p','tn')", "for n in ('a','s','p','tn')"); r("('S','O','L','C','x','y','z','done','todo','sold')", "('S','O','L','x','y','done','todo','sold')")
s = s.replace('SOLCxyz', 'SOLxy').replace('SOLC', 'SOL')
s = s.replace('x, y, z, late,', 'x, y, late,')
s = s.replace('a, s, c, p, tn', 'a, s, p, tn').replace('S, O, L, C, x, y, z', 'S, O, L, x, y').replace('S, n, L, C, x, y, z', 'S, n, L, x, y').replace('{oth}, x, y, z,', '{oth}, x, y,')
r("def naps(S: On.Bt, O: On.Bt, L: On.Bt, C: On.Bt, x: Nat, y: Nat, z: Nat)", "def naps(S: On.Bt, O: On.Bt, L: On.Bt, x: Nat, y: Nat)")
r("Nat.add(Or.slept(nap(L)), Nat.add(Or.slept(nap(C)), Nat.add(Or.slept(x), Nat.add(Or.slept(y), Or.slept(z)))))))", "Nat.add(Or.slept(nap(L)), Nat.add(Or.slept(x), Or.slept(y)))))")
r("q, qc: what a lead or sand item\n# and a coal item are worth", "q, qc: what a sand item\n# and a thorium item are worth"); r("u0 to u6: visits still to come of the weaver and the four belts", "u0 to u3: visits still to come of the weaver and the three belts")
# ---- the invariant ----
r("Or.Ord(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), {NAPS()}", "Or.Ord(f, done, todo, u0, u1, u2, u3, Or.awake(nap(S)), Or.awake(nap(L)), Or.awake(nap(O)), {NAPS()}")
r("Nat.mul(r, D), lag, a, u5),\n      M.Both(In_b(S, rsS, N, q, C1, E1,", "Nat.mul(r, D), lag, a, u2),\n      M.Both(In_b(S, rsS, N, qc, C2, E1,"); r("        M.Both(In_b(C, rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, u6),\n", ''); r("T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), Did(u0, wk, p, p0, tm))))))))))))", "T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), Did(u0, wk, p, p0, tm)))))))))))")
# ---- the order ----
r('+u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat', '+u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat', 2)
r('u0, u1, u3, u5, u6, v1, v3, v5, v6', 'u0, u1, u2, u3, v1, v2, v3', 3)
r("""  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (hr, hf) = r7
  (h0, (h1, (h3, (h5, (h6, (hp, (@lin""", """  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  (h0, (h1, (h2, (h3, (hp, (@lin""")
r('d + (e + s2) <= 9 ||| d + (e + s) <= 9', 'd + (e + s2) <= 7 ||| d + (e + s) <= 7'); r("e := Tu.tally(todo, Tu.Each{{}}) }}}})))))))\n", "e := Tu.tally(todo, Tu.Each{{}}) }}}}))))))\n")
r("'vo','vl','vs','vc',", "'vo','vl','vs',")
r("US = {0: 'u0', 1: 'u1', 3: 'u3', 5: 'u5', 6: 'u6'}", "US = {k: f'u{k}' for k in range(4)}")
r("[g('u0'), g('u1'), g('u3'), g('u5'), g('u6')]", "[g('u0'), g('u1'), g('u2'), g('u3')]")
r("""for n in 'SOL')
# ---- blocks""", """for n in 'SLO')
# ---- blocks""")
r('for i in (2, 4, 10):', 'for i in (4, 7):'); r('vo, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}})', 'vo, {{==}}, {{==}}, {{==}}, {{==}}, {{==}})')
r("((7, 'x'), (8, 'y'), (9, 'z'))", "((5, 'x'), (6, 'y'))")
r(" ||| oC := Or.slept(nap(C)) ||| ox := Or.slept(x) ||| oy := Or.slept(y) ||| oz := Or.slept(z) |||", " ||| ox := Or.slept(x) ||| oy := Or.slept(y) |||")
r("'oS + (oO + (oL + (oC + (%s + (%s + %s)))))' % tuple('nw' if (n == X and k) else 'o' + n for n in 'xyz')", "'oS + (oO + (oL + (%s + %s)))' % tuple('nw' if (n == X and k) else 'o' + n for n in 'xy')")
r("'{==}, ' * 11", "'{==}, ' * 9"); r("['{==}'] * 6", "['{==}'] * 5")
r("((0,'u0','1n'),(1,'u1','v1'),(3,'u3','v3'),(5,'u5','v5'),(6,'u6','v6'))", "((0,'u0','1n'),(1,'u1','v1'),(2,'u2','v2'),(3,'u3','v3'))")
i = s.index('def coal_all('); j = s.index("'''", i); s = s[:i] + s[j:]
r("'o%s + (o%s + (o%s + (o%s + (o%s + (o%s + o%s)))))'", "'o%s + (o%s + (o%s + (o%s + o%s)))'", 2)
i = s.index("BELTS = ["); j = s.index('def noX(X)')
s = s[:i] + """BELTS = [('S',1,'u1','s','vs','rsS','mS','okS','qc','C2','E1','fE1','f5S','f4S','iS','jS',1,'On.slow()',0,'East','On.offer_thorium.at','S','In.'),
         ('L',2,'u2','a','vl','rsI','mI','okI','q','C1','E0','fE0','f5I','f4I','iI','jI',0,'On.quick()',0,'East','On.offer_sand.at','L','In.')]
""" + s[j:]
r("for n in ('u0','u1','u3','u5','u6'))", "for n in ('u0','u1','u2','u3'))", 2)
r("vj = {'S': 1, 'O': 3, 'L': 5, 'C': 6}", "vj = {'S': 1, 'O': 3, 'L': 2}"); r("else '{==}' for n in 'SOL')", "else '{==}' for n in 'SLO')")
# ---- the belts with items ----
r("m2 = ', '.join('st2' if k == st else k for k in 'asc')", "m2 = ', '.join('st2' if k == st else k for k in 'as')")
r("Nat.is_lt({st}, 10n)", "Nat.is_lt({st}, 30n)", 2); r("not_ten({st}, 10n, e2)", "not_ten({st}, 30n, e2)"); r("In.in_held({inargs}", "Sp.in_held({inargs}")
# ---- the outlet belt ----
r("oth = 'S, L, C'", "oth = 'S, L'"); r("gs = '{==}, {==}, o2, {==}, {==}'", "gs = '{==}, {==}, {==}, o2'")
r("vo, {gs}, {{==}}, {{==}}, {{==}}, awake_off(n, 1n+n, o1, g), {{==}}, {{==}}, {linnaps('O'", "vo, {gs}, {{==}}, {{==}}, {{==}}, {{==}}, awake_off(n, 1n+n, o1, g), {linnaps('O'")
r("On.lane(3n, 10n, Game.East{})", "On.lane(3n, 7n, Game.East{})"); r("Li.load(3n, b)", "Li.load(2n, b)"); r("Li.offer(3n,", "Li.offer(2n,"); r("Li.cell_of(3n, v)", "Li.cell_of(2n, v)"); r("(b, 3n, n,", "(b, 2n, n,", 2)
r("low, n, v, a, s, c, sold2, h)", "low, n, v, a, s, sold2, h)")
# ---- the weaver ----
r("RD = f'Se.ready(late, t, a, s, c)'", "RD = f'Se.ready(late, t, a, s)'")
i = s.index('def ready_is('); j = s.index('def few(', i)
s = s[:i] + '''def ready_is(+late: Bool, +t: B.Tick, +a: Nat, +s: Nat, +cp: Bool, +ca: Bool, +cs: Bool, +ep: {{power(late, t) == cp : Bool}}, +ea: {{Nat.is_le(10n, a) == ca : Bool}}, +es: {{Nat.is_le(4n, s) == cs : Bool}}) ->
    {{{RD} == ((cp && True{{}}) && (ca && (cs && True{{}}))) : Bool}}:
  %Equal.sym(Bool, power(late, t), cp, ep) : {{((_ && True{{}}) && (Nat.is_le(10n, a) && (Nat.is_le(4n, s) && True{{}}))) == ((cp && True{{}}) && (ca && (cs && True{{}}))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(10n, a), ca, ea) : {{((cp && True{{}}) && (_ && (Nat.is_le(4n, s) && True{{}}))) == ((cp && True{{}}) && (ca && (cs && True{{}}))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(4n, s), cs, es) : {{((cp && True{{}}) && (ca && (_ && True{{}}))) == ((cp && True{{}}) && (ca && (cs && True{{}}))) : Bool}}
  {{==}}

''' + s[j:]
r("vo, o2, {{==}}, {{==}}, {{==}}, {{==}}, {{==}})", "vo, o2, {{==}}, {{==}}, {{==}}, {{==}})", 2)
r("u5, D, Nat.mul(r, D), a, vl", "u2, D, Nat.mul(r, D), a, vl"); r("vs='works_b(S, rsS, N, q, C1, E1, Nat.mul(A.pred(r), D), lag, s, u1, D, Nat.mul(r, D), s, vs, step_on(r, s, q, D))'", "vs='works_b(S, rsS, N, qc, C2, E1, Nat.mul(A.pred(r), D), lag, s, u1, D, Nat.mul(r, D), s, vs, step_on(r, s, qc, D))'")
s = re.sub(r"^ +vc='works_b.*\n", '', s, flags=re.M)
r("'@lin{{ oO + (oS + (0 + (oL + (oC + (ox + (oy + oz)))))) <= '", "'@lin{{ oO + (oS + (0 + (oL + (ox + oy)))) <= '")
r("if q_ in 'SLC' else", "if q_ in 'SL' else")
r("+ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c)", "+ha: T.Le(10n, a), +hs: T.Le(4n, s)", 3)
r("S_(a='Nat.sub(a, 2n)', s='Nat.sub(s, 2n)', c='Nat.sub(c, 1n)', p=PO", "S_(a='Nat.sub(a, 10n)', s='Nat.sub(s, 4n)', p=PO")
r("0n, u1, Nat.add(u3, M.ones({WK})), u5, u6, Or.awake(nap(S)), _, Or.awake(nap(L)), Or.awake(nap(C)), {NAPS(O=NW)}", "0n, u1, u2, Nat.add(u3, M.ones({WK})), Or.awake(nap(S)), Or.awake(nap(L)), _, {NAPS(O=NW)}")
r("Nat.sub(a, 2n), u5, D, Nat.mul(0n, D), a, vl, pay(a, 2n, q, D, ha, fq)", "Nat.sub(a, 10n), u2, D, Nat.mul(0n, D), a, vl, pay(a, 10n, q, D, ha, fq)")
r("works_b(S, rsS, N, q, C1, E1, Nat.mul(119n, D), lag, Nat.sub(s, 2n), u1, D, Nat.mul(0n, D), s, vs, pay(s, 2n, q, D, hs, fq))", "works_b(S, rsS, N, qc, C2, E1, Nat.mul(119n, D), lag, Nat.sub(s, 4n), u1, D, Nat.mul(0n, D), s, vs, pay(s, 4n, qc, D, hs, fc))")
s = s.replace('ha, hs, hc', 'ha, hs')
r("ready_is(late, t, a, s, c, True{{}}, True{{}}, True{{}}, True{{}}, ep, ha, hs)", "ready_is(late, t, a, s, True{{}}, True{{}}, True{{}}, ep, ha, hs)")
r("def rdy(cp, ca, cs, cc, v, ep='ep', ea='ea', es='es', ec='ec')", "def rdy(cp, ca, cs, v, ep='ep', ea='ea', es='es')"); r("ready_is(late, t, a, s, c, {cp}, {ca}, {cs}, {cc}, {ep}, {ea}, {es}, {ec})", "ready_is(late, t, a, s, {cp}, {ca}, {cs}, {ep}, {ea}, {es})")
r("rdy('True{}','True{}','True{}','True{}','True{}', ea='ha', es='hs', ec='hc')", "rdy('True{}','True{}','True{}','True{}', ea='ha', es='hs')")
i = s.index('def choose('); j = s.index('def seat_of_0(', i)
s = s[:i] + '''def choose(cp: Bool, ca: Bool, cs: Bool, {CD}, +f: Nat, {SD}, +inv: {INV0}, {FC}, +ep: {{power(late, t) == cp : Bool}}, +ea: {{Nat.is_le(10n, a) == ca : Bool}}, +es: {{Nat.is_le(4n, s) == cs : Bool}}) -> {RES(vv0)}:
  match cp ca cs:
    case False{{}} +ca +cs:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('False{}','ca','cs','False{}')}, (%ep : Cold(_, lag, top); cold_of({ATH})))
    case True{{}} False{{}} +cs:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('True{}','False{}','cs','False{}')}, idle_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u2, in_of_2({ATH}), fE0, 9n, top, Nat.mul(119n, D), few(9n, a, ea), {R79}, f9))
    case True{{}} True{{}} False{{}}:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('True{}','True{}','False{}','False{}')}, idle_b(S, rsS, N, qc, C2, E1, Nat.mul(r, D), lag, s, u1, in_of_1({ATH}), fE1, 3n, top, Nat.mul(119n, D), few(3n, s, es), {R79}, f9C))
    case True{{}} True{{}} True{{}}:
      works(U32.is_lt(Be.after(tm, p), Be.full(tm)), {CA}, f, {SA}, inv, o2, dd, ep, ea, es, {{==}})

''' + s[j:]
r("choose(power(late, t), Nat.is_le(2n, a), Nat.is_le(2n, s), Nat.is_le(1n, c), {CA}", "choose(power(late, t), Nat.is_le(10n, a), Nat.is_le(4n, s), {CA}"); r("did_of({ATH})), {{==}}, {{==}}, {{==}}, {{==}})", "did_of({ATH})), {{==}}, {{==}}, {{==}})")
r("""  (h3, z3) = z1
  (h5, z5) = z3
  (h6, z6) = z5
  (hp, z7) = z6
""", """  (h2, z2) = z1
  (h3, z3) = z2
  (hp, z7) = z3
""", 2)
s = s.replace('Tu.Past{{11n}}', 'Tu.Past{{8n}}')
r("if i in (0,1,3,5,6) else", "if i in (0,1,2,3) else"); r("for i in range(11))", "for i in range(8))"); r("11n++j", "8n++j"); s = s.replace('11n+j', '8n+j'); r("8n+j, 11n, done", "8n+j, 8n, done")
open(f'{HERE}/gen_loop.py', 'w').write('# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_loop.py.\n' + s)
