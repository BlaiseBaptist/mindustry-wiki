"""Writes prints of the banks with their certificates for GenAutoOk.ok, as Bend.
usage: cert.py NAME=print ... > file.bend    each print becomes NAME() and cert_NAME(). Only prints of class 1 have one."""
import re, sys
from sim import *
RECIPES = {'silicon-smelter': 'silicon', 'graphite-press': 'graphite', 'kiln': 'metaglass', 'pyratite-mixer': 'pyratite', 'blast-mixer': 'blast_compound', 'pulverizer': 'sand',
           'phase-weaver': 'phase_fabric', 'surge-smelter': 'surge_alloy', 'silicon-crucible': 'crucible_silicon'}
BLOCK = {'conveyor': 'Conveyor', 'titanium-conveyor': 'Titanium', 'armored-conveyor': 'Armored', 'phase-conveyor': 'Phase', 'bridge-conveyor': 'Bridge', 'junction': 'Junction', 'router': 'Router',
         'sorter': 'Sorter', 'inverted-sorter': 'Inverted', 'overflow-gate': 'Overflow', 'underflow-gate': 'Underflow', 'unloader': 'Unloader', 'power-node': 'Node', 'power-node-large': 'Large'}
ROT = ['East', 'North', 'West', 'South']
ITEMS = dict(reversed(re.findall(r'# ([a-z-]+): the items are ([a-z, -]+)\.', open(os.path.join(ROOT, 'model/GenRecipes.bend')).read())))  # the first line of a maker counts, the later ones are for chains
def order(r): return ITEMS[r['name']].split(', ')

def ends_short(T):
    """may a craft be a tick shorter, from the worst progress left over"""
    g, w = gain(T); p = rounded(w - 1 + g) - w
    for _ in range(T - 1): p = rounded(p + g)
    return int(p >= w)

def design(d, name):
    p = Print(d); p.flow(); r = recipe(p); names = order(r); at = names.index; link = lambda l: 'Game.Link{%dn, %dn}' % tuple(l); mk = r['name'].replace('-', '_')
    ts = [t for t in d['tiles'] if not t.get('outside')]
    tile = lambda t: 'G.Tile{%s, %dn, %dn, Game.%s{}, %s, %s, [%s]}' % ('G.Factory{Rs.%s()}' % mk if t['block'] in CRAFT else 'G.%s{}' % BLOCK[t['block']], t['x'], t['y'], ROT[t.get('rot') or 0],
        'Some{%dn}' % at(t['item']) if t.get('item') else 'None{}', 'Some{%s}' % link(t['to']) if t.get('to') else 'None{}', ', '.join(map(link, t.get('links') or [])))
    find = lambda x, y: next((k for k, t in enumerate(p.B[:len(ts)]) if t.has(x, y)), None); port = lambda i, side: (*p.inside(find, i['x'], i['y'], back(SIDES[side])), ROT[SIDES[side]])
    seen = []; ins = []
    for i in d['inlets']:
        x, y, f = port(i, i['from'])
        if (i['item'], x, y) in seen: continue
        seen.append((i['item'], x, y)); ins.append('G.Inlet{%dn, %dn, Game.%s{}, %dn, R.Rate{0n, 0n}}' % (x, y, f, at(i['item'])))
    outs = ['P.Outlet{%dn, %dn, Game.%s{}}' % port(o, o['side']) for o in d['outlets']]
    return p, r, names, 'G.Design{G.Layout{20n, 20n, [%s]},\n    [%s],\n    [%s], [%s]}' % (',\n    '.join(map(tile, ts)), ', '.join(ins), ', '.join(outs), ', '.join(map(link, d.get('nodes') or [])))

