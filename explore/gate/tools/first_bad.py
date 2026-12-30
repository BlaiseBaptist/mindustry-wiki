import subprocess,re,sys,os
S='/tmp/claude-0/s/650155330408/scratchpad/'; G='/home/user/mindustry-wiki/explore/gate/gen/'
ps=sys.argv[1:]
base=open(G+"ghead.bend").read()+''.join(open(G+p+'.bend').read() for p in ps[:-1]); t=open(G+ps[-1]+'.bend').read()
idx=[m.start() for m in re.finditer(r'^def ',t,re.M)]+[len(t)]
def bad(k):
    f='/home/user/mindustry-wiki/model/zzb.bend'; open(f,'w').write(base+t[:idx[k]])
    r=subprocess.run(['bend',f,'--check-only'],capture_output=True,text=True); os.remove(f)
    return 'ALL PROOFS' not in r.stdout+r.stderr
lo,hi=0,len(idx)-1
while hi-lo>1:
    m=(lo+hi)//2
    if bad(m): hi=m
    else: lo=m
print(t[idx[lo]:idx[lo+1]][:2500])
