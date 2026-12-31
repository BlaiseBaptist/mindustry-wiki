"""core.py ROWS.npz [cap]: a minimal set of rows that no weights satisfy (without the cap rows unless 'cap' is given)."""
import sys,numpy as np,roomfind as R
from scipy.optimize import linprog
z=np.load(sys.argv[1]); AS,An=z['AS'],z['An']; I=np.nonzero((AS[:,-1]!=9)|(len(sys.argv)>2))[0]; AS,An=AS[I],An[I]; AD=R.rows(AS,R.G)
def cert(J,w=None):
    r=linprog(np.ones(len(J)) if w is None else w,A_eq=np.vstack([AD[J].T,An[J][None]]),b_eq=np.r_[np.zeros(R.G),1],bounds=[(0,None)]*len(J),method='highs'); return r.x
J=np.arange(len(An)); x=cert(J); print('infeasible' if x is not None else 'feasible',len(J))
if x is not None:
    J=J[x>1e-9]; print(len(J)); rng=np.random.default_rng(0)
    for _ in range(12):
        x=cert(J,rng.random(len(J))**3+.001)
        if x is None: break
        J=J[x>1e-9]
    k=0
    while k<len(J):
        K=np.delete(J,k); x=cert(K)
        if x is not None: J=K[x>1e-9]; k=0
        else: k+=1
    x=cert(J); print(len(J),'rows left')
    for i,j in enumerate(J): print('%.3f'%x[i],R.K[AS[j][-1]],'need %g'%An[j],R.say(AS[j][:R.NV]),'\n         >',R.say(AS[j][R.NV:-1])); print('            ',' '.join('%s:%g'%(R.N[t],round(AD[j][t],2)) for t in np.nonzero(abs(AD[j])>1e-9)[0][:14]))
