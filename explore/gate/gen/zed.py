from lib import *
ZF=['a','b','c','f1','f2','f7','coal','sand','out','side','n11','n12','done','sold','v6','l6','v10','l10']
def zw(z='z',**o): return 'Z{'+', '.join(o.get(f,f'z_{f}({z})') for f in ZF)+'}'
POT=dict(a=0,b=4,c=3); BELT=dict(coal=8,sand=9,out=6,side=10)
import c as C
ORDN=[n for n,_ in C.ORD]; FN=[n for n,_ in C.FACTS]
def oget(f,n,z,td_,o): return f'ord_{f}({n}, {z}, {td_}, {o})'
def ordt(n_,z_,td_,o_,**ov): return tup([ov.get(f,oget(f,n_,z_,td_,o_)) for f in ORDN])
def fget(f,e,n,z,td_,o): return f'facts_{f}({e}, {n}, {z}, {td_}, {o})'
def factt(e_,n_,z_,td_,o_,**ov): return tup([ov.get(f,fget(f,e_,n_,z_,td_,o_)) for f in FN])
NAPS=['z_%s'%b for b in ('coal','sand','out','side')]
def doz(z,names): # term mapping for dozing atoms
    d={}
    for k,b in zip(('n8','n9','n6','n10'),('coal','sand','out','side')): d[k]=names.get(b,f'nods(s_nap(z_{b}({z})))')
    d['e11']=names.get('n11',f'nods(z_n11({z}))'); d['e12']=names.get('n12',f'nods(z_n12({z}))'); return d
DZ='n8+n9+n6+n10+e11+e12'
