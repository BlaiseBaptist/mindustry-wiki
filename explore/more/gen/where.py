# finds the first def at which a file stops checking; 4 probes at a time
import re,sys,subprocess,os
from concurrent.futures import ThreadPoolExecutor
f=sys.argv[1]; flag=sys.argv[2:]; s=open(f).read(); B=os.environ['BEND']
bl=re.split(r"\n\n(?=\S)",s.strip("\n"))
def bad(i):
    p=f"model/zz_w{i}.bend"; open(p,'w').write("\n\n".join(bl[:i+1])+"\n")
    try: r=subprocess.run([B,p]+flag,capture_output=True,text=True,timeout=90); o=r.stdout+r.stderr
    except subprocess.TimeoutExpired: o="TIMEOUT"
    os.remove(p); return "ALL PROOFS CHECK" not in o
lo,hi=0,len(bl)-1
while lo<hi:
    q=sorted({lo+(hi-lo)*k//4 for k in range(0,4)}|{lo})[:4]
    with ThreadPoolExecutor(4) as e: r=list(e.map(bad,q))
    n=next((i for i,b in enumerate(r) if b),None)
    if n is None: lo=q[-1]+1
    else:
        hi=q[n]
        if n: lo=q[n-1]+1
print(hi,bl[hi][:300])
