#!/usr/bin/env python3
"""Two machines with g empty tiles between them, nothing else: nodes in a line that join
them. A node's middle must be less than its range from the next block's near edge."""
def most(n, size, r):
    a = max(d for d in range(r+1) if d + (size/2 % 1) < r) + (size/2 % 1)   # middle to edge, machines on whole tiles
    return int(2*a + (n-1)*(a+size/2))
print("nodes  small: gap, tiles   large: gap, tiles   surge tower: gap, tiles")
for n in range(1, 14): print("%5d %11d %6d %12d %6d %16s %6s" % (n, most(n,1,6), n, most(n,2,15), 4*n, *((most(n,2,40), 4*n) if n < 4 else ("", ""))))
def need(g, size, r): return next(n for n in range(1, 99) if most(n, size, r) >= g)
for name, r in (("large", 15), ("surge tower", 40)):
    wins = [g for g in range(1, 200) if 4*need(g, 2, r) < need(g, 1, 6)]
    print(name, "takes fewer tiles than small nodes at gaps", (str(wins[0])+" up: "+str(wins[:3])+"..") if wins else "never (1 to 199)")
