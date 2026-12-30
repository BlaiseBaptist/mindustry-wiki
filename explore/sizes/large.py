# Drawings left when the only node is a large one (2x2, 15 tiles of range: it reaches every smelter in these boxes).
from reach import *
import sys
def big(w,h,k,stand=None):
    out=[];n=0
    for ss in drawsf(w,h,stand or k):
        n+=1
        cov={(i+x,j+y) for i,j in ss for x in(0,1) for y in(0,1)}
        cells=[(i,j) for i in range(1,w+1) for j in range(1,h+1) if (i,j) not in cov]
        sides=lambda c:(c[0]==1)+(c[0]==w)+(c[1]==1)+(c[1]==h)
        for i,j in cells:
            N={(i,j),(i+1,j),(i,j+1),(i+1,j+1)}
            if not N<=set(cells): continue
            fr=set(cells)-N
            if sum(1 for x in fr if sides(x))<2 or sum(map(sides,fr))<3: continue
            free={s:[c for c in ring(s) if c in fr] for s in ss}
            if sum(1 for s in ss if free[s])<k: continue
            ok=True
            if not stand:
              for s in ss:
                f=free[s]
                if len(f)==1:
                  x=f[0]
                  if any(y in fr for y in around(x)): continue
                  js=[t for t in ss if t!=s and x in ring(t)]
                  if sides(x)>=2 and js: continue
                  if any(len(free[t])>3 for t in js): continue
                  ok=False;break
            if ok: out.append(ss);break
    print('need',k,'stand',stand or k,(w,h),'drawings',n,'left with a large node',len(out),'sym',len({canon(s,w,h) for s in out}),flush=True)
if __name__=='__main__':
    for k,hi in ((6,34),(7,39)):
        for a in range(4*k+4,hi+1):
            for h in range(2,7):
                if a%h or a//h<h: continue
                for m in range(k,a//4):
                    if (a//h//2)*(h//2)>=m: big(a//h,h,k,None if m==k else m)
