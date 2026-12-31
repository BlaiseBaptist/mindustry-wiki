# with the lag capped at CAP: which visits still raise a line above CAP (or another line above a given value), and how much room each line leaves
import lfp3,os,sys,numpy as np
if __name__=='__main__':
  K,cu,res=lfp3.run();SC=lfp3.SC;A=np.array(cu.A);w=lfp3.IX[sys.argv[1].replace('-','')];v=int(sys.argv[2]);seen={}
  o=[j for j in np.argsort(-cu.d[:,w]) if cu.d[j,w]>v]
  for j in o:
    e,st,lam=cu.I[j]
    key=(e,tuple(st[x]//4 for x in 'abcdef'))
    if key in seen or len([k for k in seen if k[0]==e])>=3: continue
    seen[key]=1;P=lfp3.P;room=(SC*np.array(K)-A[j])//SC-cu.lag[j]
    b=sorted((int(r),lfp3.W_[i] or '-') for i,r in enumerate(room) if A[j][i]>-10**5)[:4]
    print('%d %-6s lag %d lam %d '%(cu.d[j,w],e,cu.lag[j],lam)+' '.join('%s%d/%d'%(x,st[x],st['p'+x]) for x in 'abcdef')+' '+' '.join('%s=%d'%(x,st[x]) for x in P['V'] if x not in P['N'] and x[0] not in 'pf' and x!='lag')+' unv '+''.join(f[1] for f in P['F'] if st[f]==0),' room',b)
