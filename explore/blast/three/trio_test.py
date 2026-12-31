#!/usr/bin/env python3
"""The short machine of model/BlastTrio.bend in Python, and the invariant of its proof on random runs: any lumps that keep
the guarantee, any start that the invariant allows, both timings, random update orders. Usage: trio_test.py SEED RUNS TICKS"""
import os, random, sys
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','two'))
from mini import ONE, GAP, MID, SIDE, SLOW, FAST, rounded, above, lead, follow, roll
P=80; CAP=2478; LOW=2077; WS=18790450; WF=43003328
CFG=dict(cap=CAP,slack=14,sl=5)
class Trio:
    def __init__(s,timing,rnd):
        s.g,s.fu=(13421773,1<<30) if timing=='Float' else (1,80); s.t=timing
        s.x={8:[0]*3,9:[0]*3}; s.f={8:False,9:False}; s.m=[0]*3; s.p=[0]*3
        s.b={k:[] for k in (3,4,8,9)}; s.lo={k:ONE for k in s.b}; s.n={k:0 for k in (3,4,8,9,10,11)}
        s.v={3:SLOW,4:FAST,8:FAST,9:FAST}; s.lv={8:0,9:0}; s.clock=0; s.warm=False; s.order=[0,1,2,3,4,8,9,10,11,12,13]
    def push(s,k,y):
        s.b[k].append(y)
        if s.n[k]==60: s.todo.append(k)
        s.n[k]=0; s.pushed(k,y)
    def gate(s,k):
        x=s.x[k]; r=[v<10 for v in x]; f=s.f[k]
        def lo():
            return 0 if r[0] else 1 if r[1] else None
        if k==8:
            ok=r[0] or r[1]
            if r[2] and ok: i=2 if not f else lo(); s.f[k]=not f
            else: i=2 if r[2] else lo()
        else:
            if r[1]: i=1
            elif r[0] and r[2]: i=0 if not f else 2; s.f[k]=not f
            else: i=0 if r[0] else 2 if r[2] else None
        if i is None: return False
        x[i]+=1; return True
    def out(s,i):
        k,y,side=[(3,0,0),(4,MID,1),(4,0,0)][i]
        if len(s.b[k])<3 and (s.lo[k]>SIDE if side else s.lo[k]>=GAP): s.push(k,y); return True
        return False
    def kiln(s,i):
        a,d=s.x[8],s.x[9]; w=0; s.r=0
        if s.warm and s.m[i]<10 and a[i]>=1 and d[i]>=1:
            p=rounded(s.p[i]+s.g)
            if p<s.fu: s.p[i]=p; w=1
            else: a[i]-=1; d[i]-=1; s.p[i]=p-s.fu; w=2; s.crafted(i); s.m[i]+=0 if s.out(i) else 1
        if s.fire and s.m[i]>=1 and s.out(i): s.m[i]-=1
        return w
    def crafted(s,i): pass
    def pushed(s,k,y): pass
    def visit(s,k):
        if k<3: s.kiln(k); return False
        if k>11: return False
        if k>9 or not s.b[k]:
            if k<10: s.lo[k]=ONE
            s.n[k]=min(60,s.n[k]+1); return s.n[k]==60
        s.b[k],o=roll(s.b[k],s.v[k],(lambda: True) if k<5 else (lambda: s.gate(k)))
        s.lo[k]=min(s.b[k],default=ONE); s.n[k]=0
        if k<5: s.sold+=o
        return False
    def feed(s,k,num):
        lv=s.lv[k]+num; c=0
        for _ in range(6):
            if lv>=1 and s.lo[k]>=GAP and len(s.b[k])<3: s.push(k,0); lv-=1; c+=1
        s.lv[k]=min(lv,5); return c
