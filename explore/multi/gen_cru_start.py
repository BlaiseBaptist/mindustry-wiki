#!/usr/bin/env python3
"""Writes src/MultiCruStart.bend: the 3x4 for one crucible as a design, and that the official model of it is the machine of MultiCruRuns.bend."""
import os
H = os.path.dirname(os.path.abspath(__file__))
w = lambda *x: '[' + ', '.join(f'B.Way{{{i}n, Game.{d}{{}}}}' for i, d in x) + ']'
S, N, E, W = 'South', 'North', 'East', 'West'
WAYS = {1: w((0, S), (2, E), (5, N), (7, W)), 3: w((0, S), (2, W), (4, N), (6, E)), 4: w((3, S), (8, N)), 5: w((1, S), (9, N)), 6: w((3, W), (10, E)), 7: w((1, E), (11, W)), 8: w((4, S)), 9: w((5, S)), 10: w((6, W))}
K = list(WAYS)
RATE = [f'R.Rate{{a{i}, b{i}}}' for i in range(3)]
AB = ', '.join(f'+a{i}: Nat, +b{i}: Nat' for i in range(3)); ABN = ', '.join(f'a{i}, b{i}' for i in range(3))
PT = [f'R.per_tick({r})' for r in RATE]
FEEDS = '[' + ', '.join(f'G.Feed{{Some{{{k}n}}, Game.{d}{{}}, {b}n, {i}n, {r}}}' for (k, d, b, i), r in zip(((4, S, 8, 0), (5, S, 9, 1), (6, W, 10, 3)), PT)) + ']'
RUNS = f'Ru.plant(t, True{{}}, @CO, 0n, {", ".join(PT)})'
def raw(f): return f'raw(G.oven(t, Rs.silicon_crucible(), True{{}}, Sc.near(B.row_at(o, 0n))), {", ".join(f(k) for k in K)}, {FEEDS})'
flat = lambda k: f'B.four({WAYS[k]})'; perm = lambda k: f'B.four(B.permute(B.row_at(o, {k}n), {WAYS[k]}))'
COMP = []
for j, k in enumerate(K):
    COMP.append(f'''  %Equal.sym(B.Four, {perm(k)}, {flat(k)}, Lu.sides_same(B.row_at(o, {k}n), {WAYS[k]}, {{==}})) :
    {{{raw(lambda q: flat(q) if K.index(q) < j else "_" if q == k else perm(q))} == {RUNS.replace("@CO", "B.row_at(o, 0n)")} : G.Plant}}''')
