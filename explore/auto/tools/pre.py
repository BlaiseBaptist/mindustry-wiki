# check prefixes of a file in parallel, print the first definition that fails
import re,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
f=sys.argv[1]; back=int(sys.argv[2]) if len(sys.argv)>2 else 10
s=open(f'model/{f}.bend').read()
cut=[m.start() for m in re.finditer(r'^(?:def|law|type) ',s,re.M)]+[len(s)]
def ok(n):
    g=f'model/Zz{n}.bend'
    open(g,'w').write(s[:cut[n]])
    o=subprocess.run(f'. /tmp/env.sh; bend {g} --check-only; rm {g}',shell=True,capture_output=True,text=True)
    return n,'overflow' not in (o.stdout+o.stderr)
N=len(cut)-1
with ThreadPoolExecutor(4) as ex: r=dict(ex.map(ok,range(max(1,N-back),N+1)))
bad=[n for n in sorted(r) if not r[n]]
print(s[cut[bad[0]-1]:cut[bad[0]-1]+200] if bad else 'none')
