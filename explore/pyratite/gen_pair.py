# Writes model/PyraPair.bend: the 4x3 for two mixers in short form, what its gates do with each item.
IMP = '''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOut.bend as Ou
import ./Timing.bend as T
'''
V = [('a','Nat'),('s','Nat'),('c','Nat'),('k','Nat'),('p','U32'),('tn','Nat')]
m0 = 'Mx{a0, s0, c0, k0, p0, tn0}'; m1 = 'Mx{a1, s1, c1, k1, p1, tn1}'
D0 = ', '.join(f'+{n}{i}: {t}' for i in '01' for n, t in V)
REST = '+x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat'
ENV = '+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick'
P = 'parts(tm, late, ca, cb)'
out = IMP + '''
# The 4x3 for two pyratite mixers on the tick model of GenBlocks.bend.
#
#     S G A A      A, B  mixers (blocks 0 and 1)
#     B B A A      S  sorter for coal (3): lead from the north, coal from the west
#     B B V N      G  overflow gate (4): sand from the north. V  overflow gate (2): both mixers' way out
#
# Blocks 6, 7 and 8 are the titanium belts outside with lead, sand and coal, 9 the
# conveyor behind V, 10 to 12 the belts that the supply stands on, 13 the sink.
# Lead and coal go to A while it takes them, else to B; sand to B first.
# Written by explore/pyratite/gen_pair.py.

# A mixer: lead, sand, coal, finished pyratite, the craft's progress, the turn.
type Mx is Data:
  Mx{a: Nat, s: Nat, c: Nat, k: Nat, p: U32, tn: Nat}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{a, s, c, k, p, tn}:
      G.Craft{Rs.pyratite_mixer(), [a, s, c, k], p, tn}

def flips() -> G.Cell:
  G.Flips{False{}, False{}, False{}, False{}}

def cells(X: Mx, Y: Mx, L: On.Bt, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat) -> +List<G.Cell>:
  [mix(X), mix(Y), flips(), flips(), flips(), G.Still{}, On.belt(0n, L), On.belt(1n, S), On.belt(2n, C), On.belt(3n, O), On.bare(x), On.bare(y), On.bare(z), G.Still{}]

def work(X: Mx, Y: Mx, L: On.Bt, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(X, Y, L, S, C, O, x, y, z), done, todo, sold, False{}, False{}}

def sides_a() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.East{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.North{}}]

def near(+cs: +List<Nat>, ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(cs, ws)

# ca, cb: the neighbour orders of the two mixers.
def parts(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>) -> +List<G.Part>:
  [G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(ca, sides_a())},
   G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(cb, sides_b())},
   G.Gate{B.Over{}, None{}, On.four(Some{5n}, Some{0n}, Some{1n}, Some{9n})},
   G.Gate{B.Sort{}, Some{2n}, On.four(Some{4n}, Some{6n}, Some{8n}, Some{1n})},
   G.Gate{B.Over{}, None{}, On.four(Some{0n}, Some{7n}, Some{3n}, Some{1n})},
   G.Fixed{},
   G.Track{On.quick(), False{}, Game.South{}, Some{3n}, False{}},
   G.Track{On.quick(), False{}, Game.South{}, Some{4n}, False{}},
   G.Track{On.quick(), False{}, Game.East{}, Some{3n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{13n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{6n}, True{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{7n}, True{}},
   G.Track{On.slow(), False{}, Game.East{}, Some{8n}, True{}},
   G.Sink{3n}]

@@CUT@@
# The first one if it has room, else the second.
def either(one: Bool, two: Bool, v: G.Work, w: G.Work) -> Maybe<&2, G.Work>:
  match one:
    case True{}:
      Some{v}
    case False{}:
      On.gave(two, w)

'''
BT = ', '.join(f'+{n}: Li.Pos, +{n}w: U32, +{n}n: Nat' for n in ('lb','sb','qb','vb'))
BTA = ', '.join(f'On.Bt{{{n}, {n}w, {n}n}}' for n in ('lb','sb','qb','vb'))
W = lambda X=m0, Y=m1, bt=BTA: f'work({X}, {Y}, {bt}, x, y, z, done, todo, sold)'
def more(st, i, by='1n+'):
    return 'Mx{%s}' % ', '.join((by if n == st else '') + n + i for n, _ in V)
for st, item, blk, fr, rot, one in (('a', 0, 6, 3, 'South', '0'), ('s', 1, 7, 4, 'South', '1'), ('c', 2, 8, 3, 'East', '0')):
    two = '1' if one == '0' else '0'
    r1, r2 = f'Nat.is_lt({st}{one}, 10n)', f'Nat.is_lt({st}{two}, 10n)'
    w1 = W(more(st, '0'), m1) if one == '0' else W(m0, more(st, '1'))
    w2 = W(m0, more(st, '1')) if one == '0' else W(more(st, '0'), m1)
    dec = ', '.join(d for d in D0.split(', ') if d.split(':')[0] not in (f'+{st}0', f'+{st}1'))
    out += f'''def offer_{blk}({st}{one}: Nat, {st}{two}: Nat, {ENV}, {dec}, {BT}, {REST}) ->
    {{Li.offer({item}n, {P}, t, On.lane({blk}n, {fr}n, Game.{rot}{{}}), {W()}) == either({r1}, {r2}, {w1}, {w2}) : Maybe<&2, G.Work>}}:
  match {st}{one} {st}{two}:
''' + ''.join(f'''    case {j}n +{st}{two}:
      {{==}}
''' for j in range(10)) + ''.join(f'''    case {full} {j}:
      {{==}}
''' for full in ('10n', '11n++j') for j in [f'{q}n' for q in range(11)] + ['11n++k']) + '\n'
import re
one, two = out.split('@@CUT@@')
for n in ('Mx{', 'work(', 'parts('): two = re.sub(r'(?<![\w.])' + re.escape(n), 'Pa.' + n, two)
if __name__ == '__main__':
    open('model/PyraPair.bend', 'w').write(one.rstrip() + '\n')
    open('model/PyraPairTake.bend', 'w').write(IMP + 'import ./PyraPair.bend as Pa\n\n# What the mixers of the 4x3 of PyraPair.bend take of what the three belts offer.\n# Written by explore/pyratite/gen_pair.py.\n' + two)
