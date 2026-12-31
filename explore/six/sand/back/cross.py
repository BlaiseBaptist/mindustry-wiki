# back.cpp against model.py and sets13.py on random visits: same states allowed, same least room, every visit found backwards, and nothing more
import os,sys,random,ctypes,time
sys.path.insert(0,'../six');os.chdir('../six')
os.environ.update(MOD='sets13',SET='ce=0',MORE='e ab abd cf cef abde abcdef a b c ac bc ce ae be ace bce d f ad bd',FUL='- abc abcdef abcde abcdf abcef abcd abce abcf ab a b c ac bc')
import lfp3
P=lfp3.P;V=P['V'];C=ctypes.CDLL(os.path.abspath('../back/lib.so'));C.init(b'../back/K800')
K={('' if a.startswith('-:') else a.rsplit(':',1)[0]):int(a.rsplit(':',1)[1]) for a in open('../back/K800').read().split()};K['A']=30;K['O']=32
A=ctypes.c_int*33;arr=lambda s:A(*[int(s[v]) for v in V]);r=random.Random(int(sys.argv[1]));n=[0]*6;t0=time.time();buf=ctypes.create_string_buffer(20)
def key(s): return tuple(int(s[v]) for v in V)
while time.time()-t0<50:
  s={v:r.randint(*P['R'][v]) for v in V if v!='lag'};full=r.random()<.5
  for x in 'abcdef':
    if full: s[x]=10-r.randint(0,3)
    if s[x]<2 and r.random()<.7: s['p'+x]=0
  if r.random()<.6: s['ws']=0
  for u in 'ST': s['u'+u]=r.randint(0,min(4,s['k'+u]-1))
  if s['ws']==5: s['ds']=0
  if r.random()<.15:
    for f in P['F']: s[f]=1
  s['lag']=r.randint(0,900)
  g=all(P['rng'](s));c=C.good(arr(s));assert g==(c&1==1),(s,g,c);n[0]+=1
  if not (c&2): continue
  e,q=P['excess'](s);lab=lambda w:P['can'](w)
  rm=min(12*K[lab(w)]-x for w,(x,on) in e.items() if on and w not in('','!'));assert rm==C.room(arr(s)),(s,rm,C.room(arr(s)));n[1]+=1;n[4]+=rm>=0
  P['LAM']=r.randint(0,6);ev=P['events'](s,550,P['ORD'])
  for name,(ok,t) in ev.items():
    if ok:
      if t['ws']==5: pass
      assert C.has(arr(t),arr(s),buf),(name,s,t);n[2]+=1
      if r.random()<.1: # nothing more: each predecessor leads forward to t
        out=A();i=0
        while C.npre(arr(t),i,out):
          z=dict(zip(V,list(out)));i+=1
          if not C.good(arr(z))&2: continue
          hit=False
          for lam in (range(7) if name.startswith('tick') else (0,)):
            P['LAM']=lam
            if any(o2 and key(t2)==key(t) for o2,t2 in P['events'](z,550,P['ORD']).values()): hit=True;break
          assert hit,(name,z,t);n[3]+=1
        P['LAM']=0
print('states',n[0],'rooms equal',n[1],'(all lines kept:',n[4],') visits found backwards',n[2],'predecessors confirmed forwards',n[3])
