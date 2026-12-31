import sys,time
from inv import *
import inv,best
from multiprocessing import Pool
inv=inv.inv
def lines(p):
  import inv as V
  L=V.LINES;L.clear();k={}
  L['F']=((0,40,0),40,0);L['C']=((40,0,0),40,0);L['G']=((0,0,40),0,40);L['FG']=((0,40,40),40,40);k.update(F=1620,G=1620,C=1620+p['u'],FG=1620-p['q'],z0=1640,H=p['H'],h=p['h'])
  for n,v in p.items():
    if type(v) is tuple:
      m,e,x,z,t=v;L['U'+n]=((m,m,e),x,z);L['V'+n]=((m,e,m),z,x);k['U'+n]=k['V'+n]=1620-t
  return k
K.update(lines(best.P));S0=state();EV=events(S0,K['LC']);I0=inv(S0)
def one(a):
  n,mode=a;c,t=EV[n];J=inv(t);s=Solver();s.set('timeout',30000);pre=And(I0['op']) if mode=='op' else And(Not(I0['op']),*I0['full'].values())
  s.add(rng(S0)+[pre,I0['count'],*I0['main'].values(),c]);out=[]
  goals={'mode':Or(J['op'],And(list(J['full'].values()))),'count':J['count'],**J['main']}
  s.push();s.add(Not(And(list(goals.values()))));z=s.check();s.pop()
  if z==unsat:return n,mode,'kept'
  for k,j in goals.items():
    s.push();s.add(Not(j));z=s.check()
    if z==sat:
      m=s.model();ev=lambda e:m.eval(e,model_completion=True);bad=[q for q,f in J['full'].items() if not is_true(ev(f))] if k=='mode' else []
      out.append('%s%s: '%(k,bad)+' '.join('%s=%s'%(v,ev(S0[v])) for v in V if v[0]!='f' or v=='f')+' unv:'+''.join(f[1] for f in F if ev(S0[f]).as_long()==0)+' vals '+' '.join('%s=%s>%s'%(w,ev(parts(S0)[w]),ev(parts(t)[w])) for w in('v','vq','pi','lag')))
    elif z==unknown: out.append(k+' unknown')
    s.pop()
  return n,mode,'\n      '.join(out)
if __name__=='__main__':
  want=sys.argv[1:];jobs=[(n,m) for n in EV for m in('op','full') if not want or any(n.startswith(w) for w in want)];t0=time.time();bad=0
  with Pool(4) as p:
    for n,m,r in p.imap(one,jobs):
      if r!='kept':bad+=1;print(n,m,r,flush=True)
  print(len(jobs),'cases, open',bad,'%.0fs'%(time.time()-t0))
