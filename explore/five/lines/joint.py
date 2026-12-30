"""joint.py ONLY SHOW: the coal lines of coal.json with a guess for the sand lines, no smelter assumed to have sand."""
import sys, setof, feats as F, fit, look, numpy as np
from multiprocessing import Pool
X=F.X; D,G=setof.load('coal.json'); COAL=list(D); K=D['K']['1']; DL=K-880; fit.LACK=(1e9,1e9); top={'~f'+x:1 for x in X}
D['V']={**{'S'+x:1 for x in X},'O':1,'P':1,'waitS':1,'debtS':1,'1':DL}
D['V2']={**{'S'+x:1 for x in X},'P':1,'b':5,'~fO':5,'1':DL+290}
D['HE']={'Sh':1.5,'Se':1.5,'P<20':.5,'b':5,'~fO':5,'T6':-5.5,'T8':-5.5,'~f6':-5.5,'~f8':-5.5,'1':DL+680}
D['Ms']={'m1s<60':1.35,'m2s<120':1.65,'R8s':-3,'~f8':3,**top,'1':K-220}
D['As']={'Sa':1,'R6s':-1,'~f6':1,**top,'~fa':0,'1':K-22}
D['At']={'Sa<40':5,'R6s':-6,'~f6':6,**top,'1':K-100}
SAND=['V','V2','HE','Ms','As','At']
def mat(D): return np.array([F.of(d) for d in D.values()])
if __name__=='__main__':
    o=sys.argv[1]; o={'coal':COAL,'sand':SAND}.get(o,o.split(','))
    with Pool(4) as p: look.report(mat(D),list(D),G=mat(dict(enumerate(G))),pool=p,show=int(sys.argv[2]),tries=2000,only=o)
