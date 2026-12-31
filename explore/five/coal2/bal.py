"""bal.py: my balance facts (l5.json: P ER EH RH) in the coordinates of rules.py, with chosen constants: eHR eH eR rH"""
import sys,keep,facts as f,rules as r
from z3 import *
def bal(s,c):
    h,q,e=s['yh'],s['yr'],f.Y(s,'e'); R=f.Y(s,'r')
    g=8*(s['u6']-r.mn(s['x8'],s['u6'])); x=s['x8']
    if len(c)==5: return [('eHR',2*e-h-q+2*x-g<=c[0]),('eH',e-h+x-g<=c[1]),('eR',e-q+x-g<=c[2]),('rH',R-h+x<=c[3]),('hR',f.Y(s,'h')-R<=c[4])]
    return [('eHR',2*e-h-q+c[1]*s['x8']-c[2]*s['u6']<=c[0]),('eH',e-h+c[4]*s['x8']-c[5]*s['u6']<=c[3]),('eR',e-q+c[4]*s['x8']-c[5]*s['u6']<=c[3]),('rH',R-h+c[7]*s['x8']-c[8]*s['u6']<=c[6])]
if __name__=='__main__':
    for c in eval(sys.argv[1]):
        def inv(s): return [('rest',f.rest(s))]+bal(s,c)
        print(c,flush=True); keep.run(inv,10,int(sys.argv[2]),['eHR','eH','eR','rH','hR'])
