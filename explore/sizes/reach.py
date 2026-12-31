import sys,itertools
from count import drawsf,ring,around
from collections import Counter
def gap(c,lo,s): return max(0,2*lo-c)+max(0,c-2*(lo+s))
def inr(n,s): return gap(2*n[0]+1,s[0],2)**2+gap(2*n[1]+1,s[1],2)**2<144
def canon(ss,w,h):
    r=[]
    for a in range(8 if w==h else 4):
        t=[]
        for i,j in ss:
            if a&1:i=w-i
            if a&2:j=h-j
            if a&4:i,j=j,i
            t.append((i,j))
        r.append(tuple(sorted(t)))
    return min(r)
def left(w,h,k,reach=True,sides_need=2):
    out={}
    for ss in drawsf(w,h,k):
        cov={(i+x,j+y) for i,j in ss for x in(0,1) for y in(0,1)}
        cells=[(i,j) for i in range(1,w+1) for j in range(1,h+1) if (i,j) not in cov]
        sides=lambda c:(c[0]==1)+(c[0]==w)+(c[1]==1)+(c[1]==h)
        def ok(N):
          fr=set(cells)-set(N)
          free={s:[c for c in ring(s) if c in fr] for s in ss}
          if any(not f for f in free.values()): return False
          if sum(1 for x in fr if sides(x))<2 or sum(map(sides,fr))<3: return False
          for s in ss:
            f=free[s]
            if len(f)==1:
              x=f[0]
              if any(y in fr for y in around(x)): continue
              js=[t for t in ss if t!=s and x in ring(t)]
              if sides(x)>=2 and js: continue
              if any(len(free[t])>3 for t in js): continue
              return False
          return True
        good=[]
        for n in range(1,4):
          for N in itertools.combinations(cells,n):
            if all(any(inr(v,s) for v in N) for s in ss) if reach else n==1:
              # minimal
              if any(set(g)<=set(N) for g in good): continue
              if ok(N): good.append(N)
        if good: out[ss]=good
    return out
if __name__=='__main__':
  for k,w,h in [(6,16,2),(6,8,4),(6,17,2),(7,9,4),(7,6,6),(7,19,2),(7,18,2),(6,6,5)]:
    a=left(w,h,k,False);b=left(w,h,k)
    print(k,(w,h),'one node anywhere',len(a),'sym',len({canon(s,w,h) for s in a}),'nodes in reach',len(b),'sym',len({canon(s,w,h) for s in b}),Counter(min(map(len,g)) for g in b.values()),flush=True)
