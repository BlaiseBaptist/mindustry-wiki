"""leastcap.py ROWS.npz: the least cap (instead of 118) for which weights exist, and the rows that force it."""
import sys,numpy as np,roomfind as R
from scipy.optimize import linprog
z=np.load(sys.argv[1]); AS,An=z['AS'],z['An']; AD=R.rows(AS,R.G); cap=(AS[:,-1]==9).astype(float); n,m=AD.shape
A=np.hstack([-AD,-cap[:,None]]); b=-(An*(1-cap)); r=linprog(np.r_[np.zeros(m),1],A_ub=A,b_ub=b,bounds=[(-60,60)]*m+[(0,None)],method='highs'); print('least cap',r.fun,'of',n,'rows')
u=-r.ineqlin.marginals
for i in np.argsort(-u)[:int(sys.argv[2]) if len(sys.argv)>2 else 16]:
    if u[i]>1e-4: print('%.2f'%u[i],R.K[AS[i][-1]],'%g'%An[i],R.say(AS[i][:R.NV]),'\n         >',R.say(AS[i][R.NV:-1]))
