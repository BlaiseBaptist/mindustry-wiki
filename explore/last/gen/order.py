import re,sys
def split(t):
    # chunks: each begins at preceding comment lines or def/type line
    lines=t.split('\n'); chunks=[];cur=[]
    for i,l in enumerate(lines):
        if re.match(r'(def|type|law) ',l):
            # pull trailing comment block from cur
            k=len(cur)
            while k and cur[k-1].startswith('#'): k-=1
            if cur[:k]: chunks.append(cur[:k])
            cur=cur[k:]+[l]
        elif l.startswith('#') and cur and cur[-1]=='' : 
            chunks.append(cur); cur=[l]
        else: cur.append(l)
    chunks.append(cur); return ['\n'.join(c) for c in chunks]
def order(t):
    ch=split(t); name={}
    for i,c in enumerate(ch):
        for m in re.finditer(r'^def ([\w.]+)\(',c,re.M): name[m[1]]=i
    out=[];state={}
    def go(i):
        if state.get(i): return
        state[i]=1
        body=ch[i]
        if re.search(r'^def ',body,re.M):
            for w in dict.fromkeys(re.findall(r'(?<![\w.])([a-zA-Z_][\w.]*)\(',body)):
                if w in name and name[w]!=i: go(name[w])
        out.append(ch[i])
    for i in range(len(ch)): go(i)
    return '\n'.join(out)
if __name__=='__main__':
    p=sys.argv[1]; t=open(p).read(); open(p,'w').write(order(t))
