"""q1.py LIM C beta h0 kap SHOW: n <= C + a + r + e - beta max(0,h-h0) - kap x8"""
import sys,keep,settle as S,facts as f,back as bk,rules as r
from z3 import *
LIM,C,be,h0,k8,p6=map(float,sys.argv[1:7]); LIM=int(LIM); N=20
def inv(s):
    q=lambda v:int(round(v*N))
    I=[('rest',f.rest(s)),('lim',s['n']<=LIM),('count',s['n']<=r.T(s)),('due',bk.due(s)),('back',bk.fact(s,180,7,200,338)),('eHR',2*f.Y(s,'e')-s['yh']-s['yr']+10*s['x8']-8*s['u6']<=600)]
    I+=[('inlet',Or(S.Z(s)<=240,And(s['R']<=10,s['yl']+s['yh']+40*s['m']+8*s['u6']+8*s['u8']>=620+20*(s['R']+s['vk']))))]
    I+=[('Q',N*s['n']<=N*(s['ya']+s['yr']+s['ye'])+q(C)-q(be)*r.mx(s['yh']-int(h0),0)-q(k8)*s['x8']+q(p6)*s['u6'])]
    return I
if __name__=='__main__': keep.run(inv,10,int(sys.argv[7]),['Q'])
