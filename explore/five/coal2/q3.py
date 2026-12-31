"""q3.py LIM C m0 k8 k6 SHOW: n <= C + a + min(r,m0) + min(e,m0) - k8 x8 - k6 x6 (k in 1/20)"""
import sys,keep,rules as r
LIM=int(sys.argv[1]); C,m0,k8,k6=[float(x) for x in sys.argv[2:6]]; SH=int(sys.argv[6]); ONLY=sys.argv[7].split(',') if len(sys.argv)>7 else ['Q','count']
sys.argv=[sys.argv[0],str(LIM-104),str(LIM)]
import set4 as S
from z3 import *
mn=r.mn; N=20
def inv(s):
    I=[(n,g) for n,g in S.inv(s) if n[0]!='D' and n not in('Ll','stopl')]
    return I+[('Q',N*s['n']<=N*(int(C)+s['ya']+mn(s['yr'],int(m0))+mn(s['ye'],int(m0)))-int(k8*N)*s['x8']-int(k6*N)*s['x6'])]
if __name__=='__main__': keep.run(inv,10,SH,ONLY)
