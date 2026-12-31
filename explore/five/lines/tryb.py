"""tryb.py IN OUT LINE feature=value ..: set coefficients of a line, ask Z3 again, print what breaks and how much."""
import json,sys,cegis,cert,model as m,random
from multiprocessing import Pool
def one(a): r=cegis.many(a); return r[0],r[1],r[2],r[3],r[4]
if __name__=='__main__':
    d=json.load(open(sys.argv[1])); n=None
    for a in sys.argv[3:]:
        if '=' not in a: n=a
        else: k,v=a.split('='); d['lines'][n][k]=float(v)
    json.dump(d,open(sys.argv[2],'w'),indent=1)
    with Pool(4) as p: R=p.map(one,[(sys.argv[2],e,q,15,5,0,1) for e in m.events(m.st(''),m.st("'")) for q in list(d['lines'])+list(d['facts'])],chunksize=1)
    print([(e,q,s,round(w,3)) for e,q,s,w,_ in R if s!='unsat'] or 'NOTHING BREAKS')
