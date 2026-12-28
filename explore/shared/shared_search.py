#!/usr/bin/env python3
"""Footprints for k running smelters when one block may be several ports.

usage: shared_search.py K MAX_AREA [--surely] [--list]

For every box of at most MAX_AREA tiles this goes through every place for the
smelters and the node, and every kind for the other tiles ("movers"). Only
conditions that every working print must meet are tested, so "none" is a lower
bound and a hit is a footprint, not a print known to run.

Kinds of mover: P plain (belts, sorters, gates, junction, router, a tile of a
distributor, plastanium), U unloader, S a bridge or phase conveyor with a link,
E one without. An empty tile or a second node is a P that is not used.
Who can hand an item to whom:
  P, U, E -> P or S that touch it, smelters that touch it (coal, sand), an
             outlet of its own; P -> U too (an unloader empties plastanium)
  S       -> the one S or E it links in its row or column, nothing else
  smelter -> P or S that touch it (silicon), U that touches it (all three)
  outside -> an inlet that is P, S or E, never U.
Ports: a port needs an outside side of its tile to itself, so a tile with n
outside sides is at most n ports. One coal and one sand inlet (k <= 10, P10);
any number of outlets. A linked bridge hands only to its target, so S is no
outlet. An unloader that is an outlet moves silicon only: outside takes all
there is, and the smelters beside it always hold coal or sand.
For k = 5 more than 12 sand/s must come in, so the sand inlet is a phase
conveyor: S or E.
--surely adds: an E or a k = 5 sand inlet that hands coal or sand to an outlet
of its own leaks. That is what the game does, but it is an argument about
timing, so it is off unless asked for.
"""
import itertools, sys
D4 = ((1, 0), (0, 1), (-1, 0), (0, -1))

def placings(w, h, k):
    spots = [(x, y) for y in range(h - 1) for x in range(w - 1)]
    def go(i, used, got):
        if len(got) == k:
            yield tuple(got); return
        for j in range(i, len(spots)):
            x, y = spots[j]
            body = {(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)}
            if not body & used:
                yield from go(j + 1, used | body, got + [(x, y)])
    yield from go(0, frozenset(), [])

def first_of_symmetry(w, h, smelters, node):
    """Whether this drawing is the least of its mirror images and turns."""
    def key(f):
        s = tuple(sorted(min(f(x + a, y + b) for a in (0, 1) for b in (0, 1)) for x, y in smelters))
        return s, f(*node)
    maps = [lambda x, y: (x, y), lambda x, y: (w - 1 - x, y), lambda x, y: (x, h - 1 - y),
            lambda x, y: (w - 1 - x, h - 1 - y)]
    if w == h:
        maps += [lambda x, y, f=f: f(x, y)[::-1] for f in maps[:4]]
    mine = key(maps[0])
    return all(mine <= key(f) for f in maps)

class Foot:
    def __init__(s, w, h, smelters, node):
        s.w, s.h, s.k = w, h, len(smelters)
        s.smelters, s.node = smelters, node
        own = {(x + a, y + b): i for i, (x, y) in enumerate(smelters) for a in (0, 1) for b in (0, 1)}
        s.mov = [(x, y) for y in range(h) for x in range(w) if (x, y) not in own and (x, y) != node]
        at = {c: i for i, c in enumerate(s.mov)}
        s.n = len(s.mov)
        s.near, s.ovens, s.outside = [], [], []
        for x, y in s.mov:
            nb = [(x + a, y + b) for a, b in D4]
            s.near.append([at[c] for c in nb if c in at])
            s.ovens.append({own[c] for c in nb if c in own})
            s.outside.append(sum(not (0 <= a < w and 0 <= b < h) for a, b in nb))
        s.line = [[j for j in range(s.n) if j != i and (s.mov[i][0] == s.mov[j][0] or s.mov[i][1] == s.mov[j][1])]
                  for i in range(s.n)]
        s.beside = [[i for i in range(s.n) if q in s.ovens[i]] for q in range(s.k)]

