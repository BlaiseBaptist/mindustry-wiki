import os,sys,re,collections
sys.path.insert(0,os.environ['CHEAP']); import set_sorter as V
g=collections.defaultdict(list)
for l in open('all.txt'):
    if not l.startswith('none'): continue
    l=l[41:].rstrip(); h,u=l.rsplit('| under ',1); u=set(map(int,re.findall(r'\d+',u)))
    w,t,p,_=V.parse(h.rstrip().rstrip('|'),None)
    sp=V.trail(w,t,p,u,3,39) is not None; late=V.trail(w,t,p,u,3,9999)
    outs=tuple(j for j,d,v in p if v==4); ins=tuple((j,'cs'[v-1]) for j,d,v in p if v!=4)
    name=' '.join(k+(''.join('('+x+')' for x in a[:1]) if k in('Sort','Unl') else '')+('u' if k=='Gate' and j in u else 'o' if k=='Gate' else '') for j,(k,a) in enumerate(t))
    g['split' if sp else 'none'].append((w,name,outs,ins,late))
for k in g:
    print('==',k,len(g[k])); c=collections.Counter(g[k])
    for x,n in sorted(c.items(), key=str): print(n,x)
