import sys; sys.path.insert(0,'explore/pyratite')
from gen_belt import *
SLOW, QUICK = 18790482, 43003360
def count(sp, oks):
    seen, todo = set(), [((), ONE)]
    while todo and len(seen) < 60000:
        s = todo.pop()
        if s in seen: continue
        seen.add(s); todo += [visit(s, ok, sp) for ok in oks] + ([enter(s)] if enter(s) else [])
    w = 0
    for s in seen:
        n, t = 0, s
        while not ready(t, False): t = visit(t, 1, sp); n += 1
        w = max(w, n)
    return len(seen), w
for n, sp in (('slow', SLOW), ('quick', QUICK)): print(n, 'never stopped', count(sp, [1]), 'may be stopped', count(sp, [0, 1]))
