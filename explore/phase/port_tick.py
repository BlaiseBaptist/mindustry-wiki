# Makes gen_tick.py and gen_whole.py from those of explore/pyratite (1697f3a6): port_tick.py PATH
import re, sys, os
P = sys.argv[1]; HERE = os.path.dirname(os.path.abspath(__file__))
def r(a, b, n=1):
    global s
    c = s.count(a); assert (c == n if n else c), (c, a); s = s.replace(a, b)
def common():
    global s
    for k in ('Beat', 'Feed', 'Fill', 'Loop', 'One', 'Order', 'Steps', 'Tick', 'Whole'): s = s.replace('Pyra' + k, 'Weaver' + k)
    s = s.replace('explore/pyratite', 'explore/phase').replace('mixer', 'weaver').replace('44n', '32n').replace('<= 44', '<= 32').replace('SOLC', 'SOL')
    s = re.sub(r'\b79n\b', '119n', s); s = re.sub(r'\b79\*D', '119*D', s)
    s = s.replace('a, s, c, p, tn', 'a, s, p, tn').replace('+s: Nat, +c: Nat, +p: U32', '+s: Nat, +p: U32').replace('+x: Nat, +y: Nat, +z: Nat', '+x: Nat, +y: Nat').replace('x, y, z', 'x, y')
    s = s.replace('Tu.Past{{11n}}', 'Tu.Past{{8n}}').replace('9n)', '7n)').replace('9n, hr', '7n, hr').replace(':: hr', ':: hr')
UNP = """  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
"""
UNW = """  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
"""
s = open(f'{P}/gen_tick.py').read(); common()
r("""BE = [('L', 5, 0, 'East', 7, 'I', 'q', 'C1', 'On.quick()', 'a'), ('S', 1, 1, 'East', 8, 'S', 'q', 'C1', 'On.slow()', 's'), ('C', 6, 2, 'South', 9, 'I', 'qc', 'C2', 'On.quick()', 'c')]""",
  """BE = [('L', 2, 0, 'East', 5, 'I', 'q', 'C1', 'On.quick()', 'a'), ('S', 1, 1, 'East', 6, 'S', 'qc', 'C2', 'On.slow()', 's')]""")
r('import ./PyraTable.bend as Ta\n', 'import ./PyraTable.bend as Ta\nimport ./WeaverStep.bend as St\n')
r('def feeds(+c0: Bool, +c1: Bool, +c2: Bool)', 'def feeds(+c0: Bool, +c1: Bool)')
r("{OD}, +rs: +List<Ta.Page>, +most: Nat) -> Data", "{OD}, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat) -> Data"); r('Fe.Went(rs, most, Nat.add', 'Fe.Went(rs, most, g, wt, Nat.add')
r("{OD}, +rs: +List<Ta.Page>, +most: Nat, e: Fe.End", "{OD}, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat, e: Fe.End"); r("level), 0n, rs, most)) -> Filled_{i}({ENVA}, {OA}, rs, most)", "level), 0n, rs, most, g, wt)) -> Filled_{i}({ENVA}, {OA}, rs, most, g, wt)")
r("True{{}})), +wt: Nat, +k", "True{{}})), +g: Nat, +sk: M.Yes(St.pages_step(rs, rs, g)), +wt: Nat, +k"); r("-> Filled_{i}({ENVA}, {OA}, rs, most):\n", "-> Filled_{i}({ENVA}, {OA}, rs, most, g, wt):\n"); r("capped_{i}({ENVA}, {OA}, rs, most, Fe.", "capped_{i}({ENVA}, {OA}, rs, most, g, wt, Fe."); r("most, okT, wt, k,", "most, okT, g, sk, wt, k,")
r("U = ['u0', 'u1', 'u3', 'u5', 'u6']; V = ['v1', 'v3', 'v5', 'v6']", "U = ['u0', 'u1', 'u2', 'u3']; V = ['v1', 'v2', 'v3']")
r("('3', 'v3', 'u3', 'h3'), ('5', 'v5', 'u5', 'h5'), ('6', 'v6', 'u6', 'h6')", "('2', 'v2', 'u2', 'h2'), ('3', 'v3', 'u3', 'h3')")
r(UNP, UNW); r("s, s2, 9n, hr", "s, s2, 7n, hr", 0) if 's, s2, 9n, hr' in s else None
r("r + s <= 9 :: h", "r + s <= 7 :: h"); s = s.replace('def ord_woke_5(', 'def ord_woke_2(')
r("def woke_counts(x: Fe.Fr, +rs: +List<Ta.Page>, +most: Nat, +level", "def woke_counts(x: Fe.Fr, +rs: +List<Ta.Page>, +most: Nat, +g: Nat, +wt: Nat, +level"); r("went: Fe.Went(rs, most, level", "went: Fe.Went(rs, most, g, wt, level")
open(f'{HERE}/gen_tick.py', 'w').write('# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_tick.py.\n' + s)

