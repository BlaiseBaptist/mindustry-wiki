import os
os.environ.update(MOD='sets14',SET='ce=0 aq=25 bp=2',MORE='e',FUL='');import lfp3
P=lfp3.P;s={v:1 if v[0]=='f' and len(v)==2 else 0 for v in P['V']}
s.update(a=0,b=0,c=2,pc=6,d=9,pd=39,e=9,pe=1,f=10,pf=11,o=9,ws=2,ds=1,bo=0,q=0,t=1,kS=6,uS=4,kT=6,uT=4,lag=607)
for lam in (0,6):
  P['LAM']=lam;t=P['events'](s,550,P['ORD'])['tick0'][1]
  for n,x in (('pre',s),('post',t)):
    e,q=P['excess'](x);print(lam,n,'A',e['A'][0]/12,'O',e['O'],'ph',q['ph'],'bonus',P['bonus'](q),'gift',P['gift'](x),'q',x['q'],'lag-S',q['lag']-q['S'],'full',P['full'](x,q))
