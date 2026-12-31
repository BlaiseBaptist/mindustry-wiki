#!/usr/bin/env python3
"""rules.py: coal of FiveBelt.five as events on numbers, for Z3, written from model/FiveFacts.bend, FiveKay.bend and FiveSeam.bend (not from claude/bend2-five).
As in the sand half a working visit changes nothing: y of a smelter = 40 coal - progress + (1 once it is visited), n = lag (the start's 195 left out) - smelters not visited yet.
  c. y.  l h a r e        v. 1 once visited (smelters, k the belt, 6, 8)
  m R    coal on the belt, updates until its last item is surely at the end     W  steps of work that wait at the inlet or are due, 200 at most
  x6 x8  visits until 6, 8 surely have a turn for coal, counted after this tick's visit     u6 u8 visits of rest left     b 1: the last move of 6 was between H and R
  f      what A and R may still lack of sand (Fs of FiveSand)"""
from z3 import *
X='lhare'
VARS=['c'+x for x in X]+['y'+x for x in X]+['v'+x for x in X+'k68']+['m','R','W','x6','x8','u6','u8','b','n']
def st(t=''): return {k:Int(k+t) for k in VARS}
def mx(a,b): return If(a>b,a,b)
def mn(a,b): return If(a<b,a,b)
def rng(s):
    r=[And(0<=s['c'+x],s['c'+x]<=10,40*s['c'+x]-39<=s['y'+x]-s['v'+x],s['y'+x]-s['v'+x]<=40*s['c'+x]) for x in X]
    r+=[s['y'+x]>=s['v'+x] for x in 'la']+[And(0<=s['v'+x],s['v'+x]<=1) for x in X+'k68']
    r+=[0<=s['m'],s['m']<=3,0<=s['R'],If(s['m']==0,s['R']==0,And(s['R']<=8+5*s['m'],s['R']>=5*s['m']-5)),0<=s['W'],s['W']<=200,0<=s['b'],s['b']<=1]
    r+=[0<=s['x6'],s['x6']<=17,0<=s['x8'],s['x8']<=11,0<=s['u6'],s['u6']<=5,0<=s['u8'],s['u8']<=5,Or(s['v6']==0,s['x6']>=1),Or(s['v8']==0,s['x8']>=1)]
    return And(r)
def same(s,t,but=()): return And([t[k]==s[k] for k in VARS if k not in but])
def T(s): return Sum([s['y'+x] for x in X])+40*s['m']+s['W']
def tick(s,t,lam,k,how):
    """how: 0 exact, 1 more came than was due"""
    W1=s['W']+lam; left=W1-40*k; R=s['R']
    for _ in range(k): R=mx(13,R+5)
    c=[s['v'+x]==1 for x in X+'k68']+[t['v'+x]==0 for x in X+'k68']+[t['y'+x]==s['y'+x]-1 for x in X]+[t['m']==s['m']+k,t['m']<=3,t['R']==R]
    c+=[t['W']==mn(left,200),left>=0] if how==0 else [t['W']==0,left<0,k>=1]
    if k==0: c.append(Implies(t['W']>=40,Or(s['R']>=8,s['m']==3)))
    c+=[t[q]==mx(s[q]-1,0) for q in ('x6','x8','u6','u8')]+[t['n']==s['n']+lam-5]
    return And(*c,same(s,t,['v'+x for x in X+'k68']+['y'+x for x in X]+['m','R','W','x6','x8','u6','u8','n']))
