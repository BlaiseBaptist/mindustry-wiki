import see,sys
from c1 import *
def g(p,n,c,w): return {'%s%d<%d'%(p,k,c):w for k in range(1,n+1)}
D={'K':{**SM,'1':K},
 'V':{**{'y'+x:1. for x in 'abcde'},'Q':1.},
 'C2':{**{'y'+x:1. for x in 'abcde'},'Pb':1.,'1':130.},
 'F':{'ya':1.,'yb':1.,'yc':1.,'ye':1.,'~d':1.,'k2':-3.3,'k3':-3.3,'~2':3.3,'~3':3.3,'1':470.},
 'AB':{'ab1<80':3.,**SM,'k1':-2.35,'~1':2.35,'1':720.},
 'AB2':{**g('ab',2,120,1.6),**SM,'k2':-3.6,'~2':3.6,'1':600.},
 'G2':{**g('bcd',2,80,1.5),**SM,'k2':-3.6,'~2':3.6,'1':690.},
 'G3':{**g('cde',2,80,1.5),**SM,'k3':-3.6,'~3':3.6,'1':690.},
 'B3':{**g('bcd',3,120,1.),'Pb':1.,**SM,'~b':0.,'~c':0.,'~d':0.,'1':520.},
 'E3':{**g('cde',3,120,1.),'Pb':1.,**SM,'~e':0.,'~c':0.,'~d':0.,'1':520.},
 'A4':{'ya<120':1.,**g('bcd',3,120,1.),'Pb':1.,'~e':1.,'1':400.},
 'E4':{'yb<120':1.,**g('cde',3,120,1.),'Pb':1.,'~a':1.,'1':400.},
 }
sm=['~'+x for x in 'abcde']; kk=['1','k1','k2','k3','~1','~2','~3']
may={'C2':['1'],'F':['1','k2','k3','~2','~3'],'AB':cuts('ab',2)+cuts('bcd',1)+kk+sm,'AB2':cuts('ab',2)+cuts('bcd',2)+kk+sm,'G2':cuts('bcd',3)+cuts('ab',1)+kk+sm,'G3':cuts('cde',3)+kk+sm,'B3':cuts('bcd',3)+kk+sm,'E3':cuts('cde',3)+kk+sm,'A4':cuts('bcd',3)+cuts('ab',2)+['ya<%d'%c for c in(40,80,120)]+kk+sm,'E4':cuts('cde',3)+['yb<%d'%c for c in(40,80,120)]+kk+sm}
if __name__=='__main__':
    fit3.CAP[0]=K; secs=float(sys.argv[1]); out=sys.argv[2]; reg=float(sys.argv[3]); import numpy as np; np.random.seed(int(sys.argv[4])); np_=int(sys.argv[5])
    if os.path.exists(out): D=pickle.load(open(out,'rb'))
    with Pool(np_) as p:
        if secs:
            z=fit3.Fit(D,may,reg=reg,box={k:(-6,0) for k in('k1','k2','k3')}); z.first=.5; ok=z.run(secs,p,tries=300,steps=250,cap=120); z.show(.02); D={k:{f:float(v) for f,v in zip(F.NAMES,a) if abs(v)>1e-9} for k,a in zip(z.names,z.A)}; pickle.dump(D,open(out,'wb'))
        see.see(D,[],p,show=8)
