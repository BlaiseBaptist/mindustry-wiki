#!/usr/bin/env python3
"""Writes Bend files that run designs with two ways until coal or sand lies on the belt behind an outlet, in the tile order of plan0.txt to plan3.txt (one for each frame), with all that
doesn't matter left open: stored rotations, stored items and links of blocks that don't use them, the node's links, the grid, turn bits that no run reads.

usage: BEND=.../bend runs.py FRAME OUT LINE...   (from the top of the repository; LINE counts from 0; FRAME: 0 as listed, 1 left and right swapped, 2 x and y swapped, 3 both)
"""
import os, re, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__))
R = ['East', 'North', 'West', 'South']; I = {1: 'Coal', 2: 'Sand', 4: 'Silicon'}
OV = [0, 3, 5, 9]; POS = [(2, 0), (2, 1), (7, 0), (7, 1), (8, 0), (8, 1)]
HEAD = 'import Base\n' + ''.join(f'import ./{m}.bend as {a}\n' for m, a in dict(Blocks='B', Cycle='C', Game='Game', LastCanon='K', LastFast='F', LastSoak='W', Machine='M', Ports='P', Rate='Rate').items())
LUCK = 'B.Luck{Nil{}, Nil{}}'

def parsed(l):
    """The tiles by place: block, item, link; the ports: place, direction, item."""
    ks = re.findall(r'(\w+)(?:\(([^)]*)\))?', re.search(r'\| \[(.*?)\] \|', l)[1]); under = set(map(int, re.findall(r'\d+', l.rsplit('| under ', 1)[1])))
    ports = [tuple(map(int, x)) for x in re.findall(r'\((\d+), (\d+), (\d+)\)', l.split('|')[2])]; t = {(x, 0): ('Smelter', None, None) for x in OV}
    for j, (k, a) in enumerate(ks):
        a = [x.strip() for x in a.split(',')]; it = to = None
        if k == 'Inert': b = 'Node'
        elif k == 'Hub': b = 'Router'
        elif k == 'Gate': b = 'Underflow' if j in under else 'Overflow'
        elif k == 'Sort':
            s = int(a[0]); b = 'Sorter' if s in (0, 1, 2, 4) else 'Inverted'; it = I.get(s if b == 'Sorter' else 7 - s, 'None')
        elif k in ('End', 'Link'):
            assert a[0] == 'true'; b = 'Phase'; to = POS[int(a[1])] if k == 'Link' else 'None'
        else: sys.exit('not in the list: ' + k)
        t[POS[j]] = (b, it, to)
    return t, [(POS[j], d, v) for j, d, v in ports]

def placed(f):
    """Where a block of size s at x, y goes in frame f, and where a direction goes."""
    def at(p, s=1):
        x, y = p; x = 11 - s - x if f & 1 else x
        return (y, x) if f & 2 else (x, y)
    def way(d):
        if f & 1 and d % 2 == 0: d = 2 - d
        return {0: 1, 1: 0, 2: 3, 3: 2}[d] if f & 2 else d
    return at, way

