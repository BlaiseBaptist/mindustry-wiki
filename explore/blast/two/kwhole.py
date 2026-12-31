import random, sys
from mini import *
G={3:12,6:5,7:5}; NEW={3:29,6:13,7:13}; WAY={3:18790450,6:43003328,7:43003328}
P=30; CAP=599; C=CAP+30+88; X2=236000000; Y2=50000000; SL=3
def near(k,d,p): return p+d*WAY[k]>=ONE
class K(Two):
    def __init__(s,w,t,*a):
        super().__init__(t,*a)
        s.g,s.fu=(17895698,ONE) if t=='Float' else (1,30)
        s.a,s.p=w; s.L=2*s.a; s.M=1+s.p   # l/m kiln ticks a tick
        s.e={3:0,6:0,7:0}; s.cr={6:0,7:0}; s.cc=[29,29]; s.Ds=58*s.M; s.k=0; s.q=0; s.Y=0; s.peak=0; s.mm=0; s.early=0; s.seen=set()
    def T(s,k): return s.e[k]+G[k]*(len(s.b[k])-1) if s.b[k] else 0
    def E(s,k): return s.M*(P*(sum(s.x[k])+len(s.b[k]))+sum(s.cc))+s.cr[k]
    def need(s,ok,*w):
        if not ok: raise AssertionError((w,dict(vars(s))))
    def push(s,k,y):
        n=len(s.b[k]); 
        if k==3: s.need(s.T(3)<=17 or 1,'x')
        super().push(k,y); s.e[k]=max(s.e[k],NEW[k]-G[k]*n) if n else NEW[k]
        if k==3: s.Y-=30*s.M; s.k=min(s.k+3,8); s.pushed=1
    def smelter(s,i):
        c,d=s.x[6],s.x[7]
        if s.m[i]>=10: s.blk=True
        if s.warm and s.m[i]<10 and c[i]>=1 and d[i]>=1:
            p=rounded(s.pr[i]+s.g); s.worked[i]=True
            if p<s.fu: s.pr[i]=p; s.need(s.cc[i]>0,'late'); s.cc[i]-=1; s.w+=1
            else:
                c[i]-=1; d[i]-=1; s.pr[i]=p-s.fu; s.made[i]=True
                s.need(s.cc[i]<=1,'cc'); s.early+=s.cc[i]; s.w+=1+s.cc[i]; s.cc[i]=29
                if not s.offer(i): s.m[i]+=1
        if s.fire and s.m[i]>=1 and s.offer(i): s.m[i]-=1
    def N(s): return s.q+5*s.k
