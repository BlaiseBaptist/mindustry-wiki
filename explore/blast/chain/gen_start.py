# Writes model/BlastChainStart.bend: the official model of the 4x3 is the machine of BlastChainRuns.bend, for every luck.
from names import *
# block: tile's type, place, size, way, item, links (the site is moved by 4)
T_ = [('Factory{Rs.pyratite_mixer_in_blast_from_coal()}', 4, 4, 2, 'East', None, ''), ('Factory{Rs.blast_mixer_in_blast_from_coal()}', 6, 4, 2, 'East', None, ''),
      ('Inverted{}', 4, 6, 1, 'East', 2, ''), ('Conveyor{}', 5, 6, 1, 'South', None, ''), ('Sorter{}', 7, 6, 1, 'East', 3, ''),
      ('Node{}', 6, 6, 1, 'East', None, 'Game.Link{4n, 4n}, Game.Link{6n, 4n}'), ('Titanium{}', 3, 6, 1, 'East', None, ''), ('Titanium{}', 4, 7, 1, 'South', None, ''),
      ('Titanium{}', 7, 7, 1, 'South', None, ''), ('Conveyor{}', 8, 6, 1, 'East', None, ''), ('Conveyor{}', 2, 6, 1, 'East', None, ''), ('Conveyor{}', 4, 8, 1, 'South', None, ''),
      ('Conveyor{}', 5, 7, 1, 'South', None, ''), ('Conveyor{}', 7, 8, 1, 'South', None, ''), ('Void{}', 9, 6, 1, 'East', None, '')]
def side(p, q):
    (x, y, n), (u, v, m) = p, q
    over = lambda a, n, b, m: a < b + m and b < a + n
    if u == x + n and over(y, n, v, m): return 'East'
    if x == u + m and over(y, n, v, m): return 'West'
    if v == y + n and over(x, n, u, m): return 'North'
    if y == v + m and over(x, n, u, m): return 'South'
NB = {i: [(j, side(T_[i][1:4], T_[j][1:4])) for j in range(15) if j != i and side(T_[i][1:4], T_[j][1:4])] for i in range(15)}
KS = [i for i in range(15) if T_[i][0] in ('Inverted{}', 'Sorter{}', 'Conveyor{}', 'Titanium{}')]
way = lambda i: '[' + ', '.join(f'B.Way{{{j}n, Game.{r}{{}}}}' for j, r in NB[i]) + ']'
F0 = lambda i: f'B.four(B.permute(B.row_at(o, {i}n), {way(i)}))'; F1 = lambda i: f'B.four({way(i)})'
IT = lambda i: 'None{}' if T_[i][5] is None else f'Some{{{T_[i][5]}n}}'
def tile(i, dx=0): b, x, y, _, rot, it, l = T_[i]; return f'G.Tile{{G.{b}, {x-dx}n, {y-dx}n, Game.{rot}{{}}, {IT(i)}, None{{}}, [{l if not dx else l.replace("4n, 4n", "0n, 0n").replace("6n, 4n", "2n, 0n")}]}}'
def part(i):
    b, x, y, _, rot, it, l = T_[i]; R_ = f'Game.{rot}{{}}'
    if i < 2: return f'oven{i}'
    if b in ('Inverted{}', 'Sorter{}'): return f'G.Gate{{B.{"Invert" if b[0] == "I" else "Sort"}{{}}, {IT(i)}, w{i}}}'
    if b == 'Node{}': return 'G.Fixed{}'
    if b == 'Void{}': return 'G.Sink{4n}'
    return f"G.track({18790482 if b == 'Conveyor{}' else 43003360}, False{{}}, {R_}, B.pick4(w{i}, {R_}), places())"
