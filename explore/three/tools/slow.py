"""slow.py FILE [LIMIT]: the first definition with which the check takes over LIMIT seconds."""
import re,subprocess,sys,os
f=sys.argv[1]; L=int(sys.argv[2]) if len(sys.argv)>2 else 12
s=open(f).read(); d=os.path.dirname(os.path.abspath(f))
idx=[m.start() for m in re.finditer(r'^(?:def|law|type) ',s,re.M)]+[len(s)]
t=f'{d}/ZzTmp{os.getpid()}.bend'
def ok(n):
    open(t,'w').write(s[:idx[n]])
    try: r=subprocess.run(['/opt/t/bend/bin/bend',t,'--verdict'],capture_output=True,text=True,timeout=L); return True
    except subprocess.TimeoutExpired: return False
try:
    lo,hi=1,len(idx)-1
    while hi-lo>1:
        m=(lo+hi)//2
        if ok(m): lo=m
        else: hi=m
    print(s[idx[hi-1]:idx[hi-1]+300])
finally: os.path.exists(t) and os.remove(t)
