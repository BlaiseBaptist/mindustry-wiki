"""Writes tests/model/cheap_trail.bend: the evidence `Escapes` against one print with its tiles shuffled.
python3 explore/cheap/trail_test.py BD   (BD: the command that starts bend)"""
import os, re, subprocess, sys
bd = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__)); tests = os.path.join(here, '../../tests/model')
names = {'Blocks': 'B', 'Game': 'Game', 'Machine': 'M', 'Ports': 'P', 'Rate': 'R'}
head = '''import Base
import ../../model/Blocks.bend as B
import ../../model/CheapTest.bend as Test
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/LastGiven.bend as G
import ../../model/LastSplit.bend as S
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule

# Law test for the evidence `Escapes` (model/CheapTest.bend). Written by explore/cheap/trail_test.py.
# Sand comes over a titanium conveyor to a router at the outlet, and leaves before there is any silicon.

def tile(b: B.Block, x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{b, x, y, rot, None{}, None{}, []}

def inlet(x: Nat, y: Nat, from: Game.Rot, i: M.Item) -> P.Inlet:
  P.Inlet{x, y, from, i, R.Rate{0n, 0n}}

# The tiles stand in no special order.
def d() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      tile(B.Router{}, 1n, 2n, Game.East{}),
      tile(B.Smelter{}, 2n, 1n, Game.East{}),
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}]},
      tile(B.Titanium{}, 0n, 2n, Game.East{}),
      tile(B.Smelter{}, 0n, 0n, Game.East{})]},
    [inlet(0n, 2n, Game.West{}, M.Sand{}), inlet(0n, 2n, Game.North{}, M.Coal{})],
    [P.Outlet{1n, 2n, Game.North{}}],
    [Game.Link{3n, 0n}]}

# The luck puts the outlet first at the router. Then the titanium conveyor, the router, the conveyor outside the outlet.
def trail() -> S.Trail:
  S.Trail{B.Luck{[B.Row{[3n]}], []}, 0n, [3n, 0n, 6n]}

'''
def show(what, kind, before):
    p = os.path.join(tests, f'zz_trail_{kind}.bend')
    open(p, 'w').write(head + before + f'\ndef main() -> B.{kind}:\n  {what}\n')
    try: out = subprocess.run([bd, p], capture_output=True, text=True, timeout=100).stdout.strip()
    finally: os.remove(p)
    assert out.startswith('../../model/Blocks.' + kind), out[:500]
    return re.sub(r'\.\./\.\./model/(\w+)\.', lambda m: names[m[1]] + '.', out)
body = ''
for name, kind, what in [('full', 'Design', 'Last.filled(d())'), ('site', 'Site', 'B.site(full())'), ('plant', 'Plant', 'B.plant_of(site(), M.Nominal{}, S.luck_of(trail()))')]:
    body += f'def {name}() -> B.{kind}:\n  {show(what, kind, body)}\n\n'
body += '''def is_full() -> {full() == Last.filled(d()) : B.Design}:
  {==}

def is_site() -> {site() == B.site(full()) : B.Site}:
  {==}

def is_plant() -> {plant() == B.plant_of(site(), M.Nominal{}, S.luck_of(trail())) : B.Plant}:
  {==}

def runs() -> M.Yes(S.rushes(60n, S.parts_of(plant()), S.feeds_of(plant()), trail())):
  {==}

def three() -> R.Rate:
  R.Rate{3n, 0n}

# Over variables, so that the kernel doesn't run anything here.
def by_trail(+q: R.Request, +d: B.Design, +t: S.Trail, +two: Test.Needs_two(q), +u: Test.Upto(q, three()), +f: B.Design, +s: B.Site, +p: B.Plant, a: {f == Last.filled(d) : B.Design}, b: {s == B.site(f) : B.Site},
    c: {p == B.plant_of(s, M.Nominal{}, S.luck_of(t)) : B.Plant}, +r: M.Yes(S.rushes(60n, S.parts_of(p), S.feeds_of(p), t)), w: Rule.works(q, d, 1n)) -> Empty:
  Test.shown_fails(Test.Escapes{t}, q, d, three(), two, u, G.given(d, t, f, s, p, a, b, c, r), w)

def never(+q: R.Request, +two: Test.Needs_two(q), +u: Test.Upto(q, three()), +e: B.Design, +same: {e == d() : B.Design}, w: Rule.works(q, e, 1n)) -> Empty:
  by_trail(q, e, trail(), two, u, full(), site(), plant(), (%Equal.sym(B.Design, e, d(), same) : {full() == Last.filled(_) : B.Design}; is_full()), is_site(), is_plant(), runs(), w)
'''
open(os.path.join(tests, 'cheap_trail.bend'), 'w').write(head + body)
