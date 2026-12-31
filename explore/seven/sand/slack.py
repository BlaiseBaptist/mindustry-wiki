# For each main line and event: by how much (in steps) can the line be broken at most? Bisection with the solver.
import sys,tune,check,inv
from tune import *
def amount(I,s):
  q=inv.parts(s);y=q['y'];K=inv.inv.__defaults__[0]
  if I=='z0': return 40*(q['lag']-K['z0'])
  w,al,be=inv.LINES[I[1:]]
  return 40*q['lag']-sum(wi*(y[x] if wi>=30 else inv.mn(y[x],y['c']+K['h'],K['H'])) for wi,x in zip(w,'cfg') if wi)+al*q['kU']+be*q['kV']+inv.wait(w,y,q)-40*K[I[1:]]
def setup(p): setp(p)
def worst(a):
  n,I,p=a
  setp(p);c,t=check.EV[n];e=amount(I,t);s=Solver();s.add(rng0+[Not(check.I0['op']),*check.I0['full'].values(),check.I0['count'],*check.I0['main'].values(),c])
  lo,hi=0,40*120
  s.push();s.add(e>0)
  if s.check()!=sat: return n,I,0,''
  m=s.model();lo=m.eval(e).as_long();s.pop()
  while hi-lo>20:
    mid=(lo+hi)//2;s.push();s.add(e>mid);r=s.check()
    if r==sat: m=s.model();lo=m.eval(e,model_completion=True).as_long()
    else: hi=mid
    s.pop()
  g=lambda v:m.eval(check.S0[v],model_completion=True)
  return n,I,lo/40,' '.join('%s=%s/%s'%(x,g(x),g('p'+x)) for x in 'abcdefg')+' kU=%s kV=%s lag=%s'%(g('kU'),g('kV'),g('lag'))
rng0=check.rng(check.S0)
def table(p,pool):
  setp(p);jobs=[(n,'z0' if I=='z0' else 'm'+I,p) for n in ORD0 for I in ['z0']+list(inv.LINES)]
  return [r for r in pool.imap_unordered(worst,jobs,chunksize=4) if r[2]>0]
ORD0=[n for n in WANT if n[0]!='V']  # V mirrors U
if __name__=='__main__':
  p=eval(sys.argv[2])
  with Pool(4) as pool:
    for r in sorted(table(p,pool),key=lambda r:-r[2]): print('%-6s %-4s %5.1f  %s'%r)
