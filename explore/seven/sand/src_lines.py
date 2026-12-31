# Lines for A and D behind P in a full print: an even one and one tilted to each side. Tuned by the size of the breaks.
#   wa*min(a,capa) + wd*min(d,capd) + wv*min(v,CV) + wu*U + tau(t) >= C        (all times 10)
import sys,random,time
from inv import *
from multiprocessing import Pool
S0=state();EV={n:e for n,e in events(S0,9999).items() if n.startswith('tick') or n in('work_a','work_d','coal_a','coal_d','Pno','P_d','P_a','P_L','Osend','Owait','Urest','Uother','Unone','U_ac','U_dc','U_ad','U_da','U_ca')}
def line(s,L):
  wa,ca,wd,cd,wv,wu,t0,t1,C,CV=L;q=parts(s);y=q['y'];t=s['t']
  return wa*mn(y['a'],ca)+wd*mn(y['d'],cd)+wv*mn(q['v'],If(s['fP']==1,20,CV))+wu*q['U']+If(t==0,t0,If(t==1,t1,0))-C
def build(p): # S: wv,wu,t0,t1,C ; tilt x, cap, own clocks
  cv=p['cv'];S=(30,p['cs'],30,p['cs'],p['wv'],p['wu'],p['t0'],p['t1'],p['C'],cv);x=p['x']
  A=(30-x,p['cap'],30+x,p['cap2'],p['wv1'],p['wu1'],p['r0'],p['r1'],p['C1'],cv);B=(30+p['z'],p['cap2'],30-p['z'],p['cap'],p['wv2'],p['wu2'],p['s0'],p['s1'],p['C2'],cv)
  return dict(S=S,A=A,B=B)
def slack(a):
  n,k,p=a;W=build(p);s=Solver();s.set('timeout',8000);q=parts(S0);s.add(rng(S0)+[q['pi']>=40,q['y']['a']>=60,q['y']['d']>=60]+[line(S0,L)>=0 for L in W.values()])
  if n=='need':
    y={x:20*S0[x]-S0['p'+x] for x in 'ad'};s.add([S0['mU']==0,S0['fU']==0]);e={'a':121-y['a'],'d':121-y['d'],'both':If(And(S0['a']<=7,S0['d']<=7),281-y['a']-y['d'],0)}[k]*30
  elif n=='start': # P refused: both have 10 items
    s=Solver();s.add(rng(S0)+[S0['a']==10,S0['d']==10,q['v']>=20]);e=-line(S0,W[k])
  else: c,t=EV[n];s.add(c);e=-line(t,W[k])
  s.push();s.add(e>0);r=s.check()
  if r!=sat: return n,k,0 if r==unsat else 1,''
  m=s.model();lo=m.eval(e).as_long();hi=6000;s.pop()
  while hi-lo>15:
    mid=(lo+hi)//2;s.push();s.add(e>mid);r=s.check()
    if r==sat:m=s.model();lo=m.eval(e).as_long()
    else:hi=mid
    s.pop()
  g=lambda v:m.eval(S0[v],model_completion=True)
  return n,k,lo/30,'a=%s/%s d=%s/%s P=%s t=%s mU=%s bo=%s o=%s unv:%s'%(*[g(v) for v in('a','pa','d','pd','P','t','mU','bo','o')],''.join(f[1] for f in ('fa','fd','fU','fP','fO') if g(f).as_long()==0))
JOBS=[('need','a'),('need','d'),('need','both')]+[('start',k) for k in 'SAB']+[(n,k) for n in ['P_L','P_a','P_d','U_dc','U_ac','tick0','tick1','Osend','Owait','Pno','work_a','work_d','U_ad','U_da','Urest','Uother','Unone','U_ca','coal_a','coal_d'] for k in 'SAB']
def score(p,cap=1e9,v=0):
  tot=0;o=[]
  for n,k in JOBS:
    r=slack((n,k,p));tot+=r[2]
    if r[2]>0:o.append(r)
    if tot>cap:break
  return tot,o
def go(a):
  sd,p,T=a;R=random.Random(sd);t0=time.time();b=(1e9,p,[])
  while time.time()-t0<T and b[0]>0:
    q=dict(b[1])
    if b[2]:
      for k in R.sample(list(q),R.choice([1,1,2,3])):
        q[k]+=R.choice([-1,1])*(R.choice([1,2,5]) if k in('x','z','cap','cap2','wv','wv1','wv2','cs') else 0 if k=='cv' else R.choice([2,5,10]) if k[:2]=='wu' else R.choice([10,20,50,100]))
    if min(q.values())<0:continue
    s,o=score(q,b[0])
    if s<b[0]:b=(s,q,o)
  return b
P0=dict(cv=30,cs=200,wv=20,wu=120,t0=400,t1=200,C=9830,x=6,cap=180,cap2=200,wv1=20,wu1=120,r0=400,r1=80,C1=9480,z=6,wv2=20,wu2=120,s0=400,s1=320,C2=9480)
if __name__=='__main__':
  if sys.argv[1]=='see':
    with Pool(4) as pool: R=[r for r in pool.map(slack,[(n,k,P0) for n,k in JOBS]) if r[2]>0]
    for r in sorted(R,key=lambda r:-r[2]): print('%-7s %-4s %5.1f %s'%r)
  else:
    with Pool(4) as pool:
      for b in pool.imap_unordered(go,[(i+int(sys.argv[1]),P0,int(sys.argv[2])) for i in range(4)]): print(round(b[0],1),b[1],[(n,k,round(v,1)) for n,k,v,_ in b[2]],flush=True)
