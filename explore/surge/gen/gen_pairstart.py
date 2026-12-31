# Writes src_bend/SurgePairStart.bend: the official model of the 6x4 with two smelters is the machine of SurgePairRuns.bend, for every luck.
from pairlib import *
BX = [('SM', 0, 0, 3), ('SM', 3, 1, 3), ('G.Overflow{}', 3, 0, 1), ('G.Sorter{}', 4, 0, 1), ('G.Overflow{}', 2, 3, 1), ('G.Sorter{}', 1, 3, 1), ('G.Node{}', 0, 3, 1),
  ('G.Armored{}', 5, 0, 1), ('G.Titanium{}', 4, -1, 1), ('G.Titanium{}', 2, 4, 1), ('G.Titanium{}', 3, -1, 1), ('G.Conveyor{}', 1, 4, 1),
  ('G.Conveyor{}', 4, -2, 1), ('G.Conveyor{}', 2, 5, 1), ('G.Conveyor{}', 6, 0, 1), ('G.Conveyor{}', 3, -2, 1), ('G.Void{}', 1, 5, 1)]
RO = {7: 'West', 8: 'North', 9: 'South', 10: 'North', 11: 'North', 12: 'North', 13: 'South', 14: 'West', 15: 'North', 16: 'North'}
occ = {(x + a, y + b): i for i, (_, x, y, z) in enumerate(BX) for a in range(z) for b in range(z)}
def near(i):
    _, x, y, z = BX[i]; r = {}
    for a in range(z):
        for (p, d) in (((x + z, y + a), 'East'), ((x + a, y + z), 'North'), ((x - 1, y + a), 'West'), ((x + a, y - 1), 'South')):
            if p in occ: r[occ[p]] = d
    return sorted(r.items())
NB = {i: near(i) for i in range(17)}
way = lambda i: '[' + ', '.join(f'B.Way{{{j}n, Game.{r}{{}}}}' for j, r in NB[i]) + ']'
F0 = lambda i: f'B.four(B.permute(B.row_at(o, {i}n), {way(i)}))'
F1 = lambda i: f'B.four({way(i)})'
KS = [i for i in range(17) if i not in (0, 1, 6, 16)]
SPD = lambda i: 'Pa.quick()' if 7 <= i <= 10 else 'On.slow()'
tr = lambda i: f"G.track({SPD(i)}, {'True' if i == 7 else 'False'}{{}}, Game.{RO[i]}{{}}, B.pick4(w{i}, Game.{RO[i]}{{}}), places())"
def tile(i, d):
    b, x, y, _ = BX[i]
    it = {3: 'Some{2n}', 5: 'Some{1n}'}.get(i, 'None{}'); li = f'[Game.Link{{{d}n, {d}n}}, Game.Link{{{3 + d}n, {1 + d}n}}]' if i == 6 else '[]'
    return f"G.Tile{{{'G.Factory{Rs.surge_smelter()}' if b == 'SM' else b}, {x + d}n, {y + d}n, Game.{RO.get(i, 'East')}{{}}, {it}, None{{}}, {li}}}"
