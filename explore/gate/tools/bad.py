# tools/bad.py FILE: the first law of a model file that doesn't check, by bisection.
import subprocess,re,sys,os
f=sys.argv[1]; t=open(f).read(); z=os.path.join(os.path.dirname(os.path.abspath(f)),'zzbad.bend')
idx=[m.start() for m in re.finditer(r'^def ',t,re.M)]+[len(t)]
def bad(k):
    open(z,'w').write(t[:idx[k]]); r=subprocess.run(['bend',z,'--check-only'],capture_output=True,text=True); os.remove(z)
    return 'ALL PROOFS' not in r.stdout+r.stderr
lo,hi=0,len(idx)-1
while hi-lo>1:
    m=(lo+hi)//2
    if bad(m): hi=m
    else: lo=m
print(lo,len(idx)-1,t[idx[lo]:idx[lo+1]][:2500])
