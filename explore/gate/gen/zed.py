from lib import *
ZF=['a','b','f','coal','sand','out','n7','n8','done','sold','v']
def zw(z='z',**o): return 'Z{'+', '.join(o.get(f,f'z_{f}({z})') for f in ZF)+'}'
POT=dict(a=0,b=1); BELT=dict(coal=6,sand=2,out=4); SINKS=(9,)
import c as C
ORDN=[n for n,_ in C.ORD]; FN=[n for n,_ in C.FACTS]
def oget(f,n,z,td_,o): return f'ord_{f}({n}, {z}, {td_}, {o})'
def ordt(n_,z_,td_,o_,**ov): return tup([ov.get(f,oget(f,n_,z_,td_,o_)) for f in ORDN])
def fget(f,e,n,z,td_,o): return f'facts_{f}({e}, {n}, {z}, {td_}, {o})'
def factt(e_,n_,z_,td_,o_,**ov): return tup([ov.get(f,fget(f,e_,n_,z_,td_,o_)) for f in FN])
DKEY=dict(coal='n6',sand='n2',out='n4',n7='e7',n8='e8')
def doz(z,names): # term mapping for dozing atoms
    return {k:names.get(b,f'nods(s_nap(z_{b}({z})))' if b in BELT else f'nods(z_{b}({z}))') for b,k in DKEY.items()}
DZ='n6+n2+n4+e7+e8'
CTRS=None
def ctrs(skip):
    """the other cells of Blocks.bend, as patterns"""
    import re
    src=open('../../../model/Blocks.bend').read(); blk=src[src.index('type Cell is Data:'):].split('\n\n')[0]; r=[]
    for l in blk.split('\n')[1:]:
        m=re.match(r'(\w+)\{(.*)\}$',l.strip())
        if m and m[1]!=skip: r.append(f"B.{m[1]}{{{', '.join('+q%d'%i for i in range(len(m[2].split(':'))-1))}}}")
    return r
