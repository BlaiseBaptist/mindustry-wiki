# Writes model/PyraRise.bend: the scan `rises` of PyraPairExit.bend over the table of PyraSlow.bend, a few rows at a time.
import re, os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..'))
parts = {}
for i, j in re.findall(r'^def slow_(\d+)_(\d+)\(\)', open('model/PyraSlow.bend').read(), re.M): parts.setdefault(int(i), []).append(int(j))
LT = '+List<Ta.Row>'; AP = lambda a, b: f'List.append(&2, Ta.Row, {a}, {b})'
def app(xs): return xs[0] if len(xs) == 1 else AP(xs[0], app(xs[1:]))
s = '''import Base
import ./Machine.bend as M
import ./PyraPairExit.bend as Ex
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta

# In the slow table a belt that takes an item waits at most 12 visits longer for the next
# one (Ex.rises). The scan is cut into pages and pieces, so the kernel has enough steps.
# Written by explore/pyratite/gen_rise.py.

def rows_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +rs: +List<Ta.Page>, +a: M.Yes(Ex.rise_rows(xs, rs)), +b: M.Yes(Ex.rise_rows(ys, rs))) -> M.Yes(Ex.rise_rows(List.append(&2, Ta.Row, xs, ys), rs)):
  match xs:
    case Nil{}:
      b
    case Con{+r, +t}:
      Ta.both(Ex.rise_row(r, rs), Ex.rise_rows(List.append(&2, Ta.Row, t, ys), rs), M.left(Ex.rise_row(r, rs), Ex.rise_rows(t, rs), a), rows_join(t, ys, rs, M.right(Ex.rise_row(r, rs), Ex.rise_rows(t, rs), a), b))

'''
def jn(cs, hs): return hs[0] if len(cs) == 1 else f'rows_join({cs[0]}, {app(cs[1:])}, rs, {hs[0]}, {jn(cs[1:], hs[1:])})'
for n in sorted({len(v) for v in parts.values()}):
    c = [f'c{k}' for k in range(n)]
    s += f'''def page{n}({', '.join(f'+{x}: {LT}' for x in c)}, +p: Ta.Page, +rs: +List<Ta.Page>, +e: {{Ta.Page{{{app(c)}}} == p : Ta.Page}}, {', '.join(f'+h{k}: M.Yes(Ex.rise_rows(c{k}, rs))' for k in range(n))}) -> M.Yes(Ex.rise_page(p, rs)):
  %e : M.Yes(Ex.rise_page(_, rs))
  {jn(c, [f'h{k}' for k in range(n)])}

'''
for i, js in sorted(parts.items()):
    for j in js: s += f'def up_{i}_{j}() -> M.Yes(Ex.rise_rows(Ts.slow_{i}_{j}(), Ts.slow())):\n  {{==}}\n\n'
    s += f'def up_{i}() -> M.Yes(Ex.rise_page(Ts.slow_{i}(), Ts.slow())):\n  page{len(js)}({", ".join(f"Ts.slow_{i}_{j}()" for j in js)}, Ts.slow_{i}(), Ts.slow(), {{==}}, {", ".join(f"up_{i}_{j}()" for j in js)})\n\n'
n = len(parts); P = [f'p{i}' for i in range(n)]
def allp(i): return '{==}' if i == n else f'Ta.both(Ex.rise_page(p{i}, rs), Ex.rises([{", ".join(P[i + 1:])}], rs), h{i}, {allp(i + 1)})'
s += f'''def all_up({', '.join(f'+{p}: Ta.Page' for p in P)}, +rs: +List<Ta.Page>, +e: {{[{', '.join(P)}] == rs : +List<Ta.Page>}}, {', '.join(f'+h{i}: M.Yes(Ex.rise_page(p{i}, rs))' for i in range(n))}) -> M.Yes(Ex.rises(rs, rs)):
  %e : M.Yes(Ex.rises(_, rs))
  {allp(0)}

def slow_rises() -> M.Yes(Ex.rises(Ts.slow(), Ts.slow())):
  all_up({', '.join(f'Ts.slow_{i}()' for i in range(n))}, Ts.slow(), {{==}}, {', '.join(f'up_{i}()' for i in range(n))})
'''
open('model/PyraRise.bend', 'w').write(s)
f = 'explore/pyratite/gen_pairany.py'; t = open(f).read()
a = t.find('# The rows of the slow table never'); 
if a > 0:
    b = t.index('# THE 4x3 FOR TWO PYRATITE MIXERS (12 tiles, cost 174) KEEPS UP', a); t = t[:a] + t[b:]
    t = t.replace('import ./PyraPairExit.bend as Ex\nimport ./PyraSlow.bend as Ts', 'import ./PyraRise.bend as Ri\nimport ./PyraSlow.bend as Ts').replace('An.slow_ok(), slow_rises()', 'An.slow_ok(), Ri.slow_rises()'); open(f, 'w').write(t)
