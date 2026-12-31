"""q2.py LIM C k kap8 a0 SHOW: n <= C + min(a,a0) + mid + k lo - kap8 x8, lo and mid the two lowest of h r e (work not counted twice: y as in rules.py)"""
import sys,keep,settle as S,facts as f,back as bk,rules as r
from z3 import *
mx,mn=r.mx,r.mn
LIM,C,k,k8,a0,k6=map(float,sys.argv[1:7]); LIM=int(LIM); N=20
def srt(s):
    h,q,e=s['yh'],s['yr'],s['ye']; lo=mn(h,mn(q,e)); hi=mx(h,mx(q,e)); return lo,h+q+e-lo-hi,hi
def inv(s):
    q=lambda v:int(round(v*N)); lo,mid,hi=srt(s)
    I=[('rest',f.rest(s)),('lim',s['n']<=LIM),('count',s['n']<=r.T(s)),('due',bk.due(s)),('back',bk.fact(s,180,7,200,338)),('eHR',2*f.Y(s,'e')-s['yh']-s['yr']+10*s['x8']-8*s['u6']<=600)]
    I+=[('inlet',Or(S.Z(s)<=240,And(s['R']<=10,s['yl']+s['yh']+40*s['m']+8*s['u6']+8*s['u8']>=620+20*(s['R']+s['vk']))))]
    I+=[('Q',N*s['n']<=N*(mn(s['ya'],int(a0))+mid)+q(k)*lo+q(C)-q(k8)*s['x8']-q(k6)*s['x6'])]
    return I
if __name__=='__main__': keep.run(inv,10,int(sys.argv[7]),sys.argv[8].split(',') if len(sys.argv)>8 else ['Q'])
