import re,collections,sys
S='/tmp/claude-0/s/026056555179/scratchpad/'
def boxes(D):
    s=open(S+f'V{D}.bend').read(); out=[]
    for m in re.finditer(r'^def box(\d+)\(\).*?\n  \[(.*?)\]\n\n',s,re.S|re.M):
        rows=re.findall(r'B\.Mask\{\[(.*?)\], \[(.*?)\], \[(.*?)\], \[(.*?)\], \[(.*?)\]\}',m[2]); out.append([[c.replace('B.','').replace('Game.','').replace('{}','') for c in r] for r in rows])
    return out
if __name__=='__main__':
    for D in 'BC':
        b=boxes(D); print(D,len(b)); c=collections.Counter(); 
        for x in b:
            for r in x: c[r[0]]+=1
        print(c)
        c=collections.Counter(tuple(sorted(re.sub(r'[\d{},].*','',r[0]) if not r[0].startswith('Link') else r[0] for r in x)) for x in b)
        for k,v in c.most_common(60): print(v,k)
