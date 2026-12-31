#!/usr/bin/env python3
"""Writes model/MultiDuoOut.bend: what an offer of silicon does in the 6x4 with two crucibles."""
import os
H = os.path.dirname(os.path.abspath(__file__))
VAR = ['s0', 'c0', 'k0', 'y0', 'p0', 't0', 's1', 'c1', 'k1', 'y1', 'p1', 't1']; BL = ('o', 'q', 's', 'c', 'y')
TY = ', '.join(f'+{v}: ' + ('U32' if v[0] == 'p' else 'Nat') for v in VAR) + ', ' + ', '.join(f'+{n}b: Li.Pos, +{n}l: U32, +{n}n: Nat' for n in BL)
P0 = f'+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, {TY}, +z0: Nat, +z1: Nat, +z3: Nat'
nm = lambda p: ', '.join(x.split(':')[0].strip(' +') for x in p.split(', '))
A0 = nm(P0); P1 = '+done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +t: B.Tick'; A1 = nm(P1)
KT = lambda i: f'Cu.Kt{{s{i}, c{i}, k{i}, y{i}, p{i}, t{i}}}'
def bts(x=None):
    return ', '.join(f'On.Bt{{Li.push({n}b), {n}l, 0n}}' if n == x else f'On.Bt{{{n}b, {n}l, {n}n}}' for n in BL)
