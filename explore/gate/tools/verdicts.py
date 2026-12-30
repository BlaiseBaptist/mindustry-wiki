# parallel verdicts on prefixes of a file: vf.py FILE [n]
import subprocess,re,sys,os,time,concurrent.futures as cf
p=sys.argv[1]; n=int(sys.argv[2]) if len(sys.argv)>2 else 4
t=open(p).read(); d=os.path.dirname(p)
idx=[m.start() for m in re.finditer(r'^def ',t,re.M)]+[len(t)]
def run(k):
    f=f'{d}/zzv{k}.bend'; open(f,'w').write(t[:idx[k]]); a=time.time()
    r=subprocess.run(['bend',f,'--verdict'],capture_output=True,text=True); os.remove(f)
    return k,(r.stdout+r.stderr)[:300],time.time()-a
N=len(idx)-1
with cf.ThreadPoolExecutor(4) as ex:
    for k,o,s in ex.map(run,[N*(i+1)//n for i in range(n)]): print(k,round(s),re.findall(r'def (\w+)',t[:idx[k]])[-1],o.replace('\n',' | '),flush=True)
