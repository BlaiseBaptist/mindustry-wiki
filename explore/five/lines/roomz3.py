"""roomz3.py ROOM.json [SECONDS]: Z3 on the room V = sum c_i g_i (terms of roomlib.h, in elevenths of a tick): does each event keep the promise?
V' <= V (visit), V' <= V - 1 (a smelter with 2 sand has no coal), V' <= V + 5 - lam (tick), with V >= 0 after and V <= 118 before a coal idle, or the lag is low: T' + min(V',120) <= TB. Facts of FACTS (file) are taken before the event."""
import sys,json,os,time,re,model as m,feats as F,cert
from fractions import Fraction
from math import gcd
from z3 import *
from multiprocessing import Pool
TB=int(os.environ.get('TB','1200')); FACTS=os.environ.get('FACTS','l6.json')
mx,mn=lambda *a:m.mx(*a),lambda a,b:If(a<b,a,b)
def base(s):   # every quantity in elevenths
    f=lambda k:s['f'+k]; v6=61*If(s['i6']==0,1,If(s['i6']==2,2,3))-1-s['T6']-11*(1-f('6')); v8=61*If(s['i8']==0,1,2)-1-s['T8']-11*(1-f('8')); y={}; w_={}
    for x in m.X: r=40*s['c'+x]-s['p'+x]-1+f(x); w_[x]=11*r; y[x]=11*mx(r,f(x)-1)
    a,b,c=y['h'],y['r'],y['e']; z1=mn(a,mn(b,c)); z3=mx(a,b,c); z2=a+b+c-z1-z3; d5=If(s['dc']<=4,7,If(s['dc']<=9,6,If(s['dc']<=14,5,If(s['dc']<=19,4,If(s['dc']<=24,3,If(s['dc']<=29,2,If(s['dc']<=34,1,0)))))))
    nx=If(s['wc']>=1,0,d5); e=11*(If(s['n']>=1,s['e1']+f('k'),14+nx)-1); d=10-s['cl']; ed=If(d==0,s['e1'],If(d==1,s['e2'],s['e3'])); eh=11*If(d<s['n'],ed+f('k')-1,13+nx+5*(d-s['n'])); be=440*s['n']; w=11*(40*s['wc']+s['dc'])
    A,B,C=w_['h'],w_['r'],w_['e']; q1=mn(A,mn(B,C)); q3=mx(A,B,C); q2=A+B+C-q1-q3
    return dict(q1=q1,q2=q2,q3=q3,H=A,R=B,E=C,A=w_['a'],z1=z1,z2=z2,z3=z3,l=y['l'],h=a,a=y['a'],r=b,e=c,v6=v6,v8=v8,ee=e,eh=eh,X=a+b+c,hr=a+b,ba=440*mx(0,s['n']-d),be=be,w=w,mn=mn(a,b),mx=mx(a,b),late=11*(m.late(s)+f('k')-1))
