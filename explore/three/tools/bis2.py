# usage: bis2.py FILE FROM : which definitions from FROM on overflow the stack (first eight), three at a time
import re,subprocess,sys,os,concurrent.futures as cf
f,frm=sys.argv[1:3]; N=int(sys.argv[3]) if len(sys.argv)>3 else 8
s=open(f).read(); idx=[m.start() for m in re.finditer(r'^(?:def|law|type) ',s,re.M)]+[len(s)]
st=[i for i,x in enumerate(idx[:-1]) if re.match(r'(def|law|type) '+re.escape(frm)+r'\b',s[x:])][0]
def bad(n):
    t=f'model/ZzTmp{n}.bend'; open(t,'w').write(s[:idx[n]])
    r=subprocess.run(['/opt/t/bend/bin/bend',t,'--verdict'],capture_output=True,text=True); os.remove(t); return 'overflow' in r.stdout+r.stderr
ns=[n for n in range(st+1,st+1+N) if n<len(idx)]
with cf.ThreadPoolExecutor(3) as e:
    for n,b in zip(ns,e.map(bad,ns)): print(s[idx[n-1]:idx[n-1]+30].split('(')[0],b)
