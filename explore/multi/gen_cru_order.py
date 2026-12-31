#!/usr/bin/env python3
"""Writes src/MultiCruOrder.bend: what the order of the 3x4 with one crucible says about its four belts (4 to 7)."""
import os
H = os.path.dirname(os.path.abspath(__file__)); B = [4, 5, 6, 7]
N = [f'n{i}' for i in B]; dec = lambda n: ', '.join(f'+{x}: Nat' for x in n); arg = ', '.join
def total(xs): return xs[0] if len(xs) == 1 else f'Nat.add({xs[0]}, {total(xs[1:])})'
sl = lambda n: total([f'Or.slept({x})' for x in n])
M7 = ['Tu.Of{4n}', 'Tu.Of{5n}', 'Tu.Of{6n}', 'Tu.Of{7n}', 'Tu.Of{0n}', 'Tu.Past{12n}']
vals = lambda n: [f'Or.awake({x})' for x in n] + ['0n', '0n']
def pair(xs): return xs[0] if len(xs) == 1 else f'({xs[0]}, {pair(xs[1:])})'
def both(xs): return xs[0] if len(xs) == 1 else f'M.Both({xs[0]}, {both(xs[1:])})'
def split(src='h', to='c'):
    t = ''
    for i in range(6): t += f'  (+{to}{i}, r{i}) = {src if not i else f"r{i-1}"}\n'
    return t + f'  +{to}6 = r5\n' if False else t
OD = lambda ds, todo, n: f'Ord({ds}, {todo}, {arg(n)})'
o = ['''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./MultiLoop.bend as Lo
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# What is in the order of the 3x4 with one crucible (MultiCruOne.bend): each belt
# once if it is awake, the crucible not again, nothing out of range, room for all.
# ds: visited in this tick; todo: still to come; n4 to n7: idle visits of the belts.
# Written by explore/multi/gen_cru_order.py.
''']
o.append(f'def Ord(+ds: +List<Nat>, +todo: +List<Nat>, {dec(N)}) -> Data:\n  ' +
  both([f'Or.Cnt({m}, ds, todo, {v})' for m, v in zip(M7, vals(N))] + [f'Or.Room(ds, todo, {sl(N)}, 8n)']) + '\n')
L = '+ds: +List<Nat>, +rest: +List<Nat>'
o.append(f'def ord_go(+i: Nat, {L}, {dec(N)}, h: {OD("ds", "Con{i, rest}", N)}) -> {OD("Con{i, ds}", "rest", N)}:\n' + split() + '  ' +
  pair([f'Or.cnt_go({m}, i, ds, rest, {v}, c{j})' for j, (m, v) in enumerate(zip(M7, vals(N)))] + [f'Or.room_go(i, ds, rest, {sl(N)}, 8n, r5)']) + '\n')
P = [f'm{i}' for i in B]
eqs = ', '.join(f'+e{i}: {{Nat.is_eq(n{i}, 60n) == Nat.is_eq(m{i}, 60n) : Bool}}' for i in B)
t = f'# Only whether a belt sleeps counts.\ndef ord_same(+ds: +List<Nat>, +todo: +List<Nat>, {dec(N)}, {dec(P)}, {eqs}, h: {OD("ds", "todo", N)}) -> {OD("ds", "todo", P)}:\n' + split()
items = [f'(%e{i} : Or.Cnt(Tu.Of{{{i}n}}, ds, todo, M.ones(Bool.not(_))); c{j})' for j, i in enumerate(B)] + ['c4', 'c5']
rm = ''
for j, i in enumerate(B):
    xs = [f'Or.slept(n{k})' for k in B[:j]] + ['M.ones(_)'] + [f'Or.slept(m{k})' for k in B[j+1:]]
    rm += f'%e{i} : Or.Room(ds, todo, {total(xs)}, 8n); '
