#!/usr/bin/env python3
"""Writes model/OneAny.bend. The feeds and the end are written here; the tick (keep4 to keep) is taken from
model/FourRuns.bend with its supply clause replaced. Run from the repository root: python3 explore/one/gen.py"""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from linarith import lin
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
four = open(os.path.join(ROOT, 'model', 'FourRuns.bend')).read()
FN = set(re.findall(r'^def ([\w.]+)\(', four, re.M))
CAP = set()
for m in re.finditer(r'^type (\w+) is \w+:\n(.*?)\n\n', four, re.M | re.S):
    CAP |= {m.group(1)} | set(re.findall(r'^  (\w+)\{', m.group(2), re.M))

def leq(a, b, e): return 'A.le_of_eq(%s, %s, %s)' % (a, b, e)
def sym(T, a, b, e): return 'Equal.sym(%s, %s, %s, %s)' % (T, a, b, e)
def mull(P, a, b, e): return 'A.mul_le_mul_l(%s, %s, %s, %s)' % (P, a, b, e)

HEAD = open(os.path.join(HERE, 'head.bend')).read()
FEED = open(os.path.join(HERE, 'feed.bend')).read()
from end import text as END

# ---- lin(...) in the templates: @lin{claim | hyp :: proof | ... | atom = term, ...} ----
def fill(t):
    def one(m):
        parts = [p.strip() for p in m.group(1).split('|||')]
        hy = []; at = {}
        for p in parts[1:]:
            if '::' in p:
                c, e = p.split('::', 1); hy.append((c.strip(), e.strip()))
            else:
                k, v = p.split(':=', 1); at[k.strip()] = v.strip()
        return lin(parts[0], hy, at)
    return re.sub(r'@lin\{\{(.*?)\}\}', one, t, flags=re.S)

def feeds():
    out = ''
    for P, k in ((40, '1'), (20, '2')):
        t = FEED.replace('@P', str(P)).replace('@k', k)
        t = re.sub(r'@Cn\(([^,)]*), ([^,)]*), ([^,)]*)\)', (r'F.Cn(\1, \2, \3, na, nb)' if k == '1' else r'F.Cn(\1, \2, na, \3, nb)'), t)
        out += fill(t)
    return out

