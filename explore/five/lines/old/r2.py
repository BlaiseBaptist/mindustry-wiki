import sys; sys.path[:0]=['.','/tmp/claude-0/s/884342284361/scratchpad/lines']
import feats as F, fit, look, c5, numpy as np, pickle
from multiprocessing import Pool
RE=['C%s<%d'%(x,c) for x in 're' for c in (120,200,240,280,320)]+['Cr','Ce']
OUT='/tmp/claude-0/s/884342284361/scratchpad/lines/r2.pkl'
may={'JB':['Ca','Ca<320','Ch<200','Ch<320','Ch<120','R6c','R8c','~f6','~f8','1','v']+RE,
 'JBe':['Ca','Ca<320','R6c','~f6','1','~fl','~fh','~fr','~fe']+RE,'JBa':['R8c','~f8','1','~fl','~fh','~fa','Ca']+RE}
FL=['~f'+x for x in 'lhare']
may['JC']=['m1c<40','m1c<80','m2c<40','m2c<80','m2c<120','R8c','~f8','1','Ca<320','~f6','R6c']+FL
may['JA']=['Ca<40','Ca<80','Ca<120','R6c','~f6','1','v']+FL
may['JL']=['1','Cl<200']; may['JB']+=FL+['Cl','Ch','Cl<360','Ch<360']; may['JBa']+=['Cl','Ch','Cl<360','Ch<360']; may['JBe']+=['Cl','Ch','Cl<360','Ch<360']; may['JBe']+=['~fa']; may['JBa']+=['~fr','~fe']
if __name__=='__main__':
    import os
    if os.path.exists(OUT) and len(sys.argv)>2:
        n,A=pickle.load(open(OUT,'rb')); c5.D={k:{f:v for f,v in zip(F.NAMES,a) if v} for k,a in zip(n,A)}
    if len(sys.argv)>3:
        d=float(sys.argv[3])
        for k in ('K','JC','JA','JL'): c5.D[k]['1']+=d
    with Pool(4) as p:
        z=fit.Fit(c5.D,may,G=c5.G,reg=.1,box={'R6c':(-6,0),'R8c':(-6,0)}); z.run(float(sys.argv[1]),p,tries=400); z.show()
        pickle.dump((z.names,z.A),open('/tmp/claude-0/s/884342284361/scratchpad/lines/r2.pkl','wb')); look.report(z.A,z.names,G=z.G,pool=p,show=5)
