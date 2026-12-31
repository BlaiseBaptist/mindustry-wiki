# Least constants for the lines of a module (excess, base), by cutting: every visit found by Z3 is kept without its lag, as
# K[W] >= min over the lines (K[W'] + a) + b, the least solution of all kept visits is found by iteration, then Z3 looks for a new visit.
import sys,time,os,random,importlib,types
import numpy as np
import multiprocessing as mp
import z3
OPTS=os.environ.get('SET','').split();MOD=os.environ.get('MOD','sets');LIM=float(os.environ.get('LIM','80'));NP=int(os.environ.get('NP','4'));TOP=int(os.environ.get('TOP','983'))
def load(plain):  # plain: the same text on whole numbers instead of Z3 terms
  src=''
  for n in ('model',MOD): src+=open(n+'.py').read().replace('from model import *','').replace('from z3 import *','' if plain else 'from z3 import *')+'\n'
  if plain: src=src.replace('/4','//4')
  g={}
  if plain:
    g.update(If=lambda c,a,b:a if c else b,IntVal=int,BoolVal=bool,Sum=lambda l:sum(l),And=lambda *a:all(a[0]) if len(a)==1 and type(a[0]) is list else all(a),Or=lambda *a:any(a[0]) if len(a)==1 and type(a[0]) is list else any(a),Not=lambda a:not a,Implies=lambda a,b:(not a) or b,Int=lambda n:g['LAM'] if n=='lam' else 0,LAM=0)
  exec(compile(src,MOD,'exec'),g)
  for a in OPTS:
    n,v=a.split('=');g['OPT'][n]=int(v)
  return g
P=load(True);SC=P.get('SC',4);W_=[w for w in P['SETS'] if P['can'](w)==w];IX={w:i for i,w in enumerate(W_)};BIG=10**6
def fold(e): # the least cap of each line, with a and b exchanged
  r=[-BIG]*len(W_)
  for w,(x,on) in e.items():
    if on: r[IX[P['can'](w)]]=max(r[IX[P['can'](w)]],x)
  return r
