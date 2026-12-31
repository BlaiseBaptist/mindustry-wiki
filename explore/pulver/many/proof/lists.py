"""Writes ManyLists.src: the two belts, their tables checked in small parts, as PyraBelt and PyraSlow do. python3 lists.py"""
import os, re
H = os.path.dirname(os.path.abspath(__file__)) + '/'
MODEL = H + '../../../../model/'
J = ', '.join
APP = lambda xs: xs[0] if len(xs) == 1 else f'List.append(&2, Ta.Row, {xs[0]}, {APP(xs[1:])})'
o = '''import Base
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PyraBelt.bend as Be
import ./PyraSlow.bend as Sl
import ./PyraTable.bend as Ta

# The two belts of the prints for many pulverizers: titanium in, plain conveyors
# out. Written by explore/pulver/many/proof/lists.py and pre.py.

def rises_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +rs: +List<Ta.Page>, +c: Nat, +h: M.Yes(Mb.rises(xs, rs, c)), +i: M.Yes(Mb.rises(ys, rs, c))) -> M.Yes(Mb.rises(List.append(&2, Ta.Row, xs, ys), rs, c)):
  match xs:
    case Nil{}:
      i
    case Con{+r, +t}:
      Ta.both(Mb.rise(r, rs, c), Mb.rises(List.append(&2, Ta.Row, t, ys), rs, c), M.left(Mb.rise(r, rs, c), Mb.rises(t, rs, c), h), rises_join(t, ys, rs, c, M.right(Mb.rise(r, rs, c), Mb.rises(t, rs, c), h), i))

# The two facts together, for any table: on the tables themselves the kernel would run out of fuel.
def road(+rs: +List<Ta.Page>, +sp: U32, +most: Nat, +c: Nat, +a: M.Yes(Ta.pages_fine(rs, rs, sp, most, True{})), +b: M.Yes(Mb.all_rise(rs, rs, c))) -> Mb.Road(rs, sp, most, c):
  (a, b)
'''


def join(cs, hs):
    return hs[0] if len(cs) == 1 else f'rises_join({cs[0]}, {APP(cs[1:])}, rs, c, {hs[0]}, {join(cs[1:], hs[1:])})'


body, sizes = '', set()
for al, name, file, most, c in (('Be', 'ins', 'PyraBelt', 15, 5), ('Sl', 'slow', 'PyraSlow', 35, 12)):
    txt = open(MODEL + file + '.bend').read()
    pages = re.findall(rf'^def {name}_(\d+)\(\)', txt, re.M)
    sp = {'ins': 43003360, 'slow': 18790482}[name]
    for p in pages:
        n = len(re.findall(rf'^def {name}_{p}_\d+\(\)', txt, re.M)) or 1
        parts = [f'{al}.{name}_{p}_{i}()' for i in range(n)]
        if not re.search(rf'^def {name}_{p}_0\(\)', txt, re.M):
            body += f'\ndef {name}_up_{p}() -> M.Yes(Mb.page_rises({al}.{name}_{p}(), {al}.{name}(), {c}n)):\n  {{==}}\n'
            continue
        for i, x in enumerate(parts):
            body += f'\ndef {name}_up_{p}_{i}() -> M.Yes(Mb.rises({x}, {al}.{name}(), {c}n)):\n  {{==}}\n'
        sizes.add(n)
        body += f'\ndef {name}_up_{p}() -> M.Yes(Mb.page_rises({al}.{name}_{p}(), {al}.{name}(), {c}n)):\n  page{n}({J(parts)}, {al}.{name}_{p}(), {al}.{name}(), {c}n, {{==}}, {J(f"{name}_up_{p}_{i}()" for i in range(n))})\n'
    k = len(pages); vs = [f'p{i}' for i in range(k)]
    a = 'h%d' % (k - 1)
    a = f'Ta.both(Mb.page_rises(p{k-1}, rs, c), Mb.all_rise([], rs, c), h{k-1}, {{==}})'
    for i in range(k - 2, -1, -1):
        a = f'Ta.both(Mb.page_rises(p{i}, rs, c), Mb.all_rise([{J(vs[i+1:])}], rs, c), h{i}, {a})'
    body += f'''
def {name}_rise({J(f'+{v}: Ta.Page' for v in vs)}, +rs: +List<Ta.Page>, +c: Nat, +e: {{[{J(vs)}] == rs : +List<Ta.Page>}}, {J(f'+h{i}: M.Yes(Mb.page_rises(p{i}, rs, c))' for i in range(k))}) -> M.Yes(Mb.all_rise(rs, rs, c)):
  {name}_rise_in({J(vs)}, rs, c, rs, e, {J(f'h{i}' for i in range(k))})

def {name}_rise_in({J(f'+{v}: Ta.Page' for v in vs)}, +rs: +List<Ta.Page>, +c: Nat, +qs: +List<Ta.Page>, +e: {{[{J(vs)}] == qs : +List<Ta.Page>}}, {J(f'+h{i}: M.Yes(Mb.page_rises(p{i}, rs, c))' for i in range(k))}) -> M.Yes(Mb.all_rise(qs, rs, c)):
  %e : M.Yes(Mb.all_rise(_, rs, c))
  {a}

def {name}_all() -> {{[{J(f'{al}.{name}_{p}()' for p in pages)}] == {al}.{name}() : +List<Ta.Page>}}:
  {{==}}

def {name}_up() -> M.Yes(Mb.all_rise({al}.{name}(), {al}.{name}(), {c}n)):
  {name}_rise({J(f'{al}.{name}_{p}()' for p in pages)}, {al}.{name}(), {c}n, {name}_all(), {J(f'{name}_up_{p}()' for p in pages)})

def {name}_road() -> Mb.Road({al}.{name}(), {sp}, {most}n, {c}n):
  road({al}.{name}(), {sp}, {most}n, {c}n, {al}.{name}_closed(), {name}_up())

def {name}_clear() -> Ro.Clear({al}.{name}()):
  ({{==}}, {{==}})
'''
    # the helper first
    m1 = body.index(f'\ndef {name}_rise('); m2 = body.index(f'\ndef {name}_rise_in('); m3 = body.index(f'\ndef {name}_all(')
    body = body[:m1] + body[m2:m3] + body[m1:m2] + body[m3:]
for n in sorted(sizes):
    cs = [f'c{i}' for i in range(n)]
    o += f'''
def page{n}({J(f'+{x}: +List<Ta.Row>' for x in cs)}, +p: Ta.Page, +rs: +List<Ta.Page>, +c: Nat, +e: {{Ta.Page{{{APP(cs)}}} == p : Ta.Page}}, {J(f'+h{i}: M.Yes(Mb.rises(c{i}, rs, c))' for i in range(n))}) -> M.Yes(Mb.page_rises(p, rs, c)):
  %e : M.Yes(Mb.page_rises(_, rs, c))
  {join(cs, [f'h{i}' for i in range(n)])}
'''
body = body.replace('ins_road', 'fast_road').replace('ins_clear', 'fast_clear')
open(H + 'ManyLists.src', 'w').write((o + body).replace('import ./PulvManyCook', '').replace('import ./PyraBelt.bend as Be\n', 'import ./PulvManyRoll.bend as Ro\nimport ./PyraBelt.bend as Be\n', 1))
