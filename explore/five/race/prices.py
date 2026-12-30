#!/usr/bin/env python3
# prices.py K KB KW: the race at unloader U with the whole coal line. A state: coal holes of A, C, D (up to K), of B and E
# together (up to KB), U's last item and which of A, C, D it used last. Between two moves of U (60/11 ticks) the
# adversary crafts and brings coal as it likes. It must bring 5 coal in 40 ticks, except for a move in which the line is
# full (KW coals wait at the gate). A waiting coal goes to a hole at A, or else at B or E, before U moves again. Prices: a craft of C or D 2 sand + p, of A q, of B or E t, a coal r, a move by the rates.
# Looks for prices without a losing cycle (linear programming over the cycles found), then prints them.
import sys
from collections import deque
import numpy as np
from scipy.optimize import linprog
K,KB,KW=map(int,sys.argv[1:4])
N='ACD'
# edge vector: moves, sand, crafts of CD, of A, of BE, coal, moves forgiven, deep (holes beyond K paid as moves)
def edges(s):
    h,(b,w),l,o=s; out=[]
    z=lambda **k:tuple(k.get(x,0) for x in('m','s','cd','a','be','c','f'))
    for i in range(3):
        if h[i]<K:
            g=list(h);g[i]+=1; out.append(('craft'+N[i],(tuple(g),(b,w),l,o),z(cd=int(i>0),a=int(i==0))))
    if b<KB: out.append(('craftBE',(h,(b+1,w),l,o),z(be=1)))
    if w<KW: out.append(('coal',(h,(b,w+1),l,o),z(c=1)))
    if w and h[0]: out.append(('gate>A',((h[0]-1,h[1],h[2]),(b,w-1),l,o),z()))
    elif w and b: out.append(('gate>BE',(h,(b-1,w-1),l,o),z()))
    if w and (h[0] or b): return out
    jam=w==KW; b=(b,w)
    def turn(n,t,sand):
        out.append((n,t,z(m=1,s=sand)))
        if jam: out.append((n+' (full)',t,z(m=1,s=sand,f=1)))
    if l==1 and any(h):
        r=sorted(o,key=lambda i:(100 if h[i]==0 else 20-h[i])); t,f=r[0],r[2]
        if h[t]!=h[f]:
            g=list(h);g[t]-=1;g[f]+=1; turn('coal %s>%s'%(N[f],N[t]),(tuple(g),b,0,(3-t-f,t,f)),0)
        else: out.append(('coal none',(h,b,0,tuple(r)),z()))
    else:
        for k in (1,2): turn('sand>'+N[k],(h,b,1,(3-k,k,0)),1)
    return out
s0=((0,0,0),(0,0),0,(0,1,2)); E={}; q=deque([s0]); seen={s0}
while q:
    s=q.popleft(); E[s]=edges(s)
    for _,t,_ in E[s]:
        if t not in seen: seen.add(t);q.append(t)
S=list(E); ix={s:i for i,s in enumerate(S)}
src=np.array([ix[s] for s in S for _ in E[s]]); dst=np.array([ix[t] for s in S for _,t,_ in E[s]]); vec=np.array([v for s in S for _,_,v in E[s]],float); nam=[n for s in S for n,_,_ in E[s]]
print(len(S),'states',len(src),'edges')
# weight = x . M . vec: prices x=(p,q,t,r), sand 22
def lin(v): # coefficients of p,q,t,r and constant
    m,s,cd,a,be,c,f=v
    return np.array([cd-6*m/22, a-3*m/22, be-6*m/22, -c+15*(m-f)/22]), 22*s-44*6*m/22+0*cd
# a craft of C or D costs 2 sand (44) in the demand, p more in price: demand 2 sand a craft: weight cd*(44+p) - 44*cd = p*cd; time pays (44+p)*6/22
C=np.array([lin(v)[0] for v in vec]); c0=np.array([lin(v)[1] for v in vec])
cuts=[]
for rnd in range(400):
    # maximise margin per unit
    if cuts:
        A=np.array([[-x for x in l]+[n] for l,c,n in cuts]); b=np.array([c for l,c,n in cuts])
        res=linprog([0.001,0.001,0.001,0.001,-1],A_ub=A,b_ub=b,bounds=[(0,200)]*4+[(None,0.2)])
        x=res.x[:4]; mar=res.x[4]
        if mar<-1e-7: print('no prices, margin',mar,'at',x); break
    else: x=np.zeros(4)
    w=C@x+c0; V=np.zeros(len(S)); par=np.full(len(S),-1); cyc=None
    for it in range(4000):
        cand=w+V[dst]; best=np.full(len(S),np.inf); np.minimum.at(best,src,cand)
        up=best<V-1e-7
        if not up.any(): break
        isb=np.abs(cand-best[src])<1e-12
        e=np.nonzero(isb&up[src])[0]; par[src[e]]=e; V=np.minimum(V,best)
        if it%8==7:
            col=np.zeros(len(S),int)
            for i in range(len(S)):
                y=i
                while col[y]==0 and par[y]>=0: col[y]=i+1; y=dst[par[y]]
                if par[y]>=0 and col[y]==i+1: cyc=y;break
            if cyc is not None: break
    if cyc is None:
        print('HOLDS: p %.3f q %.3f t %.3f r %.3f, potential up to %.1f (22 a sand)'%(*x,-V.min())); break
    v=np.zeros(7);names=[];y=cyc
    while True:
        e=par[y]; v+=vec[e]; names.append(nam[e]); y=dst[e]
        if y==cyc: break
    l,c=lin(v); cuts.append((l,c,max(1,v[0])))
    if '-v' in sys.argv: print(np.round(x,2),v.astype(int),names)
else: print('undecided',x)
if '-v' in sys.argv or cuts and mar<0: 
    for l,c,n in cuts[-3:]: print(l,c)
