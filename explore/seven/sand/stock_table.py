# excursion of the stock line N2 = 2(b+e+20(L+Q)) + (a+d) + (c+f+g) + 4V': a tick costs 13, a gift to L brings 40, to a or d 20
import itertools,sys,time
B=(0,1);INF=10**9
def z5(PC,LM,CAP,verb=1):
  # t, A (a full), D (d full), l places free in L (LM = more), q (Q full: 1), bl, fL, fP, p, bo, fO
  S=list(itertools.product((0,1,2),B,B,range(LM+1),B,B,B,B,range(PC+1),B,B))
  def f(s):
    t,A,D,l,q,bl,fL,fP,p,bo,fO=s;o=[]
    def add(d=0,**k): o.append((tuple({**dict(t=t,A=A,D=D,l=l,q=q,bl=bl,fL=fL,fP=fP,p=p,bo=bo,fO=fO),**k}.values()),d))
    add(A=1-A);add(D=1-D);add(q=0)
    if not fL:
      if bl and not q:
        for k in B: add(fL=1,bl=0,l=min(LM,l+1),q=k)
      if not bl or l==LM or q: add(fL=1,bl=1-bl)
    if fL and fP and fO: add(13,fL=0,fP=0,fO=0)
    if not fP:
      room=(not D,not A,l>0);g=[(t+j)%3 for j in range(3) if room[(t+j)%3]]
      if p==0 or not g: add(fP=1)
      else:
        i=g[0]
        for k in ({PC-1,PC} if p==PC else {p-1}):
          if i==2:
            for l2 in ({LM-1,LM} if l==LM else {l-1}): add(-40,fP=1,t=0,l=l2,p=k)
          elif i==0:
            for x in B: add(-20,fP=1,t=1,D=x,p=k)
          else:
            for x in B: add(-20,fP=1,t=2,A=x,p=k)
    if not fO:
      if bo: add(fO=1,bo=0,p=min(PC,p+1))
      if not bo or p==PC: add(fO=1,bo=1-bo)
    return o
  E={s:f(s) for s in S};z={s:0 for s in S};todo=S;n=0
  cap=lambda s:CAP if s[3]==0 and s[4] else INF
  while todo:
    n+=1;new=set()
    if n>800: print('no end');return None
    for s in todo:
      for x,d in E[s]:
        v=min(z[s]+d,cap(x))
        if v>z[x]:z[x]=v;new.add(x)
    todo=list(new)
  if verb: print(PC,LM,CAP,'max',max(z.values()),'by l',[max(v for s,v in z.items() if s[3]==k) for k in range(LM+1)],'rounds',n)
  return z
if __name__=='__main__':
  t0=time.time()
  for a in ((2,2,20),(3,2,20),(3,3,20),(3,6,20),(3,6,40)): z5(*a)
