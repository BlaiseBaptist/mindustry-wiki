# Runs the check for one set of parameters of the main lines; the levels of the sources are assumed as in grid2.py.
# p: dict of line -> (weight of the pair, of the third, clock of the pair's unloader, clock of the other, gap below 1620); H cap for third weights below 30.
import sys
from grid2 import *
from check import lines
def ok(p): return all(type(v) is not tuple or (v[2]+v[3]>=2*v[0]+v[1] and 11*v[2]<=20*v[0] and 11*v[3]<=20*v[1] and min(v)>0) for v in p.values())
def setp(p):
  k=dict(inv.K,**lines(p));inv.inv.__defaults__=(k,);check.I0=inv.inv(check.S0)