def term(n,q,s):
    p=lambda x:mx(x,0); B=lambda c:IntVal(11)*If(c,1,0); g=re.fullmatch(r'(\w+)<(.*?)(-?\d+)',n)
    if g and g[1]!='n':
        a,b,t=g[1],g[2],11*int(g[3]); up={'':0,'8+':q['v8'],'6+':q['v6'],'H+':q['eh'],'H8+':mn(q['eh'],q['v8'])}
        if b=='e+': u=q['ee']
        else: u=up[b]
        if a in '68': return p(t-q['v'+a])
        lo={'q12':q['q1']+q['q2'],'q123':q['q1']+q['q2']+q['q3'],'z12':q['z1']+q['z2'],'Xb':q['X']+q['ba'],'Xbw':q['X']+q['be']+q['w'],'hrb':q['hr']+q['ba'],'hra':q['hr']+q['a'],'hrab':q['hr']+q['a']+q['ba'],'T':11*cert.stock(s)}.get(a) if a in ('q12','q123','z12','Xb','Xbw','hrb','hra','hrab','T') else q[a]
        return p(u+t-lo)
    if n[:5]=='late>': return p(q['late']-11*int(n[5:]))
    if n[:2]=='n<': return B(s['n']<int(n[2:]))
    c={x:s['c'+x] for x in 'lhare'}; lo=mn(c['h'],mn(c['r'],c['e'])); hi=mx(c['h'],c['r'],c['e'])
    D={'A10':lambda:B(c['a']==10),'A9':lambda:B(c['a']>=9),'L10':lambda:B(c['l']==10),'H10':lambda:B(c['h']==10),'h=r':lambda:B(c['h']==c['r']),'h=0':lambda:B(c['h']==0),'r=0':lambda:B(c['r']==0),'e=0':lambda:B(c['e']==0),'mx=1':lambda:B(mx(c['h'],c['r'])==1),'mx=0':lambda:B(mx(c['h'],c['r'])==0),
      'hi=1':lambda:B(hi==1),'hi=2':lambda:B(hi==2),'lo=0':lambda:B(lo==0),'lo=1':lambda:B(lo==1),'hi=lo':lambda:B(hi==lo),'hi-lo=1':lambda:B(hi-lo==1),'two0':lambda:B(Sum([If(c[x]==0,1,0) for x in 'hre'])>=2),'6':lambda:q['v6'],'8':lambda:q['v8'],'v':lambda:11*s['v'],
      'i6=0':lambda:B(s['i6']==0),'i6=1':lambda:B(s['i6']==1),'i8=1':lambda:B(s['i8']==1),'e1':lambda:q['ee'],'late':lambda:q['late'],'w=0':lambda:B(s['wc']==0),'w0':lambda:p(440-q['w']),'w80':lambda:p(880-q['w']),'w120':lambda:p(1320-q['w']),'w200':lambda:2200-q['w'],
      'L':lambda:q['l'],'H':lambda:q['h'],'A':lambda:q['a'],'R':lambda:q['r'],'E':lambda:q['e'],'1':lambda:IntVal(11)}
    return D[n]()
def room(c,s):   # numerator; the common denominator is den(c)*11
    q=base(s); D=den(c); return Sum([IntVal(int(Fraction(v).limit_denominator(1000)*D))*term(n,q,s) for n,v in c.items() if Fraction(v).limit_denominator(1000)])
def den(c):
    D=1
    for v in c.values(): d=Fraction(v).limit_denominator(1000).denominator; D=D*d//gcd(D,d)
    return D
def query(a):
    f,ev,lam,secs=a; c=json.load(open(f)); Q=11*den(c); s,t=m.st(''),m.st("'"); S=SolverFor('QF_LIA'); S.set('timeout',int(secs*1000)); t0=time.time(); S.add(m.rng(s),m.events(s,t,lam)[ev]); T=dict(F.terms(s))
    for d in json.load(open(FACTS))['facts'].values(): S.add(cert.linear(d,T)[0]>=0)
    V0,V1=room(c,s),room(c,t); r0=mn(mx(V0,0),120*Q); r1=mn(mx(V1,0),120*Q); g=0
    if ev=='tick': bad=r1>r0+(5-lam)*Q
    elif ev[-1]=='-': bad=And(s['s'+ev[0]]>=2,Or(r1>r0-Q,V0>118*Q)); bad=Or(bad,And(s['s'+ev[0]]<2,r1>r0))
    else: bad=r1>r0
    S.add(bad,Q*cert.stock(t)+r1>TB*Q); r=S.check(); x=''
    if r==sat: M=S.model(); o=[M.eval(s[k],model_completion=True).as_long() for k in m.VARS]; x='V %.2f > %.2f '%(M.eval(V0).as_long()/Q,M.eval(V1).as_long()/Q)+F.say(o); return ev,lam,'sat',time.time()-t0,x,o
    return ev,lam,str(r),time.time()-t0,x,None
if __name__=='__main__':
    f=sys.argv[1]; secs=float(sys.argv[2]) if len(sys.argv)>2 else 60; ev=[e for e in m.events(m.st(''),m.st("'")) if e not in 'PO']; W=[(f,e,5,secs) for e in ev]
    with Pool(int(os.environ.get('PROC','4'))) as p:
        for r in p.imap_unordered(query,W): print('%-5s lam %d %-7s %.1fs %s'%r[:5],flush=True)
