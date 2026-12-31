"""since.py: exact: the most ticks since L and H were last full with coal waiting at the end of the belt (jam), for each W, R, m after a tick (nothing visited yet). lam 5 (0..4 too)."""
import collections
def ticks(W,R,m):   # all ways of a tick; R is R before (all visited)
    o=set()
    for lam in range(6):
        for k in range(0,4-m):
            W1=W+lam; left=W1-40*k; q=R
            for _ in range(k): q=max(13,q+5)
            if left>=0:
                w=min(left,200)
                if k==0 and w>=40 and not(R>=8 or m==3): continue
                o.add((w,q,m+k))
            elif k>=1: o.add((0,q,m+k))
    return o
def belts(W,R,m):   # belt visit while it runs
    o=set()
    for g in range(0,m+1):
        mm=m-g
        if mm==0: o.add((W,0,0))
        elif R-1>=max(1,5*(mm-1)): o.add((W,R-1,mm))
    return o
CAP=45
import functools
@functools.lru_cache(None)
def step(x): return frozenset(z for y in ticks(*x) for z in belts(*y) if z[0]>=60)
best={}; L={(W,5*(m-1),m) for W in range(0,201) for m in (1,2,3)}; L={x for x in L if x[0]>=30}
for d in range(CAP+1):
    for x in L: best[x]=d
    L={z for x in L for z in step(x)}
    if not L: break
print('layers',d)
if __name__=='__main__':
    print('after the visit of the belt: rows W, columns q=R+1 (m: worst)')
    qs=list(range(1,24)); print('  W '+' '.join('%2d'%q for q in qs))
    for W in range(60,201,5):
        print('%3d '%W+' '.join('%2s'%max([str(best.get((W,q-1,m),'')) for m in range(4)],key=lambda v:int(v) if v else -1) for q in qs))
