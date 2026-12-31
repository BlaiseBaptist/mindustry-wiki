import subprocess,sys,resource,time
t=time.time()
try:
    r=subprocess.run(['/opt/t/bend/bin/bend',sys.argv[1],'--verdict'],capture_output=True,text=True,timeout=float(sys.argv[2])); o=(r.stdout+r.stderr)[-400:]
except subprocess.TimeoutExpired: o='TIMEOUT'
print(sys.argv[1],round(time.time()-t),'s',resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss//1024,'MB',o.strip())
