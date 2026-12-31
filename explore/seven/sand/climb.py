import sys,random,time,copy
from slack import *
EVS=['U_af','U_cf','lack_f','lack_g','U_dc','U_ad','Unone','lack_c','U_da','U_fc','U_ca','U_df','U_ac','U_cd','U_fa','U_fd']
def score(p,cap):
  tot=0;w={};setp(p)
  for n in EVS:
    if check.one((n,'full'))[2]=='kept':continue
    for I in ['z0']+['m'+k for k in inv.LINES]:
      r=worst((n,I,p))[2]
      if r>0: tot+=r;w[n+I]=round(r,2)
    if tot>cap:break
  return tot,w
def go(a):
  seed,p,T=a;R=random.Random(seed);t0=time.time();best=(999,p,None)
  while time.time()-t0<T:
    q=dict(best[1])
    if best[2]:
      for _ in range(R.choice([1,1,2,3])):
        k=R.choice(list(q))
        if type(q[k]) is tuple:
          v=list(q[k]);j=R.choice([0,1,2,3,4,4,4]);v[j]+=R.choice([-6,-3,-2,-1,1,2,3,6])
          if R.random()<.5: v[3]=20*v[1]//11
          if R.random()<.5: v[2]=min(20*v[0]//11,max(v[2],2*v[0]+v[1]-v[3]))
          q[k]=tuple(v)
        else:q[k]+=R.choice([-6,-3,-1,1,3,6])
    if not ok(q):continue
    s,w=score(q,best[0])
    if s<best[0] or best[2] is None: best=(s,q,w)
    if s==0:break
  return best
if __name__=='__main__':
  st=eval(open(sys.argv[4]).read())
  with Pool(4) as pool:
    for b in pool.imap_unordered(go,[(i+int(sys.argv[2]),st[i%len(st)],int(sys.argv[3])) for i in range(4)]): print(b,flush=True)
