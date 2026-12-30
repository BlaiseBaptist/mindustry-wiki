import sys; sys.path.insert(0,'.')
import feats as F, look, numpy as np
from multiprocessing import Pool
C={}
C['e']={'Ce':-2,'Ch':1,'Cr':1,'R8c':-10.5,'~f8':10.5,'T6':-7.4,'~f6':-7.4,'~fh':-1,'~fr':-1,'1':650}
C['r']={'Cr':-1,'Ch':1,'R8c':-3.6,'~f8':3.6,'~fh':-1,'1':160}
C['h']={'Cr':1,'Ch':-1,'Ce':1,'1':700}
if __name__=='__main__':
    with Pool(4) as p:
        for k in C:
            g=np.array([F.of(C[k])]); print(k); A=np.array([F.of({'1':0})]); 
            res=p.map(look.fit.go1,[(0,A,g,np.random.randint(1<<30),2500,400,.5,np.zeros((0,F.V),int)) for _ in range(4)]); best={}
            for out,am in res:
                for x,a in zip(out,am):
                    kk=F.KINDS[x[-2]]+('+' if x[-1]==-1 else '')
                    if kk not in best or a>best[kk][0]: best[kk]=(a,x)
            for kk,(a,x) in sorted(best.items(),key=lambda z:-z[1][0]): print('  %s value after -%.0f, before %.0f: %s'%(kk,a,F.feat(x[:F.V])@g[0],F.say(x)[:200]))
