"""worst.py SET.json: the worst break of each event and line (a state each)."""
import sys,cegis,cert,model as m,feats as F
from multiprocessing import Pool
if __name__=='__main__':
    f=sys.argv[1]; L=cert.load(f)[0]; G=cert.load(f)[1]; ev=list(m.events(m.st(''),m.st("'"))); W=[(f,e,n,12,5,0,1) for e in ev for n in L]+[(f,e,n,12,5,0,1) for e,n in cert.caps(L)]
    with Pool(4) as p: R=p.map(cegis.many,W,chunksize=1)
    R=[r for r in R if r[2]!='unsat']; print(' '.join('%s/%s:%.1f'%(e,n,w) if s=='sat' else '%s/%s:?'%(e,n) for e,n,s,w,o in sorted(R,key=lambda r:-r[3])))
    for e,n,s,w,o in sorted(R,key=lambda r:-r[3])[:int(sys.argv[2]) if len(sys.argv)>2 else 12]:
        if o: print('%s/%s %.1f'%(e,n,w),F.say(o[-1]))
