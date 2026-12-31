#!/usr/bin/env python3
"""Writes model/LastRuns<g>.bend: runs of the 112 designs at full supply up to a leak, on LastCanon.leaks_on.
One law a line of turns.txt. Left open: the box, the grid's number and links of the node, of each block the rotation (a gate's only
up to the turn bits the run reads), the item and link stored on a block that doesn't use them.
The states between are printed by compiled Bend, each stage is checked.

usage: BEND=.../bend runs_gen.py GROUP LINE...    (from the top of the repository; LINE of turns.txt counts from 0)
The clang in PATH must be the system's, not the one that comes with Lean.
"""
import os, re, subprocess, sys, tempfile
STEP = 8
MODS = {'Blocks': 'B', 'Cycle': 'C', 'Game': 'Game', 'LastCanon': 'Canon', 'LastQuick': 'Quick', 'Machine': 'M', 'Ports': 'P', 'Rate': 'Rate'}
HEAD = 'import Base\n' + ''.join(f'import ./{m}.bend as {a}\n' for m, a in MODS.items()) + '\n'
KIND = {'Phase': 'Phase', 'Over': 'Overflow', 'Under': 'Underflow', 'Router': 'Router', 'Inv': 'Inverted', 'Unl': 'Unloader'}
SIDE = ['East', 'North', 'West', 'South']
GATES = ('Overflow', 'Underflow')

def ints(s): return [int(x) for x in s.split()]

class Case:
    def __init__(self, k, cases, turn):
        line, name, gates, times, order = [x.strip() for x in turn.split(' | ')]
        self.k = k; self.name = name
        self.gates = [tuple(int(v) for v in g.split(',')) for g in re.findall(r'\((\d+, \d+)\)', gates.split('rot')[0])]
        self.rot = ints(gates.split('rot [')[1].split(']')[0].replace(',', ' ')); self.reads = [r.strip('-') for r in gates.split('reads ')[1].split(',')]
        self.ticks = int(times.split()[1]); _, sm, node, blocks, ins, outs = cases[int(line)].split(';')
        t = {(x, 0): ('Smelter', None, None) for x in ints(sm)}; w = blocks.split(); lit = [(x, 0) for x in ints(sm)]
        for i in range(0, len(w), 6):
            x, y, item, u, v = ints(' '.join(w[i+1:i+6])); t[x, y] = (KIND[w[i]], None if item == 9 else ['Coal', 'Sand'][item], None if u < 0 else (u, v))
            if w[i] == 'Phase': lit.append((x, y))
        self.node = tuple(ints(node)); t[self.node] = ('Node', None, None); self.lit = lit; self.t = t
        self.at = [tuple(ints(p.replace(',', ' '))) for p in order.split()]; assert sorted(self.at) == sorted(t)
        c = ints(ins); full = lambda x, y: 30 if t[x, y][0] == 'Phase' else 11
        self.ins = ', '.join(f'P.Inlet{{{c[i+1]}n, {c[i+2]}n, Game.{SIDE[c[i+3]]}{{}}, M.{["Coal", "Sand"][c[i]]}{{}}, Rate.Rate{{{full(c[i+1], c[i+2])}n, 0n}}}}' for i in range(0, len(c), 4))
        c = ints(outs); self.outs = ', '.join(f'P.Outlet{{{c[i]}n, {c[i+1]}n, Game.{SIDE[c[i+2]]}{{}}}}' for i in range(0, len(c), 3))
    def tile(self, j, open_):
        x, y = self.at[j]; b, item, to = self.t[x, y]
        r = f's{j}' if open_ else 'Game.%s{}' % SIDE[self.rot[self.gates.index((x, y))] if (x, y) in self.gates else 0]
        if b in GATES + ('Smelter', 'Node', 'Router', 'Phase'): it = f'i{j}' if open_ else 'None{}'
        else: it = f'Some{{M.{item}{{}}}}' if item else 'None{}'
        l = f'Some{{Game.Link{{{to[0]}n, {to[1]}n}}}}' if to else 'None{}' if b == 'Phase' or not open_ else f't{j}'
        ls = f'k{j}' if open_ else '[' + ', '.join(f'Game.Link{{{u}n, {v}n}}' for u, v in self.lit) + ']' if b == 'Node' else 'Nil{}'
        return f'B.Tile{{B.{b}{{}}, {x}n, {y}n, {r}, {it}, {l}, {ls}}}'
    def opens(self):
        o = []
        for j, p in enumerate(self.at):
            b, item, to = self.t[p]; o.append((f's{j}', 'Game.Rot'))
            if b in GATES + ('Smelter', 'Node', 'Router', 'Phase'): o.append((f'i{j}', 'Maybe<&2, M.Item>'))
            if b != 'Phase': o.append((f't{j}', 'Maybe<&2, Game.Link>'))
            o.append((f'k{j}', '+List<Game.Link>'))
        return [('w', 'Nat'), ('h', 'Nat')] + o
    def design(self, open_):
        sep = ',\n    ' if open_ else ', '
        return f'B.Design{{B.Layout{{{"w, h" if open_ else "11n, 2n"}, [{sep.join(self.tile(j, open_) for j in range(len(self.at)))}]}}, [{self.ins}], [{self.outs}], [Game.Link{{{self.node[0]}n, {self.node[1]}n}}]}}'