s = open(f'{P}/gen_whole.py').read(); common()
r(", +l0: Nat, +l1: Nat, +l2: Nat'", ", +l0: Nat, +l1: Nat'"); r("+L: On.Bt, +C: On.Bt, {REST}", "+L: On.Bt, {REST}")
r("W = lambda S, L, C, todo,", "W = lambda S, L, todo,"); r("{S}, {O}, {L}, {C}, x, y,", "{S}, {O}, {L}, x, y,"); r("cells = lambda S='S', L='L', C='C': f'On.cells(On.Mx{{a, s, p, tn}}, {S}, O, {L}, {C}, x, y)'", "cells = lambda S='S', L='L': f'On.cells(On.Mx{{a, s, p, tn}}, {S}, O, {L}, x, y)'")
r("AW = lambda S='S', L='L', C='C': f'Or.awake(Lo.nap({S})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap({L})), Or.awake(Lo.nap({C}))'", "AW = lambda S='S', L='L': f'Or.awake(Lo.nap({S})), Or.awake(Lo.nap({L})), Or.awake(Lo.nap(O))'")
r("NAPS = lambda S='S', L='L', C='C': f'Lo.naps({S}, O, {L}, {C}, x, y)'", "NAPS = lambda S='S', L='L': f'Lo.naps({S}, O, {L}, x, y)'")
r("ORD = lambda todo, S='S', L='L', C='C':", "ORD = lambda todo, S='S', L='L':"); r("{AW(S, L, C)}, {AW(S, L, C)}, {NAPS(S, L, C)}", "{AW(S, L)}, {AW(S, L)}, {NAPS(S, L)}")
r("EW = '+ew0: Nat, +ew1: Nat, +ew2: Nat'; GD = '+g0: Nat, +g1: Nat, +g2: Nat'", "EW = '+ew0: Nat, +ew1: Nat'; GD = '+g0: Nat, +g1: Nat'")
s = s.replace('[l0, l1, l2]', '[l0, l1]').replace('ew0, ew1, ew2, g0, g1, g2', 'ew0, ew1, g0, g1').replace('l0, l1, l2', 'l0, l1')
r("""      M.Both(Lo.In_b(S, rsS, N, q, C1, Cr.credit(l1, g1, q, ew1), Nat.mul(r, D), lag, s, 0n),
        M.Both(Lo.In_b(C, rsI, N, qc, C2, Cr.credit(l2, g2, qc, ew2), Nat.mul(r, D), lag, c, 0n),
""", """      M.Both(Lo.In_b(S, rsS, N, qc, C2, Cr.credit(l1, g1, qc, ew1), Nat.mul(r, D), lag, s, 0n),
""")
r("M.Both(T.Le(Cr.credit(l1, g1, q, ew1), Nat.mul(5n, q)), T.Le(Cr.credit(l2, g2, qc, ew2), Nat.mul(5n, qc))))))))))))", "T.Le(Cr.credit(l1, g1, qc, ew1), Nat.mul(5n, qc))))))))))")
r("for k in 'SLC' if k != X]", "for k in 'SL' if k != X]")
r("s5 := Or.slept(Lo.nap(L)) ||| s6 := Or.slept(Lo.nap(C)) ||| sx := Or.slept(x) ||| sy := Or.slept(y) ||| sz := Or.slept(z)", "s5 := Or.slept(Lo.nap(L)) ||| sx := Or.slept(x) ||| sy := Or.slept(y)")
r("nm = dict(S='s1', O='s3', L='s5', C='s6')", "nm = dict(S='s1', O='s3', L='s5')"); r("+ ['sx', 'sy', 'sz']", "+ ['sx', 'sy']")
r("FD = '+f0: Fe.Fr, +f1: Fe.Fr, +f2: Fe.Fr'", "FD = '+f0: Fe.Fr, +f1: Fe.Fr'"); r("BO = dict(S='Fe.belt_of(f1)', L='Fe.belt_of(f0)', C='Fe.belt_of(f2)')", "BO = dict(S='Fe.belt_of(f1)', L='Fe.belt_of(f0)')")
r("ORDER3 = lambda n0='Lo.nap(L)', n1='Lo.nap(S)', n2='Lo.nap(C)': f'M.wake(Fe.woke(Fe.went(f2), {n2}), 6n, M.wake(Fe.woke(Fe.went(f1), {n1}), 1n, M.wake(Fe.woke(Fe.went(f0), {n0}), 5n, order)))'", "ORDER3 = lambda n0='Lo.nap(L)', n1='Lo.nap(S)': f'M.wake(Fe.woke(Fe.went(f1), {n1}), 1n, M.wake(Fe.woke(Fe.went(f0), {n0}), 2n, order))'")
r("S, O, L, C, x, y, Nil{{}}, {todo}", "S, O, L, x, y, Nil{{}}, {todo}"); r("0n, 1n, Or.awake(Lo.nap(S)), {SO}, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(C))}}", "0n, 1n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(L)), {SO}}}")
r("E3 = '+E0: Nat, +E1: Nat, +E2: Nat'", "E3 = '+E0: Nat, +E1: Nat'"); r("E0, E1, E2, p, Nat.add", "E0, E1, p, Nat.add")
s = s.replace('+L: On.Bt, +C: On.Bt, +x', '+L: On.Bt, +x')
r("iS: Lo.In_b(S, rsS, N, q, C1, E1, Nat.mul(r, D), Nat.add(lag, N), s, Or.awake(Lo.nap(S))), iC: Lo.In_b(C, rsI, N, qc, C2, E2, Nat.mul(r, D), Nat.add(lag, N), c, Or.awake(Lo.nap(C))),", "iS: Lo.In_b(S, rsS, N, qc, C2, E1, Nat.mul(r, D), Nat.add(lag, N), s, Or.awake(Lo.nap(S))),")
r("(h, (iL, (iS, (iC, (lf,", "(h, (iL, (iS, (lf,"); r("({{==}}, {{==}}))))))))))))\n\n\"\"\"", "({{==}}, {{==}})))))))))))\n\n\"\"\"")
r("LV = ['Nat.min(Fe.level_of(f0), 5n)', 'Nat.min(Fe.level_of(f1), 5n)', 'Nat.min(Fe.level_of(f2), 5n)']", "LV = ['Nat.min(Fe.level_of(f0), 5n)', 'Nat.min(Fe.level_of(f1), 5n)']"); r("h0, h1, h2: what each", "h0, h1: what each")
r("1n, v1, v3, v5, v6, v1, v3, v5, v6, s, o)", "1n, v1, v2, v3, v1, v2, v3, s, o)"); r("M.Both({{u1 == 0n : Nat}}, M.Both({{u3 == 0n : Nat}}, M.Both({{u5 == 0n : Nat}}, {{u6 == 0n : Nat}})))))", "M.Both({{u1 == 0n : Nat}}, M.Both({{u2 == 0n : Nat}}, {{u3 == 0n : Nat}}))))")
r(UNP, UNW); r("d + 0 + s <= 9 ||| d + (0 + s) <= 9", "d + 0 + s <= 7 ||| d + (0 + s) <= 7")
r("turned(Tu.Of{{3n}}, done, v3, u3, h3), turned(Tu.Of{{5n}}, done, v5, u5, h5), turned(Tu.Of{{6n}}, done, v6, u6, h6),", "turned(Tu.Of{{2n}}, done, v2, u2, h2), turned(Tu.Of{{3n}}, done, v3, u3, h3),")
r("('Tu.Of{3n}', 'v3', 'u3'), ('Tu.Of{5n}', 'v5', 'u5'), ('Tu.Of{6n}', 'v6', 'u6'), ('Tu.Past{11n}'", "('Tu.Of{2n}', 'v2', 'u2'), ('Tu.Of{3n}', 'v3', 'u3'), ('Tu.Past{8n}'")
r("for i in range(6)) + '  ((a0, (a1, (a2, (a3, (a4, (a5, rf)))))), (b0, (b1, (b2, (b3, b4)))))\\n\\n'", "for i in range(5)) + '  ((a0, (a1, (a2, (a3, (a4, rf))))), (b0, (b1, (b2, b3))))\\n\\n'")
r("'Cr.credit(l1, g1, q, ew1)', 'Cr.credit(l2, g2, qc, ew2)']", "'Cr.credit(l1, g1, qc, ew1)']"); r("enumerate(('q', 'q', 'qc'))", "enumerate(('q', 'qc'))")
r("+ee1: T.Le({E_[1]}, Nat.mul(5n, q)), +ee2: T.Le({E_[2]}, Nat.mul(5n, qc)),", "+ee1: T.Le({E_[1]}, Nat.mul(5n, qc)),", 3); r("ee0, ee1, ee2", "ee0, ee1", 2); r("(ee0, (ee1, ee2))", "(ee0, ee1)")
r("+l1: Nat, +l2: Nat", "+l1: Nat", 3)
r("lag, a, u5), iS: Lo.In_b(S, rsS, N, q, C1, {E_[1]}, Nat.mul(r, D), lag, s, u1), iC: Lo.In_b(C, rsI, N, qc, C2, {E_[2]}, Nat.mul(r, D), lag, c, u6),", "lag, a, u2), iS: Lo.In_b(S, rsS, N, qc, C2, {E_[1]}, Nat.mul(r, D), lag, s, u1),")
r('{W("S", "L", "C", "Nil{}"', '{W("S", "L", "Nil{}"'); r('{W("S", "L", "C", "i <> rest"', '{W("S", "L", "i <> rest"')
r("""  (e3, z5) = z3
  (e5, e6) = z5
""", """  (e2, e3) = z3
"""); r("S, O, L, C, x, y,", "S, O, L, x, y,", 0)
r("(%e5 : Lo.In_b(L", "(%e2 : Lo.In_b(L"); r("((%e1 : Lo.In_b(S, rsS, N, q, C1, {E_[1]}, Nat.mul(r, D), lag, s, _); iS), ((%e6 : Lo.In_b(C, rsI, N, qc, C2, {E_[2]}, Nat.mul(r, D), lag, c, _); iC),", "((%e1 : Lo.In_b(S, rsS, N, qc, C2, {E_[1]}, Nat.mul(r, D), lag, s, _); iS),")
r("(se, (ee0, ee1)))))))))", "(se, (ee0, ee1))))))))", 0) if "(se, (ee0, ee1)))))))))" in s else None
s = s.replace('+a, +s, +c, +p', '+a, +s, +p')
r("+S, +O, +L, +C, +x, +y, +z, +done", "+S, +O, +L, +x, +y, +done", 2)
r("      (iS, i3) = i2\n      (iC, i4) = i3\n      (lf, i5) = i4\n", "      (iS, i3) = i2\n      (lf, i5) = i3\n"); r("iL, iS, iC, lf", "iL, iS, lf")
open(f'{HERE}/gen_whole.py', 'w').write('# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_tick.py.\n' + s)
