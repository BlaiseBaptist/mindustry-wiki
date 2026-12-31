"""Counts the designs of explore/cheap/results/one_inlet_trails.txt.gz (claude/bend2-cheap 8589b2c) that have no trail for LastSplit.rushed, by shape.
usage: no_way.py one_inlet_trails.txt   (unpacked)
two: with a gate or sorter splitting to either side that takes there is a way out within 39 ticks; none: there is none.
The way is searched here again, on the strip, not with cheap's program."""
import re, sys, collections
OV = {'A': (0, 3, 5, 8), 'B': (0, 3, 5, 9), 'C': (0, 3, 6, 9)}; D = [(1, 0), (0, 1), (-1, 0), (0, -1)]
def strip(w):
    own = {x + k: q for q, x in enumerate(OV[w]) for k in (0, 1)}; pos = [(x, y) for x in range(11) if x not in own for y in (0, 1)]
    def s(p): return ('S', own[p[0]]) if p[0] in own and 0 <= p[1] < 2 else ('T', pos.index(p)) if p in pos else None
    return pos, [[s((x + a, y + b)) for a, b in D] for x, y in pos]
def way(w, t, port, under, split):
    pos, side = strip(w); K = lambda j: t[j][0]
    aim = lambda j: next(i for i, (a, b) in enumerate(D) if (lambda p, q: (a and (q[0] - p[0]) * a > 0) or (b and (q[1] - p[1]) * b > 0))(pos[j], pos[int(t[j][1][1])]))
    back = lambda j: {(aim(a) + 2) % 4 for a in range(6) if K(a) == 'Link' and int(t[a][1][1]) == j}
    def takes(j, d):
        s = side[j][d]
        if s is None: return port.get((j, d)) == 4
        if s[0] == 'S': return True
        return not (K(s[1]) in ('Inert', 'Unl', 'End') or K(s[1]) == 'Link' and aim(s[1]) == (d + 2) % 4 or K(s[1]) == 'Belt' and int(t[s[1]][1][0]) == (d + 2) % 4)
    best = [99]
    def out(j, d, i, n, c, seen):
        s = side[j][d]
        if s is None:
            if port.get((j, d)) == 4: best[0] = min(best[0], c)
        elif s[0] == 'T': enter(s[1], d, i, n, c, seen)
    def enter(j, d, i, n, c, seen):
        k = K(j)
        if c > 39 or j in seen: return
        if k in ('Gate', 'Sort'):
            if n > 1: return
            ahead = (j not in under) if k == 'Gate' else bool(int(t[j][1][0]) & i)
            l, r = (d + 1) % 4, (d + 3) % 4
            if k == 'Gate' and ahead and not takes(j, d) and split: ahead = False
            if k == 'Gate' and not ahead and not takes(j, l) and not takes(j, r): ahead = True
            if ahead: return out(j, d, i, n + 1, c, seen)
            for a, b in ((l, r), (r, l)):
                if takes(j, a) and (split or not takes(j, b)): out(j, a, i, n + 1, c, seen)
        elif k == 'Link':
            if aim(j) != (d + 2) % 4: land(int(t[j][1][1]), i, c + 3, seen | {j})
        elif k == 'Hub': hand(j, i, c, seen, 8, set())
        elif k == 'Belt' and int(t[j][1][0]) != (d + 2) % 4: out(j, int(t[j][1][0]), i, 0, c + 29, seen | {j})
    def hand(j, i, c, seen, slow, no):
        for e in range(4):
            if e not in no: out(j, e, i, 0, c + (slow if side[j][e] and side[j][e][0] == 'T' and K(side[j][e][1]) != 'Link' else 1), seen | {j})
    def land(j, i, c, seen):
        if K(j) == 'Link': land(int(t[j][1][1]), i, c + 3, seen | {j})
        elif K(j) == 'End': hand(j, i, c, seen, 1, back(j))
    for (j, d), v in port.items():
        if v not in (1, 2): continue
        if K(j) in ('Link', 'End'): land(j, v, 5, frozenset())
        else: enter(j, (d + 2) % 4, v, 0, 19, frozenset())
    return best[0] < 40
c = collections.Counter(); ex = collections.defaultdict(list); vs = collections.defaultdict(set)
for l in open(sys.argv[1]):
    if l[0] == '#': continue
    head, b, p, u = l.rstrip('\n').split(' | '); none = l.startswith('none'); w = re.search(r'\b([ABC]) ', head)[1]
    t = [(m[1], [] if m[2] is None else [x.strip() for x in m[2].split(',')]) for m in re.finditer(r'(\w+)(?:\(([^)]*)\))?', b)]
    port = {(int(a), int(d)): int(v) for a, d, v in re.findall(r'\((\d+), (\d+), (\d+)\)', p)}; under = set(map(int, re.findall(r'\d+', u)))
    k = (w, 'trail' if way(w, t, port, under, False) else 'two sides' if way(w, t, port, under, True) else 'no way', 'cheap: none' if none else 'cheap: trail'); c[k] += 1; vs[k].add(b + p); ex[k].append((b, sorted(port.items()), sorted(under)))
for k in sorted(c): print(c[k], 'in', len(vs[k]), 'views', *k)
print()
for k in sorted(ex):
    if 'no way' in k[1]:
        s = collections.Counter()
        for b, p, u in ex[k]: s[(b, str([(j, d) for (j, d), v in p if v == 4]), str(u))] += 1
        for x, n in sorted(s.items()): print(k[0], n, *x)
