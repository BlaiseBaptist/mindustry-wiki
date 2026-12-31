import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraOrder.bend as Oc
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The update order of the 5x3 of SurgeOne.bend in counts, and what a visit does to
# them, with the lemmas of PyraOrder.bend. Written by explore/surge/gen/gen_steps.py.

# u0 to u5: visits to come of the smelter and the five belts. v1 to v5: the belts in
# the order. s: how many belts sleep. o: 1 if the outlet belt does.
def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Oc.Seat(Tu.Of{0n}, done, todo, 1n, u0), M.Both(Oc.Seat(Tu.Of{1n}, done, todo, v1, u1), M.Both(Oc.Seat(Tu.Of{2n}, done, todo, v2, u2), M.Both(Oc.Seat(Tu.Of{3n}, done, todo, v3, u3), M.Both(Oc.Seat(Tu.Of{4n}, done, todo, v4, u4), M.Both(Oc.Seat(Tu.Of{5n}, done, todo, v5, u5), M.Both(Oc.Seat(Tu.Past{12n}, done, todo, 0n, 0n), M.Both(Oc.Room(done, todo, s, 11n), Oc.Fuel(todo, o, f)))))))))

def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +w5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g2: {u2 == Nat.add(Tu.one(Tu.Of{2n}, i), w2) : Nat}, +g3: {u3 == Nat.add(Tu.one(Tu.Of{3n}, i), w3) : Nat}, +g4: {u4 == Nat.add(Tu.one(Tu.Of{4n}, i), w4) : Nat}, +g5: {u5 == Nat.add(Tu.one(Tu.Of{5n}, i), w5) : Nat}, +gp: {0n == Tu.one(Tu.Past{12n}, i) : Nat}) -> Ord(f, Con{i, done}, rest, w0, w1, w2, w3, w4, w5, v1, v2, v3, v4, v5, s, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  (Oc.seat_go(Tu.Of{0n}, i, done, rest, 1n, u0, w0, h0, g0), (Oc.seat_go(Tu.Of{1n}, i, done, rest, v1, u1, w1, h1, g1), (Oc.seat_go(Tu.Of{2n}, i, done, rest, v2, u2, w2, h2, g2), (Oc.seat_go(Tu.Of{3n}, i, done, rest, v3, u3, w3, h3, g3), (Oc.seat_go(Tu.Of{4n}, i, done, rest, v4, u4, w4, h4, g4), (Oc.seat_go(Tu.Of{5n}, i, done, rest, v5, u5, w5, h5, g5), (Oc.seat_go(Tu.Past{12n}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {0n == Nat.add(_, 0n) : Nat}; {==})), (Oc.room_go(i, done, rest, s, 11n, hr), Oc.fuel_go(i, rest, o, o, f, hf, A.le_succ(o))))))))))

def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +w5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +z4: Nat, +z5: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g2: {u2 == Nat.add(Tu.one(Tu.Of{2n}, i), w2) : Nat}, +g3: {u3 == Nat.add(Tu.one(Tu.Of{3n}, i), w3) : Nat}, +g4: {u4 == Nat.add(Tu.one(Tu.Of{4n}, i), w4) : Nat}, +g5: {u5 == Nat.add(Tu.one(Tu.Of{5n}, i), w5) : Nat}, +gp: {0n == Tu.one(Tu.Past{12n}, i) : Nat}, +e0: {1n == Nat.add(Tu.one(Tu.Of{0n}, i), 1n) : Nat}, +e1: {v1 == Nat.add(Tu.one(Tu.Of{1n}, i), z1) : Nat}, +e2: {v2 == Nat.add(Tu.one(Tu.Of{2n}, i), z2) : Nat}, +e3: {v3 == Nat.add(Tu.one(Tu.Of{3n}, i), z3) : Nat}, +e4: {v4 == Nat.add(Tu.one(Tu.Of{4n}, i), z4) : Nat}, +e5: {v5 == Nat.add(Tu.one(Tu.Of{5n}, i), z5) : Nat},
  +gs: T.Le(s2, 1n+s), +go: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), w0, w1, w2, w3, w4, w5, z1, z2, z3, z4, z5, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  +p = {(%gp : {0n == Nat.add(_, 0n) : Nat}; {==}) : {0n == Nat.add(Tu.one(Tu.Past{12n}, i), 0n) : Nat}}
  (Oc.seat_nap(Tu.Of{0n}, i, done, rest, 1n, u0, w0, 1n, h0, g0, e0), (Oc.seat_nap(Tu.Of{1n}, i, done, rest, v1, u1, w1, z1, h1, g1, e1), (Oc.seat_nap(Tu.Of{2n}, i, done, rest, v2, u2, w2, z2, h2, g2, e2), (Oc.seat_nap(Tu.Of{3n}, i, done, rest, v3, u3, w3, z3, h3, g3, e3), (Oc.seat_nap(Tu.Of{4n}, i, done, rest, v4, u4, w4, z4, h4, g4, e4), (Oc.seat_nap(Tu.Of{5n}, i, done, rest, v5, u5, w5, z5, h5, g5, e5), (Oc.seat_nap(Tu.Past{12n}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p), (Oc.room_nap(i, done, rest, s, s2, 11n, hr, gs), Oc.fuel_nap(i, rest, o, o2, f, hf, go)))))))))

# The smelter hands an item to the outlet belt and wakes it if it slept.
def ord_give(+woke: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +w0: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Ord(1n+f, done, Con{0n, rest}, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o), +g0: {u0 == 1n+w0 : Nat}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(M.ones(woke), o)) ->
    Ord(f, Con{0n, done}, M.wake(woke, 5n, rest), w0, u1, u2, u3, u4, Nat.add(u5, M.ones(woke)), v1, v2, v3, v4, Nat.add(v5, M.ones(woke)), s2, 0n):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  (Oc.none_more(Tu.Of{0n}, woke, 5n, 0n <> done, rest, 1n, w0, {==}, Oc.seat_go(Tu.Of{0n}, 0n, done, rest, 1n, u0, w0, h0, g0)), (Oc.none_more(Tu.Of{1n}, woke, 5n, 0n <> done, rest, v1, u1, {==}, Oc.seat_go(Tu.Of{1n}, 0n, done, rest, v1, u1, u1, h1, {==})), (Oc.none_more(Tu.Of{2n}, woke, 5n, 0n <> done, rest, v2, u2, {==}, Oc.seat_go(Tu.Of{2n}, 0n, done, rest, v2, u2, u2, h2, {==})), (Oc.none_more(Tu.Of{3n}, woke, 5n, 0n <> done, rest, v3, u3, {==}, Oc.seat_go(Tu.Of{3n}, 0n, done, rest, v3, u3, u3, h3, {==})), (Oc.none_more(Tu.Of{4n}, woke, 5n, 0n <> done, rest, v4, u4, {==}, Oc.seat_go(Tu.Of{4n}, 0n, done, rest, v4, u4, u4, h4, {==})), (Oc.one_more(woke, 5n, 0n <> done, rest, v5, u5, {==}, Oc.seat_go(Tu.Of{5n}, 0n, done, rest, v5, u5, u5, h5, {==})), (Oc.none_more(Tu.Past{12n}, woke, 5n, 0n <> done, rest, 0n, 0n, {==}, Oc.seat_go(Tu.Past{12n}, 0n, done, rest, 0n, 0n, 0n, hp, {==})), (Oc.room_wake(woke, 5n, 0n <> done, rest, s, s2, 11n, Oc.room_go(0n, done, rest, s, 11n, hr), gs), Oc.fuel_wake(woke, 5n, 0n, rest, o, f, hf, go)))))))))