def design(i, f, ls, plan):
    t, ports = parsed(ls[i]); at, way = placed(f); t = {at(p, 2 if v[0] == 'Smelter' else 1): v for p, v in t.items()}; order = [tuple(map(int, p.split(','))) for p in plan[i][1].split()]; vs = []; ts = []; on = []; qs = []
    ty = dict(r='Game.Rot', i='Maybe<&2, M.Item>', t='Maybe<&2, Game.Link>', l='+List<Game.Link>', o='Bool', e='Bool', n='Bool', w='Bool')
    def var(k, j): vs.append((f'{k}{j}', ty[k])); return f'{k}{j}'
    for j, p in enumerate(order):
        b, it, to = t[p]; x, y = p
        item = var('i', j) if it is None else 'None{}' if it == 'None' else 'Some{M.%s{}}' % it
        link = var('t', j) if to is None else 'None{}' if to == 'None' else 'Some{Game.Link{%dn, %dn}}' % at(to)
        ts.append(f'B.Tile{{B.{b}{{}}, {x}n, {y}n, {var("r", j)}, {item}, {link}, {var("l", j)}}}')
    dv = list(vs)
    for j, p in enumerate(order): on.append('True{}' if t[p][0] == 'Smelter' or t[p][0] == 'Phase' and t[p][2] != 'None' else var('o', j))
    for j, p in enumerate(order): qs.append((var('e', j), var('n', j), var('w', j)) if t[p][0] in ('Overflow', 'Underflow', 'Sorter', 'Inverted') else ('False{}', 'False{}'))
    ins = [f'P.Inlet{{{at(p)[0]}n, {at(p)[1]}n, Game.{R[way(d)]}{{}}, M.{I[v]}{{}}, Rate.Rate{{11n, 0n}}}}' for p, d, v in ports if v != 4]
    outs = [f'P.Outlet{{{at(p)[0]}n, {at(p)[1]}n, Game.{R[way(d)]}{{}}}}' for p, d, v in ports if v == 4]
    text = f'B.Design{{B.Layout{{w, h, [' + ',\n    '.join(ts) + f']}},\n    [{", ".join(ins)}], [{", ".join(outs)}], gr}}'
    return text, [('w', 'Nat'), ('h', 'Nat')] + dv + [('gr', '+List<Game.Link>')], vs[len(dv):], on, qs, order

def sig(vs): return ', '.join(f'+{v}: {t}' for v, t in vs)
def args(vs, but={}): return ', '.join(but.get(v, v) for v, _ in vs)

SENT = {'Nat': '0n', 'Game.Rot': 'Game.East{}', 'Maybe<&2, M.Item>': 'None{}', 'Maybe<&2, Game.Link>': 'None{}', '+List<Game.Link>': 'Nil{}', 'Bool': 'False{}', '+List<Bool>': 'Nil{}', '+List<W.Bits>': 'Nil{}'}

def split(s):
    out = []; d = b = 0
    for i, c in enumerate(s):
        if c in '{[(': d += 1
        elif c in '}])': d -= 1
        elif c == ',' and d == 0: out.append(s[b:i].strip()); b = i+1
    return out + [s[b:].strip()] if s[b:].strip() else out
def inside(s): return split(s[s.index('{')+1:-1])

def shape(i, f, ls, plan):
    """The design and its laws' arguments."""
    text, dv, bv, on, qs, order = design(i, f, ls, plan); tail = [('os', '+List<Bool>'), ('qt', '+List<W.Bits>')]
    lv = [v for v in bv if v[0][0] == 'o'] + tail[:1]; qv = [v for v in bv if v[0][0] != 'o'] + tail[1:]
    return dict(text=text, dv=dv, lv=lv, qv=qv, on=on, qs=qs, order=order, nm=f'd{i}', every=dv + lv + qv)

def asked_of(d, row): return [('en'[int(b)] + str(d['order'].index((int(x), int(y)))), 'Bool') for x, y, b in (s.split(',') for s in row[2].split())]
def runs_of(row): return [tuple(map(int, r.split(',')[:2])) for r in row[3].split()]
def choice(asked, c): return {v: ['False{}', 'True{}'][c >> k & 1] for k, (v, _) in enumerate(asked)}

