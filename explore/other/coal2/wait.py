"""wait.py c ca C LIM: lines that say that whoever 6 and 8 serve is served in time, once the lag is above c.
  E_x (h r e): lag <= c + 19 y - 23 (x8 + 11 * (how many of the other two hold no more coal)) + smelters visited but x
  A:           lag <= ca + 23 a - 27 (x6 + 17 (1 - b)) + smelters visited but A        and the count, the inlet and the jam line of waste.py"""
import sys,keep,rules as r
from z3 import *
c,ca,C,LIM=map(int,sys.argv[1:5])
def others(s,x): return Sum([s['v'+o] for o in r.X if o!=x])
def rank(s,x): return Sum([If(s['c'+o]<=s['c'+x],1,0) for o in 'hre' if o!=x])
def facts(s):
    Z=s['W']+5*s['R']+5*s['vk']
    return [('rest',And(Or(s['u8']<=1,s['x8']>=s['u8']+6),Or(s['u6']<=1,s['x6']>=s['u6']+12))),
      ('inlet',Or(Z<=240,And(s['R']<=10,s['yl']+s['yh']+40*s['m']+8*s['u6']+8*s['u8']>=620+20*(s['R']+s['vk'])))),
      ('back',Or(Z<=135,And(s['yl']>=320,r.T(s)-s['W']>=680+5*(s['R']+s['vk']))))]
def inv(s):
    I=facts(s)+[('lim',s['n']<=LIM),('count',s['n']<=r.T(s)),('jam',s['n']<=s['yl']+s['ya']+2*s['yr']+2*s['ye']+C-7*s['x8']+s['vh'])]
    I+=[('E'+x,s['n']<=c+19*s['y'+x]-23*(s['x8']+11*rank(s,x))+others(s,x)) for x in 'hre']
    I+=[('A',s['n']<=ca+23*s['ya']-27*(s['x6']+17*(1-s['b']))+others(s,'a'))]
    return I
if __name__=='__main__': keep.run(inv,20,int(sys.argv[5]) if len(sys.argv)>5 else 14,sys.argv[6].split(',') if len(sys.argv)>6 else ['rest','inlet','back','count','jam','Eh','Er','Ee','A'])
