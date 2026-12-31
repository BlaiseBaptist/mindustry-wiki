# Potentials: how far the lag may run ahead of the stock while P can't give but Q still takes from L.
# State: u = min(2, rest of U): U may bring an item to a or d (r-1) only at u = 0; then u = 2.
# q = 0 Q isn't full, 1 Q is full and b or e has room, 2 Q, b and e are full; fQ.
# r places free in a and d together (0..RM, RM = more), l places free in L (0,1,2+); bl/fL phase of L; fP;
# p items in P (0,1,2+; second table: free places); bo/fO phase of O.
import itertools,os
RM=2
CAP=int(os.environ.get('CAP','30'));CAP3=int(os.environ.get('CAP3','60'))
TU={0:[0],1:[0,1],2:[1,2]}
def ph(bo,fO): return (10 if bo else 0) if fO else (20 if bo else 10)
def run(start,edges,cap):
  # longest paths from the start values; only states that are reached get a value
  z=dict(start);todo=list(z);n=0
  while todo:
    new=set();n+=1
    if n>600: raise Exception('no end')
    for s in todo:
      for t,d in edges(s):
        v=min(z[s]+d,cap(t))
        if t not in z or v>z[t]: z[t]=v;new.add(t)
    todo=list(new)
  return z
def give(r,l):
  o=[]
  if r: o.append((r-1,l))
  if r==RM: o.append((RM,l))
  if l: o.append((r,l-1))
  if l==2: o.append((r,2))
  return o
def edges(kind,tick,gift,free,pw=None,PC=2): # pw: L may also wait in the states pw; PC: P counts up to PC
  memo={}
  def f(s):
    if s in memo: return memo[s]
    u,q,fQ,r,l,bl,fL,fP,p,bo,fO=s;o=[];add=lambda d=0,**k: o.append((tuple({**dict(u=u,q=q,fQ=fQ,r=r,l=l,bl=bl,fL=fL,fP=fP,p=p,bo=bo,fO=fO),**k}.values()),d))
    if q==2: add(q=1)                       # b or e uses its sand or V takes from it
    if not fQ: add(fQ=1,q=2 if q==2 else 0)
    if not fL:
      if bl and q==0:
        for k in (0,1,2): add(fL=1,bl=0,l=min(2,l+1),q=k)
      if not bl or l==2 or (q and (r==RM or free or (pw and pw(s)))): add(fL=1,bl=1-bl)
    if r<RM: add(r=r+1)
    if r and u==0: add(u=2,r=r-1)
    if fL and fP and fO and fQ:
      for w in TU[u]: add(tick,u=w,fL=0,fP=0,fO=0,fQ=0)
    if kind=='P':                            # p counts the items in P
      if not fP:
        if p==0 or (r==0 and l==0): add(fP=1)
        else:
          for r2,l2 in give(r,l):
            for k in ({PC-1,PC} if p==PC else {p-1}): add(gift,fP=1,r=r2,l=l2,p=k)
      if not fO:
        if bo: add(fO=1,bo=0,p=min(PC,p+1))
        if not bo or p==PC: add(fO=1,bo=1-bo)
    else:                                    # p counts the places free in P
      if not fP:
        if r==0 and l==0: add(fP=1)
        else:
          for r2,l2 in give(r,l): add(gift,fP=1,r=r2,l=l2,p=min(2,p+1))
      if not fO:
        if bo and p:
          for k in ({1,2} if p==2 else {0}): add(fO=1,bo=0,p=k)
        else: add(ph(bo,0)-ph(1-bo,1),fO=1,bo=1-bo)
    memo[s]=o;return o
  return f
B=(0,1);S1=list(itertools.product((0,1,2),(0,1,2),B,range(RM+1),(0,1,2),B,B,B,(0,1,2),B,B))
stuck=lambda s:s[1]>0 and s[4]==0 and s[3]<RM   # Q and L full, a and d nearly
stuck2=lambda s:stuck(s) and s[8]<2             # and P full or one short: these hold by the levels alone
A=lambda s:s[2] and s[6] and s[7] and s[10]
INF=10**9
# lag <= T + z1. It starts at 46 when pi passes 40 in a tick; before that lag <= T + pi.
PC1=4;S4=list(itertools.product((0,1,2),(0,1,2),B,range(RM+1),(0,1,2),B,B,B,range(PC1+1),B,B))
TH=int(os.environ.get('TH','60')) # `open` while the sand on the way (pi) is below TH
z1=run({s:TH+6 if s[8]<TH//20 and not(s[2] or s[6] or s[7] or s[10]) else -99 for s in S4},edges('P',7,-20,False,lambda s:s[8]<3,PC1),lambda s:INF)
# lag <= T + 20 P + ph + X2 + z2
z2=run({s:0 for s in S1},edges('O',-3,0,True),lambda s:CAP+20*s[8]-ph(s[9],s[10]) if stuck2(s) else INF)
# near stock (a, b, d, e, L, Q) + 2/5 far stock + 12/5 (rest of U and V) >= CN - z3: a tick costs 10, a gift brings 20
z3=run({s:0 for s in S1},edges('P',10,-20,True),lambda s:CAP3 if stuck(s) else INF)
if __name__=='__main__': print(max(z1.values()),max(z2.values()),max(v for k,v in z2.items() if not stuck2(k)),max(z3.values()),min(z3.values()))
