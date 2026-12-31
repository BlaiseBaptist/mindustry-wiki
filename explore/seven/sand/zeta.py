# Potentials: how far the lag may run ahead of the stock while P can't give but Q still takes from L.
# State: q = 1 if Q is full; r places free in a and d together (0..RM, RM = more); l places free in L (0,1,2+); bl/fL phase of L; fP; p items in P (0,1,2+; second table: free places); bo/fO phase of O.
# u = min(2, rest of U): U may bring an item to a or d (r-1) only at u = 0; then u = 2. L can only be stuck if Q is full; with r < RM and L full that has to be `full`.
import itertools,sys,pickle,os
RM=2;TU={0:[0],1:[0,1],2:[1,2]}
def ph(bo,fO): return (10 if bo else 0) if fO else (20 if bo else 10)
CAP=int(os.environ.get('CAP','48'));CAP1=int(os.environ.get('CAP1','999'))
def run(nodes,nxt,capf=lambda s:10**9,src=lambda s:0):
  z={s:src(s) for s in nodes};E=[(s,t,d) for s in nodes for t,d in nxt(s)]
  for it in range(400):
    ch=False
    for s,t,d in E:
      if z[t]<min(capf(t),z[s]+d): z[t]=min(capf(t),z[s]+d);ch=True
    if not ch:return z
  raise Exception('no end')
def common(u,q,r,l,bl,fL,fP,free=False):
  o=[]
  if q: o.append((u,0,r,l,bl,fL,fP))
  if not fL:
    if bl: o+= [(u,k,r,min(2,l+1),0,1,fP) for k in (0,1)] if not q else []
    if not bl or l==2 or (q and (r==RM or free)): o.append((u,q,r,l,1-bl,1,fP))
  if r<RM: o.append((u,q,r+1,l,bl,fL,fP))
  if r and u==0: o.append((2,q,r-1,l,bl,fL,fP))
  return o
def give(r,l):
  o=[]
  if r: o.append((r-1,l))
  if r==RM: o.append((RM,l))
  if l: o.append((r,l-1))
  if l==2: o.append((r,2))
  return o
# first table: lag <= T + z1. It starts at 46 when pi passes 40 in a tick; before that lag <= T + pi.
def nxt1(s):
  u,q,r,l,bl,fL,fP,p,bo,fO=s;o=[((*t,p,bo,fO),0) for t in common(u,q,r,l,bl,fL,fP)]
  if fL and fP and fO:
    for w in TU[u]: o.append(((w,q,r,l,bl,0,0,p,bo,0),7))
  if not fP:
    if p==0 or (r==0 and l==0): o.append(((u,q,r,l,bl,fL,1,p,bo,fO),0))
    else: o+= [((u,q,r2,l2,bl,fL,1,k,bo,fO),-20) for r2,l2 in give(r,l) for k in ({1,2} if p==2 else {p-1})]
  if not fO:
    if bo: o.append(((u,q,r,l,bl,fL,fP,min(2,p+1),0,1),0))
    if not bo or p==2: o.append(((u,q,r,l,bl,fL,fP,p,1-bo,1),0))
  return o
# second table: lag <= T + 20 P + ph + X2 + z2, here p = places free in P
def nxt2(s):
  u,q,r,l,bl,fL,fP,p,bo,fO=s;o=[((*t,p,bo,fO),0) for t in common(u,q,r,l,bl,fL,fP,True)]
  if fL and fP and fO:
    for w in TU[u]: o.append(((w,q,r,l,bl,0,0,p,bo,0),7-10))
  if not fP: o+= [((u,q,r,l,bl,fL,1,p,bo,fO),0)] if r==0 and l==0 else [((u,q,r2,l2,bl,fL,1,min(2,p+1),bo,fO),0) for r2,l2 in give(r,l)]
  if not fO:
    if bo and p: o+= [((u,q,r,l,bl,fL,fP,k,0,1),0) for k in ({1,2} if p==2 else {0})]
    else: o.append(((u,q,r,l,bl,fL,fP,p,1-bo,1),ph(bo,0)-ph(1-bo,1)))
  return o
S1=list(itertools.product((0,1,2),(0,1),range(RM+1),(0,1,2),(0,1),(0,1),(0,1),(0,1,2),(0,1),(0,1)))
if __name__!='cyc': z1=run(S1,nxt1,src=lambda s:46 if s[7]<2 and not(s[5] or s[6] or s[9]) else -99);z2=run(S1,nxt2,lambda s:(CAP1 if s[5] and s[6] and s[9] else CAP)-ph(s[8],s[9]))
if __name__=='__main__': print(max(z1.values()),max(z2.values()))
