import sys; sys.path[:0]=['.','/tmp/claude-0/s/884342284361/scratchpad/lines']
import feats as F, fit, look, numpy as np
from multiprocessing import Pool
X=F.X; DL=385; T=float(sys.argv[2]); fit.LACK=(1e9,0)
V={**{'S'+x:1 for x in X},'O':1,'P':1,'waitS':1,'debtS':1,'1':DL}
V2={**{'S'+x:1 for x in X},'P':1,'b':5,'~fO':5,'1':DL+290}
D={'V':V,'V2':V2,'W':{**{'~f'+x:1 for x in X},**{'s'+x:1 for x in sys.argv[1]},'1':T}}
for x in X:
    if x not in sys.argv[1]: D['W']['~f'+x]=1
def mat(D): return np.array([F.of(d) for d in D.values()])
if __name__=='__main__':
    with Pool(4) as p: look.report(mat(D),list(D),pool=p,show=6,tries=2500,only=['W'])
