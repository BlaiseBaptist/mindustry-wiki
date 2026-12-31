#!/usr/bin/env python3
"""The least box for k smelters and one 2x2 node, if each smelter touches a cell that is
neither a smelter's nor the node's. With more than k smelters nothing is asked but room.
What model/LargeNode.bend proves; here only computed."""
def cover(c): return {(c[0]+a, c[1]+b) for a in (0,1) for b in (0,1)}
def ring(c):
    x, y = c
    return [(x-1,y),(x-1,y+1),(x+2,y),(x+2,y+1),(x,y-1),(x+1,y-1),(x,y+2),(x+1,y+2)]
def packs(cs, n, used):
    if n == 0: yield []; return
    for i, c in enumerate(cs):
        if used & cover(c): continue
        for r in packs(cs[i+1:], n-1, used | cover(c)): yield [c]+r
def fits(k, w, h):
    cs = [(x,y) for y in range(h-1) for x in range(w-1)]
    for n in (k, k+1):
        for ss in packs(cs, n, set()):
            t = set().union(*map(cover, ss))
            for b in cs:
                if cover(b) & t: continue
                if n > k: return ss, b
                full = t | cover(b)
                if all(any(0<=x<w and 0<=y<h and (x,y) not in full for x,y in ring(s)) for s in ss): return ss, b
if __name__ == "__main__":
    for k in range(1, 6):
        for a in range(1, 40):
            hit = next((( w, a//w, f) for w in range(2, a//2+1) if a % w == 0 and a//w > 1 for f in [fits(k, w, a//w)] if f), None)
            if hit: print(k, "smelters: least area", a, "box %dx%d" % hit[:2], hit[2]); break
