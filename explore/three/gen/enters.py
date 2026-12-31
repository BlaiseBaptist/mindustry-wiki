# Writes the first part of model/ThreeIn.bend: ThreeRuns' laws for silicon that
# goes onto belt 6 (OutNew .. out_put), for any item and any belt with number i.
import re,sys
L=open('model/ThreeRuns.bend').read().split('\n')
a=next(i for i,l in enumerate(L) if l.startswith('def OutNew('))
b=next(i for i,l in enumerate(L) if l.startswith('# ---- Smelter 0') or l.startswith('def SideNew('))
c=next(i for i,l in enumerate(L) if l.startswith('def out_lane_on('))
d=next(i for i,l in enumerate(L) if l.startswith('def phase_late('))
t='\n'.join(L[a:b] if sys.argv[1:]!=['after'] else L[c:d])
t=re.sub(r'\n# [^\n]*\n(?=\s*$)','\n',t)
for x,y in [('OutNew','InNew'),('outnew_','innew_'),('OutGrew','InGrew'),('OutStep','InStep'),('out_next','in_next'),('out_rear_','in_rear_'),('out_put','in_put'),('out_lane_on','in_lane_on'),('out_many_on','in_many_on'),('out_nap_on','in_nap_on'),('out_same','in_same')]:
    t=t.replace(x,y)
t=t.replace('M.Silicon{}','it').replace('6n','i')
t=t.replace('(+o: U32, +v: Nat,','(+it: M.Item, +i: Nat, +o: U32, +v: Nat,')
t=re.sub(r'\b(InNew|innew_\w+|InGrew|InStep|in_put(?:_a|_b)?)\(o, v,',r'\1(it, i, o, v,',t)
for n in 'nods Lane lane_row lane_tall s_due s_load s_low s_nap got_row got_many got_tall got_grown added_far more_many plus_one'.split():
    t=re.sub(r'(?<![\w.])'+n+r'\(','Th.'+n+'(',t)
t=re.sub(r'(?<![\w.])Strip\b','Th.Strip',t)
t=t[:t.rindex('\n#')] if '\n#' in t[-200:] else t
sys.stdout.write(t.rstrip()+'\n')
