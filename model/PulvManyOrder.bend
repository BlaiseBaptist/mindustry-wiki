import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PulvManyTurns.bend as Or
import ./PyraOrder.bend as O
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# What the counts of PulvManyTurns say: who has its turn, that nobody has more
# than one, and the order of the next tick. Written by explore/pulver/many/proof/pre.py from ManyOrder.src.

def seat_most(+k: Tu.Meter, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, h: O.Seat(k, done, todo, v, u)) -> T.Le(u, v):
  (+a, +b) = h
  %a : T.Le(u, _)
  %b : T.Le(_, Nat.add(Tu.tally(done, k), Tu.tally(todo, k)))
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{0n}}}, [], [Tu.tally(todo, k), Tu.tally(done, k)], Unit{}, {==})

def own0(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Con{0n, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u0 == 1n : Nat}):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  O.seat_own(0n, done, rest, 0n, u0, h0, {==})

def most0(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> T.Le(u0, 1n):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  seat_most(Tu.Of{0n}, done, todo, 1n, u0, h0)

def own1(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Con{1n, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u1 == 1n : Nat}):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  O.seat_own(1n, done, rest, 0n, u1, h1, {==})

def most1(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> T.Le(u1, 1n):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  seat_most(Tu.Of{1n}, done, todo, 1n, u1, h1)

def own2(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Con{2n, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u2 == 1n : Nat}):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  O.seat_own(2n, done, rest, 0n, u2, h2, {==})

def most2(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> T.Le(u2, 1n):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  seat_most(Tu.Of{2n}, done, todo, 1n, u2, h2)

def own3(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Con{3n, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u3 == 1n : Nat}):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  O.seat_own(3n, done, rest, 0n, u3, h3, {==})

def most3(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> T.Le(u3, 1n):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  seat_most(Tu.Of{3n}, done, todo, 1n, u3, h3)

def own8(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Con{8n, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> M.Both({Nat.is_eq(n8, 60n) == False{} : Bool}, {u8 == 1n : Nat}):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  O.seat_own(8n, done, rest, n8, u8, h8, {==})

def most8(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> T.Le(u8, O.awake(n8)):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  seat_most(Tu.Of{8n}, done, todo, O.awake(n8), u8, h8)

def own9(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Con{9n, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> M.Both({Nat.is_eq(n9, 60n) == False{} : Bool}, {u9 == 1n : Nat}):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  O.seat_own(9n, done, rest, n9, u9, h9, {==})

def most9(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> T.Le(u9, O.awake(n9)):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  seat_most(Tu.Of{9n}, done, todo, O.awake(n9), u9, h9)

def own10(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Con{10n, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> M.Both({Nat.is_eq(n10, 60n) == False{} : Bool}, {u10 == 1n : Nat}):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  O.seat_own(10n, done, rest, n10, u10, h10, {==})

def most10(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> T.Le(u10, O.awake(n10)):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  seat_most(Tu.Of{10n}, done, todo, O.awake(n10), u10, h10)

def far(i: Nat) -> M.Yes(Nat.is_le(14n, 14n+i)):
  match i:
    case 0n:
      {==}
    case 1n+c:
      {==}

def none_outside(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Con{14n+i, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Empty:
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, more)) = h
  O.in_range(14n+i, 14n, done, rest, past, far(i))

def ended(+k: Tu.Meter, +done: +List<Nat>, +v: Nat, +u: Nat, h: O.Seat(k, done, Nil{}, v, u)) -> {0n == u : Nat}:
  (a, b) = h
  b

# Every block had its turn.
def all_done(+f: Nat, +done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Nil{}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> M.Both({0n == u0 : Nat}, M.Both({0n == u1 : Nat}, M.Both({0n == u2 : Nat}, M.Both({0n == u3 : Nat}, M.Both({0n == u8 : Nat}, M.Both({0n == u9 : Nat}, {0n == u10 : Nat})))))):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), more) = h
  (ended(Tu.Of{0n}, done, 1n, u0, h0), (ended(Tu.Of{1n}, done, 1n, u1, h1), (ended(Tu.Of{2n}, done, 1n, u2, h2), (ended(Tu.Of{3n}, done, 1n, u3, h3), (ended(Tu.Of{8n}, done, O.awake(n8), u8, h8), (ended(Tu.Of{9n}, done, O.awake(n9), u9, h9), ended(Tu.Of{10n}, done, O.awake(n10), u10, h10)))))))

# ---- The next tick ----

def seat_day(+k: Tu.Meter, +done: +List<Nat>, +v: Nat, +u: Nat, h: O.Seat(k, done, Nil{}, v, u)) -> O.Seat(k, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v, v):
  (+a, b) = h
  +e = {Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k), Nat.add(Tu.tally(done, k), 0n), v, Tu.tally_turn(done, Nil{}, k), a) : {Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k) == v : Nat}}
  (e, e)

def past_day(+done: +List<Nat>, +h: O.Cnt(Tu.Past{14n}, done, Nil{}, 0n)) -> O.Cnt(Tu.Past{14n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n):
  Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), Tu.Past{14n}), Nat.add(Tu.tally(done, Tu.Past{14n}), 0n), 0n, Tu.tally_turn(done, Nil{}, Tu.Past{14n}), h)

def room_day(+done: +List<Nat>, +s: Nat, +h: O.Room(done, Nil{}, s, 10n)) -> M.Both(O.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 10n), Or.Fuel(List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n, 1n, 1n, 56n)):
  %Equal.sym(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), Tu.Each{}), Nat.add(Tu.tally(done, Tu.Each{}), 0n), Tu.tally_turn(done, Nil{}, Tu.Each{})) :
    M.Both(T.Le(Nat.add(_, s), 10n), T.Le(Nat.add(_, 4n), 56n))
  +g = {h : T.Le(Nat.add(Tu.tally(done, Tu.Each{}), Nat.add(0n, s)), 10n)}
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{10n}}], [Tu.tally(done, Tu.Each{}), s], (g, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{4n}}, T.K{56n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{10n}}], [Tu.tally(done, Tu.Each{}), s], (g, Unit{}), {==}))

def morning(+f: Nat, +done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(f, done, Nil{}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Or.Ord(56n, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n, 1n, 1n, O.awake(n8), O.awake(n9), O.awake(n10), n8, n9, n10):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel))) = h
  ((seat_day(Tu.Of{0n}, done, 1n, u0, h0), (seat_day(Tu.Of{1n}, done, 1n, u1, h1), (seat_day(Tu.Of{2n}, done, 1n, u2, h2), (seat_day(Tu.Of{3n}, done, 1n, u3, h3), (seat_day(Tu.Of{8n}, done, O.awake(n8), u8, h8), (seat_day(Tu.Of{9n}, done, O.awake(n9), u9, h9), seat_day(Tu.Of{10n}, done, O.awake(n10), u10, h10))))))), (past_day(done, past), room_day(done, Or.asleep(n8, n9, n10), room)))
