#!/usr/bin/env python3
"""Writes model/MultiQuick.bend (every state of a titanium belt that takes silicon away, with a count that an item raises by
at most 5) and model/MultiQuickUp.bend (that rise, and what follows for a belt in short form)."""
import os, re, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H)
import belt_table as bt
SP, STEP = 43003360, 5
t = bt.table(SP, (0, 1), False)
n = {s: 0 if bt.enter(s) else 1 for s in t}
ch = True
while ch:
    ch = False
    for s in t:
        ps = s[0]; w = n[bt.visit(s, 1, SP)]
        v = 1 + w if w or not bt.enter(s) else 0
        if bt.enter(s): v = max(v, n[bt.enter(s)] - STEP)
        if v > n[s]: n[s] = v; ch = True
print(len(n), 'states, most', max(n.values()), 'empty', n[((), bt.ONE)])
txt = bt.HEAD + '''# Every state of a titanium belt, with a count of visits: 0 only if it takes another
# item from behind, one less after each visit if nothing stops it, and at most 5 more
# after an item (MultiQuickUp.bend). Not the least number of visits: that can rise by 15.
# Written by explore/multi/gen_quick.py from the generator of PyraBelt.bend. The kernel checks the list.
''' + bt.NOTE[bt.NOTE.index('\ndef rows_join'):] + bt.book('swift', n, SP, max(n.values()), True)
open(f'{H}/../../model/MultiQuick.bend', 'w').write(txt)
ex = open(f'{H}/../../model/PyraPairExit.bend').read()
ex = ex[ex.index('def rise_row('):ex.index('# ---- The belt ----')].replace('12n', f'{STEP}n').replace('def and_true(', 'def and_yes(').replace(' and_true(', ' and_yes(')
parts = {}
for i, j in re.findall(r'^def swift_(\d+)_(\d+)\(\)', txt, re.M): parts.setdefault(int(i), []).append(int(j))
LT = '+List<Ta.Row>'
def app(xs): return xs[0] if len(xs) == 1 else f'List.append(&2, Ta.Row, {xs[0]}, {app(xs[1:])})'
def jn(cs, hs): return hs[0] if len(cs) == 1 else f'rows_join({cs[0]}, {app(cs[1:])}, rs, {hs[0]}, {jn(cs[1:], hs[1:])})'
s = '''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./MultiQuick.bend as Q
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A belt of MultiQuick.bend that takes an item: its count of visits rises by at most 5.
# The same as rises and k_rise of PyraPairExit.bend and PyraRise.bend, with 5 for 12.
# Written by explore/multi/gen_quick.py.

''' + ex + '''# ---- The table ----

def rows_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +rs: +List<Ta.Page>, +a: M.Yes(rise_rows(xs, rs)), +b: M.Yes(rise_rows(ys, rs))) -> M.Yes(rise_rows(List.append(&2, Ta.Row, xs, ys), rs)):
  match xs:
    case Nil{}:
      b
    case Con{+r, +t}:
      Ta.both(rise_row(r, rs), rise_rows(List.append(&2, Ta.Row, t, ys), rs), M.left(rise_row(r, rs), rise_rows(t, rs), a), rows_join(t, ys, rs, M.right(rise_row(r, rs), rise_rows(t, rs), a), b))

'''
for m in sorted({len(v) for v in parts.values()}):
    c = [f'c{k}' for k in range(m)]
    s += f'''def page{m}({', '.join(f'+{x}: {LT}' for x in c)}, +p: Ta.Page, +rs: +List<Ta.Page>, +e: {{Ta.Page{{{app(c)}}} == p : Ta.Page}}, {', '.join(f'+h{k}: M.Yes(rise_rows(c{k}, rs))' for k in range(m))}) -> M.Yes(rise_page(p, rs)):
  %e : M.Yes(rise_page(_, rs))
  {jn(c, [f'h{k}' for k in range(m)])}

'''
for i, js in sorted(parts.items()):
    for j in js: s += f'def up_{i}_{j}() -> M.Yes(rise_rows(Q.swift_{i}_{j}(), Q.swift())):\n  {{==}}\n\n'
    s += f'def up_{i}() -> M.Yes(rise_page(Q.swift_{i}(), Q.swift())):\n  page{len(js)}({", ".join(f"Q.swift_{i}_{j}()" for j in js)}, Q.swift_{i}(), Q.swift(), {{==}}, {", ".join(f"up_{i}_{j}()" for j in js)})\n\n'
k = len(parts); P = [f'p{i}' for i in range(k)]
def allp(i): return '{==}' if i == k else f'Ta.both(rise_page(p{i}, rs), rises([{", ".join(P[i + 1:])}], rs), h{i}, {allp(i + 1)})'
s += f'''def all_up({', '.join(f'+{p}: Ta.Page' for p in P)}, +rs: +List<Ta.Page>, +e: {{[{', '.join(P)}] == rs : +List<Ta.Page>}}, {', '.join(f'+h{i}: M.Yes(rise_page(p{i}, rs))' for i in range(k))}) -> M.Yes(rises(rs, rs)):
  %e : M.Yes(rises(_, rs))
  {allp(0)}

def swift_rises() -> M.Yes(rises(Q.swift(), Q.swift())):
  all_up({', '.join(f'Q.swift_{i}()' for i in range(k))}, Q.swift(), {{==}}, {', '.join(f'up_{i}()' for i in range(k))})
'''
open(f'{H}/../../model/MultiQuickUp.bend', 'w').write(s)
