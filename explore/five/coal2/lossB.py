import sys; sys.argv=[sys.argv[0],'1750','1854']
import settle as S,rules as r
from z3 import *
s,t=r.st(''),r.st('_'); ev=r.events(s,t)
F=[g for n,g in S.inv(s) if n in('rest','due','back','inlet','eHR')]
for name,obj in [('l+h+40m',s['yl']+s['yh']+40*s['m']),('h',s['yh']),('l',s['yl']),('m',s['m']),('h-r',s['yh']-s['yr'])]:
    O=Optimize(); O.set('timeout',25000); O.add(r.rng(s),r.rng(t),*F,ev['tick5_0'],r.T(t)<r.T(s)); O.minimize(obj); q=O.check(); M=O.model(); print(name,q,M.eval(obj),r.say(M,s))
