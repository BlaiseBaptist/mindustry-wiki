# shape.py FILES: for each print, every unset unloader with the smelters it touches, and what each smelter touches.
import json,sys,os
for f in sys.argv[1:]:
    t=json.load(open(f)); T=t['tiles']; g={}
    for i,b in enumerate(T):
        n=2 if b['block']=='silicon-smelter' else 1
        for dx in range(n):
            for dy in range(n): g[b['x']+dx,b['y']+dy]=i
    name={}; k=0
    for i,b in enumerate(T):
        if b['block']=='silicon-smelter': name[i]='ABCDE'[k];k+=1
        else: name[i]={'unloader':'u' if b.get('item') is None else 'w','conveyor':'c','titanium-conveyor':'t','phase-conveyor':'p','bridge-conveyor':'b','underflow-gate':'O','overflow-gate':'o','power-node':'N','sorter':'s','inverted-sorter':'i','junction':'j','router':'r'}.get(b['block'],'?')
    print('==',os.path.basename(f),'cost',t.get('cost'),[(i['item'],i['x'],i['y'],i['from']) for i in t['inlets']])
    W=max(x for x,y in g)+1;H=max(y for x,y in g)+1
    for y in range(H-1,-1,-1): print('  ',' '.join(name.get(g.get((x,y)),'.') for x in range(W)))
    for i,b in enumerate(T):
        if name[i] in 'u' : 
            s={name[g[p]] for p in [(b['x']+1,b['y']),(b['x']-1,b['y']),(b['x'],b['y']+1),(b['x'],b['y']-1)] if p in g}
            print('   unset at',(b['x'],b['y']),'touches',sorted(s))
