# Is the line T: lag + waits(s) <= CAP kept by every visit, given lag <= CAP and all lines of form 3 with their constants for CAP?
# usage: tchk.py CAP "SET" [NP]; WAIT and MOD from the environment. Prints for each visit that breaks it the largest excess found.
import os,sys,importlib
cap=int(sys.argv[1])
os.environ.update(MORE='e ab abd cf cef abde abcdef a b c ac bc ce ae be ace bce d f ad bd',FUL='- abc abcdef abcde abcdf abcef abcd abce abcf ab a b c ac bc')
W=os.environ.setdefault('WAIT','acdef')
M=importlib.import_module(os.environ.get('MOD','sets14'));from z3 import *
from multiprocessing import Pool
M.OPT.update(LC=550,ce=0)
for a in sys.argv[2].split(): k,v=a.split('=');M.OPT[k]=int(v)
K={('' if a.startswith('-:') else a.rsplit(':',1)[0]):int(a.rsplit(':',1)[1]) for a in open(os.environ.get('KF','../back/K%d'%cap)).read().split()};K['']=K['!']=cap;K['A']=int(os.environ.get('KA','30'));K['O']=int(os.environ.get('KO','32'));K['T']=cap
S0=M.state();EV=M.events(S0,550,M.ORD);E0,_=M.excess(S0);PRE=M.rng(S0)+[Implies(on,e<=12*K[M.can(x)]) for x,(e,on) in E0.items() if M.can(x) in K]
def f(n):
  c,t=EV[n];q=M.parts(t);e=M.excess(t)[0]['T'][0];best=None;s=Solver();s.set('timeout',int(os.environ.get('TO','25000')));s.add(PRE+[c]);lo=12*cap
  while 1:
    s.add(e>lo);r=s.check()
    if r!=sat: return n,best,r==unknown
    m=s.model();v=m.eval(e).as_long();lo=v if v-lo<12 else v+12;g=lambda k:m.eval(S0[k],model_completion=True)
    best=(-(-(v-12*cap)//12),' '.join('%s%s/%s'%(x,g(x),g('p'+x)) for x in 'abcdef')+' '+' '.join('%s=%s'%(k,g(k)) for k in M.V if k not in 'abcdef' and k[0] not in 'pf')+' unv '+''.join(k[1] for k in M.F if g(k).as_long()==0)+' W %s->%s'%(m.eval(M.waits(S0,M.parts(S0))),m.eval(M.waits(t,q))))
if __name__=='__main__':
  with Pool(int(sys.argv[3]) if len(sys.argv)>3 else 1) as p: o=list(p.imap_unordered(f,[n for n in EV if n[:4]!='tick' or 1]))
  b=sorted([(x[1][0],x[0],x[1][1]) for x in o if x[1]],reverse=True);print('CAP',cap,W,sys.argv[2],'BROKEN BY',len(b),'unknown',[x[0] for x in o if x[2]])
  for v,n,m in b[:int(os.environ.get('SHOW','8'))]: print('  +%-3d %-7s %s'%(v,n,m))
