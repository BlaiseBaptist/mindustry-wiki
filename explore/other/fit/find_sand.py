"""find_sand.py SECONDS OUT.json SEED PROCS [START.json]: the sand half. Lines s.t. a smelter lacks sand only while L <= SAND, whatever coal does up to the cap."""
import sys,json,os,feats as F,fit,look,numpy as np
from multiprocessing import Pool
fl=lambda no='': {'~f'+x:1. for x in 'lhare' if x not in no}
ALL={'S'+x:1. for x in 'lhare'}
D={'K':{**fl(),'1':1344.},
 'S2':{**ALL,'pipe':1.,'1':0.},
 'SA':{'Sa':2.,'R6s':-2.2,'~f6':2.2,**fl('a'),'~fa':-1.,'1':1000.},
 'SR':{'Sr':2.,'R8s':-3.4,'~f8':3.4,**fl('r'),'~fr':-1.,'1':1000.},
 'SL':{'Sl':2.,'Sh':1.,'pipe<240':1.,**fl(),'~fl':-1.,'~fh':0.,'1':700.}}
D['SE']={'Se':2.6,'pipe<120':1.,**fl('e'),'~fe':-1.6,'1':800.}
D['SH']={'Sh':2.6,'pipe<120':1.,**fl('h'),'~fh':-1.6,'1':800.}
D['SL']={'Sl':1.7,'Sh':1.,'pipe<120':1.,**fl(),'~fl':-.7,'~fh':0.,'1':700.}
JC=['R8c','m1c<40','m2c<80','m2c<0','~f8']; B=['1']+list(fl())+['~f6','~f8','~fP','~fO']
S=lambda x:['S'+x]+['S%s<%d'%(x,c) for c in (20,40,80,120,160,180)]
PI=['pipe<%d'%c for c in range(80,301,40)]+['b','u','P','O']
may={'SE':S('e')+S('h')+['R8s']+PI+JC+B,'SH':S('h')+S('e')+S('r')+['R8s','R6s']+PI+JC+B,'S2':['1'],'SA':S('a')+S('r')+['R6s','v']+JC+B,'SR':S('r')+S('h')+S('e')+['R8s','R6s']+JC+B,'SL':S('l')+S('h')+S('e')+['pipe<%d'%c for c in range(80,301,40)]+['b','u','P','O']+JC+B}
if __name__=='__main__':
    secs,out,seed,procs=float(sys.argv[1]),sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); np.random.seed(seed)
    if len(sys.argv)>5: D=json.load(open(sys.argv[5]))
    SAND=float(os.environ.get('SAND',1030)); COAL=float(os.environ.get('COAL',1e9)); fit.LACK=(1e9,COAL)
    fit.SHORT=SAND
    with Pool(procs) as p:
        z=fit.Fit(D,may,reg=.1,box={'R6s':(-8,0),'R8s':(-8,0),'R8c':(-6,0)}); z.first=.5
        if secs: z.run(secs,p,tries=300,steps=300,cap=200); z.show(.01); json.dump({k:{f:round(float(v),4) for f,v in zip(F.NAMES,a) if abs(v)>1e-6} for k,a in zip(z.names,z.A)},open(out,'w'),indent=1)
        look.report(z.A,z.names,pool=p,tries=600,steps=300,show=8)
