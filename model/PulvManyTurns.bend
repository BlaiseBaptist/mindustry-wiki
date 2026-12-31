import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraOrder.bend as O
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The update order of the 4x2 of PulvManyFour within a tick.
# Written by explore/pulver/many/proof/turns.py and pre.py.
#
# u0 to u3: 1 if the pulverizer still has its turn. u8, u9, u10: the same for the
# belts, whose rest is n8, n9, n10. A turn costs one, and a pulverizer can wake
# a belt, so it counts twice. f turns are enough.

def Fuel(+todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +f: Nat) -> Data:
  T.Le(Nat.add(Tu.tally(todo, Tu.Each{}), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), f)

def Seats(+done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat) -> Data:
  M.Both(O.Seat(Tu.Of{0n}, done, todo, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, todo, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, todo, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, todo, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, todo, O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, todo, O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, todo, O.awake(n10), u10)))))))

def asleep(+n8: Nat, +n9: Nat, +n10: Nat) -> Nat:
  Nat.add(O.slept(n8), Nat.add(O.slept(n9), O.slept(n10)))

def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat) -> Data:
  M.Both(Seats(done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10), M.Both(O.Cnt(Tu.Past{14n}, done, todo, 0n), M.Both(O.Room(done, todo, asleep(n8, n9, n10), 10n), Fuel(todo, u0, u1, u2, u3, f))))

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
  for +u3: Nat
  for +u8: Nat
  for +u9: Nat
  for +u10: Nat
  for +w0: Nat
  for +w1: Nat
  for +w2: Nat
  for +w3: Nat
  for +w8: Nat
  for +w9: Nat
  for +w10: Nat
  for +n8: Nat
  for +n9: Nat
  for +n10: Nat
  for h: Ord(1n+f, done, Con{i, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)
  for +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}
  for +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}
  for +g2: {u2 == Nat.add(Tu.one(Tu.Of{2n}, i), w2) : Nat}
  for +g3: {u3 == Nat.add(Tu.one(Tu.Of{3n}, i), w3) : Nat}
  for +g8: {u8 == Nat.add(Tu.one(Tu.Of{8n}, i), w8) : Nat}
  for +g9: {u9 == Nat.add(Tu.one(Tu.Of{9n}, i), w9) : Nat}
  for +g10: {u10 == Nat.add(Tu.one(Tu.Of{10n}, i), w10) : Nat}
  Ord(f, Con{i, done}, rest, w0, w1, w2, w3, w8, w9, w10, n8, n9, n10)

def ord_go(i, f, done, rest, u0, u1, u2, u3, u8, u9, u10, w0, w1, w2, w3, w8, w9, w10, n8, n9, n10, h, g0, g1, g2, g3, g8, g9, g10):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), Nat.add(1n, f))}
  ((O.seat_go(Tu.Of{0n}, i, done, rest, 1n, u0, w0, h0, g0), (O.seat_go(Tu.Of{1n}, i, done, rest, 1n, u1, w1, h1, g1), (O.seat_go(Tu.Of{2n}, i, done, rest, 1n, u2, w2, h2, g2), (O.seat_go(Tu.Of{3n}, i, done, rest, 1n, u3, w3, h3, g3), (O.seat_go(Tu.Of{8n}, i, done, rest, O.awake(n8), u8, w8, h8, g8), (O.seat_go(Tu.Of{9n}, i, done, rest, O.awake(n9), u9, w9, h9, g9), O.seat_go(Tu.Of{10n}, i, done, rest, O.awake(n10), u10, w10, h10, g10))))))),
    (O.cnt_go(Tu.Past{14n}, i, done, rest, 0n, past), (O.room_go(i, done, rest, asleep(n8, n9, n10), 10n, room),
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{1n}, T.V{6n}}, T.Claim{T.V{2n}, T.V{7n}}, T.Claim{T.V{3n}, T.V{8n}}, T.Claim{T.V{4n}, T.V{9n}}], [Tu.tally(rest, Tu.Each{}), w0, w1, w2, w3, f, u0, u1, u2, u3], (fuel, (less_le(Tu.one(Tu.Of{0n}, i), u0, w0, g0), (less_le(Tu.one(Tu.Of{1n}, i), u1, w1, g1), (less_le(Tu.one(Tu.Of{2n}, i), u2, w2, g2), (less_le(Tu.one(Tu.Of{3n}, i), u3, w3, g3), Unit{}))))), {==}))))

