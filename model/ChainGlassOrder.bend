import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The counts of the update order of the 4x2 of ChainGlassPlant.bend, from the general ones of PyraOrder.bend.
# u0, u1: visits to come of P and B, u5 to u7: of the belts for scrap and lead and the outlet belt. v5 to v7: the belts
# in the order. s: how many belts sleep. o: 1 if the outlet belt does. Written by explore/chains2/gen/gen_order.py.

def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Or.Seat(Tu.Of{0n}, done, todo, 1n, u0), M.Both(Or.Seat(Tu.Of{1n}, done, todo, 1n, u1), M.Both(Or.Seat(Tu.Of{5n}, done, todo, v5, u5), M.Both(Or.Seat(Tu.Of{6n}, done, todo, v6, u6), M.Both(Or.Seat(Tu.Of{7n}, done, todo, v7, u7), M.Both(Or.Seat(Tu.Past{11n}, done, todo, 0n, 0n), M.Both(Or.Room(done, todo, s, 8n), Or.Fuel(todo, o, f))))))))

def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +w0: Nat, +w1: Nat, +w5: Nat, +w6: Nat, +w7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u5, u6, u7, v5, v6, v7, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g5: {u5 == Nat.add(Tu.one(Tu.Of{5n}, i), w5) : Nat}, +g6: {u6 == Nat.add(Tu.one(Tu.Of{6n}, i), w6) : Nat}, +g7: {u7 == Nat.add(Tu.one(Tu.Of{7n}, i), w7) : Nat}, +gp: {0n == Tu.one(Tu.Past{11n}, i) : Nat}) -> Ord(f, Con{i, done}, rest, w0, w1, w5, w6, w7, v5, v6, v7, s, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h5, r5) = r1
  (h6, r6) = r5
  (h7, r7) = r6
  (hp, r9) = r7
  (hr, hf) = r9
  (Or.seat_go(Tu.Of{0n}, i, done, rest, 1n, u0, w0, h0, g0), (Or.seat_go(Tu.Of{1n}, i, done, rest, 1n, u1, w1, h1, g1), (Or.seat_go(Tu.Of{5n}, i, done, rest, v5, u5, w5, h5, g5), (Or.seat_go(Tu.Of{6n}, i, done, rest, v6, u6, w6, h6, g6), (Or.seat_go(Tu.Of{7n}, i, done, rest, v7, u7, w7, h7, g7), (Or.seat_go(Tu.Past{11n}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {0n == Nat.add(_, 0n) : Nat}; {==})), (Or.room_go(i, done, rest, s, 8n, hr), Or.fuel_go(i, rest, o, o, f, hf, A.le_succ(o)))))))))

def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +w0: Nat, +w1: Nat, +w5: Nat, +w6: Nat, +w7: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +z5: Nat, +z6: Nat, +z7: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u5, u6, u7, v5, v6, v7, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g5: {u5 == Nat.add(Tu.one(Tu.Of{5n}, i), w5) : Nat}, +g6: {u6 == Nat.add(Tu.one(Tu.Of{6n}, i), w6) : Nat}, +g7: {u7 == Nat.add(Tu.one(Tu.Of{7n}, i), w7) : Nat}, +gp: {0n == Tu.one(Tu.Past{11n}, i) : Nat}, +e0: {1n == Nat.add(Tu.one(Tu.Of{0n}, i), 1n) : Nat}, +e1: {1n == Nat.add(Tu.one(Tu.Of{1n}, i), 1n) : Nat}, +e5: {v5 == Nat.add(Tu.one(Tu.Of{5n}, i), z5) : Nat}, +e6: {v6 == Nat.add(Tu.one(Tu.Of{6n}, i), z6) : Nat}, +e7: {v7 == Nat.add(Tu.one(Tu.Of{7n}, i), z7) : Nat},
  +gs: T.Le(s2, 1n+s), +go: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), w0, w1, w5, w6, w7, z5, z6, z7, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h5, r5) = r1
  (h6, r6) = r5
  (h7, r7) = r6
  (hp, r9) = r7
  (hr, hf) = r9
  +p = {(%gp : {0n == Nat.add(_, 0n) : Nat}; {==}) : {0n == Nat.add(Tu.one(Tu.Past{11n}, i), 0n) : Nat}}
  (Or.seat_nap(Tu.Of{0n}, i, done, rest, 1n, u0, w0, 1n, h0, g0, e0), (Or.seat_nap(Tu.Of{1n}, i, done, rest, 1n, u1, w1, 1n, h1, g1, e1), (Or.seat_nap(Tu.Of{5n}, i, done, rest, v5, u5, w5, z5, h5, g5, e5), (Or.seat_nap(Tu.Of{6n}, i, done, rest, v6, u6, w6, z6, h6, g6, e6), (Or.seat_nap(Tu.Of{7n}, i, done, rest, v7, u7, w7, z7, h7, g7, e7), (Or.seat_nap(Tu.Past{11n}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p), (Or.room_nap(i, done, rest, s, s2, 8n, hr, gs), Or.fuel_nap(i, rest, o, o2, f, hf, go))))))))

# The mixer hands an item to the outlet belt and wakes it if it slept.
def ord_give(+woke: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u5: Nat, +u6: Nat, +u7: Nat, +w1: Nat, +v5: Nat, +v6: Nat, +v7: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Ord(1n+f, done, Con{1n, rest}, u0, u1, u5, u6, u7, v5, v6, v7, s, o), +g1: {u1 == 1n+w1 : Nat}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(M.ones(woke), o)) ->
    Ord(f, Con{1n, done}, M.wake(woke, 7n, rest), u0, w1, u5, u6, Nat.add(u7, M.ones(woke)), v5, v6, Nat.add(v7, M.ones(woke)), s2, 0n):
  (h0, r0) = h
  (h1, r1) = r0
  (h5, r5) = r1
  (h6, r6) = r5
  (h7, r7) = r6
  (hp, r9) = r7
  (hr, hf) = r9
  (Or.none_more(Tu.Of{0n}, woke, 7n, 1n <> done, rest, 1n, u0, {==}, Or.seat_go(Tu.Of{0n}, 1n, done, rest, 1n, u0, u0, h0, {==})), (Or.none_more(Tu.Of{1n}, woke, 7n, 1n <> done, rest, 1n, w1, {==}, Or.seat_go(Tu.Of{1n}, 1n, done, rest, 1n, u1, w1, h1, g1)), (Or.none_more(Tu.Of{5n}, woke, 7n, 1n <> done, rest, v5, u5, {==}, Or.seat_go(Tu.Of{5n}, 1n, done, rest, v5, u5, u5, h5, {==})), (Or.none_more(Tu.Of{6n}, woke, 7n, 1n <> done, rest, v6, u6, {==}, Or.seat_go(Tu.Of{6n}, 1n, done, rest, v6, u6, u6, h6, {==})), (Or.one_more(woke, 7n, 1n <> done, rest, v7, u7, {==}, Or.seat_go(Tu.Of{7n}, 1n, done, rest, v7, u7, u7, h7, {==})), (Or.none_more(Tu.Past{11n}, woke, 7n, 1n <> done, rest, 0n, 0n, {==}, Or.seat_go(Tu.Past{11n}, 1n, done, rest, 0n, 0n, 0n, hp, {==})), (Or.room_wake(woke, 7n, 1n <> done, rest, s, s2, 8n, Or.room_go(1n, done, rest, s, 8n, hr), gs), Or.fuel_wake(woke, 7n, 1n, rest, o, f, hf, go))))))))
