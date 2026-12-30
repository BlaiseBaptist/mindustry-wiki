# dev copy of Last.bend with only the laws named here (and what they need)
import re,sys
t=open('/home/user/mindustry-wiki/model/Last.bend').read()
ch={}
for m in re.finditer(r'(?ms)^(?:def|type) ([\w.]+).*?(?=^(?:def|#|type) |\Z)',t): ch[m[1]]=m[0]
seen=[]
def deps(n):
    if n in seen: return
    seen.append(n)
    for w in set(re.findall(r'(?<![\w.])([A-Za-z_][\w.]*)',ch[n])):
        if w in ch and w!=n: deps(w)
for n in sys.argv[1:]: deps(n)
heavy=('Final.bend','SharedSize','Yield.bend','PortFacts','Place.bend','Inventory')
body='\n'.join(ch[n] for n in ch if n in seen)
imps=[l for l in t.split('\n') if l.startswith('import') and (not any(h in l for h in heavy) or re.search(r'\b'+l.split(' as ')[-1]+r'\.',body))]
print([l for l in imps if any(h in l for h in heavy)], len(seen))
open('/opt/dev/model/Last.bend','w').write('\n'.join(imps)+'\n\n'+body)
