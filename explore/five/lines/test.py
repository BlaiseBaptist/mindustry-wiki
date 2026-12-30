#!/usr/bin/env python3
"""test.py: core.cpp against model.py on random states: each successor is allowed by the relation, each allowed step that Z3 finds is a successor, and the features agree."""
import feats as F, model as m, numpy as np, sys
from z3 import *
s,t=m.st(''),m.st("'"); ev=m.events(s,t); T=F.terms(s); bad=0; N=int(sys.argv[1]); steps=0
for seed in range(N):
    x=F.rand(seed*7+1); sub=[(s[k],IntVal(int(v))) for k,v in zip(m.VARS,x)]
    if not is_true(simplify(substitute(m.rng(s),*sub))): print('range',F.say(x)); bad+=1
    f=F.feat(x)
    for (name,e),v,c in zip(T,f,F.SCALE):
        y=simplify(substitute(e if is_expr(e) else IntVal(e),*sub)).as_long()*c
        if abs(y-v)>1e-9: print(name,y,v); bad+=1
    out=F.succs(x); steps+=len(out); have={}
    for o in out: have.setdefault(F.KINDS[o[F.V]],set()).add((tuple(o[:F.V]),o[F.V+1]))
    for n,rel in ev.items():
        r=simplify(substitute(rel,*sub)); k=n[0] if n!='tick' else 'tick'; gain={'+':-1,'-':0}.get(n[-1],5 if n=='tick' else 0); S=Solver(); S.add(r,*[t[f]>=0 for f in m.VARS]); got=set()
        while S.check()==sat:
            M=S.model(); y=tuple(M.eval(t[k_],model_completion=True).as_long() for k_ in m.VARS); got.add((y,gain)); S.add(Or(*[t[k_]!=v for k_,v in zip(m.VARS,y)]))
        mine={z for z in have.get(k,set()) if n=='tick' or n[-1] not in '+-' or z[1]==gain}
        if got!=mine: print('differ',n,len(got),len(mine),F.say(x)); bad+=1
print(N,'states,',steps,'steps,',bad,'differences')
