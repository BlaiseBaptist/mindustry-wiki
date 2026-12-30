# Fills the @lin{{ goal ||| hyp :: proof ||| atom := term }} of a template: python3 explore/pyratite/fill.py NAME writes model/NAME.bend from src_bend/NAME.bend
# (linarith.py is taken from claude/bend2-one, explore/one).
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from linarith import lin
def fill(t):
    def one(m):
        parts = [p.strip() for p in m.group(1).split('|||')]
        hy, at = [], {}
        for p in parts[1:]:
            if '::' in p: c, e = p.split('::', 1); hy.append((c.strip(), e.strip()))
            elif p: k, v = p.split(':=', 1); at[k.strip()] = v.strip()
        return lin(parts[0], hy, at)
    return re.sub(r'@lin\{\{(.*?)\}\}', one, t, flags=re.S)
if __name__ == '__main__':
    for n in sys.argv[1:]:
        open(f'{HERE}/../../model/{n}.bend', 'w').write(fill(open(f'{HERE}/src_bend/{n}.bend').read()))
