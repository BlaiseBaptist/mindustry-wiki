# keeps.py [CM] [names...]: Z3 on the integers: is the invariant of INVARIANT.md kept by every event of so3.cpp? One query for each event and case.
import sys,time
from z3 import *
CM=int(sys.argv[1]) if len(sys.argv)>1 else 120
M,X,CP,KE,KH,KHE,KL,S0,S2,S1,S4,S3,AM,RX=1003,39,0,160,114,306,1238,860,775,772,761,680,37,72
N=['l','h','a','r','e'];V=[x for x in N]+['p'+x for x in N]+['o','q','b','u','ws','ds','k6','k8','m6','m8','c','L']+['i'+x for x in N]+['f'+x for x in N]+['f6','f8','fP','fO']
mx=lambda *a:a[0] if len(a)==1 else (lambda r:If(a[0]>=r,a[0],r))(mx(*a[1:]))
mn=lambda *a:a[0] if len(a)==1 else (lambda r:If(a[0]<=r,a[0],r))(mn(*a[1:]))
def state(t): return {v:Int(v+t) for v in V}
def rng(s):
  c=[]
  B=dict(o=(0,10),q=(0,10),b=(0,1),u=(0,1),ws=(0,5),ds=(0,19),k6=(1,17),k8=(1,11),m6=(0,4),m8=(0,4),c=(0,CM))
  for x in N: B[x]=(0,10);B['p'+x]=(0,39);B['i'+x]=(0,1);B['f'+x]=(0,1)
  for f in ['f6','f8','fP','fO']:B[f]=(0,1)
  for v,(a,b) in B.items(): c+=[s[v]>=a,s[v]<=b]
  c+=[Implies(s['ws']>=1,s['o']==10) if False else True, Implies(s['ws']==5,s['ds']==0)]
  for x in 'la': c.append(Implies(s[x]<2,s['p'+x]==0))
  for x in N: c.append(s['i'+x]<=s['f'+x])
  return c
def inv(s):
  g=lambda k:s[k]; Y={x:20*g(x)-g('p'+x) for x in N};nd={x:1-g('f'+x) for x in N};td=Sum([nd[x] for x in N]);e={x:Y[x]-nd[x] for x in N};SS=Sum([Y[x] for x in N]);S=SS-td;L=g('L')-td
  U6=g('m6')+g('f6');U8=g('m8')+g('f8');ph=If(g('fO')==1,If(g('b')==1,10,0),If(g('b')==1,If(g('o')>=1,20,0),10));pp=20*g('q')+ph;v=mn(pp,If(g('fP')==1,20,40));W=20*(g('o')+g('ws'))+g('ds');pi=W+20*g('q');T=S+v
  fa=mx(IntVal(0),20-Y['a']+nd['a']+g('k6')-1+g('f6'));fr=mx(IntVal(0),20-Y['r']+nd['r']+g('k8')-1+g('f8'))
  main=M-g('c')-L>=fa+fr
  # halves: v and ph are even in ph/2 (0,5,10), v/2 (multiples of 10)
  cnt=And(L<=S+pi, If(g('q')==10,L<=S+490-5*g('fP'),2*L<=2*S+40*g('q')+580+ph))
  op=If(pi<40,L<=S+pi,2*L<=2*S+v+2*X)
  lhe=g('il')+g('ih')+g('ie');n=lhe+If(T<S3,g('ia'),0)+If(T<S1,g('ir'),0);P5=T-n-5;Phi=2*mx(IntVal(0),S0-P5)+3*mx(IntVal(0),S2-P5)
  hr=If(T>=S1,10*fr,mx(10*fr,mn(IntVal(10*RX),If(T>=S4,10*(S1-T),5*(S4-T)+110))));ha=If(T<S3,10*AM,10*fa)
  fill=And(pi>=40,10*(M-g('c')-L+n)>=Phi+ha+hr)
  full=And(pi>=40,2*e['e']+8*U8+v+20*g('u')>=2*KE,2*e['h']+8*U6+v+20*(1-g('u'))>=2*KH,e['h']+e['e']+4*(U6+U8)+v>=KHE,5*e['l']+S+v>=KL)
  tick=[Implies(lhe>=1,SS+v<=860),Implies(lhe>=2,SS+v<=721)]+[Implies(g('i'+x)==1,Y[x]<=20+20*(g('fP')+(g('f8') if x!='l' else 0)+(g('f6') if x=='h' else 0))) for x in 'lhe']
  return dict(main=main,count=cnt,mode=Or(op,fill,full),**{'tick%d'%i:t for i,t in enumerate(tick)})
