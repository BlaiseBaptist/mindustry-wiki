# Facts for coal that need no lag: a smelter fed by an unloader alone is never far ahead of another one of its unloader.
# After the balance of claude/bend2-six 2b4ef52 (bal.py): y_x - y_z + v * clock <= C for x in d, e, f, g. Prints the least C kept by every visit, by iteration.
import coal,sys
from coal import *
PAIRS=[(x,z,u) for u,W,X in(('kU','acdf','df'),('kV','bceg','eg')) for x in X for z in W if x!=z]
def val(q,p,v): x,z,u=p;return q['y'][x]+(1-q['f'+x])-q['y'][z]-(1-q['f'+z])*0+v*q[u]
def one(a):
  n,p,C,v=a;c,t=EV[n];s=Solver();s.set('timeout',30000);q=parts(S0);s.add(rng(S0)+[c]+[val(q,r,v)<=C for r in PAIRS]);e=val(parts(t),p,v);s.add(e>C);r=s.check()
  if r!=sat: return C,'' if r==unsat else 'unknown'
  hi=C
  while r==sat: m=s.model();hi=m.eval(e).as_long();s.add(e>hi+4);r=s.check()
  return hi+4,n+' '+show(m)
if __name__=='__main__':
  with Pool(3) as pool:
    for v in (0,1,2,3):
      C=11*v+1;ok=False
      for it in range(40):
        r=pool.map(one,[(n,p,C,v) for n in EV for p in (('d','f','kU'),('d','a','kU'),('d','c','kU'),('e','b','kV'),('e','c','kV'))]);m=max(r)
        if m[0]==C: ok=True;break
        C=m[0]
        if C>420: break
      print('clock weight',v,'least C' if ok else 'no bound',C,m[1],flush=True)