o.append(t + '  ' + pair(items + [f'({rm}r5)']) + '\n')
for j, i in enumerate(B):
    o.append(f'# A belt that is visited is awake.\ndef own_{i}({L}, {dec(N)}, h: {OD("ds", f"Con{{{i}n, rest}}", N)}) -> {{Nat.is_eq(n{i}, 60n) == False{{}} : Bool}}:\n' + split() +
      f'  M.fst({{Nat.is_eq(n{i}, 60n) == False{{}} : Bool}}, {{Nat.add(Tu.tally(ds, Tu.Of{{{i}n}}), Tu.tally(rest, Tu.Of{{{i}n}})) == 0n : Nat}}, Or.once({i}n, ds, rest, n{i}, c{j}, {{==}}))\n')
o.append(f'''def sum_up(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, +h: T.Le(x, 1n+a)) -> M.Both(T.Le({total("xbcd")}, 1n+{total("abcd")}), M.Both(T.Le({total("bxcd")}, 1n+{total("bacd")}), M.Both(T.Le({total("bcxd")}, 1n+{total("bcad")}), T.Le({total("bcdx")}, 1n+{total("bcda")})))):
  (@lin{{{{ x + (b + (c + d)) <= 1 + (a + (b + (c + d))) ||| x <= 1 + a :: h }}}}, (@lin{{{{ b + (x + (c + d)) <= 1 + (b + (a + (c + d))) ||| x <= 1 + a :: h }}}},
    (@lin{{{{ b + (c + (x + d)) <= 1 + (b + (c + (a + d))) ||| x <= 1 + a :: h }}}}, @lin{{{{ b + (c + (d + x)) <= 1 + (b + (c + (d + a))) ||| x <= 1 + a :: h }}}})))

def ones_up(b: Bool, +a: Nat) -> T.Le(M.ones(b), 1n+a):
  match b:
    case True{{}}:
      A.zero_le(a)
    case False{{}}:
      A.zero_le(1n+a)
''')
o.append('''def sum_down(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> M.Both(T.Le(Nat.add(a, Nat.add(0n, Nat.add(b, Nat.add(c, d)))), Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(0n, Nat.add(c, d)))), Nat.add(b, Nat.add(a, Nat.add(c, d)))),
    M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(0n, d)))), Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, 0n)))), Nat.add(b, Nat.add(c, Nat.add(d, a))))))):
  (@lin{{ a + (0 + (b + (c + d))) <= a + (b + (c + d)) }}, (@lin{{ a + (b + (0 + (c + d))) <= b + (a + (c + d)) }}, (@lin{{ a + (b + (c + (0 + d))) <= b + (c + (a + d)) }}, @lin{{ a + (b + (c + (d + 0))) <= b + (c + (d + a)) }})))
''')
def pick(j, e): # component j of a fourfold pair e, by types
    return e
for j, i in enumerate(B):
    Q = [f'm' if k == i else f'n{k}' for k in B]; oth = [f'Or.slept(n{k})' for k in B if k != i]
    cs = [f'Lo.nap_own({m}, {i}n, ds, rest, n{i}, m, {{==}}, o, g, c{q})' if q == j else f'Lo.nap_cnt({m}, {i}n, ds, rest, {v}, {{==}}, c{q})' for q, (m, v) in enumerate(zip(M7, vals(N)))]
    o.append(f'''def ups_{i}(q: M.Both(T.Le({total(["x", "b", "c", "d"])}, 1n+{total(["a", "b", "c", "d"])}), M.Both(T.Le({total(["b", "x", "c", "d"])}, 1n+{total(["b", "a", "c", "d"])}), M.Both(T.Le({total(["b", "c", "x", "d"])}, 1n+{total(["b", "c", "a", "d"])}), T.Le({total(["b", "c", "d", "x"])}, 1n+{total(["b", "c", "d", "a"])}))))'''.replace(f'def ups_{i}(', f'def ups_{i}(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, ') + f') -> T.Le({total(["b","c","d"][:j]+["x"]+["b","c","d"][j:])}, 1n+{total(["b","c","d"][:j]+["a"]+["b","c","d"][j:])}):\n  (q0, s0) = q\n  (q1, s1) = s0\n  (q2, q3) = s1\n  q{j}\n')
    o.append(f'def ord_nap_{i}({L}, {dec(N)}, +m: Nat, +g: {{Nat.is_eq(m, 60n) == True{{}} : Bool}}, +o: {{Nat.is_eq(n{i}, 60n) == False{{}} : Bool}}, h: {OD("ds", f"Con{{{i}n, rest}}", N)}) -> {OD("ds", "M.swap(rest)", Q)}:\n' + split() + '  ' +
      pair(cs + [f'Or.room_nap({i}n, ds, rest, {sl(N)}, {sl(Q)}, 8n, r5, ups_{i}(Or.slept(n{i}), {arg(oth)}, Or.slept(m), sum_up(Or.slept(n{i}), {arg(oth)}, Or.slept(m), ones_up(Nat.is_eq(m, 60n), Or.slept(n{i})))))']) + '\n')
