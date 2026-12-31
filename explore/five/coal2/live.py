"""live.py: a guard for rules.py: from each reachable state of random play some event must go on, and no tick or visit may be shut out by rng. Z3: a state in range with a block not visited has an event for it; all visited: a tick."""
import rules as r
from z3 import *
s,t=r.st(''),r.st('_'); ev=r.events(s,t)
G={'x':('l',),'k':('k',),'6':('6',),'8':('8',)}
def stuck(name,pre,evs,extra=()):
    S=Solver(); S.set('timeout',25000); S.add(r.rng(s),pre,*extra); T=[t[k] for k in r.VARS]; S.add(ForAll(T,Not(And(r.rng(t),Or(evs))))); q=S.check(); print(name,'stuck: '+r.say(S.model(),s) if q==sat else 'never stuck' if q==unsat else q)
for x in r.X: stuck(x,s['v'+x]==0,[ev[k+'_'+x] for k in ('stop','nosand','work')],[Implies(s['c'+x]==0,s['y'+x]==0) if x in 'la' else s['y'+x]>-39])
stuck('8',s['v8']==0,[g for k,g in ev.items() if k.startswith('eight') or k=='wait8'],[Or(s['u8']==0,s['x8']>=1)])
stuck('6',s['v6']==0,[g for k,g in ev.items() if k.startswith('six') or k=='wait6'],[Or(s['u6']==0,s['x6']>=1)])
stuck('tick',And([s['v'+x]==1 for x in r.X+'k68']),[g for k,g in ev.items() if k.startswith('tick5')],[s['y'+x]-1>=40*s['c'+x]-39 for x in r.X])
stuck('belt',s['vk']==0,[g for k,g in ev.items() if k.startswith('belt')])
