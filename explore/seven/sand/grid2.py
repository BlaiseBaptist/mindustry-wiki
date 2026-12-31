# Which constants work if the sources of an unloader are as full at its turn as src.cpp finds (assumed here)?
import sys,check,inv
from z3 import *
from multiprocessing import Pool
import os
LEV=eval(os.environ.get('LEV','(127,290)'));S=check.S0;check.EV0=dict(check.EV)
for n in list(check.EV):
  if n[0] in 'UV' and n[1:] not in('rest','other'):
    c,t=check.EV[n];x,y=('a','d') if n[0]=='U' else ('b','e')
    Y=lambda x:20*S[x]-S['p'+x]
    check.EV[n]=(And(c,Y(x)>=LEV[0],Y(y)>=LEV[0],Y(x)+Y(y)>=LEV[1]),t)
WANT=[n for n in check.EV if n[0] in 'UV' or n.startswith('lack') or n.startswith('coal')]
def f(a):
  k=dict(inv.K,**a);inv.inv.__defaults__=(k,);check.I0=inv.inv(check.S0);bad={}
  for n in WANT:
    r=check.one((n,'full'))[2]
    if r!='kept': bad[n]=' '.join(l.strip().split('[')[0] for l in r.split('\n'))
  return a,bad
if __name__=='__main__':
  G=[dict(CF=1620-s,CG=1620-s,FG=1620-q,LU=1620-t,LV=1620-t) for t in (205,215,225,235) for s in(70,76,84) for q in(30,40)]
  R=[]
  with Pool(4) as p:
    for a,b in p.imap(f,G): R.append((len(b),1620-a['LU'],1620-a['CF'],1620-a['FG'],list(b.items())))
  for r in sorted(R,key=lambda r:r[0])[:6]: print(r)
