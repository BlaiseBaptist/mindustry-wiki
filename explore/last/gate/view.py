import sys,re
o=open(sys.argv[1]).read(); step=int(sys.argv[2]) if len(sys.argv)>2 else 1
print(o.split('\n')[0])
o=re.sub(r'(?:\.\./)*model/\w+\.','',o)
i=o.index('Site{'); tl=re.findall(r'Tile\{(\w+)\{\}, (\d+)n, (\d+)n, (?:\w+\.)?(\w+)\{\}',o[:o.index('Live{')])
def split(s):
    out=[];d=b=0
    for k,c in enumerate(s):
        if c in '{[(':d+=1
        elif c in '}])':d-=1
        elif c==',' and d==0: out.append(s[b:k].strip()); b=k+1
    return out+[s[b:].strip()]
body=o[o.index('\n')+1:].strip(); box=split(body[body.index('{')+1:-1]); states=split(box[2][1:-1])
for k,t in enumerate(tl): print(k,*t,end=' | ')
print()
print(split(split(box[1][box[1].index('{')+1:-1])[0][6:-1])[1])
S=lambda c:{'Smelt':lambda a:'%s/%s/%s p%s'%tuple(x.rstrip('n') for x in a[:3]+[str(round(int(a[3])/2**24*1,0)) if len(a[3])>4 else a[3]]),'Stock':lambda a:'s%sc%si%s'%tuple(x.rstrip('n') for x in a[:3]),'Held':lambda a:'H'+a[0][5:10],'Belt':lambda a:'B'+re.sub(r'\{\}|\d{3,}','',a[0]),'Lift':lambda a:'U','Flips':lambda a:'G','Lanes':lambda a:'X'}.get(c[:c.index('{')],lambda a:'-')(split(c[c.index('{')+1:-1]))
for n,s in enumerate(states):
    f=split(s[s.index('{')+1:-1])
    if n%step==0: print(n,' '.join('%d:%s'%(k,S(c)) for k,c in enumerate(split(f[0][1:-1])) if not S(c) in('-','G','U')),'L',f[2],f[5][0])
