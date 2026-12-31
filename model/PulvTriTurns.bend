import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraOrder.bend as O
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The update order of the 7x1 of PulvTri within a tick.
# Written by explore/pulver/proof/triturns.py and pre.py,
# after PulvManyTurns of claude/bend2-pulver2.
#
# u0 to u2: 1 if the pulverizer still has its turn, u4: the unloader. u5, u7, u8: the same
# for the belts, whose rest is n5, n7, n8. A turn costs one, and a pulverizer can wake
# a belt, so it counts twice. f turns are enough.

def Fuel(+todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +f: Nat) -> Data:
  T.Le(Nat.add(Tu.tally(todo, Tu.Each{}), Nat.add(u0, Nat.add(u1, u2))), f)

def Seats(+done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat) -> Data:
  M.Both(O.Seat(Tu.Of{0n}, done, todo, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, todo, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, todo, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, todo, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, todo, O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, todo, O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, todo, O.awake(n8), u8)))))))

def asleep(+n5: Nat, +n7: Nat, +n8: Nat) -> Nat:
  Nat.add(O.slept(n5), Nat.add(O.slept(n7), O.slept(n8)))

def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat) -> Data:
  M.Both(Seats(done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8), M.Both(O.Cnt(Tu.Past{12n}, done, todo, 0n), M.Both(O.Room(done, todo, asleep(n5, n7, n8), 10n), Fuel(todo, u0, u1, u2, f))))

# The law ord_go: g0 to g10 say what each count loses by this turn.
def less_le(+o: Nat, +u: Nat, +w: Nat, +e: {u == Nat.add(o, w) : Nat}) -> T.Le(w, u):
  %Equal.sym(Nat, u, Nat.add(o, w), e) : T.Le(w, _)
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{0n}}}, [], [w, o], Unit{}, {==})

# The block stays awake.
law ord_go:
  for +i: Nat
  for +f: Nat
  for +done: +List<Nat>
  for +rest: +List<Nat>
  for +u0: Nat
  for +u1: Nat
  for +u2: Nat
  for +u4: Nat
  for +u5: Nat
  for +u7: Nat
  for +u8: Nat
  for +w0: Nat
  for +w1: Nat
  for +w2: Nat
  for +w4: Nat
  for +w5: Nat
  for +w7: Nat
  for +w8: Nat
  for +n5: Nat
  for +n7: Nat
  for +n8: Nat
  for h: Ord(1n+f, done, Con{i, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)
  for +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}
  for +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}
  for +g2: {u2 == Nat.add(Tu.one(Tu.Of{2n}, i), w2) : Nat}
  for +g4: {u4 == Nat.add(Tu.one(Tu.Of{4n}, i), w4) : Nat}
  for +g5: {u5 == Nat.add(Tu.one(Tu.Of{5n}, i), w5) : Nat}
  for +g7: {u7 == Nat.add(Tu.one(Tu.Of{7n}, i), w7) : Nat}
  for +g8: {u8 == Nat.add(Tu.one(Tu.Of{8n}, i), w8) : Nat}
  Ord(f, Con{i, done}, rest, w0, w1, w2, w4, w5, w7, w8, n5, n7, n8)

