# Writes model/BlastOrder.bend: the counts of the update order of the 4x2 of BlastOne.bend.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
B = (1, 2, 3); K = (0,) + B; END = 8; TOP = 7      # belts; blocks counted; number of blocks; most entries of the order
U = [f'u{i}' for i in K]; W = [f'w{i}' for i in K]; V = [f'v{i}' for i in B]; Z = [f'z{i}' for i in B]
D = lambda l: ', '.join(f'+{n}: Nat' for n in l); J = ', '.join
of = lambda i: f'Tu.Of{{{i}n}}'; past = f'Tu.Past{{{END}n}}'
nest = lambda l: l[0] if len(l) == 1 else f'({l[0]}, {nest(l[1:])})'
both = lambda l: l[0] if len(l) == 1 else f'M.Both({l[0]}, {both(l[1:])})'
va = lambda i: '1n' if i == 0 else f'v{i}'
opn = ''; prev = 'h'
for i in K: opn += f'  (h{i}, r{i}) = {prev}\n'; prev = f'r{i}'
opn += f'  (hp, r9) = {prev}\n  (hr, hf) = r9\n'
G_ = lambda i, u, w, g: ', '.join(f'+{g}{j}: {{{u}{j} == Nat.add(Tu.one({of(j)}, i), {w}{j}) : Nat}}' for j in i)
GP = f'+gp: {{0n == Tu.one({past}, i) : Nat}}'
LS = '+done: +List<Nat>, +rest: +List<Nat>'
s = f'''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The counts of the update order of the 4x2 of BlastOne.bend, from the general ones of
# PyraOrder.bend. Written by explore/blast/gen_order.py.

# u0, u1, u2, u3: visits to come of the mixer, the spore belt, the pyratite belt and
# the outlet belt. v1 to v3: the belts in the order. s: how many belts sleep. o: 1
# if the outlet belt does.
def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {D(U + V)}, +s: Nat, +o: Nat) -> Data:
  {both([f'Or.Seat({of(i)}, done, todo, {va(i)}, u{i})' for i in K] + [f'Or.Seat({past}, done, todo, 0n, 0n)', f'Or.Room(done, todo, s, {TOP}n)', 'Or.Fuel(todo, o, f)'])}

def ord_go(+i: Nat, +f: Nat, {LS}, {D(U + W + V)}, +s: Nat, +o: Nat, h: Ord(1n+f, done, Con{{i, rest}}, {J(U + V)}, s, o),
  {G_(K, 'u', 'w', 'g')}, {GP}) -> Ord(f, Con{{i, done}}, rest, {J(W + V)}, s, o):
{opn}  {nest([f'Or.seat_go({of(i)}, i, done, rest, {va(i)}, u{i}, w{i}, h{i}, g{i})' for i in K] + [f'Or.seat_go({past}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {{0n == Nat.add(_, 0n) : Nat}}; {{==}}))', f'Or.room_go(i, done, rest, s, {TOP}n, hr)', 'Or.fuel_go(i, rest, o, o, f, hf, A.le_succ(o))'])}

def ord_nap(+i: Nat, +f: Nat, {LS}, {D(U + W + V + Z)}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{{i, rest}}, {J(U + V)}, s, o),
  {G_(K, 'u', 'w', 'g')}, {GP}, +e0: {{1n == Nat.add(Tu.one({of(0)}, i), 1n) : Nat}}, {G_(B, 'v', 'z', 'e')},
  +gs: T.Le(s2, 1n+s), +go: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), {J(W + Z)}, s2, o2):
{opn}  +p = {{(%gp : {{0n == Nat.add(_, 0n) : Nat}}; {{==}}) : {{0n == Nat.add(Tu.one({past}, i), 0n) : Nat}}}}
  {nest([f'Or.seat_nap({of(i)}, i, done, rest, {va(i)}, u{i}, w{i}, {"1n" if i == 0 else f"z{i}"}, h{i}, g{i}, e{i})' for i in K] + [f'Or.seat_nap({past}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p)', f'Or.room_nap(i, done, rest, s, s2, {TOP}n, hr, gs)', 'Or.fuel_nap(i, rest, o, o2, f, hf, go)'])}

# The mixer hands an item to the outlet belt and wakes it if it slept.
def ord_give(+woke: Bool, +f: Nat, {LS}, {D(U)}, +w0: Nat, {D(V)}, +s: Nat, +o: Nat, +s2: Nat, h: Ord(1n+f, done, Con{{0n, rest}}, {J(U + V)}, s, o), +g0: {{u0 == 1n+w0 : Nat}}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(M.ones(woke), o)) ->
    Ord(f, Con{{0n, done}}, M.wake(woke, 3n, rest), w0, u1, u2, Nat.add(u3, M.ones(woke)), v1, v2, Nat.add(v3, M.ones(woke)), s2, 0n):
{opn}  {nest([(f'Or.none_more({of(i)}, woke, 3n, 0n <> done, rest, {va(i)}, {"w0" if i == 0 else f"u{i}"}, {{==}}, ' if i != 3 else f'Or.one_more(woke, 3n, 0n <> done, rest, v3, u3, {{==}}, ') + f'Or.seat_go({of(i)}, 0n, done, rest, {va(i)}, u{i}, {"w0" if i == 0 else f"u{i}"}, h{i}, {"g0" if i == 0 else "{==}"}))' for i in K]
   + [f'Or.none_more({past}, woke, 3n, 0n <> done, rest, 0n, 0n, {{==}}, Or.seat_go({past}, 0n, done, rest, 0n, 0n, 0n, hp, {{==}}))', f'Or.room_wake(woke, 3n, 0n <> done, rest, s, s2, {TOP}n, Or.room_go(0n, done, rest, s, {TOP}n, hr), gs)', 'Or.fuel_wake(woke, 3n, 0n, rest, o, f, hf, go)'])}
'''
open(f'{HERE}/../../model/BlastOrder.bend', 'w').write(s)
