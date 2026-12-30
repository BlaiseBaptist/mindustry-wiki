import setof,feats as F,numpy as np
D,G=setof.load('coal.json'); A=setof.mat(D); G=setof.mat({i:g for i,g in enumerate(G)}); q={k:i for i,k in enumerate(F.m.VARS)}
def mk(todo,**k):
    x=np.zeros(F.V,np.int32)
    for f in F.m.FLAG: x[q[f]]=f[1:] not in todo.split()
    for a,v in k.items(): x[q[a]]=v
    return x
def show(x):
    f=F.feat(x); b=(A@f).min(); print(F.say(x)); print('  before',dict(zip(D,(A@f).round(1).tolist())),'facts',(G@f).round(1))
    for o in F.succs(x):
        g=F.feat(o[:F.V]); d=b+o[-1]-(A@g).min()
        if o[-1]==0 and 1<=o[-2]<=5: print('  ',F.KINDS[o[-2]],'stands still: break %.2f'%d,'after',dict(zip(D,(A@g).round(1).tolist())),'facts',(G@g).round(1))
show(mk('h',cl=10,ch=0,ca=10,cr=4,ce=8,sh=10,sl=10,sa=10,sr=10,se=10,n=3,e1=1,e2=6,e3=11,wc=5,b=1,u=1,T6=60,i6=2,T8=60,i8=0,v=1,L=1340))
show(mk('r',cl=10,ch=10,ca=6,cr=0,ce=10,sh=10,sl=10,sa=10,sr=10,se=10,n=0,wc=5,T6=60,T8=60,v=1,L=1340))
