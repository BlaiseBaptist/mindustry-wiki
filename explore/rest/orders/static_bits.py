"""For each design of prints.txt the starts of its gates and sorters that need a run of their own. usage: python3 static_bits.py > starts.txt
A turn bit counts as settled for the whole print where every gate and sorter has a side that never takes: outside, a node, an unloader or a
phase conveyor without a link. e: the bit for ways between north and south, n: for ways between east and west."""
import re, sys, os, collections, itertools
h = os.path.dirname(os.path.abspath(__file__)) + '/'
D = {0: (1, 0), 1: (0, 1), 2: (-1, 0), 3: (0, -1)}
def read(line):
    """name, blocks by corner, what stands where"""
    name, sm, node, blocks, ins, outs = line.split(';'); ints = lambda s: [int(x) for x in s.split()]; t = {}; w = blocks.split()
    sm = ints(sm)
    for i in range(0, len(sm), 2): t[sm[i], sm[i+1]] = ('Smelter', None)
    for i in range(0, len(w), 6): t[int(w[i+1]), int(w[i+2])] = (w[i], None if int(w[i+4]) < 0 else (int(w[i+4]), int(w[i+5])))
    t[tuple(ints(node))] = ('Node', None); occ = {}
    for (x, y), b in t.items():
        for dx in range(2 if b[0] == 'Smelter' else 1):
            for dy in range(2 if b[0] == 'Smelter' else 1): occ[x+dx, y+dy] = 'End' if b == ('Phase', None) else b[0]
    c = ints(outs)
    for i in range(0, len(c), 3): d = D[c[i+2]]; occ[c[i]+d[0], c[i+1]+d[1]] = 'Outlet'
    return name, t, occ
def starts(line):
    name, t, occ = read(line); gates = [p for p, b in t.items() if b[0] in ('Over', 'Under', 'Inv')]
    can = lambda p: occ.get(p) not in (None, 'Unl', 'Node', 'End')
    e = any(can((x, y+1)) and can((x, y-1)) for x, y in gates); n = any(can((x+1, y)) and can((x-1, y)) for x, y in gates)
    return gates, e, n, list(itertools.product([r for r in range(4) if (e or r % 2 == 0) and (n or r < 2)], repeat=len(gates)))
if __name__ == '__main__':
    C = collections.Counter(); tot = 0
    for k, l in enumerate(open(h + 'prints.txt').read().strip().split('\n')):
        g, e, n, r = starts(l); tot += len(r); C[l[:2], len(g), e, n] += 1
        for x in r: print(k, ' '.join(f'{a},{b}:{q}' for (a, b), q in zip(g, x)))
    print(tot, 'starts', dict(C), file=sys.stderr)