# After a pulverizer's turn one more turn is free, for a belt it wakes.
def Spare(+rest: +List<Nat>, +w0: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +f: Nat) -> Data:
  T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(w0, Nat.add(w1, Nat.add(w2, w3)))), f)

def ord_spare(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w8: Nat, +w9: Nat, +w10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10), +one: {Nat.add(u0, Nat.add(u1, Nat.add(u2, u3))) == 1n+Nat.add(w0, Nat.add(w1, Nat.add(w2, w3))) : Nat}) -> Spare(rest, w0, w1, w2, w3, f):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel_))) = h
  +fuel = {(%one : T.Le(Nat.add(1n+Tu.tally(rest, Tu.Each{}), _), 1n+f); fuel_) : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(1n, Nat.add(w0, Nat.add(w1, Nat.add(w2, w3))))), Nat.add(1n, f))}
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [Tu.tally(rest, Tu.Each{}), w0, w1, w2, w3, f], (fuel, Unit{}), {==})

def both_one(c: Bool) -> {Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def past_more(+woke: Bool, +i: Nat, +done: +List<Nat>, +todo: +List<Nat>, +e: {Tu.one(Tu.Past{14n}, i) == 0n : Nat}, +h: O.Cnt(Tu.Past{14n}, done, todo, 0n)) -> O.Cnt(Tu.Past{14n}, done, M.wake(woke, i, todo), 0n):
  %A.mul_zero(M.ones(woke)) : O.Cnt(Tu.Past{14n}, done, M.wake(woke, i, todo), _)
  %e : O.Cnt(Tu.Past{14n}, done, M.wake(woke, i, todo), Nat.mul(M.ones(woke), _))
  O.cnt_wake(Tu.Past{14n}, woke, i, done, todo, 0n, h)

def ones_most(c: Bool) -> T.Le(M.ones(c), 1n):
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def fuel_wake(+woke: Bool, +i: Nat, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +f: Nat, +spare: Spare(todo, u0, u1, u2, u3, f)) -> Fuel(M.wake(woke, i, todo), u0, u1, u2, u3, f):
  %Equal.sym(Nat, Tu.tally(M.wake(woke, i, todo), Tu.Each{}), Nat.add(Tu.tally(todo, Tu.Each{}), Nat.mul(M.ones(woke), 1n)), Tu.tally_wake(woke, i, todo, Tu.Each{})) : T.Le(Nat.add(_, Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), f)
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : T.Le(Nat.add(Nat.add(Tu.tally(todo, Tu.Each{}), _), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), f)
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.V{6n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.V{6n}}, T.Claim{T.V{1n}, T.K{1n}}], [Tu.tally(todo, Tu.Each{}), M.ones(woke), u0, u1, u2, u3, f], (spare, (ones_most(woke), Unit{})), {==})

