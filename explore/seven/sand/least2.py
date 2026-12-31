# As least.py, for lines  40 lag - sum of min(w x - clocks, w K)  over c, f, g: every smelter counts with what it still has at its unloader's next turn, capped.
import sys,time,os
import fitm as M
from fitm import parts,rng,S0,EV,mx,mn,Or,Solver,sat,unsat,IntVal,Z0
from multiprocessing import Pool
K=int(os.environ.get('K','90'))
# line: {smelter: (weight, clock of U, clock of V)}, cap
A=int(os.environ.get('A','32')) # c's share of each clock
FAM={'F':dict(f=(40,40,0)),'C':dict(c=(40,A,A)),'FG':dict(f=(40,40,0),g=(40,0,40)),'CF':dict(c=(40,A,A),f=(40,40,0)),'S3':dict(c=(40,A,A),f=(40,40,0),g=(40,0,40))}
FAM.update(eval(os.environ.get('ADD','{}')))
for n in os.environ.get('DROP','').split(): FAM.pop(n)
MIR={}
def mir(l): return {dict(c='c',f='g',g='f')[x]:(w,v,u) for x,(w,u,v) in l.items() if x!='K'}|({'K':l['K']} if 'K' in l else {})
for n,l in list(FAM.items()):
  if mir(l)!=l: FAM[n+'_']=mir(l);MIR[n+'_']=n
LN=list(FAM);LOW=int(os.environ.get('LOW','121'))
def exprs(q):
  y=q['y'];o={}
  for n,l in FAM.items():
    k=l.get('K',K);e=40*q['lag']
    for x,t in l.items():
      if x!='K': e=e-mn(t[0]*y[x]-t[1]*q['kU']-t[2]*q['kV'],IntVal(t[0]*k))
    o[n]=e
  return o
def top(a):
  n,l,k,z0=a;s=Solver();s.set('timeout',20000);q=parts(S0);s.add(rng(S0)+[q['lag']<=z0]);y=q['y']
  if n=='open': s.add(q['lag']<=1067+y['c']+y['f']+y['g']);g=exprs(q)[l]
  else:
    c,t=EV[n];e=exprs(q);s.add([c]+[e[i]<=k[i] for i in LN]);yy={x:20*S0[x]-S0['p'+x] for x in 'ad'}
    if n[:2] in('U_','Un','Uc'): s.add([yy['a']>=LOW,yy['d']>=LOW,Or(S0['a']>=8,S0['d']>=8)])
    g=exprs(parts(t))[l]
  s.push();s.add(g>k[l]);r=s.check()
  if r!=sat: return l,k[l],n,'' if r==unsat else '?'
  m=s.model();lo=m.eval(g).as_long();s.pop();st=400;hi=None
  while hi is None or hi-lo>3:
    mid=lo+st if hi is None else (lo+hi+1)//2;s.push();s.add(g>=mid);r=s.check()
    if r==sat:m=s.model();lo=max(mid,m.eval(g).as_long());st*=2
    else:hi=mid
    s.pop()
  return l,hi,n,' '.join('%s%s/%s'%(x,m.eval(S0[x]),m.eval(S0['p'+x])) for x in 'acdfg')+' kU%s kV%s lag%s'%tuple(m.eval(q[x],model_completion=True) for x in('kU','kV','lag'))
def least(z0,pool,verbose=0,rounds=80):
  k={l:-10**6 for l in LN};t0=time.time()
  for l,v,n,_ in pool.imap_unordered(top,[('open',l,k,z0) for l in LN if l not in MIR]): k[l]=max(k[l],v)
  for a,b in MIR.items():k[a]=k[b]
  E=[n for n in EV if n!='Unone0'];last={}
  for it in range(rounds):
    new=dict(k);why={}
    for l,v,n,x in pool.imap_unordered(top,[(n,l,k,z0) for n in E for l in LN],chunksize=2):
      if x=='?': print('unknown',n,l)
      if v>new[l]:new[l]=v;why[l]=n;last[l]=(n,x)
    for a,b in MIR.items():new[a]=new[b]=max(new[a],new[b])
    if verbose: print(it,'%.0fs'%(time.time()-t0),{l:round(v/40,1) for l,v in new.items() if l not in MIR},why,flush=True)
    if new==k: return k,True,last
    k=new
  return k,False,last
if __name__=='__main__':
  with Pool(int(os.environ.get('PAR','4'))) as pool:
    k,ok,last=least(Z0,pool,int(os.environ.get('VERB','0')));print(ok,{l:round(v/40,1) for l,v in k.items() if l not in MIR})
    if os.environ.get('WHY'):
      for l,x in last.items(): print('  ',l,*x)
