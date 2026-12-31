#!/usr/bin/env python3
"""Writes model/MultiDuoOne.bend and MultiDuoTake.bend: the 6x4 with two crucibles in short form, and what the crucibles take."""
import os
H = os.path.dirname(os.path.abspath(__file__)); M = f'{H}/../../model'
one = '''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiOne.bend as On
import ./PressClock.bend as Ck
import ./PyraLine.bend as Li

# The 6x4 for two silicon crucibles (tests/fixtures/banks/multi/crucible-k2-6x4-proof.json)
# on the tick model of GenBlocks.bend, in short form. Written by explore/multi/gen_duo_one.py.
#
#     O N U B B B      A, B  crucibles (blocks 0 and 1)
#     A A A B B B      G  overflow gate (2): coal from the south, pyratite from L
#     A A A B B B      L  sorter for coal (3): pyratite from the south
#     A A A G L Q      N  node (4).   U  overflow gate (5): sand from the north
#                      O  titanium belt north (6): A's silicon.   Q  armored belt south (7): B's
#
# Blocks 8 to 10 are the titanium belts outside that bring sand, coal and pyratite,
# 11 to 13 the belts the supply stands on, 14 and 15 the sinks behind O and Q.
# Sand and pyratite go to A while it takes them, else to B; coal to B first.
# Items: 0 sand, 1 coal, 2 silicon, 3 pyratite.

def cells(a: Cu.Kt, b: Cu.Kt, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, z0: Nat, z1: Nat, z3: Nat) -> +List<G.Cell>:
  [Cu.pot(a), Cu.pot(b), G.Flips{False{}, False{}, False{}, False{}}, G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, G.Flips{False{}, False{}, False{}, False{}}, On.belt(2n, O), On.belt(2n, Q),
   On.belt(0n, S), On.belt(1n, C), On.belt(3n, Y), Cu.bare(z0), Cu.bare(z1), Cu.bare(z3), G.Still{}, G.Still{}]

def work(a: Cu.Kt, b: Cu.Kt, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, z0: Nat, z1: Nat, z3: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(a, b, O, Q, S, C, Y, z0, z1, z3), done, todo, sold, False{}, False{}}

def sides_a() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.North{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{3n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.South{}}]

def round2() -> B.Four:
  On.four(Some{3n}, Some{1n}, Some{0n}, Some{9n})

def round3() -> B.Four:
  On.four(Some{7n}, Some{1n}, Some{2n}, Some{10n})

def round5() -> B.Four:
  On.four(Some{1n}, Some{8n}, Some{4n}, Some{0n})

# late: whether power comes with the second tick only. ca, cb: the crucibles' neighbour orders.
def parts(tm: M.Timing, +late: Bool, ca: +List<Nat>, cb: +List<Nat>) -> +List<G.Part>:
  +tm = tm
  [G.Oven{True{}, late, Ck.gain(tm), Ck.full(tm), B.permute(ca, sides_a())}, G.Oven{True{}, late, Ck.gain(tm), Ck.full(tm), B.permute(cb, sides_b())},
   G.Gate{B.Over{}, None{}, round2()}, G.Gate{B.Sort{}, Some{1n}, round3()}, G.Fixed{}, G.Gate{B.Over{}, None{}, round5()},
   G.Track{On.quick(), False{}, Game.North{}, Some{14n}, False{}}, G.Track{On.quick(), True{}, Game.South{}, Some{15n}, False{}},
   G.Track{On.quick(), False{}, Game.South{}, Some{5n}, False{}}, G.Track{On.quick(), False{}, Game.North{}, Some{2n}, False{}}, G.Track{On.quick(), False{}, Game.North{}, Some{3n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{8n}, True{}}, G.Track{On.slow(), False{}, Game.North{}, Some{9n}, True{}}, G.Track{On.slow(), False{}, Game.North{}, Some{10n}, True{}}, G.Sink{2n}, G.Sink{2n}]

# A belt's place in the line: the block it brings its items to.
def lane(i: Nat, to: Nat, d: Game.Rot) -> B.Lane:
  B.Lane{i, Some{to}, d}

def any(one: Bool, two: Bool) -> Bool:
  match one:
    case True{}:
      True{}
    case False{}:
      two

# The first one if it has room, else the second.
def either(one: Bool, two: Bool, v: G.Work, w: G.Work) -> Maybe<&2, G.Work>:
  match one two:
    case True{} two:
      Some{v}
    case False{} True{}:
      Some{w}
    case False{} False{}:
      None{}
'''
open(f'{M}/MultiDuoOne.bend', 'w').write(one)

