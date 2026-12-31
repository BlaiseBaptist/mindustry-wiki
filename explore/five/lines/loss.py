"""loss.py TB [ROOM.json]: at a tick in which coal is lost: can the true lag p be above the coal T' that is left? p <= P1 (true lag line), p <= TB + 114 (- room), the facts."""
import sys,json,model as m,feats as F,cert,roomz3 as Z,os
from z3 import *
TB=int(sys.argv[1]); s,t=m.st(''),m.st("'"); S=SolverFor('QF_LIA'); S.set('timeout',90000); T=dict(F.terms(s)); S.add(m.rng(s),m.events(s,t,5)['tick'])
for d in json.load(open(Z.FACTS))['facts'].values(): S.add(cert.linear(d,T)[0]>=0)
p=Int('p'); y={x:40*s['c'+x]-s['p'+x] for x in m.X}; f8=1-s['f8']
S.add(11*p<=11*(920+y['a']+2*(y['r']+y['e']))-7*T['R8c'],cert.stock(t)<cert.stock(s)+5,p<=cert.stock(s),p+5>cert.stock(t))
b=TB+114-p
if len(sys.argv)>2: c=json.load(open(sys.argv[2])); Q=11*Z.den(c); b=Q*b-Z.mn(Z.mx(Z.room(c,s),0),120*Q)
else: Q=1
S.add(b>=0); r=S.check(); print(TB,r)
if r==sat:
    M=S.model(); print('p',M.eval(p),'T',M.eval(cert.stock(s)),'>',M.eval(cert.stock(t)),F.say([M.eval(s[k],model_completion=True).as_long() for k in m.VARS]))
