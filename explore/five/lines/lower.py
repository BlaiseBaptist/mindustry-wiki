"""lower.py IN.json STEP FLOOR SECONDS: lowers K (with JC and JA) by STEP, repairs with cegis.py, and so on; keeps lines-K.json of each K that passes Z3."""
import json,sys,subprocess,os,time
src,step,floor,secs=sys.argv[1],float(sys.argv[2]),float(sys.argv[3]),float(sys.argv[4]); S='/tmp/claude-0/s/884342284361/scratchpad/lines/'; t0=time.time(); d=json.load(open(src))
sl=['C%s<%d'%(x,c) for x in 're' for c in (200,240,280,320)]; m1=['m1c<20','m1c<30','m1c<40','m1c<60','m2c<20','m2c<40','m2c<60','m2c<70','m2c<100','m2c<80','m1c<80','m2c<0']
d['free']={'JB':sl+['Ca','Ca<320','~fa','~fr','~fe','m1c<40','m2c<40','R6c','~f6','R8c','~f8','1'],'JBa':sl+['~fr','~fe','R8c','~f8','1'],'JBe':['Ca','Ca<320','R6c','~f6','1'],'CI':['1'],'JC':m1+['1','R8c','~f8'],'JA':['1','Ca<40','Ca<80','R6c','~f6','~fa'],'JL':['1'],'JD':m1+['1','R8c','~f8']}
while time.time()-t0<secs:
    K=d['lines']['K']['1']-step
    if K<floor: break
    for k in ('K','JC','JA','JD'): d['lines'][k]['1']-=step
    a,b,l=S+'low-in.json',S+'low-out.json',S+'low-%d.log'%K; json.dump(d,open(a,'w'))
    for turn in range(4):
        subprocess.run([sys.executable,'-u','cegis.py',a,b,'420'],stdout=open(l,'a'),env=dict(os.environ,SANDFREE='1',LSMAX=str(int(K-131)),MARGIN='.05',PRE='2400',STEP='.05',REG='.02'))
        ok='NOTHING BREAKS' in open(l).read(); a=b
        if ok: break
    print(K,'passes' if ok else 'open','%.0fs'%(time.time()-t0),flush=True); d=json.load(open(b))
    if not ok: break
    json.dump(d,open('lines-%d.json'%K,'w'),indent=1)
