from reach import *
def goodv(w,h,k,S3=False):
    for ss in drawsf(w,h,k):
        cov={(i+x,j+y) for i,j in ss for x in(0,1) for y in(0,1)}
        cells=[(i,j) for i in range(1,w+1) for j in range(1,h+1) if (i,j) not in cov]
        sides=lambda c:(c[0]==1)+(c[0]==w)+(c[1]==1)+(c[1]==h)
        G=[]
        for v in cells:
          fr=set(cells)-{v}
          free={s:[c for c in ring(s) if c in fr] for s in ss}
          if any(not f for f in free.values()): continue
          if sum(1 for x in fr if sides(x))<2: continue
          if S3 and sum(map(sides,fr))<3: continue
          ok=True
          for s in ss:
            f=free[s]
            if len(f)==1:
              x=f[0]
              if any(y in fr for y in around(x)): continue
              js=[t for t in ss if t!=s and x in ring(t)]
              if sides(x)>=2 and js: continue
              if any(len(free[t])>3 for t in js): continue
              ok=False;break
          if ok: G.append(v)
        yield ss,G
