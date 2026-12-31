"""Writes model/WeaverEven.bend: Pc.pages_pace over the states of Tb.ins, cut into the pieces of model/PyraBelt.bend, so that the kernel has enough steps."""
import os, re
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'model'); t = open(os.path.join(root, 'PyraBelt.bend')).read()
P = {}
for a, b in re.findall(r'^def ins_(\d+)_(\d+)\(\)', t, re.M): P.setdefault(int(a), []).append(int(b))
def app(xs): return xs[0] if len(xs) == 1 else 'List.append(&2, Ta.Row, %s, %s)' % (xs[0], app(xs[1:]))
def yes(xs): return 'M.Yes(Pc.rows_pace(%s, sp))' % xs
o = '''import Base
import ./Machine.bend as M
import ./PyraBelt.bend as Tb
import ./PyraTable.bend as Ta
import ./WeaverOne.bend as On
import ./WeaverPace.bend as Pc

# The rows of the quick table keep to the pace of WeaverPace.bend. The check is cut into pages and pieces, so the kernel
# has enough steps. Written by explore/phase/gen_even.py.

def rows_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +sp: U32, +a: M.Yes(Pc.rows_pace(xs, sp)), +b: M.Yes(Pc.rows_pace(ys, sp))) -> M.Yes(Pc.rows_pace(List.append(&2, Ta.Row, xs, ys), sp)):
  match xs:
    case Nil{}:
      b
    case Con{+r, +t}:
      Ta.both(Pc.row_pace(r, sp), Pc.rows_pace(List.append(&2, Ta.Row, t, ys), sp), M.left(Pc.row_pace(r, sp), Pc.rows_pace(t, sp), a), rows_join(t, ys, sp, M.right(Pc.row_pace(r, sp), Pc.rows_pace(t, sp), a), b))
'''
for n in sorted({len(v) for v in P.values()}):
    c = ['c%d' % i for i in range(n)]
    def join(i): return 'h%d' % i if i == n - 1 else 'rows_join(%s, %s, sp, h%d, %s)' % (c[i], app(c[i+1:]), i, join(i + 1))
    o += '\ndef page%d(%s, +p: Ta.Page, +sp: U32, +e: {Ta.Page{%s} == p : Ta.Page}, %s) -> M.Yes(Pc.page_pace(p, sp)):\n  %%e : M.Yes(Pc.page_pace(_, sp))\n  %s\n' % (n, ', '.join('+%s: +List<Ta.Row>' % x for x in c), app(c), ', '.join('+h%d: %s' % (i, yes(x)) for i, x in enumerate(c)), join(0))
for a, v in sorted(P.items()):
    for b in v: o += '\ndef even_%d_%d() -> M.Yes(Pc.rows_pace(Tb.ins_%d_%d(), On.quick())):\n  {==}\n' % (a, b, a, b)
    o += '\ndef even_%d() -> M.Yes(Pc.page_pace(Tb.ins_%d(), On.quick())):\n  page%d(%s, Tb.ins_%d(), On.quick(), {==}, %s)\n' % (a, a, len(v), ', '.join('Tb.ins_%d_%d()' % (a, b) for b in v), a, ', '.join('even_%d_%d()' % (a, b) for b in v))
N = len(P); p = ['p%d' % i for i in range(N)]
def al(i): return '{==}' if i == N else 'Ta.both(Pc.page_pace(p%d, sp), Pc.pages_pace([%s], sp), h%d, %s)' % (i, ', '.join(p[i+1:]), i, al(i + 1))
o += '\ndef all_even(%s, +ps: +List<Ta.Page>, +sp: U32, +e: {[%s] == ps : +List<Ta.Page>}, %s) -> M.Yes(Pc.pages_pace(ps, sp)):\n  %%e : M.Yes(Pc.pages_pace(_, sp))\n  %s\n' % (', '.join('+%s: Ta.Page' % x for x in p), ', '.join(p), ', '.join('+h%d: M.Yes(Pc.page_pace(p%d, sp))' % (i, i) for i in range(N)), al(0))
o += '\ndef ins_pace() -> M.Yes(Pc.pages_pace(Tb.ins(), On.quick())):\n  all_even(%s, Tb.ins(), On.quick(), {==}, %s)\n' % (', '.join('Tb.ins_%d()' % i for i in range(N)), ', '.join('even_%d()' % i for i in range(N)))
open(os.path.join(root, 'WeaverEven.bend'), 'w').write(o); print(N, 'pages', sum(map(len, P.values())), 'pieces')
