# Real play of the model (no lines) from "all full, Q full, lag L": full supply, nobody stops for coal. Does A (lag <= S + 20 q + phase + 30) break?
import os,sys,random
os.environ.update(MOD='sets11',MORE='e');import lfp3
P=lfp3.P
def play(L,seed,T=2500):
  r=random.Random(seed);s={v:0 for v in P['V']};s.update({x:10 for x in 'abcdef'});s.update(q=10,o=10,ws=4,bo=1,kS=r.randint(1,6),kT=r.randint(1,6),lag=L+6);worst=-999;P['LAM']=6;w=None
  for t in range(T):
    e,q=P['excess'](s);z=q['lag']-q['S']-20*s['q']-q['ph']
    if z>worst: worst=z;w=(t,q['lag'],q['S'],dict(s))
    F=list(P['F']);r.shuffle(F)
    ev=P['events'](s,0,P['ORD']);s=ev['tick0'][1]
    for f in F:
      ev=P['events'](s,0,P['ORD']);u=[(n,t2) for n,(c,t2) in ev.items() if c and t2[f]==1 and s[f]==0 and not n.startswith('coal')]
      s=r.choice(u)[1]
  return worst,w
if __name__=='__main__':
  L=int(sys.argv[1]);b=max((play(L,i) for i in range(6)),key=lambda x:x[0]);t,lag,S,s=b[1]
  print('start lag',L,'most lag - S - 20q - phase:',b[0],'(A allows 30) at tick',t,'lag',lag,'S',S,' '.join('%s%d/%d'%(x,s[x],s['p'+x]) for x in 'abcdef'),'q',s['q'])