R4 = range(4); INL = [(6, 'East', 10, 2), (7, 'South', 11, 0), (3, 'South', 12, 1), (8, 'South', 13, 3)]
if __name__ == '__main__':
    c = ',\n      '; RD = ', '.join(f'+r{i}: R.Rate' for i in R4); REC = 'Rs.blast_from_coal()'
    s = f'''import Base
import ./BlastChainLoop.bend as Bp
import ./BlastChainPlant.bend as Pl
import ./BlastChainRuns.bend as Ru
import ./BlastChainSteps.bend as Cs
import ./BlastChainWhole.bend as Wh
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

# The 4x3 of BlastChainBest.bend as a design with any rates, and that the official model of it,
# for every timing, luck and supply, is the machine of BlastChainRuns.bend.
# Written by explore/blast/chain/gen_start.py.

def p4x3({RD}) -> G.Design:
  G.Design{{G.Layout{{4n, 3n, [
      {c.join(tile(i, 4) for i in range(6))}]}},
    [G.Inlet{{0n, 2n, Game.West{{}}, 2n, r0}},
     G.Inlet{{0n, 2n, Game.North{{}}, 0n, r1}},
     G.Inlet{{1n, 2n, Game.North{{}}, 1n, r2}},
     G.Inlet{{3n, 2n, Game.North{{}}, 3n, r3}}],
    [P.Outlet{{3n, 2n, Game.East{{}}}}],
    [Game.Link{{2n, 2n}}]}}

def places() -> +List<G.Tile>:
  [{c.join(tile(i) for i in range(15))}]

def raw(oven0: G.Part, oven1: G.Part, {', '.join(f'+w{i}: B.Four' for i in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[{c.join(part(i) for i in range(15))}], fs, 0n}}

def feeds({RD}) -> +List<G.Feed>:
  [{', '.join(f'G.Feed{{Some{{{i}n}}, Game.{r}{{}}, {b}n, {it}n, r{j}}}' for j, (i, r, b, it) in enumerate(INL))}]

'''.replace('Game.Link{4n, 4n}, Game.Link{6n, 4n}', 'Game.Link{4n, 4n}, Game.Link{6n, 4n}')
    CB = ', '.join(f'+c{i}: Nat, +b{i}: Nat' for i in R4); CA_ = args(CB)
    RR = ', '.join(f'R.Rate{{c{i}, b{i}}}' for i in R4); TT = ', '.join(f'R.per_tick(R.Rate{{c{i}, b{i}}})' for i in R4)
    ov = lambda i: f"G.oven(t, Rs.{['pyratite', 'blast'][i]}_mixer_in_blast_from_coal(), True{{}}, B.permute(B.row_at(o, {i}n), Cs.sides_{'pb'[i]}()))"
    comp = f'G.compile(G.Job{{{REC}, p4x3({RR}), t, B.Luck{{o, u}}}})'
    rawed = lambda n: f'raw({ov(0)}, {ov(1)}, ' + ', '.join('_' if k == n else (F1(i) if k < n else F0(i)) for k, i in enumerate(KS)) + f', feeds({TT}))'
    goal = f'Ru.plant(t, True{{}}, B.row_at(o, 0n), B.row_at(o, 1n), {TT}, 0n)'; P0 = 'On.Bt{Li.P0{}, M.one(), 0n}'
    s += f'''def timed(t: M.Timing, +o: +List<B.Row>, {CB}) -> {{{rawed(99)} == {goal} : G.Plant}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, {CB}) -> {{{comp} == {goal} : G.Plant}}:
''' + ''.join(f'  %Equal.sym(B.Four, {F0(i)}, {F1(i)}, Lu.sides_same(B.row_at(o, {i}n), {way(i)}, {{==}})) :\n    {{{rawed(k)} == {goal} : G.Plant}}\n' for k, i in enumerate(KS)) + f'''  timed(t, o, {CA_})

# The mixers' neighbours in the order of the luck.
def codes_P(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, 0n)

def codes_B(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, 1n)

# The print at the start: nothing in it yet.
def fresh() -> Wh.Id:
  Wh.Id{{0n, 0n, 0n, 0n, 0, 0n, 0n, 0n, 0, 0n, {', '.join([P0] * 5)}, 0n, 0n, 0n, 0n, [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n], 79n, 79n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}}

def begin_eq(+t: M.Timing, l: B.Luck, {CB}) ->
    {{G.init(G.Job{{{REC}, p4x3({RR}), t, l}}) == G.Live{{Ru.plant(t, True{{}}, codes_P(l), codes_B(l), {TT}, 0n), Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, {comp}, {goal}, compiled(t, o, u, {CA_})) :
        {{G.Live{{_, G.start({REC}, G.site(p4x3({RR})), B.Luck{{o, u}}, Bool.not(G.placed(p4x3({RR}))) || G.dock_short(G.site(p4x3({RR})), B.Luck{{o, u}}))}} == G.Live{{{goal}, Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
    write('BlastChainStart', s)
