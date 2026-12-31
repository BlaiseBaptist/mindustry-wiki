import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The counts of the update order of the 4x3 of BlastChainPlant.bend, from the general ones of
# PyraOrder.bend. Written by explore/blast/chain/gen_order.py.

# u0, u1: visits to come of the mixers P and B, u3 to u9: of the belts for sand, coal, lead,
# spore pods and the outlet belt. v3 to v9: the belts in the order. s: how many belts sleep. o: 1
# if the outlet belt does.
def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u6: Nat, +u7: Nat, +u8: Nat, +u9: Nat, +v3: Nat, +v6: Nat, +v7: Nat, +v8: Nat, +v9: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Or.Seat(Tu.Of{0n}, done, todo, 1n, u0), M.Both(Or.Seat(Tu.Of{1n}, done, todo, 1n, u1), M.Both(Or.Seat(Tu.Of{3n}, done, todo, v3, u3), M.Both(Or.Seat(Tu.Of{6n}, done, todo, v6, u6), M.Both(Or.Seat(Tu.Of{7n}, done, todo, v7, u7), M.Both(Or.Seat(Tu.Of{8n}, done, todo, v8, u8), M.Both(Or.Seat(Tu.Of{9n}, done, todo, v9, u9), M.Both(Or.Seat(Tu.Past{15n}, done, todo, 0n, 0n), M.Both(Or.Room(done, todo, s, 11n), Or.Fuel(todo, o, f))))))))))

def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u6: Nat, +u7: Nat, +u8: Nat, +u9: Nat, +w0: Nat, +w1: Nat, +w3: Nat, +w6: Nat, +w7: Nat, +w8: Nat, +w9: Nat, +v3: Nat, +v6: Nat, +v7: Nat, +v8: Nat, +v9: Nat, +s: Nat, +o: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u3, u6, u7, u8, u9, v3, v6, v7, v8, v9, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g3: {u3 == Nat.add(Tu.one(Tu.Of{3n}, i), w3) : Nat}, +g6: {u6 == Nat.add(Tu.one(Tu.Of{6n}, i), w6) : Nat}, +g7: {u7 == Nat.add(Tu.one(Tu.Of{7n}, i), w7) : Nat}, +g8: {u8 == Nat.add(Tu.one(Tu.Of{8n}, i), w8) : Nat}, +g9: {u9 == Nat.add(Tu.one(Tu.Of{9n}, i), w9) : Nat}, +gp: {0n == Tu.one(Tu.Past{15n}, i) : Nat}) -> Ord(f, Con{i, done}, rest, w0, w1, w3, w6, w7, w8, w9, v3, v6, v7, v8, v9, s, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h6, r6) = r3
  (h7, r7) = r6
  (h8, r8) = r7
  (h9, r9) = r8
  (hp, r9) = r9
  (hr, hf) = r9
  (Or.seat_go(Tu.Of{0n}, i, done, rest, 1n, u0, w0, h0, g0), (Or.seat_go(Tu.Of{1n}, i, done, rest, 1n, u1, w1, h1, g1), (Or.seat_go(Tu.Of{3n}, i, done, rest, v3, u3, w3, h3, g3), (Or.seat_go(Tu.Of{6n}, i, done, rest, v6, u6, w6, h6, g6), (Or.seat_go(Tu.Of{7n}, i, done, rest, v7, u7, w7, h7, g7), (Or.seat_go(Tu.Of{8n}, i, done, rest, v8, u8, w8, h8, g8), (Or.seat_go(Tu.Of{9n}, i, done, rest, v9, u9, w9, h9, g9), (Or.seat_go(Tu.Past{15n}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {0n == Nat.add(_, 0n) : Nat}; {==})), (Or.room_go(i, done, rest, s, 11n, hr), Or.fuel_go(i, rest, o, o, f, hf, A.le_succ(o)))))))))))