for i in (8, 9, 10):
    o.append(f'def ord_nap_{i}({L}, {dec(N)}, h: {OD("ds", f"Con{{{i}n, rest}}", N)}) -> {OD("ds", "M.swap(rest)", N)}:\n' + split() + '  ' +
      pair([f'Lo.nap_cnt({m}, {i}n, ds, rest, {v}, {{==}}, c{q})' for q, (m, v) in enumerate(zip(M7, vals(N)))] + [f'Or.room_nap({i}n, ds, rest, {sl(N)}, {sl(N)}, 8n, r5, A.le_succ({sl(N)}))']) + '\n')
o.append('''def add_none(+x: Nat, +v: Nat, +c: Bool, +h: {x == Nat.add(v, Nat.mul(M.ones(c), 0n)) : Nat}) -> {x == v : Nat}:
  Equal.trans(Nat, x, Nat.add(v, Nat.mul(M.ones(c), 0n)), v, h, Equal.trans(Nat, Nat.add(v, Nat.mul(M.ones(c), 0n)), Nat.add(v, 0n), v, Equal.cong(Nat, Nat, m => Nat.add(v, m), Nat.mul(M.ones(c), 0n), 0n, A.mul_zero(M.ones(c))), A.add_zero(v)))

def all_one(+x: Nat, c: Bool, +h: {x == Nat.add(M.ones(Bool.not(c)), Nat.mul(M.ones(c), 1n)) : Nat}) -> {x == 1n : Nat}:
  match c:
    case True{}:
      h
    case False{}:
      h
''')
for j, i in enumerate(B):
    Q = ['0n' if k == i else f'n{k}' for k in B]; oth = [f'Or.slept(n{k})' for k in B if k != i]
    e = f'Nat.is_eq(n{i}, 60n)'; w = f'M.wake({e}, {i}n, todo)'
    cs = []
    for q, (m, v) in enumerate(zip(M7, vals(N))):
        x = f'Nat.add(Tu.tally(ds, {m}), Tu.tally({w}, {m}))'; c = f'Or.cnt_wake({m}, {e}, {i}n, ds, todo, {v}, c{q})'
        cs.append(f'all_one({x}, {e}, {c})' if q == j else f'add_none({x}, {v}, {e}, {c})')
    names = ['q0', 'q1', 'q2', 'q3']
    sd = both([f'T.Le({total(["a"] + ["b","c","d"][:k] + ["0n"] + ["b","c","d"][k:])}, {total(["b","c","d"][:k] + ["a"] + ["b","c","d"][k:])})' for k in range(4)])
    o.append(f'def downs_{i}(+a: Nat, +b: Nat, +c: Nat, +d: Nat, q: {sd}) -> T.Le({total(["a"] + ["b","c","d"][:j] + ["0n"] + ["b","c","d"][j:])}, {total(["b","c","d"][:j] + ["a"] + ["b","c","d"][j:])}):\n  (q0, s0) = q\n  (q1, s1) = s0\n  (q2, q3) = s1\n  q{j}\n')
    o.append(f'# A belt that got something is in the order.\ndef ord_wake_{i}(+ds: +List<Nat>, +todo: +List<Nat>, {dec(N)}, h: {OD("ds", "todo", N)}) -> {OD("ds", w, Q)}:\n' + split() + '  ' +
      pair(cs + [f'Or.room_wake({e}, {i}n, ds, todo, {sl(N)}, {sl(Q)}, 8n, r5, downs_{i}(Or.slept(n{i}), {arg(oth)}, sum_down(Or.slept(n{i}), {arg(oth)})))']) + '\n')
open(f'{H}/src/MultiCruOrder.bend', 'w').write('\n'.join(o))
