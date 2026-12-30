"""Which drawings does model/Flow.bend need NoLeak for, and how many free cells do the smelters beside the leaking unloader have left?"""
from itertools import combinations
from collections import Counter
def ring(s):
    i,j=s;return [(i-1,j),(i-1,j+1),(i+2,j),(i+2,j+1),(i,j-1),(i+1,j-1),(i,j+2),(i+1,j+2)]
def around(c):
    i,j=c;return [(i-1,j),(i+1,j),(i,j-1),(i,j+1)]
def draws(w,h,k):
    pos=[(i,j) for j in range(1,h) for i in range(1,w)]
    def go(n,acc):
        if len(acc)==k: yield tuple(acc);return
        for m in range(n,len(pos)):
            p=pos[m]
            if all(abs(p[0]-q[0])>=2 or abs(p[1]-q[1])>=2 for q in acc): yield from go(m+1,acc+[p])
    yield from go(0,[])
for k,top in ((3,17),(4,23),(5,27)):
    c1=Counter();ex={}
    for w in range(2,14):
        for h in range(2,14):
            if not 4*k+3<=w*h<=top: continue
            for ss in draws(w,h,k):
                cov={(i+a,j+b) for i,j in ss for a in(0,1) for b in(0,1)}
                cells=[(i,j) for i in range(1,w+1) for j in range(1,h+1) if (i,j) not in cov]
                for v in cells:
                    fr=set(cells)-{v}
                    rim={c for c in fr if c[0] in(1,w) or c[1] in(1,h)}
                    if len(rim)<2: continue
                    for i in ss:
                        f=[c for c in ring(i) if c in fr]
                        if len(f)!=1: continue
                        c=f[0]
                        if c not in rim or any(x in fr for x in around(c)): continue
                        js=[j for j in ss if j!=i and c in ring(j)]
                        sides=(c[0]==1)+(c[0]==w)+(c[1]==1)+(c[1]==h)
                        if sides>=2 and js: continue
                        m=tuple(sorted(len([x for x in ring(j) if x in fr and x!=c]) for j in js))
                        c1[(m,len(fr)-1)]+=1; ex.setdefault(m,(w,h,ss,v,i,c))
    print(k,sum(c1.values()))
    for x,n in sorted(c1.items()): print("  free cells beside each other smelter",x[0],"free in all",x[1],":",n,ex[x[0]] if max(x[0] or (0,))>=3 else "")
