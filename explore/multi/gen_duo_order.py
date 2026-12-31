#!/usr/bin/env python3
"""Writes src/MultiDuoOrder.bend: what the order of the 6x4 with two crucibles says about its five belts (6 to 10)."""
import os
H = os.path.dirname(os.path.abspath(__file__)); B = [6, 7, 8, 9, 10]; ROOM = '10n'
N = [f'n{i}' for i in B]; P = [f'm{i}' for i in B]; L5 = 'abcde'
dec = lambda n: ', '.join(f'+{x}: Nat' for x in n); arg = ', '.join
def total(xs): return xs[0] if len(xs) == 1 else f'Nat.add({xs[0]}, {total(xs[1:])})'
def lt(xs): return xs[0] if len(xs) == 1 else f'{xs[0]} + ({lt(xs[1:])})'
sl = lambda n: total([f'Or.slept({x})' for x in n])
MS = [f'Tu.Of{{{i}n}}' for i in B] + ['Tu.Of{0n}', 'Tu.Of{1n}', 'Tu.Past{16n}']; K = len(MS)
vals = lambda n: [f'Or.awake({x})' for x in n] + ['0n', '0n', '0n']
def pair(xs): return xs[0] if len(xs) == 1 else f'({xs[0]}, {pair(xs[1:])})'
def both(xs): return xs[0] if len(xs) == 1 else f'M.Both({xs[0]}, {both(xs[1:])})'
SPLIT = ''.join(f'  (+c{i}, r{i}) = {"h" if not i else f"r{i-1}"}\n' for i in range(K)); RL = f'r{K-1}'
OD = lambda ds, todo, n: f'Ord({ds}, {todo}, {arg(n)})'; L = '+ds: +List<Nat>, +rest: +List<Nat>'
o = ['''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./MultiCruOrder.bend as Co
import ./MultiLoop.bend as Lo
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# What is in the order of the 6x4 with two crucibles (MultiDuoOne.bend): each belt
# once if it is awake, the crucibles not again, nothing out of range, room for all.
# ds: visited in this tick; todo: still to come; n6 to n10: idle visits of the belts.
# Written by explore/multi/gen_duo_order.py.
''', f'def Ord(+ds: +List<Nat>, +todo: +List<Nat>, {dec(N)}) -> Data:\n  ' + both([f'Or.Cnt({m}, ds, todo, {v})' for m, v in zip(MS, vals(N))] + [f'Or.Room(ds, todo, {sl(N)}, {ROOM})']) + '\n',
 f'def ord_go(+i: Nat, {L}, {dec(N)}, h: {OD("ds", "Con{i, rest}", N)}) -> {OD("Con{i, ds}", "rest", N)}:\n{SPLIT}  ' + pair([f'Or.cnt_go({m}, i, ds, rest, {v}, c{j})' for j, (m, v) in enumerate(zip(MS, vals(N)))] + [f'Or.room_go(i, ds, rest, {sl(N)}, {ROOM}, {RL})']) + '\n']
eqs = ', '.join(f'+e{i}: {{Nat.is_eq(n{i}, 60n) == Nat.is_eq(m{i}, 60n) : Bool}}' for i in B); rm = ''
for j, i in enumerate(B): rm += f'%e{i} : Or.Room(ds, todo, {total([f"Or.slept(m{k})" for k in B[:j]] + ["M.ones(_)"] + [f"Or.slept(n{k})" for k in B[j+1:]])}, {ROOM}); '
o.append(f'# Only whether a belt sleeps counts.\ndef ord_same(+ds: +List<Nat>, +todo: +List<Nat>, {dec(N)}, {dec(P)}, {eqs}, h: {OD("ds", "todo", N)}) -> {OD("ds", "todo", P)}:\n{SPLIT}  ' +
  pair([f'(%e{i} : Or.Cnt(Tu.Of{{{i}n}}, ds, todo, M.ones(Bool.not(_))); c{j})' for j, i in enumerate(B)] + [f'c{j}' for j in range(len(B), K)] + [f'(@RM{RL})']) + '\n')
