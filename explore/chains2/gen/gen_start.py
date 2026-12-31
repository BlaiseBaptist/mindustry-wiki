# Writes model/ChainGlassStart.bend: the official model of the 4x2 is the machine of ChainGlassRuns.bend, for every luck.
# After explore/blast/chain/gen_start.py of claude/bend2-blast 53389093.
from names import *
T_ = TILES; NN = range(NBL)
KS = [i for i in NN if T_[i][0] in ('Inverted{}', 'Sorter{}', 'Conveyor{}', 'Titanium{}')]
F0 = lambda i: f'B.four(B.permute(B.row_at(o, {i}n), {way(i)}))'; F1 = lambda i: f'B.four({way(i)})'
IT = lambda i: 'None{}' if T_[i][5] is None else f'Some{{{T_[i][5]}n}}'
def tile(i, dx=0): b, x, y, _, rot, it, l = T_[i]; return f'G.Tile{{G.{b}, {x-dx}n, {y-dx}n, Game.{rot}{{}}, {IT(i)}, None{{}}, [{", ".join(f"Game.Link{{{u+4-dx}n, {v+4-dx}n}}" for u, v in l)}]}}'
def part(i):
    b, x, y, _, rot, it, l = T_[i]; R_ = f'Game.{rot}{{}}'
    if i < 2: return f'oven{i}'
    if b in ('Inverted{}', 'Sorter{}'): return f'G.Gate{{B.{"Invert" if b[0] == "I" else "Sort"}{{}}, {IT(i)}, w{i}}}'
    if b == 'Node{}': return 'G.Fixed{}'
    if b == 'Void{}': return f'G.Sink{{{GOAL}n}}'
    return f"G.track({18790482 if b == 'Conveyor{}' else 43003360}, False{{}}, {R_}, B.pick4(w{i}, {R_}), places())"
MK = [KP, KB]; SD_ = ['p', 'b']; NI = len(INLET); ORDER = [0, 1] + [BLOCK[X][0] for X in BELTS] + list(BACK.values()) + ENDS
R4 = range(NI); INL = [(BLOCK[X][0], BLOCK[X][3], b, BLOCK[X][1]) for (X, _, _, _), b in zip(INLET, BACK.values())]
from gen_whole import QD
def FRESH(n):      # what each number of the state is at the start
    if n in BELTS: return 'On.Bt{Li.P0{}, M.one(), 0n}'
    if n == 'order': return '[' + ', '.join(f'{i}n' for i in ORDER) + ']'
    if n in ('pP', 'pB'): return '0'
    return {'rP': f'{TP-1}n', 'rB': f'{LB-1}n', 'cB': f'{TB}n'}.get(n, '0n')
if __name__ == '__main__':
    c = ',\n      '; RD = ', '.join(f'+r{i}: R.Rate' for i in R4)
    s = f'''def print({RD}) -> G.Design:
  G.Design{{G.Layout{{{SITE[0]}n, {SITE[1]}n, [
      {c.join(tile(i, 4) for i in range(OWN))}]}},
    [{(','+chr(10)+'     ').join(f'G.Inlet{{{x}n, {y}n, Game.{w}{{}}, {BLOCK[X][1]}n, r{i}}}' for i, (X, x, y, w) in enumerate(INLET))}],
    [P.Outlet{{{OUTLET[0]}n, {OUTLET[1]}n, Game.{OUTLET[2]}{{}}}}],
    [{', '.join(f'Game.Link{{{T_[i][1]-4}n, {T_[i][2]-4}n}}' for i in NN if T_[i][0] == 'Node{}')}]}}

def places() -> +List<G.Tile>:
  [{c.join(tile(i) for i in NN)}]

def raw(oven0: G.Part, oven1: G.Part, {', '.join(f'+w{i}: B.Four' for i in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[{c.join(part(i) for i in NN)}], fs, 0n}}

def feeds({RD}) -> +List<G.Feed>:
  [{', '.join(f'G.Feed{{Some{{{i}n}}, Game.{r}{{}}, {b}n, {it}n, r{j}}}' for j, (i, r, b, it) in enumerate(INL))}]

'''
    CB = ', '.join(f'+c{i}: Nat, +b{i}: Nat' for i in R4); CA_ = args(CB)
    RR = ', '.join(f'R.Rate{{c{i}, b{i}}}' for i in R4); TT = ', '.join(f'R.per_tick(R.Rate{{c{i}, b{i}}})' for i in R4)
    ov = lambda i: f"G.oven(t, {MK[i]}, True{{}}, B.permute(B.row_at(o, {i}n), Cs.sides_{SD_[i]}()))"
    comp = f'G.compile(G.Job{{{REC}, print({RR}), t, B.Luck{{o, u}}}})'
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

# The machines' neighbours in the order of the luck.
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
  Wh.Id{{{', '.join(FRESH(n) for n in names(QD))}}}

def begin_eq(+t: M.Timing, l: B.Luck, {CB}) ->
    {{G.init(G.Job{{{REC}, print({RR}), t, l}}) == G.Live{{Ru.plant(t, True{{}}, codes_P(l), codes_B(l), {TT}, 0n), Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, {comp}, {goal}, compiled(t, o, u, {CA_})) :
        {{G.Live{{_, G.start({REC}, G.site(print({RR})), B.Luck{{o, u}}, Bool.not(G.placed(print({RR}))) || G.dock_short(G.site(print({RR})), B.Luck{{o, u}}))}} == G.Live{{{goal}, Wh.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
'''
    write(F_ + 'Start', '''The 4x2 as a design with any rates, and that the official model of it, for every timing, luck and supply, is the
machine of ChainGlassRuns.bend. Written by explore/chains2/gen/gen_start.py.''', s, 'St')
