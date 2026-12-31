"""Writes model/MultiBelts.bend: python3 explore/multi/belts.py
The conveyor that takes the graphite: every state it can be in when two graphite come at once while it holds one at
most, and the visits until that is so again. The kernel checks that the list is closed. The belt rules are invariant.py's."""
import sys; sys.path.insert(0, 'explore/multi')
from invariant import visit, ONE, GAP, SLOW
def good(s): return len(s[0]) <= 1 and s[1] >= GAP
seen, todo = {}, [((), ONE)]
while todo:
    s = todo.pop()
    if s in seen: continue
    n, t = 0, s
    while not good(t): t = visit(t, 3, SLOW); n += 1
    seen[s] = n; todo.append(visit(s, 3, SLOW))
    if good(s): todo.append((s[0] + (0, 0), s[1]))
assert max(seen.values()) == 29
keys = sorted(seen, key=lambda s: (len(s[0]), s)); at = {s: i for i, s in enumerate(keys)}; N = 8
ix = lambda i: f'Ta.Ix{{{i // N}n, {i % N}n}}'
assert keys[0] == ((), ONE)
row = lambda s: f"Ta.Row{{Li.P{len(s[0])}{{{', '.join(map(str, s[0]))}}}, {s[1]}, {seen[s]}n, {ix(at[visit(s, 3, SLOW)])}, {ix(0)}, {ix(at[(s[0] + (0, 0), s[1])] if good(s) else 0)}}}"
P = [keys[i:i + N] for i in range(0, len(keys), N)]
out = '''import Base
import ./Machine.bend as M
import ./MultiRows.bend as Ro
import ./PyraBelt.bend as Tb
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta

# The two belts outside the 3x4 for one multi-press.
#
# outs(): the conveyor that takes the graphite. Two come at once, and only while it
# holds one at most and that is far enough on; the wait is the visits until then.
# Tb.ins() (PyraBelt.bend): the titanium belt that brings the coal. Here is checked
# besides that a coal put on it adds at most ten visits to its wait.
# Written by explore/multi/belts.py.

'''
for i, p in enumerate(P): out += f'def outs_{i}() -> Ta.Page:\n  Ta.Page{{[{(","+chr(10)+"    ").join(map(row, p))}]}}\n\n'
out += 'def outs() -> +List<Ta.Page>:\n  [' + ', '.join(f'outs_{i}()' for i in range(len(P))) + ']\n\n'
F, T = '~Ro.fair', '~Ro.ten'
def closed(name, f, pages, whole):
    # The pages one by one, and joined for any pages: the kernel must not unfold them all at once.
    s, n = '', len(pages)
    for i, p in enumerate(pages): s += f'def {name}_{i}() -> M.Yes(Ro.page({f}, {whole}, {p})):\n  {{==}}\n\n'
    prf = '{==}'
    for i in reversed(range(n)):
        rest = '[' + ', '.join(f'p{k}' for k in range(i + 1, n)) + ']'
        prf = f'Ta.both(Ro.page({f}, rs, p{i}), Ro.pages({f}, rs, {rest}), h{i}, {prf})'
    s += f'def {name}_all(+rs: +List<Ta.Page>, ' + ', '.join(f'+p{i}: Ta.Page' for i in range(n)) + ', +e: {[' + ', '.join(f'p{i}' for i in range(n)) + '] == rs : +List<Ta.Page>}, '
    s += ', '.join(f'+h{i}: M.Yes(Ro.page({f}, rs, p{i}))' for i in range(n)) + f') -> M.Yes(Ro.pages({f}, rs, rs)):\n  %e : M.Yes(Ro.pages({f}, rs, _))\n  {prf}\n\n'
    return s + f'def {name}() -> M.Yes(Ro.pages({f}, {whole}, {whole})):\n  {name}_all({whole}, ' + ', '.join(pages) + ', {==}, ' + ', '.join(f'{name}_{i}()' for i in range(n)) + ')\n\n'
out += closed('outs_ok', F, [f'outs_{i}()' for i in range(len(P))], 'outs()')
out += closed('ins_ok', T, [f'Tb.ins_{i}()' for i in range(10)], 'Tb.ins()')
open('model/MultiBelts.bend', 'w').write(out.rstrip('\n') + '\n')
