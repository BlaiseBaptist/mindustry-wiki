import re,collections
import sys
from patterns import load
mov={'5':[(2,0),(8,0),(2,1),(5,1),(8,1)],'7':[(2,0),(8,0),(2,1),(7,1),(8,1)]}
D=[(1,0),(0,1),(-1,0),(0,-1)]
c=collections.Counter()
for n,rot,ks,ex,dry,w in load():
    M=mov[n]; pl={M[i]:int(re.search(r'(\d)\)',k)[1]) for i,k in enumerate(ks) if 'Plast' in k}
    f=lambda p:(p[0]+D[pl[p]][0],p[1]+D[pl[p]][1])
    lone=[p for p in pl if f(p) not in pl and all(f(o)!=p for o in pl)]
    alive=len(pl)-len(lone)
    # an end that links reach from both sides
    ends=[i for i in range(5) if len({M[j][0]<M[i][0] for j in range(5) if re.search(r'Span\(\w+, %d\)'%i,ks[j]) and M[j][1]==M[i][1]})==2]
    c[(n,'dry' if dry else 'leak','lone' if lone else '-','alive' if alive else '-','2sided' if ends else '-')]+=1
for k,v in sorted(c.items()): print(k,v)