def bt(n): return f'On.Bt{{{n}b, {n}l, {n}n}}'
BTS = ', '.join(bt(n) for n in ('o', 'q', 's', 'c', 'y'))
VAR = ['s0', 'c0', 'k0', 'y0', 'p0', 't0', 's1', 'c1', 'k1', 'y1', 'p1', 't1']
TY = ', '.join(f'+{v}: ' + ('U32' if v[0] == 'p' else 'Nat') for v in VAR) + ', ' + ', '.join(f'+{n}b: Li.Pos, +{n}l: U32, +{n}n: Nat' for n in ('o', 'q', 's', 'c', 'y'))
P = f'+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, {TY}, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat'
A = ', '.join(x.split(':')[0].strip(' +') for x in P.split(', '))
def cs(i, up=None): return ', '.join(f'1n+{x}{i}' if x == up else f'{x}{i}' for x in 'scky')
def kt(i, up=None):
    v = cs(i, up).split(', '); return f'Cu.Kt{{{", ".join(v)}, p{i}, t{i}}}'
def craft(i, up=None): return f'G.Craft{{Rs.silicon_crucible(), [{cs(i, up)}], p{i}, t{i}}}'
def w(a, b): return f'D.work({a}, {b}, {BTS}, z0, z1, z3, done, todo, sold)'
W = w(kt(0), kt(1)); PT = 'D.parts(tm, late, na, nb)'; FL = 'On.flat()'; NO = 'B.Go{%s, None{}}'
o = [f"""import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiDuoOne.bend as D
import ./MultiOne.bend as On
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li

# What the crucibles of the 6x4 of MultiDuoOne.bend take of what the three belts offer:
# the first one if it has less than 30 of the item, else the second, else none does.
# Written by explore/multi/gen_duo_one.py.

def room(b: Bool, +c: G.Cell) -> {{G.taken(G.guard(b, c)) == b : Bool}}:
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

# PyraGate.pass with n gates to come.
def through(+n: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +kind: B.Valve, +near: B.Four, +sides: B.Sides, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +pk: B.Pick) -> G.Work:
  +v = {{G.flip(Some{{me}}, pk, sides, w) : G.Work}}
  G.hand(n, parts, t, B.target(near, pk), G.part_at(parts, B.target(near, pk)), G.cell_at(G.cells_of(v), B.target(near, pk)), B.heading(pk, dir), B.onward(Some{{me}}, kind, f), item, v)

# The armored belt takes nothing from a sorter beside it.
def dead(b: Bool, +load: G.Load, +i: Nat, +y: U32, +low: U32) -> {{G.taken(G.belt_in(b && False{{}}, load, i, y, low)) == False{{}} : Bool}}:
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}
"""]
def g(i): return f'Game.{i}{{}}'
# belt, item letter and number, gate, its kind and set and round, heading, the crucible first asked and by which side
def acc(me, f, it, d): K, R = {2: ('B.Over{}', 'D.round2()'), 3: ('B.Sort{}', 'D.round3()'), 5: ('B.Over{}', 'D.round5()')}[me]; return f'Ga.acc({PT}, {W}, {me}n, {K}, {R}, {f}, {it}n, {g(d)})'
for k, v, it, first, to, d in ((8, 's', 0, 0, 5, 'South'), (9, 'c', 1, 1, 2, 'North'), (10, 'y', 3, 0, 3, 'North')):
    sec = 1 - first; x, z = f'{v}{first}', f'{v}{sec}'; f = f'Cu.from({k}n)'
    K, S, R = {2: ('B.Over{}', 'None{}', 'D.round2()'), 3: ('B.Sort{}', 'Some{1n}', 'D.round3()'), 5: ('B.Over{}', 'None{}', 'D.round5()')}[to]
    up = lambda i: w(kt(0, v if i == 0 else None), kt(1, v if i == 1 else None))
    LT = lambda q: f'Nat.is_lt({q}, 30n)'
    rm = lambda i: f'room({LT(v + str(i))}, {craft(i, v)})'
    tr = lambda q, r, e, pf, a: f'Equal.trans(Bool, {a}, {LT(q)}, {r}, {pf}, {e})'
    DEAD = lambda i: f'dead(U32.is_lt(M.side_gap(), ql), Li.load(2n, qb), {i}n, M.middle(), ql)'
    if k == 8: fr, ri, le = ('South', 'r1', rm(0)), ('West', 'False{}', '{==}'), ('East', 'r2', rm(1))
    elif k == 9: fr, ri, le = ('North', 'r1', rm(1)), ('East', 'False{}', f'Equal.cong(Bool, Bool, v => B.going(B.or_front(B.Stay{{}}, v, Game.East{{}})), G.taken(G.belt_in(U32.is_lt(M.side_gap(), ql) && False{{}}, Li.load(2n, qb), 1n, M.middle(), ql)), False{{}}, {DEAD(1)})'), ('West', 'r2', rm(0))
    else: fr, ri, le = None, ('East', 'False{}', DEAD(3)), ('West', 'D.any(r1, r2)', f'by_two(r1, r2, @A, e1, e2)')
    if k == 10:
        F2 = 'B.onward(Some{3n}, B.Sort{}, Cu.from(10n))'
        a2 = lambda q: acc(2, F2, 3, q)
        o.append(f"""# The second gate: pyratite from the sorter to A, else to B.
def by_two(r1: Bool, r2: Bool, {P}, +e1: {{{LT(x)} == r1 : Bool}}, +e2: {{{LT(z)} == r2 : Bool}}) -> {{{acc(3, f, 3, 'West')} == D.any(r1, r2) : Bool}}:
  +r1 = r1
  +r2 = r2
  %Equal.sym(Bool, {a2('West')}, r1, {tr(x, 'r1', 'e1', rm(0), a2('West'))}) : {{B.going(B.plan(B.Over{{}}, False{{}}, Game.West{{}}, _, {a2('North')}, False{{}}, {FL})) == D.any(r1, r2) : Bool}}
  %Equal.sym(Bool, {a2('North')}, r2, {tr(z, 'r2', 'e2', rm(1), a2('North'))}) : {{B.going(B.plan(B.Over{{}}, False{{}}, Game.West{{}}, r1, _, False{{}}, {FL})) == D.any(r1, r2) : Bool}}
  over_any(r1, r2)

def over_any(r1: Bool, r2: Bool) -> {{B.going(B.plan(B.Over{{}}, False{{}}, Game.West{{}}, r1, r2, False{{}}, {FL})) == D.any(r1, r2) : Bool}}:
  match r1 r2:
    case True{{}} r2:
      {{==}}
    case False{{}} True{{}}:
      {{==}}
    case False{{}} False{{}}:
      {{==}}
""")
        o[-1] = '\n\n'.join(reversed(o[-1].split('\n\n'))) if False else o[-1]
    aF = acc(to, f, it, {'South': 'South', 'North': 'North'}[d]); aR, aL = acc(to, f, it, ri[0]), acc(to, f, it, le[0])
    pf = lambda ln: ln.replace('@A', A)
    vF = 'r1' if fr else aF
    PL = lambda q, r, l: f'B.plan({K}, False{{}}, {g(d)}, {q}, {r}, {l}, {FL})'
    PIC = f'Ga.picked({PT}, {W}, {to}n, {K}, {S}, {R}, {FL}, {g(d)}, {f}, {it}n)'
    TOT = PL(vF, 'False{}', le[1])
    lines = ''
    if fr: lines += f"  %Equal.sym(Bool, {aF}, r1, {tr(x, 'r1', 'e1', fr[2], aF)}) : {{{PL('_', aR, aL)} == {TOT} : B.Pick}}\n"
    lines += f"  %Equal.sym(Bool, {aR}, False{{}}, {ri[2]}) : {{{PL(vF, '_', aL)} == {TOT} : B.Pick}}\n"
    lines += f"  %Equal.sym(Bool, {aL}, {le[1]}, " + (tr(z, 'r2', 'e2', le[2], aL) if k < 10 else pf(le[2])) + f") : {{{PL(vF, 'False{}', '_')} == {TOT} : B.Pick}}\n"
    o.append(f"""def pick_{k}(+r1: Bool, +r2: Bool, {P}, +e1: {{{LT(x)} == r1 : Bool}}, +e2: {{{LT(z)} == r2 : Bool}}) -> {{{PIC} == {TOT} : B.Pick}}:
{lines}  {{==}}
""")
    OF = f'Li.offer({it}n, {PT}, t, D.lane({k}n, {to}n, {g(d)}), {W})'
    def body(r1, r2, pk, who):
        PA = f'pick_{k}({r1}, {r2}, {A}, e1, e2)'
        res = {None: 'None{}'}.get(who, None) or f'Some{{{up(who)}}}'
        t = f"      %Equal.sym(Maybe<&2, G.Work>, {OF}, Ga.via({pk}, {PT}, t, {to}n, {K}, {R}, {FL}, {g(d)}, {f}, {it}n, {W}), Ga.gate_gives({FL}, {pk}, {PT}, t, {to}n, {K}, {S}, {R}, {g(d)}, {f}, {it}n, {W}, {PA}, {{==}}, {{==}}, {{==}})) : {{_ == {res} : Maybe<&2, G.Work>}}\n"
        if who is None: return t + '      {==}\n'
        q, e = (x, 'e1') if who == first else (z, 'e2')
        if k == 10:
            pk2 = f"B.Go{{{g('West' if who == first else 'North')}, None{{}}}}"
            t += f"      %Equal.sym(B.Pick, Ga.picked({PT}, {W}, 2n, B.Over{{}}, None{{}}, D.round2(), {FL}, Game.West{{}}, {F2}, 3n), {pk2}, second({r1}, {r2}, {A}, e1, e2)) : {{Some{{through(1n, {PT}, t, 2n, B.Over{{}}, D.round2(), {FL}, Game.West{{}}, {F2}, 3n, {W}, _)}} == {res} : Maybe<&2, G.Work>}}\n"
        return t + f"      %Equal.sym(Bool, {LT(q)}, True{{}}, {e}) : {{Some{{G.stored(G.guard(_, {craft(who, v)}), False{{}}, Some{{{who}n}}, {W})}} == {res} : Maybe<&2, G.Work>}}\n      {{==}}\n"
    if k == 10:
        TT = 'B.plan(B.Over{}, False{}, Game.West{}, r1, r2, False{}, On.flat())'
        o.append(f"""def second(+r1: Bool, +r2: Bool, {P}, +e1: {{{LT(x)} == r1 : Bool}}, +e2: {{{LT(z)} == r2 : Bool}}) -> {{Ga.picked({PT}, {W}, 2n, B.Over{{}}, None{{}}, D.round2(), {FL}, Game.West{{}}, {F2}, 3n) == {TT} : B.Pick}}:
  %Equal.sym(Bool, {a2('West')}, r1, {tr(x, 'r1', 'e1', rm(0), a2('West'))}) : {{B.plan(B.Over{{}}, False{{}}, Game.West{{}}, _, {a2('North')}, False{{}}, {FL}) == {TT} : B.Pick}}
  %Equal.sym(Bool, {a2('North')}, r2, {tr(z, 'r2', 'e2', rm(1), a2('North'))}) : {{B.plan(B.Over{{}}, False{{}}, Game.West{{}}, r1, _, False{{}}, {FL}) == {TT} : B.Pick}}
  {{==}}
""")
    p1 = NO % g(fr[0]) if fr else NO % g('West'); p2 = NO % g(le[0])
    o.append(f"""def offer_{k}(r1: Bool, r2: Bool, {P}, +e1: {{{LT(x)} == r1 : Bool}}, +e2: {{{LT(z)} == r2 : Bool}}) ->
    {{{OF} == D.either(r1, r2, {up(first)}, {up(sec)}) : Maybe<&2, G.Work>}}:
  match r1 r2:
    case True{{}} +r2:
{body('True{}', 'r2', p1, first)}    case False{{}} True{{}}:
{body('False{}', 'True{}', p2, sec)}    case False{{}} False{{}}:
{body('False{}', 'False{}', 'B.Stay{}', None)}""")
i = [j for j, x in enumerate(o) if 'def by_two' in x][0]; a, b = o[i].split('\ndef over_any'); o[i] = '\n'.join(['def over_any' + b, a])
open(f'{M}/MultiDuoTake.bend', 'w').write('\n'.join(o))