def ord_go(i, f, done, rest, u0, u1, u2, u4, u5, u7, u8, w0, w1, w2, w4, w5, w7, w8, n5, n7, n8, h, g0, g1, g2, g4, g5, g7, g8):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, u2))), Nat.add(1n, f))}
  ((O.seat_go(Tu.Of{0n}, i, done, rest, 1n, u0, w0, h0, g0), (O.seat_go(Tu.Of{1n}, i, done, rest, 1n, u1, w1, h1, g1), (O.seat_go(Tu.Of{2n}, i, done, rest, 1n, u2, w2, h2, g2), (O.seat_go(Tu.Of{4n}, i, done, rest, 1n, u4, w4, h4, g4), (O.seat_go(Tu.Of{5n}, i, done, rest, O.awake(n5), u5, w5, h5, g5), (O.seat_go(Tu.Of{7n}, i, done, rest, O.awake(n7), u7, w7, h7, g7), O.seat_go(Tu.Of{8n}, i, done, rest, O.awake(n8), u8, w8, h8, g8))))))),
    (O.cnt_go(Tu.Past{12n}, i, done, rest, 0n, past), (O.room_go(i, done, rest, asleep(n5, n7, n8), 10n, room),
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.K{1n}, T.V{4n}}}, T.Claim{T.V{1n}, T.V{5n}}, T.Claim{T.V{2n}, T.V{6n}}, T.Claim{T.V{3n}, T.V{7n}}], [Tu.tally(rest, Tu.Each{}), w0, w1, w2, f, u0, u1, u2], (fuel, (less_le(Tu.one(Tu.Of{0n}, i), u0, w0, g0), (less_le(Tu.one(Tu.Of{1n}, i), u1, w1, g1), (less_le(Tu.one(Tu.Of{2n}, i), u2, w2, g2), Unit{})))), {==}))))

# After a pulverizer's turn one more turn is free, for a belt it wakes.
def Spare(+rest: +List<Nat>, +w0: Nat, +w1: Nat, +w2: Nat, +f: Nat) -> Data:
  T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(w0, Nat.add(w1, w2))), f)

def ord_spare(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +w4: Nat, +w5: Nat, +w7: Nat, +w8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8), +one: {Nat.add(u0, Nat.add(u1, u2)) == 1n+Nat.add(w0, Nat.add(w1, w2)) : Nat}) -> Spare(rest, w0, w1, w2, f):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel_))) = h
  +fuel = {(%one : T.Le(Nat.add(1n+Tu.tally(rest, Tu.Each{}), _), 1n+f); fuel_) : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(1n, Nat.add(w0, Nat.add(w1, w2)))), Nat.add(1n, f))}
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [Tu.tally(rest, Tu.Each{}), w0, w1, w2, f], (fuel, Unit{}), {==})

def both_one(c: Bool) -> {Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def past_more(+woke: Bool, +i: Nat, +done: +List<Nat>, +todo: +List<Nat>, +e: {Tu.one(Tu.Past{12n}, i) == 0n : Nat}, +h: O.Cnt(Tu.Past{12n}, done, todo, 0n)) -> O.Cnt(Tu.Past{12n}, done, M.wake(woke, i, todo), 0n):
  %A.mul_zero(M.ones(woke)) : O.Cnt(Tu.Past{12n}, done, M.wake(woke, i, todo), _)
  %e : O.Cnt(Tu.Past{12n}, done, M.wake(woke, i, todo), Nat.mul(M.ones(woke), _))
  O.cnt_wake(Tu.Past{12n}, woke, i, done, todo, 0n, h)

def ones_most(c: Bool) -> T.Le(M.ones(c), 1n):
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def fuel_wake(+woke: Bool, +i: Nat, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +f: Nat, +spare: Spare(todo, u0, u1, u2, f)) -> Fuel(M.wake(woke, i, todo), u0, u1, u2, f):
  %Equal.sym(Nat, Tu.tally(M.wake(woke, i, todo), Tu.Each{}), Nat.add(Tu.tally(todo, Tu.Each{}), Nat.mul(M.ones(woke), 1n)), Tu.tally_wake(woke, i, todo, Tu.Each{})) : T.Le(Nat.add(_, Nat.add(u0, Nat.add(u1, u2))), f)
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : T.Le(Nat.add(Nat.add(Tu.tally(todo, Tu.Each{}), _), Nat.add(u0, Nat.add(u1, u2))), f)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{5n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), M.ones(woke), u0, u1, u2, f], (spare, (ones_most(woke), Unit{})), {==})