def move(s,t,f,g): return [s['c'+f]>=1,s['c'+g]<=9,t['c'+f]==s['c'+f]-1,t['y'+f]==s['y'+f]-40,t['c'+g]==s['c'+g]+1,t['y'+g]==s['y'+g]+40]
def events(s,t,lams=(0,1,2,3,4,5)):
    ev={}
    for lam in lams:
        for k in range(4):
            for how in (0,1):
                if how==1 and k==0: continue
                ev['tick%d_%d%s'%(lam,k,'+' if how else '')]=tick(s,t,lam,k,how)
    for x in X:
        ev['stop_'+x]=And(s['v'+x]==0,t['v'+x]==1,s['c'+x]==0,t['y'+x]==s['y'+x]+1,t['n']==s['n']+1,same(s,t,['v'+x,'y'+x,'n']))   # no coal
        ev['nosand_'+x]=And(s['v'+x]==0,t['v'+x]==1,t['y'+x]==s['y'+x]+1,t['n']==s['n']+1,same(s,t,['v'+x,'y'+x,'n']))            # no sand
        ev['work_'+x]=And(s['v'+x]==0,t['v'+x]==1,s['c'+x]>=1,Or(t['c'+x]==s['c'+x],And(t['c'+x]==s['c'+x]-1,s['y'+x]==40*s['c'+x]-39)),same(s,t,['v'+x,'c'+x]))
    for g in range(4):   # the belt: g go, to L while it has room, then to H
        toL=mn(g,10-s['cl']); run=And(t['R']==s['R']-1,t['R']>=mx(1,5*(t['m']-1))); jam=And(t['cl']==10,t['ch']==10,t['R']==5*(t['m']-1))
        ev['belt%d'%g]=And(s['vk']==0,t['vk']==1,t['m']==s['m']-g,t['cl']==s['cl']+toL,t['yl']==s['yl']+40*toL,t['ch']==s['ch']+g-toL,t['yh']==s['yh']+40*(g-toL),t['ch']<=10,
            If(t['m']<=0,t['R']==0,Or(run,jam)),same(s,t,['vk','m','R','cl','yl','ch','yh']))
    def un(i,name,cond,mv,chg,moved):   # a turn for coal
        q=[s['v'+i]==0,t['v'+i]==1,s['u'+i]==0,t['x'+i]==(17 if i=='6' else 11)]+cond+(move(s,t,*mv) if mv else [])
        ch=['v'+i,'x'+i]+chg+(['c'+mv[0],'y'+mv[0],'c'+mv[1],'y'+mv[1]] if mv else [])
        if moved: q.append(t['u'+i]==5); ch.append('u'+i)
        ev[name]=And(*q,same(s,t,ch))
    for i in '68': ev['wait'+i]=And(s['v'+i]==0,t['v'+i]==1,s['x'+i]>=1,same(s,t,['v'+i]))   # no turn for coal, or none that is sure
    ca,ch,cr,ce=[s['c'+x] for x in 'ahre']
    un('6','six_no',[Or(And(ch==0,cr==0),And(ca==10,ch==cr))],None,[],False)
    un('6','six_ha',[ca<=9,cr<=ch,t['b']==0],('h','a'),['b'],True); un('6','six_ra',[ca<=9,ch<=cr,t['b']==0],('r','a'),['b'],True)
    un('6','six_hr',[Or(ca==10,And(s['b']==0,cr==0)),cr<ch,t['b']==1],('h','r'),['b'],True); un('6','six_rh',[Or(ca==10,And(s['b']==0,ch==0)),ch<cr,t['b']==1],('r','h'),['b'],True)
    ev['six_other']=And(s['v6']==0,t['v6']==1,s['u6']==0,s['x6']>=1,t['b']==0,same(s,t,['v6','b']))   # sand or silicon went
    un('8','eight_no',[ch==cr,cr==ce],None,[],False)
    for f in 'hre':
        for g in 'hre':
            if f!=g: o=[w for w in 'hre' if w not in (f,g)][0]; un('8','eight_%s%s'%(f,g),[s['c'+g]<s['c'+f],s['c'+o]<=s['c'+f],s['c'+g]<=s['c'+o]],(f,g),[],True)
    return ev
def start(s): return And(rng(s),*[s['c'+x]==0 for x in X],*[s['y'+x]==0 for x in X],*[s['v'+x]==0 for x in X+'k68'],s['m']==0,s['W']<=5,s['n']==0)
def say(M,s): return ' '.join('%s=%s'%(k,M.eval(s[k],model_completion=True)) for k in VARS)
