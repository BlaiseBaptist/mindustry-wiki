#!/usr/bin/env python3
"""Writes model/MultiPairOne.bend, MultiPairTake.bend and MultiPairOut.bend: the 6x4 with two multi-presses in short form,
what the presses take of the coal, and how the graphite of a craft leaves."""
import os
D = os.path.dirname(os.path.abspath(__file__)) + '/../../model'
open(f'{D}/MultiPairOne.bend', 'w').write('''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiCruOne.bend as Cu
import ./MultiOne.bend as On
import ./PyraLine.bend as Li

# The 6x4 for two multi-presses (tests/model/two-presses.bend) on the tick model of
# GenBlocks.bend, in short form. Written by explore/multi/gen_pair_one.py.
#
#     O N U B B B      A, B  multi-presses (blocks 0 and 1)
#     A A A B B B      U  overflow gate (2): coal from the north
#     A A A B B B      N  node (3)
#     A A A w Q        O  conveyor north (4): A's graphite.   Q  conveyor south (5): B's
#                      w  liquid router, not in the item model
#
# Block 6 is the titanium belt outside that brings coal, 7 the belt the supply
# stands on, 8 and 9 the sinks behind O and Q. Coal goes to A while it has less
# than 20, else to B. Items: 0 graphite, 1 coal.

# Coal in the press, progress, where it looks first for a way out.
type Kt is Data:
  Kt{a: Nat, p: U32, tn: Nat}

def pot(x: Kt) -> G.Cell:
  match x:
    case Kt{a, p, tn}:
      G.Craft{Ws.multi_press(), [0n, a], p, tn}

def cells(a: Kt, b: Kt, O: On.Bt, Q: On.Bt, C: On.Bt, z: Nat) -> +List<G.Cell>:
  [pot(a), pot(b), G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, On.belt(0n, O), On.belt(0n, Q), On.belt(1n, C), Cu.bare(z), G.Still{}, G.Still{}]

def work(a: Kt, b: Kt, O: On.Bt, Q: On.Bt, C: On.Bt, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(a, b, O, Q, C, z), done, todo, sold, False{}, False{}}

def sides_a() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.North{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{5n, Game.South{}}]

def round2() -> B.Four:
  On.four(Some{1n}, Some{6n}, Some{3n}, Some{0n})

# late: whether power comes with the second tick only. ca, cb: the presses' neighbour orders.
def parts(tm: M.Timing, +late: Bool, ca: +List<Nat>, cb: +List<Nat>) -> +List<G.Part>:
  +tm = tm
  [G.Oven{True{}, late, Ck.gain(tm), Ck.full(tm), B.permute(ca, sides_a())}, G.Oven{True{}, late, Ck.gain(tm), Ck.full(tm), B.permute(cb, sides_b())}, G.Gate{B.Over{}, None{}, round2()}, G.Fixed{},
   G.Track{On.slow(), False{}, Game.North{}, Some{8n}, False{}}, G.Track{On.slow(), False{}, Game.South{}, Some{9n}, False{}}, G.Track{On.quick(), False{}, Game.South{}, Some{2n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{6n}, True{}}, G.Sink{0n}, G.Sink{0n}]
''')
VAR = ['a0', 'p0', 't0', 'a1', 'p1', 't1']; BL = ('o', 'q', 'c')
TY = ', '.join(f'+{v}: ' + ('U32' if v[0] == 'p' else 'Nat') for v in VAR) + ', ' + ', '.join(f'+{n}b: Li.Pos, +{n}l: U32, +{n}n: Nat' for n in BL) + ', +z: Nat'
P0 = f'+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, {TY}'; P1 = '+done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +t: B.Tick'
nm = lambda p: ', '.join(x.split(':')[0].strip(' +') for x in p.split(', '))
A0, A1 = nm(P0), nm(P1); P = P0 + ', ' + P1; A = A0 + ', ' + A1
def bts(x=None, push=1): return ', '.join(f'On.Bt{{{"Li.push(" * push}{n}b{")" * push}, {n}l, 0n}}' if n == x else f'On.Bt{{{n}b, {n}l, {n}n}}' for n in BL)
def kt(i, up=False): return f'D.Kt{{{"1n+" if up else ""}a{i}, p{i}, t{i}}}'
def w(a, b, *x, todo='todo'): return f'D.work({a}, {b}, {bts(*x)}, z, done, {todo}, sold)'
W = w(kt(0), kt(1)); PT = 'D.parts(tm, late, na, nb)'; CE = f'D.cells({kt(0)}, {kt(1)}, {bts()}, z)'
HEAD = '''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiDuoOne.bend as Du
import ./MultiDuoTake.bend as Tk
import ./MultiOne.bend as On
import ./MultiPairOne.bend as D
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
'''
F = 'Cu.from(6n)'; acc = lambda d: f'Ga.acc({PT}, {W}, 2n, B.Over{{}}, D.round2(), {F}, 1n, Game.{d}{{}})'
LT = lambda i: f'Nat.is_lt(a{i}, 20n)'; ER = lambda i, r: f'+e{i+1}: {{{LT(i)} == {r} : Bool}}'
rm = lambda i: f'Equal.trans(Bool, {acc(("South", "East")[i])}, {LT(i)}, r{i+1}, Tk.room({LT(i)}, G.Craft{{Ws.multi_press(), [0n, 1n+a{i}], p{i}, t{i}}}), e{i+1})'
PL = lambda a, b, c: f'B.plan(B.Over{{}}, False{{}}, Game.South{{}}, {a}, {b}, {c}, On.flat())'
PIC = f'Ga.picked({PT}, {W}, 2n, B.Over{{}}, None{{}}, D.round2(), On.flat(), Game.South{{}}, {F}, 1n)'
TOT = PL('r1', 'False{}', 'r2'); OF = f'Li.offer(1n, {PT}, t, Du.lane(6n, 2n, Game.South{{}}), {W})'
def body(r1, r2, pk, who):
    res = 'None{}' if who is None else f'Some{{{w(kt(0, who == 0), kt(1, who == 1))}}}'
    t = f'''      %Equal.sym(Maybe<&2, G.Work>, {OF}, Ga.via({pk}, {PT}, t, 2n, B.Over{{}}, D.round2(), On.flat(), Game.South{{}}, {F}, 1n, {W}), Ga.gate_gives(On.flat(), {pk}, {PT}, t, 2n, B.Over{{}}, None{{}}, D.round2(), Game.South{{}}, {F}, 1n, {W}, pick({r1}, {r2}, {A}, e1, e2), {{==}}, {{==}}, {{==}})) : {{_ == {res} : Maybe<&2, G.Work>}}
'''
    if who is not None: t += f'      %Equal.sym(Bool, {LT(who)}, True{{}}, e{who+1}) : {{Some{{G.stored(G.guard(_, G.Craft{{Ws.multi_press(), [0n, 1n+a{who}], p{who}, t{who}}}), False{{}}, Some{{{who}n}}, {W})}} == {res} : Maybe<&2, G.Work>}}\n'
    return t + '      {==}\n'
