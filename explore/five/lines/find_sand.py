"""find_sand.py SECONDS OUT.pkl: lets fit.py change the sand lines of joint.py, the coal lines fixed. Goes on from OUT.pkl if it exists."""
import sys, os, pickle, feats as F, fit, joint
from multiprocessing import Pool
D=joint.D; top=['~f'+x for x in F.X]; fl=['~f6','~f8','~fO','~fP']
M=[f for f in F.NAMES if f[:3] in ('m1s','m2s')]
may={'V':['1'],'V2':['1','P','b','~fO','P<20','~fP'],'HE':['Sh','Se','he<200','he<300','P<20','P<60','O<20','b','u','T6','T8','R6s','R8s','1']+top+fl,
     'Ms':M+['R8s','T6','T8','P<20','b','u','R6s','1']+top+fl,'As':['1','v','Sa','R6s','~f6'],'At':['Sa<20','Sa<30','Sa<40','Sa<60','R6s','v','1']+top+fl}
if __name__=='__main__':
    OUT=sys.argv[2]
    if os.path.exists(OUT):
        n,A=pickle.load(open(OUT,'rb')); D={k:{f:v for f,v in zip(F.NAMES,a) if v} for k,a in zip(n,A)}
    with Pool(4) as p:
        z=fit.Fit(D,may,G=joint.G,reg=.1,box={'R6s':(-30,0),'R8s':(-30,0)}); z.first=.5; z.preload(p,1500); print(len(z.P),'pairs at the start',flush=True); z.run(float(sys.argv[1]),p,tries=700,steps=500,cap=400); z.show()
        pickle.dump((z.names,z.A),open(OUT,'wb'))
