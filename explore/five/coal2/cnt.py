"""cnt.py LIM 'C beta h0 kap' : count and Q-lines. lag <= T;  n <= C + a + r + e + min(r,e,cap)*.. """
import sys,json,keep,settle as S,facts as f,back as bk,rules as r
from z3 import *
mx,mn=r.mx,r.mn
def base(s): return [(n,g) for n,g in S.inv(s) if n[0]!='D' and n not in('Ll','stopl','tot')]