def printed(ds, rows):
    """The compiled print and its start, printed by Bend, for all designs at once."""
    f = f'model/zz_print{os.getpid()}.bend'; o = HEAD + '\n'
    for d, row in zip(ds, rows):
        o += f'def {d["nm"]}(+qs: +List<W.Bits>) -> B.Live:\n  W.poised({subst(d["text"], d["dv"])}, {" <> ".join(subst(x, d["lv"]) for x in d["on"] + ["os"])}, qs, {LUCK})\n\n'
        d['asks'] = [f'{d["nm"]}(Nil{{}})']
    open(f, 'w').write(o + 'def main() -> +List<B.Live>:\n  [' + ', '.join(a for d in ds for a in d['asks']) + ']\n')
    r = subprocess.run([os.environ['BEND'], f], capture_output=True, text=True); os.remove(f); s = r.stdout.strip().split('\n')[0]
    for m, a in dict(Blocks='B', Machine='M', Game='Game', Rate='Rate').items(): s = re.sub(r'(?:\.\.?/)*(?:model/)?\b%s\.' % m, a + '.', s)
    if not s.startswith('['): sys.exit(r.stdout[-1500:] + r.stderr[-1500:])
    xs = [inside(x) for x in split(s[1:-1])]; out = []
    for d in ds: out.append(xs[:len(d['asks'])]); xs = xs[len(d['asks']):]
    return out
def subst(s, vs):
    ty = dict(vs); return re.sub(r'\b([a-z]+\d*)\b', lambda m: SENT[ty[m[1]]] if m[1] in ty else m[0], s)