def cut(s,n,lam=0): # state (lag ignored), visit -> caps, other cap, demands (all for lag 0)
  P['LAM']=lam;s=dict(s);s['lag']=0;lc=P['OPT']['LC'];ev=P['events'](s,lc,P['ORD'])
  if n not in ev: return None
  c,t=ev[n]
  if not c or not all(P['rng'](s)): return None
  e0,q0=P['excess'](s);b=P['caps'](s,q0);e1,q1=P['excess'](t)
  if n.startswith('coal'): b=min(b,lc)
  c1=P['caps'](t,q1)
  return fold(e0),b,[x if x>-BIG//2 else -BIG for x in fold(e1)]
def variants(s,n,lam,k,rnd): # neighbours of a found state
  out=[]
  for _ in range(k):
    z=dict(s)
    for _ in range(rnd.randint(1,3)):
      v=rnd.choice([v for v in P['V'] if v!='lag']);a,b=P['R'][v];z[v]=min(b,max(a,z[v]+rnd.choice([-1,1]))) if rnd.random()<.6 else rnd.randint(a,b)
    c=cut(z,n,lam)
    if c: out.append((n,z,lam)+c)
  return out
Z=None
def init():
  global Z
  g=load(False);S0=g['state']();EV=g['events'](S0,g['OPT']['LC'],g['ORD']);E0,Q0=g['excess'](S0);Z=dict(g=g,S0=S0,EV=EV,E0=E0,pre=g['rng'](S0)+[S0['lag']<=g['caps'](S0,Q0)],post={n:g['excess'](t)[0] for n,(c,t) in EV.items()})
def job(a):
  n,K=a;g=Z['g'];S0=Z['S0'];s=z3.Solver();s.set('timeout',20000);can=g['can'];rnd=random.Random(hash((n,K[0])))
  s.add(Z['pre']+[z3.Implies(on,e<=SC*K[IX[can(w)]]) for w,(e,on) in Z['E0'].items()]+[Z['EV'][n][0]]);viol={w:z3.And(on,e>SC*K[IX[w]]) for w,(e,on) in Z['post'][n].items() if can(w)==w};left=list(viol);out=[];unk=0
  while left and len(out)<400:
    s.push();s.add(z3.Or([viol[w] for w in left]));r=s.check()
    if r!=z3.sat:
      unk+=r==z3.unknown;s.pop();break
    m=s.model();st={v:m.eval(S0[v],model_completion=True).as_long() for v in S0};lam=m.eval(z3.Int('lam'),model_completion=True).as_long();s.pop()
    hit=[w for w in left if z3.is_true(m.eval(viol[w],model_completion=True))];left=[w for w in left if w not in hit]
    c=cut(st,n,lam)
    if c is None: print('??',n,st);break
    out.append((n,st,lam)+c);out+=variants(st,n,lam,25,rnd)
  return n,out,unk
class Cuts:
  def __init__(s): s.A=[];s.B=[];s.C=[];s.I=[];s.H=[];s.seen=set()
  def add(s,o):
    for n,st,lam,a,b,c in o:
      h=(tuple(a),b,tuple(c))
      if h in s.seen: continue
      s.seen.add(h);s.A.append(a);s.B.append(b);s.C.append(c);s.I.append((n,st,lam))
  def solve(s,K,top):
    A=np.array(s.A);B=np.array(s.B);C=np.array(s.C);K=np.array(K)
    for it in range(20000):
      lag=np.minimum(B,((SC*K-A)//SC).min(1));d=np.where(C>-BIG//2,-((-(SC*lag[:,None]+C))//SC),-BIG);d=np.where(lag[:,None]>=0,d,-BIG);k2=np.maximum(K,d.max(0))
      for w in np.nonzero(k2>K)[0]:
        j=int(d[:,w].argmax());i=int(((SC*K-A[j])//SC).argmin());s.H.append((int(w),int(k2[w]),j,-1 if B[j]<=((SC*K-A[j])//SC)[i] else i,int(lag[j])))
      if (k2==K).all() or k2[0]>top: K=k2;break
      K=k2
    s.lag=lag;s.d=d;return [int(x) for x in K]
def run():
  K=[0]*len(W_);cu=Cuts();t0=time.time();res='time'
  P['LAM']=0
  st={v:0 for v in P['V']};st.update(kS=6,kT=6,lag=6);e,q=P['excess'](st) # the empty print
  for i,x in enumerate(fold(e)): K[i]=max(0,-(-x//SC))
  with mp.Pool(NP,init) as p:
    names=[n for n in load(True)['events']({**st},P['OPT']['LC'],P['ORD'])]
    for r in range(999):
      new=0;unk=0
      for n,o,u in p.imap_unordered(job,[(n,K) for n in names]): cu.add(o);new+=len(o);unk+=u
      if not new: res='FIXED' if not unk else 'FIXED? unknown %d'%unk;break
      K=cu.solve(K,TOP)
      if os.environ.get('LOUD'): print(r,'cuts',len(cu.A),'top',K[0],'%.0fs'%(time.time()-t0),flush=True)
      if K[0]>TOP: res='above %d'%TOP;break
      if time.time()-t0>LIM: break
  print(os.environ.get('NAME',''),' '.join(OPTS),res,'top',K[0],'rounds',r,'cuts',len(cu.A),'%.0fs'%(time.time()-t0));print('  ',' '.join('%s:%d'%(w or '-',k) for w,k in zip(W_,K)))
  return K,cu,res
def chain(K,cu,top,w=0): # which visits raised this line, last raise first
  print(' chain of',W_[w] or '-');t=len(cu.H);used=set()
  while len(used)<int(os.environ.get('DEEP','14')):
    while t>0 and cu.H[t-1][0]!=w: t-=1
    if t==0: print('   start');return
    t-=1;w,v,j,i,lag=cu.H[t];n,st,lam=cu.I[j]
    if i==w or j in used: continue
    used.add(j)
    print('  %-6s %d <- %-6s from %-4s'%(W_[w] or '-',v,n,'LC' if i<0 else W_[i] or '-'),'lag',lag,' '.join('%s%d/%d'%(x,st[x],st['p'+x]) for x in P['N']),' '.join('%s=%d'%(x,st[x]) for x in P['V'] if x not in P['N'] and x[0] not in 'pf' and x!='lag'),'unv',''.join(f[1] for f in P['F'] if st[f]==0))
    if i<0: return
    w=i;last=(n,i)
def recent(K,cu,n=400): # what raised the lines in the last raises: line <- visit from line, total rise
  d={};prev={}
  H=cu.H[-n:];tot=0
  for w,v,j,i,lag in H:
    if w in prev:
      k=(W_[w] or '-',cu.I[j][0],W_[i] or '-' if i>=0 else 'LC');x=d.setdefault(k,[0,j,lag]);x[0]+=v-prev[w];x[1]=j;x[2]=lag
    prev[w]=v
  for k,(r,j,lag) in sorted(d.items(),key=lambda x:-x[1][0])[:int(os.environ.get('REC','14'))]:
    n,st,lam=cu.I[j];print('   +%-3d %-6s <- %-6s from %-6s'%((r,)+k),'lag',lag,' '.join('%s%d/%d'%(x,st[x],st['p'+x]) for x in P['N']),' '.join('%s=%d'%(x,st[x]) for x in P['V'] if x not in P['N'] and x[0] not in 'pf' and x!='lag'),'unv',''.join(f[1] for f in P['F'] if st[f]==0))
if __name__=='__main__':
  K,cu,res=run()
  if 'REC' in os.environ: recent(K,cu)
  if 'ONLY' in os.environ: # every raise of one line above a value
    w0,v0=os.environ['ONLY'].split(':');d={}
    for w,v,j,i,lag in cu.H:
      if W_[w]==w0 and v>int(v0):
        k=(cu.I[j][0],W_[i] if i>=0 else 'LC');x=d.setdefault(k,[0,v,j,lag]);x[0]+=1;x[1:]=[v,j,lag]
    for k,(c,v,j,lag) in sorted(d.items(),key=lambda x:x[1][1]):
      n,st,lam=cu.I[j];print('   ==',w0,v,'x%d'%c,k,'lag',lag,' '.join('%s%d/%d'%(x,st[x],st['p'+x]) for x in P['N']),' '.join('%s=%d'%(x,st[x]) for x in P['V'] if x not in P['N'] and x[0] not in 'pf' and x!='lag'),'unv',''.join(f[1] for f in P['F'] if st[f]==0))
  for a in sys.argv[1:]: chain(K,cu,TOP,IX[a.replace('-','')])
