# Writes src_bend/SurgeStart.bend: the official model of the 5x3 is the machine of SurgeRuns.bend, for every luck.
from loopdefs import *
W_, E_, N_, S_c = 'West', 'East', 'North', 'South'
NB = {1: [(0, E_), (6, N_), (7, W_)], 2: [(0, E_), (6, S_c), (8, W_)], 3: [(0, W_), (5, S_c), (9, E_)], 4: [(0, W_), (5, N_), (10, E_)], 5: [(0, W_), (3, N_), (4, S_c), (11, E_)],
      7: [(1, E_)], 8: [(2, E_)], 9: [(3, W_), (11, S_c)], 10: [(4, W_), (11, N_)]}
RO = {**ROT, 5: E_, **{6 + i: ROT[i] for i in I}}; KS = [1, 2, 3, 4, 5, 7, 8, 9, 10]
XY = {1: (0, 0), 2: (0, 2), 3: (4, 2), 4: (4, 0), 5: (4, 1), 7: (-1, 0), 8: (-1, 2), 9: (5, 2), 10: (5, 0)}
way = lambda i: '[' + ', '.join(f'B.Way{{{j}n, Game.{r}{{}}}}' for j, r in NB[i]) + ']'
F0 = lambda i: f'B.four(B.permute(B.row_at(o, {i}n), {way(i)}))'
F1 = lambda i: f'B.four({way(i)})'
conv = lambda i, dx: f'G.Tile{{G.Conveyor{{}}, {XY[i][0] + dx}n, {XY[i][1] + dx}n, Game.{RO[i]}{{}}, None{{}}, None{{}}, []}}'
tr = lambda i: f'G.track(18790482, False{{}}, Game.{RO[i]}{{}}, B.pick4(w{i}, Game.{RO[i]}{{}}), places())'
RAD = ', '.join(f'+ra{i}: R.Rate' for i in I); RAA = ', '.join(L('ra'))
SIDE = {1: W_, 2: W_, 3: E_, 4: E_}
s = imports('B', 'Game', 'G', 'L', 'Rs', 'Lu', 'M', 'P', 'On', 'Be', 'Ru', 'Li', 'Wh', 'Se', 'R') + f'''
# The print of SurgeOne.bend as a design, and that the official model of it, for every
# timing, luck and supply, is the machine of SurgeRuns.bend.
# Written by explore/surge/gen/gen_start.py and fill.py.

def p5x3({RAD}) -> G.Design:
  G.Design{{G.Layout{{5n, 3n, [
      G.Tile{{G.Factory{{Rs.surge_smelter()}}, 1n, 0n, Game.East{{}}, None{{}}, None{{}}, []}},
      {(','+chr(10)+'      ').join(conv(i, 0) for i in J5)},
      G.Tile{{G.Node{{}}, 0n, 1n, Game.East{{}}, None{{}}, None{{}}, [Game.Link{{1n, 0n}}]}}]}},
    [{(','+chr(10)+'     ').join(f'G.Inlet{{{XY[i][0]}n, {XY[i][1]}n, Game.{SIDE[i]}{{}}, {i - 1}n, ra{i}}}' for i in I)}],
    [P.Outlet{{4n, 1n, Game.East{{}}}}],
    [Game.Link{{0n, 1n}}]}}

def places() -> +List<G.Tile>:
  [G.Tile{{G.Factory{{Rs.surge_smelter()}}, 5n, 4n, Game.East{{}}, None{{}}, None{{}}, []}},
   {(','+chr(10)+'   ').join(conv(i, 4) for i in J5)},
   G.Tile{{G.Node{{}}, 4n, 5n, Game.East{{}}, None{{}}, None{{}}, [Game.Link{{5n, 4n}}]}},
   {(','+chr(10)+'   ').join(conv(i, 4) for i in KS if i > 6)},
   G.Tile{{G.Void{{}}, 9n, 5n, Game.East{{}}, None{{}}, None{{}}, []}}]

def raw(oven: G.Part, {', '.join(f'+w{i}: B.Four' for i in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[oven, {(','+chr(10)+'   ').join(tr(i) for i in J5)}, G.Fixed{{}},
   {(','+chr(10)+'   ').join(tr(i) for i in KS if i > 6)}, G.Sink{{4n}}], fs, 0n}}

def feeds({RAD}) -> +List<G.Feed>:
  [{', '.join(f'G.Feed{{Some{{{i}n}}, Game.{ROT[i]}{{}}, {BACK[i]}n, {i - 1}n, ra{i}}}' for i in I)}]

'''
AB = nat([x for i in I for x in (f'c{i}', f'd{i}')]); ABA = ', '.join(names(AB))
RR = ', '.join(f'R.Rate{{c{i}, d{i}}}' for i in I); TT = ', '.join(f'R.per_tick(R.Rate{{c{i}, d{i}}})' for i in I)
OV = 'G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n)))'
comp = f'G.compile(G.Job{{Rs.surge_alloy(), p5x3({RR}), t, B.Luck{{o, u}}}})'
rawed = lambda n: f'raw({OV}, ' + ', '.join('_' if k == n else (F1(i) if k < n else F0(i)) for k, i in enumerate(KS)) + f', feeds({TT}))'
goal = f'Ru.plant(t, True{{}}, B.row_at(o, 0n), {TT}, 0n)'
s += f'''def timed(t: M.Timing, +o: +List<B.Row>, {AB}) -> {{{rawed(99)} == {goal} : G.Plant}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, {AB}) ->
    {{{comp} == {goal} : G.Plant}}:
''' + ''.join(f'  %Equal.sym(B.Four, {F0(i)}, {F1(i)}, Lu.sides_same(B.row_at(o, {i}n), {way(i)}, {{==}})) :\n    {{{rawed(k)} == {goal} : G.Plant}}\n' for k, i in enumerate(KS)) + f'''  timed(t, o, {ABA})

# The smelter's neighbours in the order of the luck.
def codes_of(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, 0n)

'''
P0 = 'On.Bt{Li.P0{}, M.one(), 0n}'; ORDER = '[0n, 1n, 2n, 3n, 4n, 5n, 7n, 8n, 9n, 10n, 11n]'
s += f'''# The print at the start: nothing in it yet.
def fresh() -> Wh.Id:
  Wh.Id{{0n, 0n, 0n, 0n, 0, 0n, {', '.join([P0] * 5)}, 0n, 0n, 0n, 0n, {ORDER}, 74n, 0n, 0n, 0n, 0n, 0n, 0n}}

def begin_eq(+t: M.Timing, l: B.Luck, {AB}) ->
    {{G.init(G.Job{{Rs.surge_alloy(), p5x3({RR}), t, l}}) == G.Live{{Ru.plant(t, True{{}}, codes_of(l), {TT}, 0n), Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, {comp}, {goal}, compiled(t, o, u, {ABA})) :
        {{G.Live{{_, G.start(Rs.surge_alloy(), G.site(p5x3({RR})), B.Luck{{o, u}}, Bool.not(G.placed(p5x3({RR}))) || G.dock_short(G.site(p5x3({RR})), B.Luck{{o, u}}))}} == G.Live{{{goal}, Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
write('SurgeStart', s)
