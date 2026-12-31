import json,sys
R={'graphite-press':(['coal'],[2],'graphite',1,90),'kiln':(['lead','sand'],[1,1],'metaglass',1,30),'blast-mixer':(['pyratite','spore-pod'],[1,1],'blast-compound',1,80),'phase-weaver':(['thorium','sand'],[4,10],'phase-fabric',1,120)}
for f in sys.argv[2:]:
  for b,(t,n,m,g,T) in R.items():
    d=json.load(open(f)); mp={'coal':t[0],'sand':t[1] if len(t)>1 else None,'silicon':m}
    for x in d['tiles']:
        if x['block']=='silicon-smelter': x['block']=b
        if x.get('item'): x['item']=mp[x['item']]
    d['inlets']=[i for i in d['inlets'] if mp[i['item']]]
    for i in d['inlets']:
        k=i['rate']/(3 if i['item']=='sand' else 1.5); i['item']=mp[i['item']]; i['rate']=k*n[t.index(i['item'])]*60/T
    d['want']*=g*60/T/1.5
    json.dump(d,open(f"{sys.argv[1]}/{b}-{f.split('/')[-1]}",'w'))
