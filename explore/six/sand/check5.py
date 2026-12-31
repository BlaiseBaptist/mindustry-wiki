# Second program for "with the lag at most CAP all lines of form 3 hold together": plain Z3, every visit against every line, no cuts,
# nothing from lfp3.py but the constants. usage: check5.py CAP FILE-with-constants
import os,sys,re
cap=int(sys.argv[1]);txt=open(sys.argv[2]).read()
os.environ.update(MORE='e ab abd cf cef abde abcdef a c ac ce ae',FUL='- abc abcdef abcde abcdf abcef abcd abce abcf ab a c ac')
from sets13 import *
import z3
from multiprocessing import Pool
OPT.update(LC=550,ce=0)
m=re.search(r'cap%d .*\n\s+(-:.*)'%cap,txt);K={('' if k=='-' else k):int(v) for k,v in (x.rsplit(':',1) for x in m.group(1).split())};K['A']=30;K['O']=32;K['']=cap
S0=state();EV=events(S0,550,ORD);E0,Q0=excess(S0)
def f(n):
  s=z3.Solver();s.set('timeout',60000);s.add(rng(S0)+[z3.Implies(on,e<=12*K[can(x)]) for x,(e,on) in E0.items() if can(x) in K]+[EV[n][0]]);out=[]
  for x,(e,on) in excess(EV[n][1])[0].items():
    if can(x)!=x or x not in K: continue
    s.push();s.add(on,e>12*K[x]);r=s.check()
    if r!=z3.unsat: out.append((x or 'top',n,str(r),' '.join('%s=%s'%(v,s.model().eval(S0[v],model_completion=True)) for v in S0) if r==z3.sat else ''))
    s.pop()
  return out
if __name__=='__main__':
  with Pool(int(os.environ.get('NP','2'))) as p: o=[b for l in p.imap_unordered(f,list(EV)) for b in l]
  t={}
  for x,n,r,m in o: t.setdefault((x,r),[]).append(n);
  print('cap',cap,'visits',len(EV),'lines',len(K),'NOT kept:',t)
  for x,n,r,m in o:
    if x!='top': print('  ',x,n,r,m)
