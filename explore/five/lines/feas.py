"""feas.py ROWS.npz [regexp of terms to leave out]: how well can weights satisfy the rows? The worst rows left."""
import sys,re,time,numpy as np,roomfind as R
z=np.load(sys.argv[1]); AS,An=z['AS'],z['An']; AD=R.rows(AS,R.G); k=np.array([not(len(sys.argv)>2 and sys.argv[2] and re.fullmatch(sys.argv[2],n)) for n in R.N]); t=time.time(); x,s=R.lp(AD[:,k],An)
print(len(An),'rows',k.sum(),'terms, left %.2f, most %.2f, %.0fs'%(s.sum(),s.max(),time.time()-t))
for i in np.argsort(-s)[:int(sys.argv[3]) if len(sys.argv)>3 else 6]:
    if s[i]>.02: print('%.2f'%s[i],R.K[AS[i][-1]],R.say(AS[i][:R.NV]),'\n       >',R.say(AS[i][R.NV:-1]))
