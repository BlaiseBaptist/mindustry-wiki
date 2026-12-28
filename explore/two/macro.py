"""Fills in the arithmetic of the hand-written proofs: @lin{ goal ;; name: EXPR ;; claim := proof ;; ... }@ becomes a
T.lin call. The names stand for natural numbers; linarith.py finds how often each claim is needed."""
import re, sys
from linarith import lin
def one(m):
    fs = [f.strip() for f in m.group(1).split(';;')]; atoms = {}; hyps = []
    for f in fs[1:]:
        if ':=' in f: c, p = f.split(':=', 1); hyps.append((' '.join(c.split()), ' '.join(p.split())))
        elif f: n, e = f.split(':', 1); atoms[n.strip()] = ' '.join(e.split())
    try: return re.sub(r'(?<![.\w])Le\(', 'T.Le(', lin(' '.join(fs[0].split()), hyps, atoms))
    except Exception as e: raise SystemExit('%s\n%s' % (e, m.group(0)[:1500]))
def fill(s):
    while True:
        n = re.sub(r'@lin\{((?:(?!@lin\{).)*?)\}@', one, s, flags=re.S)
        if n == s: return n
        s = n
if __name__ == '__main__':
    from order import order
    open(sys.argv[1], 'w').write(''.join(order(fill(open(f).read())) for f in sys.argv[2:]))
