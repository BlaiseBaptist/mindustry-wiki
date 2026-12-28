import re,collections,sys
def load():
    for l in open(sys.argv[1]):
        n,rot,t,ex,dry,worst=re.match(r'\((\d), 0\) rot(\d+) \[(.*?)\] (\[\(.*\]) \| dry (\d+)/\d+ worst (\d+)',l).groups()
        ks=re.findall(r'\w+(?:\([^)]*\))?',t)
        ex=[(int(a),int(b),c) for a,b,c in re.findall(r'\((\d), (\d), (\w+(?:\(\d\))?)\)',ex)]
        yield n,int(rot),ks,ex,int(dry),int(worst)
if __name__=='__main__':
    c=collections.Counter(); left=collections.Counter()
    for n,rot,ks,ex,dry,w in load():
        if dry: c['dry']+=1; continue
        exits={a for a,_,x in ex if x=='Exit'}; ins={a for a,_,x in ex if x!='Exit'}
        def to(i):
            m=re.match(r'Span\((\w+), (\d+)\)',ks[i]); return None if not m or m[2]=='99' else int(m[2])
        E=lambda i: re.match(r'Span\(\w+, 99\)',ks[i])
        def chain(i):
            seen=set()
            while to(i) is not None and i not in seen: seen.add(i); i=to(i)
            return i
        inout=any(i in exits and not E(i) for i in ins)
        direct=any(to(i) is not None and chain(i) in exits and E(chain(i)) for i in ins)
        both=any(E(i) and i in exits for i in ins)
        k='inlet link->E exit' if direct else 'E both' if both else 'other'
        c[k]+=1
        if k=='other': 
            left[(n,' '.join(re.sub(r'Span\(\w+, (\d+)\)',lambda m:'E' if m[1]=='99' else 'S>'+m[1],x) for x in ks), str(ex))]+=1
    print(c); print(len(left))
    for k,v in list(left.items())[::40]: print(v,k)
