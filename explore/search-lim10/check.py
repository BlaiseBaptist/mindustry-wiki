#!/usr/bin/env python3
"""Checks what `lim10 certify K W H 4 0 99999999 N` writes: python3 check.py N W H < certificate

N is the number of smelters in the box, which may be more than the K that the request needs.

It trusts neither HiGHS nor the search. It checks, with whole numbers only, that
- every placement of N smelters in the box is the image of a listed tiling under a symmetry of the box,
- each split covers all cases: some row says that at most one of the two sets of columns is 1 (columns are 0 or 1),
- each leaf's multipliers show that column 0 (theta, the share of full speed) is below 1.
It takes the rows themselves as given; README.md has the reason for each kind.
"""
import sys

ONE = 1 << 40


def placements(w, h, k):
    def go(at, used, s):
        if len(s) == k:
            yield tuple(s)
            return
        for c in range(at, w * h):
            x, y = c % w, c // w
            if x + 1 >= w or y + 1 >= h:
                continue
            f = {(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)}
            if not f & used:
                yield from go(c + 1, used | f, s + [(x, y)])
    return go(0, frozenset(), [])


def images(s, w, h):
    for t in range(8 if w == h else 4):
        v = [(w - 2 - x if t & 1 else x, h - 2 - y if t & 2 else y) for x, y in s]
        yield tuple(sorted((((y, x) if t & 4 else (x, y)) for x, y in v), key=lambda p: (p[1], p[0])))


def main():
    k, w, h = map(int, sys.argv[1:4])
    lines = sys.stdin
    seen, leaves, deepest = set(), 0, 0
    for line in lines:
        word, rest = line.split(' ', 1)
        assert word == 'tiling', line[:50]
        tiling = [tuple(map(int, p.split(','))) for p in rest.split()]
        ub = list(map(int, next(lines).split()[1:]))
        rows, groups = [], []
        # places in the tree still to visit: the columns set to 0 there
        todo = [frozenset()]
        for line in lines:
            word, _, rest = line.rstrip('\n').partition(' ')
            if word in ('le', 'eq'):
                rhs, _, terms = rest.partition(' ')
                terms = [tuple(map(int, t.split(':'))) for t in terms.split()]
                rows.append((word == 'eq', int(rhs), terms))
                if int(rhs) == 1 and all(a == 1 and ub[c] == 1 for c, a in terms):
                    groups.append({c for c, _ in terms})
            elif word == 'split':
                zero = todo.pop()
                a, b = ({int(c) for c in part.split(',')} for part in rest.split('|'))
                assert any(a | b <= g for g in groups), 'a split without a row'
                todo += [zero | b, zero | a]
                deepest = max(deepest, len(todo))
            elif word == 'leaf':
                zero = todo.pop()
                d, total = [0] * len(ub), 0
                d[0] = ONE
                for t in rest.split():
                    r, m = map(int, t.split(':'))
                    eq, rhs, terms = rows[r]
                    if m < 0 and not eq:
                        continue
                    total += m * rhs
                    for c, a in terms:
                        d[c] -= m * a
                total += sum(v * u for c, (v, u) in enumerate(zip(d, ub)) if v > 0 and c not in zero)
                assert total < ONE, 'a leaf that proves nothing'
                leaves += 1
            else:
                assert word == 'end' and not todo, word
                break
        seen.update(images(tiling, w, h))
    n = 0
    for p in placements(w, h, k):
        assert p in seen, f'missing: {p}'
        n += 1
    print(f'{k} smelters in {w}x{h}: all {n} placements refuted, {leaves} leaves checked')


main()
