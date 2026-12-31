# Smallest constants of the main lines for given weights (finer scale: 1 = 400). A line: name -> ((c, f, g), clock of U, clock of V, h).
#   400 lag - sum of w x + clocks <= constant;  a small weight counts min(x, c + h, H) and gets the waiting credit of inv.wait.
# Assumed at U's turn: NEED (env), a condition on the sources. Prints the constants in steps. usage: LINES="{...}" least4.py
import sys,time,os
from inv import *
from multiprocessing import Pool
SC=400;Z0=1690
FAM=eval(os.environ.get('LINES','{}')) or {'F':((400,)[:0]+(0,400,0),400,0,0),'C':((400,0,0),400,0,0),'FG':((0,400,400),400,400,0),'S':((400,400,400),600,600,0),'UP':((400,400,90),727,165,59)}
HH=int(os.environ.get('HH','148'))
MIR={}
for n,((a,b,c),x,z,h) in list(FAM.items()):
  if n[0]!='C' and (b,x)!=(c,z): FAM[n+'_']=((a,c,b),z,x,h);MIR[n+'_']=n
LN=list(FAM);S0=state();EV={n:e for n,e in events(S0,1280).items() if n[:2] in('U_','Un') or n in('tick0','lack_c','lack_f','Urest','Uother','Ucant')}
SMALL=int(os.environ.get('SMALL','250'))
def exprs(s):
  q=parts(s);y=q['y'];o={}
  for n,((wc,wf,wg),al,be,h) in FAM.items():
    e=SC*q['lag']+al*q['kU']+be*q['kV']-wc*y['c']
    for w,x,k in((wf,'f','kU'),(wg,'g','kV')):
      if w>=SMALL: e=e-w*y[x]
      elif w: e=e-w*mn(y[x],y['c']+h,IntVal(HH))+(SC-w)*mx(IntVal(0),q[k]-y[x]+20)
    o[n]=e
  return o
NEED=os.environ.get('NEED','And(a>=7,d>=7,a+d>=15)')
EXTRA=os.environ.get('EXTRA','')
def names(s):
  q=parts(s);return {**{v:s[v] for v in V},**{'y'+x:q['y'][x] for x in N},'KU':q['kU'],'KV':q['kV'],'L':q['lag']}
def top(a):
  n,l,k,z0=a;s=Solver();s.set('timeout',30000);q=parts(S0);s.add(rng(S0)+[q['lag']<=z0]);y=q['y'];nm=names(S0)
  if EXTRA: s.add(eval(EXTRA,globals(),nm))
  if n=='open': s.add(q['lag']<=1067+y['c']+y['f']+y['g']);g=exprs(S0)[l]
  else:
    c,t=EV[n];e=exprs(S0);s.add([c]+[e[i]<=k[i] for i in LN])
    if n[:2] in('U_','Un','Uc'): s.add(eval(NEED,globals(),nm))
    g=exprs(t)[l]
  s.push();s.add(g>k[l]);r=s.check()
  if r!=sat: return l,k[l],n,'' if r==unsat else '?'
  m=s.model();lo=m.eval(g).as_long();s.pop();st=4000;hi=None
  while hi is None or hi-lo>40:
    mid=lo+st if hi is None else (lo+hi+1)//2;s.push();s.add(g>=mid);r=s.check()
    if r==sat:m=s.model();lo=max(mid,m.eval(g).as_long());st*=2
    else:hi=mid
    s.pop()
  return l,hi,n,' '.join('%s%s/%s'%(x,m.eval(S0[x]),m.eval(S0['p'+x])) for x in 'acdfg')+' kU%s kV%s lag%s'%tuple(m.eval(q[x],model_completion=True) for x in('kU','kV','lag'))
def least(pool,z0=Z0,verb=0,rounds=90,stop=None):
  k={l:-10**7 for l in LN};t0=time.time();last={}
  for l,v,n,x in pool.imap_unordered(top,[('open',l,k,z0) for l in LN if l not in MIR]): k[l]=max(k[l],v)
  for a,b in MIR.items():k[a]=k[b]
  E=[n for n in EV if n!='Unone0']
  for it in range(rounds):
    new=dict(k)
    for l,v,n,x in pool.imap_unordered(top,[(n,l,k,z0) for n in E for l in LN],chunksize=2):
      if x=='?': print('unknown',n,l)
      if v>new[l]:new[l]=v;last[l]=(n,x)
    for a,b in MIR.items():new[a]=new[b]=max(new[a],new[b])
    if verb: print(it,'%.0fs'%(time.time()-t0),{l:round(v/SC,1) for l,v in new.items() if l not in MIR},flush=True)
    if new==k: return k,True,last
    k=new
    if stop and k['F']/SC>stop: return k,False,last
  return k,False,last
if __name__=='__main__':
  with Pool(int(os.environ.get('PAR','4'))) as pool:
    k,ok,last=least(pool,verb=int(os.environ.get('VERB','0')),stop=float(os.environ.get('STOP','1671')));print(ok,{l:round(v/SC,1) for l,v in k.items() if l not in MIR})
    if os.environ.get('WHY'):
      for l,x in last.items(): print('  ',l,*x)
