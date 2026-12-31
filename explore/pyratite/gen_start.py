# Writes model/PyraStart.bend: the official model of the 4x2 is the machine of PyraRuns.bend, for every luck.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
E, W, N, S = 'East', 'West', 'North', 'South'
NB = {1: [(0, E), (2, N), (8, W)], 2: [(0, E), (1, S), (5, W), (6, N)], 3: [(0, W), (4, N), (10, E)], 5: [(2, E), (7, W), (8, S)], 6: [(2, S), (9, N)], 7: [(5, E)], 8: [(1, E), (5, N)], 9: [(6, S)]}
SP = {1: ('18790482', E), 3: ('18790482', E), 5: ('43003360', E), 6: ('43003360', S), 7: ('18790482', E), 8: ('18790482', E), 9: ('18790482', S)}
way = lambda i: '[' + ', '.join(f'B.Way{{{j}n, Game.{r}{{}}}}' for j, r in NB[i]) + ']'
F0 = lambda i: f'B.four(B.permute(B.row_at(o, {i}n), {way(i)}))'
F1 = lambda i: f'B.four({way(i)})'
KS = [1, 2, 3, 5, 6, 7, 8, 9]
def tr(i): return f'G.track({SP[i][0]}, False{{}}, Game.{SP[i][1]}{{}}, B.pick4(w{i}, Game.{SP[i][1]}{{}}), places())'
s = open(f'{HERE}/../../model/PyraStart.bend').read()
s = s[:s.index('def compiled')]
if 'PyraRuns' not in s:
    s = s.replace('import ./PyraSteps', 'import ./PyraBeat.bend as Be\nimport ./PyraRuns.bend as Ru\nimport ./PyraLine.bend as Li\nimport ./PyraWhole.bend as Wh\nimport ./PyraSteps')
    s = s.replace('def p4x2', '# The print of PyraOne.bend as a design, and that the official model of it, for every\n# timing, luck and supply, is the machine of PyraRuns.bend. Written by explore/pyratite/gen_start.py.\n\ndef p4x2', 1)
s += '''def places() -> +List<G.Tile>:
  [G.Tile{G.Factory{Rs.pyratite_mixer()}, 5n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Inverted{}, 4n, 5n, Game.East{}, Some{2n}, None{}, []},
   G.Tile{G.Conveyor{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Node{}, 7n, 5n, Game.East{}, None{}, None{}, [Game.Link{5n, 4n}]},
   G.Tile{G.Titanium{}, 3n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Titanium{}, 4n, 6n, Game.South{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 2n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 3n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 7n, Game.South{}, None{}, None{}, []},
   G.Tile{G.Void{}, 8n, 4n, Game.East{}, None{}, None{}, []}]

'''
s += f'''def raw(oven: G.Part, {', '.join(f'+w{i}: B.Four' for i in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[oven, {tr(1)},
   G.Gate{{B.Invert{{}}, Some{{2n}}, w2}},
   {tr(3)}, G.Fixed{{}},
   {tr(5)},
   {tr(6)},
   {tr(7)},
   {tr(8)},
   {tr(9)}, G.Sink{{3n}}], fs, 0n}}

def feeds(+r0: R.Rate, +r1: R.Rate, +r2: R.Rate) -> +List<G.Feed>:
  [G.Feed{{Some{{5n}}, Game.East{{}}, 7n, 0n, r0}}, G.Feed{{Some{{1n}}, Game.East{{}}, 8n, 1n, r1}}, G.Feed{{Some{{6n}}, Game.South{{}}, 9n, 2n, r2}}]

'''
AB = '+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat'
RR = 'R.Rate{a, b}, R.Rate{c, d}, R.Rate{e, f}'; TT = 'R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f})'
OV = 'G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n)))'
comp = f'G.compile(G.Job{{Rs.pyratite(), p4x2({RR}), t, B.Luck{{o, u}}}})'
rawed = lambda n: f'raw({OV}, ' + ', '.join('_' if k == n else (F1(i) if k < n else F0(i)) for k, i in enumerate(KS)) + f', feeds({TT}))'
goal = f'Ru.plant(t, True{{}}, B.row_at(o, 0n), {TT}, 0n)'
s += f'''def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, {AB}) ->
    {{{comp} == {goal} : G.Plant}}:
''' + ''.join(f'  %Equal.sym(B.Four, {F0(i)}, {F1(i)}, Lu.sides_same(B.row_at(o, {i}n), {way(i)}, {{==}})) :\n    {{{rawed(k)} == {goal} : G.Plant}}\n' for k, i in enumerate(KS)) + f'''  timed(t, o, {AB.replace('+', '').replace(': Nat', '')})

'''
s = s.replace('def compiled(', f'''def timed(t: M.Timing, +o: +List<B.Row>, {AB}) -> {{{rawed(99)} == {goal} : G.Plant}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def compiled(''', 1)
P0 = 'On.Bt{Li.P0{}, M.one(), 0n}'
s += f'''# The print at the start: nothing in it yet.
def fresh() -> Wh.Id:
  Wh.Id{{0n, 0n, 0n, 0, 0n, {P0}, {P0}, {P0}, {P0}, 0n, 0n, 0n, [0n, 1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n], 79n, 0n, 0n, 0n, 0n, 0n}}

def begin_eq(+t: M.Timing, l: B.Luck, {AB}) ->
    {{G.init(G.Job{{Rs.pyratite(), p4x2({RR}), t, l}}) == G.Live{{Ru.plant(t, True{{}}, codes_of(l), {TT}, 0n), Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, {comp}, {goal}, compiled(t, o, u, {AB.replace('+', '').replace(': Nat', '')})) :
        {{G.Live{{_, G.start(Rs.pyratite(), G.site(p4x2({RR})), B.Luck{{o, u}}, Bool.not(G.placed(p4x2({RR}))) || G.dock_short(G.site(p4x2({RR})), B.Luck{{o, u}}))}} == G.Live{{{goal}, Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
s = s.replace('# The print at the start', '''# The mixer's neighbours in the order of the luck.
def codes_of(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, 0n)

# The print at the start''')
open(f'{HERE}/../../model/PyraStart.bend', 'w').write(s)
