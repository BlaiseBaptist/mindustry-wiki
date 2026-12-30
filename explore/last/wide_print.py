#!/usr/bin/env python3
"""Flow.Last says nothing of the size of the box. This runs an 11 x 5 print whose smelters stand as in a listed drawing, with room for belts above
them, on the machine of model/Blocks.bend. Prints: placed, legal, listed and needs all four, area; then for each supply
(both at the least a request of 4.55 a second allows, sand full, coal full, both full) and luck the silicon after each of
STRETCHES (10) stretches of 600 ticks, and 1 if there was a fault.

usage: BEND=.../bend wide_print.py [SEED] [GATE] [STRETCHES]   (from the top of the repository)
"""
import os, random, subprocess, sys
seed = int(sys.argv[1]) if len(sys.argv) > 1 else 1; gate = sys.argv[2] if len(sys.argv) > 2 else 'Underflow'
parts = int(sys.argv[3]) if len(sys.argv) > 3 else 10
g = random.Random(seed)
def t(b, x, y, r='East', item='None{}', links=''): return f'B.Tile{{B.{b}{{}}, {x}n, {y}n, Game.{r}{{}}, {item}, None{{}}, [{links}]}}'
S = 'Some{M.%s{}}'
sm = [0, 3, 6, 9]
ts = [t('Smelter', x, 0) for x in sm]
ts.append(t('Node', 5, 0, links=', '.join(f'Game.Link{{{x}n, 0n}}' for x in sm)))
# sand: row 2, a gate over each smelter, junctions where the coal comes down, silicon runs along to the end
row = {0:'Titanium', 1:gate, 2:'Junction', 3:gate, 4:'Titanium', 5:'Titanium', 6:gate, 7:'Titanium', 8:'Junction', 10:'Titanium'}
ts += [t(b, x, 2) for x, b in row.items()] + [t('Inverted', 9, 2, item=S % 'Sand')]
# coal: row 4, down at columns 2 and 8, to the smelters on both sides of the gap
ts += [t('Titanium', x, 4) for x in (0, 1, 3, 4, 5, 6, 7)] + [t('Router', 2, 4), t('Titanium', 8, 4, 'South'), t('Titanium', 2, 3, 'South'), t('Titanium', 8, 3, 'South')]
ts += [t('Inverted', x, 1, item=S % 'Coal') for x in (2, 8)]
n = len(ts)
luck = lambda: 'B.Luck{[' + ', '.join('B.Row{[%s]}' % ', '.join(f'{g.randrange(4)}n' for _ in range(4)) for _ in range(n + 6)) + '], []}'
def design(a, b): return ('B.Design{B.Layout{11n, 5n, [' + ',\n    '.join(ts) + f']}},\n    [P.Inlet{{0n, 2n, Game.West{{}}, M.Sand{{}}, {a}}}, P.Inlet{{0n, 4n, Game.West{{}}, M.Coal{{}}, {b}}}], '
    '[P.Outlet{10n, 2n, Game.East{}}], [Game.Link{5n, 0n}]}')
lucks = ['B.Luck{Nil{}, Nil{}}'] + [luck() for _ in range(3)]
low = 'd(Rate.Rate{91n, 9n}, Rate.Rate{91n, 19n})'; full = 'd(Rate.Rate{30n, 0n}, Rate.Rate{30n, 0n})'
sand = 'd(Rate.Rate{30n, 0n}, Rate.Rate{91n, 19n})'; coal = 'd(Rate.Rate{91n, 9n}, Rate.Rate{30n, 0n})'
runs = ', '.join(f'marks({parts}n, Got{{0n, B.init(B.Job{{{d}, M.Nominal{{}}, {l}}})}})' for d in (low, sand, coal, full) for l in lucks)
text = f'''import Base
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/PortFacts.bend as PF
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate
import ../../model/SharedSize.bend as S

def d(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  {design('a', 'b')}

def q() -> Rate.Request:
  Rate.Request{{Rate.Rate{{91n, 19n}}, Rate.Rate{{91n, 19n}}, Rate.Rate{{91n, 9n}}}}

type Got is Data:
  Got{{made: Nat, x: B.Live}}

def go(n: Nat, +a: Nat, +x: B.Live) -> Got:
  match n:
    case 0n:
      Got{{a, x}}
    case 1n+m:
      +y = B.step(x)
      go(m, Nat.add(a, B.silicon(y)), y)

def made(g: Got) -> Nat:
  match g:
    case Got{{a, x}}:
      a

def marks(n: Nat, g: Got) -> +List<Nat>:
  match n g:
    case 0n Got{{+a, +x}}:
      [M.ones(Last.faulted(x))]
    case 1n+m Got{{+a, +x}}:
      +h = go(600n, a, x)
      made(h) <> marks(m, h)

def main() -> +List<+List<Nat>>:
  [[M.ones(B.placed({low})), M.ones(L.legal({low}, q())), M.ones(S.listed(S.left_22(), S.drawing_of({low}))), M.ones(Nat.is_le(91n, F.units(q()))), PF.area({low})], {runs}]
'''
here = os.path.dirname(os.path.abspath(__file__)); f = f'{here}/wide_tmp{seed}.bend'; open(f, 'w').write(text)
r = subprocess.run([os.environ['BEND'], f, '-o', f'{here}/wide_tmp{seed}.exe'], capture_output=True, text=True)
if os.path.exists(f'{here}/wide_tmp{seed}.exe'):
    print(subprocess.run([f'{here}/wide_tmp{seed}.exe'], capture_output=True, text=True).stdout.replace('], [', '],\n['))
    os.remove(f'{here}/wide_tmp{seed}.exe'); os.remove(f)
else: print(r.stdout[-1500:], r.stderr[-1500:])
