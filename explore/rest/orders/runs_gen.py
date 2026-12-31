#!/usr/bin/env python3
"""Writes model/LastRuns<g>.bend: closed runs of the designs at full supply up to a leak, one for each start of the gates and sorters that can
matter, and with LastOpen.open_leaks and LastOpenT.turned_leaks two laws a run, for the print and for its quarter turn. Open in them: the box,
the grid's number, each tile's stored rotation (of a gate or sorter only `half` is given), item, link and links where its block doesn't use
them, and which blocks have power besides the smelters and phase conveyors.
The states between the stages are printed by compiled Bend, each stage is checked.

usage: BEND=.../bend runs_gen.py GROUP LINE...    (from the top of the repository; LINE counts the lines of prints.txt from 0, frames 0 and 1)
The clang in PATH must be the system's, not the one that comes with Lean.
"""
import os, re, subprocess, sys, tempfile
STEP = 45
MODS = {'Blocks': 'B', 'Cycle': 'C', 'Game': 'Game', 'LastBlank': 'Blank', 'LastBlankN': 'BlankN', 'LastCanon': 'Canon', 'LastOpen': 'Open', 'LastOpenT': 'OpenT', 'LastQuick': 'Quick', 'LastTurn': 'Turn', 'Machine': 'M', 'Ports': 'P', 'Rate': 'Rate'}
HEAD = 'import Base\n' + ''.join(f'import ./{m}.bend as {a}\n' for m, a in MODS.items()) + '\n'
KIND = {'Phase': 'Phase', 'Over': 'Overflow', 'Under': 'Underflow', 'Router': 'Router', 'Inv': 'Inverted', 'Unl': 'Unloader'}
SIDE = ['East', 'North', 'West', 'South']; TURNS = ('Overflow', 'Underflow', 'Inverted'); LUCK = 'B.Luck{Nil{}, Nil{}}'
ints = lambda s: [int(x) for x in s.split()]

def split(s):
    out = []; d = b = 0
    for i, c in enumerate(s):
        if c in '{[(': d += 1
        elif c in '}])': d -= 1
        elif c == ',' and d == 0: out.append(s[b:i].strip()); b = i+1
    return out + ([s[b:].strip()] if s[b:].strip() else [])
def inside(s): return split(s[s.index('{')+1:-1])

class Print:
    """A line of prints.txt: tiles (x, y, block, item, link) as listed, the node last."""
    def __init__(self, line):
        self.name, sm, node, blocks, ins, outs = line.split(';'); c = ints(sm); w = blocks.split(); self.tiles = [(c[i], c[i+1], 'Smelter', None, None) for i in range(0, len(c), 2)]
        for i in range(0, len(w), 6):
            x, y, item, u, v = ints(' '.join(w[i+1:i+6])); self.tiles.append((x, y, KIND[w[i]], None if item == 9 else ['Coal', 'Sand'][item], None if u < 0 else (u, v)))
        self.node = tuple(ints(node)); self.tiles.append((*self.node, 'Node', None, None)); self.at = {t[:2]: i for i, t in enumerate(self.tiles)}
        full = lambda x, y: 30 if self.tiles[self.at[x, y]][2] == 'Phase' else 11; c = ints(ins); o = ints(outs)
        self.ports = '[' + ', '.join(f'P.Inlet{{{c[i+1]}n, {c[i+2]}n, Game.{SIDE[c[i+3]]}{{}}, M.{["Coal", "Sand"][c[i]]}{{}}, Rate.Rate{{{full(c[i+1], c[i+2])}n, 0n}}}}' for i in range(0, len(c), 4)) + '], [' + \
            ', '.join(f'P.Outlet{{{o[i]}n, {o[i+1]}n, Game.{SIDE[o[i+2]]}{{}}}}' for i in range(0, len(o), 3)) + ']'
        self.lit = [t[:2] for t in self.tiles if t[2] in ('Smelter', 'Phase')]
    def open(self, order):
        def tile(j, i):
            x, y, b, item, to = self.tiles[i]
            if b == 'Phase': return f'Open.phase({x}n, {y}n, {f"Some{{Game.Link{{{to[0]}n, {to[1]}n}}}}" if to else "None{}"}, e{j})'
            if b in ('Inverted', 'Unloader'): return f'Open.picks(B.{b}{{}}, {x}n, {y}n, {f"Some{{M.{item}{{}}}}" if item else "None{}"}, e{j})'
            return f'Open.tile(B.{b}{{}}, {x}n, {y}n, e{j})'
        return f'B.Design{{B.Layout{{w, h, [{", ".join(tile(j, i) for j, i in enumerate(order))}]}}, {self.ports}, [Game.Link{{{self.node[0]}n, {self.node[1]}n}}]}}'
    def closed(self, order, rot):
        def tile(i):
            x, y, b, item, to = self.tiles[i]; ls = '[' + ', '.join(f'Game.Link{{{u}n, {v}n}}' for u, v in self.lit) + ']' if b == 'Node' else 'Nil{}'
            return f'B.Tile{{B.{b}{{}}, {x}n, {y}n, Game.{SIDE[rot.get(i, 0)]}{{}}, {f"Some{{M.{item}{{}}}}" if item else "None{}"}, {f"Some{{Game.Link{{{to[0]}n, {to[1]}n}}}}" if to else "None{}"}, {ls}}}'
        return f'B.Design{{B.Layout{{11n, 2n, [{", ".join(map(tile, order))}]}}, {self.ports}, [Game.Link{{{self.node[0]}n, {self.node[1]}n}}]}}'

