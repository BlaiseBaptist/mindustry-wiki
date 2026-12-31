"""loss.py [C]: the least lag at which the count n <= T can break (coal thrown away), given the other facts of settle.py. Env C: jam line."""
import sys; sys.argv=[sys.argv[0],'1600','1704']+sys.argv[1:]
import set4 as S,rules as r
from z3 import *
s,t=r.st(''),r.st('_'); O=Optimize(); O.set('timeout',40000); ev=r.events(s,t)
O.add(r.rng(s),r.rng(t),*[g for n,g in S.inv(s) if n[0]!='D' and n not in ('Ll','lim')],Or(ev['tick5_0'],ev['tick1_0']),t['n']>r.T(t)); O.minimize(s['n']); print(O.check()); M=O.model(); print(r.say(M,s)); print(r.say(M,t))