# Belt 5 gets an item: if it slept, it goes to the end of the order.
def ord_wake5(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, +spare: Spare(todo, u0, u1, u2, f), h: Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Ord(f, done, M.wake(Nat.is_eq(n5, 60n), 5n, todo), u0, u1, u2, u4, Nat.add(u5, O.slept(n5)), u7, u8, 0n, n7, n8):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel))) = h
  ((O.none_more(Tu.Of{0n}, Nat.is_eq(n5, 60n), 5n, done, todo, 1n, u0, {==}, h0), (O.none_more(Tu.Of{1n}, Nat.is_eq(n5, 60n), 5n, done, todo, 1n, u1, {==}, h1), (O.none_more(Tu.Of{2n}, Nat.is_eq(n5, 60n), 5n, done, todo, 1n, u2, {==}, h2), (O.none_more(Tu.Of{4n}, Nat.is_eq(n5, 60n), 5n, done, todo, 1n, u4, {==}, h4), ((%both_one(Nat.is_eq(n5, 60n)) : O.Seat(Tu.Of{5n}, done, M.wake(Nat.is_eq(n5, 60n), 5n, todo), _, Nat.add(u5, O.slept(n5))); O.one_more(Nat.is_eq(n5, 60n), 5n, done, todo, O.awake(n5), u5, {==}, h5)), (O.none_more(Tu.Of{7n}, Nat.is_eq(n5, 60n), 5n, done, todo, O.awake(n7), u7, {==}, h7), O.none_more(Tu.Of{8n}, Nat.is_eq(n5, 60n), 5n, done, todo, O.awake(n8), u8, {==}, h8))))))),
    (past_more(Nat.is_eq(n5, 60n), 5n, done, todo, {==}, past), (O.room_wake(Nat.is_eq(n5, 60n), 5n, done, todo, asleep(n5, n7, n8), asleep(0n, n7, n8), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [O.slept(n5), O.slept(n7), O.slept(n8)], Unit{}, {==})),
      fuel_wake(Nat.is_eq(n5, 60n), 5n, todo, u0, u1, u2, f, spare))))

# Belt 7 gets an item: if it slept, it goes to the end of the order.
def ord_wake7(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, +spare: Spare(todo, u0, u1, u2, f), h: Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Ord(f, done, M.wake(Nat.is_eq(n7, 60n), 7n, todo), u0, u1, u2, u4, u5, Nat.add(u7, O.slept(n7)), u8, n5, 0n, n8):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel))) = h
  ((O.none_more(Tu.Of{0n}, Nat.is_eq(n7, 60n), 7n, done, todo, 1n, u0, {==}, h0), (O.none_more(Tu.Of{1n}, Nat.is_eq(n7, 60n), 7n, done, todo, 1n, u1, {==}, h1), (O.none_more(Tu.Of{2n}, Nat.is_eq(n7, 60n), 7n, done, todo, 1n, u2, {==}, h2), (O.none_more(Tu.Of{4n}, Nat.is_eq(n7, 60n), 7n, done, todo, 1n, u4, {==}, h4), (O.none_more(Tu.Of{5n}, Nat.is_eq(n7, 60n), 7n, done, todo, O.awake(n5), u5, {==}, h5), ((%both_one(Nat.is_eq(n7, 60n)) : O.Seat(Tu.Of{7n}, done, M.wake(Nat.is_eq(n7, 60n), 7n, todo), _, Nat.add(u7, O.slept(n7))); O.one_more(Nat.is_eq(n7, 60n), 7n, done, todo, O.awake(n7), u7, {==}, h7)), O.none_more(Tu.Of{8n}, Nat.is_eq(n7, 60n), 7n, done, todo, O.awake(n8), u8, {==}, h8))))))),
    (past_more(Nat.is_eq(n7, 60n), 7n, done, todo, {==}, past), (O.room_wake(Nat.is_eq(n7, 60n), 7n, done, todo, asleep(n5, n7, n8), asleep(n5, 0n, n8), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.V{2n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [O.slept(n7), O.slept(n5), O.slept(n8)], Unit{}, {==})),
      fuel_wake(Nat.is_eq(n7, 60n), 7n, todo, u0, u1, u2, f, spare))))