class Proof(Trio):
    """With the proof's own numbers: cc ticks to a craft's end at most, wait[k] fire ticks that may pass in vain, tt ticks
    until the last item is at the end, credit, w work done in the tick."""
    def __init__(s,l,m,t,rnd):
        super().__init__(t,rnd); s.L,s.M=l,m; s.cc=[79]*3; s.k={3:0,4:0}; s.tt={k:0 for k in s.b}; s.cr={8:0,9:0}; s.D=0
        s.e={8:0,9:0}; s.w=0; s.over=0; s.top=[0,0,0,0]
    def ok(s,c,*w):
        if not c: raise AssertionError((w,dict(vars(s))))
    J={3:3,4:2}; OPEN={3:17,4:3}; NEW={3:29,4:12,8:13,9:13}; G={3:12,4:5,8:5,9:5}
    def pushed(s,k,y):
        s.tt[k]=max(s.NEW[k],s.tt[k]+s.G[k]) if len(s.b[k])>1 else s.NEW[k]
        if k<5: s.k[k]+=s.J[k]
    def crafted(s,i): s.ok(s.cc[i]==0,'cc'); s.wk=1; s.cc[i]=80
    def kiln(s,i):
        k=3 if i==0 else 4; old=s.m[i]; s.wk=1; w=super().kiln(i)
        if w: s.over+=int(w==1 and s.cc[i]==0); s.cc[i]=max(s.cc[i]-1,0); s.w+=s.wk if w==2 else 1
        if w==2: s.r_+=1
        s.vis[i]=1
        if s.fire: s.ok(s.m[i]==0 or s.k[k]>=1,'due',i)
        if not w: s.idle=min(s.idle,max(s.E(8)-s.cr[8]<=777*s.M and 0, 0)) if False else s.idle; s.lack.append((i,s.warm,s.x[8][i],s.x[9][i]))
    def E(s,k): return s.M*(P*(sum(s.x[k])+len(s.b[k]))+sum(s.cc)-0)+s.cr[k]
    def check(s):
        F=lambda k: s.q+5*s.k[k]
        for k in (3,4):
            s.ok(s.tt[k]+s.seen[k]<=s.OPEN[k]+F(k),'reach',k)
            for j,p in enumerate(s.b[k]):
                e=s.tt[k]-s.G[k]*(len(s.b[k])-1-j)
                s.ok(p+max(e,0)*(WS if k==3 else WF)>=(ONE if k==3 else 12*WF),'near',k,j,e,p)
            if s.tt[k]<=s.OPEN[k]: s.ok(s.lo[k]>=GAP and (k==3 or s.lo[k]>SIDE or not s.seen[k] and 0) and len(s.b[k])<3 or s.fresh[k],'open',k)
        X=[s.cc[i]+s.vis[i] for i in range(3)]
        Ka=s.k[3]+3*s.m[0]; Kb=s.k[4]+2*(s.m[1]+s.m[2]); Pa=s.q+5*Ka; Pb=s.q+5*Kb
        s.ok(Ka==0 or Pa+10<=X[0],'A',Pa,X)
        s.ok(Kb==0 or Pb+15<=max(X[1:]) or Pb+5<=min(X[1:]),'BC',Pb,X)
        for k in (8,9):
            T,d=s.tt[k],s.seen[k]; E=s.E(k)+s.M*s.w
            s.ok(s.cr[k]+s.L*(T+d)<=5*P*s.M+8*s.L or s.M*(CFG['cap']+CFG['sl']*(T+d))<=E+CFG['slack']*s.M,'K',k,T,d)
            s.ok(s.E0[k]+s.L<=E or s.M*(CAP+6)<=E,'line',k)
        v=sum(s.vis)
        s.ok(v<=s.w or not s.warm or any(s.E(k)<=s.M*LOW+s.cr[k] for k in (8,9)) or s.lowed,'work')
        if any(s.E(k)<=s.M*LOW+s.cr[k] for k in (8,9)): s.lowed=True
        s.top[0]=max(s.top[0],s.m[0]); s.top[1]=max(s.top[1],s.m[1]+s.m[2]); s.top[2]=max(s.top[2],s.k[4]); s.top[3]=max(s.top[3],s.D/s.M)
    def tick(s,n1,n2,credit):
        s.E0={k:s.E(k) for k in (8,9)}; s.clock=0 if s.clock>=19 else s.clock+1; s.fire=s.clock%5==0
        s.todo=list(s.order); s.done=[]; s.sold=0; s.w=0; s.r_=0; s.lack=[]; s.idle=0
        s.seen={k:0 for k in s.b}; s.vis=[0]*3; s.lowed=False; s.fresh={3:0,4:0}
        s.q=(5-s.clock%5)%5
        # an open entrance: the last item is no further than this
        for k in (8,9):
            n=len(s.b[k])
            if s.lo[k]>=GAP and 0<n<3: s.tt[k]=min(s.tt[k],8+0*(n-1))
        c={8:s.feed(8,n1),9:s.feed(9,n2)}
        for k in (8,9):
            s.cr[k]+=s.L
            for _ in range(c[k]): s.cr[k]=max(0,s.cr[k]-P*s.M)
            s.cr[k]=min(s.cr[k],5*P*s.M); credit(k)
        s.D+=s.L; s.check(); fuel=56
        while s.todo:
            s.ok(fuel,'fuel'); fuel-=1; k=s.todo.pop(0); b0=len(s.b.get(k,[])); s.fresh={3:0,4:0}
            sl=s.visit(k)
            if k in s.b:
                s.ok(not s.seen[k],'twice'); s.seen[k]=int(not sl); n=len(s.b[k])
                if n==0: s.tt[k]=0
                elif k<5: s.tt[k]=max(s.tt[k]-1,0)
                else:
                    if n<b0 or s.b[k][0]<ONE or 1: s.tt[k]=max(s.tt[k]-1,s.G[k]*(n-1))
            if sl:
                if s.todo: s.todo.insert(0,s.todo.pop())
            else: s.done.append(k)
            if k in (3,4): pass
            s.fresh={3:k!=3 and s.b[3][-1:]==[0],4:k!=4 and (0 in s.b[4] or MID in s.b[4])}
            s.check()
        s.D-=s.M*s.w
        for k in (8,9): s.ok(s.D<=s.E(k),'ledger',k)
        s.ok(s.D<=CAP*s.M,'debt')
        for k in (3,4):
            if s.q==0: s.k[k]=max(0,s.k[k]-1)
        s.order=s.done; s.warm=True