# ---- The tick ----
GP = '+c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat'
GA = 'c1, c2, gn1, gp1, gn2, gp2, g1, g2'
def H(k): return 'owe(False{}, gn%d, gp%d, c%d, g%d)' % (k, k, k, k)
def ticks():
    a = four.index('def keep4('); b = four.index('# ---- For ever ----')
    t = four[a:b]
    def sub(x, y, n=None):
        nonlocal t
        c = t.count(x)
        assert c and (n is None or c == n), (x, c)
        t = t.replace(x, y)
    for k, P in ((1, 40), (2, 20)):
        sub('+sup%d: Le(Nat.mul(kd, R.den(r%d)), Nat.mul(%dn, Nat.mul(md, R.num(r%d))))' % (k, k, P, k), '+sup%d: Le(Nat.mul(kd, 1n+gp%d), Nat.mul(%dn, Nat.mul(md, gn%d)))' % (k, k, P, k))
        sub('K%d(md, R.den(r%d), Nat.add(rc, kd), lv%d, t%da)' % (P, k, k, k), 'K%d(md, 1n+gp%d, Nat.add(rc, kd), hold(lv%d, 1n+gp%d, %s), t%da)' % (P, k, k, k, H(k), k))
        f = 'own%d(Nat.is_le(5n, lv%d), md, gn%d, gp%d, Nat.add(rc, kd), lv%d, t%da, c%d, g%d, {==}, kk%da, @two)' % (P, k, k, k, k, k, k, k, k)
        sub('k_dem%d(Nat.is_le(md, Nat.add(rc, kd)), md, R.den(r%d), Nat.add(rc, kd), lv%d, t%da, t%de, {==}, kk%da, sr%d)' % (P, k, k, k, k, k, k + 1),
            'k_dem%d(Nat.is_le(md, Nat.add(rc, kd)), md, 1n+gp%d, Nat.add(rc, kd), hold(lv%d, 1n+gp%d, owe(Nat.is_le(5n, lv%d), gn%d, gp%d, c%d, g%d)), t%da, t%de, {==}, %s, sr%d)' % (P, k, k, k, k, k, k, k, k, k, k, f, k + 1))
        sub('FO%d(Nat.add(cc, sg), %s, md, R.den(r%d), Nat.add(rc, kd), Nat.add(R.num(r%d), l%d), Nil{}' % (P, 'as'[k - 1], k, k, k),
            'FO%d(Nat.add(cc, sg), %s, md, 1n+gp%d, %s, Nat.add(rc, kd), Nil{}' % (P, 'as'[k - 1], k, H(k)))
        sub('md, R.den(r%d), rc, kd, R.num(r%d), l%d, {==}, s%d, lf%d, kk%d, z%d' % ((k,) * 7), 'md, gn%d, gp%d, c%d, g%d, rc, kd, l%d, {==}, s%d, lf%d, kk%d, z%d' % ((k,) * 9))
        t = t.replace('R.num(r%d), R.den(r%d)' % (k, k), 'M.ones(c%d), 1n' % k)
    two = lin('x + y <= m + m', [('1 + x <= m', 'rl'), ('y <= m', 'kdmd')], dict(x='rc', y='kd', m='md'))
    t = t.replace('@two', two)
    # the clause of the second feed waits in keep1
    sub('+kk2: K20(md, R.den(r2), rc, l2, t2)', '+kk2: K20(md, 1n+gp2, rc, hold(l2, 1n+gp2, g2), t2), +w1: Low(Nat.add(M.ones(c1), l1), 1n+gp1, %s), +w2: Low(Nat.add(M.ones(c2), l2), 1n+gp2, %s)' % (H(1), H(2)))
    sub('+inv: Inv(t, md, R.den(r1), R.den(r2), cc, sg, rc, u)', '+w1: Low(Nat.add(M.ones(c1), l1_of(u)), 1n+gp1, %s), +w2: Low(Nat.add(M.ones(c2), l2_of(u)), 1n+gp2, %s), +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u)' % (H(1), H(2)))
    sub('sup2, md1,\n          T.lin', 'sup2, w2, md1,\n          T.lin'); sub('sup1, md1,\n                      T.lin', 'sup1, w1, md1,\n                      T.lin')
    sub('t2, dl2, s2, lf2, z2, kk2, d3', 't2, dl2, s2, lf2, z2, kk2, w1, w2, d3')
    for k in '12':   # no count of the items here
        sub('(+z%sa, +y3) = y2\n      (+fr%s, +cn%s) = y3\n' % (k, k, k), '(+z%sa, +cn%s) = y2\n' % (k, k), 1)
    # one and two rates into the guarantees
    sub('+r1: R.Rate, +r2: R.Rate', GP)
    t = t.replace('mtick(ks, gain_of(t), full_of(t), r1, r2, ', 'mtick(ks, gain_of(t), full_of(t), rb(c1), rb(c2), ')
    t = t.replace('full_of(t), r2, l2, B.tick_of', 'full_of(t), rb(c2), l2, B.tick_of')
    t = t.replace('ks, r1, r2, cc', 'ks, %s, cc' % GA)
    left = [l for l in t.split('\n') if 'R.den' in l or 'R.num' in l]
    assert not left, left[:2]
    return '# ---- One tick ----\n# keep4 to keep are those of FourRuns, with the new clause for the supply.\n\n' + t

def qualify(t, own):
    """Names of FourRuns get F. in front, except those this file defines."""
    def tok(m):
        w = m.group(0); nxt = t[m.end():m.end() + 1]; prv = t[max(0, m.start() - 1):m.start()]
        if w in own: return w
        if w in FN and (nxt == '(' or prv == '~') and prv != '.': return 'F.' + w
        if w in CAP: return 'F.' + w
        return w
    out = []
    pos = 0
    for m in re.finditer(r"(?<![\w.])[A-Za-z_]\w*(?:\.\w+)*", t):
        ls = t.rfind('\n', 0, m.start()) + 1
        if t[ls:ls + 1] == '#' or t[max(0, m.start() - 4):m.start()] == 'def ': continue
        out.append(t[pos:m.start()]); out.append(tok(m)); pos = m.end()
    return ''.join(out) + t[pos:]

parts = [HEAD, feeds(), fill(open(os.path.join(HERE, 'inv.bend')).read()), None, fill(END)]
upto = int(sys.argv[1]) if len(sys.argv) > 1 else len(parts)
if upto > 3: parts[3] = ticks()
body = '\n'.join(p.rstrip('\n') + '\n' for p in [fill(parts[0])] + parts[1:upto])
own = set(re.findall(r'^def ([\w.]+)\(', body, re.M)) | {'P', 'A', 'M', 'T', 'F'}
text = qualify(body, own)
out = os.path.join(ROOT, 'model', 'OneAny.bend' if upto == len(parts) else 'OneAnyDraft.bend')
open(out, 'w').write(text)
print(out, len(text.split('\n')), 'lines')
