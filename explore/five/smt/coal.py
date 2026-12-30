#!/usr/bin/env python3
# coal.py: is the coal half of the invariant of INVARIANT.md kept by every block update? Z3 looks for a state that meets it
# and an update after which it does not hold. Every block is updated once in a tick, in any order (flags); a smelter may
# stand still whenever it likes, as it may lack sand. Units: ticks of work; a coal is 40; at the full rate 5 a tick are asked.
import sys, time
from z3 import *
X=['l','h','a','r','e']
V={}
def st(s):
    d={k:Int(k+s) for k in X+['p'+k for k in X]+['w','d','n','t1','t2','t3','k6','k8','L']+['f'+k for k in ['l','h','a','r','e','6','8','b']]}
    return d
def rng(s):
    c=[And(s[k]>=0,s[k]<=10) for k in X]+[And(s['p'+k]>=0,s['p'+k]<=39) for k in X]
    c+=[And(s['w']>=0,s['w']<=5),And(s['d']>=0,s['d']<=39),Implies(s['w']==5,s['d']==0),And(s['n']>=0,s['n']<=3)]
    c+=[Implies(s['n']>=1,And(0<=s['t1'],s['t1']<=13)),Implies(s['n']>=2,And(s['t1']+5<=s['t2'],s['t2']<=13)),Implies(s['n']>=3,And(s['t2']+5<=s['t3'],s['t3']<=13))]
    c+=[Implies(s['n']<1,s['t1']==0),Implies(s['n']<2,s['t2']==0),Implies(s['n']<3,s['t3']==0)]
    c+=[And(1<=s['k6'],s['k6']<=17),And(1<=s['k8'],s['k8']<=11)]
    c+=[And(0<=s[k],s[k]<=1) for k in s if k[0]=='f']
    # the belt takes a waiting item as soon as the last one is 5 on: so while one waits, the last is close to the start or the belt is full
    rear=If(s['n']==1,s['t1'],If(s['n']==2,s['t2'],s['t3']))
    c+=[Implies(s['w']>=1,And(s['n']>=1,Or(rear+s['fb']>=9,s['n']==3)))]
    return And(c)
def mx(*a):
    m=a[0]
    for x in a[1:]: m=If(x>m,x,m)
    return m
C=dict(Lmax=1580,Bs=1200,GS=185,GB=970,GR=1330,GA=1250,GL=1222,G2=1405)
FAR=['a','r','e']
# L: how far the work is behind (it may be negative). Each line: L <= its value. The value holds between any two updates of a tick, so it
# has the gains that the updates still to come in this tick are sure to bring.
def lines(s):
    p=lambda ks: sum(s['p'+k] for k in ks); c=lambda ks: 40*sum(s[k] for k in ks); todo=lambda ks: sum(1-s['f'+k] for k in ks)
    n,w=s['n'],s['w']; N=n+w; b=1-s['fb']; g6=1-s['f6']; g8=1-s['f8']
    lam=mx(If(n>=1,s['t1'],13),If(n>=2,s['t2']-8,0),If(n>=3,s['t3']-16,0))
    out={}
    out['V']=c(X)-p(X)+40*N+s['d']
    out['max']=C['Lmax']+todo(X)
    out['JS']=C['GS']+c(X)-p(X)-5*lam+5*b
    out['JB']=C['GB']+c(FAR)-p(FAR)+2*(17-s['k6'])+3*(11-s['k8'])+2*g6+3*g8
    out['JR']=C['GR']+c('re')-p('re')+3*(11-s['k8'])+3*g8+todo('lha')
    out['JA']=C['GA']+4*(c('a')-p('a'))+9*(17-s['k6'])+9*g6-3*(1-s['fa'])
    out['JL']=C['GL']+c('l')-p('l')+40*N+s['d']
    out['J2']=C['G2']+c('l')-p('l')-5*lam+5*b
    return out