# Belt 8 gets an item: if it slept, it goes to the end of the order.
def ord_wake8(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +spare: Spare(todo, u0, u1, u2, u3, f), h: Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Ord(f, done, M.wake(Nat.is_eq(n8, 60n), 8n, todo), u0, u1, u2, u3, Nat.add(u8, O.slept(n8)), u9, u10, 0n, n9, n10):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel))) = h
  ((O.none_more(Tu.Of{0n}, Nat.is_eq(n8, 60n), 8n, done, todo, 1n, u0, {==}, h0), (O.none_more(Tu.Of{1n}, Nat.is_eq(n8, 60n), 8n, done, todo, 1n, u1, {==}, h1), (O.none_more(Tu.Of{2n}, Nat.is_eq(n8, 60n), 8n, done, todo, 1n, u2, {==}, h2), (O.none_more(Tu.Of{3n}, Nat.is_eq(n8, 60n), 8n, done, todo, 1n, u3, {==}, h3), ((%both_one(Nat.is_eq(n8, 60n)) : O.Seat(Tu.Of{8n}, done, M.wake(Nat.is_eq(n8, 60n), 8n, todo), _, Nat.add(u8, O.slept(n8))); O.one_more(Nat.is_eq(n8, 60n), 8n, done, todo, O.awake(n8), u8, {==}, h8)), (O.none_more(Tu.Of{9n}, Nat.is_eq(n8, 60n), 8n, done, todo, O.awake(n9), u9, {==}, h9), O.none_more(Tu.Of{10n}, Nat.is_eq(n8, 60n), 8n, done, todo, O.awake(n10), u10, {==}, h10))))))),
    (past_more(Nat.is_eq(n8, 60n), 8n, done, todo, {==}, past), (O.room_wake(Nat.is_eq(n8, 60n), 8n, done, todo, asleep(n8, n9, n10), asleep(0n, n9, n10), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [O.slept(n8), O.slept(n9), O.slept(n10)], Unit{}, {==})),
      fuel_wake(Nat.is_eq(n8, 60n), 8n, todo, u0, u1, u2, u3, f, spare))))

# Belt 9 gets an item: if it slept, it goes to the end of the order.
def ord_wake9(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +spare: Spare(todo, u0, u1, u2, u3, f), h: Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Ord(f, done, M.wake(Nat.is_eq(n9, 60n), 9n, todo), u0, u1, u2, u3, u8, Nat.add(u9, O.slept(n9)), u10, n8, 0n, n10):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel))) = h
  ((O.none_more(Tu.Of{0n}, Nat.is_eq(n9, 60n), 9n, done, todo, 1n, u0, {==}, h0), (O.none_more(Tu.Of{1n}, Nat.is_eq(n9, 60n), 9n, done, todo, 1n, u1, {==}, h1), (O.none_more(Tu.Of{2n}, Nat.is_eq(n9, 60n), 9n, done, todo, 1n, u2, {==}, h2), (O.none_more(Tu.Of{3n}, Nat.is_eq(n9, 60n), 9n, done, todo, 1n, u3, {==}, h3), (O.none_more(Tu.Of{8n}, Nat.is_eq(n9, 60n), 9n, done, todo, O.awake(n8), u8, {==}, h8), ((%both_one(Nat.is_eq(n9, 60n)) : O.Seat(Tu.Of{9n}, done, M.wake(Nat.is_eq(n9, 60n), 9n, todo), _, Nat.add(u9, O.slept(n9))); O.one_more(Nat.is_eq(n9, 60n), 9n, done, todo, O.awake(n9), u9, {==}, h9)), O.none_more(Tu.Of{10n}, Nat.is_eq(n9, 60n), 9n, done, todo, O.awake(n10), u10, {==}, h10))))))),
    (past_more(Nat.is_eq(n9, 60n), 9n, done, todo, {==}, past), (O.room_wake(Nat.is_eq(n9, 60n), 9n, done, todo, asleep(n8, n9, n10), asleep(n8, 0n, n10), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.V{2n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [O.slept(n9), O.slept(n8), O.slept(n10)], Unit{}, {==})),
      fuel_wake(Nat.is_eq(n9, 60n), 9n, todo, u0, u1, u2, u3, f, spare))))