# Belt 8 gets an item: if it slept, it goes to the end of the order.
def ord_wake8(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, +spare: Spare(todo, u0, u1, u2, f), h: Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Ord(f, done, M.wake(Nat.is_eq(n8, 60n), 8n, todo), u0, u1, u2, u4, u5, u7, Nat.add(u8, O.slept(n8)), n5, n7, 0n):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel))) = h
  ((O.none_more(Tu.Of{0n}, Nat.is_eq(n8, 60n), 8n, done, todo, 1n, u0, {==}, h0), (O.none_more(Tu.Of{1n}, Nat.is_eq(n8, 60n), 8n, done, todo, 1n, u1, {==}, h1), (O.none_more(Tu.Of{2n}, Nat.is_eq(n8, 60n), 8n, done, todo, 1n, u2, {==}, h2), (O.none_more(Tu.Of{4n}, Nat.is_eq(n8, 60n), 8n, done, todo, 1n, u4, {==}, h4), (O.none_more(Tu.Of{5n}, Nat.is_eq(n8, 60n), 8n, done, todo, O.awake(n5), u5, {==}, h5), (O.none_more(Tu.Of{7n}, Nat.is_eq(n8, 60n), 8n, done, todo, O.awake(n7), u7, {==}, h7), (%both_one(Nat.is_eq(n8, 60n)) : O.Seat(Tu.Of{8n}, done, M.wake(Nat.is_eq(n8, 60n), 8n, todo), _, Nat.add(u8, O.slept(n8))); O.one_more(Nat.is_eq(n8, 60n), 8n, done, todo, O.awake(n8), u8, {==}, h8)))))))),
    (past_more(Nat.is_eq(n8, 60n), 8n, done, todo, {==}, past), (O.room_wake(Nat.is_eq(n8, 60n), 8n, done, todo, asleep(n5, n7, n8), asleep(n5, n7, 0n), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{0n}}}}, [], [O.slept(n8), O.slept(n5), O.slept(n7)], Unit{}, {==})),
      fuel_wake(Nat.is_eq(n8, 60n), 8n, todo, u0, u1, u2, f, spare))))

def fuel_nap(+rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +f: Nat, +fuel: T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, u2))), Nat.add(1n, f))) -> Fuel(M.swap(rest), u0, u1, u2, f):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Each{}), Tu.tally(rest, Tu.Each{}), Tu.tally_swap(rest, Tu.Each{})) : T.Le(Nat.add(_, Nat.add(u0, Nat.add(u1, u2))), f)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [Tu.tally(rest, Tu.Each{}), u0, u1, u2, f], (fuel, Unit{}), {==})

# Belt 5 had its turn: it stays, or it falls asleep and the last in the order takes its place.
def After5(slept: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat) -> Data:
  match slept:
    case True{}:
      Ord(f, done, M.swap(rest), u0, u1, u2, u4, 0n, u7, u8, n5, n7, n8)
    case False{}:
      Ord(f, Con{5n, done}, rest, u0, u1, u2, u4, 0n, u7, u8, n5, n7, n8)

