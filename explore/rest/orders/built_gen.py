#!/usr/bin/env python3
"""Writes model/LastRun<k>.bend for lines of cases.txt: the design in the order of picked.txt runs into a fault at full
supply, so it doesn't work, and no other order of its tiles works in whatever order it is built.
The states between are printed by Bend itself (as in explore/last/tests.py of claude/bend2-last), each stage is checked.

usage: BEND=.../bend built_gen.py LINE... | all   (from the top of the repository; LINE counts from 0).
The clang in PATH must be the system's, not the one that comes with Lean.
"""
import os, re, subprocess, sys, tempfile
STEP = 8
MODS = {'Blocks': 'B', 'Cycle': 'C', 'Game': 'Game', 'Last': 'Last', 'LastAnyBuild': 'X', 'Law': 'L', 'Machine': 'M', 'Ports': 'P', 'Rate': 'Rate', 'Yield': 'Y'}
HEAD = 'import Base\n' + ''.join(f'import ./{m}.bend as {a}\n' for m, a in MODS.items()) + '\n'
KIND = {'Phase': 'Phase', 'Over': 'Overflow', 'Under': 'Underflow', 'Router': 'Router', 'Inv': 'Inverted', 'Unl': 'Unloader'}
SIDE = ['East', 'North', 'West', 'South']

def ints(s): return [int(x) for x in s.split()]

def design(line, order):
    name, sm, node, blocks, ins, outs = line.split(';')
    tiles = {}; tile = lambda b, x, y, item='None{}', to='None{}', ls='[]': f'B.Tile{{B.{b}{{}}, {x}n, {y}n, Game.East{{}}, {item}, {to}, {ls}}}'
    for x in ints(sm): tiles[x, 0] = tile('Smelter', x, 0)
    w = blocks.split(); lit = [(x, 0) for x in ints(sm)]
    for i in range(0, len(w), 6):
        x, y, item, u, v = ints(' '.join(w[i+1:i+6]))
        tiles[x, y] = tile(KIND[w[i]], x, y, 'None{}' if item == 9 else 'Some{M.%s{}}' % ['Coal', 'Sand'][item], 'None{}' if u < 0 else f'Some{{Game.Link{{{u}n, {v}n}}}}')
        if w[i] == 'Phase': lit.append((x, y))
    nx, ny = ints(node); tiles[nx, ny] = tile('Node', nx, ny, ls='[' + ', '.join(f'Game.Link{{{x}n, {y}n}}' for x, y in lit) + ']')
    at = [tuple(int(k) for k in p.split(',')) for p in order.split()]; assert sorted(at) == sorted(tiles), (at, tiles)
    c = ints(ins); r = iter('ab')
    pi = ', '.join(f'P.Inlet{{{c[i+1]}n, {c[i+2]}n, Game.{SIDE[c[i+3]]}{{}}, M.{["Coal", "Sand"][c[i]]}{{}}, {next(r)}}}' for i in range(0, len(c), 4))
    c = ints(outs); po = ', '.join(f'P.Outlet{{{c[i]}n, {c[i+1]}n, Game.{SIDE[c[i+2]]}{{}}}}' for i in range(0, len(c), 3))
    return ',\n    '.join(tiles[p] for p in at), f'[{pi}], [{po}], [Game.Link{{{nx}n, {ny}n}}]'

def split(s):
    out = []; d = b = 0
    for i, c in enumerate(s):
        if c in '{[(': d += 1
        elif c in '}])': d -= 1
        elif c == ',' and d == 0: out.append(s[b:i].strip()); b = i+1
    return out + [s[b:].strip()]

def inside(s): return split(s[s.index('{')+1:-1])

def body(k, line, order):
    ts, rest = design(line, order)
    return f'''# Line {k} of explore/rest/orders/cases.txt: {line.split(";")[0]}
# Written by explore/rest/orders/built_gen.py.

def tiles() -> +List<B.Tile>:
  [{ts}]

# Its tiles in the order ts, with any rates of its own.
def print(+ts: +List<B.Tile>, +a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{{B.Layout{{11n, 2n, ts}}, {rest}}}

def luck() -> B.Luck:
  B.Luck{{Nil{{}}, Nil{{}}}}
'''

TYPES = '''
type Box is Data:
  Box{d: B.Design, s: B.Site, xs: +List<B.Live>, k: Nat}

def luck() -> B.Luck:
  B.Luck{Nil{}, Nil{}}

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
      stop(Last.faulted(x), k, first(m, 1n+k, B.step(x)))

def box(+e: B.Design, +n: Nat) -> Box:
  +d = Last.filled(e)
  +x = B.init(B.Job{d, M.Nominal{}, luck()})
  Box{d, B.site(d), list(n, x), first(600n, 0n, x)}

'''