# Belt 10 gets an item: if it slept, it goes to the end of the order.
def ord_wake10(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +spare: Spare(todo, u0, u1, u2, u3, f), h: Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Ord(f, done, M.wake(Nat.is_eq(n10, 60n), 10n, todo), u0, u1, u2, u3, u8, u9, Nat.add(u10, O.slept(n10)), n8, n9, 0n):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel))) = h
  ((O.none_more(Tu.Of{0n}, Nat.is_eq(n10, 60n), 10n, done, todo, 1n, u0, {==}, h0), (O.none_more(Tu.Of{1n}, Nat.is_eq(n10, 60n), 10n, done, todo, 1n, u1, {==}, h1), (O.none_more(Tu.Of{2n}, Nat.is_eq(n10, 60n), 10n, done, todo, 1n, u2, {==}, h2), (O.none_more(Tu.Of{3n}, Nat.is_eq(n10, 60n), 10n, done, todo, 1n, u3, {==}, h3), (O.none_more(Tu.Of{8n}, Nat.is_eq(n10, 60n), 10n, done, todo, O.awake(n8), u8, {==}, h8), (O.none_more(Tu.Of{9n}, Nat.is_eq(n10, 60n), 10n, done, todo, O.awake(n9), u9, {==}, h9), (%both_one(Nat.is_eq(n10, 60n)) : O.Seat(Tu.Of{10n}, done, M.wake(Nat.is_eq(n10, 60n), 10n, todo), _, Nat.add(u10, O.slept(n10))); O.one_more(Nat.is_eq(n10, 60n), 10n, done, todo, O.awake(n10), u10, {==}, h10)))))))),
    (past_more(Nat.is_eq(n10, 60n), 10n, done, todo, {==}, past), (O.room_wake(Nat.is_eq(n10, 60n), 10n, done, todo, asleep(n8, n9, n10), asleep(n8, n9, 0n), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{0n}}}}, [], [O.slept(n10), O.slept(n8), O.slept(n9)], Unit{}, {==})),
      fuel_wake(Nat.is_eq(n10, 60n), 10n, todo, u0, u1, u2, u3, f, spare))))

def fuel_nap(+rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +f: Nat, +fuel: T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), Nat.add(1n, f))) -> Fuel(M.swap(rest), u0, u1, u2, u3, f):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Each{}), Tu.tally(rest, Tu.Each{}), Tu.tally_swap(rest, Tu.Each{})) : T.Le(Nat.add(_, Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), f)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [Tu.tally(rest, Tu.Each{}), u0, u1, u2, u3, f], (fuel, Unit{}), {==})

# Belt 8 had its turn: it stays, or it falls asleep and the last in the order takes its place.
def After8(slept: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat) -> Data:
  match slept:
    case True{}:
      Ord(f, done, M.swap(rest), u0, u1, u2, u3, 0n, u9, u10, n8, n9, n10)
    case False{}:
      Ord(f, Con{8n, done}, rest, u0, u1, u2, u3, 0n, u9, u10, n8, n9, n10)

def fall8(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{8n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{8n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{8n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, Con{8n, rest}, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, Con{8n, rest}, M.ones(Bool.not(False{})), 1n), M.Both(O.Seat(Tu.Of{9n}, done, Con{8n, rest}, O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, Con{8n, rest}, O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, Con{8n, rest}, 0n), M.Both(O.Room(done, Con{8n, rest}, Nat.add(M.ones(False{}), Nat.add(O.slept(n9), O.slept(n10))), 10n), Fuel(Con{8n, rest}, u0, u1, u2, u3, 1n+f))))) -> M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, M.swap(rest), 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, M.swap(rest), M.ones(Bool.not(True{})), 0n), M.Both(O.Seat(Tu.Of{9n}, done, M.swap(rest), O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, M.swap(rest), O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(M.ones(True{}), Nat.add(O.slept(n9), O.slept(n10))), 10n), Fuel(M.swap(rest), u0, u1, u2, u3, f)))):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), Nat.add(1n, f))}
  ((O.seat_nap(Tu.Of{0n}, 8n, done, rest, 1n, u0, u0, 1n, h0, {==}, {==}), (O.seat_nap(Tu.Of{1n}, 8n, done, rest, 1n, u1, u1, 1n, h1, {==}, {==}), (O.seat_nap(Tu.Of{2n}, 8n, done, rest, 1n, u2, u2, 1n, h2, {==}, {==}), (O.seat_nap(Tu.Of{3n}, 8n, done, rest, 1n, u3, u3, 1n, h3, {==}, {==}), (O.seat_nap(Tu.Of{8n}, 8n, done, rest, 1n, 1n, 0n, 0n, h8, {==}, {==}), (O.seat_nap(Tu.Of{9n}, 8n, done, rest, O.awake(n9), u9, u9, O.awake(n9), h9, {==}, {==}), O.seat_nap(Tu.Of{10n}, 8n, done, rest, O.awake(n10), u10, u10, O.awake(n10), h10, {==}, {==}))))))), (O.cnt_nap(Tu.Past{14n}, 8n, done, rest, 0n, past), (O.room_nap(8n, done, rest, Nat.add(0n, Nat.add(O.slept(n9), O.slept(n10))), Nat.add(1n, Nat.add(O.slept(n9), O.slept(n10))), 10n, room, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}}}, [], [O.slept(n9), O.slept(n10)], Unit{}, {==})),
    fuel_nap(rest, u0, u1, u2, u3, f, fuel))))

