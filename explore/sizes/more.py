from reach import *
import sys
# m smelters stand, k of them have to work
def more(w,h,m,k,tight,S3=True):
    out={}
    tot=0
    for ss in drawsf(w,h,m):
        tot+=1
        cov={(i+x,j+y) for i,j in ss for x in(0,1) for y in(0,1)}
        cells=[(i,j) for i in range(1,w+1) for j in range(1,h+1) if (i,j) not in cov]
        sides=lambda c:(c[0]==1)+(c[0]==w)+(c[1]==1)+(c[1]==h)
        near={s:0 for s in ss}
        for v in cells:
          fr=set(cells)-{v}
          if sum(1 for x in fr if sides(x))<2: continue
          if S3 and sum(map(sides,fr))<3: continue
          free={s:[c for c in ring(s) if c in fr] for s in ss}
          def st(s):
              f=free[s]
              if not f: return False
              if not tight or len(f)>1: return True
              x=f[0]
              if any(y in fr for y in around(x)): return True
              js=[t for t in ss if t!=s and x in ring(t)]
              return bool(sides(x)>=2 and js) 
          good=[s for s in ss if st(s)]
          if len(good)<k: continue
          for s in good:
              if inr(v,s): near[s]=1
        if sum(near.values())>=k: out[ss]=near
    return tot,out
if __name__=='__main__':
  for k,m,w,h in [(6,7,8,4),(6,7,16,2),(6,7,11,3),(6,7,17,2),(6,8,17,2),(6,8,8,4),(7,8,9,4),(7,8,6,6),(7,8,18,2),(7,8,19,2),(7,9,19,2),(7,9,9,4),(7,9,6,6),(6,7,15,2),(6,7,6,5),(6,7,7,4)]:
    for t in (0,1):
        n,o=more(w,h,m,k,t)
        print('need',k,'stand',m,(w,h),'drawings',n,'settled' if t else 'free only','left',len(o),'sym',len({canon(s,w,h) for s in o}),flush=True)