def run(seed,ticks):
    rnd=random.Random(seed); p=rnd.randint(0,11); M=1+p; a=rnd.choice([M,M,rnd.randint(1,M)]); r={}
    for k in (6,7):
        q=rnd.choice([1,1,7,50,rnd.randint(1,1000)]); lo,hi=a*q,int(5.5*M*q); lo2=max(lo,1)
        num=min(max(hi,lo),rnd.choice([lo,lo,lo+1,lo+lo//50+1,hi,rnd.randint(lo,max(lo,hi))])); r[k]=(num,15*M*q)
    lumpy=rnd.random()<.5; lv={6:0,7:0}
    t=rnd.choice(['Float','Nominal']); s=K((a,p),t,rnd.choice(['gb','bg']),SLOW,rnd.choice(['gn','ng'])); L=s.L
    if t=='Float' and rnd.random()<.7: s.pr=[rnd.randint(0,17000000),rnd.randint(0,17895000)]
    if rnd.random()<.6:
        if t=='Float': s.pr=[17895670-rnd.randint(1,120),17895670-rnd.randint(1,120)]
        s.m=[rnd.randint(0,10),rnd.randint(0,10)]; s.x={6:[rnd.randint(0,10) for _ in 'ab'],7:[rnd.randint(0,10) for _ in 'ab']}; s.warm=True
        s.k=1; mm=sum(s.m); s.Y=s.M*(C-2*s.N()) if mm else 10**9
        D=min(s.Y+s.M*(58-30*mm),s.M*CAP,s.E(6),s.E(7)); s.Ds=D; s.Y=D-s.M*(58-30*mm)
    s.order=rnd.sample(s.order,len(s.order))
    own={6:0,7:0}
    for tick in range(ticks):
        E0={k:s.E(k) for k in (6,7)}; D0=s.Ds
        for k in (6,7):
            n=len(s.b[k])
            if s.lo[k]>=GAP and 0<n<3: s.e[k]=min(s.e[k],{1:8,2:7}[n])
        rr={}
        for k in (6,7):
            if lumpy:
                # guarantee: owed counts; an item may come early
                num,u=r[k]; own[k]+=num; c=0
                full=s.l[k]>=5
                if own[k]>=u: c=1; own[k]-=u
                elif rnd.random()<.05: c=rnd.randint(1,5); own[k]=0
                rr[k]=(c,1)
                if s.l[k]+0>=5 : pass
            else: rr[k]=r[k]
        if lumpy: pre=dict(s.l)
        s.w=0; s.blk=False; s.seen=set(); gg=s.g
        s.start(rr[6],rr[7])
        s.q=(5-s.clock%5)%5
        if tick>0 or 1:
            # phase: N falls by one
            pass
        s.k_prev=None
        yield_=None
        for k,c in ((6,s.c[0]),(7,s.c[1])):
            s.cr[k]+=L
            for _ in range(c): s.cr[k]=max(0,s.cr[k]-P*s.M)
            s.cr[k]=min(s.cr[k],5*P*s.M)
            if lumpy:
                # level items plus what is owed
                if s.l[k]>=5: own[k]=0
                num,u=r[k]; s.need(s.cr[k]*u<=P*s.M*(s.l[k]*u+own[k]),'credit',k)
            else: s.need(s.cr[k]*r[k][1]<=P*s.M*s.l[k],'credit',k)
        s.Y+=L; s.Ds+=L
        if s.q==4: s.k=max(0,s.k-1)
        def check():
            v=lambda k:int(k in s.seen); w=s.w
            for k in (6,7):
                b=s.b[k]
                for j,q in enumerate(b): s.need(near(k,s.e[k]+G[k]*j,q),'near',k)
                T,d,E=s.T(k),v(k),s.E(k)
                s.need(s.cr[k]+L*(T+d)<=5*P*s.M+8*L or s.M*(CAP+SL*T+SL*d)<=E+s.M*w+14*s.M,'K',k)
                s.need(E0[k]+L<=E+s.M*w or s.M*(CAP+4)<=E+s.M*w,'line',k)
            T,d=s.T(3),v(3); mm=sum(s.m)
            for j,q in enumerate(s.b[3]): s.need(near(3,s.e[3]+G[3]*j,q),'near3')
            s.need(T==0 or T+d<=17+s.N(),'T',T,d)
            s.need(mm==0 or s.Y+2*s.M*s.N()<=s.M*C,'N')
            s.need(s.Ds-s.M*w==s.Y+s.M*(sum(s.cc)-30*mm)-0,'exact')
            s.need(w>=v(0)+v(1) or s.E(6)<CAP*s.M or s.E(7)<CAP*s.M or s.blk or not s.warm,'stall')
        check()
        while s.todo:
            k=s.todo[0]; b0=len(s.b.get(k,[])); e0=s.e.get(k); T1=s.T(k) if k in s.e else 0
            m0=sum(s.m)
            if k<2 and s.fire and s.k==0 and s.m[k]>0: want=True
            else: want=False
            s.pushed=0; s.next(); s.need(k not in s.seen,'twice'); s.seen.add(k)
            if want: s.need(s.pushed,'nopush')
            if k in s.e and b0:
                n=len(s.b[k])
                if n<b0: s.e[k]=max(0,T1-1-G[k]*(n-1)) if n else 0
                else: s.e[k]=max(0,e0-1)
            check()
        s.Ds-=s.M*s.w
        for k in (6,7): s.need(s.Ds<=s.E(k),'L',k)
        s.need(s.Ds<=s.M*CAP,'W')
        s.order=s.done+s.todo; s.warm=True; s.peak=max(s.peak,s.Y/s.M); s.mm=max(s.mm,sum(s.m))
    s.need(not s.lost,'lost'); return s.peak,s.mm,s.early
if __name__=='__main__':
    seed,runs,ticks=map(int,sys.argv[1:4]); bad=0; pk=mx=ea=0
    for i in range(runs):
        try: a,b,c=run(seed*1000003+i,ticks); pk=max(pk,a); mx=max(mx,b); ea+=c
        except AssertionError as e:
            bad+=1
            if bad<=3: print('FAIL',i,str(e)[:900])
    print(runs,'runs',ticks,'ticks',bad,'fail; behind',round(pk),'most waiting',mx,'early',ea)