# One program for all of them: compiling is the slow part.
def printed(jobs):
    f = 'model/LastRunTmp.bend'; x = tempfile.mktemp()
    one = 'Rate.Rate{0n, 0n}'
    ds = []
    for k, line, order, ticks in jobs:
        ts, rest = design(line, order); rest = re.sub(r', ([ab])\}', ', ' + one + '}', rest)
        ds.append(f'    box(B.Design{{B.Layout{{11n, 2n, [{ts}]}}, {rest}}}, {ticks//STEP + 2}n)')
    open(f, 'w').write(HEAD + TYPES % STEP + 'def main() -> +List<Box>:\n  [\n' + ',\n'.join(ds) + ']\n')
    c = subprocess.run([os.environ['BEND'], f, '-o', x], capture_output=True, text=True); os.remove(f)
    if not os.path.exists(x): sys.exit(c.stdout[-1500:] + c.stderr[-1500:])
    r = subprocess.run([x], capture_output=True, text=True); os.remove(x); s = r.stdout.strip().split('\n')[0]
    for m, a in MODS.items(): s = re.sub(r'(?:\.\.?/)*(?:model/)?\b%s\.' % m, a + '.', s)
    s = re.sub(r'(?:\.\.?/)*(?:model/)?\bLastRunTmp\.', '', s)
    if not s.startswith('['): sys.exit(r.stdout[-1500:] + r.stderr[-1500:])
    return split(s[1:-1])

def made(k, line, order, s):
    b = body(k, line, order)
    full, site, xs, n = inside(s); n = int(n.rstrip('n')); xs = [inside(x) for x in split(xs[1:-1])]
    if not n: sys.exit(f'{k}: no fault')
    parts, feeds = inside(xs[0][0])
    if 'Oven{False' in parts or 'Span{True{}, False' in parts or parts.count('Oven{True') != 4: sys.exit(f'{k}: a block without power')
    live = 'B.Live{B.Plant{parts(), feeds()}, state()}'
    o = HEAD + b + f'''
def full() -> B.Design:
  {full}

def site() -> B.Site:
  {site}

def parts() -> +List<B.Part>:
  {parts}

def feeds() -> +List<B.Feed>:
  {feeds}

def state() -> B.State:
  {xs[0][1]}

def at_full(+a: Rate.Rate, +b: Rate.Rate) -> {{Last.filled(print(tiles(), a, b)) == full() : B.Design}}:
  {{==}}

def begun() -> {{B.init(B.Job{{full(), M.Nominal{{}}, luck()}}) == {live} : B.Live}}:
  Last.begun(full(), luck(), site(), B.Plant{{parts(), feeds()}}, state(), {{==}}, {{==}}, {{==}}, {{==}}, {{==}})
'''
    at = lambda j: live if j == 0 else f'B.Live{{B.Plant{{parts(), feeds()}}, at{j*STEP}()}}'
    m = (n-1)//STEP; left = lambda j: f'{n - m*STEP}n' if j == m else f'Nat.add({STEP}n, {left(j+1)})'  # as a sum: from a plain number the kernel unfolds the whole run
    for j in range(1, m+1): o += f'\ndef at{j*STEP}() -> B.State:\n  {xs[j][1]}\n'
    for j in range(m, -1, -1):
        o += f'\ndef from{j*STEP}() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, {left(j)}, {at(j)}))):\n  '
        o += '{==}\n' if j == m else f'Last.onward({STEP}n, {left(j+1)}, {at(j)}, {at(j+1)}, {{==}}, from{(j+1)*STEP}())\n'
    o += f'''
# All its smelters and phase conveyors have power in this order: it fails by a leak, not for want of power.
def powered() -> M.Yes(X.all_lit(parts())):
  {{==}}

# In this order it serves no request that needs four smelters.
def fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +four: Last.Needs_four(q, n), w: L.works(q, print(tiles(), a, b), n)) -> Empty:
  Last.run_off(q, print(tiles(), a, b), n, four, luck(), full(), {live}, {left(0)}, at_full(a, b), begun(), from0(), w)

# So in no order ts of its tiles does it work in whatever order it is built.
law never_built:
  for +q: Rate.Request
  for +n: Nat
  for +ts: +List<B.Tile>
  for +a: Rate.Rate
  for +b: Rate.Rate
  for +same: M.Yes(X.rearranged(ts, tiles()))
  for +four: Last.Needs_four(q, n)
  for w: X.Built(q, print(ts, a, b), n)
  Empty

def never_built(q, n, ts, a, b, same, four, w):
  X.one_order_fails(q, print(ts, a, b), n, tiles(), same, v => fails(q, n, a, b, four, v), w)
'''
    open(f'model/LastRun{k}.bend', 'w').write(o); return n

here = os.path.dirname(os.path.abspath(__file__)); cases = open(here + '/cases.txt').read().strip().split('\n'); picked = open(here + '/picked.txt').read().strip().split('\n')
ks = range(len(cases)) if sys.argv[1:] == ['all'] else [int(k) for k in sys.argv[1:]]
ticks = lambda k: int(picked[k].split('tick ')[1].split()[0])
jobs = [(k, cases[k], picked[k].split('|')[2], ticks(k)) for k in ks]
for (k, line, order, t), s in zip(jobs, printed(jobs)):
    print(f'{k}: fault after {made(k, line, order, s)} ticks (simulator {t})', flush=True)
