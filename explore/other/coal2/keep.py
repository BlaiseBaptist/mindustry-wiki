"""keep.py: Z3 on a set of lines: which event breaks which line, and by how much at most."""
import sys,time,rules as r
from z3 import *
from multiprocessing import Pool
def ask(a):
    inv,name,ev,secs=a; s,t=r.st(''),r.st("_"); I=dict(inv(s)); J=dict(inv(t)); S=SolverFor('QF_LIA'); S.set('timeout',int(secs*1000)); S.add(r.rng(s),r.rng(t),r.events(s,t)[ev],*[g for g in I.values()])
    t0=time.time(); S.add(Not(J[name])); q=S.check(); return name,ev,str(q),time.time()-t0,(r.say(S.model(),s),r.say(S.model(),t)) if q==sat else None
def run(inv,secs=20,show=12,only=None):
    s,t=r.st(''),r.st("_"); E=list(r.events(s,t)); N=[n for n,_ in inv(s) if only is None or n in only]; t0=time.time(); bad=0; C={}
    with Pool(4) as p:
        for n,e,q,dt,m in p.imap_unordered(ask,[(inv,n,e,secs) for n in N for e in E],chunksize=4):
            C[q]=C.get(q,0)+1
            if q!='unsat':
                bad+=1
                if bad<=show: print(n,e,q,'%.1fs'%dt); [print('    ',x) for x in (m or ())]
    print(C,'%.0fs'%(time.time()-t0),flush=True); return bad
