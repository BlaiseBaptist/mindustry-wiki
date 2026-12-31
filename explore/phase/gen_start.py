# Writes model/WeaverStart.bend: the official model of the 4x2 is the machine of WeaverRuns.bend, for every luck.
# After explore/pyratite/gen_start.py (claude/bend2-pyratite 1697f3a6).
import os
HERE = os.path.dirname(os.path.abspath(__file__))
E, W, N, S = 'East', 'West', 'North', 'South'
NB = {1: [(0, E), (2, N), (6, W)], 2: [(0, E), (1, S), (5, W)], 3: [(0, W), (4, N), (7, E)], 5: [(2, E), (6, S)], 6: [(1, E), (5, N)]}
SP = {1: '18790482', 2: '43003360', 3: '18790482', 5: '18790482', 6: '18790482'}
KS = [1, 2, 3, 5, 6]
way = lambda i: '[' + ', '.join(f'B.Way{{{j}n, Game.{r}{{}}}}' for j, r in NB[i]) + ']'
F0 = lambda i: f'B.four(B.permute(B.row_at(o, {i}n), {way(i)}))'
F1 = lambda i: f'B.four({way(i)})'
tr = lambda i: f'G.track({SP[i]}, False{{}}, Game.East{{}}, B.pick4(w{i}, Game.East{{}}), places())'
s = open(f'{HERE}/src_bend/WeaverStart.head').read()
s += f'''def raw(oven: G.Part, {', '.join(f'+w{i}: B.Four' for i in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[oven, {tr(1)},
   {tr(2)},
   {tr(3)}, G.Fixed{{}},
   {tr(5)},
   {tr(6)}, G.Sink{{2n}}], fs, 0n}}

def feeds(+r0: R.Rate, +r1: R.Rate) -> +List<G.Feed>:
  [G.Feed{{Some{{2n}}, Game.East{{}}, 5n, 0n, r0}}, G.Feed{{Some{{1n}}, Game.East{{}}, 6n, 1n, r1}}]

'''
AB = '+a: Nat, +b: Nat, +c: Nat, +d: Nat'
RR = 'R.Rate{a, b}, R.Rate{c, d}'; TT = 'R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d})'
OV = 'G.oven(t, Rs.phase_weaver(), True{}, Se.near(B.row_at(o, 0n)))'
comp = f'G.compile(G.Job{{Rs.phase_fabric(), p4x2({RR}), t, B.Luck{{o, u}}}})'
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
''' + ''.join(f'  %Equal.sym(B.Four, {F0(i)}, {F1(i)}, Lu.sides_same(B.row_at(o, {i}n), {way(i)}, {{==}})) :\n    {{{rawed(k)} == {goal} : G.Plant}}\n' for k, i in enumerate(KS)) + '''  timed(t, o, a, b, c, d)

'''
P0 = 'On.Bt{Li.P0{}, M.one(), 0n}'
s += f'''# The weaver's neighbours in the order of the luck.
def codes_of(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, 0n)

# The print at the start: nothing in it yet.
def fresh() -> Wh.Id:
  Wh.Id{{0n, 0n, 0, 0n, {P0}, {P0}, {P0}, 0n, 0n, [0n, 1n, 2n, 3n, 5n, 6n, 7n], 119n, 0n, 0n, 0n, 0n}}

def begin_eq(+t: M.Timing, l: B.Luck, {AB}) ->
    {{G.init(G.Job{{Rs.phase_fabric(), p4x2({RR}), t, l}}) == G.Live{{Ru.plant(t, True{{}}, codes_of(l), {TT}, 0n), Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, {comp}, {goal}, compiled(t, o, u, a, b, c, d)) :
        {{G.Live{{_, G.start(Rs.phase_fabric(), G.site(p4x2({RR})), B.Luck{{o, u}}, Bool.not(G.placed(p4x2({RR}))) || G.dock_short(G.site(p4x2({RR})), B.Luck{{o, u}}))}} == G.Live{{{goal}, Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
open(f'{HERE}/../../model/WeaverStart.bend', 'w').write(s)
