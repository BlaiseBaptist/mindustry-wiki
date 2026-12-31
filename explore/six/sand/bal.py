# Balance inside a group of an unloader, without any lag: y_x - y_z + w * clock <= X. Least X by Z3, all visits.
import sys
from sets4 import *
from multiprocessing import Pool
S0=state();EV=events(S0,10**6,ORD)
def B(s,w):
  q=parts(s);y,k=q['y'],q['k']
  return [y[p]+1-s['f'+p]-y[r]+w*k[u] for p,r,u in (('c','f','T'),('a','b','S'),('b','a','S'),('a','d','S'),('b','d','S'))]
def f(a):
  w,X,X2=a;L=[X]+[X2]*4;b0=B(S0,w);bad=[]
  for n,(c,t) in EV.items():
    s=Solver();s.add(rng(S0)+[b<=x for b,x in zip(b0,L)]+[c]);b1=B(t,w)
    for i in range(5):
      s.push();s.add(b1[i]>L[i])
      if s.check()!=unsat:
        m=s.model();bad.append((n,i,' '.join('%s%s/%s'%(x,m.eval(S0[x]),m.eval(S0['p'+x])) for x in N)));
      s.pop()
  return a,bad
if __name__=='__main__':
  with Pool(4) as p:
    for a,b in p.imap(f,[(w,X,X2) for w in (1,2,3) for X,X2 in ((60,60),(70,70),(80,80),(80,100))]): print(a,len(b),sorted({x[1] for x in b}),b[:1])