I4 = range(4)
AB = ', '.join(f'+a{i}: Nat, +b{i}: Nat' for i in I4); ABA = ', '.join(f'a{i}, b{i}' for i in I4)
RR = ', '.join(f'R.Rate{{a{i}, b{i}}}' for i in I4); TT = ', '.join(f'R.per_tick(R.Rate{{a{i}, b{i}}})' for i in I4); RD4 = ', '.join(f'+r{i}: R.Rate' for i in I4)
OV = 'G.oven(t, Rs.surge_smelter(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.surge_smelter(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b()))'
comp = f'G.compile(G.Job{{Rs.surge_alloy(), p6x4({RR}), t, B.Luck{{o, u}}}})'
rawed = lambda n: f'raw({OV}, ' + ', '.join('_' if k == n else (F1(i) if k < n else F0(i)) for k, i in enumerate(KS)) + f', feeds({TT}))'
goal = f'Ru.plant(t, True{{}}, B.row_at(o, 0n), B.row_at(o, 1n), {TT}, 0n)'
P0 = 'On.Bt{Li.P0{}, M.one(), 0n}'; NL = ',\n   '
INL = {'C': (4, 0, 'South'), 'L': (2, 3, 'North'), 'I': (5, 0, 'East'), 'S': (3, 0, 'South')}
ORD0 = '[' + ', '.join(f'{i}n' for i in [0, 1] + list(range(7, 17))) + ']'
s = f'''def p6x4({RD4}) -> G.Design:
  G.Design{{G.Layout{{6n, 4n, [
      {(NL + '   ').join(tile(i, 0) for i in range(8))}]}},
    [{(NL + '  ').join(f'G.Inlet{{{INL[X][0]}n, {INL[X][1]}n, Game.{INL[X][2]}{{}}, {q}n, r{q}}}' for q, X in enumerate(LET))}],
    [P.Outlet{{1n, 3n, Game.North{{}}}}],
    [Game.Link{{0n, 3n}}]}}

def places() -> +List<G.Tile>:
  [{NL.join(tile(i, 4) for i in range(17))}]

def raw(oa: G.Part, ob: G.Part, {', '.join(f'+w{i}: B.Four' for i in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[oa, ob, G.Gate{{B.Over{{}}, None{{}}, w2}}, G.Gate{{B.Sort{{}}, Some{{2n}}, w3}}, G.Gate{{B.Over{{}}, None{{}}, w4}}, G.Gate{{B.Sort{{}}, Some{{1n}}, w5}}, G.Fixed{{}},
   {NL.join(tr(i) for i in range(7, 16))}, G.Sink{{4n}}], fs, 0n}}

def feeds({RD4}) -> +List<G.Feed>:
  [{', '.join(f'G.Feed{{Some{{{BLK[X]}n}}, Game.{ROT[X]}{{}}, {BACK[X]}n, {q}n, r{q}}}' for q, X in enumerate(LET))}]

def timed(t: M.Timing, +o: +List<B.Row>, {AB}) -> {{{rawed(99)} == {goal} : G.Plant}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, {AB}) ->
    {{{comp} == {goal} : G.Plant}}:
''' + ''.join(f'  %Equal.sym(B.Four, {F0(i)}, {F1(i)}, Lu.sides_same(B.row_at(o, {i}n), {way(i)}, {{==}})) :\n    {{{rawed(k)} == {goal} : G.Plant}}\n' for k, i in enumerate(KS)) + f'''  timed(t, o, {ABA})

# The smelters' neighbours in the order of the luck.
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
  Pw.Id{{{', '.join(['0n'] * 5 + ['0', '0n']) + ', ' + ', '.join(['0n'] * 5 + ['0', '0n'])}, {', '.join([P0] * 5)}, 0n, 0n, 0n, 0n, {ORD0}, 74n, 74n, {', '.join(['0n'] * 7)}}}

def begin_eq(+t: M.Timing, l: B.Luck, {AB}) ->
    {{G.init(G.Job{{Rs.surge_alloy(), p6x4({RR}), t, l}}) == G.Live{{Ru.plant(t, True{{}}, codes_0(l), codes_1(l), {TT}, 0n), Pw.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, {comp}, {goal}, compiled(t, o, u, {ABA})) :
        {{G.Live{{_, G.start(Rs.surge_alloy(), G.site(p6x4({RR})), B.Luck{{o, u}}, Bool.not(G.placed(p6x4({RR}))) || G.dock_short(G.site(p6x4({RR})), B.Luck{{o, u}}))}} == G.Live{{{goal}, Pw.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
if __name__ == '__main__':
    print({i: NB[i] for i in (0, 1)})
    write('SurgePairStart', '''
# The 6x4 with two smelters as a design, and that the official model of it, for every
# timing, luck and supply, is the machine of SurgePairRuns.bend.
# Written by explore/surge/gen/gen_pairstart.py and fill.py.''', s.replace('Ru.plant', 'Pr.plant'), extra={'Pw': 'SurgePairWhole', 'Pr': 'SurgePairRuns'})
