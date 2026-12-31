#!/usr/bin/env python3
"""Writes model/MultiDuoSteps.bend: a visit of every block of the 6x4 with two crucibles but the crucibles."""
import os
H = os.path.dirname(os.path.abspath(__file__))
NM = {6: 'O', 7: 'Q', 8: 'S', 9: 'C', 10: 'Y'}; ITEM = {6: 2, 7: 2, 8: 0, 9: 1, 10: 3}; TO = {6: 14, 7: 15, 8: 5, 9: 2, 10: 3}; DIR = {6: 'North', 7: 'South', 8: 'South', 9: 'North', 10: 'North'}
SP = 'On.quick()'
def bs(k, x): return ', '.join(x if i == k else NM[i] for i in NM)
def od(k): return ', '.join(f'+{NM[i]}: On.Bt' for i in NM if i != k)
def oa(k): return ', '.join(NM[i] for i in NM if i != k)
P = '+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Cu.Kt, +b: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat'
Q = 'tm, late, na, nb, t, a, b, z0, z1, z3, done, rest, sold'; PT = 'D.parts(tm, late, na, nb)'
def work(bl, a='a', b='b', z='z0, z1, z3', ds='done', rest='rest', sold='sold'): return f'D.work({a}, {b}, {bl}, {z}, {ds}, {rest}, {sold})'
def vis(k, w): return f'visit(tm, late, na, nb, t, {k}n, {w})'
o = ['''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiCruSteps.bend as Sc
import ./MultiDuoOne.bend as D
import ./MultiDuoTake.bend as Tk
import ./MultiOne.bend as On
import ./MultiSteps.bend as Se
import ./PyraLine.bend as Li
import ./Timing.bend as T

# What a visit of the update loop does to each block of the 6x4 for two crucibles
# but the crucibles (MultiDuoOne.bend). Written by explore/multi/gen_duo_steps.py.

def visit(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, D.parts(tm, late, na, nb), i), D.parts(tm, late, na, nb), t, i, w)

# ---- The gates, the sorter, the node and the sinks ----
''']
ALL = ', '.join(f'+{x}: On.Bt' for x in NM.values()); AL = ', '.join(NM.values())
for i in (2, 3, 4, 5, 14, 15):
    o.append(f'def still_{i}({P}, {ALL}) -> {{{vis(i, work(AL))} == {work(AL, ds=f"{i}n <> done")} : G.Work}}:\n  {{==}}\n')
