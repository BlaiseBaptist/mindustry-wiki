"""Text drawing to print JSON. draw.py FILE.txt ASK OUT.json
Lines from the top; letters are smelters (2x2). Marks: 1 coal inlet, 2 sand inlet (phase ends, side = the edge),
> ^ < v titanium, } n { u armored, ) ' ( , conveyor, + junction, s c i sorter sand/coal/silicon, / % ! inverted,
o overflow, w underflow, r router, * node, 7 silicon unloader, 8 unloader, 5 6 unloader sand/coal, e phase end, . empty.
Belts that point out and any other block on a line 'out x,y side' are outlets. 'link x,y x,y' makes a linked phase conveyor."""
import json,sys
B={'>':('titanium-conveyor',0),'^':('titanium-conveyor',1),'<':('titanium-conveyor',2),'v':('titanium-conveyor',3),
'}':('armored-conveyor',0),'n':('armored-conveyor',1),'{':('armored-conveyor',2),'u':('armored-conveyor',3),
')':('conveyor',0),"'":('conveyor',1),'(':('conveyor',2),',':('conveyor',3)}
I={'s':('sorter','sand'),'c':('sorter','coal'),'i':('sorter','silicon'),'/':('inverted-sorter','sand'),'%':('inverted-sorter','coal'),'!':('inverted-sorter','silicon'),
'5':('unloader','sand'),'6':('unloader','coal'),'7':('unloader','silicon')}
P={'+':'junction','o':'overflow-gate','w':'underflow-gate','r':'router','8':'unloader','e':'phase-conveyor','p':'phase-conveyor','b':'bridge-conveyor'}
def make(text,ask,name='hand'):
    L=[l for l in text.strip('\n').split('\n')]
    ex=[l.split() for l in L if l.startswith(('out ','link ','in '))]
    g=[l for l in L if l and not l.startswith(('out ','link ','in ','#'))][::-1]
    h,w=len(g),len(g[0]); assert all(len(r)==w for r in g),[len(r) for r in g]
    sides=lambda x,y:[s for s,b in zip(('east','north','west','south'),(x==w-1,y==h-1,x==0,y==0)) if b]
    pt=lambda s:tuple(map(int,s.split(',')))
    T=[];seen={};ins=[];outs=[];nodes=[]
    link={pt(e[1]):pt(e[2]) for e in ex if e[0]=='link'}
    side={pt(e[1]):e[2] for e in ex if e[0]=='in'}
    for y in range(h):
        for x in range(w):
            c=g[y][x]
            if c=='.':continue
            t=dict(block=None,x=x,y=y,rot=0)
            if c.isupper():
                if c in seen: 
                    assert (x-seen[c][0],y-seen[c][1]) in ((1,0),(0,1),(1,1)),c
                    continue
                seen[c]=(x,y); t['block']='silicon-smelter'
            elif c in '12':
                t['block']='phase-conveyor'
                ins.append(dict(item='coal' if c=='1' else 'sand',x=x,y=y,rate=ask*int(c),**{'from':side.get((x,y),(sides(x,y)or['?'])[0])}))
            elif c in B:
                t['block'],t['rot']=B[c]
                s=('east','north','west','south')[t['rot']]
                if s in sides(x,y): outs.append(dict(x=x,y=y,side=s))
            elif c in I: t['block'],t['item']=I[c]
            elif c=='*': t['block']='power-node'; nodes.append(t)
            else: t['block']=P[c]
            if (x,y) in link: t['to']=list(link[x,y])
            T.append(t)
    outs+=[dict(x=pt(e[1])[0],y=pt(e[1])[1],side=e[2]) for e in ex if e[0]=='out']
    need=[t for t in T if t['block']=='silicon-smelter' or 'to' in t]
    # A node links what it can reach (from its centre to the target's edge, under 6). The next node links one thing that has power too.
    size=lambda t:2 if t['block']=='silicon-smelter' else 1
    def gap2(n,t):
        g=lambda c,lo:max(2*lo-c,c-2*(lo+size(t)),0)
        return g(2*n['x']+1,t['x'])**2+g(2*n['y']+1,t['y'])**2
    touch=lambda n,t:(t['x']-1<=n['x']<=t['x']+size(t) and t['y']<=n['y']<t['y']+size(t)) or (t['x']<=n['x']<t['x']+size(t) and t['y']-1<=n['y']<=t['y']+size(t))
    lit=[]
    for i,n in enumerate(nodes):
        n['links']=[]
        if i and not any(touch(n,t) for t in lit):
            near=[t for t in nodes[:i]+lit if gap2(n,t)<144]
            if near: n['links'].append([near[0]['x'],near[0]['y']])
            else: print('node apart',n['x'],n['y'],file=sys.stderr)
        rest=[]
        for t in need:
            if touch(n,t): lit.append(t); continue
            if len(n['links'])<9 and gap2(n,t)<144: n['links'].append([t['x'],t['y']]); lit.append(t)
            else: rest.append(t)
        need=rest
    if need: print('no power:',[(t['x'],t['y']) for t in need],file=sys.stderr)
    # smelters first, node last
    return dict(name=name,tiles=T,inlets=sorted(ins,key=lambda i:i['item']),outlets=outs,nodes=[[nodes[0]['x'],nodes[0]['y']]],want=ask)
if __name__=='__main__':
    d=make(open(sys.argv[1]).read(),float(sys.argv[2]),sys.argv[3].split('/')[-1][:-5])
    json.dump(d,open(sys.argv[3],'w'),indent=1)