def spots(p, r, names):
    """in the order of GenBlocks.site: the print, belts before inlets, belts after outlets, supply belts, sinks"""
    n = len([t for t in p.d['tiles'] if not t.get('outside')]); B = p.B; F = range(n, len(B)); sink = [k for k in F if B[k].b == 'sink']; after = [s - 1 for s in sink if s - 1 >= n and B[s - 1].b == 'conveyor' and s - 1 not in [k for k, _ in p.feeds]]
    lead = [k for k in F if k not in sink and k not in after]; line = list(range(n)) + lead + after; num = {k: j for j, k in enumerate(line)}; goal = r['outputItems'][0]['item']
    T = int(r['craftTimeTicks']); kinds = {}; heads = {}; drains = {}; bool_ = lambda b: 'True{}' if b else 'False{}'
    for h, x in p.feeds: heads[h] = x
    for m in p.makers:
        for x, e in p.go[(m, 0), goal]: drains.setdefault(x[0], {}).setdefault(m, set()).add(e)
    cost = {}
    for b, w in drains.items():
        q = belt(SPEED[B[b].b]); side = any('behind' not in e for e in w.values()); z = q['y'] if side else q['z']; kinds[b] = 'C.Drain{False{}, %s, %s, Dr.D0{}, 0n}' % (bool_(B[b].b != 'conveyor'), bool_(side))
        for m, es in w.items(): cost[m] = (b, -(-(max([q['c']] + [1 + (q['j'] if e == 'behind' else q['h']) - z for e in es]) + 1) // 5))
    linked = lambda h: B[h].b not in SPEED  # an outside phase conveyor, whose link ends at p.link(h)
    for h, x in heads.items():
        if linked(h):
            e = p.link(h); it = names.index(x); kinds[h] = 'C.Link{False{}, %dn, 0n, False{}, False{}, %dn}' % (it, num[e])
            kinds[e] = 'C.Tail{False{}, %dn, 0n, 0n, 0n, %dn, Game.%s{}}' % (it, num[h], ROT[back(p.way(h))])
        else: kinds[h] = 'C.Head{False{}, %dn, %s, Dr.D0{}, 0n}' % (names.index(x), bool_(B[h].b != 'conveyor'))
    for m in p.makers: kinds[m] = 'C.Make{False{}, False{}, %dn, %dn, Nil{}, 0n, 0n}' % (num[cost[m][0]], cost[m][1])
    still = NODES | set(GATES); rows = [kinds.get(k, 'C.Rest{}' if B[k].b in still else 'C.Idle{False{}}') for k in line] + ['C.Idle{False{}}'] * (len(p.feeds) + len(sink))
    first = p.feeds[0][1]; fs = [f for f in p.feeds if f[1] == first] + [f for f in p.feeds if f[1] != first]
    lines = ['C.Line{%dn, [%dn, %dn], C.Thru{%dn}}' % (names.index(x), num[h], num[p.link(h)], num[p.link(h)]) if linked(h) else
             'C.Line{%dn, [%dn], C.Onto{%s}}' % (names.index(x), num[h], bool_(B[h].b != 'conveyor')) for h, x in fs]; top = sum(x != 'C.Rest{}' for x in rows) - 1
    return 'C.Cert{[%s],\n    [%s], [%s], %dn, %dn, %dn}' % (',\n    '.join(rows), ', '.join(lines), ', '.join('%dn' % num[b] for b in drains), len(p.makers), top, ends_short(T))

def text(name, d):
    p, r, names, s = design(d, name)
    return RECIPES[r['name']], '# %s\ndef %s() -> Up.Print:\n  Up.Print{0n, 0n, %s}\n\ndef cert_%s() -> C.Cert:\n  %s\n' % (d.get('name', name), name, s, name, spots(p, r, names))

HEAD = '''import Base
import ../../model/Drift.bend as Dr
import ../../model/Game.bend as Game
import ../../model/GenAutoCert.bend as C
import ../../model/GenAutoOk.bend as Ok
import ../../model/GenBlocks.bend as G
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
'''
if __name__ == '__main__':
    print(HEAD); bank = {n: d for _, n, d in load()}
    for a in sys.argv[1:]:
        name, n = a.split('=', 1); rec, t = text(name, bank[n]); print(t); print('def ok_%s() -> M.Yes(Ok.ok(Rs.%s(), %s(), cert_%s())):\n  {==}\n' % (name, rec, name, name))
