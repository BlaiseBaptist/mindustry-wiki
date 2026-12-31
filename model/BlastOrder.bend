import Base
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
def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Or.Seat(Tu.Of{0n}, done, todo, 1n, u0), M.Both(Or.Seat(Tu.Of{1n}, done, todo, v1, u1), M.Both(Or.Seat(Tu.Of{2n}, done, todo, v2, u2), M.Both(Or.Seat(Tu.Of{3n}, done, todo, v3, u3), M.Both(Or.Seat(Tu.Past{8n}, done, todo, 0n, 0n), M.Both(Or.Room(done, todo, s, 7n), Or.Fuel(todo, o, f)))))))

def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u2, u3, v1, v2, v3, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g2: {u2 == Nat.add(Tu.one(Tu.Of{2n}, i), w2) : Nat}, +g3: {u3 == Nat.add(Tu.one(Tu.Of{3n}, i), w3) : Nat}, +gp: {0n == Tu.one(Tu.Past{8n}, i) : Nat}) -> Ord(f, Con{i, done}, rest, w0, w1, w2, w3, v1, v2, v3, s, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r9) = r3
  (hr, hf) = r9
  (Or.seat_go(Tu.Of{0n}, i, done, rest, 1n, u0, w0, h0, g0), (Or.seat_go(Tu.Of{1n}, i, done, rest, v1, u1, w1, h1, g1), (Or.seat_go(Tu.Of{2n}, i, done, rest, v2, u2, w2, h2, g2), (Or.seat_go(Tu.Of{3n}, i, done, rest, v3, u3, w3, h3, g3), (Or.seat_go(Tu.Past{8n}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {0n == Nat.add(_, 0n) : Nat}; {==})), (Or.room_go(i, done, rest, s, 7n, hr), Or.fuel_go(i, rest, o, o, f, hf, A.le_succ(o))))))))

def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u2, u3, v1, v2, v3, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g2: {u2 == Nat.add(Tu.one(Tu.Of{2n}, i), w2) : Nat}, +g3: {u3 == Nat.add(Tu.one(Tu.Of{3n}, i), w3) : Nat}, +gp: {0n == Tu.one(Tu.Past{8n}, i) : Nat}, +e0: {1n == Nat.add(Tu.one(Tu.Of{0n}, i), 1n) : Nat}, +e1: {v1 == Nat.add(Tu.one(Tu.Of{1n}, i), z1) : Nat}, +e2: {v2 == Nat.add(Tu.one(Tu.Of{2n}, i), z2) : Nat}, +e3: {v3 == Nat.add(Tu.one(Tu.Of{3n}, i), z3) : Nat},
  +gs: T.Le(s2, 1n+s), +go: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), w0, w1, w2, w3, z1, z2, z3, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r9) = r3
  (hr, hf) = r9
  +p = {(%gp : {0n == Nat.add(_, 0n) : Nat}; {==}) : {0n == Nat.add(Tu.one(Tu.Past{8n}, i), 0n) : Nat}}
  (Or.seat_nap(Tu.Of{0n}, i, done, rest, 1n, u0, w0, 1n, h0, g0, e0), (Or.seat_nap(Tu.Of{1n}, i, done, rest, v1, u1, w1, z1, h1, g1, e1), (Or.seat_nap(Tu.Of{2n}, i, done, rest, v2, u2, w2, z2, h2, g2, e2), (Or.seat_nap(Tu.Of{3n}, i, done, rest, v3, u3, w3, z3, h3, g3, e3), (Or.seat_nap(Tu.Past{8n}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p), (Or.room_nap(i, done, rest, s, s2, 7n, hr, gs), Or.fuel_nap(i, rest, o, o2, f, hf, go)))))))

# The mixer hands an item to the outlet belt and wakes it if it slept.
def ord_give(+woke: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +w0: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Ord(1n+f, done, Con{0n, rest}, u0, u1, u2, u3, v1, v2, v3, s, o), +g0: {u0 == 1n+w0 : Nat}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(M.ones(woke), o)) ->
    Ord(f, Con{0n, done}, M.wake(woke, 3n, rest), w0, u1, u2, Nat.add(u3, M.ones(woke)), v1, v2, Nat.add(v3, M.ones(woke)), s2, 0n):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r9) = r3
  (hr, hf) = r9
  (Or.none_more(Tu.Of{0n}, woke, 3n, 0n <> done, rest, 1n, w0, {==}, Or.seat_go(Tu.Of{0n}, 0n, done, rest, 1n, u0, w0, h0, g0)), (Or.none_more(Tu.Of{1n}, woke, 3n, 0n <> done, rest, v1, u1, {==}, Or.seat_go(Tu.Of{1n}, 0n, done, rest, v1, u1, u1, h1, {==})), (Or.none_more(Tu.Of{2n}, woke, 3n, 0n <> done, rest, v2, u2, {==}, Or.seat_go(Tu.Of{2n}, 0n, done, rest, v2, u2, u2, h2, {==})), (Or.one_more(woke, 3n, 0n <> done, rest, v3, u3, {==}, Or.seat_go(Tu.Of{3n}, 0n, done, rest, v3, u3, u3, h3, {==})), (Or.none_more(Tu.Past{8n}, woke, 3n, 0n <> done, rest, 0n, 0n, {==}, Or.seat_go(Tu.Past{8n}, 0n, done, rest, 0n, 0n, 0n, hp, {==})), (Or.room_wake(woke, 3n, 0n <> done, rest, s, s2, 7n, Or.room_go(0n, done, rest, s, 7n, hr), gs), Or.fuel_wake(woke, 3n, 0n, rest, o, f, hf, go)))))))