def ord_belt8(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +m: Nat, +was: {Nat.is_eq(n8, 60n) == False{} : Bool}, +now: {Nat.is_eq(m, 60n) == c : Bool}, h: Ord(1n+f, done, Con{8n, rest}, u0, u1, u2, u3, 1n, u9, u10, n8, n9, n10)) -> After8(c, f, done, rest, u0, u1, u2, u3, u8, u9, u10, m, n9, n10):
  match c:
    case False{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), False{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, Con{8n, done}, rest, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, Con{8n, done}, rest, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, Con{8n, done}, rest, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, Con{8n, done}, rest, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, Con{8n, done}, rest, M.ones(Bool.not(_)), 0n), M.Both(O.Seat(Tu.Of{9n}, Con{8n, done}, rest, O.awake(n9), u9), O.Seat(Tu.Of{10n}, Con{8n, done}, rest, O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, Con{8n, done}, rest, 0n), M.Both(O.Room(Con{8n, done}, rest, Nat.add(M.ones(_), Nat.add(O.slept(n9), O.slept(n10))), 10n), Fuel(rest, u0, u1, u2, u3, f))))
      ord_go(8n, f, done, rest, u0, u1, u2, u3, 1n, u9, u10, u0, u1, u2, u3, 0n, u9, u10, 0n, n9, n10,
        (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{8n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{8n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{8n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, Con{8n, rest}, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, Con{8n, rest}, M.ones(Bool.not(_)), 1n), M.Both(O.Seat(Tu.Of{9n}, done, Con{8n, rest}, O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, Con{8n, rest}, O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, Con{8n, rest}, 0n), M.Both(O.Room(done, Con{8n, rest}, Nat.add(M.ones(_), Nat.add(O.slept(n9), O.slept(n10))), 10n), Fuel(Con{8n, rest}, u0, u1, u2, u3, 1n+f)))); h), {==}, {==}, {==}, {==}, {==}, {==}, {==})
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, M.swap(rest), 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, M.swap(rest), M.ones(Bool.not(_)), 0n), M.Both(O.Seat(Tu.Of{9n}, done, M.swap(rest), O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, M.swap(rest), O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(M.ones(_), Nat.add(O.slept(n9), O.slept(n10))), 10n), Fuel(M.swap(rest), u0, u1, u2, u3, f))))
      fall8(f, done, rest, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10, (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{8n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{8n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{8n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, Con{8n, rest}, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, Con{8n, rest}, M.ones(Bool.not(_)), 1n), M.Both(O.Seat(Tu.Of{9n}, done, Con{8n, rest}, O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, Con{8n, rest}, O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, Con{8n, rest}, 0n), M.Both(O.Room(done, Con{8n, rest}, Nat.add(M.ones(_), Nat.add(O.slept(n9), O.slept(n10))), 10n), Fuel(Con{8n, rest}, u0, u1, u2, u3, 1n+f)))); h))

# Belt 9 had its turn: it stays, or it falls asleep and the last in the order takes its place.
def After9(slept: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat) -> Data:
  match slept:
    case True{}:
      Ord(f, done, M.swap(rest), u0, u1, u2, u3, u8, 0n, u10, n8, n9, n10)
    case False{}:
      Ord(f, Con{9n, done}, rest, u0, u1, u2, u3, u8, 0n, u10, n8, n9, n10)

def fall9(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{9n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{9n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{9n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, Con{9n, rest}, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, Con{9n, rest}, O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, Con{9n, rest}, M.ones(Bool.not(False{})), 1n), O.Seat(Tu.Of{10n}, done, Con{9n, rest}, O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, Con{9n, rest}, 0n), M.Both(O.Room(done, Con{9n, rest}, Nat.add(O.slept(n8), Nat.add(M.ones(False{}), O.slept(n10))), 10n), Fuel(Con{9n, rest}, u0, u1, u2, u3, 1n+f))))) -> M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, M.swap(rest), 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, M.swap(rest), O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, M.swap(rest), M.ones(Bool.not(True{})), 0n), O.Seat(Tu.Of{10n}, done, M.swap(rest), O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(O.slept(n8), Nat.add(M.ones(True{}), O.slept(n10))), 10n), Fuel(M.swap(rest), u0, u1, u2, u3, f)))):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), Nat.add(1n, f))}
  ((O.seat_nap(Tu.Of{0n}, 9n, done, rest, 1n, u0, u0, 1n, h0, {==}, {==}), (O.seat_nap(Tu.Of{1n}, 9n, done, rest, 1n, u1, u1, 1n, h1, {==}, {==}), (O.seat_nap(Tu.Of{2n}, 9n, done, rest, 1n, u2, u2, 1n, h2, {==}, {==}), (O.seat_nap(Tu.Of{3n}, 9n, done, rest, 1n, u3, u3, 1n, h3, {==}, {==}), (O.seat_nap(Tu.Of{8n}, 9n, done, rest, O.awake(n8), u8, u8, O.awake(n8), h8, {==}, {==}), (O.seat_nap(Tu.Of{9n}, 9n, done, rest, 1n, 1n, 0n, 0n, h9, {==}, {==}), O.seat_nap(Tu.Of{10n}, 9n, done, rest, O.awake(n10), u10, u10, O.awake(n10), h10, {==}, {==}))))))), (O.cnt_nap(Tu.Past{14n}, 9n, done, rest, 0n, past), (O.room_nap(9n, done, rest, Nat.add(O.slept(n8), Nat.add(0n, O.slept(n10))), Nat.add(O.slept(n8), Nat.add(1n, O.slept(n10))), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}}}, [], [O.slept(n8), O.slept(n10)], Unit{}, {==})),
    fuel_nap(rest, u0, u1, u2, u3, f, fuel))))

