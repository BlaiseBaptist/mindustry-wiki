# The least number phi of each titanium belt state with: a visit that passes nothing raises it by at most 1,
# a visit that passes an item lowers it by at least 4, a new item doesn't raise it. python3 explore/phase/potential.py
import collections
from gen_belt import visit, enter, ONE
Q = 43003360
def graph():
    start = ((), ONE); seen = {start}; q = collections.deque(seen); edges = []
    while q:
        s = q.popleft(); nx = []
        for ok in (0, 1):
            t = visit(s, ok, Q); nx.append((t, 4 if len(t[0]) < len(s[0]) else -1))
        e = enter(s)
        if e: nx.append((e, 0))
        for t, w in nx:
            edges.append((s, t, w))
            if t not in seen: seen.add(t); q.append(t)
    return seen, edges
def least():
    seen, edges = graph(); phi = dict.fromkeys(seen, 0)
    for rounds in range(400):
        ch = False
        for s, t, w in edges:
            if phi[t] + w > phi[s]: phi[s] = phi[t] + w; ch = True
        if not ch: return phi, edges
    raise SystemExit('no such number: the belt can hand on more than one item in 5 visits for ever')
if __name__ == '__main__':
    phi, edges = least(); print(len(phi), 'states', sorted(collections.Counter(phi.values()).items()), 'empty', phi[((), ONE)])
    byb = collections.defaultdict(set)
    for (b, low), v in phi.items(): byb[b].add(v)
    print('places', len(byb), 'where it depends on low', sum(len(v) > 1 for v in byb.values()))
    for (b, low), v in phi.items():
        if v == 5: print([round(x / ONE, 4) for x in b])