def inv(s): return And(rng(s),*[s['L']<=v for v in lines(s).values()])
def same(s,t,but): return And([t[k]==s[k] for k in s if k not in but])
def events(s,t):
    ev={}
    done=And([s[k]==1 for k in s if k[0]=='f'])
    # a new tick: 5 are owed; an item comes when 40 are owed or early; the belt takes one if it can; full means nothing is owed
    came=Bool('came'); due=s['d']+5>=40
    w1=s['w']+If(Or(due,came),1,0); d1=If(due,s['d']-35,If(came,0,s['d']+5))
    rear=If(s['n']==1,s['t1'],If(s['n']==2,s['t2'],s['t3']))
    room=Or(s['n']==0,And(s['n']<3,rear<=8)); go=And(w1>=1,room); w2=w1-If(go,1,0)
    ev['tick']=And(done,t['L']==s['L']+5,t['w']==If(w2>=5,5,w2),t['d']==If(w2>=5,0,d1),t['n']==s['n']+If(go,1,0),
        t['t1']==If(And(go,s['n']==0),13,s['t1']),t['t2']==If(And(go,s['n']==1),13,s['t2']),t['t3']==If(And(go,s['n']==2),13,s['t3']),
        *[t[k]==0 for k in s if k[0]=='f'],same(s,t,['L','w','d','n','t1','t2','t3']+[k for k in s if k[0]=='f']))
    for k in X:
        works=Bool('works')
        ev[k]=And(s['f'+k]==0,t['f'+k]==1,Implies(works,s[k]>=1),Implies(And(Not(works),s[k]>=1),s['L']<=C['Bs']),Implies(And(Not(works),s[k]==0),s['L']<=C['Lmax']-5),
            If(works,And(t['L']==s['L']-1,If(s['p'+k]==39,And(t['p'+k]==0,t[k]==s[k]-1),And(t['p'+k]==s['p'+k]+1,t[k]==s[k]))),
                And(t['L']==s['L'],t['p'+k]==s['p'+k],t[k]==s[k])),same(s,t,['f'+k,'L','p'+k,k]))
        ev['idle '+k]=And(s['f'+k]==0,s[k]==0,s['L']>C['Lmax']-5,same(s,t,[]))  # never: see good
    # belt
    m1=If(s['t1']>0,s['t1']-1,0); take=And(s['n']>=1,m1==0,Or(s['l']<10,s['h']<10))
    m2=If(s['t2']-1>m1+5,s['t2']-1,m1+5); m2=If(s['t2']<=m1+5,s['t2'],s['t2']-1); m3=If(s['t3']<=m2+5,s['t3'],s['t3']-1)
    ev['belt']=And(s['fb']==0,t['fb']==1,If(take,And(t['n']==s['n']-1,If(s['l']<10,And(t['l']==s['l']+1,t['h']==s['h']),And(t['h']==s['h']+1,t['l']==s['l'])),
            t['t1']==If(s['n']>=2,m2,0),t['t2']==If(s['n']>=3,m3,0),t['t3']==0),
          And(t['n']==s['n'],t['l']==s['l'],t['h']==s['h'],t['t1']==If(s['n']>=1,m1,0),t['t2']==If(s['n']>=2,m2,0),t['t3']==If(s['n']>=3,m3,0))),
        same(s,t,['fb','n','l','h','t1','t2','t3']))
    # unloaders: a coal turn at any update, and at the latest when k runs out
    turn=Bool('turn')
    def mv(give,take_): return And(*[t[k]==s[k]+(1 if k==take_ else 0)-(1 if k==give else 0) for k in X])
    still=And(*[t[k]==s[k] for k in X])
    six=If(And(s['a']<10,Or(s['h']>=1,s['r']>=1)),Or(And(s['h']>=s['r'],s['h']>=1,mv('h','a')),And(s['r']>=s['h'],s['r']>=1,mv('r','a'))),
        If(s['h']>s['r'],mv('h','r'),If(s['r']>s['h'],mv('r','h'),still)))
    ev['six']=And(s['f6']==0,t['f6']==1,Or(turn,s['k6']>1),If(turn,And(t['k6']==17,six),And(t['k6']==s['k6']-1,still)),same(s,t,['f6','k6']+X))
    T=['h','r','e']; opts=[]
    for g in T:
        for k in T:
            if g!=k: opts.append(And(s[g]>s[k],*[s[g]>=s[z] for z in T],*[s[k]<=s[z] for z in T],mv(g,k)))
    eq=And(s['h']==s['r'],s['r']==s['e'])
    ev['eight']=And(s['f8']==0,t['f8']==1,Or(turn,s['k8']>1),If(turn,And(t['k8']==11,If(eq,still,Or(opts))),And(t['k8']==s['k8']-1,still)),same(s,t,['f8','k8']+X))
    return ev
def main():
    s,t=st(''),st("'"); q=lines(t); pre=inv(s)
    for name,ev in events(s,t).items():
        if name.startswith('idle'):
            S=Solver(); S.set('timeout',60000); S.add(pre,ev); r=S.check(); print('%-8s stands still with L near the most: %s'%(name,r))
            if r==sat: m=S.model(); print('   ',{k:m.eval(s[k]) for k in s if k[0]!='f'},{k:m.eval(v) for k,v in lines(s).items()})
            continue
        for ln,v in list(q.items())+[('range',None)]:
            S=Solver(); S.set('timeout',30000); S.add(pre,ev,Not(rng(t)) if v is None else t['L']>v)
            t0=time.time(); r=S.check()
            if r!=unsat:
                print('%-6s breaks %-5s: %s'%(name,ln,r))
                if r==sat: m=S.model(); print('    before',{k:m.eval(s[k]) for k in s}); print('    after ',{k:m.eval(t[k]) for k in s if str(m.eval(t[k]))!=str(m.eval(s[k]))}); print('    lines ',{k:m.eval(v) for k,v in lines(s).items()},'->',{k:m.eval(v) for k,v in q.items()})
if __name__=='__main__': main()