class Start:
    def __init__(self, p, turned, l):
        _, rots, ticks, order = [x.strip() for x in l.split(' | ')]; self.p, self.t = p, turned; self.ticks = int(ticks)
        self.order = [p.at[tuple(int(v) for v in g.split(','))] for g in order.split()]; assert sorted(self.order) == list(range(len(p.tiles)))
        self.rot = {p.at[tuple(int(v) for v in g.split(':')[0].split(','))]: int(g.split(':')[1]) for g in rots.split()}; assert set(self.rot.values()) <= {0, 2}
        assert {i for i, t in enumerate(p.tiles) if t[2] in TURNS} == set(self.rot); self.bits = ''.join(str(r >> 1) for _, r in sorted(self.rot.items()))

TYPES = '''
type Box is Data:
  Box{on: +List<Bool>, xs: +List<B.Live>, k: Nat}

def list(n: Nat, +x: B.Live) -> +List<B.Live>:
  match n:
    case 0n:
      [x]
    case 1n+p:
      x <> list(p, C.run(~B.Live, ~B.step, %dn, x))

def stop(b: Bool, k: Nat, m: Nat) -> Nat:
  match b:
    case True{}:
      k
    case False{}:
      m

def first(n: Nat, +k: Nat, +x: B.Live) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+m:
      stop(Canon.faulted(x), k, first(m, 1n+k, B.step(x)))

def box(+d: B.Design, +n: Nat) -> Box:
  +x = B.init(B.Job{d, M.Nominal{}, B.Luck{Nil{}, Nil{}}})
  Box{Canon.lights(B.site(d)), list(n, x), first(600n, 0n, x)}

''' % STEP

def printed(ss):
    f = f'model/LastRunsTmp{os.getpid()}.bend'; x = tempfile.mktemp()
    open(f, 'w').write(HEAD + TYPES + 'def main() -> +List<Box>:\n  [\n' + ',\n'.join(f'    box({s.p.closed(s.order, s.rot)}, {(s.ticks-1)//STEP}n)' for s in ss) + ']\n')
    c = subprocess.run([os.environ['BEND'], f, '-o', x], capture_output=True, text=True); os.remove(f)
    if not os.path.exists(x): sys.exit(c.stdout[-1500:] + c.stderr[-1500:])
    r = subprocess.run([x], capture_output=True, text=True); os.remove(x); s = r.stdout.strip().split('\n')[0]
    for m, a in MODS.items(): s = re.sub(r'(?:\.\.?/)*(?:model/)?\b%s\.' % m, a + '.', s)
    if not s.startswith('['): sys.exit(r.stdout[-1500:] + r.stderr[-1500:])
    return split(s[1:-1])

def after_turn(cell):
    if cell.startswith('B.Lanes'): sys.exit('a junction')
    return re.sub(r'(B\.Partner\{\d+n, )Game\.(\w+)', lambda m: m[1] + 'Game.' + SIDE[(SIDE.index(m[2]) + 3) % 4], cell)

