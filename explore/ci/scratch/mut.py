import random,re,subprocess,os,sys
S='/tmp/claude-0/s/093269218101/scratchpad'; own='/root/.bend/bendtt/6691443555349822/bendtt'; par=sys.argv[1]
t=open(S+'/rate.bendtt').read(); random.seed(5); env={**os.environ,'LEAN_STACK_SIZE_KB':'4194304'}
toks=[m for m in re.finditer(r'(?<![\w])\w+(?![\w])',t)]
r={}; diff=0
for i in range(40):
    a=random.choice(toks); b=random.choice(toks)
    while b.group()==a.group(): b=random.choice(toks)
    u=t[:a.start()]+b.group()+t[a.end():]; f=f'{S}/mut.bendtt'; open(f,'w').write(u)
    x,y=[subprocess.run([k,f],capture_output=True,text=True,env=env,timeout=60) for k in(own,par)]
    k=(x.returncode,y.returncode); r[k]=r.get(k,0)+1
    if x.stdout!=y.stdout: diff+=1
print('own,parallel exit codes:',r,'different text:',diff)