CE = f'D.cells({KT(0)}, {KT(1)}, {bts()}, z0, z1, z3)'; PT = 'D.parts(tm, late, na, nb)'
W = f'D.work({KT(0)}, {KT(1)}, {bts()}, z0, z1, z3, done, todo, sold)'
OF = 'G.only(2n, None{})'
o = ['''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiCruOut.bend as Co
import ./MultiDuoOne.bend as D
import ./MultiDuoTake.bend as Tk
import ./MultiOne.bend as On
import ./PyraLine.bend as Li
import ./PyraOut.bend as Ou

# The 6x4 for two silicon crucibles: a silicon that A offers goes onto the titanium belt O
# (6) if that takes it, one of B onto the armored belt Q (7), else nowhere, for every
# order of the crucible's neighbours. Written by explore/multi/gen_duo_out.py.

# A sorter asks the armored belt beside it, and gets no.
def no_side(b: Bool, +load: G.Load, +y: U32, +low: U32) -> {G.first_taken(B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(b && False{}, load, 2n, y, low)), Game.South{}, False{})), 2n, u => None{}) == None{} : Maybe<&2, Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}
''']
for X, me, to, d, v, codes, sides, ways in (('a', 0, 6, 'North', 'o', 'na', 'D.sides_a()', [1, 2, 4, 5, 6]), ('b', 1, 7, 'South', 'q', 'nb', 'D.sides_b()', [0, 2, 3, 5, 7])):
    F = f'B.plain({me}n)'; E = lambda c: f'{{Li.takes({v}b, {v}l) == {c} : Bool}}'
    BI = f'G.belt_in(U32.is_le(M.gap(), {v}l) && True{{}}, Li.load(2n, {v}b), 2n, 0, {v}l)'
    WANT = f'G.wants({PT}, {CE}, {F}, {OF}, B.Way{{{to}n, Game.{d}{{}}}})'
    W2 = f'D.work({KT(0)}, {KT(1)}, {bts(v)}, z0, z1, z3, done, M.wake(Nat.is_eq({v}n, 60n), {to}n, todo), sold)'
    HAND = f'G.hand(3n, {PT}, t, Some{{{to}n}}, List.get(&2, G.Part, {PT}, {to}n), List.get(&2, G.Cell, {CE}, {to}n), Game.{d}{{}}, {F}, 2n, {W})'
    CELL = f'G.Belt{{Li.load(2n, Li.push({v}b)), {v}l, 0n}}'
    SCAN = f'G.scan(B.permute({codes}, {sides}), turn, {PT}, {CE}, {F}, {OF})'
    o.append(f'''# ---- Crucible {X.upper()} ----

def says_{X}(c: Bool, {P0}, +e: {E("c")}) -> {{{WANT} == Co.one_or(c) : Maybe<&2, Nat>}}:
  match c:
    case True{{}}:
      %Equal.sym(Maybe<&2, G.Cell>, {BI}, Some{{{CELL}}}, Co.belt_open({v}b, {v}l, True{{}}, e)) : {{G.first_taken(G.taken(_), 2n, u => None{{}}) == Some{{2n}} : Maybe<&2, Nat>}}
      {{==}}
    case False{{}}:
      %Equal.sym(Maybe<&2, G.Cell>, {BI}, None{{}}, Co.belt_open({v}b, {v}l, False{{}}, e)) : {{G.first_taken(G.taken(_), 2n, u => None{{}}) == None{{}} : Maybe<&2, Nat>}}
      {{==}}

def lands_{X}({P0}, {P1}, +e: {E("True{}")}) -> {{{HAND} == {W2} : G.Work}}:
  %Equal.sym(Maybe<&2, G.Cell>, {BI}, Some{{{CELL}}}, Co.belt_open({v}b, {v}l, True{{}}, e)) : {{G.stored(_, Nat.is_eq({v}n, 60n), Some{{{to}n}}, {W}) == {W2} : G.Work}}
  {{==}}

def went_{X}(+x: Maybe<&2, G.Found>, {P0}, {P1}, +e: {E("True{}")}, f: Ou.Finds(x, {to}n, Game.{d}{{}}, 2n)) -> Co.Gone(True{{}}, {W2}, G.emit(x, {PT}, t, {F}, {W})):
  (+j, +h) = f
  %Equal.sym(Maybe<&2, G.Found>, x, Some{{G.Found{{j, {to}n, Game.{d}{{}}, 2n}}}}, h) : Co.Gone(True{{}}, {W2}, G.emit(_, {PT}, t, {F}, {W}))
  (1n+j, Equal.cong(G.Work, Maybe<&2, G.Sent>, v => Some{{G.Sent{{1n+j, 2n, v}}}}, {HAND}, {W2}, lands_{X}({A0}, {A1}, e)))
''')
    def every(g, yes):
        t = 'Unit{}'
        for w in reversed(ways):
            x = ('({==}, %s)' % g if yes else g) if w == to else 'no_side(U32.is_lt(M.side_gap(), ql), Li.load(2n, qb), M.middle(), ql)' if w == 3 else '{==}'
            t = f'({x}, {t})'
        return t
    s1 = lambda c: f'says_{X}({c}, {A0}, e)'
    o.append(f'''# WHAT AN OFFER DOES, for every order of the neighbours and wherever it starts to look (turn).
# c: whether the belt takes an item.
def offered_{X}(c: Bool, +turn: Nat, {P0}, {P1}, +e: {E("c")}) -> Co.Gone(c, {W2}, G.unload({PT}, t, {me}n, B.permute({codes}, {sides}), turn, {OF}, {W})):
  match c:
    case True{{}}:
      went_{X}({SCAN}, {A0}, {A1}, e, Ou.scan_finds({codes}, {sides}, turn, {PT}, {CE}, {F}, {OF}, {to}n, Game.{d}{{}}, 2n, {every(s1("True{}"), True)}, {{==}}))
    case False{{}}:
      %Equal.sym(Maybe<&2, G.Found>, {SCAN}, None{{}}, Co.scan_none({codes}, {sides}, turn, {PT}, {CE}, {F}, {OF}, Game.{d}{{}}, 2n, {every(s1("False{}"), False)}, {every(s1("False{}"), False)})) :
        {{G.emit(_, {PT}, t, {F}, {W}) == None{{}} : Maybe<&2, G.Sent>}}
      {{==}}
''')
open(f'{H}/../../model/MultiDuoOut.bend', 'w').write('\n'.join(o))
