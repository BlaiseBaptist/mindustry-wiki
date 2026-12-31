"""near.py: exact facts of the inlet. q = R + vk, X = W + 5 max(q-8,0): only a jam raises X (else a tick keeps it, a coal that goes on takes 10 or more).
X >= 196: no coal went on since the last jam, which is at most 11-q ticks ago; X >= 186: one at most, 17-q ticks. Since then 8 took from H only if its clock x8 is still high, so also 6."""
import sys,keep,facts as f,back as bk,rules as r
from z3 import *
mx,mn=r.mx,r.mn
def q8(s): return mx(s['R']+s['vk'],8)
def X(s): return s['W']+5*(q8(s)-8)
def cap(s): return And(X(s)<=210+If(And(s['m']==3,s['vk']==1),5,0),Or(X(s)<=195,s['R']+s['vk']<=10+If(And(s['m']==3,s['vk']==1),1,0)),Or(X(s)<=185,s['R']+s['vk']<=15))
def times(s,k,N,t):   # how often 6 or 8 can have taken in the last t ticks (t <= 9): u > 0: last 5-u ticks ago, the one before 5 earlier; u = 0: once at most, and then its clock is still high
    u,x=s['u'+k],s['x'+k]; return If(u>=1,If(5-u<=t,1,0)+If(10-u<=t,1,0),If(And(t>=5,x>=N-t),1,0))
def took(s,t): return 40*(times(s,'8',11,t)+times(s,'6',17,t))
def since(s): return If(X(s)>=196,11-q8(s),17-q8(s))
def ty(s): return 1
def near(s): t=since(s); return Or(X(s)<=185,s['yl']+s['yh']+40*s['m']+took(s,t)>=842-2*t)
def nearh(s): t=since(s); return Or(X(s)<=185,And(s['yh']+took(s,t)>=361-t,s['yl']>=361-t))
def sg(s): return mx(0,X(s)-200)
def Z6(s): q=s['R']+s['vk']; return 6*s['W']-3*sg(s)+48*q8(s)+mn(40,mx(0,8*(13-q)))   # in sixths: 10 less in each tick while the belt runs
def blog(s,K=354,IN=195): return Or(Z6(s)<=6*IN,10*(s['yl']+s['yh']+40*s['m']+s['W']+8*(s['u6']+s['u8']))>=10*K+13*(Z6(s)-6*IN))
def inv(s): return [('rest',f.rest(s)),('due',bk.due(s)),('cap',cap(s)),('near',near(s)),('nearh',nearh(s)),('blog',blog(s))]
if __name__=='__main__': keep.run(inv,10,int(sys.argv[1]),['cap','near','nearh','blog'])
