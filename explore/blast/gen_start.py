# Writes model/BlastStart.bend: the official model of the 4x2 is the machine of BlastRuns.bend, for every luck.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
E, W, N, S = 'East', 'West', 'North', 'South'
NB = {1: [(0, E), (2, N), (5, W)], 2: [(0, E), (1, S), (6, W)], 3: [(0, W), (4, N), (7, E)], 5: [(1, E), (6, N)], 6: [(2, E), (5, S)]}
KS = list(NB)
way = lambda i: '[' + ', '.join(f'B.Way{{{j}n, Game.{r}{{}}}}' for j, r in NB[i]) + ']'
F0 = lambda i: f'B.four(B.permute(B.row_at(o, {i}n), {way(i)}))'; F1 = lambda i: f'B.four({way(i)})'
tr = lambda i: f'G.track(18790482, False{{}}, Game.East{{}}, B.pick4(w{i}, Game.East{{}}), places())'
def tile(b, x, y, l='[]'): return f'G.Tile{{G.{b}, {x}n, {y}n, Game.East{{}}, None{{}}, None{{}}, {l}}}'
own = lambda k: [tile('Factory{Rs.blast_mixer()}', 1+k, k), tile('Conveyor{}', k, k), tile('Conveyor{}', k, 1+k), tile('Conveyor{}', 3+k, k), tile('Node{}', 3+k, 1+k, f'[Game.Link{{{1+k}n, {k}n}}]')]
s = '''import Base
import ./BlastOne.bend as Bl
import ./BlastRuns.bend as Ru
import ./BlastSteps.bend as Se
import ./BlastWhole.bend as Wh
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Ports.bend as P
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./Rate.bend as R

# The print of BlastOne.bend as a design, and that the official model of it, for every
# timing, luck and supply, is the machine of BlastRuns.bend. Written by explore/blast/gen_start.py.

'''
c = ',\n      '
s += f'''def p4x2(+r0: R.Rate, +r1: R.Rate) -> G.Design:
  G.Design{{G.Layout{{4n, 2n, [
      {c.join(own(0))}]}},
    [G.Inlet{{0n, 0n, Game.West{{}}, 0n, r0}},
     G.Inlet{{0n, 1n, Game.West{{}}, 2n, r1}}],
    [P.Outlet{{3n, 0n, Game.East{{}}}}],
    [Game.Link{{3n, 1n}}]}}

def places() -> +List<G.Tile>:
  [{c.join(own(4) + [tile('Conveyor{}', 3, 4), tile('Conveyor{}', 3, 5), tile('Void{}', 8, 4)])}]

def raw(oven: G.Part, {', '.join(f'+w{i}: B.Four' for i in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[oven, {tr(1)}, {tr(2)}, {tr(3)}, G.Fixed{{}}, {tr(5)}, {tr(6)}, G.Sink{{1n}}], fs, 0n}}

def feeds(+r0: R.Rate, +r1: R.Rate) -> +List<G.Feed>:
  [G.Feed{{Some{{1n}}, Game.East{{}}, 5n, 0n, r0}}, G.Feed{{Some{{2n}}, Game.East{{}}, 6n, 2n, r1}}]

'''
AB = '+a: Nat, +b: Nat, +c: Nat, +d: Nat'; AA = 'a, b, c, d'
RR = 'R.Rate{a, b}, R.Rate{c, d}'; TT = 'R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d})'
OV = 'G.oven(t, Rs.blast_mixer(), True{}, Se.near(B.row_at(o, 0n)))'
comp = f'G.compile(G.Job{{Rs.blast_compound(), p4x2({RR}), t, B.Luck{{o, u}}}})'
rawed = lambda n: f'raw({OV}, ' + ', '.join('_' if k == n else (F1(i) if k < n else F0(i)) for k, i in enumerate(KS)) + f', feeds({TT}))'
goal = f'Ru.plant(t, True{{}}, B.row_at(o, 0n), {TT}, 0n)'
P0 = 'On.Bt{Li.P0{}, M.one(), 0n}'
s += f'''def timed(t: M.Timing, +o: +List<B.Row>, {AB}) -> {{{rawed(99)} == {goal} : G.Plant}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, {AB}) -> {{{comp} == {goal} : G.Plant}}:
''' + ''.join(f'  %Equal.sym(B.Four, {F0(i)}, {F1(i)}, Lu.sides_same(B.row_at(o, {i}n), {way(i)}, {{==}})) :\n    {{{rawed(k)} == {goal} : G.Plant}}\n' for k, i in enumerate(KS)) + f'''  timed(t, o, {AA})

# The mixer's neighbours in the order of the luck.
def codes_of(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, 0n)

# The print at the start: nothing in it yet.
def fresh() -> Wh.Id:
  Wh.Id{{0n, 0n, 0, 0n, {P0}, {P0}, {P0}, 0n, 0n, [0n, 1n, 2n, 3n, 5n, 6n, 7n], 79n, 0n, 0n, 0n, 0n}}

def begin_eq(+t: M.Timing, l: B.Luck, {AB}) ->
    {{G.init(G.Job{{Rs.blast_compound(), p4x2({RR}), t, l}}) == G.Live{{Ru.plant(t, True{{}}, codes_of(l), {TT}, 0n), Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, {comp}, {goal}, compiled(t, o, u, {AA})) :
        {{G.Live{{_, G.start(Rs.blast_compound(), G.site(p4x2({RR})), B.Luck{{o, u}}, Bool.not(G.placed(p4x2({RR}))) || G.dock_short(G.site(p4x2({RR})), B.Luck{{o, u}}))}} == G.Live{{{goal}, Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
open(f'{HERE}/../../model/BlastStart.bend', 'w').write(s)
