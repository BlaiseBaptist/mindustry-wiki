"""clash.py ROWS.npz: a smallest-weight set of rows that no weights satisfy together (the dual of the LP)."""
import sys,numpy as np,roomfind as R
from scipy.optimize import linprog
z=np.load(sys.argv[1]); AS,An=z['AS'],z['An']; AD=R.rows(AS,R.G)
# find u>=0 with u.AD = 0, u.An = 1, least sum
n=len(An); r=linprog(np.ones(n),A_eq=np.vstack([AD.T,An[None]]),b_eq=np.r_[np.zeros(R.G),1],bounds=[(0,None)]*n,method='highs')
print(r.status,r.fun)
if r.x is not None:
    for i in np.argsort(-r.x)[:14]:
        if r.x[i]>1e-6: print('%.3f'%r.x[i],R.K[AS[i][-1]],'need %g'%An[i],R.say(AS[i][:R.NV]),'\n              >',R.say(AS[i][R.NV:-1]))
