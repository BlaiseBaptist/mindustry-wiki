#!/usr/bin/env python3
"""model.py: candidate k5-7x4-16 (FiveSmelters.five) for coal and sand, as events on numbers. One definition for Z3 (search.py) and for
the comparison with sim2 (check.py). A tick is the event 'tick' (rates, arrivals, what enters from outside), then one event for each block, in any order.

  c.. s..  coal and sand in the smelters l h a r e, 0 to 10      p..  steps of the craft under way, at most 39 counted
  n e1 e2 e3  coal on the outside belt, and in at most how many updates each is at its end      wc dc  coal waiting, debt in 40ths
  o q  sand in the outside phase conveyor and in P      b  its count of ticks (it sends at 2)      u  1: P's turn is E, 0: the gate
  ws ds  sand waiting, debt in 20ths      T6 i6 T8 i8  the unloaders' timers (at least so much: 11 a tick, 60 to act under Nominal, a hair more under Float) and last items (0 sand, 1 coal, 2 silicon; 8 starts at 2)
  v  1: the last move of 6 was between H and R, so A is the one it has not used for longest
  Zc Zs  what the supply of coal and of sand still owes the smelters: 5 more in a tick, 40 or 20 less when a smelter gets an item from it, not below 0
         and never more than what is on its way (belt, phase conveyors, waiting, debt)
  Jc Js  how long that supply was stuck: 5 more in a tick without progress, less when an item enters faster than 5 a tick
  L  how many ticks of smelter work the print is behind: lam more in a tick, 1 less for each smelter that works
  f..  the block was updated in this tick: l h a r e, 6, 8, k (belt), P, O
"""
from z3 import *
X='lharE'.lower()
STATE=['c'+x for x in X]+['s'+x for x in X]+['p'+x for x in X]+['n','e1','e2','e3','wc','dc','o','q','b','u','ws','ds','T6','i6','T8','i8','v','Zc','Zs','Jc','Js','L']
FLAG=['f'+x for x in X]+['f6','f8','fk','fP','fO']
GH={}; JMAX=400
GHOST=['e1','e2','e3','Zc','Zs','Jc','Js']   # and v, L   # not in sim2: bounds that the model keeps itself
VARS=STATE+FLAG
def st(tag): return {k:Int(k+tag) for k in VARS}
def mx(*a):
    m=a[0]
    for x in a[1:]: m=If(x>m,x,m)
    return m
def rng(s):
    c=[And(0<=s[k+x],s[k+x]<=10) for k in 'cs' for x in X]+[And(0<=s['p'+x],s['p'+x]<=39) for x in X]
    c+=[And(0<=s['n'],s['n']<=3),And(0<=s['wc'],s['wc']<=5),And(0<=s['ws'],s['ws']<=5),And(0<=s['dc'],s['dc']<40),And(0<=s['ds'],s['ds']<20)]
    c+=[Implies(s['wc']==5,s['dc']==0),Implies(s['ws']==5,s['ds']==0)]
    c+=[And(0<=s['o'],s['o']<=10),And(0<=s['q'],s['q']<=10),And(0<=s['b'],s['b']<=1),And(0<=s['u'],s['u']<=1)]
    c+=[And(0<=s['v'],s['v']<=1),And(0<=s['T6'],s['T6']<=60),And(0<=s['T8'],s['T8']<=60),And(0<=s['i6'],s['i6']<=2),And(0<=s['i8'],s['i8']<=2)]
    for j in (1,2,3):
        e=s['e%d'%j]; c.append(If(s['n']>=j,And(5*(j-1)<=e,e<=23-5*(s['n']-j)),e==0))
    c+=[Implies(s['n']>=2,s['e2']>=s['e1']+5),Implies(s['n']>=3,s['e3']>=s['e2']+5)]
    c+=[And(0<=s['Zc'],s['Zc']<=40*s['n']+40*s['wc']+s['dc']),And(0<=s['Zs'],s['Zs']<=20*(s['o']+s['q']+s['ws'])+s['ds']),And(0<=s['Jc'],s['Jc']<=JMAX),And(0<=s['Js'],s['Js']<=JMAX)]
    c+=[And(0<=s[f],s[f]<=1) for f in FLAG]
    return And(c)
def same(s,t,but): return And([t[k]==s[k] for k in VARS if k not in but])
def late(s):   # at most so many updates until the belt takes an item, when it is not full: <= 7 means now
    n=s['n']; return mx(If(n>=1,s['e1']+5*(n-1),0),If(n>=2,s['e2']+5*(n-2),0),If(n>=3,s['e3'],0))
