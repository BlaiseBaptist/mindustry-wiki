"""purge.py IN.npz OUT.npz: only the rows whose states are in range."""
import numpy as np,sys
z=np.load(sys.argv[1]); AS,An=z['AS'],z['An']; hi=np.array([10]*10+[39]*5+[3]+[23]*3+[5,39,10,10,1,1,5,19,60,2,60,2,1,10**6]+[1]*10); lo=np.zeros(43); lo[32]=-10**6
ok=np.ones(len(AS),bool)
for a in (0,43): X=AS[:,a:a+43]; ok&=((X>=lo)&(X<=hi)).all(1)
print(len(AS),'rows,',ok.sum(),'good'); np.savez(sys.argv[2],AS=AS[ok],An=An[ok])
