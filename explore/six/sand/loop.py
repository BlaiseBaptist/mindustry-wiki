# the loop that drives the lines up: for each line the last visit that raised it and the line that allowed the lag
import lfp3,os,sys
def show(cu,w,K=None):
  v,j,i,lag=cu.L[w];e,st,lam=cu.I[j];P=lfp3.P;n=lambda i:'cap' if i<0 else lfp3.W_[i] or '-'
  return '%-6s %4d <- %-6s from %-6s lag %d lam %d '%(n(w),v,e,n(i),lag,lam)+' '.join('%s%d/%d'%(x,st[x],st['p'+x]) for x in 'abcdef')+' '+' '.join('%s=%d'%(x,st[x]) for x in P['V'] if x not in P['N'] and x[0] not in 'pf' and x!='lag')+' unv '+''.join(f[1] for f in P['F'] if st[f]==0)
if __name__=='__main__':
  K,cu,res=lfp3.run();cu.L={}
  for w,v,j,i,lag in cu.H: cu.L[w]=(v,j,i,lag)
  seen=set()
  for w0 in list(cu.L):
    p=[];w=w0
    while w in cu.L and w not in p and w>=0: p.append(w);w=cu.L[w][2]
    if w in p:
      c=p[p.index(w):];k=frozenset(c)
      if k not in seen:
        seen.add(k);print('LOOP')
        for x in c: print('  ',show(cu,x))
