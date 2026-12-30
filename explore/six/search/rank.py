import re,margin
R=[]
for l in open('/root/w/six/pool.out'):
    n=l.split()[0]; p=re.findall(r'(\w+): least held at a full inlet: (\d+) to tick 6000, (\d+) after; most held when a smelter lacks it \(to tick 6000, after\): (\[\[.*?\]\])',l)
    r=[]
    for ore,a,b,s in p:
        s=eval(s); r.append((int(b)-max(x[1] for x in s), int(b), [x[1] for x in s]))
    if len(r)==2: R.append((min(r[0][0],r[1][0]),n,r))
R.sort(reverse=True)
for x in R[:9]:
    print(x); b=open(f'/root/w/six/pool/{x[1]}.txt').read().rstrip(); print(b); o,_=margin.marg(b); print([(k[1],[''.join(sorted(g)) for g in k[5]]) for k in o],'\n')
