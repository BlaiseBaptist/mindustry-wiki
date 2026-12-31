# From claude/bend2-pyratite (explore/pyratite/gen_belt.py); only the import is changed.
# Writes model/PyraBelt.bend: every state that a belt in front of a print can be in, and the visits until it takes
# another item. The kernel checks that the lists are closed under everything that can happen to the belt.
from invariant import rounded
ONE, GAP = 1 << 29, 214748368
def above(a, b): return rounded(a - b) if b < a else 0
def lead(p, sp): return min(rounded(p + sp), ONE)
def follow(q, a, sp): return min(rounded(q + min(above(above(a, GAP), q), sp)), ONE)
def visit(st, ok, sp):
    ps, low = st
    if not ps: return ((), ONE)
    ps = [lead(ps[0], sp)] + list(ps[1:])
    if ps[0] >= ONE and ok:
        ps = ps[1:]
        if ps:
            ps[0] = lead(ps[0], sp); assert ps[0] < ONE
    if not ps: return ((), ONE)
    out = [ps[0]]
    for q in ps[1:]: out.append(follow(q, out[-1], sp))
    return (tuple(out), min(out))
def enter(st):
    ps, low = st
    return (ps + (0,), low) if len(ps) < 3 and low >= GAP else None
# Visits until another item can come: 0 only if low is up to date, for the entrance is shut after a visit otherwise.
def ready(s, empty):
    return not s[0] if empty else enter(s) and s[1] == min(s[0] + (ONE,))
# empty: an item only comes when the belt is empty.
def table(sp, oks, empty):
    seen, todo = {}, [((), ONE)]
    while todo:
        s = todo.pop()
        if s in seen: continue
        n, t = 0, s
        while not ready(t, empty): t = visit(t, 1, sp); n += 1
        seen[s] = n
        todo += [visit(s, ok, sp) for ok in oks] + ([enter(s)] if enter(s) and (not s[0] or not empty) else [])
    return seen
