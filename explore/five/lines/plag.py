"""plag.py IN.npz OUT.npz TB: only the rows that can matter: the lag p <= min(T, P1) (truelag.py) must reach TB - 120."""
import sys,numpy as np
def pstar(X):
    X=np.asarray(X,float); f=lambda i:X[:,33+i]; C=40*X[:,0:5]-X[:,10:15]; T=C.sum(1)+40*X[:,15]+40*X[:,19]+X[:,20]; i8,T8=X[:,30],X[:,29]; R8=(61*np.where(i8==0,1,2)-1-T8)/11
    p1=920+C[:,2]+2*(C[:,3]+C[:,4])-7*R8+7*(1-f(6))-(1-f(3))-(1-f(4)); return np.minimum(T,p1),T
if __name__=='__main__':
    z=np.load(sys.argv[1]); AS,An=z['AS'],z['An']; TB=float(sys.argv[3]); p,T=pstar(AS[:,:43]); d=np.where((AS[:,33:43]==1).all(1),5,0); ok=p+d>=TB-120; print(len(An),'rows,',ok.sum(),'can matter'); np.savez(sys.argv[2],AS=AS[ok],An=An[ok])
