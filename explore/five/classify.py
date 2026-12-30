"""classify.py DIR: groups the prints of DIR by drawing, gates written as one letter, and shows the least cost of each group."""
import json,sys,glob,collections
C={'unloader':55,'inverted-sorter':4,'sorter':4,'phase-conveyor':32,'bridge-conveyor':12,'overflow-gate':6,'underflow-gate':6,'power-node':8,'router':3,'junction':3,'plastanium-conveyor':3,'conveyor':1,'titanium-conveyor':3,'armored-conveyor':3,'silicon-smelter':55}
def key(d):
    n=0;m={}
    for x in d['tiles']:
        if x.get('outside'): continue
        b=x['block'];it={'sand':'s','coal':'c','silicon':'i'}.get(x.get('item'),'')
        if b=='silicon-smelter':
            for a in (0,1):
                for c in (0,1): m[x['x']+a,x['y']+c]='SS'
            continue
        r='>^<v'[x.get('rot',0)]
        m[x['x'],x['y']]={'unloader':'U'+it,'inverted-sorter':'g'+('I'+it if it=='silicon' else 'I'+it),'sorter':'gS'+it,'phase-conveyor':'P'+(''.join(map(str,x['to'])) if x.get('to') else ''),'bridge-conveyor':'B'+(''.join(map(str,x['to'])) if x.get('to') else ''),'overflow-gate':'ov','underflow-gate':'un','power-node':'N','router':'R','junction':'J','plastanium-conveyor':'L'+r,'conveyor':'c'+r,'titanium-conveyor':'c'+r,'armored-conveyor':'c'+r}[b]
    return m
def cost(d): return sum(C[x['block']] for x in d['tiles'] if not x.get('outside'))
if __name__=='__main__':
    g=collections.defaultdict(list)
    for f in glob.glob(sys.argv[1]+'/*.json'):
        d=json.load(open(f));m=key(d)
        S=[(x['x'],x['y']) for x in d['tiles'] if x['block']=='silicon-smelter']
        us=tuple(sorted((k,v) for k,v in m.items() if v[0] in 'UPB'))
        g[tuple(sorted(S)),us,tuple((i['item'],i['x'],i['y'],i['from']) for i in d['inlets'])].append((cost(d),f,m,d))
    print(sum(map(len,g.values())),'prints',len(g),'groups')
    for k,v in sorted(g.items(),key=lambda z:min(z[1],key=lambda q:q[0])[0]):
        c,f,m,d=min(v,key=lambda q:q[0]);W=max(p[0] for p in m)+1;H=max(p[1] for p in m)+1
        n={}
        for i,(x,y) in enumerate(k[0]):
            for a in (0,1):
                for b in (0,1): n[x+a,y+b]='S%d'%(i+1)
        print(len(v),'cost',c,f.split('/')[-1],k[2],[(o['x'],o['y'],o['side']) for o in d['outlets']])
        for y in reversed(range(H)): print('   ',' '.join((n.get((x,y)) or m[x,y]).ljust(4) for x in range(W)))
