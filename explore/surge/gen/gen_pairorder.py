# Writes src_bend/SurgePairOrder.bend: the counts of the update order for the 6x4 with two smelters.
from pairlib import HERE
BL = [(0,'a'),(1,'b'),(8,'c'),(9,'l'),(7,'i'),(10,'s'),(11,'o')]
SMELT = (0, 1); PAST = 17; TOP = 17
V = lambda i, L, p='v': '1n' if i in SMELT else p + L
us = lambda p: ', '.join(p + L for i, L in BL)
vs = lambda p: ', '.join(p + L for i, L in BL if i not in SMELT)
dn = lambda l: ', '.join(f'+{n}: Nat' for n in l.split(', '))
LS = '+done: +List<Nat>, +todo: +List<Nat>'
ORD = lambda f, d, t, u, v, s, o: f'Ord({f}, {d}, {t}, {u}, {v}, {s}, {o})'
def nest(l): return l[0] if len(l) == 1 else f'({l[0]}, {nest(l[1:])})'
def both(l): return l[0] if len(l) == 1 else f'M.Both({l[0]}, {both(l[1:])})'
def split(names, h='h'):
    s, p = '', h
    for j, n in enumerate(names[:-1]):
        nx = names[-1] if j == len(names) - 2 else f'r{j}'
        s += f'  ({n}, {nx}) = {p}\n'; p = nx
    return s
