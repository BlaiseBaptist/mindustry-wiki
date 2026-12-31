import os,sys,re,json
sys.path.insert(0,os.environ['CHEAP']); import set_sorter as V
D=['east','north','west','south']; I={1:'coal',2:'sand',4:'silicon'}; out=open('twin.jsonl','w'); n=0
for l in open('all.txt'):
    if not l.startswith('none'): continue
    l=l[41:].rstrip(); h,u=l.rsplit('| under ',1); u=set(map(int,re.findall(r'\d+',u)))
    w,t,p,_=V.parse(h.rstrip().rstrip('|'),None)
    if V.trail(w,t,p,u,3,39) is None: continue
    pos,_s=V.strip(w); ts=[dict(block='silicon-smelter',x=x,y=0,rot=0) for x in V.OV[w]]; pw=[[x,0] for x in V.OV[w]]; node=None
    for j,(k,a) in enumerate(t):
        x,y=pos[j]; d=dict(x=x,y=y,rot=0)
        if k=='Inert': node=[x,y]; continue
        if k=='Hub': b='router'
        elif k=='Gate': b='underflow-gate' if j in u else 'overflow-gate'
        elif k=='Sort':
            s=int(a[0]); b='sorter' if s in(0,1,2,4) else 'inverted-sorter'; s=s if b=='sorter' else 7-s
            if s: d['item']=I[s]
        else:
            b='phase-conveyor' if a[0]=='true' else 'bridge-conveyor'
            if a[0]=='true': pw.append([x,y])
            if k=='Link': d['to']=list(pos[int(a[1])]); d['link']=d['to']
        d['block']=b; ts.append(d)
    ts.append(dict(block='power-node',x=node[0],y=node[1],rot=0,links=pw))
    link=[j for j in (4,5) if t[j][0]=='Link'][0]
    split=[j for j in (2,3) if t[j][0] in('Gate','Sort') and any(q[0]==j for q in p)][0]
    i3=[q[2] for q in p if q[0]==split and q[2]!=4][0]
    out.write(json.dumps(dict(name=f"{h.split('|')[1].strip()} {[q[:1]+q[2:] for q in p]} u{sorted(u)} S{pos[link][0]},{pos[link][1]} item{i3} dir{[q[1] for q in p if q[0]==split][0]}",tiles=ts,
      inlets=[dict(item=I[v],x=pos[j][0],y=pos[j][1],rate=11,**{'from':D[d]}) for j,d,v in p if v!=4],outlets=[dict(x=pos[j][0],y=pos[j][1],side=D[d]) for j,d,v in p if v==4],nodes=[node],want=4.55))+'\n'); n+=1
print(n)
