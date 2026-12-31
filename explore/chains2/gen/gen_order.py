# Writes model/ChainGlassOrder.bend: the counts of the update order. After explore/blast/chain/gen_order.py of claude/bend2-blast a4dbc9a1.
from names import *
B = tuple(IDX[X] for X in BELTS); K = (0, 1) + B; END = NBL; TOP = 2 + len(BELTS) + len(BARE) + len(ENDS); OU = IDX['O']      # belts; blocks counted; number of blocks; most entries of the order
U = [f'u{i}' for i in K]; W = [f'w{i}' for i in K]; V = [f'v{i}' for i in B]; Z = [f'z{i}' for i in B]
D = lambda l: ', '.join(f'+{n}: Nat' for n in l); J = ', '.join
of = lambda i: f'Tu.Of{{{i}n}}'; past = f'Tu.Past{{{END}n}}'
nest = lambda l: l[0] if len(l) == 1 else f'({l[0]}, {nest(l[1:])})'
both = lambda l: l[0] if len(l) == 1 else f'M.Both({l[0]}, {both(l[1:])})'
va = lambda i: '1n' if i < 2 else f'v{i}'
opn = ''; prev = 'h'
for i in K: opn += f'  (h{i}, r{i}) = {prev}\n'; prev = f'r{i}'
opn += f'  (hp, r9) = {prev}\n  (hr, hf) = r9\n'
G_ = lambda i, u, w, g: ', '.join(f'+{g}{j}: {{{u}{j} == Nat.add(Tu.one({of(j)}, i), {w}{j}) : Nat}}' for j in i)
GP = f'+gp: {{0n == Tu.one({past}, i) : Nat}}'
LS = '+done: +List<Nat>, +rest: +List<Nat>'
s = f'''def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {D(U + V)}, +s: Nat, +o: Nat) -> Data:
  {both([f'Or.Seat({of(i)}, done, todo, {va(i)}, u{i})' for i in K] + [f'Or.Seat({past}, done, todo, 0n, 0n)', f'Or.Room(done, todo, s, {TOP}n)', 'Or.Fuel(todo, o, f)'])}

def ord_go(+i: Nat, +f: Nat, {LS}, {D(U + W + V)}, +s: Nat, +o: Nat, h: Ord(1n+f, done, Con{{i, rest}}, {J(U + V)}, s, o),
  {G_(K, 'u', 'w', 'g')}, {GP}) -> Ord(f, Con{{i, done}}, rest, {J(W + V)}, s, o):
{opn}  {nest([f'Or.seat_go({of(i)}, i, done, rest, {va(i)}, u{i}, w{i}, h{i}, g{i})' for i in K] + [f'Or.seat_go({past}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {{0n == Nat.add(_, 0n) : Nat}}; {{==}}))', f'Or.room_go(i, done, rest, s, {TOP}n, hr)', 'Or.fuel_go(i, rest, o, o, f, hf, A.le_succ(o))'])}

def ord_nap(+i: Nat, +f: Nat, {LS}, {D(U + W + V + Z)}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{{i, rest}}, {J(U + V)}, s, o),
  {G_(K, 'u', 'w', 'g')}, {GP}, +e0: {{1n == Nat.add(Tu.one({of(0)}, i), 1n) : Nat}}, +e1: {{1n == Nat.add(Tu.one({of(1)}, i), 1n) : Nat}}, {G_(B, 'v', 'z', 'e')},
  +gs: T.Le(s2, 1n+s), +go: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), {J(W + Z)}, s2, o2):
{opn}  +p = {{(%gp : {{0n == Nat.add(_, 0n) : Nat}}; {{==}}) : {{0n == Nat.add(Tu.one({past}, i), 0n) : Nat}}}}
  {nest([f'Or.seat_nap({of(i)}, i, done, rest, {va(i)}, u{i}, w{i}, {"1n" if i < 2 else f"z{i}"}, h{i}, g{i}, e{i})' for i in K] + [f'Or.seat_nap({past}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p)', f'Or.room_nap(i, done, rest, s, s2, {TOP}n, hr, gs)', 'Or.fuel_nap(i, rest, o, o2, f, hf, go)'])}

# The mixer hands an item to the outlet belt and wakes it if it slept.
def ord_give(+woke: Bool, +f: Nat, {LS}, {D(U)}, +w1: Nat, {D(V)}, +s: Nat, +o: Nat, +s2: Nat, h: Ord(1n+f, done, Con{{1n, rest}}, {J(U + V)}, s, o), +g1: {{u1 == 1n+w1 : Nat}}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(M.ones(woke), o)) ->
    Ord(f, Con{{1n, done}}, M.wake(woke, {OU}n, rest), {J('w1' if i == 1 else f'Nat.add(u{i}, M.ones(woke))' if i == OU else f'u{i}' for i in K)}, {J(f'Nat.add(v{i}, M.ones(woke))' if i == OU else f'v{i}' for i in B)}, s2, 0n):
{opn}  {nest([(f'Or.none_more({of(i)}, woke, {OU}n, 1n <> done, rest, {va(i)}, {"w1" if i == 1 else f"u{i}"}, {{==}}, ' if i != OU else f'Or.one_more(woke, {OU}n, 1n <> done, rest, v{OU}, u{OU}, {{==}}, ') + f'Or.seat_go({of(i)}, 1n, done, rest, {va(i)}, u{i}, {"w1" if i == 1 else f"u{i}"}, h{i}, {"g1" if i == 1 else "{==}"}))' for i in K]
   + [f'Or.none_more({past}, woke, {OU}n, 1n <> done, rest, 0n, 0n, {{==}}, Or.seat_go({past}, 1n, done, rest, 0n, 0n, 0n, hp, {{==}}))', f'Or.room_wake(woke, {OU}n, 1n <> done, rest, s, s2, {TOP}n, Or.room_go(1n, done, rest, s, {TOP}n, hr), gs)', f'Or.fuel_wake(woke, {OU}n, 1n, rest, o, f, hf, go)'])}
'''
write(F_ + 'Order', '''The counts of the update order of the 4x2 of ChainGlassPlant.bend, from the general ones of PyraOrder.bend.
u0, u1: visits to come of P and B, u5 to u7: of the belts for scrap and lead and the outlet belt. v5 to v7: the belts
in the order. s: how many belts sleep. o: 1 if the outlet belt does. Written by explore/chains2/gen/gen_order.py.''', s, 'Co')
