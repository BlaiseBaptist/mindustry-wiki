#!/usr/bin/env python3
"""Writes src/MultiCruSteps.bend: a visit of every block of the 3x4 with one crucible but the crucible."""
import os
H = os.path.dirname(os.path.abspath(__file__))
NM = {4: 'S', 5: 'C', 6: 'Y', 7: 'O'}; ITEM = {4: 0, 5: 1, 6: 3, 7: 2}
SP = {4: 'On.quick()', 5: 'On.quick()', 6: 'On.quick()', 7: 'On.slow()'}
def bs(k, x): return ', '.join(x if i == k else NM[i] for i in NM)
def od(k): return ', '.join(f'+{NM[i]}: On.Bt' for i in NM if i != k)
def oa(k): return ', '.join(NM[i] for i in NM if i != k)
o = ['''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruOne.bend as Cu
import ./MultiCruOut.bend as Co
import ./MultiOne.bend as On
import ./MultiSteps.bend as Se
import ./PressClock.bend as Ck
import ./PyraLine.bend as Li
import ./Timing.bend as T

# What a visit of the update loop does to each block of the 3x4 for one crucible
# but the crucible itself (MultiCruOne.bend). Its craft clock is that of the
# graphite press: 90 ticks. Written by explore/multi/gen_cru_steps.py.

@def P = +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +m: Cu.Kt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat
@def Q = tm, late, codes, t, m, z0, z1, z3, done, rest, sold

def near(+codes: +List<Nat>) -> +List<B.Way>:
  B.permute(codes, Co.sides())

def parts(+tm: M.Timing, +late: Bool, +codes: +List<Nat>) -> +List<G.Part>:
  Cu.parts(late, Ck.gain(tm), Ck.full(tm), near(codes))

def visit(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts(tm, late, codes), i), parts(tm, late, codes), t, i, w)

# ---- The sorters, the node and the sink ----
''']
ALL = '+S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt'
for i in (1, 2, 3, 11):
    o.append(f'def still_{i}(@P, {ALL}) -> {{visit(tm, late, codes, t, {i}n, Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, O, z0, z1, z3, {i}n <> done, rest, sold) : G.Work}}:\n  {{==}}\n')
