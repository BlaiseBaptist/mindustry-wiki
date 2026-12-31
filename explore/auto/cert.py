"""Writes the certificate of a print for Auto.sound: what each block is for.
usage: cert.py FILE NAME...   (FILE in model/, NAME a print in it)   prints Bend text"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sim import *
from check import Shape, MODEL
def cert(design):
    pl = Plant(design); sh = Shape(pl); B = lambda x: 'True{}' if x else 'False{}'
    heads = {h[1]: x for x, h in sh.heads.items()}; g = {}
    for b, (z, gs, q) in sh.cost.items():
        for o, n in gs.items(): assert o not in g, 'two outlets'; g[o] = (b, n)
    ks = []; due = 0
    for i, p in enumerate(pl.parts):
        if p.b not in ('Node',) + tuple(KIND): due += 1
        quick = p.b in ('Titanium', 'Armored')
        if p.b == 'Smelter': ks.append('Sp.Melt{False{}, False{}, %dn, %dn, 0n, 0n, 0n, 0n, 0n}' % g[i])
        elif i in heads: ks.append('Sp.Head{False{}, M.%s{}, %s, Dr.D0{}, 0n}' % (heads[i], B(quick)))
        elif i in sh.cost: ks.append('Sp.Drain{False{}, %s, %s, Dr.D0{}, 0n}' % (B(quick), B(sh.cost[i][0] == sh.cost[i][2]['y'])))
        elif p.b in SPEED or p.b == 'Void': ks.append('Sp.Idle{False{}}')
        else: ks.append('Sp.Rest{}')
    at = {x: h[1] for x, h in sh.heads.items()}; Q = lambda i: B(pl.parts[i].b in ('Titanium', 'Armored'))
    return ks, '[%s], %dn, %s, %dn, %s, %dn, %dn' % (', '.join('%dn' % b for b in sh.cost), at['Coal'], Q(at['Coal']), at['Sand'], Q(at['Sand']), sh.k, due - 1), sh.k
if __name__ == '__main__':
    P = prints(open(os.path.join(MODEL, sys.argv[1])).read())
    for n in sys.argv[2:]:
        ks, rest, k = cert(P[n]); print(n, k); print('  [' + ',\n    '.join(ks) + ']'); print('  ', rest)
