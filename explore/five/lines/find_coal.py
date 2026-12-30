"""find_coal.py SECONDS OUT.pkl: lets fit.py change coal.json. Needs a file to start from."""
import sys, setof, feats as F, fit, numpy as np, pickle, os
from multiprocessing import Pool
class c5: D,G=setof.load('coal.json')
OUT=sys.argv[2]
RE=['C%s<%d'%(x,c) for x in 're' for c in (160,200,240,280,320) if 'C%s<%d'%(x,c) in F.IX]
may={'JB':['R6c','R8c','~f6','~f8','1','Ca<320','Ca','v']+RE,'JBe':['R6c','~f6','1','Ca','Ca<320','ph']+RE,'JBa':['R8c','~f8','1','ph']+RE,'JA':['1'],'JC':['1'],'K':['1'],'JL':['1']}
if __name__=='__main__':
    if os.path.exists(OUT):
        n,A=pickle.load(open(OUT,'rb')); c5.D={k:{f:v for f,v in zip(F.NAMES,a) if v} for k,a in zip(n,A)}
    with Pool(4) as p:
        z=fit.Fit(c5.D,may,G=c5.G,reg=.3,box={'R6c':(-6,0),'R8c':(-6,0)}); z.first=.2; z.preload(p,3000); z.preload(p,2000,steps=60); print(len(z.P),'pairs at the start',flush=True); z.run(float(sys.argv[1]),p,tries=1200,steps=700,cap=400); z.show()
        pickle.dump((z.names,z.A),open(OUT,'wb'))
