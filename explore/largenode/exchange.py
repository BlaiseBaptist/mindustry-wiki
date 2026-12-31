#!/usr/bin/env python3
"""A large node (2x2) against four small ones on the same four tiles. Same tiles, same
touching, and 4 x 10 link places against 15; what a small node lacks is range (6 tiles
from its middle to the nearest edge, against 15). For each box: at which places of the
large node is some block of size 1 or 2 out of reach of all four tiles?
Where there is none, every print with a large node has a twin of the same size without."""
def gap(p, a, s): return max(a-p, 0, p-a-s)
def near(px, py, x, y, s, r): return gap(px, x, s)**2 + gap(py, y, s)**2 < r*r
def lost(w, h, s):
    out = []
    for by in range(h-1):
        for bx in range(w-1):
            node = {(bx+i, by+j) for i in (0,1) for j in (0,1)}
            for y in range(h-s+1):
                for x in range(w-s+1):
                    if node & {(x+i, y+j) for i in range(s) for j in range(s)}: continue
                    if near(bx+1, by+1, x, y, s, 15) and not any(near(i+.5, j+.5, x, y, s, 6) for i, j in node):
                        out.append((bx, by)); break
                else: continue
                break
    return out
def room(k, w, h):
    """k smelters, each on a free cell, and the node fit in the box? For h = 2 by columns, else by area."""
    if h == 2: return 2*(w - 2*k - 2) >= k and w >= 2*k+2
    return w*h >= 4*k + 4 + -(-k//6)       # a free cell touches at most 4 smelters; 6 is safe
if __name__ == "__main__":
    print("places of the large node where four small ones don't reach every block")
    print("box    places  a 1x1 is lost  a smelter is lost")
    for h in range(2, 11):
        for w in range(h, 25):
            if w*h > 120: continue
            a, b = lost(w, h, 1), lost(w, h, 2)
            print("%-6s %5d %8d %14d" % ("%dx%d" % (w, h), (w-1)*(h-1), len(a), len(b)))
    # Do the links fit? Of up to 15 blocks at most 10 (9 with the grid's link) go to one small
    # node. By Hall it is enough that for each set of tiles at most 9 + 10 (n - 1) blocks can be
    # reached from that set alone; blocks are counted as cells, so this is on the safe side.
    from itertools import combinations
    print("\nsmall boxes where that isn't sure:")
    for h in range(2, 9):
        for w in range(h, 10):
            if lost(w, h, 1): continue
            bad = 0
            for by in range(h-1):
                for bx in range(w-1):
                    node = [(bx+i, by+j) for i in (0,1) for j in (0,1)]
                    seen = [frozenset(n for n in node if near(n[0]+.5, n[1]+.5, x, y, 1, 6)) for y in range(h) for x in range(w) if (x, y) not in node]
                    bad += any(sum(c <= set(t) for c in seen) > 10*r-1 for r in (1, 2) for t in combinations(node, r) if 10*r-1 < 15)
            if bad: print("%dx%d at %d places" % (w, h, bad))
    print("(end)")