def ord_belt9(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +m: Nat, +was: {Nat.is_eq(n9, 60n) == False{} : Bool}, +now: {Nat.is_eq(m, 60n) == c : Bool}, h: Ord(1n+f, done, Con{9n, rest}, u0, u1, u2, u3, u8, 1n, u10, n8, n9, n10)) -> After9(c, f, done, rest, u0, u1, u2, u3, u8, u9, u10, n8, m, n10):
  match c:
    case False{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), False{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, Con{9n, done}, rest, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, Con{9n, done}, rest, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, Con{9n, done}, rest, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, Con{9n, done}, rest, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, Con{9n, done}, rest, O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, Con{9n, done}, rest, M.ones(Bool.not(_)), 0n), O.Seat(Tu.Of{10n}, Con{9n, done}, rest, O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, Con{9n, done}, rest, 0n), M.Both(O.Room(Con{9n, done}, rest, Nat.add(O.slept(n8), Nat.add(M.ones(_), O.slept(n10))), 10n), Fuel(rest, u0, u1, u2, u3, f))))
      ord_go(9n, f, done, rest, u0, u1, u2, u3, u8, 1n, u10, u0, u1, u2, u3, u8, 0n, u10, n8, 0n, n10,
        (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{9n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{9n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{9n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, Con{9n, rest}, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, Con{9n, rest}, O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, Con{9n, rest}, M.ones(Bool.not(_)), 1n), O.Seat(Tu.Of{10n}, done, Con{9n, rest}, O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, Con{9n, rest}, 0n), M.Both(O.Room(done, Con{9n, rest}, Nat.add(O.slept(n8), Nat.add(M.ones(_), O.slept(n10))), 10n), Fuel(Con{9n, rest}, u0, u1, u2, u3, 1n+f)))); h), {==}, {==}, {==}, {==}, {==}, {==}, {==})
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, M.swap(rest), 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, M.swap(rest), O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, M.swap(rest), M.ones(Bool.not(_)), 0n), O.Seat(Tu.Of{10n}, done, M.swap(rest), O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(O.slept(n8), Nat.add(M.ones(_), O.slept(n10))), 10n), Fuel(M.swap(rest), u0, u1, u2, u3, f))))
      fall9(f, done, rest, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10, (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{9n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{9n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{9n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, Con{9n, rest}, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, Con{9n, rest}, O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, Con{9n, rest}, M.ones(Bool.not(_)), 1n), O.Seat(Tu.Of{10n}, done, Con{9n, rest}, O.awake(n10), u10))))))), M.Both(O.Cnt(Tu.Past{14n}, done, Con{9n, rest}, 0n), M.Both(O.Room(done, Con{9n, rest}, Nat.add(O.slept(n8), Nat.add(M.ones(_), O.slept(n10))), 10n), Fuel(Con{9n, rest}, u0, u1, u2, u3, 1n+f)))); h))