def fall5(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{5n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{5n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{5n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, Con{5n, rest}, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, Con{5n, rest}, M.ones(Bool.not(False{})), 1n), M.Both(O.Seat(Tu.Of{7n}, done, Con{5n, rest}, O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, Con{5n, rest}, O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, Con{5n, rest}, 0n), M.Both(O.Room(done, Con{5n, rest}, Nat.add(M.ones(False{}), Nat.add(O.slept(n7), O.slept(n8))), 10n), Fuel(Con{5n, rest}, u0, u1, u2, 1n+f))))) -> M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, M.swap(rest), 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, M.swap(rest), M.ones(Bool.not(True{})), 0n), M.Both(O.Seat(Tu.Of{7n}, done, M.swap(rest), O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, M.swap(rest), O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(M.ones(True{}), Nat.add(O.slept(n7), O.slept(n8))), 10n), Fuel(M.swap(rest), u0, u1, u2, f)))):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, u2))), Nat.add(1n, f))}
  ((O.seat_nap(Tu.Of{0n}, 5n, done, rest, 1n, u0, u0, 1n, h0, {==}, {==}), (O.seat_nap(Tu.Of{1n}, 5n, done, rest, 1n, u1, u1, 1n, h1, {==}, {==}), (O.seat_nap(Tu.Of{2n}, 5n, done, rest, 1n, u2, u2, 1n, h2, {==}, {==}), (O.seat_nap(Tu.Of{4n}, 5n, done, rest, 1n, u4, u4, 1n, h4, {==}, {==}), (O.seat_nap(Tu.Of{5n}, 5n, done, rest, 1n, 1n, 0n, 0n, h5, {==}, {==}), (O.seat_nap(Tu.Of{7n}, 5n, done, rest, O.awake(n7), u7, u7, O.awake(n7), h7, {==}, {==}), O.seat_nap(Tu.Of{8n}, 5n, done, rest, O.awake(n8), u8, u8, O.awake(n8), h8, {==}, {==}))))))), (O.cnt_nap(Tu.Past{12n}, 5n, done, rest, 0n, past), (O.room_nap(5n, done, rest, Nat.add(0n, Nat.add(O.slept(n7), O.slept(n8))), Nat.add(1n, Nat.add(O.slept(n7), O.slept(n8))), 10n, room, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}}}, [], [O.slept(n7), O.slept(n8)], Unit{}, {==})),
    fuel_nap(rest, u0, u1, u2, f, fuel))))

