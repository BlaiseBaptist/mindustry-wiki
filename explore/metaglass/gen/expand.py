#!/usr/bin/env python3
"""expand.py SOURCE NAME: writes model/NAME.bend, with every @lin{{goal ||| hyp :: proof ||| atom := term}} worked out."""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from linarith import lin
def one(m):
    parts = [p.strip() for p in m.group(1).split('|||')]; hy = []; at = {}
    for p in parts[1:]:
        if '::' in p: c, e = p.split('::', 1); hy.append((c.strip(), e.strip()))
        else: k, v = p.split(':=', 1); at[k.strip()] = v.strip()
    return lin(parts[0], hy, at).replace('}', '}\0')
def work(t):
    while '@lin{{' in t: t = re.sub(r'@lin\{\{((?:(?!@lin\{\{).)*?)\}\}(?!\})', one, t, count=1, flags=re.S)
    return t.replace('\0', '')
if __name__ == '__main__': open(os.path.join(HERE, '..', '..', '..', 'model', sys.argv[2] + '.bend'), 'w').write(work(open(sys.argv[1]).read()))