def run(seed,ticks,start=True):
    rnd=random.Random(seed); m=rnd.randint(1,12); l=rnd.choice([3*m,3*m,rnd.randint(1,3*m)]); t=rnd.choice(['Float','Nominal'])
    s=Proof(l,m,t,rnd); g={}; own={8:0,9:0}
    for k in (8,9):   # n / d items a tick are guaranteed, worth at least l
        d=rnd.choice([1,7,50,rnd.randint(1,1000)])*P*m; lo=l*(d//(P*m)); g[k]=(min(d,rnd.choice([lo,lo,lo+1,lo+lo//50+1,d,rnd.randint(lo,d)])),d)
    if start and rnd.random()<.7:
        s.x={k:[rnd.randint(0,10) for _ in range(3)] for k in (8,9)}; s.warm=True; s.clock=rnd.randint(0,19)
        s.p=[rnd.randint(0,99) if t=='Float' and rnd.random()<.7 else 0 for _ in range(3)]
        if rnd.random()<.5: c=rnd.randint(1,78); s.p=[c if t=='Nominal' else c*13421773]*3; s.cc=[79-c]*3
        elif t=='Nominal' or 1:
            c=[rnd.randint(0,78) for _ in range(3)]; s.p=[v if t=='Nominal' else v*13421773 for v in c]; s.cc=[79-v for v in c]
        s.D=min(CAP*m,s.E(8),s.E(9))
    s.order=rnd.sample(s.order,len(s.order)); early=rnd.choice([0,.05,.3])
    for _ in range(ticks):
        n={}
        for k in (8,9):
            own[k]+=g[k][0]; n[k]=0
            if own[k]>=g[k][1]: n[k]=1; own[k]-=g[k][1]
            elif rnd.random()<early: n[k]=1; own[k]=0
        def credit(k):
            if s.lv[k]>=5: own[k]=0
            s.ok(s.cr[k]*g[k][1]<=P*m*(s.lv[k]*g[k][1]+own[k]),'credit',k)
        s.tick(n[8],n[9],credit)
    return s.top
if __name__=='__main__':
    seed,runs,ticks=map(int,sys.argv[1:4]); bad={}; top=[0]*4
    for i in range(runs):
        try: top=[max(a,b) for a,b in zip(top,run(seed*1000003+i,ticks))]
        except AssertionError as e:
            w=e.args[0]; key=str(w[0][:2]); bad[key]=bad.get(key,0)+1
            if bad[key]==1:
                v=w[1]; print('FAIL',i,w[0],{k:v[k] for k in ('x','m','cc','k','tt','q','seen','vis','b','lo','cr','L','M','clock','w')})
    print(runs,'runs',ticks,'ticks',bad,'most waiting',top)
