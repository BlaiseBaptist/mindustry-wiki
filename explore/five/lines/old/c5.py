import sys; sys.path[:0]=['.','/tmp/claude-0/s/884342284361/scratchpad/lines']
import feats as F, fit, look, facts, numpy as np
from multiprocessing import Pool
K=1350; MS=1030; fit.LACK=(MS,1e9); G=list(facts.C.values())
allC={'C'+x:1 for x in F.X}; top={'~f'+x:1 for x in F.X}; top['1']=K
D={'K':top}
D['C2']={**allC,'Pb':1,'1':110}
D['JL']={'Cl':1,'Pb':1,'1':K-220}
D['JC']={'m1c<40':1.3,'m2c<80':.645,'m2c<0':.355,'R8c':-2.3,'~f8':2.3,**{'~f'+x:1 for x in F.X},'1':K-54}
D['JA']={'Ca<40':2.6,'R6c':-5.6,'~f6':5.6,'~fa':-1.6,'~fl':1,'1':K-6}
RE={'Cr<120':0,'Ce<120':0}
D['JB']={'Ca':1,'Cr<200':1,'Ce<240':1,'pl':-1,'ph':-1,'R6c':-2,'R8c':-3,'~f6':2,'~f8':3,'1':900}
D['JBe']={'Ca':1,'pl':-1,'R6c':-2,'~f6':2,'~fh':1,'~fr':1,'~fe':1,'1':1262}
D['JBa']={'Cr<200':1,'Ce<240':1,'pl':-1,'R8c':-3,'~f8':3,'~fa':1,'~fh':1,'1':1186}
def mat(D): return np.array([F.of(d) for d in D.values()])
if __name__=='__main__':
    only=sys.argv[1].split(',') if len(sys.argv)>1 and sys.argv[1]!='-' else None
    with Pool(4) as p: look.report(mat(D),list(D),G=mat({i:g for i,g in enumerate(G)}),pool=p,show=int(sys.argv[2]) if len(sys.argv)>2 else 8,tries=2500,only=only)