def shared(k, kt, s, box):
    """What the starts with one order have in common: the print before and after the turn, its plant and its start."""
    on, xs, n = inside(box); x = inside(split(xs[1:-1])[0]); on = split(on[1:-1]); plant = x[0]; parts = inside(plant)[0]; N = len(s.order)
    if parts.count('Oven{True') != 4 or 'Oven{False' in parts or 'Span{True{}, False' in parts: sys.exit(k + ': a block without power')
    need = lambda j: (j < N and s.p.tiles[s.order[j]][2] in ('Smelter', 'Phase')) or (j >= N and on[j] == 'True{}')
    ons = '[' + ', '.join('True{}' if need(j) else f'B.bool_at(o, {j}n)' for j in range(len(on))) + ']'; g = [j for j, i in enumerate(s.order) if i in s.rot]
    st = inside(x[1]); cs = split(st[0][1:-1])
    for j in g:
        if not re.fullmatch(r'B\.Flips\{False\{\}, (True|False)\{\}, False\{\}, False\{\}\}', cs[j]): sys.exit(f'{k}: cell {j} is {cs[j]}')
        cs[j] = f'c{j}'
    state = lambda cs: 'B.State{[' + ', '.join(cs) + '], ' + ', '.join(st[1:]) + '}'; cv = ', '.join(f'+c{j}: B.Cell' for j in g)
    ps = '+w: Nat, +h: Nat, ' + ', '.join(f'+e{j}: Open.Rest' for j in range(N)); a = 'w, h, ' + ', '.join(f'e{j}' for j in range(N)); o = f'''
def {k}_on(+o: +List<Bool>) -> +List<Bool>:
  {ons}

def {k}_plant() -> B.Plant:
  {plant}
'''
    for q, p, F, T, sides, live in ((k, s.p, 'Blank', cs, 'north or south', f'{k}_plant()'), (kt, s.t, 'BlankN', [after_turn(c) for c in cs], 'east or west', f'Turn.e_Plant({k}_plant())')):
        now = ', '.join(f'{F}.e_Cell(B.flips_of(Open.rot(e{j})))' for j in g); fr = f'Canon.fresh({q}_print({a}), {k}_on(o), {LUCK})'
        o += f'''
def {q}_print({ps}) -> B.Design:
  {p.open(s.order)}

def {q}_start({cv}) -> B.State:
  {state(T)}

def {q}_even({ps}, +o: +List<Bool>) -> M.Yes({F}.even_live({fr})):
  {{==}}

def {q}_blank({ps}, +o: +List<Bool>) -> {{{F}.e_Live({fr}) == B.Live{{{live}, {q}_start({now})}} : B.Live}}:
  {{==}}
'''
    return o + f'''
def {k}_flat() -> M.Yes(Turn.flat_plant({k}_plant())):
  {{==}}
''', g, ps, a