go = lambda d: f'B.Go{{Game.{d}{{}}, None{{}}}}'
open(f'{D}/MultiPairTake.bend', 'w').write(HEAD + f'''
# What the presses of the 6x4 of MultiPairOne.bend take of the coal the belt offers: A
# if it has less than 20, else B, else neither. Written by explore/multi/gen_pair_one.py.

def pick(+r1: Bool, +r2: Bool, {P}, {ER(0, 'r1')}, {ER(1, 'r2')}) -> {{{PIC} == {TOT} : B.Pick}}:
  %Equal.sym(Bool, {acc('South')}, r1, {rm(0)}) : {{{PL('_', acc('West'), acc('East'))} == {TOT} : B.Pick}}
  %Equal.sym(Bool, {acc('East')}, r2, {rm(1)}) : {{{PL('r1', 'False{}', '_')} == {TOT} : B.Pick}}
  {{==}}

def offer(r1: Bool, r2: Bool, {P}, {ER(0, 'r1')}, {ER(1, 'r2')}) ->
    {{{OF} == Du.either(r1, r2, {w(kt(0, True), kt(1))}, {w(kt(0), kt(1, True))}) : Maybe<&2, G.Work>}}:
  match r1 r2:
    case True{{}} +r2:
{body('True{}', 'r2', go('South'), 0)}    case False{{}} True{{}}:
{body('False{}', 'True{}', go('East'), 1)}    case False{{}} False{{}}:
{body('False{}', 'False{}', 'B.Stay{}', None)}''')
OF = 'G.only(0n, None{})'
o = [HEAD.replace('import ./MultiCruOne.bend as Cu\nimport ./MultiDuoOne.bend as Du\nimport ./MultiDuoTake.bend as Tk\n', '').replace('import ./PyraGate.bend as Ga\n', '').replace('as On\n', 'as On\nimport ./MultiOut.bend as Mo\n') + '''import ./PyraOut.bend as Ou

# The 6x4 for two multi-presses: when a craft of A ends, both graphite go onto the
# conveyor O (4) at once if that holds one at most and has room, those of B onto Q
# (5), for every order of the press's neighbours. Written by explore/multi/gen_pair_one.py.

def belt_open(+b: Li.Pos, +low: U32, +e: M.Yes(Li.takes(b, low))) -> {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Some{G.Belt{Li.load(0n, Li.push(b)), low, 0n}} : Maybe<&2, G.Cell>}:
  %e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(0n, b), 0n, 0, low) == Li.taken_or(_, G.Belt{Li.load(0n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}
  Li.enter(b, 0n, low)

# The press me holds c coal and no graphite, at progress r; w is the rest.
def Ends(+x: G.Moved, +c: Nat, +r: U32, +w: G.Work) -> Data:
  Mo.Ends(x, c, r, w)

def twice(+me: Nat, +ps: +List<G.Part>, +ws: +List<B.Way>, +t: B.Tick, +c: Nat, +r: U32, +x: G.Moved, +w1: G.Work, +w2: G.Work, one: Ends(G.offload_one(ps, t, me, ws, x), c, r, w1),
  two: @+j:Nat -> Ends(G.offload_one(ps, t, me, ws, G.Moved{G.Craft{Ws.multi_press(), [0n, c], r, j}, w1}), c, r, w2)) -> Ends(G.offload(2n, ps, t, me, ws, x), c, r, w2):
  (+j, +e) = one
  %Equal.sym(G.Moved, G.offload_one(ps, t, me, ws, x), G.Moved{G.Craft{Ws.multi_press(), [0n, c], r, j}, w1}, e) : Ends(G.offload_one(ps, t, me, ws, _), c, r, w2)
  two(j)

def and(a: Bool, b: Bool, h: M.Yes(a), +g: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      g
    case False{}:
      Empty.absurd(M.Yes(False{} && b), M.clash(h))
''']
for X, me, to, d, v, codes, sides, ways in (('a', 0, 4, 'North', 'o', 'na', 'D.sides_a()', [1, 2, 3, 4]), ('b', 1, 5, 'South', 'q', 'nb', 'D.sides_b()', [0, 2, 5])):
    FR = f'B.plain({me}n)'; E = f'M.Yes(Li.takes({v}b, {v}l))'
    BI = f'G.belt_in(U32.is_le(M.gap(), {v}l) && True{{}}, Li.load(0n, {v}b), 0n, 0, {v}l)'
    WANT = f'G.wants({PT}, {CE}, {FR}, {OF}, B.Way{{{to}n, Game.{d}{{}}}})'
    WK = f'M.wake(Nat.is_eq({v}n, 60n), {to}n, todo)'; W2 = w(kt(0), kt(1), v, todo=WK); W3 = w(kt(0), kt(1), v, 2, todo=WK)
    HAND = f'G.hand(3n, {PT}, t, Some{{{to}n}}, List.get(&2, G.Part, {PT}, {to}n), List.get(&2, G.Cell, {CE}, {to}n), Game.{d}{{}}, {FR}, 0n, {W})'
    CELL = f'G.Belt{{Li.load(0n, Li.push({v}b)), {v}l, 0n}}'
    SCAN = f'G.scan(B.permute({codes}, {sides}), turn, {PT}, {CE}, {FR}, {OF})'
    ev = 'Unit{}'
    for y in reversed(ways): ev = f'(({{==}}, says_{X}({A0}, e)), {ev})' if y == to else f'({{==}}, {ev})'
    MV = lambda j, x: f'G.Moved{{G.Craft{{Ws.multi_press(), [0n, c], r, {j}}}, {x}}}'
    A2 = A.replace(f'{v}b, {v}l, {v}n', f'Li.push({v}b), {v}l, 0n').replace('done, todo', f'done, {WK}')
    one = lambda j, x, y, a, e: f'Mo.goes(c, r, {j}, G.unload({PT}, t, {me}n, B.permute({codes}, {sides}), {j}, {OF}, {x}), {x}, {y}, one_{X}({j}, {a}, {e}))'
    o.append(f'''# ---- Press {X.upper()} ----

def says_{X}({P0}, +e: {E}) -> {{{WANT} == Some{{0n}} : Maybe<&2, Nat>}}:
  %Equal.sym(Maybe<&2, G.Cell>, {BI}, Some{{{CELL}}}, belt_open({v}b, {v}l, e)) : {{G.first_taken(G.taken(_), 0n, u => None{{}}) == Some{{0n}} : Maybe<&2, Nat>}}
  {{==}}

def lands_{X}({P}, +e: {E}) -> {{{HAND} == {W2} : G.Work}}:
  %Equal.sym(Maybe<&2, G.Cell>, {BI}, Some{{{CELL}}}, belt_open({v}b, {v}l, e)) : {{G.stored(_, Nat.is_eq({v}n, 60n), Some{{{to}n}}, {W}) == {W2} : G.Work}}
  {{==}}

def went_{X}(+x: Maybe<&2, G.Found>, {P}, +e: {E}, f: Ou.Finds(x, {to}n, Game.{d}{{}}, 0n)) -> Mo.Went(G.emit(x, {PT}, t, {FR}, {W}), {W2}):
  (+j, +h) = f
  %Equal.sym(Maybe<&2, G.Found>, x, Some{{G.Found{{j, {to}n, Game.{d}{{}}, 0n}}}}, h) : Mo.Went(G.emit(_, {PT}, t, {FR}, {W}), {W2})
  (1n+j, Equal.cong(G.Work, Maybe<&2, G.Sent>, v => Some{{G.Sent{{1n+j, 0n, v}}}}, {HAND}, {W2}, lands_{X}({A}, e)))

def one_{X}(+turn: Nat, {P}, +e: {E}) -> Mo.Went(G.unload({PT}, t, {me}n, B.permute({codes}, {sides}), turn, {OF}, {W}), {W2}):
  went_{X}({SCAN}, {A}, e, Ou.scan_finds({codes}, {sides}, turn, {PT}, {CE}, {FR}, {OF}, {to}n, Game.{d}{{}}, 0n, {ev}, {{==}}))

# WHEN A CRAFT ENDS both graphite leave at once. c, r: the press's coal and progress after it.
def two_{X}(+turn: Nat, +c: Nat, +r: U32, {P}, +h: M.Yes(Nat.is_lt(Li.count({v}b), 2n)), +e: M.Yes(U32.is_le(M.gap(), {v}l))) ->
    Ends(G.offload(2n, {PT}, t, {me}n, B.permute({codes}, {sides}), {MV('turn', W)}), c, r, {W3}):
  twice({me}n, {PT}, B.permute({codes}, {sides}), t, c, r, {MV('turn', W)}, {W2}, {W3},
    {one('turn', W, W2, A, f"and(Nat.is_lt(Li.count({v}b), 3n), U32.is_le(M.gap(), {v}l), Mo.first({v}b, h), e)")},
    j => {one('j', W2, W3, A2, f"and(Nat.is_lt(Li.count(Li.push({v}b)), 3n), U32.is_le(M.gap(), {v}l), Mo.second({v}b, h), e)")})
''')
open(f'{D}/MultiPairOut.bend', 'w').write('\n'.join(o))