HS = [f'h{L}' for i, L in BL] + ['hp', 'hr', 'hf']
eqs = lambda p, w: ', '.join(f'+g{L}: {{{p}{L} == Nat.add(Tu.one(Tu.Of{{{i}n}}, i), {w}{L}) : Nat}}' for i, L in BL)
veq = ', '.join(f'+e{L}: {{{V(i, L)} == Nat.add(Tu.one(Tu.Of{{{i}n}}, i), {V(i, L, "z")}) : Nat}}' for i, L in BL)
GP = f'+gp: {{0n == Tu.one(Tu.Past{{{PAST}n}}, i) : Nat}}'
out = f'''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The counts of the update order of the 6x4 with two smelters (SurgePair.bend).
# ua, ub: visits to come of the smelters. uc, ul, ui, us, uo: of the belts 8, 9, 7, 10, 11.
# vc to vo: 1 if that belt is in the order. s: how many belts sleep. o: steps to spare.
# Written by explore/surge/gen/gen_pairorder.py and fill.py.

def Ord(+f: Nat, {LS}, {dn(us('u'))}, {dn(vs('v'))}, +s: Nat, +o: Nat) -> Data:
  {both([f'Or.Seat(Tu.Of{{{i}n}}, done, todo, {V(i, L)}, u{L})' for i, L in BL] + [f'Or.Seat(Tu.Past{{{PAST}n}}, done, todo, 0n, 0n)', f'Or.Room(done, todo, s, {TOP}n)', 'Or.Fuel(todo, o, f)'])}

# A block is visited and stays in the order.
def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {dn(us('u'))}, {dn(us('w'))}, {dn(vs('v'))}, +s: Nat, +o: Nat, +o2: Nat, h: {ORD('1n+f', 'done', 'Con{i, rest}', us('u'), vs('v'), 's', 'o')},
  {eqs('u', 'w')}, {GP}, +gz: T.Le(o2, 1n+o)) -> {ORD('f', 'Con{i, done}', 'rest', us('w'), vs('v'), 's', 'o2')}:
{split(HS)}  {nest([f'Or.seat_go(Tu.Of{{{i}n}}, i, done, rest, {V(i, L)}, u{L}, w{L}, h{L}, g{L})' for i, L in BL] + [f'Or.seat_go(Tu.Past{{{PAST}n}}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {{0n == Nat.add(_, 0n) : Nat}}; {{==}}))', f'Or.room_go(i, done, rest, s, {TOP}n, hr)', 'Or.fuel_go(i, rest, o, o2, f, hf, gz)'])}

# A belt is visited and falls asleep.
def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, {dn(us('u'))}, {dn(us('w'))}, {dn(vs('v'))}, {dn(vs('z'))}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: {ORD('1n+f', 'done', 'Con{i, rest}', us('u'), vs('v'), 's', 'o')},
  {eqs('u', 'w')}, {GP}, {veq}, +gy: T.Le(s2, 1n+s), +gz: T.Le(o2, 1n+o)) -> {ORD('f', 'done', 'M.swap(rest)', us('w'), vs('z'), 's2', 'o2')}:
{split(HS)}  +p = {{(%gp : {{0n == Nat.add(_, 0n) : Nat}}; {{==}}) : {{0n == Nat.add(Tu.one(Tu.Past{{{PAST}n}}, i), 0n) : Nat}}}}
  {nest([f'Or.seat_nap(Tu.Of{{{i}n}}, i, done, rest, {V(i, L)}, u{L}, w{L}, {V(i, L, "z")}, h{L}, g{L}, e{L})' for i, L in BL] + [f'Or.seat_nap(Tu.Past{{{PAST}n}}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p)', f'Or.room_nap(i, done, rest, s, s2, {TOP}n, hr, gy)', 'Or.fuel_nap(i, rest, o, o2, f, hf, gz)'])}

def fuel_wake(+woke: Bool, +j: Nat, +rest: +List<Nat>, +o: Nat, +o2: Nat, +f: Nat, +h: Or.Fuel(rest, o, f), +g: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) -> Or.Fuel(M.wake(woke, j, rest), o2, f):
  %Equal.sym(Nat, Tu.tally(M.wake(woke, j, rest), Tu.Each{{}}), Nat.add(Tu.tally(rest, Tu.Each{{}}), Nat.mul(M.ones(woke), 1n)), Tu.tally_wake(woke, j, rest, Tu.Each{{}})) : T.Le(Nat.add(Nat.mul(2n, _), o2), f)
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : T.Le(Nat.add(Nat.mul(2n, Nat.add(Tu.tally(rest, Tu.Each{{}}), _)), o2), f)
  @lin{{{{ r + w + (r + w + 0) + o2 <= f ||| r + (r + 0) + o <= f :: h ||| w + (w + 0) + o2 <= o :: g ||| r := Tu.tally(rest, Tu.Each{{}}) ||| w := M.ones(woke) }}}}

'''
for j, J in BL[2:]:
    up = ', '.join(f'Nat.add(u{L}, M.ones(woke))' if L == J else f'u{L}' for i, L in BL)
    vp = ', '.join(f'Nat.add(v{L}, M.ones(woke))' if L == J else f'v{L}' for i, L in BL if i not in SMELT)
    out += f'''# Belt {j} gets an item, and wakes if it slept.
def ord_wake_{j}(+woke: Bool, +f: Nat, {LS}, {dn(us('u'))}, {dn(vs('v'))}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: {ORD('f', 'done', 'todo', us('u'), vs('v'), 's', 'o')}, +gy: T.Le(Nat.add(M.ones(woke), s2), s), +gz: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) ->
    {ORD('f', 'done', f'M.wake(woke, {j}n, todo)', up, vp, 's2', 'o2')}:
{split(HS)}  {nest([(f'Or.one_more(woke, {j}n, done, todo, {V(i, L)}, u{L}, {{==}}, h{L})' if L == J else f'Or.none_more(Tu.Of{{{i}n}}, woke, {j}n, done, todo, {V(i, L)}, u{L}, {{==}}, h{L})') for i, L in BL] + [f'Or.none_more(Tu.Past{{{PAST}n}}, woke, {j}n, done, todo, 0n, 0n, {{==}}, hp)', f'Or.room_wake(woke, {j}n, done, todo, s, s2, {TOP}n, hr, gy)', f'fuel_wake(woke, {j}n, todo, o, o2, f, hf, gz)'])}

'''
OT = ORD('f', 'done', 'todo', us('u'), vs('v'), 's', 'o'); OD = f"+f: Nat, {LS}, {dn(us('u'))}, {dn(vs('v'))}, +s: Nat, +o: Nat, h: {OT}"
for (i, L), h in zip(BL, HS): out += f'def seat_{i}({OD}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, {V(i, L)}, u{L}):\n{split(HS)}  {h}\n\n'
out += f'''def ord_past({OD}) -> Or.Cnt(Tu.Past{{{PAST}n}}, done, todo, 0n):
{split(HS[:-2] + ['rr'])}  (g1, g2) = hp
  g1

def ord_fuel({OD}) -> Or.Fuel(todo, o, f):
{split(HS)}  hf

# Fewer sleepers, or fewer steps to spare.
def ord_less(+f: Nat, {LS}, {dn(us('u'))}, {dn(vs('v'))}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: {OT}, +g: T.Le(s2, s), +k: T.Le(o2, o)) -> {ORD('f', 'done', 'todo', us('u'), vs('v'), 's2', 'o2')}:
{split(HS)}  {nest(HS[:-2] + [f'@lin{{{{ d + (e + s2) <= {TOP} ||| d + (e + s) <= {TOP} :: hr ||| s2 <= s :: g ||| d := Tu.tally(done, Tu.Each{{}}) ||| e := Tu.tally(todo, Tu.Each{{}}) }}}}', '@lin{{ e + (e + 0) + o2 <= f ||| e + (e + 0) + o <= f :: hf ||| o2 <= o :: k ||| e := Tu.tally(todo, Tu.Each{}) }}'])}
'''
if __name__ == '__main__': open(f'{HERE}/src_bend/SurgePairOrder.bend', 'w').write(out)
