#!/usr/bin/env python3
"""Writes src/MultiPairRuns.bend, src/MultiPairStart.bend and src/MultiPairClose.bend from the one-press files:
the 6x4 with two multi-presses over any arrivals, as a design, and the official claim."""
import os, re
H = os.path.dirname(os.path.abspath(__file__))
rd = lambda n: open(f'{H}/src/{n}.bend').read()
def wr(n, t): open(f'{H}/src/{n}.bend', 'w').write(t)
HOLD = '+okN: Fe.Rises(rs)'
# ---- Runs
s = rd('MultiRuns')
imp = '''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./MultiDuoRounds.bend as Fe
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiPairNext.bend as Nx
import ./MultiPairOne.bend as D
import ./MultiPairTick.bend as Tc
import ./MultiPress.bend as Pr
import ./MultiRows.bend as Ro
import ./MultiRuns.bend as Ru
import ./MultiTick.bend as Tk
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# The 6x4 for two multi-presses over any arrivals that keep the guarantee: what it
# sells never falls behind by more than a constant, under both timings.
# Written by explore/multi/gen_pair_close.py and fill.py.

'''
tk = [l for l in rd('MultiPairTick').split('\n') if l.startswith(('@def C ', '@def CA ', '@def H ', '@def HA '))]
def named(t):
    t = re.sub(r'\bTk\.(Id|plant|state_of|lag_of|out_of|Quiet|Next|next)\b', r'Tc.\1', t).replace('Tc.next(', 'Nx.next(')
    t = re.sub(r'Nat\.mul\(Tk\.left_of\((\w+)\), D\)', r'Tc.left_of(\1, D)', t)
    t = t.replace('+codes: +List<Nat>', '+na: +List<Nat>, +nb: +List<Nat>').replace('late, codes', 'late, na, nb').replace('Nat.mul(3n, V)', 'Nat.mul(6n, V)')
    return re.sub(r'(?<![\w.])(bit|bit_is|split|cold_of|held_most)\(', r'Ru.\1(', t)
a = s.index('# The print as a plant'); b = s.index('# What the inlet\'s count says'); c = s.index('def sum('); 
body = s[a:b].replace('Se.parts', 'D.parts').replace('Some{3n}', 'Some{6n}').replace('5n, 1n, r0', '7n, 1n, r0') + s[c:]
body = named(body).replace('3*V', '6*V')
i = body.index('def end('); j = body.index('@def TICK')
body = body[:i] + '''def end(u: Tc.Id, @C, +g: Nat, qu: Tc.Quiet(u, @CA, g)) -> T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, 0n)), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Tc.left_of(u, D), Nat.add(top, Nat.mul(6n, V))))):
  match u:
    case Tc.Id{+a0, +p0, +t0, +a1, +p1, +t1, +O, +Q, +C, +z, +rest, +lag, +ca, +ra, +cb, +rb, +level}:
      (i, q1) = qu
      (cp, q2) = q1
      (ws, q3) = q2
      (wd, q4) = q3
      (or, q5) = q4
      (+lt, ee) = q5
      +m = {A.mul_le_mul_r(Nat.add(Lo.held(O), Lo.held(Q)), 6n, V, A.add_le_add(Lo.held(O), 3n, Lo.held(Q), 3n, Ru.held_most(O), Ru.held_most(Q))) : T.Le(Nat.mul(Nat.add(Lo.held(O), Lo.held(Q)), V), Nat.mul(6n, V))}
      %Equal.sym(Nat, Nat.mul(N, 0n), 0n, A.mul_zero(N)) : T.Le(Nat.add(Nat.add(lag, _), Nat.mul(Nat.add(Lo.held(O), Lo.held(Q)), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Nat.add(Nat.mul(1n+ca, D), Nat.mul(1n+cb, D)), Nat.add(top, Nat.mul(6n, V)))))
      @lin{{ (lag + 0) + ov <= v0 + (l1 + (top + 6*V)) ||| lag <= top :: lt ||| ov <= 6*V :: m ||| ov := Nat.mul(Nat.add(Lo.held(O), Lo.held(Q)), V) ||| v0 := Nat.mul(V, 0n) ||| l1 := Nat.add(Nat.mul(1n+ca, D), Nat.mul(1n+cb, D)) }}

''' + body[j:]
wr('MultiPairRuns', imp + '\n'.join(tk).replace('Nums(', 'Tc.Nums(') + '\n\n' + body)
# ---- Start
w = lambda *x: '[' + ', '.join(f'B.Way{{{i}n, Game.{d}{{}}}}' for i, d in x) + ']'
S, N, E, W = 'South', 'North', 'East', 'West'
WAYS = {2: w((0, S), (1, E), (3, W), (6, N)), 4: w((0, S), (3, E), (8, N)), 5: w((1, N), (9, S)), 6: w((2, S), (7, N)), 7: w((6, S))}
K = list(WAYS); FEED = '[G.Feed{Some{6n}, Game.South{}, 7n, 1n, R.per_tick(R.Rate{a, b})}]'
RUNS = lambda c, d: f'Ru.plant(t, True{{}}, {c}, {d}, 0n, R.per_tick(R.Rate{{a, b}}))'
R0 = RUNS('B.row_at(o, 0n)', 'B.row_at(o, 1n)')
ov = lambda X, i: f'G.oven(t, Ws.multi_press(), True{{}}, B.permute(B.row_at(o, {i}n), D.sides_{X}()))'
raw = lambda f: f'raw({ov("a", 0)}, {ov("b", 1)}, {", ".join(f(k) for k in K)}, {FEED})'
flat = lambda k: f'B.four({WAYS[k]})'; perm = lambda k: f'B.four(B.permute(B.row_at(o, {k}n), {WAYS[k]}))'
COMP = [f'''  %Equal.sym(B.Four, {perm(k)}, {flat(k)}, Lu.sides_same(B.row_at(o, {k}n), {WAYS[k]}, {{==}})) :
    {{{raw(lambda q: flat(q) if K.index(q) < j else "_" if q == k else perm(q))} == {R0} : G.Plant}}''' for j, k in enumerate(K)]
