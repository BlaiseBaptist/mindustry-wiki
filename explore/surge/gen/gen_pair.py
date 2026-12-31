# Writes model/SurgePair.bend: the 6x4 for two surge smelters in short form, and SurgePairTake.bend: what its gates do with each item.
from pairlib import *
TY = lambda l: ', '.join(f'{n}: {t}' for n, t in l)
CELLN = {**{BLK[X]: f'On.belt({ITEM.get(X, 4)}n, {X})' for X in LET + 'O'}, **{BACK[X]: f'On.bare({BARE[X]})' for X in LET}}
clist = ['mix(X0)', 'mix(X1)', 'flips()', 'flips()', 'flips()', 'flips()', 'G.Still{}'] + [CELLN[i] for i in range(7, 16)] + ['G.Still{}']
SB = [(b,'On.Bt') for b in LET + 'O'] + NP
def four(*x): return 'four(' + ', '.join(f'Some{{{i}n}}' for i in x) + ')'
trk = {BLK[X]: f"G.Track{{{'On.slow' if X == 'O' else 'quick'}(), {'True' if X == 'I' else 'False'}{{}}, Game.{ROT[X]}{{}}, Some{{{FRONT[X]}n}}, False{{}}}}" for X in LET + 'O'}
trk.update({BACK[X]: f'G.Track{{On.slow(), False{{}}, Game.{BROT[X]}{{}}, Some{{{BLK[X]}n}}, True{{}}}}' for X in LET})
NEAR = {'a': [(1,'East'),(2,'East'),(4,'North'),(5,'North'),(6,'North')], 'b': [(0,'West'),(2,'South'),(3,'South'),(4,'West'),(7,'South')]}
way = lambda w: '[' + ', '.join(f'B.Way{{{i}n, Game.{r}{{}}}}' for i, r in w) + ']'
one = f'''
# A smelter: copper, lead, titanium, silicon, finished surge alloy, the craft's progress, the turn.
type Mx is Data:
  Mx{{{TY(MF)}}}

def quick() -> U32:
  43003360

def four(e: Maybe<&2, Nat>, n: Maybe<&2, Nat>, w: Maybe<&2, Nat>, s: Maybe<&2, Nat>) -> B.Four:
  B.Four{{e, n, w, s}}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{{c, a, d, s, k, p, tn}}:
      G.Craft{{Rs.surge_smelter(), [c, a, d, s, k], p, tn}}

def flips() -> G.Cell:
  G.Flips{{False{{}}, False{{}}, False{{}}, False{{}}}}

def cells(X0: Mx, X1: Mx, {TY(SB)}) -> +List<G.Cell>:
  [{', '.join(clist)}]

def work(X0: Mx, X1: Mx, {TY(SB)}, {TY(LISTS)}) -> G.Work:
  G.Work{{cells(X0, X1, {', '.join(NAPN)}), done, todo, sold, False{{}}, False{{}}}}

def sides_a() -> +List<B.Way>:
  {way(NEAR['a'])}

def sides_b() -> +List<B.Way>:
  {way(NEAR['b'])}

def near(+cs: +List<Nat>, ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(cs, ws)

# ca, cb: the neighbour orders of the two smelters.
def parts(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>) -> +List<G.Part>:
  [G.Oven{{True{{}}, late, Be.gain(tm), Be.full(tm), near(ca, sides_a())}},
   G.Oven{{True{{}}, late, Be.gain(tm), Be.full(tm), near(cb, sides_b())}},
   G.Gate{{B.Over{{}}, None{{}}, {four(3, 1, 0, 10)}}},
   G.Gate{{B.Sort{{}}, Some{{2n}}, {four(7, 1, 2, 8)}}},
   G.Gate{{B.Over{{}}, None{{}}, {four(1, 9, 5, 0)}}},
   G.Gate{{B.Sort{{}}, Some{{1n}}, {four(4, 11, 6, 0)}}},
   G.Fixed{{}},
   ''' + ',\n   '.join(trk[i] for i in range(7, 16)) + ''',
   G.Sink{4n}]
'''
BB = {'C': 'cb', 'L': 'lb', 'I': 'ib', 'S': 'sb', 'O': 'vb'}
BT = ', '.join(f'+{b}_: Li.Pos, +{b}w: U32, +{b}n: Nat' for b in BB.values()); BO = {X: f'On.Bt{{{b}_, {b}w, {b}n}}' for X, b in BB.items()}
W = lambda **k: work(**BO, **k)
two = '''# The first one if it has room, else the second.
def either(one: Bool, two: Bool, v: G.Work, w: G.Work) -> Maybe<&2, G.Work>:
  match one:
    case True{}:
      Some{v}
    case False{}:
      On.gave(two, w)

'''
for X in LET:
    st = STK[X]; o1 = FIRST[X]; o2 = '1' if o1 == '0' else '0'; f, g = st + o1, st + o2
    two += f'''def offer_{BLK[X]}({f}: Nat, {g}: Nat, {dec(ENV)}, {dec(MX, (f, g))}, {BT}, {dec(NP + LISTS)}) ->
    {{Li.offer({ITEM[X]}n, {P}, t, On.lane({BLK[X]}n, {FRONT[X]}n, Game.{ROT[X]}{{}}), {W()}) == either(Nat.is_lt({f}, 20n), Nat.is_lt({g}, 20n), {W(**{f: '1n+' + f})}, {W(**{g: '1n+' + g})}) : Maybe<&2, G.Work>}}:
  match {f} {g}:
''' + ''.join(f'    case {i}n +{g}:\n      {{==}}\n' for i in range(20)) + ''.join(f'    case {full} {i}:\n      {{==}}\n' for full in ('20n', '21n++j_') for i in [f'{q}n' for q in range(21)] + ['21n++k_']) + '\n'
if __name__ == '__main__':
    write('SurgePair', '''
# The 6x4 for two surge smelters on the tick model of GenBlocks.bend.
#
#     N L V . . .      A, B  smelters (blocks 0 and 1), A on the left
#     A A A B B B      G  overflow gate (2): silicon from the south
#     A A A B B B      T  sorter for titanium (3): copper from the south, titanium from the east
#     A A A B B B      V  overflow gate (4): lead from the north, and both smelters' way out
#     . . . G T <      L  sorter for lead (5): the outlet, to the north.  N  power node (6)
#                      <  armored conveyor (7) with the titanium, part of the print
#
# (In the print the two rows of gates share the smelters' rows: A is at (0,0), B at (3,1).)
# Blocks 8, 9 and 10 are the titanium belts outside with copper, lead and silicon, 11
# the conveyor behind L, 12 to 15 the belts that the supply stands on, 16 the sink.
# Copper, lead and titanium go to A while it takes them, else to B; silicon to B first.
# Written by explore/surge/gen/gen_pair.py.''', one, tmpl=False)
    write('SurgePairTake', '''
# What the smelters of the 6x4 of SurgePair.bend take of what the four belts offer.
# Written by explore/surge/gen/gen_pair.py.''', two, tmpl=False)
