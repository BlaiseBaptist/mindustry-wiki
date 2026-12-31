# Writes model/PyraBelt.bend: every state that a belt in front of a print can be in, and the visits until it takes
# another item. The kernel checks that the lists are closed under everything that can happen to the belt.
from clock import rounded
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
    for k, rs in enumerate(pages):
        text += f"def {name}_{k}() -> Ta.Page:\n  Ta.Page{{[" + ',\n    '.join(rs) + "]}\n\n"
    text += f"def {name}() -> +List<Ta.Page>:\n  [{', '.join(f'{name}_{k}()' for k in range(n))}]\n\n"
    a = f"{name}(), {sp}, {most}n, {'True{}' if jam else 'False{}'}"
    for k in range(n):
        text += f"def {name}_ok_{k}() -> M.Yes(Ta.page_fine({name}_{k}(), {a})):\n  {{==}}\n\n"
    # The pages put together for any pages, so that no list is looked at again.
    ps = [f'p{k}' for k in range(n)]
    text += f"def {name}_all({', '.join(f'+{p}: Ta.Page' for p in ps)}, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, {', '.join(f'+h{k}: M.Yes(Ta.page_fine(p{k}, rs, sp, most, jam))' for k in range(n))}) -> M.Yes(Ta.pages_fine([{', '.join(ps)}], rs, sp, most, jam)):\n"
    e = '{==}'
    for k in reversed(range(n)):
        e = f"Ta.both(Ta.page_fine(p{k}, rs, sp, most, jam), Ta.pages_fine([{', '.join(ps[k + 1:])}], rs, sp, most, jam), h{k}, {e})"
    text += f"  {e}\n\n"
    return text + f"def {name}_closed() -> M.Yes(Ta.pages_fine([{', '.join(f'{name}_{k}()' for k in range(n))}], {a})):\n  {name}_all({', '.join(f'{name}_{k}()' for k in range(n))}, {a}, {', '.join(f'{name}_ok_{k}()' for k in range(n))})\n"
HEAD = """import Base
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta

"""
NOTE = """# Written by explore/pyratite/gen_belt.py. The kernel checks that nothing that can
# happen to the belt leads out of the list; the pages only make it faster.

"""
if __name__ == '__main__':
    for file, name, sp, oks, empty, what in (
        ('PyraBelt', 'ins', 43003360, (0, 1), False, "Every state of a titanium belt that brings items to something that isn't a belt,\n# with the visits until it takes another item from behind."),
        ('PyraSlow', 'slow', 18790482, (0, 1), False, "Every state of a conveyor that brings items to something that isn't a belt,\n# with the visits until it takes another item from behind."),
        ('PyraLast', 'outs', 18790482, (1,), True, "Every state of a conveyor that takes a product out, one item at a time, with the\n# visits until it is empty.")):
        t = table(sp, oks, empty)
        print(file, len(t), max(t.values()))
        open(f'model/{file}.bend', 'w').write(HEAD + '# ' + what + '\n' + NOTE + book(name, t, sp, max(t.values()), not empty))