o.append('# ---- Belts ----\n')
X_ = 'On.Bt{h, low, nap}'
for k in NM:
    I, X = ITEM[k], bs(k, X_); LN = f'D.lane({k}n, {TO[k]}n, Game.{DIR[k]}{{}})'
    R = f'G.roll(Li.load({I}n, h), nap, {SP}, M.one(), {PT}, t, {LN}, {work(X)})'
    M2 = f'G.Moved{{Li.cell_of({I}n, v), {work(X, "a2", "b2", sold="sold2")}}}'
    END = work(bs(k, 'Se.bt(v)'), 'a2', 'b2', ds=f'{k}n <> done', sold='sold2')
    o.append(f'''def rolls_{k}({P}, {od(k)}, +h: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +a2: Cu.Kt, +b2: Cu.Kt, +sold2: Nat, +g: {{{R} == {M2} : G.Moved}}) ->
    {{{vis(k, work(X))} == {END} : G.Work}}:
  %Equal.sym(G.Moved, {R}, {M2}, g) : {{G.settle({k}n, _) == {END} : G.Work}}
  Se.bt_rest({k}n, v, D.cells(a2, b2, {X}, z0, z1, z3), done, rest, sold2, {I}n)
''')
    E0, E1 = bs(k, 'On.Bt{Li.P0{}, low, nap}'), bs(k, 'On.Bt{Li.P0{}, M.one(), 1n+nap}')
    for nm, tf, d2, r2, law in (('idle', 'False', f'{k}n <> done', 'rest', 'quiet'), ('sleep', 'True', 'done', 'M.swap(rest)', 'gone')):
        o.append(f'''def {nm}_{k}({P}, {od(k)}, +low: U32, +nap: Nat, +h: {{Nat.is_lt(nap, 60n) == True{{}} : Bool}}, +g: {{Nat.is_eq(1n+nap, 60n) == {tf}{{}} : Bool}}) ->
    {{{vis(k, work(E0))} == {work(E1, ds=d2, rest=r2)} : G.Work}}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{{}}, h) : {{G.settle({k}n, G.Moved{{G.Belt{{G.Empty{{}}, M.one(), M.doze(_, nap)}}, {work(E0)}}}) == {work(E1, ds=d2, rest=r2)} : G.Work}}
  Se.{law}({k}n, G.Belt{{G.Empty{{}}, M.one(), 1n+nap}}, D.cells(a, b, {E0}, z0, z1, z3), done, rest, sold, g)
''')
o.append('# ---- The belts the supply stands on ----\n')
for i, z in ((11, 'z0'), (12, 'z1'), (13, 'z3')):
    zs = ', '.join(f'Se.tire({q})' if q == z else q for q in ('z0', 'z1', 'z3'))
    AR = f'({i}n, G.Belt{{G.Empty{{}}, M.one(), Se.tire({z})}}, D.cells(a, b, {AL}, z0, z1, z3), done, rest, sold, e)'
    o.append(f'''def supply_{i}(c: Bool, {P}, {ALL}, +e: {{Nat.is_eq(Se.tire({z}), 60n) == c : Bool}}) ->
    {{{vis(i, work(AL))} == {work(AL, z=zs, ds=f"Sc.after({i}n, c, done)", rest="Se.left_5(c, rest)")} : G.Work}}:
  match c:
    case True{{}}:
      Se.gone{AR}
    case False{{}}:
      Se.quiet{AR}
''')
o.append('# ---- The belts that bring sand, coal and pyratite ----\n')
SOME = '+n: M.Yes(Li.some(h))'; ATN = f'+g: M.No(Li.at_end(h, {SP}))'; ATY = f'+g: M.Yes(Li.at_end(h, {SP}))'; TWO = f'+two: M.No(U32.is_le(M.one(), Li.second(h, {SP})))'
FLD = {}
for i, n in enumerate(NM.values()): FLD[n] = f'On.Bt{{+h{i}, +l{i}, +n{i}}}'
for k in NM:
    I, X = ITEM[k], bs(k, X_); W = work(X); LN = f'D.lane({k}n, {TO[k]}n, Game.{DIR[k]}{{}})'; OF = f'Li.offer({I}n, {PT}, t, {LN}, {W})'
    STAY = work(bs(k, f'Se.bt(Li.stay(h, {SP}))'), ds=f'{k}n <> done')
    if k > 7:
        j = {8: 0, 9: 1, 10: 2}[k]; fi = 1 if k == 9 else 0; F, S = ('b', 'a') if fi else ('a', 'b')
        ad = lambda w, bl=X, **kw: work(bl, **{**{w: f'Sc.add_to({j}n, {w})'}, **kw})
        FA = 'as, ac, ak, ay, ap, at, bs, bc, bk, by, bp, bt'
        o.append(f'''def in_{k}(r1: Bool, r2: Bool, a: Cu.Kt, b: Cu.Kt, {", ".join(f"{x}: On.Bt" for x in NM.values())}, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat,
  +e1: {{Nat.is_lt(Sc.has({j}n, {F}), 30n) == r1 : Bool}}, +e2: {{Nat.is_lt(Sc.has({j}n, {S}), 30n) == r2 : Bool}}) -> {{Li.offer({I}n, {PT}, t, {LN}, {work(AL)}) == D.either(r1, r2, {ad(F, AL)}, {ad(S, AL)}) : Maybe<&2, G.Work>}}:
  match r1 r2 a b {" ".join(NM.values())}:
    case +r1 +r2 Cu.Kt{{+as, +ac, +ak, +ay, +ap, +at}} Cu.Kt{{+bs, +bc, +bk, +by, +bp, +bt}} {" ".join(FLD.values())}:
      Tk.offer_{k}(r1, r2, tm, late, na, nb, t, {FA}, {", ".join(f"h{i}, l{i}, n{i}" for i in range(5))}, z0, z1, z3, done, rest, sold, e1, e2)
''')
        IN = lambda r1, r2: f'in_{k}({r1}, {r2}, a, b, {X}, tm, late, na, nb, t, z0, z1, z3, done, rest, sold, e1, e2)'
        E1 = lambda v: f'+e1: {{Nat.is_lt(Sc.has({j}n, {F}), 30n) == {v} : Bool}}'; E2 = lambda v: f'+e2: {{Nat.is_lt(Sc.has({j}n, {S}), 30n) == {v} : Bool}}'
        PASS = f'Se.bt(Li.pass(h, {SP}))'
        for nm, w, r1, r2, ex in (('first', F, 'True{}', 'r2', '+r2: Bool, '), ('second', S, 'False{}', 'True{}', '')):
            up = lambda s: f'Sc.add_to({j}n, {s})' if s == w else s
            o.append(f'''def {nm}_{k}({ex}{P}, {od(k)}, +h: Li.Pos, +low: U32, +nap: Nat, {SOME}, {ATY}, {TWO}, {E1(r1)}, {E2(r2)}) ->
    {{{vis(k, W)} == {ad(w, bs(k, PASS), ds=f"{k}n <> done")} : G.Work}}:
  rolls_{k}({Q}, {oa(k)}, h, low, nap, Li.pass(h, {SP}), {up("a")}, {up("b")}, sold,
    Li.roll_pass(h, {I}n, nap, {SP}, {PT}, t, {LN}, {W}, {ad(w)}, n, two, g, {IN(r1, r2)}))
''')
        o.append(f'''def waits_{k}({P}, {od(k)}, +h: Li.Pos, +low: U32, +nap: Nat, {SOME}, {E1("False{}")}, {E2("False{}")}) ->
    {{{vis(k, W)} == {STAY} : G.Work}}:
  rolls_{k}({Q}, {oa(k)}, h, low, nap, Li.stay(h, {SP}), a, b, sold,
    Li.roll_stay(h, {I}n, nap, {SP}, {PT}, t, {LN}, {W}, n, Se.or_true(Bool.not(Li.at_end(h, {SP})), Bool.not(Li.is_given({OF})),
      (%Equal.sym(Maybe<&2, G.Work>, {OF}, None{{}}, {IN("False{}", "False{}")}) : M.Yes(Bool.not(Li.is_given(_)))
        {{==}}))))
''')
    else:
        o.append(f'''def goes_{k}({P}, {od(k)}, +h: Li.Pos, +low: U32, +nap: Nat, {SOME}, {ATY}, {TWO}) ->
    {{{vis(k, W)} == {work(bs(k, f"Se.bt(Li.pass(h, {SP}))"), ds=f"{k}n <> done", sold="1n+sold")} : G.Work}}:
  rolls_{k}({Q}, {oa(k)}, h, low, nap, Li.pass(h, {SP}), a, b, 1n+sold,
    Li.roll_pass(h, {I}n, nap, {SP}, {PT}, t, {LN}, {W}, {work(X, sold="1n+sold")}, n, two, g, {{==}}))
''')
    o.append(f'''def stays_{k}({P}, {od(k)}, +h: Li.Pos, +low: U32, +nap: Nat, {SOME}, {ATN}) ->
    {{{vis(k, W)} == {STAY} : G.Work}}:
  rolls_{k}({Q}, {oa(k)}, h, low, nap, Li.stay(h, {SP}), a, b, sold,
    Li.roll_stay(h, {I}n, nap, {SP}, {PT}, t, {LN}, {W}, n, Se.true_or(Li.at_end(h, {SP}), Bool.not(Li.is_given({OF})), g)))
''')
open(f'{H}/../../model/MultiDuoSteps.bend', 'w').write('\n'.join(o))
