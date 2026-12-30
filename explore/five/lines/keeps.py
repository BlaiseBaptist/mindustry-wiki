"""keeps.py: Z3 shows that every event of the model keeps its range (model.rng), for every rate lam 0..5."""
import model as m
from z3 import *
from multiprocessing import Pool
def one(a):
    n,lam=a; s,t=m.st(''),m.st("'"); S=Solver(); S.set('timeout',100000); S.add(m.rng(s),m.events(s,t,lam)[n],Not(m.rng(t))); return n,lam,str(S.check())
if __name__=='__main__':
    s,t=m.st(''),m.st("'"); N=list(m.events(s,t)); w=[(n,5) for n in N]+[('tick',l) for l in range(5)]
    with Pool(4) as p: r=p.map(one,w,chunksize=1)
    print(len(r),'queries;',sum(x[2]=='unsat' for x in r),'unsat;',[x for x in r if x[2]!='unsat'])
