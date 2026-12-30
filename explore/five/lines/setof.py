"""setof.py: a set of lines and facts from a .json file, as D, G and mat for look.py and attack.py"""
import json, sys, feats as F, fit, numpy as np
def load(f):
    d=json.load(open(f)); a,b=d['lack']; fit.LACK=(1e9 if a is None else a,1e9 if b is None else b); return d['lines'],list(d['facts'].values())
def mat(D): return np.array([F.of(d) for d in D.values()])