def events(s,t,lam=5):
    """name -> relation. lam: work asked in a tick (a coal is 40, a sand 20); the two debts grow by it."""
    ev={}
    # ---- a new tick
    n=s['n']; due=s['dc']+lam>=40; came=t['wc']+t['n']-s['wc']-n   # so many arrived, those a full backlog turned away left out
    def feed(w,d,W):  # what waits and the debt after an arrival or none: (early, or not)
        due=d+lam>=W; return [(If(due,w+1,w),If(due,d+lam-W,d+lam)),(w+1,If(due,d+lam-W,0))]
    least=lambda a,b:If(a<b,a,b); pos=lambda a:If(a>0,a,0); lt={'n':t['n'],'e1':t['e1'],'e2':t['e2'],'e3':t['e3']}
    k0=t['n']-n; gain=40*k0-5*(late(lt)-late(s))
    Zt=(least(s['Zc']+lam,40*t['n']+40*t['wc']+t['dc']),least(s['Zs']+lam,20*(t['o']+t['q']+t['ws'])+t['ds']),If(And(k0>0,gain>0),pos(s['Jc']-gain),s['Jc']),s['Js'])
    def coal(w1,d1):
        k=t['n']-n; room=And(n<3,w1>=1)
        # all that wait enter at once, as long as there is a place, or none (only while the entrance may be shut)
        most=If(w1<3-n,w1,3-n); w2=w1-k; sh=lambda j,e: If(And(k>0,e>8-5*(n-j)),8-5*(n-j),e)
        E1,E2,E3=[If(n>=j,sh(j,s['e%d'%j]),0) for j in (1,2,3)]
        N1=If(n>=1,E1,If(k>=1,13,0)); N2=If(n>=2,E2,If(n+k>=2,mx(13,N1+5),0)); N3=If(n>=3,E3,If(n+k>=3,mx(13,N2+5),0))
        GH['tick']=(N1,N2,N3,*Zt)
        return And(Or(k==0,k==most),Implies(And(room,late(s)<=7),k==most),t['wc']==If(w2>=5,5,w2),t['dc']==If(w2>=5,0,d1),t['e1']==N1,t['e2']==N2,t['e3']==N3)
    def sand(w1,d1):
        k=If(w1<10-s['o'],w1,10-s['o']); w2=w1-k
        return And(t['o']==s['o']+k,t['ws']==If(w2>=5,5,w2),t['ds']==If(w2>=5,0,d1))
    ev['tick']=And(*[s[f]==1 for f in FLAG],*[t[f]==0 for f in FLAG],Or(*[coal(*x) for x in feed(s['wc'],s['dc'],40)]),Or(*[sand(*x) for x in feed(s['ws'],s['ds'],20)]),
        *[t[g]==x for g,x in zip(['Zc','Zs','Jc','Js'],Zt)],same(s,t,['n','e1','e2','e3','wc','dc','o','ws','ds','Zc','Zs','Jc','Js','L']+FLAG),t['L']==s['L']+lam)
    # ---- smelters: '+' works, '-' stands still
    for x in X:
        c,z,p='c'+x,'s'+x,'p'+x; f='f'+x; can=And(s[c]>=1,s[z]>=2)
        ev[x+'+']=And(s[f]==0,t[f]==1,can,Or(And(s[p]==39,t[p]==0,t[c]==s[c]-1,t[z]==s[z]-2),And(t[p]==If(s[p]==39,39,s[p]+1),t[c]==s[c],t[z]==s[z])),same(s,t,[f,c,z,p,'L']),t['L']==s['L']-1)
        ev[x+'-']=And(s[f]==0,t[f]==1,Not(can),same(s,t,[f]))
    # ---- the belt: L first, then H
    m1=If(s['e1']>=1,s['e1']-1,0); m2=mx(s['e2']-1,m1+5); m3=mx(s['e3']-1,m2+5); room=Or(s['cl']<10,s['ch']<10); took=t['n']==n-1
    GH['k']=(If(took,If(n>=2,m2,0),If(n>=1,m1,0)),If(took,If(n>=3,m3,0),If(n>=2,m2,0)),If(took,0,If(n>=3,m3,0)),
        If(took,pos(s['Zc']-40),s['Zc']),s['Zs'],If(And(n==3,Not(took),late(dict(n=n,e1=m1,e2=m2,e3=m3))>=late(s)),least(s['Jc']+lam,JMAX),s['Jc']),s['Js'])
    ev['k']=And(s['fk']==0,t['fk']==1,Or(took,t['n']==n),Implies(took,And(n>=1,room)),Implies(And(n>=1,m1==0,room),took),
        t['cl']==s['cl']+If(And(took,s['cl']<10),1,0),t['ch']==s['ch']+If(And(took,s['cl']==10),1,0),
        *[t[a]==g for a,g in zip(GHOST,GH['k'])],
        same(s,t,['fk','n','cl','ch']+GHOST))
    # ---- P gives one sand: to E, or by the gate to H first, then L; in turns if both have room
    toE=s['se']<10; toG=Or(s['sh']<10,s['sl']<10); give=And(s['q']>=1,Or(toE,toG)); E=And(give,toE,Or(s['u']==1,Not(toG))); G=And(give,Not(E))
    ev['P']=And(s['fP']==0,t['fP']==1,t['q']==s['q']-If(give,1,0),t['se']==s['se']+If(E,1,0),t['sh']==s['sh']+If(And(G,s['sh']<10),1,0),
        t['sl']==s['sl']+If(And(G,s['sh']==10),1,0),t['u']==If(E,0,If(G,1,s['u'])),t['Zs']==If(give,pos(s['Zs']-20),s['Zs']),same(s,t,['fP','q','se','sh','sl','u','Zs']))
    GH['P']=(s['e1'],s['e2'],s['e3'],s['Zc'],If(give,pos(s['Zs']-20),s['Zs']),s['Jc'],s['Js'])
    # ---- the outside phase conveyor: one every second tick, if P has room
    go=And(s['b']==1,s['o']>=1,s['q']<10)
    js=If(go,pos(s['Js']-10),If(And(s['b']==1,s['q']==10),least(s['Js']+2*lam,JMAX),s['Js']))
    ev['O']=And(s['fO']==0,t['fO']==1,t['b']==1-s['b'],t['o']==s['o']-If(go,1,0),t['q']==s['q']+If(go,1,0),t['Js']==js,same(s,t,['fO','b','o','q','Js']))
    GH['O']=(s['e1'],s['e2'],s['e3'],s['Zc'],s['Zs'],s['Jc'],js)
    # ---- the unloaders
    def moves(k,ws,to,frm): return And(*[t[k+x]==s[k+x]+(1 if x==to else 0)-(1 if x==frm else 0) for x in ws])
    def six(k):   # (possible, moves, all ways to move)
        a,h,r=s[k+'a'],s[k+'h'],s[k+'r']; A=a<10
        can=Or(And(A,Or(h>=1,r>=1)),And(h>=1,r<10),And(r>=1,h<10)); mv=Or(A,h!=r)
        W=['a','h','r']
        toA=And(t['v']==0,Or(And(h>=r,moves(k,W,'a','h')),And(r>=h,moves(k,W,'a','r'))))
        hr=And(t['v']==1,If(h>r,moves(k,W,'r','h'),moves(k,W,'h','r')))   # A counts as empty: it only shares its turn with an empty H or R
        return can,mv,Or(And(A,toA),And(Or(Not(A),And(s['v']==0,h!=r,Or(h==0,r==0))),hr)),W
    def eight(k):
        v={x:s[k+x] for x in 'hre'}; W=['h','r','e']
        can=Or(*[And(v[x]>=1,v[y]<10) for x in W for y in W if x!=y]); mv=Not(And(v['h']==v['r'],v['r']==v['e']))
        w=Or(*[And(v[x]>v[y],*[v[x]>=v[z] for z in W],*[v[y]<=v[z] for z in W],moves(k,W,y,x)) for x in W for y in W if x!=y])
        return can,mv,w,W
    def lift(T,i,f,plan,si):
        C,S=plan('c'),plan('s'); T1=s[T]+11; low=If(T1>=61,T1-61,0); off=Or(t[T]==T1-60,t[T]==low); six_=f=='f6'; items=['c'+x for x in C[3]]+['s'+x for x in C[3]]
        still=And(*[t[k]==s[k] for k in items]); old=t['v']==s['v'] if six_ else True
        def turn(p,k,num): # this item's turn
            other='s' if k=='c' else 'c'
            return And(t[i]==num,If(p[1],And(off,p[2],*[t[other+x]==s[other+x] for x in C[3]]),And(t[T]==60,still,old)))
        none=And(still,t[i]==s[i],t[T]==60,old); sil=And(still,t[i]==2,off,t['v']==0)   # silicon goes to the outlet: always a move
        after0=Or(And(C[0],turn(C,'c',1)),And(Not(C[0]),Or(And(BoolVal(si),sil),And(S[0],turn(S,'s',0)),And(Not(S[0]),none))))
        after1=Or(And(BoolVal(si),sil),And(S[0],turn(S,'s',0)),And(Not(S[0]),C[0],turn(C,'c',1)),And(Not(S[0]),Not(C[0]),none))
        after2=Or(And(S[0],turn(S,'s',0)),And(Not(S[0]),C[0],turn(C,'c',1)),And(Not(S[0]),Not(C[0]),Or(And(BoolVal(si),sil),none)))
        return And(s[f]==0,t[f]==1,Or(And(T1>=60,If(s[i]==0,after0,If(s[i]==1,after1,after2))),And(T1<=60,t[T]==T1,t[i]==s[i],still,old)),same(s,t,[f,T,i]+(['v'] if six_ else [])+items))
    ev['6']=lift('T6','i6','f6',six,True)
    ev['8']=lift('T8','i8','f8',eight,False)
    return ev
def start(s):  # an empty print. Counters start anywhere.
    return And(rng(s),*[s[k]==0 for k in VARS if k not in ('u','b','i6','i8','T6','T8') and k[0]!='f'],*[s[f]==1 for f in FLAG])
