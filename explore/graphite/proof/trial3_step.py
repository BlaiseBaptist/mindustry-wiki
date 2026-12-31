"""An invariant for the three presses of the 8x2 (trial3.py) that one tick keeps from ANY state that meets it.

d is the work the three owe together, less a free constant B (1100 ticks is enough for the start), so d <= 0.
Bounds on d in ticks, each only where it is named in bounds():
  cap     0
  line    45 (coal around - 24) - what the running crafts have used + 22 + what the supply owes
  line4,  with 4 or 5 coal waiting: the same without the supply, less 3 for each tick until the belt in
  line5   takes its next coal (pull, 7 at most). Not while A and B are full and three coal stand on the belt.
  A       less the ticks until A surely has 2 coal, if it has under 4 (less what is left of its craft)
  C, B    the same for coal through the unloader, if the other one holds more and both hold 4 (6) or more
An idle press makes d grow by 1 at most, and then line, A, B or C keeps it under 0.
Random states with d at its bound, one tick each; with SEED given, runs from the start:

  python3 explore/graphite/proof/trial3_step.py STATES SEED
  python3 explore/graphite/proof/trial3_step.py RUNS TICKS SEED
"""
import random, sys, collections
from trial3 import *
VF=43003328
S=24
def e_of(t):
    q=t.belts[4][0]
    return 13 if not q else max(1,-(-(ONE-q[0])//VF))
def u_of(t): return max(1,-(-(t.wait7-t.timer)//t.unit))
def pull(t):
    q=t.belts[4][0]
    w=0 if not q else max(0,-(-(GAP-q[-1])//VF))
    if len(q)==3: w=max(w,e_of(t))
    return w+1
def full(t): return t.a[0]==10 and t.a[1]==10 and len(t.belts[4][0])==3
def bounds(t):
    """name -> most that d may be, in ticks of work (B = 0)"""
    a,b,c=t.a; n=len(t.belts[4][0]); m=n+t.level; e=e_of(t); r={}
    r['cap']=0
    base=45*(a+b+c+m-S)+sum(t.left)-270+OFF
    if t.level<5: r['line']=base+t.g/K
    if t.level==4 and not full(t): r['line4']=base+48-3*pull(t)
    if t.level>=5 and not full(t): r['line5']=base-3*(pull(t)-1)
    q=0 if t.flip else 1     # flip: next goes to A
    if m>=1 and a<4:
        k=e+13*q+(26 if a%2==0 else 0)
        r['A']=-(k-(t.left[0] if a>=2 else 0))
    u=u_of(t)
    for nm,x,y,fl,i in (('C',c,b,t.flip2,2),('B',b,c,not t.flip2,1)):
        if x<4 and x+y>=TH[x>=2] and y>x:
            j=(1 if fl else 2)+(2 if x%2==0 else 0)
            k=u+5.5*(2*j-1-(t.last==0))
            r[nm]=-(k-(t.left[i] if x>=2 else 0))
    return r
def fine(t):
    'the bare facts of the state'
    if t.g>45*K: return 'g'
    return None
TH=[4,6]; OFF=22
class Free(Trio):
    pass
def rnd(rng):
    t=Trio(rng)
    hi=rng.random()<.5
    pick=lambda: rng.choice([0,1,2,3,rng.randrange(11),10,9,8])
    t.a=[pick() for _ in range(3)]
    t.left=[rng.choice([90,1,2,rng.randrange(1,91)]) if x>=2 else 90 for x in t.a]
    unitp=t.gain
    for i in range(3): t.prog[i]=(90-t.left[i])*t.gain
    t.made=[0,0,rng.randrange(2)]; t.made[1]=rng.randrange(2)
    if t.made[1]: t.belts[3][0]=[ONE-1,HALF+GAP,HALF]; t.belts[3][1]=HALF
    if rng.random() < .5: t.belts[5] = [[ONE - 1, GAP, 0], 0]
    n=rng.randrange(4); ps=[]; p=ONE
    for _ in range(n):
        p=rng.choice([p,rng.randint(0,p)]) if p==ONE else rng.choice([p-GAP,rng.randint(0,max(0,p-GAP))]) if p>=GAP else None
        if p is None: break
        ps.append(p)
    if ps and ps[0]==ONE and t.a[0]<10 and t.a[1]<10 : ps[0]=ONE-rng.randint(1,VF)
    for j in range(1,len(ps)):
        if ps[j]>ps[j-1]-GAP: ps=ps[:j]; break
    t.belts[4]=[ps,min(ps) if ps else ONE]
    can=len(ps)<3 and GAP<=t.belts[4][1]
    t.level=0 if can else rng.randrange(6)
    t.g=0 if t.level>=5 else rng.choice([0,45*K,45*K-3*t.x,rng.randrange(0,45*K+1)])
    t.timer=rng.randrange(t.wait7//t.unit+1)*t.unit
    if t.timer>=t.wait7: t.timer=t.wait7
    t.last=rng.randrange(2); t.clock=rng.randrange(20)
    if fine(t): return rnd(rng)
    t.d=int(min(bounds(t).values())*K)
    t.style=rng.choice(['late','early']); return t
def runs(n,ticks,seed):
    B=1100*K; most=0; near=collections.defaultdict(lambda:-10**9)
    for r in range(n):
        t=Trio(random.Random(seed*10**6+r))
        for _ in range(ticks):
            t.tick(); f=fine(t); assert not f,(f,r,t.time,t.a,t.level,t.g/K,pull(t))
            most=max(most,t.d)
            for k,v in bounds(t).items():
                near[k]=max(near[k],(t.d-B)/K-v); assert t.d-B<=v*K+2,(k,r,t.time,t.a)
    print('runs held',most/K,{k:round(v) for k,v in near.items()})
if __name__=='__main__' and len(sys.argv)>3: runs(int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]))
elif __name__=='__main__':
    B=10**9; bad=collections.Counter(); ex={}; rng=random.Random(int(sys.argv[2])); n=0
    for _ in range(int(sys.argv[1])):
        t=rnd(rng); before=(t.a[:],t.left[:],len(t.belts[4][0]),t.level,e_of(t),t.flip,t.flip2,u_of(t),round(t.g/K),t.made[:],t.last,t.style,t.d/K, min(bounds(t),key=bounds(t).get))
        t.d+=B
        t.tick(); t.d-=B; n+=1
        if fine(t):
            bad[fine(t)]+=1; ex[fine(t)]=(0,before,(t.a[:],t.left[:],len(t.belts[4][0]),t.level,e_of(t),pull(t),t.g/K))
        for k,v in bounds(t).items():
            if t.d>v*K+2: 
                bad[k]+=1; o=t.d/K-v
                if k not in ex or ex[k][0]<o: ex[k]=(o,before,(t.a[:],t.left[:],len(t.belts[4][0]),t.level,e_of(t),t.flip,t.flip2,u_of(t),t.d/K))
    print(n,dict(bad)); 
    for k,v in ex.items(): print(k,v)
