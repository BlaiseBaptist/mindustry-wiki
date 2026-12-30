#!/usr/bin/env python3
"""columns.py : what one column of two free tiles between two smelters can do, and whether three such columns can
feed four smelters without letting coal or sand out.

A summary is what the column does with coal, with sand and with silicon, as functions of what comes over the links.
"""
import itertools, sys
C, S, X = 1, 2, 4      # coal, sand, silicon; as a port X is an outlet
KINDS = ['.', 'R', 'X', 'G', 'E'] + [k + str(r) for k in 'BAT' for r in range(4)] + ['F' + str(s) for s in range(8)] + ['U1', 'U2', 'U4', 'U7'] + ['V', 'L']
# V: linked to the other tile of the column. L: linked to another column
OUTSIDE = 'edge'
def column(east, a, b, ports):
    """a below, b above. ports[j]: set of bits at the outer side of tile j; at the edge also ports[2+j] at the east."""
    t = (a, b)
    def side(j, d):  # what is on side d of tile j
        if d == 2: return 'W'
        if d == 0: return 'E' if east else ('P', 2 + j)
        if d == 1: return ('P', 1) if j == 1 else ('T', 1)
        return ('P', 0) if j == 0 else ('T', 0)
    tray = [t[j][0] == 'T' and (t[1-j][0] == 'T' and (t[j][1] == '13'[j] or t[1-j][1] == '13'[1-j])) for j in (0, 1)]
    def enter(j, d, n, belt, port):
        k = t[j]; c = k[0]
        if c == 'R': return [(j, 9)]
        if c == 'X': return [(j, d)]
        if c in 'GF': return [(j, 10 + 4 * n + d)] if n < 2 else []
        if c == 'B': return [(j, 9)] if int(k[1]) != (d + 2) % 4 else []
        if c == 'A': return [(j, 9)] if int(k[1]) == d or belt and int(k[1]) != (d + 2) % 4 else []
        if c == 'T': return [(j, 9)] if tray[j] else []
        if c == 'E': return [(j, 9)] if port else []
        if c == 'V': return [(j, 9)] if port or d != (3, 1)[j] else []
        if c == 'L': return [(j, 9)]     # at best: the link's direction is left out
        return []
    lets = lambda j, i: t[j][0] == 'U' and int(t[j][1]) & i
    def flood(start, i):
        seen, todo, got = set(start), list(start), set()
        while todo:
            j, s = todo.pop(); k = t[j]; c = k[0]; new = []
            n = 0 if s < 10 else (s - 10) // 4 + 1
            if c == 'V': new += [(1 - j, 9)]; outs = []
            elif c == 'L': got.add(('L', j)); outs = []
            elif c in 'RUT': outs = range(4)
            elif c == 'E': outs = [e for e in range(4) if not (t[1-j] == 'V' and e == (1, 3)[j])]
            elif c in 'BA': outs = [int(k[1])]
            elif c == 'X': outs = [s]
            elif c == '.': outs = []
            else:
                d = (s - 10) % 4; turn = [(d + 1) % 4, (d + 3) % 4]
                outs = [d] + turn if c == 'G' else [d] if int(k[1]) & i else turn
            for e in outs:
                w = side(j, e)
                if w in ('W', 'E'): got.add(w)
                elif w[0] == 'P': got.add(w)
                else:
                    new += enter(w[1], e, n, c in 'BA', False)
                    if c == 'T' and (lets(w[1], i) or int(k[1]) == e and t[w[1]] != '.'): new += [(w[1], 9)]
            for x in new:
                if x not in seen: seen.add(x); todo.append(x)
        return got, seen
    span = lambda j: t[j][0] in 'EVL'
    def raw(i, inn, on):
        """in: the tiles item i comes into over a link. on: a smelter here holds i. (feeds, sends) or None if i gets out."""
        st = [(j, 9) for j in (0, 1) if inn[j]]
        for p, bits in enumerate(ports):
            if bits & i: st += enter(p % 2, (1, 3)[p % 2] if p < 2 else 2, 0, True, True)
        tap = [(j, 9) for j in (0, 1) if lets(j, i)]
        got, _ = flood(st + (tap if on else []), i)
        if 'W' in got or 'E' in got: got, _ = flood(st + tap, i)
        if any(g[0] == 'P' and ports[g[1]] & X for g in got): return None
        return ('W' in got, 'E' in got), (('L', 0) in got, ('L', 1) in got)
    def leaves(st, go):
        got, _ = flood(st, X)
        return any(g[0] == 'P' and ports[g[1]] & X or g[0] == 'L' and go[g[1]] for g in got)
    def out(go):
        """go: silicon sent over the link of tile j gets out. (drains, exits)"""
        d = [leaves([x for j in (0, 1) for x in enter(j, 0 if w == 0 else 2, 0, False, False)] + [(j, 9) for j in (0, 1) if lets(j, X)], go) for w in (0, 1)]
        return tuple(d), tuple(span(j) and leaves([(j, 9)], go) for j in (0, 1))
    if any(t[j] == 'V' and t[1-j] not in ('E', 'L') for j in (0, 1)): return None
    b2 = [(x, y) for x in (0, 1) for y in (0, 1)]
    ins = [q for q in b2 if all(span(j) or not q[j] for j in (0, 1))]
    gos = [q for q in b2 if all(t[j] == 'L' or not q[j] for j in (0, 1))]
    return (tuple((q, on, raw(C, q, on)) for q in ins for on in (0, 1)), tuple((q, on, raw(S, q, on)) for q in ins for on in (0, 1)), tuple((q, out(q)) for q in gos))
def kind(k): return k if k in 'EVL' else '.' if k == '.' else '-'
def table(east):
    out = {}
    for a, b in itertools.product(KINDS, repeat=2):
        for ports in itertools.product((0, C, S, X), repeat=2 if east else 4):
            if any(ports[p] and (a, b)[p % 2] == '.' for p in range(len(ports))): continue
            r = column(east, a, b, ports)
            if r is None or r[0][0][2] is None or r[1][0][2] is None: continue
            out.setdefault((kind(a), kind(b)) + r, (a, b, ports))
    return out
if __name__ == '__main__':
    for east in (True, False): print('between two smelters' if east else 'at the edge', len(table(east)), 'summaries')
