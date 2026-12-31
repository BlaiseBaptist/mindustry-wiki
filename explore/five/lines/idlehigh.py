"""idlehigh.py SET.json TC [Y]: a smelter with 2 sand stands still for coal while T (all coal in steps) is more than TC: how far below K-120 can each line be?
Y: with the wait fact still to be shown (2 or more coal wait only when the belt is full, l h >= 9). states(): the worst states, for the LP."""
import sys,cert,feats as F,model as m,random
from z3 import *
from multiprocessing import Pool
def tot(s): return Sum([40*s['c'+x]-s['p'+x] for x in m.X])+40*s['n']+40*s['wc']+s['dc']
def q(a):
    f,Tc,Y,x,k,N,seed=a; L,FA,_=cert.load(f); K=int(L['K']['1']); s=m.st(''); T=dict(F.terms(s)); S=SolverFor('QF_LIA'); S.set('timeout',8000); S.add(m.rng(s),s['f'+x]==0,s['c'+x]==0,s['s'+x]>=2,tot(s)>Tc)
    if Y: S.add(Implies(s['wc']>=2,And(s['n']==3,s['cl']>=9,s['ch']>=9)))
    for d in FA.values(): S.add(cert.linear(d,T)[0]>=0)
    e,c=cert.linear(L[k],T); g=c*(K-120)-e; out=[]; r=random.Random(seed)
    S.push(); S.add(g>0); R=S.check()
    if R!=sat: return x,k,str(R),0,out
    def take(): M=S.model(); out.append([M.eval(s[v],model_completion=True).as_long() for v in m.VARS]); return M.eval(g).as_long()
    lo=take(); S.pop(); hi=900*c
    while hi-lo>c:
        mid=(lo+hi)//2; S.push(); S.add(g>=mid)
        if S.check()==sat: lo=take()
        else: hi=mid
        S.pop()
    top=out[-1]
    for _ in range(N):
        S.push(); S.add(g>=max(1,int(lo*r.random())))
        for v in r.sample([v for v in m.VARS if v!='L'],4): i=m.VARS.index(v); y=r.choice(out)[i]; S.add(r.choice([s[v]!=y,s[v]>y,s[v]<y]))
        if S.check()==sat: take()
        S.pop()
    return x,k,'sat',lo/c,[top]+out
if __name__=='__main__':
    f,Tc=sys.argv[1],int(sys.argv[2]); Y=len(sys.argv)>3; L=cert.load(f)[0]
    with Pool(4) as p: R=p.map(q,[(f,Tc,Y,x,k,0,0) for x in 'lhare' for k in L if k!='K'],chunksize=1)
    for x in 'lhare': print(x,' '.join('%s:%.0f'%(k,w) if r!='unknown' else k+':?' for a,k,r,w,o in R if a==x))
    for k in L:
        z=[r for r in R if r[1]==k and r[4]]
        if z: z=max(z,key=lambda r:r[3]); print(k,z[0],'%.0f'%z[3],F.say(z[4][0]))