def split(s):
    out = []; d = b = 0
    for i, c in enumerate(s):
        if c in '{[(': d += 1
        elif c in '}])': d -= 1
        elif c == ',' and d == 0: out.append(s[b:i].strip()); b = i+1
    return out + ([s[b:].strip()] if s[b:].strip() else [])
def inside(s): return split(s[s.index('{')+1:-1])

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

def printed(cs):
    f = f'model/LastRunsTmp{os.getpid()}.bend'; x = tempfile.mktemp()
    open(f, 'w').write(HEAD + TYPES + 'def main() -> +List<Box>:\n  [\n' + ',\n'.join(f'    box({c.design(False)}, {c.ticks//STEP + 2}n)' for c in cs) + ']\n')
    c = subprocess.run([os.environ['BEND'], f, '-o', x], capture_output=True, text=True); os.remove(f)
    if not os.path.exists(x): sys.exit(c.stdout[-1500:] + c.stderr[-1500:])
    r = subprocess.run([x], capture_output=True, text=True); os.remove(x); s = r.stdout.strip().split('\n')[0]
    for m, a in MODS.items(): s = re.sub(r'(?:\.\.?/)*(?:model/)?\b%s\.' % m, a + '.', s)
    if not s.startswith('['): sys.exit(r.stdout[-1500:] + r.stderr[-1500:])
    return split(s[1:-1])

def cells(state, c, bits):
    """The state with the turn bits that the run doesn't read as variables. bits: gate's place in the list -> its cell."""
    a = inside(state); cs = split(a[0][1:-1])
    for j, v in bits.items(): cs[j] = v(cs[j])
    return 'B.State{[' + ', '.join(cs) + '], ' + ', '.join(a[1:]) + '}'

