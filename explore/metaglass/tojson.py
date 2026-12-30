# tojson.py NAME K [WANT] < one layout line  -> prints/NAME.json
import re,sys,json,math
D=[(1,0),(0,1),(-1,0),(0,-1)]; SIDE=['east','north','west','south']; IT=['sand','lead','metaglass',None]
def parse(line,name,want=None):
    line=line.strip().split(': [(',1); line='[('+line[1]
    a,b,c=(line.split('; ')+[''])[:3]
    kilns=[tuple(map(int,p)) for p in re.findall(r'\((\d+), (\d+)\)',a)]
    want=want or 2*len(kilns)
    cells=re.findall(r'\((\d+), (\d+)\)=(\w+)(?:\(([^)]*)\))?',b)
    xy=[(int(x),int(y)) for x,y,_,_ in cells]
    tiles=[dict(block='kiln',x=x,y=y,rot=0) for x,y in kilns]; inert=[]
    for (x,y),(_,_,k,ar) in zip(xy,cells):
        ar=ar.split(', ') if ar else []
        t=dict(block=None,x=x,y=y,rot=0)
        if k=='Inert': inert.append((x,y)); continue
        if k=='Belt': t['block']=['conveyor','titanium-conveyor','armored-conveyor'][int(ar[0])]; t['rot']=int(ar[1])
        elif k=='Plast': t['block']='plastanium-conveyor'; t['rot']=int(ar[0])
        elif k in('Junction','Router'): t['block']=k.lower()
        elif k in('End','Link'):
            t['block']='phase-conveyor' if ar[0]=='true' else 'bridge-conveyor'
            if k=='Link': t['to']=list(xy[int(ar[1])])
        elif k=='Sorter': t['block']='inverted-sorter' if ar[0]=='true' else 'sorter'
        elif k=='Gate': t['block']='underflow-gate' if ar[0]=='true' else 'overflow-gate'
        elif k=='Unloader': t['block']='unloader'
        elif k=='Quarter':
            if ar[0]!='0': continue
            t['block']='distributor'
        else: raise Exception(k)
        if k in('Sorter','Unloader'):
            i=IT[int(ar[-1])]
            if i: t['item']=i
        tiles.append(t)
    def reach(n,s):
        g=lambda c,lo:max(2*lo-c,c-2*(lo+2),0)
        return g(2*n[0]+1,s[0])**2+g(2*n[1]+1,s[1])**2<144
    n=next(n for n in inert if all(reach(n,s) for s in kilns))
    touch=lambda n,s:(s[0]-1<=n[0]<=s[0]+2 and s[1]<=n[1]<=s[1]+1) or (s[1]-1<=n[1]<=s[1]+2 and s[0]<=n[0]<=s[0]+1)
    need=[list(s) for s in kilns if not touch(n,s)]
    need+=[[t['x'],t['y']] for t in tiles if t['block']=='phase-conveyor' and 'to' in t]
    node=dict(block='power-node',x=n[0],y=n[1],rot=0); 
    node['links']=need
    tiles.append(node)
    ins,outs=[],[]
    for x,y,s,u in re.findall(r'\((\d+), (\d+)\)([ENWS]):(\w+(?:\(\d\))?)',c):
        x,y=int(x),int(y); d='ENWS'.index(s)
        if u=='Out': outs.append(dict(x=x,y=y,side=SIDE[d])); continue
        m=re.match(r'(Push|Link)\((\d)\)',u)
        ins.append(dict(item=IT[int(m[2])],x=x,y=y,**{'from':SIDE[d]},rate=want))
    ins.sort(key=lambda i:i['item'])
    w=max(max(x for x,_ in kilns)+2,max(x for x,_ in xy)+1); h=max(max(y for _,y in kilns)+2,max(y for _,y in xy)+1)
    return dict(name=name,tiles=tiles,inlets=ins,outlets=outs,nodes=[list(n)],want=want)
if __name__=='__main__':
    j=parse(sys.stdin.readline(),sys.argv[1]); json.dump(j,open(f'prints/{sys.argv[1]}.json','w'),indent=1)
