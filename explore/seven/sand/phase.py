# Looks for a table tau(t, a full, d full) such that 3(a^+d^) + 2v + 12U + tau >= C is kept by every event of a full print:
# the greatest loss of the rest for each change of class (Z3), then longest paths.
import sys,itertools
from inv import *
from multiprocessing import Pool
S0=state();EV={n:e for n,e in events(S0,9999).items() if n.startswith('tick') or n in('work_a','work_d','coal_a','coal_d','Pno','P_d','P_a','P_L','Osend','Owait','Urest','Uother','Unone','Unone0','Ucant') or n[:2]=='U_'}
WV,WU,WC=[int(x) for x in sys.argv[1:4]]
def F(s): q=parts(s);y=q['y'];return WC*(mn(y['a'],cap)+mn(y['d'],cap))+WV*q['v']+WU*q['U']
CL=list(itertools.product(range(3),(0,1),(0,1)))
def cls(s,k): return And(s['t']==k[0],(s['a']==10)==bool(k[1]),(s['d']==10)==bool(k[2]))
def one(n):
  c,t=EV[n];s=Solver();q=parts(S0);y=q['y'];s.add(rng(S0)+[c,q['pi']>=40,y['a']>=110,y['d']>=110,mn(y['a'],cap)+mn(y['d'],cap)>=275]);e=F(S0)-F(t);out={}
  for k in CL:
    s.push();s.add(cls(S0,k))
    for j in CL:
      s.push();s.add(cls(t,j))
      if s.check()==sat:
        lo=s.model().eval(e).as_long();hi=300
        while hi>lo:
          m=(lo+hi+1)//2;s.push();s.add(e>=m);r=s.check()
          if r==sat: lo=s.model().eval(e).as_long()
          else: hi=m-1
          s.pop()
        out[k,j]=lo
      s.pop()
    s.pop()
  return n,out
if __name__=='__main__':
  L={}
  with Pool(4) as p:
    for n,o in p.imap_unordered(one,EV):
      for k,v in o.items():
        if v>L.get(k,(-999,))[0]: L[k]=(v,n)
  T={k:0 for k in CL};why={}
  for i in range(60):
    ch=0
    for (k,j),(v,n) in L.items():
      if T[k]+v>T[j]: T[j]=T[k]+v;why[j]=(k,n,v);ch=1
    if not ch:break
  print('settled after',i,T if i<59 else 'NOT')
  for j,w in why.items(): print(j,'from',w)
