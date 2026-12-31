"""Writes tests/model/gen-lines.bend: the lines of the prints whose sums work out, for the kernel. usage: sums.py > file.bend"""
from serve import *
import re, cert
sys.stdout.reconfigure(line_buffering=True)
WET = open(os.path.join(ROOT, 'model/GenWetRecipes.bend')).read(); DRY = open(os.path.join(ROOT, 'model/GenRecipes.bend')).read()
def order(name):
    m = re.search(r'# %s: the items are ([a-z, -]+)[.;]' % name, WET + DRY); assert m, name; return m[1].replace(' and ', ', ').split(', ')
def main():
    here = os.path.join(ROOT, 'explore/genlines/prints'); J = [(f[:-5], json.load(open(os.path.join(here, f)))) for f in sorted(os.listdir(here))] + [(n, d) for _, n, d in load(['fluids/oil-k', 'fluids/cryofluid-k', 'fluids/slag-k1-4x1', 'multi/crucible-k2'])]
    print('import Base\nimport ../../model/GenBlocks.bend as G\nimport ../../model/GenLineSum.bend as S\nimport ../../model/GenRecipes.bend as Rs\nimport ../../model/GenWetRecipes.bend as Wet\nimport ../../model/Machine.bend as M\n')
    print('# Lines of several blocks in prints of the banks: and that the kernel finds the sums as explore/genlines/serve.py does.\n# Written by explore/genlines/sums.py. tight: with one more to spare it is False.\n')
    done = set()
    for name, d in J:
        p = Print(d); p.flow(); sim = Lines(p); mk = recipe(p)['name'].replace('-', '_'); mod = 'Wet' if 'def %s() -> G.Maker' % mk in WET else 'Rs'
        for x in sim.items:
            try: l = Line(p, x, sim.T, sim.need, sim.C, sim.goal)
            except AssertionError: continue
            vs = [v for v in l.order if v[0] not in p.makers]; n = l.n; k = l.k
            if len(vs) < 2 or l.shared: continue
            back = {w: l.lag[v] for v in l.to for w in l.to[v]}; back[l.head] = 0; wait = lambda v: through(l, v) + l.lag[v] + 1 + back[v]
            if any(l.q * l.cap[v] < k * wait(v) for v in vs if v not in l.pit): print('# %s, %s: a block has too few places\n' % (name, x)); continue
            bs = ', '.join('S.Block{%dn, %dn, %dn, %dn}' % (l.cap[v], len(l.under[v]) if v not in l.pit else 0, l.lag[v], wait(v)) for v in vs); x0 = n * (l.spare - k) - 1; assert x0 == int(x0) >= 0
            f = re.sub(r'\W', '_', '%s_%s' % (name.split('/')[-1], x)); it = order(mk.replace('_', '-')).index(x); key = (mk, k, it, bs)
            if key in done: continue
            done.add(key)
            m = '%s.%s(), %dn, %dn, [%s]' % (mod, mk, k, it, bs)
            print('# %s, %s: %s\ndef %s() -> M.Yes(S.long_ok(%s, %dn)):\n  {==}\n\ndef %s_tight() -> M.No(S.long_ok(%s, %dn)):\n  {==}\n' % (name, x, ', '.join(l.kind[v] for v in vs), f, m, x0, f, m, x0 + 1))
main()
