#!/usr/bin/env python3
"""Writes src/MultiDuoStart.bend: the 6x4 for two crucibles as a design, and that the official model of it is the machine of MultiDuoRuns.bend."""
import os
H = os.path.dirname(os.path.abspath(__file__))
w = lambda *x: '[' + ', '.join(f'B.Way{{{i}n, Game.{d}{{}}}}' for i, d in x) + ']'
S, N, E, W = 'South', 'North', 'East', 'West'
WAYS = {2: w((0, W), (1, N), (3, E), (9, S)), 3: w((1, N), (2, W), (7, E), (10, S)), 5: w((0, S), (1, E), (4, W), (8, N)), 6: w((0, S), (4, E), (14, N)), 7: w((1, N), (3, W), (15, S)),
  8: w((5, S), (11, N)), 9: w((2, N), (10, E), (12, S)), 10: w((3, N), (9, W), (13, S), (15, E)), 11: w((8, S)), 12: w((9, N), (13, E)), 13: w((10, N), (12, W))}
K = list(WAYS)
RATE = [f'R.Rate{{a{i}, b{i}}}' for i in range(3)]
AB = ', '.join(f'+a{i}: Nat, +b{i}: Nat' for i in range(3)); ABN = ', '.join(f'a{i}, b{i}' for i in range(3))
PT = [f'R.per_tick({r})' for r in RATE]
FEEDS = '[' + ', '.join(f'G.Feed{{Some{{{k}n}}, Game.{d}{{}}, {b}n, {i}n, {r}}}' for (k, d, b, i), r in zip(((8, S, 11, 0), (9, N, 12, 1), (10, N, 13, 3)), PT)) + ']'
RUNS = f'Ru.plant(t, True{{}}, @CO, @CB, 0n, {", ".join(PT)})'
def raw(f): return f'raw(G.oven(t, Rs.silicon_crucible(), True{{}}, B.permute(B.row_at(o, 0n), D.sides_a())), G.oven(t, Rs.silicon_crucible(), True{{}}, B.permute(B.row_at(o, 1n), D.sides_b())), {", ".join(f(k) for k in K)}, {FEEDS})'
flat = lambda k: f'B.four({WAYS[k]})'; perm = lambda k: f'B.four(B.permute(B.row_at(o, {k}n), {WAYS[k]}))'
COMP = []
for j, k in enumerate(K):
    COMP.append(f'''  %Equal.sym(B.Four, {perm(k)}, {flat(k)}, Lu.sides_same(B.row_at(o, {k}n), {WAYS[k]}, {{==}})) :
    {{{raw(lambda q: flat(q) if K.index(q) < j else "_" if q == k else perm(q))} == {RUNS.replace("@CO", "B.row_at(o, 0n)").replace("@CB", "B.row_at(o, 1n)")} : G.Plant}}''')