def ord_belt5(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, +m: Nat, +was: {Nat.is_eq(n5, 60n) == False{} : Bool}, +now: {Nat.is_eq(m, 60n) == c : Bool}, h: Ord(1n+f, done, Con{5n, rest}, u0, u1, u2, u4, 1n, u7, u8, n5, n7, n8)) -> After5(c, f, done, rest, u0, u1, u2, u4, u5, u7, u8, m, n7, n8):
  match c:
    case False{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), False{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, Con{5n, done}, rest, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, Con{5n, done}, rest, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, Con{5n, done}, rest, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, Con{5n, done}, rest, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, Con{5n, done}, rest, M.ones(Bool.not(_)), 0n), M.Both(O.Seat(Tu.Of{7n}, Con{5n, done}, rest, O.awake(n7), u7), O.Seat(Tu.Of{8n}, Con{5n, done}, rest, O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, Con{5n, done}, rest, 0n), M.Both(O.Room(Con{5n, done}, rest, Nat.add(M.ones(_), Nat.add(O.slept(n7), O.slept(n8))), 10n), Fuel(rest, u0, u1, u2, f))))
      ord_go(5n, f, done, rest, u0, u1, u2, u4, 1n, u7, u8, u0, u1, u2, u4, 0n, u7, u8, 0n, n7, n8,
        (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{5n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{5n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{5n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, Con{5n, rest}, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, Con{5n, rest}, M.ones(Bool.not(_)), 1n), M.Both(O.Seat(Tu.Of{7n}, done, Con{5n, rest}, O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, Con{5n, rest}, O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, Con{5n, rest}, 0n), M.Both(O.Room(done, Con{5n, rest}, Nat.add(M.ones(_), Nat.add(O.slept(n7), O.slept(n8))), 10n), Fuel(Con{5n, rest}, u0, u1, u2, 1n+f)))); h), {==}, {==}, {==}, {==}, {==}, {==}, {==})
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, M.swap(rest), 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, M.swap(rest), M.ones(Bool.not(_)), 0n), M.Both(O.Seat(Tu.Of{7n}, done, M.swap(rest), O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, M.swap(rest), O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(M.ones(_), Nat.add(O.slept(n7), O.slept(n8))), 10n), Fuel(M.swap(rest), u0, u1, u2, f))))
      fall5(f, done, rest, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8, (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{5n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{5n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{5n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, Con{5n, rest}, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, Con{5n, rest}, M.ones(Bool.not(_)), 1n), M.Both(O.Seat(Tu.Of{7n}, done, Con{5n, rest}, O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, Con{5n, rest}, O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, Con{5n, rest}, 0n), M.Both(O.Room(done, Con{5n, rest}, Nat.add(M.ones(_), Nat.add(O.slept(n7), O.slept(n8))), 10n), Fuel(Con{5n, rest}, u0, u1, u2, 1n+f)))); h))

# Belt 7 had its turn: it stays, or it falls asleep and the last in the order takes its place.
def After7(slept: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat) -> Data:
  match slept:
    case True{}:
      Ord(f, done, M.swap(rest), u0, u1, u2, u4, u5, 0n, u8, n5, n7, n8)
    case False{}:
      Ord(f, Con{7n, done}, rest, u0, u1, u2, u4, u5, 0n, u8, n5, n7, n8)

def fall7(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{7n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{7n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{7n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, Con{7n, rest}, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, Con{7n, rest}, O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, Con{7n, rest}, M.ones(Bool.not(False{})), 1n), O.Seat(Tu.Of{8n}, done, Con{7n, rest}, O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, Con{7n, rest}, 0n), M.Both(O.Room(done, Con{7n, rest}, Nat.add(O.slept(n5), Nat.add(M.ones(False{}), O.slept(n8))), 10n), Fuel(Con{7n, rest}, u0, u1, u2, 1n+f))))) -> M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, M.swap(rest), 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, M.swap(rest), O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, M.swap(rest), M.ones(Bool.not(True{})), 0n), O.Seat(Tu.Of{8n}, done, M.swap(rest), O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(O.slept(n5), Nat.add(M.ones(True{}), O.slept(n8))), 10n), Fuel(M.swap(rest), u0, u1, u2, f)))):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, u2))), Nat.add(1n, f))}
  ((O.seat_nap(Tu.Of{0n}, 7n, done, rest, 1n, u0, u0, 1n, h0, {==}, {==}), (O.seat_nap(Tu.Of{1n}, 7n, done, rest, 1n, u1, u1, 1n, h1, {==}, {==}), (O.seat_nap(Tu.Of{2n}, 7n, done, rest, 1n, u2, u2, 1n, h2, {==}, {==}), (O.seat_nap(Tu.Of{4n}, 7n, done, rest, 1n, u4, u4, 1n, h4, {==}, {==}), (O.seat_nap(Tu.Of{5n}, 7n, done, rest, O.awake(n5), u5, u5, O.awake(n5), h5, {==}, {==}), (O.seat_nap(Tu.Of{7n}, 7n, done, rest, 1n, 1n, 0n, 0n, h7, {==}, {==}), O.seat_nap(Tu.Of{8n}, 7n, done, rest, O.awake(n8), u8, u8, O.awake(n8), h8, {==}, {==}))))))), (O.cnt_nap(Tu.Past{12n}, 7n, done, rest, 0n, past), (O.room_nap(7n, done, rest, Nat.add(O.slept(n5), Nat.add(0n, O.slept(n8))), Nat.add(O.slept(n5), Nat.add(1n, O.slept(n8))), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}}}, [], [O.slept(n5), O.slept(n8)], Unit{}, {==})),
    fuel_nap(rest, u0, u1, u2, f, fuel))))

