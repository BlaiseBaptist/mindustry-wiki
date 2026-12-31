# Writes model/WeaverPair.bend: the 4x3 for two weavers in short form, what its gates do with each item.
IMP = '''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./PyraOut.bend as Ou
import ./Timing.bend as T
'''
V = [('a','Nat'),('s','Nat'),('k','Nat'),('p','U32'),('tn','Nat')]
m0 = 'Mx{a0, s0, k0, p0, tn0}'; m1 = 'Mx{a1, s1, k1, p1, tn1}'
D0 = ', '.join(f'+{n}{i}: {t}' for i in '01' for n, t in V)
REST = '+x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat'
ENV = '+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick'
P = 'parts(tm, late, ca, cb)'
out = IMP + '''
# The 4x3 for two phase fabric weavers on the tick model of GenBlocks.bend.
#
#     S G A A      A, B  weavers (blocks 0 and 1)
#     B B A A      S  sorter set to phase fabric (3): sand from the north
#     B B V N      G  overflow gate (4): thorium from the north. V  overflow gate (2): both weavers' way out
#
# Blocks 6 and 7 are the titanium belts outside with sand and thorium, 8 the
# conveyor behind V, 9 and 10 the belts that the supply stands on, 11 the sink.
# Sand goes to A while it takes it, else to B; thorium to B first.
# Written by explore/phase/gen_pair.py.

# A weaver: sand, thorium, finished phase fabric, the craft's progress, the turn.
type Mx is Data:
  Mx{a: Nat, s: Nat, k: Nat, p: U32, tn: Nat}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{a, s, k, p, tn}:
      G.Craft{Rs.phase_weaver(), [a, s, k], p, tn}

def four(e: Maybe<&2, Nat>, n: Maybe<&2, Nat>, w: Maybe<&2, Nat>, s: Maybe<&2, Nat>) -> B.Four:
  B.Four{e, n, w, s}

def flips() -> G.Cell:
  G.Flips{False{}, False{}, False{}, False{}}

def cells(X: Mx, Y: Mx, L: On.Bt, S: On.Bt, O: On.Bt, x: Nat, y: Nat) -> +List<G.Cell>:
  [mix(X), mix(Y), flips(), flips(), flips(), G.Still{}, On.belt(0n, L), On.belt(1n, S), On.belt(2n, O), On.bare(x), On.bare(y), G.Still{}]

def work(X: Mx, Y: Mx, L: On.Bt, S: On.Bt, O: On.Bt, x: Nat, y: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(X, Y, L, S, O, x, y), done, todo, sold, False{}, False{}}

def sides_a() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.East{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.North{}}]

def near(+cs: +List<Nat>, ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(cs, ws)

# ca, cb: the neighbour orders of the two weavers.
def parts(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>) -> +List<G.Part>:
  [G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(ca, sides_a())},
   G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(cb, sides_b())},
   G.Gate{B.Over{}, None{}, four(Some{5n}, Some{0n}, Some{1n}, Some{8n})},
   G.Gate{B.Sort{}, Some{2n}, four(Some{4n}, Some{6n}, None{}, Some{1n})},
   G.Gate{B.Over{}, None{}, four(Some{0n}, Some{7n}, Some{3n}, Some{1n})},
   G.Fixed{},
   G.Track{On.quick(), False{}, Game.South{}, Some{3n}, False{}},
   G.Track{On.quick(), False{}, Game.South{}, Some{4n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{11n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{6n}, True{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{7n}, True{}},
   G.Sink{2n}]

@@CUT@@
# The first one if it has room, else the second.
def either(one: Bool, two: Bool, v: G.Work, w: G.Work) -> Maybe<&2, G.Work>:
  match one:
    case True{}:
      Some{v}
    case False{}:
      On.gave(two, w)

'''
BT = ', '.join(f'+{n}: Li.Pos, +{n}w: U32, +{n}n: Nat' for n in ('lb','sb','vb'))
BTA = ', '.join(f'On.Bt{{{n}, {n}w, {n}n}}' for n in ('lb','sb','vb'))
W = lambda X=m0, Y=m1, bt=BTA: f'work({X}, {Y}, {bt}, x, y, done, todo, sold)'
def more(st, i, by='1n+'):
    return 'Mx{%s}' % ', '.join((by if n == st else '') + n + i for n, _ in V)
for st, item, blk, fr, rot, one in (('a', 0, 6, 3, 'South', '0'), ('s', 1, 7, 4, 'South', '1')):
    two = '1' if one == '0' else '0'
    r1, r2 = f'Nat.is_lt({st}{one}, 30n)', f'Nat.is_lt({st}{two}, 30n)'
    w1 = W(more(st, '0'), m1) if one == '0' else W(m0, more(st, '1'))
    w2 = W(m0, more(st, '1')) if one == '0' else W(more(st, '0'), m1)
    dec = ', '.join(d for d in D0.split(', ') if d.split(':')[0] not in (f'+{st}0', f'+{st}1'))
    out += f'''def offer_{blk}({st}{one}: Nat, {st}{two}: Nat, {ENV}, {dec}, {BT}, {REST}) ->
    {{Li.offer({item}n, {P}, t, On.lane({blk}n, {fr}n, Game.{rot}{{}}), {W()}) == either({r1}, {r2}, {w1}, {w2}) : Maybe<&2, G.Work>}}:
  match {st}{one} {st}{two}:
''' + ''.join(f'''    case {j}n +{st}{two}:
      {{==}}
''' for j in range(30)) + ''.join(f'''    case {full} {j}:
      {{==}}
''' for full in ('30n', '31n++j') for j in [f'{q}n' for q in range(31)] + ['31n++k']) + '\n'
import re
one, two = out.split('@@CUT@@')
for n in ('Mx{', 'work(', 'parts('): two = re.sub(r'(?<![\w.])' + re.escape(n), 'Pa.' + n, two)
if __name__ == '__main__':
    open('model/WeaverPair.bend', 'w').write(one.rstrip() + '\n')
    open('model/WeaverPairTake.bend', 'w').write(IMP + 'import ./WeaverPair.bend as Pa\n\n# What the weavers of the 4x3 of WeaverPair.bend take of what the three belts offer.\n# Written by explore/phase/gen_pair.py.\n' + two)
