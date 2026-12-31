# For given weights: the smallest constants of the main lines. Start with what an open print needs, raise each line as far as an event forces it, again.
# least.py [name=value ...]
import sys,time,os
import fitm as M
from fitm import *
from multiprocessing import Pool
# lines: name -> (weights of c, f, g; clocks of U, V); a line X that isn't its own mirror image gets X_ as its mirror
FAM={'F':((0,40,0),40,0),'C':((40,0,0),40,0),'FG':((0,40,40),40,40),'S3':((40,40,40),72,72),'UP':((40,40,10),72,18),'UT':((120,120,41),210,74)}
FAM.update(eval(os.environ.get('ADD','{}')))
for n in os.environ.get('DROP','').split(): FAM.pop(n)
MIR={}
for n,((a,b,c),x,z) in list(FAM.items()):
  if n!='C' and (b,x)!=(c,z): FAM[n+'_']=((a,c,b),z,x);MIR[n+'_']=n
LN=list(FAM)
def exprs(q,p):
  y=q['y'];L=FAM
  return {n:40*q['lag']-sum(wi*(y[x] if wi>=30 or x=='c' else mn(y[x],y['c']+p['h'],p['H'])) for wi,x in zip(w,'cfg') if wi)+al*q['kU']+be*q['kV']+wait(w,y,q) for n,(w,al,be) in L.items()}
def diff(q): # c is never far behind f or g
  y=q['y'];h=int(os.environ.get('DIFF','0'));return [Or(y['c']>=101,y[x]<=y['c']+h) for x in 'fg'] if h else []
def top(a):
  n,l,p,k,z0=a;s=Solver();s.set('timeout',20000);q=parts(S0);s.add(rng(S0)+[q['lag']<=z0]);y=q['y']
  if n=='open': s.add(q['lag']<=1067+y['c']+y['f']+y['g']);g=exprs(q,p)[l]
  else:
    c,t=EV[n];e=exprs(q,p);s.add([c]+[e[i]<=k[i] for i in LN]);yy={x:20*S0[x]-S0['p'+x] for x in 'ad'}
    if n[:2] in('U_','Un','Uc'): s.add([eval(os.environ.get('EX','True'),globals(),dict(a=S0['a'],d=S0['d'],ya=yy['a'],yd=yy['d'],c=S0['c'],f=S0['f'],far=y['c']+y['f']+y['g'],cf=y['c']+y['f'],yc=y['c'],yf=y['f'])),S0['a']>=int(os.environ.get('NA','2')),S0['d']>=int(os.environ.get('NA','2')),S0['a']+S0['d']>=int(os.environ.get('NS','4')),yy['a']>=LOW,yy['d']>=LOW,yy['a']+yy['d']>=int(os.environ.get('SUM','281'))])
    g=exprs(parts(t),p)[l]
  s.add(diff(q));s.push();s.add(g>k[l]);r=s.check()
  if r!=sat: return l,k[l],n
  m=s.model();lo=m.eval(g).as_long();s.pop();st=400;hi=None
  while hi is None or hi-lo>3:
    mid=lo+st if hi is None else (lo+hi+1)//2;s.push();s.add(g>=mid);r=s.check()
    if r==sat:m=s.model();lo=max(mid,m.eval(g).as_long());st*=2
    else:hi=mid
    s.pop()
  if os.environ.get('SHOW')==l: print(l,round(hi/40,1),n,' '.join('%s%s/%s'%(x,m.eval(S0[x]),m.eval(S0['p'+x])) for x in 'acdfg'),*(m.eval(q[x],model_completion=True) for x in('kU','kV','lag')),flush=True)
  return l,hi,n
LOW=int(os.environ.get('LOW','121'))
def least(p,z0,pool,verbose=0,stop=None,rounds=60):
  k={l:-10**6 for l in LN};t0=time.time()
  for l,v,n in pool.imap_unordered(top,[('open',l,p,k,z0) for l in LN if l not in MIR]): k[l]=max(k[l],v)
  for a,b in MIR.items():k[a]=k[b]
  E=[n for n in EV if n!='Unone0']
  for it in range(rounds):
    new=dict(k);why={}
    for l,v,n in pool.imap_unordered(top,[(n,l,p,k,z0) for n in E for l in LN],chunksize=2):
      if v>new[l]:new[l]=v;why[l]=n
    for a,b in MIR.items():new[a]=new[b]=max(new[a],new[b])
    if verbose: print(it,'%.0fs'%(time.time()-t0),{l:round(v/40,1) for l,v in new.items() if l not in MIR},why,flush=True)
    if new==k: return k,True
    k=new
    if stop and k['S3']/40>stop: return k,False
  return k,False
if __name__=='__main__':
  p=dict(M.P0,Ck=40,Ck2=0,q1=40,s1=72,pe=10,px=72,pz=18,tm=120,te=41,tx=210,tz=74,H=148,h=63)
  for a in sys.argv[1:]:
    n,v=a.split('=');p[n]=int(v)
  with Pool(int(os.environ.get('PAR','4'))) as pool:
    k,ok=least(p,Z0,pool,int(os.environ.get('VERB','0')));print(ok,{l:round(v/40,1) for l,v in k.items() if l not in MIR})
