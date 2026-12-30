"""Random runs of a two-level tree of phase ends: the outside link X sends to the root end P, which hands to its smelters
and to the link L, which sends to the end Q with its own smelters. Any update order, any neighbour with room may get
an item. Measures the plan in INVARIANT.md. usage: tree.py ROOT CHILD SEED SECONDS (smelters at the root, at the child)"""
import random,sys,time
from fractions import Fraction
A,C,seed,sec=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),float(sys.argv[4]); K=A+C; rng=random.Random(seed)
W=(40,20); NEED=(1,2); F=[w*(10*K+40) for w in W]
low=[10**9]*2; stall=[-10**9]*2; ub=[[-10**9]*2 for _ in range(6)]; slack=[0,40,80,120,160,200]; V=[-10**9]*2; worst=0; ticks=0
def run(T):
    global worst,ticks
    n=[[rng.randint(5,10) for _ in range(K)] for _ in W] if rng.random()<.5 else [[0]*K for _ in W]; r=[rng.choice([39,rng.randint(0,39)]) for _ in range(K)]
    if rng.random()<.5: r=[max(0,min(39,rng.choice([0,39])+rng.randint(-3,3)))]*K
    b=[[rng.choice([0,10])]*4 for _ in W]; beat=rng.randint(0,1); own=[Fraction(0)]*2; lag=0; victim=rng.randrange(K); spite=rng.choice([0,.5,1,1]); jumble=rng.random()<.5
    base=[('s',i) for i in range(K)]+[(k,o) for k in 'xplq' for o in (0,1)]; rng.shuffle(base); mode=[0,0]; left=[0,0]
    def give(o,i0,i1,extra):
        c=[i for i in range(i0,i1) if n[o][i]<10]
        if extra and b[o][2]<10: c.append(-1)
        if not c: return False
        if rng.random()<spite: c=[i for i in c if i!=victim] or c
        i=rng.choice(c)
        if i<0: b[o][2]+=1
        else: n[o][i]+=1
        return True
    for t in range(T):
        if rng.random()<.003: victim=rng.randrange(K)
        beat^=1; did=0
        for o in (0,1):
            if left[o]<=0: left[o]=rng.randint(1,80); mode[o]=rng.choice([0,0,1])
            left[o]-=1; own[o]+=Fraction(K,W[o]); want=1 if own[o]>=1 or (mode[o] and rng.random()<.7) else 0
            # own: guaranteed items not yet taken in; more than 5 can't wait outside and are lost
            for _ in range(want+int(max(own[o]-1,0))):
                if b[o][0]<10: b[o][0]+=1; own[o]=max(own[o]-1,Fraction(0))
            if own[o]>5: own[o]=Fraction(5); low[o]=min(low[o],W[o]*(sum(n[o])+sum(b[o]))+sum(r)-F[o])
        if jumble: rng.shuffle(base)
        for k,i in base:
            if k=='s':
                if n[0][i]>=1 and n[1][i]>=2:
                    did+=1
                    if r[i]: r[i]-=1
                    else: r[i]=39; n[0][i]-=1; n[1][i]-=2
                else:
                    for o in (0,1):
                        if n[o][i]<NEED[o]: stall[o]=max(stall[o],W[o]*(sum(n[o])+sum(b[o]))+sum(r)-F[o])
            elif k=='x':
                if beat and b[i][0] and b[i][1]<10: b[i][0]-=1; b[i][1]+=1
            elif k=='p':
                if b[i][1] and give(i,0,A,True): b[i][1]-=1
            elif k=='l':
                if beat and b[i][2] and b[i][3]<10: b[i][2]-=1; b[i][3]+=1
            elif b[i][3] and give(i,A,K,False): b[i][3]-=1
        lag+=K-did; worst=max(worst,lag); ticks+=1
        T1=20*(sum(n[1])+sum(b[1]))+sum(r)-F[1]
        U=[20*(10*A-sum(n[1][:A])+10-b[1][2])-sum(r[:A]), 20*(10*C-sum(n[1][A:]))-sum(r[A:])]
        TT=T1-20*b[1][0]+200   # without the outside link; full is again 0
        U[0]=U[0]-12*(10-b[1][2])
        if t>300:
            for g,out in ((0,C),(1,A)):
                if U[g]>8+8*(g==0): V[g]=max(V[g],U[g]+TT-(39*out-200))
        for j,s in enumerate(slack):
            if T1>=-s:
                for g in (0,1): ub[j][g]=max(ub[j][g],U[g])
t0=time.time()
while time.time()-t0<sec: run(rng.choice([400,3000]))
print(f'{A}+{C} seed {seed}: {ticks} ticks, worst lag {worst}; T-F at a refusal: coal >= {low[0]}, sand >= {low[1]}; at a stall: coal <= {stall[0]}, sand <= {stall[1]}')
print('  most U(root), U(child) while T >= F-s:',', '.join(f's={s}: {u}' for s,u in zip(slack,ub)),' stall needs U >=',180-39*A,180-39*C)
print('  second fact: the sum passes 39*outside-200 by at most',V)