def law(k, kt, s, box, g, ps, a):
    n = int(inside(box)[2].rstrip('n')); xs = [inside(x) for x in split(inside(box)[1][1:-1])]; r = k + '_' + s.bits; rt = kt + '_' + s.bits
    if n != s.ticks: sys.exit(f'{r}: a leak after {n} ticks, the search says {s.ticks}')
    m = (n-1)//STEP; left = lambda j: f'{n - m*STEP}n' if j == m else f'Nat.add({STEP}n, {left(j+1)})'; at = lambda j: f'B.Live{{{k}_plant(), {r}_at{j*STEP}()}}'
    bit = {j: ('True{}' if s.rot[s.order[j]] else 'False{}') for j in g}
    o = f'''
# ---- {r}: a leak after {n} ticks. {", ".join(f"e{j} at {s.p.tiles[s.order[j]][0]}, {s.p.tiles[s.order[j]][1]} starts with {bit[j]}" for j in g)} ----

def {r}_at0() -> B.State:
  {k}_start({", ".join(f"Open.turned({bit[j]})" for j in g)})
'''
    for j in range(1, m+1): o += f'\ndef {r}_at{j*STEP}() -> B.State:\n  {xs[j][1]}\n'
    for j in range(m, -1, -1):
        if j < m: o += f'\ndef {r}_stage{j*STEP}() -> {{C.run(~B.Live, ~Quick.step, {STEP}n, {at(j)}) == {at(j+1)} : B.Live}}:\n  {{==}}\n'
        o += f'\ndef {r}_from{j*STEP}() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, {left(j)}, {at(j)}))):\n  '
        o += '{==}\n' if j == m else f'Open.onward({STEP}n, {left(j+1)}, {at(j)}, {at(j+1)}, {r}_stage{j*STEP}(), {r}_from{(j+1)*STEP}())\n'
    for q, rq, F, O, live, start in ((k, r, 'Blank', 'Open', f'{k}_plant()', at(0)), (kt, rt, 'BlankN', 'OpenT', f'Turn.e_Plant({k}_plant())', f'Turn.e_Live({at(0)})')):
        d = f'{q}_print({a})'; fr = f'{F}.e_Live(Canon.fresh({d}, {k}_on(o), {LUCK}))'; hy = [(f'h{j}', f'{{{O}.half(Open.rot(e{j})) == {bit[j]} : Bool}}') for j in g]
        now = [f'{F}.e_Cell(B.flips_of(Open.rot(e{j})))' for j in g]; end = [f'{O}.turned({bit[j]})' for j in g]
        o += f'\ndef {rq}_begin({ps}, +o: +List<Bool>{"".join(f", +{x}: {t}" for x, t in hy)}) -> {{{fr} == {start} : B.Live}}:\n'
        for i, j in enumerate(g):
            hole = [now[x] if x < i else end[x] for x in range(len(g))]; hole[i] = '_'
            o += f'  %{O}.turn_is(Open.rot(e{j}), {bit[j]}, h{j}) : {{{fr} == B.Live{{{live}, {q}_start({", ".join(hole)})}} : B.Live}}\n'
        o += f'''  {q}_blank({a}, o)

law {rq}_leaks:
  for +w: Nat
  for +h: Nat
''' + ''.join(f'  for +e{j}: Open.Rest\n' for j in range(len(s.order))) + '  for +o: +List<Bool>\n' + ''.join(f'  for +{x}: {t}\n' for x, t in hy) + f'''  for +lit: {{Canon.lights(B.site({d})) == {k}_on(o) : +List<Bool>}}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, {left(0)}, B.init(B.Job{{{d}, M.Nominal{{}}, {LUCK}}}))))

def {rq}_leaks({a}, o, {", ".join(x for x, _ in hy)}, lit):
  {O}.{"turned" if O == "OpenT" else "open"}_leaks({d}, {k}_on(o), {LUCK}, {left(0)}, {at(0)}, {{==}}, lit, {q}_even({a}, o), {f"{k}_flat(), " if O == "OpenT" else ""}{rq}_begin({a}, o, {", ".join(x for x, _ in hy)}), {r}_from0())
'''
    return o

if __name__ == '__main__':
    here = os.path.dirname(os.path.abspath(__file__)) + '/'; g, want = sys.argv[1], [int(x) for x in sys.argv[2:]]
    lines = open(here + 'prints.txt').read().strip().split('\n'); by = {tuple(l.split(';')[0].split()[:2]): l for l in lines}; ss = []; keys = []
    for w in want:
        f, kk = lines[w].split(';')[0].split()[:2]; assert f in ('F0', 'F1'); turn = {'F0': 'F3', 'F1': 'F2'}[f]; other = by.get((turn, kk))
        p = Print(lines[w])
        if other is None:    # C: the turned print is the mirror image of another line of C, which frame 2 lists; turn this one by itself
            sys.path.insert(0, here); from frames import framed; other = ';'.join(framed(open(here + 'cases.txt').read().split('\n')[int(kk[1:])], 3, f'{turn} {kk}'))
        t = Print(other); orders = []
        for l in open(here + 'starts.txt'):
            if int(l.split(' | ')[0]) != w: continue
            s = Start(p, t, l)
            if s.order not in orders: orders.append(s.order)
            v = 'abcdefgh'[orders.index(s.order)]; ss.append(s); keys.append((f'{f.lower()}{kk.lower()}{v}', f'{turn.lower()}{kk.lower()}{v}'))
    text = HEAD + """# Runs of prints with one coal and one sand inlet at full supply, each up to a leak. Written by explore/rest/orders/runs_gen.py.
# f0k16a_01_leaks is about line 16 of explore/rest/orders/cases.txt in frame 0 (frames.py), in the first of the tile orders chosen for it, when its
# gates and sorters start with the bits 0 and 1. The law with f3 is about the same print after a quarter turn and rests on the same run (f1 and
# f2 likewise). Open are the box, what a tile stores without using it, and the power of the blocks that need none.
"""
    done = {}; total = 0
    for (k, kt), s, b in zip(keys, ss, printed(ss)):
        if k not in done: t, *rest = shared(k, kt, s, b); text += f'\n# ==== {k}: {s.p.name} ====\n' + t; done[k] = rest
        text += law(k, kt, s, b, *done[k]); total += s.ticks
    open(f'model/LastRuns{g}.bend', 'w').write(text); print(g, len(ss), 'runs', len(done), 'orders', len(text), 'bytes', total, 'ticks')
