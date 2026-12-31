# Facts about single states, kept by every visit whatever the lag: Z3 checks each candidate, given all the ones kept so far (Houdini).
from sets13 import *
import sys
from multiprocessing import Pool
S0=state();EV=events(S0,10**6,ORD)
def low(s,x): return And(s[x]==0,s['p'+x]>0)
def one(s,x): return And(s[x]<=1,s['p'+x]>0)
def C(s):
  q=parts(s);y,k=q['y'],q['k'];r={}
  r['not c0+ f0+']=Not(And(low(s,'c'),low(s,'f')))
  r['not c1+ f0+']=Not(And(one(s,'c'),low(s,'f')));r['not c0+ f1+']=Not(And(low(s,'c'),one(s,'f')))
  for m in (-39,-45,-60): r['yc+yf>=%d'%m]=20*s['c']-s['pc']+20*s['f']-s['pf']>=m
  Y=20*(s['a']+s['b']+s['d'])-s['pa']-s['pb']-s['pd']
  for m in (-39,-60,-79,-100): r['y1>=%d'%m]=Y>=m
  r['not all three 0+']=Not(And(low(s,'a'),low(s,'b'),low(s,'d')))
  for x in 'abd': 
    o=[z for z in 'abd' if z!=x]; r['two0+ -> %s>=1'%x]=Implies(And(low(s,o[0]),low(s,o[1])),s[x]>=1)
  # a smelter emptied in a craft: the other held at most 1 then, so little has come since
  for x,z,u in (('c','f','T'),('f','c','T'),('a','b','S'),('b','a','S'),('a','d','S'),('b','d','S'),('d','a','S'),('d','b','S')):
    for m in ((1,2) if z in 'abc' else (7,8)): r['%s0+ -> %s<=%d'%(x,z,m)]=Implies(low(s,x),s[z]<=m)
  for x,z,u in (('c','f','T'),):
    for m in (6,7,8): r['c0+ -> f+k<=%d'%m]=Implies(low(s,'c'),s[z]+(s['k'+u]-1+s['f'+u])<=m)
  for m in (1,2,3):
    r['f1+ -> c<=%d'%m]=Implies(one(s,'f'),s['c']<=m);r['a1+ -> b<=%d'%m]=Implies(one(s,'a'),s['b']<=m);r['b1+ -> a<=%d'%m]=Implies(one(s,'b'),s['a']<=m)
    r['d1+ -> a,b<=%d'%m]=Implies(one(s,'d'),And(s['a']<=m,s['b']<=m))
  for n in (8,9,10,11):
    e=1-s['fQ']
    r['c1+ -> f+k+1-fQ<=%d'%n]=Implies(one(s,'c'),s['f']+k['T']+e<=n)
    r['a1+ b1 -> d+k+1-fQ<=%d'%n]=Implies(And(one(s,'a'),s['b']<=1),s['d']+k['S']+e<=n)
    r['b1+ a1 -> d+k+1-fQ<=%d'%n]=Implies(And(one(s,'b'),s['a']<=1),s['d']+k['S']+e<=n)
    r['a1+ b2 -> d+k+1-fQ<=%d'%n]=Implies(And(one(s,'a'),s['b']>=s['a']+1),s['d']+k['S']+e<=n)
  for n in (7,8,9):
    r['c0+ -> f+k+1-fQ<=%d'%n]=Implies(low(s,'c'),s['f']+k['T']+1-s['fQ']<=n)
    r['a0+ b0 -> d+k+1-fQ<=%d'%n]=Implies(And(low(s,'a'),s['b']==0),s['d']+k['S']+1-s['fQ']<=n)
    r['b0+ a0 -> d+k+1-fQ<=%d'%n]=Implies(And(low(s,'b'),s['a']==0),s['d']+k['S']+1-s['fQ']<=n)
  return r
def f(a):
  n,keep=a;c,t=EV[n];s=Solver();s.set('timeout',15000);c0=C(S0);c1=C(t);s.add(rng(S0)+[c0[k] for k in keep]+[c]);bad=[]
  for k in keep:
    s.push();s.add(Not(c1[k]));r=s.check()
    if r!=unsat: bad.append((k,n,' '.join('%s%s/%s'%(x,s.model().eval(S0[x]),s.model().eval(S0['p'+x])) for x in N) if r==sat else '?'))
    s.pop()
  return bad
if __name__=='__main__':
  st={v:IntVal(0) for v in V};st.update(kS=IntVal(6),kT=IntVal(6));keep=[k for k,v in C(st).items() if is_true(simplify(v))]
  with Pool(4) as p:
    while 1:
      bad=[b for l in p.map(f,[(n,keep) for n in EV]) for b in l]
      seen=set()
      for b in bad:
        if b[0] not in seen: seen.add(b[0]);print('out',b)
      if not bad: break
      keep=[k for k in keep if k not in seen]
  print('KEPT',keep)
