"""slack.py FILES: for every print, coal and sand on their own: the smelters fed without an unset unloader, and the least of
(guaranteed unloader moves into a set of the others) / (what the set uses), over all sets. 7.33 moves in 40 ticks, shared among items."""
import json,sys,itertools,os
D=[(1,0),(0,1),(-1,0),(0,-1)]; SD=['east','north','west','south']
def load(f):
    t=json.load(open(f)); T=t['tiles']; g={}; 
    n=0; name={}
    for i,b in enumerate(T):
        s=2 if b['block']=='silicon-smelter' else 1
        if s==2: name[i]='ABCDEFG'[n]; n+=1
        for a in range(s):
            for c in range(s): g[b['x']+a,b['y']+c]=i
    return t,T,g,name
def enter(T,g,name,p,d,item,res,seen,ports,src=False,depth=0):
    """item moving in direction d into cell p; src: from a linked end"""
    q=g.get(p)
    if q is None:
        return
    if q in name: res.add(name[q]); return
    b=T[q]; k=b['block']; it=b.get('item')
    if (q,d) in seen: return
    seen.add((q,d))
    go=lambda e: enter(T,g,name,(p[0]+D[e][0],p[1]+D[e][1]),e,item,res,seen,ports)
    if k in('sorter','inverted-sorter'):
        if (it==item)!=(k!='sorter'): go(d)
        else: go((d+1)%4); go((d+3)%4)
    elif 'flow-gate' in k:
        for e in (d,(d+1)%4,(d+3)%4): go(e)
    elif k=='phase-conveyor' or k=='bridge-conveyor':
        if b.get('to'):
            enter(T,g,name,tuple(b['to']),d,item,res,seen,ports,True) 
        elif src:
            for e in range(4): go(e)
    elif 'conveyor' in k:
        if b['rot']!=(d+2)%4: go(b['rot'])
    elif k=='junction': go(d)
    elif k=='router': [go(e) for e in range(4)]
def main(f):
    t,T,g,name=load(f); W=max(x for x,y in g)+1; H=max(y for x,y in g)+1
    out=[]; ok=9
    for item,need in(('coal',1),('sand',2)):
        i=[i for i in t['inlets'] if i['item']==item][0]; res=set(); d=(SD.index(i['from'])+2)%4
        q=T[g[i['x'],i['y']]]
        enter(T,g,name,(i['x'],i['y']),d,item,res,set(),None,'phase' in q['block'] or 'bridge' in q['block'])
        U=[]
        for b in T:
            if b['block']=='unloader' and b.get('item') in (None,item):
                p=(b['x'],b['y']); tch=set(); silout=False; fr=set()
                for e in range(4):
                    r=(p[0]+D[e][0],p[1]+D[e][1]); q=g.get(r)
                    if q in name: fr.add(name[q]); tch.add(name[q])
                    else: enter(T,g,name,r,e,item,tch,set(),None)
                    # silicon can go into any sorter, gate or belt
                    if q is not None and q not in name and T[q]['block'] in('sorter','inverted-sorter') and T[q].get('item')=='silicon': silout=True
                    if q is not None and q not in name and ('flow-gate' in T[q]['block'] or T[q]['block'] in ('conveyor','titanium-conveyor')): silout=True
                U.append((p,fr,tch,7.33 if b.get('item') else 7.33/(3 if silout else 2)))
        rest=[n for n in name.values() if n not in res]; best=9; arg=''
        for k in range(1,len(rest)+1):
            for S in itertools.combinations(rest,k):
                v=sum(u[3] for u in U if u[2]&set(S) and u[1]-set(S))/(need*k)
                if v<best: best,arg=v,''.join(S)
        out.append('%s direct %-5s least %.2f at %-4s %s'%(item,''.join(sorted(res)),best,arg,' '.join('%s>%s:%.2f'%(''.join(sorted(u[1])),''.join(sorted(u[2]-u[1])) or '=',u[3]) for u in U))); ok=min(ok,best)
    return ok,os.path.basename(f),out,t,g,T,name,W,H
R=[main(f) for f in sys.argv[1:]]; R.sort(key=lambda r:-r[0])
for r in R:
    if r[0]<1.0 and len(R)>50: continue
    print('%.2f %s\n    %s\n    %s'%(r[0],r[1],*r[2]))
