# Whatever the rules for ports: at most how many of n smelters in a w x h box touch a tile that is neither smelter nor the one node?
# A smelter gets coal and sand only from such a tile (smelters hand out nothing but silicon, and take none), so a print makes at most
# 1.5 silicon/s for each of them. Prints: tiles left over, packings, the maximum, packings (with a node tile) that reach 8 and 9.
import sys
def run(w, h, n):
    best = tot = 0; reach = {8: 0, 9: 0}
    full = (1 << w*h) - 1
    at = lambda x, y: 1 << (y*w + x) if 0 <= x < w and 0 <= y < h else 0
    body, rim = {}, {}
    for y in range(h-1):
        for x in range(w-1):
            c = y*w + x
            body[c] = at(x,y)|at(x+1,y)|at(x,y+1)|at(x+1,y+1)
            rim[c] = at(x-1,y)|at(x-1,y+1)|at(x+2,y)|at(x+2,y+1)|at(x,y-1)|at(x+1,y-1)|at(x,y+2)|at(x+1,y+2)
    cs = sorted(body)
    def go(i, used, s):
        nonlocal best, tot
        if len(s) == n:
            tot += 1
            free = full & ~used
            m = 0
            r = [rim[c] & free for c in s]
            f = free
            while f:
                b = f & -f; f ^= b
                m = max(m, sum(1 for q in r if q & ~b))
            best = max(best, m)
            for k in reach: reach[k] += m >= k
            return
        for j in range(i, len(cs)):
            if not body[cs[j]] & used: go(j+1, used | body[cs[j]], s + [cs[j]])
    go(0, 0, [])
    return tot, best, reach
lo, hi = int(sys.argv[1]), int(sys.argv[2])
for a in range(lo, hi+1):
    for w in range(2, a+1):
        if a % w or w > a//w: continue
        h = a//w
        for n in range(8, min((w//2)*(h//2), (a-2)//4) + 1):
            t, b, r = run(w, h, n)
            print(f"{a}: {w}x{h} smelters {n} left {a-4*n} packings {t}, at most {b} touch a mover; packings where 8 can {r[8]}, 9 can {r[9]}", flush=True)