def reach(f, kind, to, start, outs, surely):
    """Smelters that coal or sand can get to from the inlet `start`."""
    seen, got, todo = {start}, set(), [start]
    def push(j):
        if j not in seen and not (j in outs and (kind[j] == 'U' or surely and kind[j] == 'E')):
            seen.add(j); todo.append(j)
    if start in outs and surely and kind[start] == 'E':
        return got
    while todo:
        i = todo.pop()
        if kind[i] == 'S':
            push(to[i]); continue
        for j in f.near[i]:
            if kind[j] in 'PS' or kind[j] == 'U' and kind[i] == 'P':
                push(j)
        for q in f.ovens[i] - got:
            got.add(q)
            for j in f.beside[q]:
                if kind[j] == 'U':
                    push(j)
    return got

def drained(f, kind, to, outs):
    """Smelters whose silicon can get to an outlet."""
    ok = set(outs); grew = True
    while grew:
        grew = False
        for i in range(f.n):
            if i in ok: continue
            if kind[i] == 'S': good = to[i] in ok
            else: good = any(j in ok and (kind[j] in 'PS' or kind[j] == 'U' and kind[i] == 'P') for j in f.near[i])
            if good: ok.add(i); grew = True
    return {q for i in ok if kind[i] != 'E' for q in f.ovens[i]}

def hits(f, surely):
    if any(not b for b in f.beside): return
    k = f.k
    for kind in itertools.product('PUSE', repeat=f.n):
        spans = [i for i in range(f.n) if kind[i] == 'S']
        for links in itertools.product(*[[j for j in f.line[i] if kind[j] in 'SE'] for i in spans]):
            to = dict(zip(spans, links))
            if any(to.get(to[i]) == i for i in spans): continue   # two that link each other are unlinked
            # An E that nothing links to and that is no inlet never holds anything; harmless.
            inl = [i for i in range(f.n) if kind[i] != 'U' and f.outside[i]]
            for c in inl:
                for s in inl:
                    if k >= 5 and kind[s] == 'P': continue
                    room = list(f.outside); room[c] -= 1; room[s] -= 1
                    if room[c] < 0 or room[s] < 0: continue
                    can = [i for i in range(f.n) if room[i] > 0 and kind[i] != 'S']
                    must = [i for i in can if kind[i] == 'P']; may = [i for i in can if kind[i] != 'P']
                    for m in range(1 << len(may)):
                        outs = must + [e for b, e in enumerate(may) if m >> b & 1]
                        if len(drained(f, kind, to, outs)) == k and len(reach(f, kind, to, c, outs, surely)) == k \
                                and len(reach(f, kind, to, s, outs, surely)) == k:
                            yield kind, to, c, s, outs

def main():
    k, top = int(sys.argv[1]), int(sys.argv[2]); surely = '--surely' in sys.argv; show = '--list' in sys.argv
    low = 4 * k + 2 + -(-(k + 1) // 14)
    for area in range(low, top + 1):
        for h in range(1, area + 1):
            if area % h or area // h < h: continue
            w = area // h; n = feet = good = 0
            for sm in placings(w, h, k):
                taken = {(x + a, y + b) for x, y in sm for a in (0, 1) for b in (0, 1)}
                for node in [(x, y) for y in range(h) for x in range(w) if (x, y) not in taken]:
                    if not first_of_symmetry(w, h, sm, node): continue
                    f = Foot(w, h, sm, node); feet += 1; got = list(hits(f, surely)); n += len(got)
                    if got:
                        good += 1
                        kind, to, c, s, outs = got[0]
                        print('   smelters', *sm, 'node', node, 'movers', *f.mov, '|', len(got), 'ways, first', ''.join(kind), to, 'coal', c, 'sand', s, 'out', outs, flush=True)
                        if show:
                            for g in got: print('     ', ''.join(g[0]), g[1], *g[2:])
            print(f'k={k} {w}x{h}={area}: {feet} footprints, {good} left, {n} ways', flush=True)
if __name__ == '__main__': main()
