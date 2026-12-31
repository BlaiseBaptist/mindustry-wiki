"""The 112 designs of cases.txt in every drawing that counts for itself: B in four (as listed, left and right swapped, x and y swapped, both), C, which is its own
mirror image, in two. usage: python3 frames.py > prints.txt. Lines as in cases.txt, but the smelters with x and y; the name starts with the frame and the line of cases.txt."""
import os
h = os.path.dirname(os.path.abspath(__file__)) + '/'
ints = lambda s: [int(x) for x in s.split()]
def framed(l, f, name=None):
    old, sm, node, blocks, ins, outs = l.split(';')
    def at(x, y, s=1):
        if f & 1: x = 11 - s - x
        return (y, x) if f & 2 else (x, y)
    def way(d):
        if f & 1 and d % 2 == 0: d = 2 - d
        return {0: 1, 1: 0, 2: 3, 3: 2}[d] if f & 2 else d
    j = lambda *a: ' '.join(map(str, a)); w = blocks.split(); o = []
    for i in range(0, len(w), 6):
        x, y, item, u, v = ints(' '.join(w[i+1:i+6])); o.append(j(w[i], *at(x, y), item, *(at(u, v) if u >= 0 else (-1, -1))))
    c = ints(ins); a = [j(c[i], *at(c[i+1], c[i+2]), way(c[i+3])) for i in range(0, len(c), 4)]; c = ints(outs); b = [j(*at(c[i], c[i+1]), way(c[i+2])) for i in range(0, len(c), 3)]
    return [name or old, ' '.join(j(*at(x, 0, 2)) for x in ints(sm)), j(*at(*ints(node))), ' '.join(o), ' '.join(a), ' '.join(b)]
if __name__ == '__main__':
    ls = open(h + 'cases.txt').read().strip().split('\n'); same = lambda q: (sorted(zip(*[iter(q[1].split())]*2)), q[2], sorted(zip(*[iter(q[3].split())]*6)), sorted(zip(*[iter(q[4].split())]*4)), sorted(zip(*[iter(q[5].split())]*3)))
    C = [l for l in ls if l.split()[1] == 'C']; key = lambda f: sorted(map(repr, (same(framed(l, f)) for l in C)))
    assert key(0) == key(1), 'the 16 of C are not closed under left and right'
    for f in range(4):
        for k, l in enumerate(ls):
            if l.split()[1] == 'B' or f in (0, 2): print(';'.join(framed(l, f, f'F{f} K{k} ' + l.split(';')[0])))
