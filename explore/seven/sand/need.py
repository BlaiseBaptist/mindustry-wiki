# With best.py: which levels of the two sources at the unloader's turn are enough? Arguments: least level, least sum, repeated.
import sys
from slack import *
import best
def f(a):
  m,su,n=a;setp(best.P);c,t=check.EV0[n];S=check.S0;x,y=('a','d') if n[0]=='U' else ('b','e');Y=lambda x:20*S[x]-S['p'+x]
  if n[1:] not in('rest','other') and n[0] in'UV': c=And(c,Y(x)>=m,Y(y)>=m,Y(x)+Y(y)>=su)
  check.EV[n]=(c,t);r=check.one((n,'full'))[2]
  return m,su,n,r
if __name__=='__main__':
  G=[tuple(map(int,g.split(','))) for g in sys.argv[2:]]
  with Pool(4) as p:
    R=p.map(f,[(m,s,n) for m,s in G for n in WANT],chunksize=3)
  for m,s in G: print(m,s,[n+':'+' '.join(l.strip().split('[')[0] for l in r.split('\n')) for a,b,n,r in R if (a,b)==(m,s) and r!='kept'])
