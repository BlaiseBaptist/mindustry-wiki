# Writes model/WeaverOrder.bend's template from the generic first part of PyraOrder (explore/pyratite, 1697f3a6)
# and the counts of the 4x2 of WeaverOne.bend: gen_order.py PATH/src_bend/PyraOrder.bend
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
t = open(sys.argv[1]).read()
i = t.index('# u0, u1, u3, u5, u6: visits to come')
PAST = 'Tu.Past{8n}'; N = 7
def vs(p, ks): return ', '.join(f'+{p}{k}: Nat' for k in ks)
def a(p, ks): return ', '.join(f'{p}{k}' for k in ks)
U = (0, 1, 2, 3); V = (1, 2, 3)
v = lambda k: '1n' if k == 0 else f'v{k}'
def both(xs): return xs[0] if len(xs) == 1 else f'M.Both({xs[0]}, {both(xs[1:])})'
def tup(xs): return xs[0] if len(xs) == 1 else f'({xs[0]}, {tup(xs[1:])})'
opens = '''  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
'''
g = ', '.join(f'+g{k}: {{u{k} == Nat.add(Tu.one(Tu.Of{{{k}n}}, i), w{k}) : Nat}}' for k in U) + f', +gp: {{0n == Tu.one({PAST}, i) : Nat}}'
e = '+e0: {1n == Nat.add(Tu.one(Tu.Of{0n}, i), 1n) : Nat}, ' + ', '.join(f'+e{k}: {{v{k} == Nat.add(Tu.one(Tu.Of{{{k}n}}, i), z{k}) : Nat}}' for k in V)
s = t[:i] + f'''# u0 to u3: visits to come of the weaver and the three belts. v1 to v3: the
# belts in the order. s: how many belts sleep. o: 1 if the outlet belt does.
def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {vs('u', U)}, {vs('v', V)}, +s: Nat, +o: Nat) -> Data:
  {both([f'Seat(Tu.Of{{{k}n}}, done, todo, {v(k)}, u{k})' for k in U] + [f'Seat({PAST}, done, todo, 0n, 0n)', f'Room(done, todo, s, {N}n)', 'Fuel(todo, o, f)'])}

def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {vs('u', U)}, {vs('w', U)}, {vs('v', V)}, +s: Nat, +o: Nat, h: Ord(1n+f, done, Con{{i, rest}}, {a('u', U)}, {a('v', V)}, s, o),
  {g}) -> Ord(f, Con{{i, done}}, rest, {a('w', U)}, {a('v', V)}, s, o):
{opens}  {tup([f'seat_go(Tu.Of{{{k}n}}, i, done, rest, {v(k)}, u{k}, w{k}, h{k}, g{k})' for k in U] + [f'seat_go({PAST}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {{0n == Nat.add(_, 0n) : Nat}}; {{==}}))', f'room_go(i, done, rest, s, {N}n, hr)', 'fuel_go(i, rest, o, o, f, hf, A.le_succ(o))'])}

def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {vs('u', U)}, {vs('w', U)}, {vs('v', V)}, {vs('z', V)}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{{i, rest}}, {a('u', U)}, {a('v', V)}, s, o),
  {g}, {e},
  +gs: T.Le(s2, 1n+s), +go: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), {a('w', U)}, {a('z', V)}, s2, o2):
{opens}  +p = {{(%gp : {{0n == Nat.add(_, 0n) : Nat}}; {{==}}) : {{0n == Nat.add(Tu.one({PAST}, i), 0n) : Nat}}}}
  {tup([f'seat_nap(Tu.Of{{{k}n}}, i, done, rest, {v(k)}, u{k}, w{k}, {"1n" if k == 0 else f"z{k}"}, h{k}, g{k}, e{k})' for k in U] + [f'seat_nap({PAST}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p)', f'room_nap(i, done, rest, s, s2, {N}n, hr, gs)', 'fuel_nap(i, rest, o, o2, f, hf, go)'])}

'''
j = t.index('def none_more('); k = t.index('# The mixer hands an item')
s += t[j:k]
def seat(k):
    w = 'w0' if k == 0 else f'u{k}'; g0 = 'g0' if k == 0 else '{==}'
    fn = 'one_more(woke, 3n' if k == 3 else f'none_more(Tu.Of{{{k}n}}, woke, 3n'
    return f'{fn}, 0n <> done, rest, {v(k)}, {w}, {{==}}, seat_go(Tu.Of{{{k}n}}, 0n, done, rest, {v(k)}, u{k}, {w}, h{k}, {g0}))'
s += f'''# The weaver hands an item to the outlet belt and wakes it if it slept.
def ord_give(+woke: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {vs('u', U)}, +w0: Nat, {vs('v', V)}, +s: Nat, +o: Nat, +s2: Nat, h: Ord(1n+f, done, Con{{0n, rest}}, {a('u', U)}, {a('v', V)}, s, o), +g0: {{u0 == 1n+w0 : Nat}}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(M.ones(woke), o)) ->
    Ord(f, Con{{0n, done}}, M.wake(woke, 3n, rest), w0, u1, u2, Nat.add(u3, M.ones(woke)), v1, v2, Nat.add(v3, M.ones(woke)), s2, 0n):
{opens}  {tup([seat(k) for k in U] + [f'none_more({PAST}, woke, 3n, 0n <> done, rest, 0n, 0n, {{==}}, seat_go({PAST}, 0n, done, rest, 0n, 0n, 0n, hp, {{==}}))', f'room_wake(woke, 3n, 0n <> done, rest, s, s2, {N}n, room_go(0n, done, rest, s, {N}n, hr), gs)', 'fuel_wake(woke, 3n, 0n, rest, o, f, hf, go)'])}
'''
s = s.replace('explore/pyratite', 'explore/phase')
open(f'{HERE}/src_bend/WeaverOrder.bend', 'w').write(s)