trk = lambda sp, up, d, k: f'G.track({sp}, {up}, Game.{d}{{}}, B.pick4(w{k}, Game.{d}{{}}), places())'
s = f'''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiCruRuns.bend as Ru
import ./MultiCruSteps.bend as Sc
import ./MultiCruTick.bend as Tc
import ./MultiOne.bend as On
import ./Ports.bend as P
import ./PyraLine.bend as Li
import ./Rate.bend as R

# The 3x4 for one silicon crucible as a design, and that the official model of it,
# for every timing, luck and supply, is the machine of MultiCruRuns.bend.
# Written by explore/multi/gen_cru_start.py.

def tile(b: G.Block, x: Nat, y: Nat, it: Maybe<&2, Nat>, links: +List<Game.Link>) -> G.Tile:
  G.Tile{{b, x, y, Game.East{{}}, it, None{{}}, links}}

# Sand comes in over (2, 3) from the north, coal over (0, 3) from the north, pyratite
# over (2, 3) from the east; silicon leaves (0, 3) to the west.
def p3x4(+r0: R.Rate, +r1: R.Rate, +r2: R.Rate) -> G.Design:
  G.Design{{G.Layout{{3n, 4n, [tile(G.Factory{{Rs.silicon_crucible()}}, 0n, 0n, None{{}}, []), tile(G.Sorter{{}}, 0n, 3n, Some{{1n}}, []), tile(G.Node{{}}, 1n, 3n, None{{}}, [Game.Link{{1n, 1n}}]), tile(G.Sorter{{}}, 2n, 3n, Some{{0n}}, [])]}},
    [G.Inlet{{2n, 3n, Game.North{{}}, 0n, r0}}, G.Inlet{{0n, 3n, Game.North{{}}, 1n, r1}}, G.Inlet{{2n, 3n, Game.East{{}}, 3n, r2}}], [P.Outlet{{0n, 3n, Game.West{{}}}}], [Game.Link{{1n, 3n}}]}}

def places() -> +List<G.Tile>:
  [tile(G.Factory{{Rs.silicon_crucible()}}, 4n, 4n, None{{}}, []), tile(G.Sorter{{}}, 4n, 7n, Some{{1n}}, []), tile(G.Node{{}}, 5n, 7n, None{{}}, [Game.Link{{5n, 5n}}]), tile(G.Sorter{{}}, 6n, 7n, Some{{0n}}, []),
   G.Tile{{G.Titanium{{}}, 6n, 8n, Game.South{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Titanium{{}}, 4n, 8n, Game.South{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Titanium{{}}, 7n, 7n, Game.West{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Conveyor{{}}, 3n, 7n, Game.West{{}}, None{{}}, None{{}}, []}},
   G.Tile{{G.Conveyor{{}}, 6n, 9n, Game.South{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Conveyor{{}}, 4n, 9n, Game.South{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Conveyor{{}}, 8n, 7n, Game.West{{}}, None{{}}, None{{}}, []}}, G.Tile{{G.Void{{}}, 2n, 7n, Game.West{{}}, None{{}}, None{{}}, []}}]

def raw(oven: G.Part, {", ".join(f"+w{k}: B.Four" for k in K)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[oven, G.Gate{{B.Sort{{}}, Some{{1n}}, w1}}, G.Fixed{{}}, G.Gate{{B.Sort{{}}, Some{{0n}}, w3}},
    {trk(43003360, "False{}", S, 4)}, {trk(43003360, "False{}", S, 5)}, {trk(43003360, "False{}", W, 6)}, {trk(18790482, "False{}", W, 7)},
    {trk(18790482, "False{}", S, 8)}, {trk(18790482, "False{}", S, 9)}, {trk(18790482, "False{}", W, 10)}, G.Sink{{2n}}], fs, 0n}}

def timed(t: M.Timing, +o: +List<B.Row>, {AB}) -> {{{raw(flat)} == {RUNS.replace("@CO", "B.row_at(o, 0n)")} : G.Plant}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, {AB}) ->
    {{G.compile(G.Job{{Rs.crucible_silicon(), p3x4({", ".join(RATE)}), t, B.Luck{{o, u}}}}) == {RUNS.replace("@CO", "B.row_at(o, 0n)")} : G.Plant}}:
''' + '\n'.join(COMP) + f'''
  timed(t, o, {ABN})

# The crucible's neighbours in the order of the luck.
def codes_of(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, 0n)

def belt() -> On.Bt:
  On.Bt{{Li.P0{{}}, M.one(), 0n}}

# The print at the start: nothing in it yet, a whole craft to do.
def fresh() -> Tc.Id:
  Tc.Id{{0n, 0n, 0n, 0n, 0, 0n, belt(), belt(), belt(), belt(), 0n, 0n, 0n, [4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n], 0n, 89n, 0n, 0n, 0n, 0n}}

def begin_eq(+t: M.Timing, l: B.Luck, {AB}) ->
    {{G.init(G.Job{{Rs.crucible_silicon(), p3x4({", ".join(RATE)}), t, l}}) == G.Live{{{RUNS.replace("@CO", "codes_of(l)")}, Tc.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, G.compile(G.Job{{Rs.crucible_silicon(), p3x4({", ".join(RATE)}), t, B.Luck{{o, u}}}}), {RUNS.replace("@CO", "B.row_at(o, 0n)")}, compiled(t, o, u, {ABN})) :
        {{G.Live{{_, G.start(Rs.crucible_silicon(), G.site(p3x4({", ".join(RATE)})), B.Luck{{o, u}}, Bool.not(G.placed(p3x4({", ".join(RATE)}))) || G.dock_short(G.site(p3x4({", ".join(RATE)})), B.Luck{{o, u}}))}} == G.Live{{{RUNS.replace("@CO", "B.row_at(o, 0n)")}, Tc.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
open(f'{H}/src/MultiCruStart.bend', 'w').write(s)
