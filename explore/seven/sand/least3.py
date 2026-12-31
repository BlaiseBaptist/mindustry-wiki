# Smallest constants (as least.py) for main lines with a credit for the sources: a turn of U that brings nothing to c or f raises a or d, or lets U rest.
#   40 lag - w*(c, f, g) + clocks - ku * (a^ + d^ + v2 + 4 U' + phase) - kv * (b^ + e^ + vq2 + 4 V')  <= constant,   ku, kv in 1/40
import sys,time,os
from inv import *
from multiprocessing import Pool
Z0=int(os.environ.get('Z0','1690'));KA=int(os.environ.get('KA','180'));KU=int(os.environ.get('KU','40'));PH=[int(x) for x in os.environ.get('PH','13 7 0').split()]
WV=int(os.environ.get('WV','27'));WQ=int(os.environ.get('WQ','40'));KT=int(os.environ.get('KT','0'))
FAM={'F':((0,40,0),40,0),'C':((40,0,0),40,0),'FG':((0,40,40),40,40),'S3':((40,40,40),72,72),'UP':((40,40,10),72,18)}
FAM.update(eval(os.environ.get('ADD','{}')))
for n in os.environ.get('DROP','').split(): FAM.pop(n)
MIR={}
for n,((a,b,c),x,z) in list(FAM.items()):
  if n!='C' and (b,x)!=(c,z): FAM[n+'_']=((a,c,b),z,x);MIR[n+'_']=n
LN=[l for l in FAM];S0=state();EV=events(S0,1280)
def exprs(s):
  q=parts(s);y=q['y'];t=s['t'];v=mn(q['v'],If(s['fP']==1,20,30));vq=mn(q['vq'],If(s['fQ']==1,20,30))
  cu=KU*(mn(y['a'],KA)+mn(y['d'],KA)+4*q['U'])+WV*v+KU*If(t==0,PH[0],If(t==1,PH[1],PH[2]))
  cv=KU*(mn(y['b'],KA)+mn(y['e'],KA)+4*q['V'])+WQ*vq
  o={}
  for n,(w,al,be) in FAM.items():
    o[n]=40*q['lag']-sum(wi*(y[x] if wi>=30 else mn(y[x],y['c']+63,148)) for wi,x in zip(w,'cfg') if wi)+al*q['kU']+be*q['kV']+wait(w,y,q)-(cu if al>=KT else 0)-(cv if be>=KT and be else 0)
  return o
def top(a):
  n,l,k,z0=a;s=Solver();s.set('timeout',15000);q=parts(S0);y=q['y'];s.add(rng(S0)+[q['lag']<=z0,q['pi']>=40,Or(S0['Q']<=1,y['b']+y['e']+4*mx(IntVal(0),mn(q['V'],q['kV']-6))>=311)])
  s.add([y[x]>=101 for x in 'abde'])
  if n=='open': s.add(q['lag']<=67+q['S']+20*(S0['L']+S0['Q']));g=exprs(S0)[l]
  else:
    c,t=EV[n];e=exprs(S0);s.add([c]+[e[i]<=k[i] for i in LN])
    for u,p in(('U','ad'),('V','be')): s.add(Or(S0['f'+u]==1,S0['m'+u]>0,And([y[x]>=121 for x in p]+[Or([S0[x]>=8 for x in p])])))
    g=exprs(t)[l]
  s.push();s.add(g>k[l]);r=s.check()
  if r!=sat: return l,k[l],n,'' if r==unsat else '?'
  m=s.model();lo=m.eval(g).as_long();s.pop();st=400;hi=None
  while hi is None or hi-lo>15:
    mid=lo+st if hi is None else (lo+hi+1)//2;s.push();s.add(g>=mid);r=s.check()
    if r==sat:m=s.model();lo=max(mid,m.eval(g).as_long());st*=2
    else:hi=mid
    s.pop()
  return l,hi,n,' '.join('%s%s/%s'%(x,m.eval(S0[x]),m.eval(S0['p'+x])) for x in N)+' P%s bo%s t%s L%s Q%s '%tuple(m.eval(S0[x]) for x in('P','bo','t','L','Q'))+' kU%s U%s kV%s V%s lag%s'%tuple(m.eval(q[x],model_completion=True) for x in('kU','U','kV','V','lag'))+' unv '+''.join(f[1] for f in F if m.eval(S0[f],model_completion=True).as_long()==0)
def least(z0,pool,verbose,T):
  k={l:-10**6 for l in LN};t0=time.time();last={}
  E=['open']+[n for n in EV if n not in('Unone','Vnone','tick1','Qno') and n[:4] not in('work','coal')]+['work_a','work_c'];it=0
  while time.time()-t0<T:
    it+=1;new=dict(k)
    for l,v,n,x in pool.imap_unordered(top,[(n,l,k,z0) for n in E for l in LN if l not in MIR],chunksize=2):
      if x=='?': print('unknown',n,l)
      if v>new[l]:new[l]=v;last[l]=(n,x)
    for a,b in MIR.items():new[a]=new[b]
    if verbose: print(it,'%.0fs'%(time.time()-t0),{l:(round(v/40,1),last[l][0]) for l,v in new.items() if l not in MIR},flush=True)
    if new==k: return k,True,last
    k=new
  return k,False,last
if __name__=='__main__':
  with Pool(int(os.environ.get('PAR','4'))) as pool:
    k,ok,last=least(Z0,pool,int(os.environ.get('VERB','0')),int(os.environ.get('T','90')));print(ok,{l:round(v/40,1) for l,v in k.items() if l not in MIR})
    if os.environ.get('WHY'):
      for l,x in last.items(): print('  ',l,*x)