def ord_belt7(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, +m: Nat, +was: {Nat.is_eq(n7, 60n) == False{} : Bool}, +now: {Nat.is_eq(m, 60n) == c : Bool}, h: Ord(1n+f, done, Con{7n, rest}, u0, u1, u2, u4, u5, 1n, u8, n5, n7, n8)) -> After7(c, f, done, rest, u0, u1, u2, u4, u5, u7, u8, n5, m, n8):
  match c:
    case False{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), False{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, Con{7n, done}, rest, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, Con{7n, done}, rest, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, Con{7n, done}, rest, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, Con{7n, done}, rest, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, Con{7n, done}, rest, O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, Con{7n, done}, rest, M.ones(Bool.not(_)), 0n), O.Seat(Tu.Of{8n}, Con{7n, done}, rest, O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, Con{7n, done}, rest, 0n), M.Both(O.Room(Con{7n, done}, rest, Nat.add(O.slept(n5), Nat.add(M.ones(_), O.slept(n8))), 10n), Fuel(rest, u0, u1, u2, f))))
      ord_go(7n, f, done, rest, u0, u1, u2, u4, u5, 1n, u8, u0, u1, u2, u4, u5, 0n, u8, n5, 0n, n8,
        (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{7n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{7n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{7n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, Con{7n, rest}, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, Con{7n, rest}, O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, Con{7n, rest}, M.ones(Bool.not(_)), 1n), O.Seat(Tu.Of{8n}, done, Con{7n, rest}, O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, Con{7n, rest}, 0n), M.Both(O.Room(done, Con{7n, rest}, Nat.add(O.slept(n5), Nat.add(M.ones(_), O.slept(n8))), 10n), Fuel(Con{7n, rest}, u0, u1, u2, 1n+f)))); h), {==}, {==}, {==}, {==}, {==}, {==}, {==})
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, M.swap(rest), 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, M.swap(rest), O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, M.swap(rest), M.ones(Bool.not(_)), 0n), O.Seat(Tu.Of{8n}, done, M.swap(rest), O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(O.slept(n5), Nat.add(M.ones(_), O.slept(n8))), 10n), Fuel(M.swap(rest), u0, u1, u2, f))))
      fall7(f, done, rest, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8, (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{7n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{7n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{7n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, Con{7n, rest}, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, Con{7n, rest}, O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, Con{7n, rest}, M.ones(Bool.not(_)), 1n), O.Seat(Tu.Of{8n}, done, Con{7n, rest}, O.awake(n8), u8))))))), M.Both(O.Cnt(Tu.Past{12n}, done, Con{7n, rest}, 0n), M.Both(O.Room(done, Con{7n, rest}, Nat.add(O.slept(n5), Nat.add(M.ones(_), O.slept(n8))), 10n), Fuel(Con{7n, rest}, u0, u1, u2, 1n+f)))); h))

# Belt 8 had its turn: it stays, or it falls asleep and the last in the order takes its place.
def After8(slept: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat) -> Data:
  match slept:
    case True{}:
      Ord(f, done, M.swap(rest), u0, u1, u2, u4, u5, u7, 0n, n5, n7, n8)
    case False{}:
      Ord(f, Con{8n, done}, rest, u0, u1, u2, u4, u5, u7, 0n, n5, n7, n8)

def fall8(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{8n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{8n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{8n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, Con{8n, rest}, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, Con{8n, rest}, O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, Con{8n, rest}, O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, Con{8n, rest}, M.ones(Bool.not(False{})), 1n))))))), M.Both(O.Cnt(Tu.Past{12n}, done, Con{8n, rest}, 0n), M.Both(O.Room(done, Con{8n, rest}, Nat.add(O.slept(n5), Nat.add(O.slept(n7), M.ones(False{}))), 10n), Fuel(Con{8n, rest}, u0, u1, u2, 1n+f))))) -> M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, M.swap(rest), 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, M.swap(rest), O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, M.swap(rest), O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, M.swap(rest), M.ones(Bool.not(True{})), 0n))))))), M.Both(O.Cnt(Tu.Past{12n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(O.slept(n5), Nat.add(O.slept(n7), M.ones(True{}))), 10n), Fuel(M.swap(rest), u0, u1, u2, f)))):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, u2))), Nat.add(1n, f))}
  ((O.seat_nap(Tu.Of{0n}, 8n, done, rest, 1n, u0, u0, 1n, h0, {==}, {==}), (O.seat_nap(Tu.Of{1n}, 8n, done, rest, 1n, u1, u1, 1n, h1, {==}, {==}), (O.seat_nap(Tu.Of{2n}, 8n, done, rest, 1n, u2, u2, 1n, h2, {==}, {==}), (O.seat_nap(Tu.Of{4n}, 8n, done, rest, 1n, u4, u4, 1n, h4, {==}, {==}), (O.seat_nap(Tu.Of{5n}, 8n, done, rest, O.awake(n5), u5, u5, O.awake(n5), h5, {==}, {==}), (O.seat_nap(Tu.Of{7n}, 8n, done, rest, O.awake(n7), u7, u7, O.awake(n7), h7, {==}, {==}), O.seat_nap(Tu.Of{8n}, 8n, done, rest, 1n, 1n, 0n, 0n, h8, {==}, {==}))))))), (O.cnt_nap(Tu.Past{12n}, 8n, done, rest, 0n, past), (O.room_nap(8n, done, rest, Nat.add(O.slept(n5), Nat.add(O.slept(n7), 0n)), Nat.add(O.slept(n5), Nat.add(O.slept(n7), 1n)), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}}, [], [O.slept(n5), O.slept(n7)], Unit{}, {==})),
    fuel_nap(rest, u0, u1, u2, f, fuel))))

