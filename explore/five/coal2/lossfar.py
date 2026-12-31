"""which facts of a loss: least and most of some sums, for a loss with n > T' and n <= LIM"""
import sys; LIM=int(sys.argv[1]); sys.argv=[sys.argv[0],'1600','1704']
import set4 as S,rules as r
from z3 import *
s,t=r.st(''),r.st('_'); ev=r.events(s,t); F=[g for n,g in S.inv(s) if n[0]!='D' and n not in('Ll','lim')]
O=Solver(); O.add(r.rng(s),r.rng(t),*F,ev['tick5_0'],t['n']>r.T(t),s['n']<=LIM); print(O.check())
def ex(e,sg):
    lo,hi=-2000,4000   # greatest sg*e
    while hi-lo>3:
        mid=(lo+hi)//2; O.push(); O.set('timeout',8000); O.add(sg*e>=mid); q=O.check(); O.pop()
        if q==sat: lo=mid
        else: hi=mid
    return sg*lo
B=s['yl']+s['yh']+40*s['m']+s['W']; A=s['ya']+s['yr']+s['ye']
for n,e in [('B',B),('a+r+e',A),('h',s['yh']),('l',s['yl']),('r',s['yr']),('e',s['ye']),('a',s['ya']),('W',s['W'])]: print(n,ex(e,-1),ex(e,1),flush=True)
