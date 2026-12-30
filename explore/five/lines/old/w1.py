import sys; sys.path[:0]=['.','/tmp/claude-0/s/884342284361/scratchpad/lines']
import feats as F, fit, look, facts, numpy as np
from multiprocessing import Pool
K=int(__import__('os').environ.get('KK',1265)); DL=K-880; fit.LACK=(980,1e9); G=list(facts.C.values()); X=F.X
top={'~f'+x:1 for x in X}
D={'K':{**top,'1':K}}
D['C2']={**{'C'+x:1 for x in X},'Pb':1,'1':110}
D['JL']={'Cl':1,'Pb':1,'1':K-220}
D['JC']={'m1c<40':1.3,'m2c<80':.645,'m2c<0':.355,'R8c':-2.3,'~f8':2.3,**top,'~fl':1,'1':K-54}
D['JA']={'Ca<40':2.6,'R6c':-5.6,'~f6':5.6,'~fa':-1.6,'~fl':1,'1':K-6}
D['JB']={'Ca':1,'Cr<200':1.05,'Cr<240':.62,'Cr<240':.6,'Ce<240':.97,'Ce<320':.2,'pl':-1,'ph':-1,'R6c':-2.35,'R8c':-2.75,'~f6':2.35,'~f8':2.75,'1':874}
D['JBe']={'Ca':1,'R6c':-2,'~f6':2,'pl':-1,'~fh':1,'~fr':1,'~fe':1,'1':1165}
D['JBa']={'Cr<200':.97,'Ce<240':1,'pl':-1,'R8c':-3.05,'~f8':3.05,'~fa':1,'~fh':1,'1':1178}
D['V']={**{'S'+x:1 for x in X},'O':1,'P':1,'waitS':1,'debtS':1,'1':DL}
D['V2']={**{'S'+x:1 for x in X},'P':1,'b':5,'~fO':5,'1':DL+290}
D['Ls']={'Sl':1.9,'Sh':.7,'Sa':.7,'Sr':.7,'Se':.7,'P<60':.7,'~fl':1,'1':K-600-38}
def mat(D): return np.array([F.of(d) for d in D.values()])
if __name__=='__main__':
    only=sys.argv[1].split(',') if len(sys.argv)>1 and sys.argv[1]!='-' else None
    with Pool(4) as p: look.report(mat(D),list(D),G=mat({i:g for i,g in enumerate(G)}),pool=p,show=int(sys.argv[2]) if len(sys.argv)>2 else 8,tries=2500,only=only)
