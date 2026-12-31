#!/usr/bin/env python3
"""Which views of four smelters in 11 x 2 need a trail through a sorter with an item set? Computed, not proved.

usage: set_sorter.py LIST...   lists of explore/rest/results on claude/bend2-rest (near.txt.gz, left.txt.gz), or one_tagged.txt:
the lines V of its program run as `columns A|B|C one`, with the drawing's letter for the V
A view: the drawing, six blocks, the ports (tile, side, 1 coal 2 sand 4 out). Each Gate is taken as overflow and as underflow.
A trail as LastSplit.rushed asks for: from an inlet to an outlet, each block handing on for sure within 39 ticks in all.
Then, for what has none: is there one if set sorters may be passed (sure), or passed to either side (maybe), or if gates split too?
"""
import gzip, itertools, re, sys, collections
OV = {'A': (0, 3, 5, 8), 'B': (0, 3, 5, 9), 'C': (0, 3, 6, 9)}
D = [(1, 0), (0, 1), (-1, 0), (0, -1)]
def strip(which):
    own = {x + k: q for q, x in enumerate(OV[which]) for k in (0, 1)}
    pos = [(x, y) for x in range(11) if x not in own for y in (0, 1)]
    side = []
    for x, y in pos:
        r = []
        for a, b in D:
            p = (x + a, y + b)
            r.append(None if not (0 <= p[0] <= 10 and 0 <= p[1] <= 1) else ('S', own[p[0]]) if p[0] in own else ('T', pos.index(p)))
        side.append(r)
    return pos, side
def parse(l, which):
    a, b, c = l.split('|'); w = a.split()
    if w[0] in OV: which = w[0]
    t = [(m[1], [] if m[2] is None else [x.strip() for x in m[2].split(',')]) for m in re.finditer(r'(\w+)(?:\(([^)]*)\))?', b)]
    return which, t, [tuple(map(int, p)) for p in re.findall(r'\((\d+), (\d+), (\d+)\)', c)], a.strip()
def trail(which, t, ports, under, allow_set, limit=39):
    """Least time of a trail, or None. under: the tiles that are underflow gates."""
    pos, side = strip(which); port = {(j, d): v for j, d, v in ports}; best = [None]
    kind = lambda j: t[j][0]
    def aim(j):
        a, b = pos[j], pos[int(t[j][1][1])]
        return 0 if b[0] > a[0] else 1 if b[1] > a[1] else 2 if b[0] < a[0] else 3
    def shut(j, d):
        s = side[j][d]
        if s is None: return port.get((j, d)) != 4          # nothing outside, or an inlet's belt that comes towards us
        if s[0] == 'S': return False
        k = s[1]
        if kind(k) in ('Inert', 'Unl', 'Tray'): return True
        if kind(k) in ('Belt', 'Armored'): return int(t[k][1][0]) == (d + 2) % 4
        if kind(k) == 'Link': return aim(k) == (d + 2) % 4
        return False
    def on(j, d, item, n, time, seen):                      # out of tile j to side d
        s = side[j][d]
        if s is None:
            if port.get((j, d)) == 4 and (best[0] is None or time < best[0]): best[0] = time
        elif s[0] == 'T': into(s[1], d, item, n, time, seen, False)
    def into(j, d, item, n, time, seen, link):
        k = kind(j)
        if time > limit or j in seen: return
        if k in ('Gate', 'Sort'):
            if n >= 2: return
            if k == 'Gate': straight = j not in under
            else:
                s = int(t[j][1][0])
                if s not in (0, 7) and allow_set in (0, 4): return
                straight = bool(s & item)
            if allow_set >= 3 and k == 'Gate':                   # splits: to any side that can take
                if straight and shut(j, d): straight = False     # an overflow gate with nobody ahead
                if not straight:
                    on(j, (d + 1) % 4, item, n + 1, time, seen); on(j, (d + 3) % 4, item, n + 1, time, seen); return
            if straight: return on(j, d, item, n + 1, time, seen)
            r, l = shut(j, (d + 3) % 4), shut(j, (d + 1) % 4)
            if k == 'Sort' and (allow_set >= 3 or allow_set == 2 and s not in (0, 7)):
                on(j, (d + 1) % 4, item, n + 1, time, seen); on(j, (d + 3) % 4, item, n + 1, time, seen)
            elif r != l: on(j, (d + 1) % 4 if r else (d + 3) % 4, item, n + 1, time, seen)
            return
        seen = seen | {j}
        if k == 'Hub':
            for e in range(4):
                s = side[j][e]; q = kind(s[1]) if s and s[0] == 'T' else None
                if q == 'Gate' and s[1] not in under: continue   # a router before an overflow gate is not in Family
                on(j, e, item, 0, time + (8 if q in ('Hub', 'Gate', 'Sort') else 1), seen)
        elif k == 'Link':
            if t[j][1][0] != 'true': return                  # plain bridges are not in Family
            if not link and aim(j) == (d + 2) % 4: return
            into(int(t[j][1][1]), aim(j), item, 0, time + 3, seen, True)
        elif k == 'End':
            back = {(aim(a) + 2) % 4 for a in range(6) if kind(a) == 'Link' and int(t[a][1][1]) == j}
            for e in range(4):
                if e not in back: on(j, e, item, 0, time + 1, seen)
        elif k in ('Belt', 'Armored'):
            r = int(t[j][1][0])
            if r != (d + 2) % 4: on(j, r, item, 0, time + 29, seen)
    for (j, d), v in port.items():
        if v in (1, 2): into(j, (d + 2) % 4, v, 0, 5 if kind(j) in ('Link', 'End') else 6 if kind(j) in ('Belt', 'Armored') else 19, frozenset(), False)
    return best[0]
if __name__ == '__main__':
    for f in sys.argv[1:]:
        L = (gzip.open(f, 'rt') if f.endswith('gz') else open(f)).read().splitlines(); c = collections.Counter(); ex = {}; views = collections.defaultdict(set)
        for l in L:
            if l.count('|') != 2: continue
            w, t, ports, tag = parse(l, None); gates = [j for j in range(6) if t[j][0] == 'Gate']
            has = any(k == 'Sort' and a[0] not in '07' for k, a in t)
            for u in itertools.product((0, 1), repeat=len(gates)):
                under = {j for j, x in zip(gates, u) if x}
                tries = [('trail without a set sorter', 0, 39), ('set sorter needed, sure', 1, 39), ('set sorter needed, maybe', 2, 39), ('no set sorter, but a gate or sorter splits', 4, 39), ('set sorter and a split at a gate', 3, 39), ('late', 3, 9999)]
                k = ('set sorter in the print' if has else 'no set sorter', next((n for n, how, lim in tries if trail(w, t, ports, under, how, lim) is not None), 'no trail'))
                c[k] += 1; views[k].add(l); ex.setdefault(k, (l, sorted(under)))
        print(f, len(L), 'views;', sum(c.values()), 'with each choice of gates')
        for k in sorted(c): print(f'  {c[k]:6} ({len(views[k])} views) {k[0]}, {k[1]}   e.g. {ex[k][0]} under {ex[k][1]}')
