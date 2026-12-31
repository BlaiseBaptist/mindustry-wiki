#!/usr/bin/env python3
"""Which laws of model/TwoRuns.bend depend on how far apart the items of a supply belt are."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','two'))
from parts import M
def closure(roots,src=None):
    src=src or open(M('TwoRuns')).read(); bl=[]
    for p in re.split(r'\n(?=(?:# |def |type |law ))',src):
        m=re.match(r'(?:def|law) ([\w.]+)',p)
        if m: bl.append((m.group(1),p.rstrip()))
    names=dict(bl); use={}
    for n,p in bl: use.setdefault(n,set()).update(w for w in re.findall(r'(?<![\w.])[A-Za-z_]\w*(?:\.[a-z]\w*)*',re.sub(r'^\s*#.*$','',p,flags=re.M)) if w in names and w!=n)
    bad=set(roots)
    while True:
        new={n for n in names if n not in bad and use[n]&bad}
        if not new: break
        bad|=new
    return bl,bad,use
if __name__=='__main__':
    bl,bad,use=closure({'wide','wide_over','rest_z'})
    L=[n for n,_ in bl if n in bad]; print(len(L)); print(' '.join(L))
