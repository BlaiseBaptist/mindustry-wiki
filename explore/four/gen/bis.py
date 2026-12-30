# find the first definition at which a file stops checking, four cuts at a time
import re,subprocess,sys,os
from concurrent.futures import ThreadPoolExecutor as P
f=sys.argv[1]; s=open(f'model/{f}.bend').read()
st=[m.start() for m in re.finditer(r'^(?:def|law|type) ',s,re.M)]; st.append(len(s))
nm=[re.match(r'\w+ ([\w.]+)',s[a:a+80]).group(1) for a in st[:-1]]
def ok(k):
    n=f'model/zz_{f}{k}.bend'; open(n,'w').write(s[:st[k]])
    try: r=subprocess.run(['bend',n,'--check-only'],capture_output=True,text=True,timeout=100)
    except subprocess.TimeoutExpired: return k,False,'timeout'
    finally: os.remove(n)
    o=r.stdout+r.stderr
    return k,o.startswith('ALL PROOFS CHECK'),o
lo,hi=1,len(st)-1; last=''
while hi-lo>1:
    c=sorted({lo+(hi-lo)*i//4 for i in (1,2,3)}-{lo,hi}) or [lo+1]
    with P(3) as p: r=list(p.map(ok,c))
    good=[k for k,o,_ in r if o]; bad=[(k,t) for k,o,t in r if not o]
    if bad: hi,last=min(bad)
    lo=max([lo]+[k for k in good if k<hi])
print('first bad:',nm[hi-1]); print(last[:int(sys.argv[2]) if len(sys.argv)>2 else 1500])
