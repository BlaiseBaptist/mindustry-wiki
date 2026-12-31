"""waitfact.py '[{..},..]' [v]: facts c + sum k q >= 0 on how much coal waits: q in w (waiting + debt), late, X (coal of h r e), L A H R E (as after this tick's work), v6 v8 (ticks to the sure coal turn), belt, Lf (min(L,360)). Kept by each event, with the facts of FACTS?"""
import sys,json,os,model as m,feats as F,cert,roomz3 as Z
from z3 import *
from multiprocessing import Pool
def val(d,s):
    f=lambda k:s['f'+k]; y={x:40*s['c'+x]-s['p'+x]-1+f(x) for x in m.X}
    q={'w':40*s['wc']+s['dc'],'late':m.late(s)-1+f('k'),'X':y['h']+y['r']+y['e'],'L':y['l'],'A':y['a'],'H':y['h'],'R':y['r'],'E':y['e'],'belt':40*s['n'],'1':1,'v':s['v'],'A9':If(s['ca']>=9,1,0),'L9':If(s['cl']>=9,1,0),'L10':If(s['cl']==10,1,0),'A10':If(s['ca']==10,1,0),'n3':If(s['n']==3,1,0),'n0':If(s['n']==0,1,0)}
    v6=61*If(s['i6']==0,1,If(s['i6']==2,2,3))-1-s['T6']-11*(1-f('6')); v8=61*If(s['i8']==0,1,2)-1-s['T8']-11*(1-f('8'))
    for c in (300,340,360,380,400): q['L<%d'%c]=If(y['l']<c,y['l'],c); q['A<%d'%c]=If(y['a']<c,y['a'],c)
    for c in (200,240,300,340,400,500): q['X<%d'%c]=If(q['X']<c,q['X'],c); q['XL<%d'%c]=If(q['X']+y['l']-360<c,q['X']+y['l']-360,c)
    q['Xp']=Sum([If(y[x]>0,y[x],0) for x in 'hre']); q['Lp']=If(y['l']>0,y['l'],0); q['Ap']=If(y['a']>0,y['a'],0); q['hrp']=q['Xp']-If(y['e']>0,y['e'],0)
    pos=lambda x:If(x>0,x,0); T2=If(s['i6']==1,2,1)*61-1-s['T6']-11*(1-f('6')); st6=If(s['i6']==2,61,If(s['i6']==0,0,61))
    for k in (240,280,320,360,400,440):
        q['XL>%d'%k]=pos(q['X']+y['l']-k); q['XLB>%d'%k]=pos(q['X']+y['l']+q['belt']-k); q['XLg>%d'%k]=pos(11*(q['X']+y['l']-k)+4*v6)
    e=0
    for k,v in d.items(): e=e+(int(round(v*100))*v6 if k=='v6' else int(round(v*100))*v8 if k=='v8' else int(round(v*100))*q[k] if k[:3]=='XLg' else 11*int(round(v*100))*q[k])
    return e
def query(a):
    D,i,ev,lam=a; s,t=m.st(''),m.st("'"); S=SolverFor('QF_LIA'); S.set('timeout',25000); T=dict(F.terms(s)); S.add(m.rng(s),m.events(s,t,lam)[ev])
    for g in json.load(open(Z.FACTS))['facts'].values(): S.add(cert.linear(g,T)[0]>=0)
    x,y=val(D[i],s),val(D[i],t); [S.add(val(d,s)>=0) for d in D]; S.add(y<0); r=S.check()
    if r!=sat: return ev,str(r),0,''
    lo=S.model().eval(-y).as_long(); M=S.model(); hi=400*1100
    while hi-lo>1100:
        mid=(lo+hi)//2; S.push(); S.add(-y>=mid)
        if S.check()==sat: M=S.model(); lo=max(mid,M.eval(-y).as_long())
        else: hi=mid
        S.pop()
    return ev,'sat',lo/1100,'%.0f > %.0f '%(M.eval(x).as_long()/1100,M.eval(y).as_long()/1100)+F.say([M.eval(s[k],model_completion=True).as_long() for k in m.VARS])
if __name__=='__main__':
    ev=[e for e in m.events(m.st(''),m.st("'")) if e not in 'PO']
    with Pool(4) as p:
        for D in eval(sys.argv[1]):
            D=[{'w':-1,'late':-6,**D[0]},{'w':-1,**D[1]}] if len(D)>1 else D
            for d in D: print('  ',d)
            R=[(*r,i) for i in range(len(D)) for r in p.map(query,[(D,i,e,5) for e in ev],chunksize=1) if r[1]!='unsat']; print('KEPT' if not R else ' '.join('%s/%d:%.0f%s'%(r[0],r[4],r[2],'?' if r[1]!='sat' else '') for r in R),flush=True)
            if len(sys.argv)>2: [print('      ',r[0],r[4],r[3]) for r in R]
