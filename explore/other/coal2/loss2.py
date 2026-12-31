"""loss2.py [extra]: the least n at which coal can be lost with n > T, with the facts of settle.py and the named extra facts (not proved, to see what they would be worth)"""
import sys,os; X=sys.argv[1].split(',') if len(sys.argv)>1 else []; TH=os.environ.get('TH','1756'); sys.argv=['x',TH,'3000']
import settle as S,rules as r
from z3 import *
s,t=r.st(''),r.st('_'); Y=lambda x:s['y'+x]
E={'sum0':s['n']<=int(os.environ.get('S0','1050'))+Y('a')+Y('r')+Y('e'),'afull':Y('a')>=340,'h360':Y('h')>=360-8*(s['u6']+s['u8']),'bal':And(Y('e')>=Y('r')-160,Y('r')>=Y('e')-160),'balh':And(Y('e')>=Y('h')-160,Y('r')>=Y('h')-160)}
O=Optimize(); O.set('timeout',30000); ev=r.events(s,t); O.add(r.rng(s),r.rng(t),*[g for n,g in S.inv(s) if n[0]!='D' and n not in('Ll','lim','sum')],*[E[x] for x in X if x],Or(ev['tick5_0'],ev['tick1_0']),t['n']>r.T(t)); O.minimize(s['n']); q=O.check(); print(X,q,r.say(O.model(),s) if q==sat else '')
