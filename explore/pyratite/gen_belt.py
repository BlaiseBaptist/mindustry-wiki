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
def rows(t, sp, jam):
    keys = sorted(t, key=lambda s: (len(s[0]), s))
    at = {s: i for i, s in enumerate(keys)}
    out = []
    for s in keys:
        ps, low = s
        end = bool(ps) and lead(ps[0], sp) >= ONE
        go, stay = at[visit(s, 1, sp)], at[visit(s, 0, sp)] if jam or not end else 0
        e = at[enter(s)] if enter(s) and (jam or not ps) else 0
        out.append(f"Ta.Row{{Li.P{len(ps)}{{{', '.join(map(str, ps))}}}, {low}, {t[s]}n, {go}n, {stay}n, {e}n}}")
    lines, line = [], ''
    for r in out:
        if len(line) + len(r) > 150: lines.append(line); line = ''
        line += r + ', '
    return '\n    '.join(lines + [line.rstrip(', ')])
if __name__ == '__main__':
    a, b = table(43003360, (0, 1), False), table(18790482, (1,), True)
    print(len(a), max(a.values()), len(b), max(b.values()))
    text = open('explore/pyratite/belt.bend').read()
    open('model/PyraBelt.bend', 'w').write(text.replace('ROWS_IN', rows(a, 43003360, 1)).replace('ROWS_OUT', rows(b, 18790482, 0)).replace('MOST_IN', str(max(a.values()))).replace('MOST_OUT', str(max(b.values()))))
