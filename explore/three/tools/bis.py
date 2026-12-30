import re,subprocess,sys,os
f=sys.argv[1]; s=open(f).read(); d=os.path.dirname(os.path.abspath(f))
idx=[m.start() for m in re.finditer(r'^(?:def|law|type) ',s,re.M)]+[len(s)]
t=f'{d}/ZzTmp{os.getpid()}.bend'
def ok(n):
    open(t,'w').write(s[:idx[n]]); r=subprocess.run(['/opt/t/bend/bin/bend',t,'--verdict'],capture_output=True,text=True,timeout=60); return 'overflow' not in r.stdout+r.stderr
try:
    lo,hi=1,len(idx)-1
    if ok(hi): print('no overflow')
    else:
        while hi-lo>1:
            m=(lo+hi)//2
            if ok(m): lo=m
            else: hi=m
        print(s[idx[hi-1]:idx[hi-1]+300])
finally: os.path.exists(t) and os.remove(t)
