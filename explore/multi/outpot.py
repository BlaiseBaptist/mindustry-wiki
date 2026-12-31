"""The least waits of the belt outside with: 0 only when it lets an item in, one less after a visit, at most STEP more after an item."""
from invariant import visit, ready, enter, ONE, SLOW
def table(step=12):
    st = [((), ONE)]; seen = {st[0]}; i = 0
    while i < len(st):
        b = st[i]; i += 1
        for c in [visit(b, 3, SLOW)] + ([enter(b)] if ready(b) else []):
            if c not in seen: seen.add(c); st.append(c)
    n = {b: 0 if ready(b) else 1 for b in st}; ch = True; r = 0
    while ch and r < 400:
        ch = False; r += 1
        for b in st:
            c = visit(b, 3, SLOW)
            v = 1 + n[c] if n[c] or not ready(b) else 0
            if ready(b): v = max(v, n[enter(b)] - step)
            if n[b] < v: n[b] = v; ch = True
    return n, r
def quick(step=5):
    """The same for the titanium belt of the print with two crucibles: every item costs `step` visits."""
    from invariant import QUICK
    st = [((), ONE)]; seen = set(st)
    for b in st:
        for c in [visit(b, 3, QUICK)] + ([enter(b)] if ready(b) else []):
            if c not in seen: seen.add(c); st.append(c)
    n = {b: 0 if ready(b) else 1 for b in st}; ch = True
    while ch:
        ch = False
        for b in st:
            c = visit(b, 3, QUICK); v = 1 + n[c] if n[c] or not ready(b) else 0
            if ready(b): v = max(v, n[enter(b)] - step)
            if n[b] < v: n[b] = v; ch = True
    return n
if __name__ == '__main__':
    for s in range(10, 16):
        n, r = table(s); print(s, len(n), 'rounds', r, 'most', max(n.values()), 'empty', n[((), ONE)])
