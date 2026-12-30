import sys; sys.path[:0]=['.','/tmp/claude-0/s/884342284361/scratchpad/lines']
import os, setof, feats as F, fit, look, numpy as np
from multiprocessing import Pool
D,G=setof.load('coal.json'); K=float(os.environ['KK']); d=K-D['K']['1']; fit.LACK=(-1e9,1e9)
for k in ('K','JL','JC','JA'): D[k]['1']+=d
def mat(D): return np.array([F.of(d) for d in D.values()])
if __name__=='__main__':
    with Pool(4) as p: look.report(mat(D),list(D),G=mat(dict(enumerate(G))),pool=p,show=int(sys.argv[1]),tries=2200,steps=500)