# the goal of room is about the new counts: replace the last first
rm = ''
for j, i in list(enumerate(B))[::-1]: rm += f'%e{i} : Or.Room(ds, todo, {total([f"Or.slept(n{k})" for k in B[:j]] + ["M.ones(_)"] + [f"Or.slept(m{k})" for k in B[j+1:]])}, {ROOM}); '
rm2 = ''
for j, i in enumerate(B): rm2 += f'%e{i} : Or.Room(ds, todo, {total([f"Or.slept(n{k})" for k in B[:j]] + ["M.ones(_)"] + [f"Or.slept(m{k})" for k in B[j+1:]])}, {ROOM}); '
o[-1] = o[-1].replace('@RM', rm2)
for j, i in enumerate(B):
    o.append(f'# A belt that is visited is awake.\ndef own_{i}({L}, {dec(N)}, h: {OD("ds", f"Con{{{i}n, rest}}", N)}) -> {{Nat.is_eq(n{i}, 60n) == False{{}} : Bool}}:\n{SPLIT}' +
      f'  M.fst({{Nat.is_eq(n{i}, 60n) == False{{}} : Bool}}, {{Nat.add(Tu.tally(ds, Tu.Of{{{i}n}}), Tu.tally(rest, Tu.Of{{{i}n}})) == 0n : Nat}}, Or.once({i}n, ds, rest, n{i}, c{j}, {{==}}))\n')
    v = list(L5); w = v[:j] + ['x'] + v[j+1:]; Q = [f'm' if k == i else f'n{k}' for k in B]
    o.append(f'def ups_{i}({dec(v)}, +x: Nat, +h: T.Le(x, 1n+{v[j]})) -> T.Le({total(w)}, 1n+{total(v)}):\n  @lin{{{{ {lt(w)} <= 1 + ({lt(v)}) ||| x <= 1 + {v[j]} :: h }}}}\n')
    cs = [f'Lo.nap_own({m}, {i}n, ds, rest, n{i}, m, {{==}}, o, g, c{q})' if q == j else f'Lo.nap_cnt({m}, {i}n, ds, rest, {u}, {{==}}, c{q})' for q, (m, u) in enumerate(zip(MS, vals(N)))]
    o.append(f'def ord_nap_{i}({L}, {dec(N)}, +m: Nat, +g: {{Nat.is_eq(m, 60n) == True{{}} : Bool}}, +o: {{Nat.is_eq(n{i}, 60n) == False{{}} : Bool}}, h: {OD("ds", f"Con{{{i}n, rest}}", N)}) -> {OD("ds", "M.swap(rest)", Q)}:\n{SPLIT}  ' +
      pair(cs + [f'Or.room_nap({i}n, ds, rest, {sl(N)}, {sl(Q)}, {ROOM}, {RL}, ups_{i}({arg(f"Or.slept({n})" for n in N)}, Or.slept(m), Co.ones_up(Nat.is_eq(m, 60n), Or.slept(n{i}))))']) + '\n')
    z = v[:j] + ['0n'] + v[j+1:]; z2 = v[:j] + ['0'] + v[j+1:]; Q = ['0n' if k == i else f'n{k}' for k in B]
    o.append(f'def downs_{i}({dec(v)}) -> T.Le(Nat.add({v[j]}, {total(z)}), {total(v)}):\n  @lin{{{{ {v[j]} + ({lt(z2)}) <= {lt(v)} }}}}\n')
    e = f'Nat.is_eq(n{i}, 60n)'; wk = f'M.wake({e}, {i}n, todo)'; cs = []
    for q, (m, u) in enumerate(zip(MS, vals(N))):
        x = f'Nat.add(Tu.tally(ds, {m}), Tu.tally({wk}, {m}))'; c = f'Or.cnt_wake({m}, {e}, {i}n, ds, todo, {u}, c{q})'
        cs.append(f'Co.all_one({x}, {e}, {c})' if q == j else f'Co.add_none({x}, {u}, {e}, {c})')
    o.append(f'# A belt that got something is in the order.\ndef ord_wake_{i}(+ds: +List<Nat>, +todo: +List<Nat>, {dec(N)}, h: {OD("ds", "todo", N)}) -> {OD("ds", wk, Q)}:\n{SPLIT}  ' +
      pair(cs + [f'Or.room_wake({e}, {i}n, ds, todo, {sl(N)}, {sl(Q)}, {ROOM}, {RL}, downs_{i}({arg(f"Or.slept({n})" for n in N)}))']) + '\n')
for i in (11, 12, 13):
    o.append(f'def ord_nap_{i}({L}, {dec(N)}, h: {OD("ds", f"Con{{{i}n, rest}}", N)}) -> {OD("ds", "M.swap(rest)", N)}:\n{SPLIT}  ' +
      pair([f'Lo.nap_cnt({m}, {i}n, ds, rest, {v}, {{==}}, c{q})' for q, (m, v) in enumerate(zip(MS, vals(N)))] + [f'Or.room_nap({i}n, ds, rest, {sl(N)}, {sl(N)}, {ROOM}, {RL}, A.le_succ({sl(N)}))']) + '\n')
for i in B:
    o.append(f'# How often a belt comes when nothing was visited yet.\ndef of_{i}(+done: +List<Nat>, +rest: +List<Nat>, {dec(N)}, +e: {{Tu.tally(done, Tu.Of{{{i}n}}) == 0n : Nat}}, h: {OD("done", "rest", N)}) -> {{Tu.tally(rest, Tu.Of{{{i}n}}) == Or.awake(n{i}) : Nat}}:\n{SPLIT}  (%e : {{Nat.add(_, Tu.tally(rest, Tu.Of{{{i}n}})) == Or.awake(n{i}) : Nat}}; c{B.index(i)})\n')
open(f'{H}/src/MultiDuoOrder.bend', 'w').write('\n'.join(o))