SIZE = 40
def ix(i): return f"Ta.Ix{{{i // SIZE}n, {i % SIZE}n}}"
def book(name, t, sp, most, jam):
    keys = sorted(t, key=lambda s: (len(s[0]), s))
    at = {s: i for i, s in enumerate(keys)}
    out = []
    for s in keys:
        ps, low = s
        end = bool(ps) and lead(ps[0], sp) >= ONE
        go, stay = at[visit(s, 1, sp)], at[visit(s, 0, sp)] if jam or not end else 0
        e = at[enter(s)] if enter(s) and (jam or not ps) else 0
        out.append(f"Ta.Row{{Li.P{len(ps)}{{{', '.join(map(str, ps))}}}, {low}, {t[s]}n, {ix(go)}, {ix(stay)}, {ix(e)}}}")
    pages = [out[i:i + SIZE] for i in range(0, len(out), SIZE)]
    text = ''
    n = len(pages)
    CUT = 8
    made = set()
    cuts = [[rs[c:c + CUT] for c in range(0, len(rs), CUT)] for rs in pages]
    def tail(k, c):
        """The rows of page k from cut c on."""
        return f'{name}_{k}_{c}()' if c == len(cuts[k]) - 1 else f'List.append(&2, Ta.Row, {name}_{k}_{c}(), {tail(k, c + 1)})'
    for k in range(n):
        for c, rs in enumerate(cuts[k]):
            text += f"def {name}_{k}_{c}() -> +List<Ta.Row>:\n  [" + ',\n    '.join(rs) + "]\n\n"
        text += f"def {name}_{k}() -> Ta.Page:\n  Ta.Page{{{tail(k, 0)}}}\n\n"
    text += f"def {name}() -> +List<Ta.Page>:\n  [{', '.join(f'{name}_{k}()' for k in range(n))}]\n\n"
    a = f"{name}(), {sp}, {most}n, {'True{}' if jam else 'False{}'}"
    for k in range(n):
        for c in range(len(cuts[k])):
            text += f"def {name}_ok_{k}_{c}() -> M.Yes(Ta.all_fine({name}_{k}_{c}(), {a})):\n  {{==}}\n\n"
        m = len(cuts[k])
        cs = [f'c{c}' for c in range(m)]
        def rest(c): return cs[c] if c == m - 1 else f'List.append(&2, Ta.Row, {cs[c]}, {rest(c + 1)})'
        if m not in made:
            # The parts of a page put together for any rows, so that nothing is worked out again.
            made.add(m)
            e = f'h{m - 1}'
            for c in reversed(range(m - 1)):
                e = f'rows_join({cs[c]}, {rest(c + 1)}, rs, sp, most, jam, h{c}, {e})'
            text += f"def {name}_page{m}({', '.join(f'+{c}: +List<Ta.Row>' for c in cs)}, +p: Ta.Page, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +e: {{Ta.Page{{{rest(0)}}} == p : Ta.Page}}, {', '.join(f'+h{c}: M.Yes(Ta.all_fine(c{c}, rs, sp, most, jam))' for c in range(m))}) -> M.Yes(Ta.page_fine(p, rs, sp, most, jam)):\n"
            text += f"  %e : M.Yes(Ta.page_fine(_, rs, sp, most, jam))\n  {e}\n\n"
        text += f"def {name}_ok_{k}() -> M.Yes(Ta.page_fine({name}_{k}(), {a})):\n  {name}_page{m}({', '.join(f'{name}_{k}_{c}()' for c in range(m))}, {name}_{k}(), {a}, {{==}}, {', '.join(f'{name}_ok_{k}_{c}()' for c in range(m))})\n\n"
    ps = [f'p{k}' for k in range(n)]
    e = '{==}'
    for k in reversed(range(n)):
        e = f"Ta.both(Ta.page_fine(p{k}, rs, sp, most, jam), Ta.pages_fine([{', '.join(ps[k + 1:])}], rs, sp, most, jam), h{k}, {e})"
    text += f"def {name}_all({', '.join(f'+{p}: Ta.Page' for p in ps)}, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +e: {{[{', '.join(ps)}] == rs : +List<Ta.Page>}}, {', '.join(f'+h{k}: M.Yes(Ta.page_fine(p{k}, rs, sp, most, jam))' for k in range(n))}) -> M.Yes(Ta.pages_fine(rs, rs, sp, most, jam)):\n"
    text += f"  %e : M.Yes(Ta.pages_fine(_, rs, sp, most, jam))\n  {e}\n\n"
    return text + f"def {name}_closed() -> M.Yes(Ta.pages_fine({name}(), {a})):\n  {name}_all({', '.join(f'{name}_{k}()' for k in range(n))}, {a}, {{==}}, {', '.join(f'{name}_ok_{k}()' for k in range(n))})\n"
HEAD = """import Base
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta

"""
NOTE = """# Written by explore/pyratite/gen_belt.py. The kernel checks that nothing that can
# happen to the belt leads out of the list; the pages only make it faster.

def rows_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +h: M.Yes(Ta.all_fine(xs, rs, sp, most, jam)), +i: M.Yes(Ta.all_fine(ys, rs, sp, most, jam))) ->
    M.Yes(Ta.all_fine(List.append(&2, Ta.Row, xs, ys), rs, sp, most, jam)):
  match xs:
    case Nil{}:
      i
    case Con{+r, +t}:
      Ta.both(Ta.fine(r, rs, sp, most, jam), Ta.all_fine(List.append(&2, Ta.Row, t, ys), rs, sp, most, jam),
        M.left(Ta.fine(r, rs, sp, most, jam), Ta.all_fine(t, rs, sp, most, jam), h),
        rows_join(t, ys, rs, sp, most, jam, M.right(Ta.fine(r, rs, sp, most, jam), Ta.all_fine(t, rs, sp, most, jam), h), i))

"""
if __name__ == '__main__':
    for file, name, sp, oks, empty, what in (
        ('PyraBelt', 'ins', 43003360, (0, 1), False, "Every state of a titanium belt that brings items to something that isn't a belt,\n# with the visits until it takes another item from behind."),
        ('PyraSlow', 'slow', 18790482, (0, 1), False, "Every state of a conveyor that brings items to something that isn't a belt,\n# with the visits until it takes another item from behind."),
        ('PyraLast', 'outs', 18790482, (1,), True, "Every state of a conveyor that takes a product out, one item at a time, with the\n# visits until it is empty.")):
        t = table(sp, oks, empty)
        print(file, len(t), max(t.values()))
        open(f'model/{file}.bend', 'w').write(HEAD + '# ' + what + '\n' + NOTE + book(name, t, sp, max(t.values()), not empty))
