import sys,time
from inv import *
import inv,best
from zeta import TH as V_TH
from multiprocessing import Pool
import os
from fractions import Fraction
S3=int(os.environ.get('S3','1495'));a_=[int(x) for x in os.environ.get('S3W','40 40 72').split()];S3W=((a_[0],a_[1],a_[1]),a_[2],a_[2]);B0=int(os.environ.get('B0','1666'));ZZ=int(os.environ.get('ZZ','1690'))
inv=inv.inv
def lines(p):
  import inv as V
  L=V.LINES;L.clear();k={}
  L['F']=((0,40,0),40,0);L['C']=((40,0,0),40,0);L['G']=((0,0,40),0,40);L['FG']=((0,40,40),40,40);k.update(src=int(os.environ.get('SRC',B0)),F=B0,G=B0,C=B0+p['u'],FG=B0-p['q'],z0=ZZ,H=p['H'],h=p['h'])
  if S3: L['S3']=S3W;k['S3']=S3
  for n,v in p.items():
    if type(v) is tuple:
      m,e,x,z,t=v;L['U'+n]=((m,m,e),x,z);L['V'+n]=((m,e,m),z,x);k['U'+n]=k['V'+n]=B0-t
  for n in os.environ.get('DROP','UT VT').split(): L.pop(n,0)
  if 'SHIFT' in os.environ: # the smallest constants found by least.py at lag <= 1690, in 1/40 steps, moved as a whole
    d=int(os.environ['SHIFT']);k.update({n:Fraction(v,40)-d for n,v in dict(F=66443,G=66443,C=66443,FG=64486,S3=60830,UP=62304,VP=62304,UT=54430,VT=54430).items()},z0=1690-d,src=1661-d)
  return k
K.update(lines(best.P));SK=os.environ.get('SKIP','').split();S0=state();EV=events(S0,K['LC']);I0=inv(S0)
def one(a):
  n,mode=a;c,t=EV[n];J=inv(t);q=parts(t);s=Solver();s.set('timeout',30000);OP=And(list(I0['op'].values()));pre=OP if mode=='op' else And(Not(OP),*I0['full'].values())
  s.add(rng(S0)+[pre,I0['count'],*I0['main'].values(),c]);out=[]
  goals={**{'>'+k:Or(And(list(J['op'].values())),f,q['pi']<V_TH) for k,f in J['full'].items() if k!='pi'},'>pi':Or(And(list(J['op'].values())),J['full']['pi']),**({k:Or(And(list(J['op'].values())),f) for k,f in J.get('enter',{}).items()} if mode=='op' else {}),'count':J['count'],**J['always'],**J['main']}
  s.push();s.add(Not(And(list(goals.values()))));z=s.check();s.pop()
  if z==unsat:return n,mode,'kept'
  for k,j in goals.items():
    if k in SK: continue
    s.push();s.add(Not(j));z=s.check()
    if z==sat:
      m=s.model();ev=lambda e:m.eval(e,model_completion=True);bad=[q for q,f in [*J['op'].items(),*J['full'].items()] if not is_true(ev(f))] if k[0]=='>' else []
      out.append('%s: '%k+' '.join('%s=%s'%(v,ev(S0[v])) for v in V if v[0]!='f' or v=='f')+' unv:'+''.join(f[1] for f in F if ev(S0[f]).as_long()==0)+' vals '+' '.join('%s=%s>%s'%(w,ev(parts(S0)[w]),ev(parts(t)[w])) for w in('v','vq','pi','lag')))
    elif z==unknown: out.append(k+' unknown')
    s.pop()
  return n,mode,'\n      '.join(out) or 'kept'
if __name__=='__main__':
  import os;LEN=int(os.environ.get('LEN','40'));want=sys.argv[1:];SKIP=os.environ.get('SKIP','').split();jobs=[(n,m) for n in EV for m in('op','full') if not want or any(n.startswith(w) for w in want)];t0=time.time();bad=0
  with Pool(4) as p:
    for n,m,r in p.imap(one,jobs):
      if r!='kept':
        bad+=1
        for l in r.split('\n'): print('%-7s %-4s %s'%(n,m,l.strip()[:LEN]),flush=True)
  print(len(jobs),'cases, open',bad,'%.0fs'%(time.time()-t0))
