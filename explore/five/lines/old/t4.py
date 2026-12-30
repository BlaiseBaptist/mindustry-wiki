import sys; sys.path[:0]=['.','/tmp/claude-0/s/884342284361/scratchpad/lines']
import feats as F, fit, look, numpy as np
from multiprocessing import Pool
K=1400
allC={'C'+x:1 for x in F.X}
Vs={('S'+x):1 for x in F.X}; Vs.update(O=1,P=1,waitS=1,debtS=1)
top={'~f'+x:1 for x in F.X}; top['1']=K
D={'Vs':Vs,'K':top}
D['C2']={**allC,'Pb':1,'1':110}
D['JL']={'Cl':1,'Pb':1,'1':1180}
D['JC']={'m1c<40':1.25,'m2c<80':.6,'R8c':-2,'~f8':2,'1':1330}
D['JB']={'Ca':1,'Cr':1,'Ce':1,'R6c':-2,'R8c':-3,'~f6':2,'~f8':3,'1':825}
D['JBa']={'Cr':1,'Ce':1,'R8c':-3,'~f8':3,'1':1165}
D['JA']={'Ca<40':2.5,'R6c':-5,'~f6':5,'1':1385}
D['NS']={'Sa':1,'Sr':1,'Se<160':1,'Sh<160':1,'Sl<160':1,'P':1,'b':5,'~fO':5,'R6s':-1.2,'R8s':-1.8,'~f6':1.2,'~f8':1.8,'1':250}
import facts; G=list(facts.C.values())
def mat(D): return np.array([F.of(d) for d in D.values()])
if __name__=='__main__':
    only=sys.argv[1].split(',') if len(sys.argv)>1 and sys.argv[1]!='-' else None
    with Pool(4) as p: look.report(mat(D),list(D),G=mat({i:g for i,g in enumerate(G)}) if G else [],pool=p,show=int(sys.argv[2]) if len(sys.argv)>2 else 8,tries=2500,only=only)
