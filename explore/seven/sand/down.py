# From a set of constants that holds, lower the constant of the line for all three (S3) step by step: down.py SECONDS SEED OUT STEP
import sys,random,time,json
import numpy as np
import fitm as M
from multiprocessing import Pool
def main():
  T,sd,out,st=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3],int(sys.argv[4]);R=random.Random(sd)
  p=dict(M.P0,B0=1666,S3=1530,Ck=41,Ck2=1,u=0,q1=41,q=48,s1=70,pe=11,px=72,pz=15,pt=105,tm=126,te=48,tx=205,tz=83,tt=273,H=177,h=67)
  A=[];B=[];t0=time.time();it=0
  with Pool(2) as pool:
    while time.time()-t0<T:
      it+=1;r=[x for x in pool.map(M.job,[(n,p,it) for n in ['open']+list(M.EV)],chunksize=1) if x[1]]
      if not r:
        print('OK',p['S3'],it,'%.0fs'%(time.time()-t0),p,flush=True);json.dump(p,open(out,'w'));p=dict(p,S3=p['S3']-st)
      for x in r:
        if x[2]:A.append(x[2][0]);B.append(x[2][1])
      if not A: continue
      a,b=np.array(A,float),np.array(B,float);cur=M.score(a,b,p);best=(cur,p);t1=time.time()
      # small steps from where we are: random descent that takes equal steps too
      temp=20
      while best[0]>0 and time.time()-t1<min(6,2+len(A)/150):
        u=dict(p)
        for _ in range(R.choice([1,2,2,3,3,4,5])):
          k=R.choice([k for k in u if k!='S3']);u[k]+=R.choice([-1,1])*R.choice([1,1,2,3,5])
        if any(not(lo<=u[k]<=hi) for k,(lo,hi) in M.BOX.items()): continue
        c=M.score(a,b,u)
        if c<=cur or R.random()<np.exp((cur-c)/temp):p,cur=u,c
        if c<best[0]:best=(c,u)
        temp=max(2,temp*.999)
      p=best[1]
      if it%10==0: print(it,'%.0fs'%(time.time()-t0),p['S3'],len(r),'sum %.1f'%(sum(x[1] for x in r)/40),len(A),'pool %.1f'%(best[0]/40),flush=True)
if __name__=='__main__': main()