def ord_belt8(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, +m: Nat, +was: {Nat.is_eq(n8, 60n) == False{} : Bool}, +now: {Nat.is_eq(m, 60n) == c : Bool}, h: Ord(1n+f, done, Con{8n, rest}, u0, u1, u2, u4, u5, u7, 1n, n5, n7, n8)) -> After8(c, f, done, rest, u0, u1, u2, u4, u5, u7, u8, n5, n7, m):
  match c:
    case False{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), False{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, Con{8n, done}, rest, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, Con{8n, done}, rest, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, Con{8n, done}, rest, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, Con{8n, done}, rest, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, Con{8n, done}, rest, O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, Con{8n, done}, rest, O.awake(n7), u7), O.Seat(Tu.Of{8n}, Con{8n, done}, rest, M.ones(Bool.not(_)), 0n))))))), M.Both(O.Cnt(Tu.Past{12n}, Con{8n, done}, rest, 0n), M.Both(O.Room(Con{8n, done}, rest, Nat.add(O.slept(n5), Nat.add(O.slept(n7), M.ones(_))), 10n), Fuel(rest, u0, u1, u2, f))))
      ord_go(8n, f, done, rest, u0, u1, u2, u4, u5, u7, 1n, u0, u1, u2, u4, u5, u7, 0n, n5, n7, 0n,
        (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{8n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{8n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{8n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, Con{8n, rest}, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, Con{8n, rest}, O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, Con{8n, rest}, O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, Con{8n, rest}, M.ones(Bool.not(_)), 1n))))))), M.Both(O.Cnt(Tu.Past{12n}, done, Con{8n, rest}, 0n), M.Both(O.Room(done, Con{8n, rest}, Nat.add(O.slept(n5), Nat.add(O.slept(n7), M.ones(_))), 10n), Fuel(Con{8n, rest}, u0, u1, u2, 1n+f)))); h), {==}, {==}, {==}, {==}, {==}, {==}, {==})
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, M.swap(rest), 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, M.swap(rest), O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, M.swap(rest), O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, M.swap(rest), M.ones(Bool.not(_)), 0n))))))), M.Both(O.Cnt(Tu.Past{12n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(O.slept(n5), Nat.add(O.slept(n7), M.ones(_))), 10n), Fuel(M.swap(rest), u0, u1, u2, f))))
      fall8(f, done, rest, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8, (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{8n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{8n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{8n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{4n}, done, Con{8n, rest}, 1n, u4), M.Both(O.Seat(Tu.Of{5n}, done, Con{8n, rest}, O.awake(n5), u5), M.Both(O.Seat(Tu.Of{7n}, done, Con{8n, rest}, O.awake(n7), u7), O.Seat(Tu.Of{8n}, done, Con{8n, rest}, M.ones(Bool.not(_)), 1n))))))), M.Both(O.Cnt(Tu.Past{12n}, done, Con{8n, rest}, 0n), M.Both(O.Room(done, Con{8n, rest}, Nat.add(O.slept(n5), Nat.add(O.slept(n7), M.ones(_))), 10n), Fuel(Con{8n, rest}, u0, u1, u2, 1n+f)))); h))