# Belt 10 had its turn: it stays, or it falls asleep and the last in the order takes its place.
def After10(slept: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat) -> Data:
  match slept:
    case True{}:
      Ord(f, done, M.swap(rest), u0, u1, u2, u3, u8, u9, 0n, n8, n9, n10)
    case False{}:
      Ord(f, Con{10n, done}, rest, u0, u1, u2, u3, u8, u9, 0n, n8, n9, n10)

def fall10(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{10n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{10n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{10n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, Con{10n, rest}, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, Con{10n, rest}, O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, Con{10n, rest}, O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, Con{10n, rest}, M.ones(Bool.not(False{})), 1n))))))), M.Both(O.Cnt(Tu.Past{14n}, done, Con{10n, rest}, 0n), M.Both(O.Room(done, Con{10n, rest}, Nat.add(O.slept(n8), Nat.add(O.slept(n9), M.ones(False{}))), 10n), Fuel(Con{10n, rest}, u0, u1, u2, u3, 1n+f))))) -> M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, M.swap(rest), 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, M.swap(rest), O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, M.swap(rest), O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, M.swap(rest), M.ones(Bool.not(True{})), 0n))))))), M.Both(O.Cnt(Tu.Past{14n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(O.slept(n8), Nat.add(O.slept(n9), M.ones(True{}))), 10n), Fuel(M.swap(rest), u0, u1, u2, u3, f)))):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), Nat.add(1n, f))}
  ((O.seat_nap(Tu.Of{0n}, 10n, done, rest, 1n, u0, u0, 1n, h0, {==}, {==}), (O.seat_nap(Tu.Of{1n}, 10n, done, rest, 1n, u1, u1, 1n, h1, {==}, {==}), (O.seat_nap(Tu.Of{2n}, 10n, done, rest, 1n, u2, u2, 1n, h2, {==}, {==}), (O.seat_nap(Tu.Of{3n}, 10n, done, rest, 1n, u3, u3, 1n, h3, {==}, {==}), (O.seat_nap(Tu.Of{8n}, 10n, done, rest, O.awake(n8), u8, u8, O.awake(n8), h8, {==}, {==}), (O.seat_nap(Tu.Of{9n}, 10n, done, rest, O.awake(n9), u9, u9, O.awake(n9), h9, {==}, {==}), O.seat_nap(Tu.Of{10n}, 10n, done, rest, 1n, 1n, 0n, 0n, h10, {==}, {==}))))))), (O.cnt_nap(Tu.Past{14n}, 10n, done, rest, 0n, past), (O.room_nap(10n, done, rest, Nat.add(O.slept(n8), Nat.add(O.slept(n9), 0n)), Nat.add(O.slept(n8), Nat.add(O.slept(n9), 1n)), 10n, room, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}}, [], [O.slept(n8), O.slept(n9)], Unit{}, {==})),
    fuel_nap(rest, u0, u1, u2, u3, f, fuel))))

