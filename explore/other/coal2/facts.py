"""facts.py: facts on where the coal lies, each kept by every event (Z3), without the lag. A tick costs nothing, and the clocks pay for each move.
Usage: facts.py '{"c1":520,..}' SHOW NAMES"""
import sys,json,keep,rules as r
from z3 import *
mx,mn=r.mx,r.mn
P=dict(c1=520,k8=10,p6=8,c2=330,k2=9,c3=330,c4=200,k4=9,p4=8)
def Y(s,x): return s['y'+x]-s['v'+x]
def rest(s): return And(Or(s['u8']<=1,s['x8']>=s['u8']+6),Or(s['u6']<=1,s['x6']>=s['u6']+12))
def bal(s,p=P):
    """E never far above H and R, none far above another: 8 and 6 only ever move from more to less"""
    h,q,e=s['yh'],s['yr'],Y(s,'e')
    return [('eHR',2*e-h-q+p['k8']*s['x8']-p['p6']*s['u6']<=p['c1']),('eH',e-h+p['k2']*s['x8']-8*s['u6']<=p['c2']),('eR',e-q+p['k2']*s['x8']-8*s['u6']<=p['c3']),
            ('rH',Y(s,'r')-h+p['k4']*s['x8']-p['p4']*s['u6']<=p['c4']),('hR',Y(s,'h')-q+p['k4']*s['x8']-p['p4']*s['u6']<=p['c4'])]
if __name__=='__main__':
    p={**P,**json.loads(sys.argv[1])}
    def inv(s): return [('rest',rest(s))]+bal(s,p)
    keep.run(inv,10,int(sys.argv[2]) if len(sys.argv)>2 else 10,sys.argv[3].split(',') if len(sys.argv)>3 else ['eHR','eH','eR','rH'])