def law(c, box):
    k = f'r{c.k}'; on, xs, n = inside(box); n = int(n.rstrip('n')); xs = [inside(x) for x in split(xs[1:-1])]; on = split(on[1:-1])
    if not n: sys.exit(k + ': no leak')
    plant = xs[0][0]; parts, feeds = inside(plant)
    if parts.count('Oven{True') != 4 or 'Oven{False' in parts or 'Span{True{}, False' in parts: sys.exit(k + ': a block without power')
    N = len(c.at); need = lambda j: (j < N and c.t[c.at[j]][0] in ('Smelter', 'Phase')) or (j >= N and on[j] == 'True{}')
    ons = [on[j] if need(j) else f'o{j}' for j in range(len(on))]; ov = [(o, 'Bool') for o in ons if o[0] == 'o']
    # bits of the gates: e (odd rotation) and n (West, South); those that the run doesn't read stay open
    bits = {}; bv = []; hy = []; cond = []
    for g, r, known in zip(c.gates, c.rot, c.reads):
        j = c.at.index(g)
        val = {'e': ['False{}', 'True{}'][r & 1], 'n': ['False{}', 'True{}'][r >> 1]}
        e, m = (val[b] if b in known else f'{b}{j}' for b in 'en')
        for b in 'en':
            if b not in known: bv.append((f'{b}{j}', 'Bool'))
        def put(cell, e=e, m=m, known=known, val=val):
            a = inside(cell); return 'B.Flips{%s, %s, %s}' % (e if 'e' not in known else a[0], m if 'n' not in known else a[1], ', '.join(a[2:]))
        bits[j] = put; hy.append((f'h{j}', f'{{B.flips_of(s{j}) == B.Flips{{{e}, {m}, False{{}}, False{{}}}} : B.Cell}}', j, e, m))
    ps = split(parts[1:-1]); iv = [(f'i{j}', 'Maybe<&2, M.Item>') for j in sorted(bits)]  # the item a gate stores, never used
    for j in bits: a = inside(ps[j]); ps[j] = f'B.Gate{{{a[0]}, i{j}, {a[2]}}}'
    parts = '[' + ', '.join(ps) + ']'
    st = [cells(x[1], c, bits) for x in xs]; par = lambda vs: ', '.join(f'+{a}: {t}' for a, t in vs); arg = lambda vs: ', '.join(a for a, t in vs)
    raw = cells(xs[0][1], c, {j: (lambda cell, j=j: f'c{j}') for j in bits}); cv = [(f'c{j}', 'B.Cell') for j in bits]
    pl = f'B.Plant{{{k}_parts({arg(iv)}), {k}_feeds()}}'; op = c.opens(); at = lambda j: f'B.Live{{{pl}, {k}_at{j*STEP}({arg(bv)})}}'
    m = (n-1)//STEP; left = lambda j: f'{n - m*STEP}n' if j == m else f'Nat.add({STEP}n, {left(j+1)})'
    o = f'''
# ---- {c.name}: rotations {c.rot} of the gates {c.gates}, a leak after {n} ticks ----

def {k}_print({par(op)}) -> B.Design:
  {c.design(True)}

def {k}_on({par(ov)}) -> +List<Bool>:
  [{", ".join(ons)}]

def {k}_parts({par(iv)}) -> +List<B.Part>:
  {parts}

def {k}_feeds() -> +List<B.Feed>:
  {feeds}

def {k}_start({par(cv)}) -> B.State:
  {raw}
'''
    for j in range(m+1): o += f'\ndef {k}_at{j*STEP}({par(bv)}) -> B.State:\n  {st[j]}\n'
    for j in range(m, -1, -1):
        o += f'\ndef {k}_from{j*STEP}({par(iv + bv)}) -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, {left(j)}, {at(j)}))):\n  '
        o += '{==}\n' if j == m else f'onward({STEP}n, {left(j+1)}, {at(j)}, {at(j+1)}, {{==}}, {k}_from{(j+1)*STEP}({arg(iv + bv)}))\n'
    d = f'{k}_print({arg(op)})'; onl = f'{k}_on({arg(ov)})'; lk = 'B.Luck{Nil{}, Nil{}}'; tot = left(0)
    flips = ', '.join(f'B.flips_of(s{j})' for j in bits); allv = op + ov + bv
    o += f'''
def {k}_fresh({par(op + ov)}) -> {{Canon.fresh({d}, {onl}, {lk}) == B.Live{{{pl}, {k}_start({flips})}} : B.Live}}:
  {{==}}

law {k}_leaks:
''' + ''.join(f'  for +{a}: {t}\n' for a, t in allv) + ''.join(f'  for +{a}: {t}\n' for a, t, *_ in hy) + f'''  for +lit: {{Canon.lights(B.site({d})) == {onl} : +List<Bool>}}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, {tot}, B.init(B.Job{{{d}, M.Nominal{{}}, {lk}}}))))

def {k}_leaks({", ".join([a for a, t in allv] + [h[0] for h in hy] + ["lit"])}):
  Canon.leaks_on({d}, {onl}, {lk}, {tot}, {{==}}, lit,
    (%Equal.sym(B.Live, Canon.fresh({d}, {onl}, {lk}), B.Live{{{pl}, {k}_start({flips})}}, {k}_fresh({arg(op + ov)})) : M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, {tot}, _)))
'''
    done = [f'B.flips_of(s{j})' for j in bits]
    for i, (a, t, j, e, mm) in enumerate(hy):
        to = f'B.Flips{{{e}, {mm}, False{{}}, False{{}}}}'; hole = done[:]; hole[i] = '_'
        o += f'     %Equal.sym(B.Cell, B.flips_of(s{j}), {to}, {a}) : M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, {tot}, B.Live{{{pl}, {k}_start({", ".join(hole)})}})))\n'; done[i] = to
    zero = f'B.Live{{{pl}, {k}_at0({arg(bv)})}}'
    return o + f'''     %Quick.steps_same({tot}, {zero}) : M.Yes(Canon.faulted(_))
     {k}_from0({arg(iv + bv)})))
'''

ONWARD = '''def onward(+a: Nat, +b: Nat, +x: B.Live, +y: B.Live, e: {C.run(~B.Live, ~Quick.step, a, x) == y : B.Live}, f: M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, b, y)))) ->
    M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(a, b), x))):
  %Equal.sym(B.Live, C.run(~B.Live, ~Quick.step, Nat.add(a, b), x), C.run(~B.Live, ~Quick.step, b, C.run(~B.Live, ~Quick.step, a, x)), C.run_add(~B.Live, ~Quick.step, a, b, x)) : M.Yes(Canon.faulted(_))
  %Equal.sym(B.Live, C.run(~B.Live, ~Quick.step, a, x), y, e) : M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, b, _)))
  f
'''

if __name__ == '__main__':
    here = os.path.dirname(os.path.abspath(__file__)) + '/'
    cases = open(here + 'cases.txt').read().split('\n'); turns = open(here + 'turns.txt').read().strip().split('\n')
    g, want = sys.argv[1], [int(x) for x in sys.argv[2:]]; cs = [Case(k, cases, turns[k]) for k in want]
    text = HEAD + """# Runs of prints with one coal and one sand inlet at full supply, each up to a leak. Written by explore/rest/orders/runs_gen.py.
# Each law is about a design with open arguments: its box, the rotations, items and links that its blocks don't use, the node's links and the
# power of the blocks that need none (lit says that the smelters and phase conveyors have it).

""" + ONWARD + ''.join(law(c, b) for c, b in zip(cs, printed(cs)))
    open(f'model/LastRuns{g}.bend', 'w').write(text); print(g, len(cs), 'runs', len(text), 'bytes')