trk = lambda sp, d, k: f'G.track({sp}, False{{}}, Game.{d}{{}}, B.pick4(w{k}, Game.{d}{{}}), places())'
def tiles(x, y): return f'''tile(G.Factory{{Ws.multi_press()}}, {x}n, {y}n, Game.East{{}}, []), tile(G.Factory{{Ws.multi_press()}}, {x+3}n, {y+1}n, Game.East{{}}, []), tile(G.Overflow{{}}, {x+2}n, {y+3}n, Game.East{{}}, []),
     tile(G.Node{{}}, {x+1}n, {y+3}n, Game.East{{}}, [Game.Link{{{x+1}n, {y+1}n}}, Game.Link{{{x+4}n, {y+2}n}}]), tile(G.Conveyor{{}}, {x}n, {y+3}n, Game.North{{}}, []), tile(G.Conveyor{{}}, {x+4}n, {y}n, Game.South{{}}, [])'''
JOB = 'G.Job{Ws.graphite_with_water(), p6x4(R.Rate{a, b}), t, B.Luck{o, u}}'
wr('MultiPairStart', f'''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenWetRecipes.bend as Ws
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./MultiPairOne.bend as D
import ./MultiPairRuns.bend as Ru
import ./MultiPairTick.bend as Tc
import ./Ports.bend as P
import ./PyraLine.bend as Li
import ./Rate.bend as R

# The 6x4 for two multi-presses as a design (without its liquid router, which is not
# in the item model), and that the official model of it, for every timing, luck and
# supply, is the machine of MultiPairRuns.bend. Written by explore/multi/gen_pair_close.py.

def tile(b: G.Block, x: Nat, y: Nat, d: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{{b, x, y, d, None{{}}, None{{}}, links}}

# Coal comes in over (2, 3) from the north; graphite leaves (0, 3) to the north and
# (4, 0) to the south.
def p6x4(+r0: R.Rate) -> G.Design:
  G.Design{{G.Layout{{6n, 4n, [{tiles(0, 0)}]}},
    [G.Inlet{{2n, 3n, Game.North{{}}, 1n, r0}}], [P.Outlet{{0n, 3n, Game.North{{}}}}, P.Outlet{{4n, 0n, Game.South{{}}}}], [Game.Link{{1n, 3n}}]}}

def places() -> +List<G.Tile>:
  [{tiles(4, 4)},
   tile(G.Titanium{{}}, 6n, 8n, Game.South{{}}, []), tile(G.Conveyor{{}}, 6n, 9n, Game.South{{}}, []), tile(G.Void{{}}, 4n, 8n, Game.North{{}}, []), tile(G.Void{{}}, 8n, 3n, Game.South{{}}, [])]

def raw(oven_a: G.Part, oven_b: G.Part, {", ".join(f"+w{k}: B.Four" for k in K)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[oven_a, oven_b, G.Gate{{B.Over{{}}, None{{}}, w2}}, G.Fixed{{}}, {trk(18790482, N, 4)}, {trk(18790482, S, 5)}, {trk(43003360, S, 6)}, {trk(18790482, S, 7)}, G.Sink{{0n}}, G.Sink{{0n}}], fs, 0n}}

def timed(t: M.Timing, +o: +List<B.Row>, +a: Nat, +b: Nat) -> {{{raw(flat)} == {R0} : G.Plant}}:
  match t:
    case M.Nominal{{}}:
      {{==}}
    case M.Float{{}}:
      {{==}}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +a: Nat, +b: Nat) -> {{G.compile({JOB}) == {R0} : G.Plant}}:
''' + '\n'.join(COMP) + f'''
  timed(t, o, a, b)

# A press's neighbours in the order of the luck.
def codes_of(l: B.Luck, +i: Nat) -> +List<Nat>:
  match l:
    case B.Luck{{o, u}}:
      B.row_at(o, i)

def belt() -> On.Bt:
  On.Bt{{Li.P0{{}}, M.one(), 0n}}

# The print at the start: nothing in it yet, a whole craft to do.
def fresh() -> Tc.Id:
  Tc.Id{{0n, 0, 0n, 0n, 0, 0n, belt(), belt(), belt(), 0n, [4n, 5n, 6n, 7n, 8n, 9n], 0n, 29n, 0n, 29n, 0n, 0n}}

def begin_eq(+t: M.Timing, l: B.Luck, +a: Nat, +b: Nat) ->
    {{G.init(G.Job{{Ws.graphite_with_water(), p6x4(R.Rate{{a, b}}), t, l}}) == G.Live{{{RUNS("codes_of(l, 0n)", "codes_of(l, 1n)")}, Tc.state_of(fresh(), 0n, False{{}})}} : G.Live}}:
  match l:
    case B.Luck{{+o, +u}}:
      %Equal.sym(G.Plant, G.compile({JOB}), {R0}, compiled(t, o, u, a, b)) :
        {{G.Live{{_, G.start(Ws.graphite_with_water(), G.site(p6x4(R.Rate{{a, b}})), B.Luck{{o, u}}, Bool.not(G.placed(p6x4(R.Rate{{a, b}}))) || G.dock_short(G.site(p6x4(R.Rate{{a, b}})), B.Luck{{o, u}}))}} == G.Live{{{R0}, Tc.state_of(fresh(), 0n, False{{}})}} : G.Live}}
      {{==}}
''')
# ---- Close
s = rd('MultiClose')
s = s[s.index('@def PL = '):]
one = s[s.index('# Fair can be used once'):s.index('# ---- The claim ----')]
s = s.replace(one, '').replace(', codes, 0n, r0)', ', na, nb, 0n, r0)').replace('+codes: +List<Nat>', '+na: +List<Nat>, +nb: +List<Nat>').replace('tm, codes,', 'tm, na, nb,').replace('True{}, codes,', 'True{}, na, nb,')
s = s.replace('St.codes_of(l)', 'St.codes_of(l, 0n), St.codes_of(l, 1n)').replace('Tk.state_of', 'Tc.state_of').replace('p3x4', 'p6x4').replace('M.Yes(Ro.pages(~Ro.ten, rs, rs))', 'Fe.Rises(rs)')
s = s.replace('R.Rate{4n, 0n}', 'R.Rate{22n, 2n}').replace('14n', '34n').replace('210', '510').replace('Nat.mul(130n', 'Nat.mul(360n').replace('130*', '360*').replace('14*X', '34*X').replace('+ 3*(15', '+ 6*(15').replace('(30*xu', '(60*xu').replace('Nat.mul(3n, Nat.mul(15n', 'Nat.mul(6n, Nat.mul(15n')
s = s.replace('U.Print{12n, 287n, St.p6x4(R.Rate{6n, 0n})}', 'U.Print{24n, 566n, St.p6x4(R.Rate{11n, 0n})}').replace('# The 3x4 without its conduit: 12 tiles, cost 287.', '# The 6x4 without its liquid router: 24 tiles, cost 566.')
# what is left at the start: 30 steps in each press
s = s.replace('Nat.mul(30n, D), Nat.add(Nat.mul(360n', 'Nat.add(Nat.mul(30n, D), Nat.mul(30n, D)), Nat.add(Nat.mul(360n').replace('Nat.mul(30n, Nat.mul(X, U)), Nat.add(Nat.mul(360n', 'Nat.add(Nat.mul(30n, Nat.mul(X, U)), Nat.mul(30n, Nat.mul(X, U))), Nat.add(Nat.mul(360n').replace('v + (60*xu +', 'v + ((30*xu + 30*xu) +')
s = s.replace('+hN: T.Le(N, D)', '+hN: T.Le(N, Nat.mul(2n, D))').replace('ew, gn, gp, okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, hN, {==}, {==}, {==}, r0, 0n,', 'ew, gn, gp, okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, nums(N, D, hN), r0, 0n,')
s = s.replace('0 + N <= 360*D ||| N <= D :: hN', '0 + N <= 360*D ||| N <= 2*D :: hN').replace(' quiet(tm, ', ' quiet(tm, ')
for f in ('cancel_by', 'cancel', 'sixty_is', 'sixty', 'out_of', 'sum_out', 'enough', 'one_settles', 'no_way', 'quiet_belt'): s = re.sub(rf'(?<![\w.]){f}\(', f'Mc.{f}(', s)
i = s.index('def Mc.no_way('); j = s.index('def held.gs('); s = s[:i] + s[j:]
s = s.replace('A.mul_le_mul_r(Nat.mul(15n, a), 1n+Mc.sixty(p), 1n+Mc.sixty(d), slack(a, p, le))', 'full(a, 1n+Mc.sixty(p), 1n+Mc.sixty(d), slack(a, p, le))')
s = s.replace('cancel(34n', 'cancel(14n')
wr('MultiPairClose', '''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./GenWetRecipes.bend as Ws
import ../Inventory.bend as I
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiClose.bend as Mc
import ./MultiDuoRounds.bend as Fe
import ./MultiOne.bend as On
import ./MultiPairRuns.bend as Ru
import ./MultiPairStart.bend as St
import ./MultiPairTick.bend as Tc
import ./MultiRows.bend as Ro
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# From the sum over ticks to the official claim (GenUp.AnyUp) for the 6x4 with two
# multi-presses; the two tables come in as arguments. As MultiClose.bend; written by
# explore/multi/gen_pair_close.py and fill.py.

# At most 22/3 a second keeps both presses busy at most 11/12 of the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{22n, 2n})) -> T.Le(Nat.mul(15n, a), Nat.mul(2n, 1n+Mc.sixty(p))):
  %Equal.sym(Nat, 1n+Mc.sixty(p), Nat.mul(60n, 1n+p), Mc.sixty_is(p)) : T.Le(Nat.mul(15n, a), Nat.mul(2n, _))
  +l = {(%A.mul_comm(a, 3n) : T.Le(_, Nat.mul(22n, 1n+p)); le) : T.Le(Nat.mul(3n, a), Nat.mul(22n, 1n+p))}
  @lin{{ 15*a <= 2*(60*(1+p)) ||| 3*a <= 22*(1+p) :: l }}

def full(+a: Nat, +X: Nat, +U: Nat, +h: T.Le(Nat.mul(15n, a), Nat.mul(2n, X))) -> T.Le(Nat.mul(Nat.mul(15n, a), U), Nat.mul(2n, Nat.mul(X, U))):
  %A.mul_assoc(2n, X, U) : T.Le(Nat.mul(Nat.mul(15n, a), U), _)
  A.mul_le_mul_r(Nat.mul(15n, a), Nat.mul(2n, X), U, h)

def nums(+N: Nat, +D: Nat, +hN: T.Le(N, Nat.mul(2n, D))) -> Tc.Nums(N, D, Nat.mul(10n, D), Nat.mul(15n, D), Nat.mul(360n, D)):
  (hN, (@lin{{ N <= 10 * D ||| N <= 2 * D :: hN }}, (@lin{{ 5 * N <= 10 * D ||| N <= 2 * D :: hN }}, (@lin{{ 15 * N <= 5 * (10 * D) ||| N <= 2 * D :: hN }}, (@lin{{ 360 * D + (N + 15 * N) <= 45 * (10 * D) + 0 ||| N <= 2 * D :: hN }},
    (@lin{{ 3 * (10 * D) <= 30 * D }}, (@lin{{ 30 * D <= 2 * (15 * D) }}, @lin{{ 22 * (10 * D) + (8 * (10 * D) + (60 * D + 0)) <= 360 * D }})))))))

def quiet(+tm: M.Timing, +na: +List<Nat>, +nb: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +N: Nat, +D: Nat, +V: Nat, +ew: Nat, +gn: Nat, +gp: Nat) -> Tc.Quiet(St.fresh(), tm, True{}, na, nb, 0n, rs, ro, N, D, Nat.mul(10n, D), V, Nat.mul(360n, D), ew, gn, gp, 0n):
  +o = {(0n, ((Ta.Ix{0n, 0n}, (iO, A.le_of_eq(Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, jO))), ({==}, ({==}, {==})))) : Ou.Out_b(St.belt(), ro, 0n, 0n)}
  (Mc.quiet_belt(rs, N, Nat.mul(10n, D), 0n, ew, Nat.add(Nat.mul(30n, D), Nat.mul(30n, D)), iI, jI), (({==}, {==}), ((o, o), (((Ck.wound_start(tm), {==}), (Ck.wound_start(tm), {==})), (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))), (A.zero_le(Nat.mul(360n, D)), A.zero_le(Nat.mul(5n, Nat.mul(10n, D)))))))))

'''.replace('import ./MultiOne.bend as On\n', 'import ./MultiOne.bend as On\nimport ./MultiOutlet.bend as Ou\n') + s.replace('quiet(tm, na, nb, rs, ro, okI, okN, iI, jI, okO, iO, jO,', 'quiet(tm, na, nb, rs, ro, iI, jI, iO, jO,'))
