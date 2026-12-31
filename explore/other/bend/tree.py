import sys,time
from events import *;from prover import *
def primed(line,ch): return re.sub(r'[A-Za-z_]\w*',lambda m:m.group(0)+'_' if m.group(0) in ch else m.group(0),line)
def order(k,dj):
    I=inv();return sorted(dj,key=lambda d:0 if d==I.get(k) else 1 if d not in I.values() else 2)
def setup(n):
    ch,hy=events()[n];I=inv();disj=[];hyps=[]
    for k,d in I.items():
        if len(d)==1:hyps+=d[0]
        else:disj.append(d)
    for d in hy:
        if isinstance(d,tuple): hyps+=[primed(l,ch) for l in I[d[0]][0]];continue
        d=[[fix(l) for l in b] for b in d]
        if len(d)==1:hyps+=d[0]
        else:disj.append(d)
    hyps+=STOCK
    return ch,hyps,disj,{k:[[primed(l,ch) for l in b] for b in d] for k,d in I.items()}
if __name__=='__main__':
    for n in events():
        if len(sys.argv)>1 and not any(n.startswith(a) for a in sys.argv[1:]):continue
        t0=time.time();ch,hy,dj,goals=setup(n);w=Writer();r=[]
        for k,g in goals.items():
            if all(l in hy for b in g for l in b) and len(g)==1 or g in dj:continue
            try:t=prove(n+'_'+k,hy,order(k,dj),g)
            except SystemExit as x:print(str(x)[:1500]);r.append(k+' OPEN');continue
            m=len(w.out);emit(w,n+'_'+k,t,g);r.append('%s %d'%(k,len(w.out)-m))
        print('%-9s %5.1fs %s, %d chars'%(n,time.time()-t0,', '.join(r),sum(map(len,w.out))),flush=True)