o.append('# ---- Belts ----\n')
for k in NM:
    to = {4: 3, 5: 1, 6: 3, 7: 11}[k]; d = 'South' if k in (4, 5) else 'West'
    I, sp, X = ITEM[k], SP[k], bs(k, 'On.Bt{b, low, nap}')
    R = f'G.roll(Li.load({I}n, b), nap, {sp}, M.one(), parts(tm, late, codes), t, lane{k}(), Cu.work(m, {X}, z0, z1, z3, done, rest, sold))'
    M2 = f'G.Moved{{Li.cell_of({I}n, v), Cu.work(m2, {X}, z0, z1, z3, done, rest, sold2)}}'
    V = f'visit(tm, late, codes, t, {k}n, Cu.work(m, {X}, z0, z1, z3, done, rest, sold))'
    o.append(f'''def lane{k}() -> B.Lane:
  B.Lane{{{k}n, Some{{{to}n}}, Game.{d}{{}}}}

def rolls_{k}(@P, {od(k)}, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, +m2: Cu.Kt, +sold2: Nat, +h: {{{R} == {M2} : G.Moved}}) ->
    {{{V} == Cu.work(m2, {bs(k, "Se.bt(v)")}, z0, z1, z3, {k}n <> done, rest, sold2) : G.Work}}:
  %Equal.sym(G.Moved, {R}, {M2}, h) : {{G.settle({k}n, _) == Cu.work(m2, {bs(k, "Se.bt(v)")}, z0, z1, z3, {k}n <> done, rest, sold2) : G.Work}}
  Se.bt_rest({k}n, v, Cu.cells(m2, {X}, z0, z1, z3), done, rest, sold2, {I}n)
''')
    E0, E1 = bs(k, 'On.Bt{Li.P0{}, low, nap}'), bs(k, 'On.Bt{Li.P0{}, M.one(), 1n+nap}')
    for nm, tf, d2, r2, law in (('idle', 'False', f'{k}n <> done', 'rest', 'quiet'), ('sleep', 'True', 'done', 'M.swap(rest)', 'gone')):
        o.append(f'''def {nm}_{k}(@P, {od(k)}, +low: U32, +nap: Nat, +h: {{Nat.is_lt(nap, 60n) == True{{}} : Bool}}, +g: {{Nat.is_eq(1n+nap, 60n) == {tf}{{}} : Bool}}) ->
    {{visit(tm, late, codes, t, {k}n, Cu.work(m, {E0}, z0, z1, z3, done, rest, sold)) == Cu.work(m, {E1}, z0, z1, z3, {d2}, {r2}, sold) : G.Work}}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{{}}, h) : {{G.settle({k}n, G.Moved{{G.Belt{{G.Empty{{}}, M.one(), M.doze(_, nap)}}, Cu.work(m, {E0}, z0, z1, z3, done, rest, sold)}}) == Cu.work(m, {E1}, z0, z1, z3, {d2}, {r2}, sold) : G.Work}}
  Se.{law}({k}n, G.Belt{{G.Empty{{}}, M.one(), 1n+nap}}, Cu.cells(m, {E0}, z0, z1, z3), done, rest, sold, g)
''')
o.append('''# ---- The belts the supply stands on ----

def after(+i: Nat, c: Bool, +done: +List<Nat>) -> +List<Nat>:
  match c:
    case True{}:
      done
    case False{}:
      Con{i, done}
''')
for i, z in ((8, 'z0'), (9, 'z1'), (10, 'z3')):
    zs = ', '.join(f'Se.tire({q})' if q == z else q for q in ('z0', 'z1', 'z3'))
    o.append(f'''def supply_{i}(c: Bool, @P, {ALL}, +e: {{Nat.is_eq(Se.tire({z}), 60n) == c : Bool}}) ->
    {{visit(tm, late, codes, t, {i}n, Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == Cu.work(m, S, C, Y, O, {zs}, after({i}n, c, done), Se.left_5(c, rest), sold) : G.Work}}:
  match c:
    case True{{}}:
      Se.gone({i}n, G.Belt{{G.Empty{{}}, M.one(), Se.tire({z})}}, Cu.cells(m, S, C, Y, O, z0, z1, z3), done, rest, sold, e)
    case False{{}}:
      Se.quiet({i}n, G.Belt{{G.Empty{{}}, M.one(), Se.tire({z})}}, Cu.cells(m, S, C, Y, O, z0, z1, z3), done, rest, sold, e)
''')
o.append('''# ---- The belts that bring sand, coal and pyratite ----

def add_to(k: Nat, m: Cu.Kt) -> Cu.Kt:
  match k m:
    case 0n Cu.Kt{s, c, k2, y, p, tn}:
      Cu.Kt{1n+s, c, k2, y, p, tn}
    case 1n Cu.Kt{s, c, k2, y, p, tn}:
      Cu.Kt{s, 1n+c, k2, y, p, tn}
    case 2n+j Cu.Kt{s, c, k2, y, p, tn}:
      Cu.Kt{s, c, k2, 1n+y, p, tn}

def has(k: Nat, m: Cu.Kt) -> Nat:
  match k m:
    case 0n Cu.Kt{s, c, k2, y, p, tn}:
      s
    case 1n Cu.Kt{s, c, k2, y, p, tn}:
      c
    case 2n+j Cu.Kt{s, c, k2, y, p, tn}:
      y
''')
for k, nm, j in ((4, 'sand', 0), (5, 'coal', 1), (6, 'pyra', 3)):
    I, X = ITEM[k], bs(k, 'On.Bt{b, low, nap}'); W = f'Cu.work(m, {X}, z0, z1, z3, done, rest, sold)'
    OF = f'Li.offer({I}n, parts(tm, late, codes), t, lane{k}(), {W})'
    o.append(f'''def in_{k}(room: Bool, m: Cu.Kt, S: On.Bt, C: On.Bt, Y: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {{Nat.is_lt(has({j}n, m), 30n) == room : Bool}}) ->
    {{Li.offer({I}n, parts(tm, late, codes), t, lane{k}(), Cu.work(m, S, C, Y, O, z0, z1, z3, done, rest, sold)) == On.gave(room, Cu.work(add_to({j}n, m), S, C, Y, O, z0, z1, z3, done, rest, sold)) : Maybe<&2, G.Work>}}:
  match m S C Y:
    case Cu.Kt{{+s, +c, +k, +y, +p, +tn}} On.Bt{{+Sb, +Sl, +Sn}} On.Bt{{+Cb, +Cl, +Cn}} On.Bt{{+Yb, +Yl, +Yn}}:
      Cu.in_{nm}(room, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, rest, sold, late, Ck.gain(tm), Ck.full(tm), near(codes), t, e)

def stays_{k}(@P, {od(k)}, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.No(Li.at_end(b, On.quick()))) ->
    {{visit(tm, late, codes, t, {k}n, {W}) == Cu.work(m, {bs(k, "Se.bt(Li.stay(b, On.quick()))")}, z0, z1, z3, {k}n <> done, rest, sold) : G.Work}}:
  rolls_{k}(@Q, {oa(k)}, b, low, nap, Li.stay(b, On.quick()), m, sold,
    Li.roll_stay(b, {I}n, nap, On.quick(), parts(tm, late, codes), t, lane{k}(), {W}, n, Se.true_or(Li.at_end(b, On.quick()), Bool.not(Li.is_given({OF})), h)))

def goes_{k}(@P, {od(k)}, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.Yes(Li.at_end(b, On.quick())), +two: M.No(U32.is_le(M.one(), Li.second(b, On.quick()))), +e: M.Yes(Nat.is_lt(has({j}n, m), 30n))) ->
    {{visit(tm, late, codes, t, {k}n, {W}) == Cu.work(add_to({j}n, m), {bs(k, "Se.bt(Li.pass(b, On.quick()))")}, z0, z1, z3, {k}n <> done, rest, sold) : G.Work}}:
  rolls_{k}(@Q, {oa(k)}, b, low, nap, Li.pass(b, On.quick()), add_to({j}n, m), sold,
    Li.roll_pass(b, {I}n, nap, On.quick(), parts(tm, late, codes), t, lane{k}(), {W}, Cu.work(add_to({j}n, m), {X}, z0, z1, z3, done, rest, sold), n, two, h,
      in_{k}(True{{}}, m, {bs(k, "On.Bt{b, low, nap}").rsplit(", O", 1)[0]}, tm, late, codes, t, O, z0, z1, z3, done, rest, sold, e)))

def waits_{k}(@P, {od(k)}, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +e: M.No(Nat.is_lt(has({j}n, m), 30n))) ->
    {{visit(tm, late, codes, t, {k}n, {W}) == Cu.work(m, {bs(k, "Se.bt(Li.stay(b, On.quick()))")}, z0, z1, z3, {k}n <> done, rest, sold) : G.Work}}:
  rolls_{k}(@Q, {oa(k)}, b, low, nap, Li.stay(b, On.quick()), m, sold,
    Li.roll_stay(b, {I}n, nap, On.quick(), parts(tm, late, codes), t, lane{k}(), {W}, n, Se.or_true(Bool.not(Li.at_end(b, On.quick())), Bool.not(Li.is_given({OF})),
      (%Equal.sym(Maybe<&2, G.Work>, {OF}, None{{}}, in_{k}(False{{}}, m, {bs(k, "On.Bt{b, low, nap}").rsplit(", O", 1)[0]}, tm, late, codes, t, O, z0, z1, z3, done, rest, sold, e)) : M.Yes(Bool.not(Li.is_given(_)))
        {{==}}))))
''')
k, W = 7, 'Cu.work(m, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, done, rest, sold)'
o.append(f'''# ---- The belt that takes the silicon: whatever comes to its end is out ----

def stays_7(@P, {od(7)}, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.No(Li.at_end(b, On.slow()))) ->
    {{visit(tm, late, codes, t, 7n, {W}) == Cu.work(m, S, C, Y, Se.bt(Li.stay(b, On.slow())), z0, z1, z3, 7n <> done, rest, sold) : G.Work}}:
  rolls_7(@Q, S, C, Y, b, low, nap, Li.stay(b, On.slow()), m, sold,
    Li.roll_stay(b, 2n, nap, On.slow(), parts(tm, late, codes), t, lane7(), {W}, n, Se.true_or(Li.at_end(b, On.slow()), Bool.not(Li.is_given(Li.offer(2n, parts(tm, late, codes), t, lane7(), {W}))), h)))

def goes_7(@P, {od(7)}, +b: Li.Pos, +low: U32, +nap: Nat, +n: M.Yes(Li.some(b)), +h: M.Yes(Li.at_end(b, On.slow())), +two: M.No(U32.is_le(M.one(), Li.second(b, On.slow())))) ->
    {{visit(tm, late, codes, t, 7n, {W}) == Cu.work(m, S, C, Y, Se.bt(Li.pass(b, On.slow())), z0, z1, z3, 7n <> done, rest, 1n+sold) : G.Work}}:
  rolls_7(@Q, S, C, Y, b, low, nap, Li.pass(b, On.slow()), m, 1n+sold,
    Li.roll_pass(b, 2n, nap, On.slow(), parts(tm, late, codes), t, lane7(), {W}, Cu.work(m, S, C, Y, On.Bt{{b, low, nap}}, z0, z1, z3, done, rest, 1n+sold), n, two, h, {{==}}))
''')
open(f'{H}/src/MultiCruSteps.bend', 'w').write('\n'.join(o))