def ord_belt10(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +m: Nat, +was: {Nat.is_eq(n10, 60n) == False{} : Bool}, +now: {Nat.is_eq(m, 60n) == c : Bool}, h: Ord(1n+f, done, Con{10n, rest}, u0, u1, u2, u3, u8, u9, 1n, n8, n9, n10)) -> After10(c, f, done, rest, u0, u1, u2, u3, u8, u9, u10, n8, n9, m):
  match c:
    case False{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), False{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, Con{10n, done}, rest, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, Con{10n, done}, rest, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, Con{10n, done}, rest, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, Con{10n, done}, rest, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, Con{10n, done}, rest, O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, Con{10n, done}, rest, O.awake(n9), u9), O.Seat(Tu.Of{10n}, Con{10n, done}, rest, M.ones(Bool.not(_)), 0n))))))), M.Both(O.Cnt(Tu.Past{14n}, Con{10n, done}, rest, 0n), M.Both(O.Room(Con{10n, done}, rest, Nat.add(O.slept(n8), Nat.add(O.slept(n9), M.ones(_))), 10n), Fuel(rest, u0, u1, u2, u3, f))))
      ord_go(10n, f, done, rest, u0, u1, u2, u3, u8, u9, 1n, u0, u1, u2, u3, u8, u9, 0n, n8, n9, 0n,
        (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{10n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{10n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{10n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, Con{10n, rest}, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, Con{10n, rest}, O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, Con{10n, rest}, O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, Con{10n, rest}, M.ones(Bool.not(_)), 1n))))))), M.Both(O.Cnt(Tu.Past{14n}, done, Con{10n, rest}, 0n), M.Both(O.Room(done, Con{10n, rest}, Nat.add(O.slept(n8), Nat.add(O.slept(n9), M.ones(_))), 10n), Fuel(Con{10n, rest}, u0, u1, u2, u3, 1n+f)))); h), {==}, {==}, {==}, {==}, {==}, {==}, {==})
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, now) : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, M.swap(rest), 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, M.swap(rest), 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, M.swap(rest), 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, M.swap(rest), 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, M.swap(rest), O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, M.swap(rest), O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, M.swap(rest), M.ones(Bool.not(_)), 0n))))))), M.Both(O.Cnt(Tu.Past{14n}, done, M.swap(rest), 0n), M.Both(O.Room(done, M.swap(rest), Nat.add(O.slept(n8), Nat.add(O.slept(n9), M.ones(_))), 10n), Fuel(M.swap(rest), u0, u1, u2, u3, f))))
      fall10(f, done, rest, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10, (%was : M.Both(M.Both(O.Seat(Tu.Of{0n}, done, Con{10n, rest}, 1n, u0), M.Both(O.Seat(Tu.Of{1n}, done, Con{10n, rest}, 1n, u1), M.Both(O.Seat(Tu.Of{2n}, done, Con{10n, rest}, 1n, u2), M.Both(O.Seat(Tu.Of{3n}, done, Con{10n, rest}, 1n, u3), M.Both(O.Seat(Tu.Of{8n}, done, Con{10n, rest}, O.awake(n8), u8), M.Both(O.Seat(Tu.Of{9n}, done, Con{10n, rest}, O.awake(n9), u9), O.Seat(Tu.Of{10n}, done, Con{10n, rest}, M.ones(Bool.not(_)), 1n))))))), M.Both(O.Cnt(Tu.Past{14n}, done, Con{10n, rest}, 0n), M.Both(O.Room(done, Con{10n, rest}, Nat.add(O.slept(n8), Nat.add(O.slept(n9), M.ones(_))), 10n), Fuel(Con{10n, rest}, u0, u1, u2, u3, 1n+f)))); h))