def laws(d, line, row, live):
    nm, order, dv, lv, qv, every = (d[k] for k in ('nm', 'order', 'dv', 'lv', 'qv', 'every')); names = [v for v, _ in every]
    asked = asked_of(d, row); runs = runs_of(row)
    parts, feeds = inside(live[0][0]); ps = split(parts[1:-1]); used = []; gates = [j for j in range(len(order)) if ps[j].startswith('B.Gate{')]
    for j in gates:
        if ps[j].startswith(('B.Gate{B.Over', 'B.Gate{B.Under')) : ps[j] = ps[j].replace('{}, None{}, B.Four', '{}, i%d, B.Four' % j); used.append((f'i{j}', 'Maybe<&2, M.Item>'))
    for j, (o_, _) in enumerate(zip(d['on'], ps)):
        if ps[j].startswith('B.Span{') and o_ != 'True{}': ps[j] = ps[j].replace('{}, False{}, None{}', '{}, %s, None{}' % o_, 1); assert o_ in ps[j]; used.append((o_, 'Bool'))
    def state_text(x, but):
        cells, *rest = inside(x); cs = split(cells[1:-1])
        for j in gates:
            c = inside(cs[j]); cs[j] = 'B.Flips{%s}' % ', '.join([c[k] if f'{v}{j}' in but else f'{v}{j}' for k, v in enumerate('enw')] + c[3:])
        return f'B.State{{[{", ".join(cs)}], {", ".join(rest)}}}'
    fl = [v for v in qv if v[0] != 'qt']; plant = lambda: f'{nm}_plant({args(used)})'; state = lambda but: f'{nm}_start({args(fl, but)})'
    o = f'# {line}\ndef {nm}({sig(dv)}) -> B.Design:\n  {d["text"]}\n\ndef {nm}_lit({sig(lv)}) -> +List<Bool>:\n  {" <> ".join(d["on"] + ["os"])}\n\n'
    o += f'def {nm}_parts({sig(used)}) -> +List<B.Part>:\n  [{", ".join(ps)}]\n\ndef {nm}_feeds() -> +List<B.Feed>:\n  {feeds}\n\n'
    o += f'def {nm}_plant({sig(used)}) -> B.Plant:\n  B.Plant{{{nm}_parts({args(used)}), {nm}_feeds()}}\n\ndef {nm}_start({sig(fl)}) -> B.State:\n  {state_text(live[0][1], {})}\n\n'
    o += f'def {nm}_stands({sig(dv)}) -> M.Yes(K.stands({nm}({args(dv)}), {LUCK})):\n  {{==}}\n\n'
    o += f'def {nm}_wired({sig(dv + lv)}) -> {{K.wired(B.site({nm}({args(dv)})), {nm}_lit({args(lv)}), {LUCK}) == {plant()} : B.Plant}}:\n  {{==}}\n\n'
    turn = {v: {'e': 'W.lo', 'n': 'W.hi', 'w': 'False{}'}[v[0]] + (f'(r{v[1:]})' if v[0] != 'w' else '') for v, _ in fl}; D = f'{nm}({args(dv)})'
    o += f'def {nm}_begins({sig(dv)}) -> {{W.begin(B.site({D}), W.site_bits(B.site({D})), {LUCK}) == {state(turn)} : B.State}}:\n  {{==}}\n\n'
    cases = []
    for c, (n, b) in enumerate(runs):
        but = choice(asked, c); fr = [v for v in fl if v[0] not in but]; vs = used + fr; at = f'{nm}_parts({args(used)}), {nm}_feeds()'
        o += f'def {nm}_run{c}({sig(vs)}) -> M.Yes(W.soaked({b}n, B.Live{{B.Plant{{{nm}_parts({args(used)}), {nm}_feeds()}}, F.fast({n}n, {at}, {state(but)})}})):\n  {{==}}\n\n'
        cases.append(f'W.soaks_fast({n}n, {b}n, {at}, {state(but)}, {nm}_run{c}({args(vs)}))')
    vs = used + [v for v in fl if v[0] not in dict(asked)]
    o += f'def {nm}_runs({sig(vs)}{", " if vs and asked else ""}' + ', '.join(f'{v}: Bool' for v, _ in asked) + f') -> W.Soaks(B.Live{{{plant()}, {state({})}}}):\n'
    if not asked: o += f'  {cases[0]}\n'
    else:
        o += f'  match {" ".join(v for v, _ in asked)}:\n'
        for c, x in enumerate(cases): o += '    case ' + ' '.join(['False{}', 'True{}'][c >> k & 1] for k in range(len(asked))) + f':\n      {x}\n'
    lit = f'{nm}_lit({args(lv)})'; init = f'B.init(B.Job{{{D}, M.Nominal{{}}, {LUCK}}})'; poised = f'W.poised({D}, {lit}, W.site_bits(B.site({D})), {LUCK})'; go = [args(vs, turn)] * bool(vs) + [turn[v] for v, _ in asked]
    o += f'\ndef {nm}_soaks({sig(dv + lv)}, +on: {{K.lights(B.site({D})) == {lit} : +List<Bool>}}) -> W.Soaks({init}):\n'
    o += f'  %Equal.sym(B.Live, {init}, {poised}, W.poised_is({D}, {lit}, {LUCK}, {nm}_stands({args(dv)}), on)) : W.Soaks(_)\n'
    o += f'  %Equal.sym(B.Plant, K.wired(B.site({D}), {lit}, {LUCK}), {plant()}, {nm}_wired({args(dv + lv)})) : W.Soaks(B.Live{{_, W.begin(B.site({D}), W.site_bits(B.site({D})), {LUCK})}})\n'
    o += f'  %Equal.sym(B.State, W.begin(B.site({D}), W.site_bits(B.site({D})), {LUCK}), {state(turn)}, {nm}_begins({args(dv)})) : W.Soaks(B.Live{{{plant()}, _}})\n  {nm}_runs({", ".join(go)})\n'
    return o

if __name__ == '__main__':
    f = int(sys.argv[1]); ls = open(f'{here}/designs.txt').read().splitlines(); plan = [l.rstrip('\n').split(';') for l in open(f'{here}/plan{f}.txt')]
    ks = [int(i) for i in sys.argv[3:]]; ds = [shape(i, f, ls, plan) for i in ks]; rows = [plan[i] for i in ks]; ps = printed(ds, rows)
    open(sys.argv[2], 'w').write(HEAD + '\n# Designs of drawing B with two ways, each run until coal or sand lies on the belt behind an outlet. Written by explore/last/built/runs.py.\n\n' + '\n'.join(laws(d, ls[i], plan[i], p) for i, d, p in zip(ks, ds, ps)))
