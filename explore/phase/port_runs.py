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
