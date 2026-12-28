# prints with more than 9 smelters of which 9 run: can 9 of them touch a tile that is neither smelter nor the one node?
import itertools
def run(w,h,k):
    best=0
    def go(c,used,s):
        nonlocal best
        if len(s)==k:
            free=[(x,y) for x in range(w) for y in range(h) if (x,y) not in used]
            for n in free:
                m=set(free)-{n}
                t=sum(any((x+a,y+b) in m for a,b in ((-1,0),(-1,1),(2,0),(2,1),(0,-1),(1,-1),(0,2),(1,2))) for x,y in s)
                best=max(best,t)
            return
        for c in range(c,w*h):
            x,y=c%w,c//w
            if x+1>=w or y+1>=h: continue
            f={(x,y),(x+1,y),(x,y+1),(x+1,y+1)}
            if f&used: continue
            go(c+1,used|f,s+[(x,y)])
    go(0,frozenset(),[])
    return best
for w,h in [(2,21),(2,22),(4,11),(2,23),(3,14),(6,7),(5,9),(3,15)]:
    for k in range(10,w*h//4+1):
        if (w//2)*(h//2)>=k and w*h-4*k>=2: print(w,h,"smelters",k,"most that touch a mover",run(w,h,k),flush=True)