trk = lambda sp, up, d, k: f'G.track({sp}, {up}, Game.{d}{{}}, B.pick4(w{k}, Game.{d}{{}}), places())'
s = f'''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./MultiDuoOne.bend as D
import ./MultiDuoRuns.bend as Ru
import ./MultiDuoTick.bend as Tc
import ./MultiOne.bend as On
import ./Ports.bend as P
import ./PyraLine.bend as Li
import ./Rate.bend as R

# The 6x4 for two silicon crucibles as a design, and that the official model of it,
# for every timing, luck and supply, is the machine of MultiDuoRuns.bend.
# Written by explore/multi/gen_duo_start.py.

def tile(b: G.Block, x: Nat, y: Nat, it: Maybe<&2, Nat>, links: +List<Game.Link>) -> G.Tile:
  G.Tile{{b, x, y, Game.East{{}}, it, None{{}}, links}}

# Sand comes in over (2, 3) from the north, coal over (3, 0) and pyratite over (4, 0)
# from the south; silicon leaves (0, 3) to the north and (5, 0) to the south.
def p6x4(+r0: R.Rate, +r1: R.Rate, +r2: R.Rate) -> G.Design:
  G.Design{{G.Layout{{6n, 4n, [tile(G.Factory{{Rs.silicon_crucible()}}, 0n, 0n, None{{}}, []), tile(G.Factory{{Rs.silicon_crucible()}}, 3n, 1n, None{{}}, []), tile(G.Overflow{{}}, 3n, 0n, None{{}}, []), tile(G.Sorter{{}}, 4n, 0n, Some{{1n}}, []), tile(G.Node{{}}, 1n, 3n, None{{}}, [Game.Link{{1n, 1n}}, Game.Link{{4n, 2n}}]), tile(G.Overflow{{}}, 2n, 3n, None{{}}, []),
     G.Tile{{G.Titanium{{}}, 0n, 3n, Game.North{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Armored{{}}, 5n, 0n, Game.South{{}}, None{{}}, None{{}}, []}}]}},
    [G.Inlet{{2n, 3n, Game.North{{}}, 0n, r0}}, G.Inlet{{3n, 0n, Game.South{{}}, 1n, r1}}, G.Inlet{{4n, 0n, Game.South{{}}, 3n, r2}}], [P.Outlet{{0n, 3n, Game.North{{}}}}, P.Outlet{{5n, 0n, Game.South{{}}}}], [Game.Link{{1n, 3n}}]}}

def places() -> +List<G.Tile>:
  [tile(G.Factory{{Rs.silicon_crucible()}}, 4n, 4n, None{{}}, []), tile(G.Factory{{Rs.silicon_crucible()}}, 7n, 5n, None{{}}, []), tile(G.Overflow{{}}, 7n, 4n, None{{}}, []), tile(G.Sorter{{}}, 8n, 4n, Some{{1n}}, []), tile(G.Node{{}}, 5n, 7n, None{{}}, [Game.Link{{5n, 5n}}, Game.Link{{8n, 6n}}]), tile(G.Overflow{{}}, 6n, 7n, None{{}}, []),
     G.Tile{{G.Titanium{{}}, 4n, 7n, Game.North{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Armored{{}}, 9n, 4n, Game.South{{}}, None{{}}, None{{}}, []}},
   G.Tile{{G.Titanium{{}}, 6n, 8n, Game.South{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Titanium{{}}, 7n, 3n, Game.North{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Titanium{{}}, 8n, 3n, Game.North{{}}, None{{}}, None{{}}, []}},
   G.Tile{{G.Conveyor{{}}, 6n, 9n, Game.South{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Conveyor{{}}, 7n, 2n, Game.North{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Conveyor{{}}, 8n, 2n, Game.North{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Void{{}}, 4n, 8n, Game.North{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Void{{}}, 9n, 3n, Game.South{{}}, None{{}}, None{{}}, []}}]

def raw(oven_a: G.Part, oven_b: G.Part, {", ".join(f"+w{k}: B.Four" for k in K)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[oven_a, oven_b, G.Gate{{B.Over{{}}, None{{}}, w2}}, G.Gate{{B.Sort{{}}, Some{{1n}}, w3}}, G.Fixed{{}}, G.Gate{{B.Over{{}}, None{{}}, w5}},
    {trk(43003360, "False{}", N, 6)}, {trk(43003360, "True{}", S, 7)}, {trk(43003360, "False{}", S, 8)}, {trk(43003360, "False{}", N, 9)}, {trk(43003360, "False{}", N, 10)},
    {trk(18790482, "False{}", S, 11)}, {trk(18790482, "False{}", N, 12)}, {trk(18790482, "False{}", N, 13)}, G.Sink{{2n}}, G.Sink{{2n}}], fs, 0n}}

def timed(t: M.Timing, +o: +List<B.Row>, {AB}) -> {{{raw(flat)} == {RUNS.replace("@CO", "B.row_at(o, 0n)").replace("@CB", "B.row_at(o, 1n)")} : G.Plant}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, {AB}) ->
    {{G.compile(G.Job{{Rs.crucible_silicon(), p6x4({", ".join(RATE)}), t, B.Luck{{o, u}}}}) == {RUNS.replace("@CO", "B.row_at(o, 0n)").replace("@CB", "B.row_at(o, 1n)")} : G.Plant}}:
''' + '\n'.join(COMP) + f'''
  timed(t, o, {ABN})

# A crucible's neighbours in the order of the luck.
def codes_of(l: B.Luck, +i: Nat) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, i)

def belt() -> On.Bt:
  On.Bt{{Li.P0{{}}, M.one(), 0n}}

# The print at the start: nothing in it yet, a whole craft to do.
def fresh() -> Tc.Id:
  Tc.Id{{0n, 0n, 0n, 0n, 0, 0n, 0n, 0n, 0n, 0n, 0, 0n, belt(), belt(), belt(), belt(), belt(), 0n, 0n, 0n, [6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], 0n, 89n, 0n, 0n, 89n, 0n, 0n, 0n, 0n, 0n}}

def begin_eq(+t: M.Timing, l: B.Luck, {AB}) ->
    {{G.init(G.Job{{Rs.crucible_silicon(), p6x4({", ".join(RATE)}), t, l}}) == G.Live{{{RUNS.replace("@CO", "codes_of(l, 0n)").replace("@CB", "codes_of(l, 1n)")}, Tc.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, G.compile(G.Job{{Rs.crucible_silicon(), p6x4({", ".join(RATE)}), t, B.Luck{{o, u}}}}), {RUNS.replace("@CO", "B.row_at(o, 0n)").replace("@CB", "B.row_at(o, 1n)")}, compiled(t, o, u, {ABN})) :
        {{G.Live{{_, G.start(Rs.crucible_silicon(), G.site(p6x4({", ".join(RATE)})), B.Luck{{o, u}}, Bool.not(G.placed(p6x4({", ".join(RATE)}))) || G.dock_short(G.site(p6x4({", ".join(RATE)})), B.Luck{{o, u}}))}} == G.Live{{{RUNS.replace("@CO", "B.row_at(o, 0n)").replace("@CB", "B.row_at(o, 1n)")}, Tc.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
open(f'{H}/src/MultiDuoStart.bend', 'w').write(s)