def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u6: Nat, +u7: Nat, +u8: Nat, +u9: Nat, +w0: Nat, +w1: Nat, +w3: Nat, +w6: Nat, +w7: Nat, +w8: Nat, +w9: Nat, +v3: Nat, +v6: Nat, +v7: Nat, +v8: Nat, +v9: Nat, +z3: Nat, +z6: Nat, +z7: Nat, +z8: Nat, +z9: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u3, u6, u7, u8, u9, v3, v6, v7, v8, v9, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g3: {u3 == Nat.add(Tu.one(Tu.Of{3n}, i), w3) : Nat}, +g6: {u6 == Nat.add(Tu.one(Tu.Of{6n}, i), w6) : Nat}, +g7: {u7 == Nat.add(Tu.one(Tu.Of{7n}, i), w7) : Nat}, +g8: {u8 == Nat.add(Tu.one(Tu.Of{8n}, i), w8) : Nat}, +g9: {u9 == Nat.add(Tu.one(Tu.Of{9n}, i), w9) : Nat}, +gp: {0n == Tu.one(Tu.Past{15n}, i) : Nat}, +e0: {1n == Nat.add(Tu.one(Tu.Of{0n}, i), 1n) : Nat}, +e1: {1n == Nat.add(Tu.one(Tu.Of{1n}, i), 1n) : Nat}, +e3: {v3 == Nat.add(Tu.one(Tu.Of{3n}, i), z3) : Nat}, +e6: {v6 == Nat.add(Tu.one(Tu.Of{6n}, i), z6) : Nat}, +e7: {v7 == Nat.add(Tu.one(Tu.Of{7n}, i), z7) : Nat}, +e8: {v8 == Nat.add(Tu.one(Tu.Of{8n}, i), z8) : Nat}, +e9: {v9 == Nat.add(Tu.one(Tu.Of{9n}, i), z9) : Nat},
  +gs: T.Le(s2, 1n+s), +go: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), w0, w1, w3, w6, w7, w8, w9, z3, z6, z7, z8, z9, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h6, r6) = r3
  (h7, r7) = r6
  (h8, r8) = r7
  (h9, r9) = r8
  (hp, r9) = r9
  (hr, hf) = r9
  +p = {(%gp : {0n == Nat.add(_, 0n) : Nat}; {==}) : {0n == Nat.add(Tu.one(Tu.Past{15n}, i), 0n) : Nat}}
  (Or.seat_nap(Tu.Of{0n}, i, done, rest, 1n, u0, w0, 1n, h0, g0, e0), (Or.seat_nap(Tu.Of{1n}, i, done, rest, 1n, u1, w1, 1n, h1, g1, e1), (Or.seat_nap(Tu.Of{3n}, i, done, rest, v3, u3, w3, z3, h3, g3, e3), (Or.seat_nap(Tu.Of{6n}, i, done, rest, v6, u6, w6, z6, h6, g6, e6), (Or.seat_nap(Tu.Of{7n}, i, done, rest, v7, u7, w7, z7, h7, g7, e7), (Or.seat_nap(Tu.Of{8n}, i, done, rest, v8, u8, w8, z8, h8, g8, e8), (Or.seat_nap(Tu.Of{9n}, i, done, rest, v9, u9, w9, z9, h9, g9, e9), (Or.seat_nap(Tu.Past{15n}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p), (Or.room_nap(i, done, rest, s, s2, 11n, hr, gs), Or.fuel_nap(i, rest, o, o2, f, hf, go))))))))))

# The mixer hands an item to the outlet belt and wakes it if it slept.
def ord_give(+woke: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u6: Nat, +u7: Nat, +u8: Nat, +u9: Nat, +w1: Nat, +v3: Nat, +v6: Nat, +v7: Nat, +v8: Nat, +v9: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Ord(1n+f, done, Con{1n, rest}, u0, u1, u3, u6, u7, u8, u9, v3, v6, v7, v8, v9, s, o), +g1: {u1 == 1n+w1 : Nat}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(M.ones(woke), o)) ->
    Ord(f, Con{1n, done}, M.wake(woke, 9n, rest), u0, w1, u3, u6, u7, u8, Nat.add(u9, M.ones(woke)), v3, v6, v7, v8, Nat.add(v9, M.ones(woke)), s2, 0n):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h6, r6) = r3
  (h7, r7) = r6
  (h8, r8) = r7
  (h9, r9) = r8
  (hp, r9) = r9
  (hr, hf) = r9
  (Or.none_more(Tu.Of{0n}, woke, 9n, 1n <> done, rest, 1n, u0, {==}, Or.seat_go(Tu.Of{0n}, 1n, done, rest, 1n, u0, u0, h0, {==})), (Or.none_more(Tu.Of{1n}, woke, 9n, 1n <> done, rest, 1n, w1, {==}, Or.seat_go(Tu.Of{1n}, 1n, done, rest, 1n, u1, w1, h1, g1)), (Or.none_more(Tu.Of{3n}, woke, 9n, 1n <> done, rest, v3, u3, {==}, Or.seat_go(Tu.Of{3n}, 1n, done, rest, v3, u3, u3, h3, {==})), (Or.none_more(Tu.Of{6n}, woke, 9n, 1n <> done, rest, v6, u6, {==}, Or.seat_go(Tu.Of{6n}, 1n, done, rest, v6, u6, u6, h6, {==})), (Or.none_more(Tu.Of{7n}, woke, 9n, 1n <> done, rest, v7, u7, {==}, Or.seat_go(Tu.Of{7n}, 1n, done, rest, v7, u7, u7, h7, {==})), (Or.none_more(Tu.Of{8n}, woke, 9n, 1n <> done, rest, v8, u8, {==}, Or.seat_go(Tu.Of{8n}, 1n, done, rest, v8, u8, u8, h8, {==})), (Or.one_more(woke, 9n, 1n <> done, rest, v9, u9, {==}, Or.seat_go(Tu.Of{9n}, 1n, done, rest, v9, u9, u9, h9, {==})), (Or.none_more(Tu.Past{15n}, woke, 9n, 1n <> done, rest, 0n, 0n, {==}, Or.seat_go(Tu.Past{15n}, 1n, done, rest, 0n, 0n, 0n, hp, {==})), (Or.room_wake(woke, 9n, 1n <> done, rest, s, s2, 11n, Or.room_go(1n, done, rest, s, 11n, hr), gs), Or.fuel_wake(woke, 9n, 1n, rest, o, f, hf, go))))))))))
