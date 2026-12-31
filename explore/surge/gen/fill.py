# Fills the @lin{{ goal ||| hyp :: proof ||| atom := term }} of a template: python3 explore/pyratite/fill.py NAME writes model/NAME.bend from src_bend/NAME.bend
# (linarith.py is taken from claude/bend2-one, explore/one).
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from linarith import lin
def macros(t):
    # @def NAME = text (one line); @NAME uses it, longest name first.
    d = dict(re.findall(r'^@def (\w+) = (.*)$', t, flags=re.M))
    t = re.sub(r'^@def .*\n', '', t, flags=re.M)
    for _ in range(4):
        for k in sorted(d, key=len, reverse=True): t = re.sub('@' + k + r'(?!\w)', lambda m: d[k], t)
    # @each a,b in (1,2) (3,4): ... @end repeats the text with {{a}} replaced.
    def rep(m):
        names = [n.strip() for n in m.group(1).split(',')]
        rows = [[c.strip() for c in r.split('|')] for r in m.group(2).strip().split('||')]
        return ''.join(re.sub(r'\{\{(\w+)\}\}', lambda q: dict(zip(names, r)).get(q.group(1), q.group(0)), m.group(3)) for r in rows)
    return re.sub(r'^@each (.*?) in (.*?)\n(.*?)^@end\n', rep, t, flags=re.S | re.M)
def fill(t):
    t = macros(t)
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
        open(f'{HERE}/../../../model/{n}.bend', 'w').write(fill(open(f'{HERE}/src_bend/{n}.bend').read()))
