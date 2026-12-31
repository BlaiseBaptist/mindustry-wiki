# The largest a that the scan of FloorTouch.limit passes: python3 least.py SIDE POWER(0/1) PORTS DEEP(0/1) N START
# Works only inside its own temporary file in model/, which it removes.
import subprocess,sys,os
side,power,ports,deep,n,a=map(int,sys.argv[1:])
model=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','model')
B=['False{}','True{}']
f=os.path.join(model,f'FloorTmp_{side}_{power}_{ports}_{deep}_{n}.bend')
def ok(a):
    open(f,'w').write(f'import Base\nimport ./FloorTouch.bend as T\n\ndef t() -> T.Clean(T.Job{{{side-1}n, {B[power]}, {ports}n, {B[deep]}}}, {n}n, {a}n):\n  {{==}}\n')
    r=subprocess.run(['bend',os.path.basename(f),'--check-only'],cwd=model,capture_output=True,text=True,timeout=100)
    return 'ALL PROOFS CHECK' in r.stdout+r.stderr
try:
    best=None
    while ok(a):
        best=a; a+=1
    print(side,power,ports,deep,'n',n,'least',best,flush=True)
except subprocess.TimeoutExpired:
    print(side,power,ports,deep,'n',n,'least >=',best,'(next took over 100 s)',flush=True)
finally:
    os.path.exists(f) and os.remove(f)
