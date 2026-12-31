"""ab.py SET.json [Y..]: the two checks that join coal with the room of one's sand half. T = coal in the print, on the belt, waiting, due (steps).
A1: least T right after coal is lost with M < K-120; A2: least T - M right after coal is lost; B: most T when a smelter with 2 sand has no coal and M < K-120.
Wanted for one number D: A1 >= K-110+D, A2 >= 10+D, B <= K-224+D. Y: coal waits (2 or more) only when l h >= 9 and a r e hold Y steps each (a fact still to be shown)."""
import sys,io,contextlib; import join as J, model as m
from z3 import *
L,K,s,t,M,tot,least,facts=J.L,J.K,J.s,J.t,J.M,J.tot,J.least,J.facts
def val(*a):
    b=io.StringIO()
    with contextlib.redirect_stdout(b): J.opt(*a)
    q=b.getvalue().strip().split('\n'); return int(q[-3].split()[-1]) if len(q)>=3 else int(q[-1].split()[-1]),q[-2:] if len(q)>=3 else []
for Y in [int(y) for y in sys.argv[2:]] or [0]:
    jam=(lambda s:Implies(s['wc']>=2,And(s['n']==3,s['cl']>=9,s['ch']>=9,*[40*s['c'+x]-s['p'+x]>=Y for x in 'are']))) if Y else (lambda s:BoolVal(True))
    loss=facts(s)+facts(t)+[jam(s),jam(t),s['wc']==5,m.rng(s),m.rng(t),m.events(s,t,5)['tick'],tot(t)<tot(s)+5]+least(M,t)
    print('Y',Y,'K',K,flush=True)
    for n,c,o in (('A1',loss+[M<K-120],-tot(t)),('A2',loss,M-tot(t))): v,q=val(c,M,o,3000,'',t); print(n,-v,q,flush=True)
    for x in 'lhare':
        v,q=val(facts(s)+[jam(s),m.rng(s),s['f'+x]==0,s['c'+x]==0,s['s'+x]>=2,M<K-120]+least(M,s),M,tot(s),3000,'',s); print('B',x,v,q,flush=True)
