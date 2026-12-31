# 4x3 prints for two weavers, after the 4x3 of two pyratite mixers without its coal: pair43.py OUT
import json, sys
C = sys.argv[1]
SB=[('sorter','sand'),('sorter','thorium'),('sorter','phase-fabric'),('inverted-sorter','sand'),('inverted-sorter','thorium'),('inverted-sorter','phase-fabric'),('overflow-gate',None),('underflow-gate',None)]
for s in SB:
  for at in ('north','west'):
    for a,b in (('thorium','sand'),('sand','thorium')):
      t=[{'block':'phase-weaver','x':2,'y':1,'rot':0},{'block':'phase-weaver','x':0,'y':0,'rot':0},{'block':'conveyor','x':2,'y':0,'rot':3},{'block':s[0],'x':0,'y':2,'rot':0},{'block':'overflow-gate','x':1,'y':2,'rot':0},{'block':'power-node','x':3,'y':0,'rot':0,'links':[[0,0]]}]
      if s[1]: t[3]['item']=s[1]
      r={'thorium':4.0,'sand':10.0}
      nm=f"{s[0][:3]}{(s[1] or '-')[:2]}-{at[0]}-{a[:2]}"
      json.dump({'name':nm,'tiles':t,'inlets':[{'item':a,'x':0,'y':2,'from':at,'rate':r[a]},{'item':b,'x':1,'y':2,'from':'north','rate':r[b]}],'outlets':[{'x':2,'y':0,'side':'south'}],'nodes':[[3,0]],'want':1},open(f'{C}/{nm}.json','w'))
