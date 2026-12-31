import sys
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
            if all(abs(p[0]-q[0])>=2 or abs(p[1]-q[1])>=2 for q in acc[-w:]): yield from go(m+1,acc+[p])
    yield from go(0,[])
def drawsf(w,h,k):  # row scan with occupancy
    pos=[(i,j) for j in range(1,h) for i in range(1,w)]
    def go(n,acc,occ):
        if len(acc)==k: yield tuple(acc);return
        for m in range(n,len(pos)):
            i,j=pos[m]
            c=((i,j),(i+1,j),(i,j+1),(i+1,j+1))
            if any(x in occ for x in c): continue
            yield from go(m+1,acc+[(i,j)],occ|set(c))
    yield from go(0,[],frozenset())
def main(k,lo,hi):
  for a in range(lo,hi+1):
    for h in range(2,a//2+1):
      if a%h: continue
      w=a//h
      if w<h: continue
      if (w//2)*(h//2)<k: continue
      tot=0;c=Counter();ds=set();ds3=set();dsS=set()
      for ss in drawsf(w,h,k):
        tot+=1
        cov={(i+x,j+y) for i,j in ss for x in(0,1) for y in(0,1)}
        cells=[(i,j) for i in range(1,w+1) for j in range(1,h+1) if (i,j) not in cov]
        sides=lambda c:(c[0]==1)+(c[0]==w)+(c[1]==1)+(c[1]==h)
        for v in cells:
          fr=set(cells)-{v}
          free={s:[c_ for c_ in ring(s) if c_ in fr] for s in ss}
          if any(not f for f in free.values()): continue
          rim=[x for x in fr if sides(x)]
          if len(rim)<2: continue
          ok=True;wide=0;leak=0
          for s in ss:
            f=free[s]
            if len(f)==1:
              x=f[0]
              if any(y in fr for y in around(x)): continue
              js=[t for t in ss if t!=s and x in ring(t)]
              if sides(x)>=2 and js: c['corner']+=1; continue
              if any(len(free[t])>3 for t in js): wide+=1; continue
              ok=False;break
          if not ok: continue
          c['tight']+=1; ds.add(ss)
          if wide: c['wide']+=1
          if not wide: ds3.add(ss)
          S=sum(map(sides,fr))
          if S>=3: c['s3']+=1
          if S>=4: c['s4']+=1; dsS.add(ss)
      print(k,a,(w,h),'drawings',tot,'left',len(ds),'left without wide leaks',len(ds3),'4 sides',len(dsS),dict(c),flush=True)
if __name__=="__main__": main(*map(int,sys.argv[1:]))
