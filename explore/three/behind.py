#!/usr/bin/env python3
"""Tests the lines that keep the belt c open to R (print FiveBelt.five()): a model of the belt after Blocks.bend/Drift.bend,
E and R at work or idle by chance, and any order of E, R and the belt in every tick."""
import random,sys,time
ONE=536870912;S=18790482;G=214748368;SG=375809632;MID=268435456
def rnd(x): return (x+16)//32*32 if x>=1<<28 else x     # f32 rounding, near enough
def lead(p): return min(rnd(p+S),ONE)
def follow(q,a): return min(rnd(q+min(max(max(a-G,0)-q,0),S)),ONE)
def visit(pos,due):
    pos=list(pos);due=[max(d-1,0) for d in due]
    out=[]
    i=0
    while i<len(pos):
        p=lead(pos[i])
        if p>=ONE: i+=1;due=due[1:];continue      # the outlet takes it
        out.append(p)
        for q in pos[i+1:]: out.append(follow(q,out[-1]))
        break
    return out,due
def added(due,j): return due+[j if not due else max(j,due[-1]+12)]
def lines(s):
    """The invariant; None if it holds, else which line fails."""
    pos,low,due,m,l,k,v,w,tl,phi=s; low_=min(pos) if pos else ONE; K=k+w+tl; rear=due[-1] if due else 0; many=len(pos)
    if any(p>SG for p in pos[1:]): return 'tops'
    opn=many<=2 and low>=G and all(p>=MID-2048+32*0 for p in pos)
    back=rear<=17 or rear+1<=17+K
    if not(opn or back): return 'open or back'
    if low==low_: return None
    quiet=(tl==1 and v==1) or (m==0 and l>=1)
    keep=rear+12<=16+k+w and (m==0 or (m<=1 and l>=2))
    if quiet or keep: return None
    return 'stale'
def run(seed,ticks):
    r=random.Random(seed); pos=[];due=[];low=ONE;m=0;l=r.randrange(40);k=r.randrange(40);phi=r.randrange(5);bad={};pe=r.choice([0,0,.02,.3]);pr=r.choice([0,0,.02,.3])
    for t in range(ticks):
        fire=phi==0
        phi=4 if fire else phi-1
        v=w=0;tl=1
        o=[0,1,2]; r.shuffle(o)
        for x in o:
            if x==0:
                def push():
                    nonlocal pos,due
                    if low>SG and len(pos)<3: pos=pos+[MID];due=added(due,15);return True
                    return False
                if r.random()>=pe:
                    if l==0:
                        l=39
                        if not push(): m+=1
                    else: l-=1
                if fire and m and push(): m-=1
                v=1
            elif x==1:
                if r.random()>=pr:
                    if k==0:
                        k=39
                        if low>=G and len(pos)<3: pos=pos+[0];due=added(due,29)
                        else: bad['R refused']=bad.get('R refused',0)+1
                    else: k-=1
                w=1
            else:
                pos,due=visit(pos,due);low=min(pos) if pos else ONE;tl=0
            q=lines((pos,low,due,m,l,k,v,w,tl,phi))
            if q:
                bad[q]=bad.get(q,0)+1
                if bad[q]==1 and len(sys.argv)>1: print(seed,t,'ERB'[x],dict(pos=pos,low=low,due=due,m=m,l=l,k=k,v=v,w=w,tl=tl,phi=phi),q)
    return bad
if __name__=='__main__':
    tot={};t0=time.time();n=0
    while time.time()-t0<50:
        for q,c in run(n,4000).items(): tot[q]=tot.get(q,0)+c
        n+=1
    print(n*4000,'ticks',tot or 'all lines hold')
