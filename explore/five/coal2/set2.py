"""settle.py THETA LIM NAMES SHOW: the wide form. dd is free, so the lag may go far above the last coal stop: no room is needed.
  For each smelter x: y >= w or lag + 5 w <= THETA. w: how many ticks it may still have to wait. So a coal stop means lag <= THETA.   count: n <= all coal in the print.   lim: n <= LIM (sand half; LIM = THETA + 104 is what FiveSandGlueSand.LowLag needs with a room of 0).
  stopl: L without coal means lag <= THETA."""
import sys,os,keep,back as bk,facts as f,rules as r
from z3 import *
TH,LIM=int(sys.argv[1]),int(sys.argv[2]); C=int(os.environ.get('C','520')); IN=240; KT=int(os.environ.get('KT','680')); mx,mn=r.mx,r.mn
def lag(s): return s['n']+5-Sum([s['v'+x] for x in r.X])
def low(s,x): return Sum([If(s['c'+o]<=s['c'+x],1,0) for o in 'hre' if o!=x])
def w8(s,x): return s['x8']+11*low(s,x)+If(f.Y(s,x)<0,33,0)   # in debt (taken from in the middle of a craft): the next coal lasts for less than 40
def w6(s): return s['x6']+17*(1-s['b'])*If(Or(s['ch']==0,s['cr']==0),1,0)
def Z(s): return s['W']+5*s['R']+5*s['vk']
def wl(s): return If(s['m']>=1,s['R']-5*(s['m']-1),13+mx(0,(40-s['W'])/5+1))+s['vk']
def wb(s):   # H: ticks until the belt surely brings a coal (one for L, which may eat one meanwhile, goes first)
    k=11-s['cl']; return If(s['m']>k,mx(s['R']-5*(s['m']-1),0)+5*k+s['vk'],1000)
def wh(s): return mn(w8(s,'h'),wb(s)) if os.environ.get('WB','1')=='1' else w8(s,'h')
def inv(s):
    D=lambda y,w: Or(y>=w,lag(s)+5*w<=TH)
    I=[('rest',f.rest(s)),('lim',s['n']<=LIM),('count',s['n']<=r.T(s)),('eHR',2*f.Y(s,'e')-s['yh']-s['yr']+10*s['x8']-8*s['u6']<=600)]
    I+=[('due',bk.due(s)),('back',bk.fact(s,180,7,200,338))]
    I+=[('inlet',Or(Z(s)<=IN,And(s['R']<=10,s['yl']+s['yh']+40*s['m']+8*s['u6']+8*s['u8']>=620+20*(s['R']+s['vk']))))]
    I+=[('tot',Or(bk.Z(s)<=180,Sum([s['y'+x] for x in r.X])+40*s['m']-7*mx(s['R']+s['vk'],8)>=KT))]
    I+=[('jam',s['n']<=s['yl']+s['ya']+2*s['yr']+2*s['ye']+C-7*s['x8']+s['vh'])]
    I+=[('D'+x,D(s['y'+x],wh(s) if x=='h' else w8(s,x))) for x in 'hre']+[('Da',D(s['ya'],w6(s))),('Ll',lag(s)<=LIM-336+f.Y(s,'l')+40*s['m']+s['W'])]
    I+=[('stopl',Implies(s['cl']==0,lag(s)<=TH))]
    return I
if __name__=='__main__': keep.run(inv,15,int(sys.argv[4]) if len(sys.argv)>4 else 16,sys.argv[3].split(','))