def up(s,**k): r=dict(s);r.update(k);return r
def events(s):
  g=lambda k:s[k];ev={}
  alld=And([g('f'+x)==1 for x in N]+[g(f)==1 for f in('f6','f8','fP','fO')])
  z={'f'+x:IntVal(0) for x in N};z.update({'i'+x:IntVal(0) for x in N});z.update({f:IntVal(0) for f in('f6','f8','fP','fO')})
  lam=Int('lam');due=g('ds')+lam>=20
  for k,(w,d) in enumerate([(If(due,g('ws')+1,g('ws')),If(due,g('ds')+lam-20,g('ds')+lam)),(g('ws')+1,If(due,g('ds')+lam-20,0))]):
    kk=mn(w,10-g('o'));w2=w-kk
    ev['tick%d'%k]=(And(alld,lam>=1,lam<=5),up(s,o=g('o')+kk,ws=mn(IntVal(5),w2),ds=If(w2>=5,0,d),L=g('L')+lam,**z))
  for x in N:
    f={'f'+x:IntVal(1)};nd=g('f'+x)==0;fin=g('p'+x)==39
    ev['work_'+x]=(And(nd,g(x)>=2),up(s,**f,**{x:If(fin,g(x)-2,g(x)),'p'+x:If(fin,0,g('p'+x)+1)},L=g('L')-1))
    ev['pause_'+x]=(And(nd,g(x)>=2,g('c')>0),up(s,**f,c=g('c')-1)); ev['idle_'+x]=(And(nd,g(x)<2),up(s,**f,**{'i'+x:IntVal(1)}))
  a,h,r,e_,l=g('a'),g('h'),g('r'),g('e'),g('l')
  for nm,F,k,m,NN in(('6','f6','k6','m6',17),('8','f8','k8','m8',11)):
    nd=g(F)==0;t={F:IntVal(1)};K=g(k);R=g(m)
    ev[nm+'rest']=(And(nd,K>1),up(s,**t,**{k:K-1,m:mx(IntVal(0),R-1)})); ev[nm+'other']=(And(nd,K>1,R==0),up(s,**t,**{k:K-1,m:IntVal(4)}))
    if nm=='6':
      can=Or(And(a<10,Or(h>=1,r>=1)),And(h>=1,r<10),And(r>=1,h<10));none=Or(Not(can),And(a==10,h==r))
      mv=[('ha',And(a<10,h>=r),dict(a=a+1,h=h-1)),('ra',And(a<10,r>=h),dict(a=a+1,r=r-1)),('hr',And(Or(a==10,And(h!=r,Or(h==0,r==0))),h>r),dict(h=h-1,r=r+1)),('rh',And(Or(a==10,And(h!=r,Or(h==0,r==0))),r>h),dict(h=h+1,r=r-1))]
    else:
      W=dict(h=h,r=r,e=e_);hi=mx(h,r,e_);lo=mn(h,r,e_);can=Or([And(W[x]>=1,W[y]<10) for x in W for y in W if x!=y]);none=Or(Not(can),hi==lo)
      mv=[(x+y,And(W[x]==hi,W[y]==lo),{x:W[x]-1,y:W[y]+1}) for x in W for y in W if x!=y]
    ev[nm+'none']=(And(nd,R==0,none),up(s,**t,**{k:IntVal(NN),m:IntVal(4)}));ev[nm+'none0']=(And(nd,R==0,none),up(s,**t,**{k:IntVal(NN),m:IntVal(0)}))
    ev[nm+'cant']=(And(nd,R>0,Not(can)),up(s,**t,**{k:IntVal(NN),m:R-1}))
    for q_,c,d in mv: ev[nm+q_]=(And(nd,R==0,can,Not(none),c),up(s,**t,**{k:IntVal(NN),m:IntVal(4)},**d))
  E=e_<10;G=Or(h<10,l<10);go=And(g('q')>=1,Or(E,G));nd=g('fP')==0;P=IntVal(1);tE=And(E,Or(g('u')==1,Not(G)))
  ev['Pno']=(And(nd,Not(go)),up(s,fP=P));ev['Pe']=(And(nd,go,tE),up(s,fP=P,q=g('q')-1,e=e_+1,u=IntVal(0)))
  ev['Ph']=(And(nd,go,Not(tE),h<10),up(s,fP=P,q=g('q')-1,h=h+1,u=IntVal(1)));ev['Pl']=(And(nd,go,Not(tE),h==10),up(s,fP=P,q=g('q')-1,l=l+1,u=IntVal(1)))
  mvO=And(g('b')==1,g('o')>=1,g('q')<10);nd=g('fO')==0
  ev['Osend']=(And(nd,mvO),up(s,fO=P,b=1-g('b'),o=g('o')-1,q=g('q')+1));ev['Owait']=(And(nd,Not(mvO)),up(s,fO=P,b=1-g('b')))
  return ev
if __name__=='__main__':
  want=sys.argv[2:];s=state('');ev=events(s);I=inv(s)
  bad=0
  for n,(c,t) in ev.items():
    if want and not any(n.startswith(w) for w in want):continue
    t0=time.time();J=inv(t);res=[]
    for k,j in J.items():
      S=SolverFor('QF_LIA') if False else Solver();S.set('timeout',60000);S.add(rng(s)+list(I.values())+[c,Not(j)]);z=S.check()
      if z!=unsat:
        bad+=1;res.append(k+':'+str(z))
        if z==sat:
          m=S.model();res.append(' '.join('%s=%s'%(v,m.eval(s[v])) for v in V))
    print('%-8s %5.1fs %s'%(n,time.time()-t0,'kept' if not res else ' | '.join(res)),flush=True)
  print('open',bad)
