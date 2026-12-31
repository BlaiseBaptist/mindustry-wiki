"""settle.py THETA LIM NAMES SHOW: the wide form. dd is free, so the lag may go far above the last coal stop: no room is needed.
  For each smelter x: y >= w or lag + 5 w <= THETA. w: how many ticks it may still have to wait. So a coal stop means lag <= THETA.   count: n <= all coal in the print.   lim: n <= LIM (sand half; LIM = THETA + 104 is what FiveSandGlueSand.LowLag needs with a room of 0).
  stopl: L without coal means lag <= THETA."""
import sys,os,keep,back as bk,facts as f,rules as r,flow
from z3 import *
TH,LIM=int(sys.argv[1]),int(sys.argv[2]); C=int(os.environ.get('C','520')); IN=240; IG=int(os.environ.get('IG','460')); KT=int(os.environ.get('KT','680')); mx,mn=r.mx,r.mn
def lag(s): return s['n']+5-Sum([s['v'+x] for x in r.X])
def low(s,x): return Sum([If(s['c'+o]<=s['c'+x],1,0) for o in 'hre' if o!=x])
def w8(s,x): return s['x8']+11*low(s,x)+If(f.Y(s,x)<0,33,0)   # in debt (taken from in the middle of a craft): the next coal lasts for less than 40
def w6(s): return s['x6']+17*(1-s['b'])*If(Or(s['ch']==0,s['cr']==0),1,0)
def Z(s): return s['W']+5*s['R']+5*s['vk']
def Z8(s): return s['W']+8*mx(s['R']+s['vk'],8)
def wl(s): return If(s['m']>=1,s['R']-5*(s['m']-1),13+mx(0,(40-s['W'])/5+1))+s['vk']
def inv(s):
    D=lambda y,w: Or(y>=w,lag(s)+5*w<=TH)
    I=[('rest',f.rest(s)),('lim',s['n']<=LIM),('count',s['n']<=r.T(s)),('eHR',2*f.Y(s,'e')-s['yh']-s['yr']+10*s['x8']-8*s['u6']<=600)]
    I+=[('due',bk.due(s)),('back',bk.fact(s,180,7,200,338))]
    I+=[('inlet',Or(Z(s)<=IN,And(s['R']<=10,s['yl']+s['yh']+40*s['m']+8*s['u6']+8*s['u8']>=620+20*(s['R']+s['vk']))))]
    I+=[('tot',Or(bk.Z(s)<=180,Sum([s['y'+x] for x in r.X])+40*s['m']-7*mx(s['R']+s['vk'],8)>=KT))]
    I+=[('lk',Z8(s)<=288),('g2',flow.g2(s,IG,990)),('g3',flow.g3(s,IG,925)),('jam',s['n']<=s['yl']+s['ya']+2*s['yr']+2*s['ye']+C-7*s['x8']+s['vh'])]
    un=lambda q: len(q)-Sum([s['v'+x] for x in q])   # not visited yet: may still stop in this tick
    CS,CR=int(os.environ.get('CS','900')),int(os.environ.get('CR','1280'))
    BO=int(os.environ.get('BO','40'))   # R gave before H did: H gives next
    af=Or(s['ca']==10,s['ya']>=343+s['x6'])   # A is full, or was a moment ago
    KB=int(os.environ.get('KB','140'))   # 8 gives to the lowest and takes from the highest, so R and E stay near each other: 40 per 11 against 1 + 40 per 17
    k1,k2=int(os.environ.get('K1','160')),int(os.environ.get('K2','160'))
    bal=60*s['x8']-40*s['x6']   # 8 gives to the lowest: 40 per 11 against 1 + 40 per 17. Only while A is not full: else 6 may move H to R at any pace
    if k1: I+=[('ber',Or(af,17*(s['ye']-s['yr']-un('r')+k1)>=bal))]
    if k2: I+=[('bre',Or(af,17*(s['yr']-s['ye']-un('e')+k2)>=bal,17*(s['yr']-s['yh']-un('h')+k2)>=bal))]
    I+=[('sum',Or(af,2*(s['n']+un('lh'))+4*s['x6']+8*s['x8']<=2*CS+2*s['ya']+3*s['yr']+3*s['ye']+BO*If(s['cr']<s['ch'],1,0)))]   # else 6 and 8 bring A, R and E 5.9 a tick
    I+=[('lre',6*(s['n']+un('lha'))+40*s['x8']<=6*CR+11*s['yr']+11*s['ye'])]   # 8 brings R and E 40 every 11 visits
    I+=[('D'+x,D(s['y'+x],w8(s,x))) for x in 'hre']+[('Da',D(s['ya'],w6(s))),('Ll',lag(s)<=LIM-336+f.Y(s,'l')+40*s['m']+s['W'])]
    I+=[('stopl',Implies(s['cl']==0,lag(s)<=TH))]
    return I
if __name__=='__main__': keep.run(inv,15,int(sys.argv[4]) if len(sys.argv)>4 else 16,sys.argv[3].split(','))
