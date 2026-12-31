"""waste.py C LIM: lag <= T, and the jam line lag <= l + a + 2 (r + e) + C - 7 x8 + (H visited), while lag is at most LIM. Is lag <= T kept when coal is thrown away?"""
import sys,keep,rules as r
from z3 import *
C,LIM=int(sys.argv[1]),int(sys.argv[2])
def facts(s):
    Z=s['W']+5*s['R']+5*s['vk']
    return [('rest',And(Or(s['u8']<=1,s['x8']>=s['u8']+6),Or(s['u6']<=1,s['x6']>=s['u6']+12))),
      ('inlet',Or(Z<=240,And(s['R']<=10,s['yl']+s['yh']+40*s['m']+8*s['u6']+8*s['u8']>=620+20*(s['R']+s['vk']))))]
def inv(s): return facts(s)+[('lim',s['n']<=LIM),('count',s['n']<=r.T(s)),('jam',s['n']<=s['yl']+s['ya']+2*s['yr']+2*s['ye']+C-7*s['x8']+s['vh'])]
if __name__=='__main__': keep.run(inv,20,int(sys.argv[3]) if len(sys.argv)>3 else 14,['rest','inlet','count','jam'])
