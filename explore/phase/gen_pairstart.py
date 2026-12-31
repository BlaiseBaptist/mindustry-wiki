# Writes model/WeaverPairStart.bend: the official model of the 4x3 with two weavers is the machine of WeaverPairRuns.bend, for every luck.
import re, os
HERE = os.path.dirname(os.path.abspath(__file__)); E, W, N, S = 'East', 'West', 'North', 'South'
NB = {2: [(0, N), (1, W), (5, E), (9, S)], 3: [(1, S), (4, E), (6, N), (8, W)], 4: [(0, E), (1, S), (3, W), (7, N)], 6: [(3, S), (7, E), (10, N)], 7: [(4, S), (6, W), (11, N)], 8: [(3, E), (12, W)], 9: [(2, N), (13, S)], 10: [(6, S), (11, E)], 11: [(7, S), (10, W)], 12: [(8, E)]}
SP = {6: ('43003360', S), 7: ('43003360', S), 8: ('43003360', E), 9: ('18790482', S), 10: ('18790482', S), 11: ('18790482', S), 12: ('18790482', E)}
way = lambda i: '[' + ', '.join(f'B.Way{{{j}n, Game.{r}{{}}}}' for j, r in NB[i]) + ']'
F0 = lambda i: f'B.four(B.permute(B.row_at(o, {i}n), {way(i)}))'
F1 = lambda i: f'B.four({way(i)})'
KS = sorted(NB)
tr = lambda i: f'G.track({SP[i][0]}, False{{}}, Game.{SP[i][1]}{{}}, B.pick4(w{i}, Game.{SP[i][1]}{{}}), places())'
MK = 'G.Factory{Rs.phase_weaver()}'
def tile(b, x, y, r='East', it='None{}', li='[]'): return f'G.Tile{{{b}, {x}n, {y}n, Game.{r}{{}}, {it}, None{{}}, {li}}}'
def print_(d, link): return [tile(MK, 2 + d, 1 + d), tile(MK, d, d), tile('G.Overflow{}', 2 + d, d), tile('G.Sorter{}', d, 2 + d, it='Some{2n}'), tile('G.Overflow{}', 1 + d, 2 + d), tile('G.Node{}', 3 + d, d, li=link)]
AB = '+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat'; ABA = 'a, b, c, d, e, f'
RR = 'R.Rate{a, b}, R.Rate{c, d}, R.Rate{e, f}'; TT = 'R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f})'
OV = 'G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b()))'
comp = f'G.compile(G.Job{{Rs.phase_fabric(), p4x3({RR}), t, B.Luck{{o, u}}}})'
rawed = lambda n: f'raw({OV}, ' + ', '.join('_' if k == n else (F1(i) if k < n else F0(i)) for k, i in enumerate(KS)) + f', feeds({TT}))'
goal = f'Ru.plant(t, True{{}}, B.row_at(o, 0n), B.row_at(o, 1n), {TT}, 0n)'
P0 = 'On.Bt{Li.P0{}, M.one(), 0n}'; NL = ',\n   '
sub = lambda k: f'B.row_at(o, {k}n)'
s = f'''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Ports.bend as P
import ./WeaverOne.bend as On
import ./PyraLine.bend as Li
import ./WeaverPair.bend as Pa
import ./WeaverPairRuns.bend as Ru
import ./WeaverPairWhole.bend as Pw
import ./Rate.bend as R

# The 4x3 with two weavers as a design, and that the official model of it, for every
# timing, luck and supply, is the machine of WeaverPairRuns.bend.
# Written by explore/phase/gen_pairstart.py.

def p4x3(+r0: R.Rate, +r1: R.Rate, +r2: R.Rate) -> G.Design:
  G.Design{{G.Layout{{4n, 3n, [
      {(NL + '   ').join(print_(0, '[Game.Link{0n, 0n}]'))}]}},
    [G.Inlet{{0n, 2n, Game.North{{}}, 0n, r0}},
     G.Inlet{{1n, 2n, Game.North{{}}, 1n, r1}},
     G.Inlet{{0n, 2n, Game.West{{}}, 2n, r2}}],
    [P.Outlet{{2n, 0n, Game.South{{}}}}],
    [Game.Link{{3n, 0n}}]}}

def places() -> +List<G.Tile>:
  [{NL.join(print_(4, '[Game.Link{4n, 4n}]') + [tile('G.Titanium{}', 4, 7, S), tile('G.Titanium{}', 5, 7, S), tile('G.Titanium{}', 3, 6), tile('G.Conveyor{}', 6, 3, S), tile('G.Conveyor{}', 4, 8, S), tile('G.Conveyor{}', 5, 8, S), tile('G.Conveyor{}', 2, 6), tile('G.Void{}', 6, 2, S)])}]

def raw(oa: G.Part, ob: G.Part, {', '.join(f'+w{i}: B.Four' for i in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[oa, ob, G.Gate{{B.Over{{}}, None{{}}, w2}}, G.Gate{{B.Sort{{}}, Some{{2n}}, w3}}, G.Gate{{B.Over{{}}, None{{}}, w4}}, G.Fixed{{}},
   {NL.join(tr(i) for i in range(6, 13))}, G.Sink{{2n}}], fs, 0n}}

def feeds(+r0: R.Rate, +r1: R.Rate, +r2: R.Rate) -> +List<G.Feed>:
  [G.Feed{{Some{{6n}}, Game.South{{}}, 10n, 0n, r0}}, G.Feed{{Some{{7n}}, Game.South{{}}, 11n, 1n, r1}}, G.Feed{{Some{{8n}}, Game.East{{}}, 12n, 2n, r2}}]

def timed(t: M.Timing, +o: +List<B.Row>, {AB}) -> {{{rawed(99)} == {goal} : G.Plant}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, {AB}) ->
    {{{comp} == {goal} : G.Plant}}:
''' + ''.join(f'  %Equal.sym(B.Four, {F0(i)}, {F1(i)}, Lu.sides_same(B.row_at(o, {i}n), {way(i)}, {{==}})) :\n    {{{rawed(k)} == {goal} : G.Plant}}\n' for k, i in enumerate(KS)) + f'''  timed(t, o, {ABA})

# The weavers' neighbours in the order of the luck.
def codes_0(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, 0n)

def codes_1(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, 1n)

# The print at the start: nothing in it yet.
def fresh() -> Pw.Id:
  Pw.Id{{0n, 0n, 0n, 0n, 0, 0n, 0n, 0n, 0n, 0n, 0, 0n, {P0}, {P0}, {P0}, {P0}, 0n, 0n, 0n, [0n, 1n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n], 119n, 119n, 0n, 0n, 0n, 0n, 0n, 0n}}

def begin_eq(+t: M.Timing, l: B.Luck, {AB}) ->
    {{G.init(G.Job{{Rs.phase_fabric(), p4x3({RR}), t, l}}) == G.Live{{Ru.plant(t, True{{}}, codes_0(l), codes_1(l), {TT}, 0n), Pw.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, {comp}, {goal}, compiled(t, o, u, {ABA})) :
        {{G.Live{{_, G.start(Rs.phase_fabric(), G.site(p4x3({RR})), B.Luck{{o, u}}, Bool.not(G.placed(p4x3({RR}))) || G.dock_short(G.site(p4x3({RR})), B.Luck{{o, u}}))}} == G.Live{{{goal}, Pw.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
open(f'{HERE}/../../model/WeaverPairStart.bend', 'w').write(s)
