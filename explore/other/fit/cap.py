"""cap.py CAP SECONDS SEED OUT: coal.json with the cap lowered, refitted from there"""
import sys,json,setof,feats as F,fit,look,numpy as np
from multiprocessing import Pool
CAP,secs,seed=float(sys.argv[1]),float(sys.argv[2]),int(sys.argv[3]); np.random.seed(seed); D,G=setof.load('coal.json'); d=1344.0312-CAP
for k in D:
    if k not in('C2',): D[k]['1']-=d
RE=['C%s<%d'%(x,c) for x in 're' for c in (160,200,240,280,320) if 'C%s<%d'%(x,c) in F.IX]
may={'C2':['1'],'JB':['R6c','R8c','~f6','~f8','1','Ca<320','Ca','v']+RE,'JBe':['R6c','~f6','1','Ca','Ca<320','ph']+RE,'JBa':['R8c','~f8','1','ph']+RE,'JA':['1'],'JC':['1'],'JL':['1']}
if __name__=='__main__':
    with Pool(1) as p:
        z=fit.Fit(D,may,G=G,reg=.3,box={'R6c':(-6,0),'R8c':(-6,0)}); z.first=.2
        if secs: z.preload(p,800,steps=200); z.run(secs,p,tries=800,steps=500,cap=300); json.dump(dict(lack=[1030,None],lines={k:{f:round(float(v),4) for f,v in zip(F.NAMES,a) if abs(v)>1e-6} for k,a in zip(z.names,z.A)},facts=json.load(open('coal.json'))['facts']),open(sys.argv[4],'w'),indent=1); print({k:round(a[-1]) for k,a in zip(z.names,z.A)})
        look.report(z.A,z.names,G=z.G,pool=p,tries=700,steps=500,show=3)
