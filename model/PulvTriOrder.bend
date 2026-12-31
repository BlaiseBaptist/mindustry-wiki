import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PulvTriTurns.bend as Or
import ./PyraOrder.bend as O
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# What the counts of PulvTriTurns say: who has its turn, that nobody has more than
# one, and the order of the next tick. Written by explore/pulver/proof/triturns.py and pre.py,
# after PulvManyOrder of claude/bend2-pulver2.

def seat_most(+k: Tu.Meter, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, h: O.Seat(k, done, todo, v, u)) -> T.Le(u, v):
  (+a, +b) = h
  %a : T.Le(u, _)
  %b : T.Le(_, Nat.add(Tu.tally(done, k), Tu.tally(todo, k)))
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{0n}}}, [], [Tu.tally(todo, k), Tu.tally(done, k)], Unit{}, {==})

def own0(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Con{0n, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u0 == 1n : Nat}):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  O.seat_own(0n, done, rest, 0n, u0, h0, {==})

def most0(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> T.Le(u0, 1n):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  seat_most(Tu.Of{0n}, done, todo, 1n, u0, h0)

def own1(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Con{1n, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u1 == 1n : Nat}):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  O.seat_own(1n, done, rest, 0n, u1, h1, {==})

def most1(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> T.Le(u1, 1n):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  seat_most(Tu.Of{1n}, done, todo, 1n, u1, h1)

def own2(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Con{2n, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u2 == 1n : Nat}):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  O.seat_own(2n, done, rest, 0n, u2, h2, {==})

def most2(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> T.Le(u2, 1n):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  seat_most(Tu.Of{2n}, done, todo, 1n, u2, h2)

def own4(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Con{4n, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u4 == 1n : Nat}):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  O.seat_own(4n, done, rest, 0n, u4, h4, {==})

def most4(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> T.Le(u4, 1n):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  seat_most(Tu.Of{4n}, done, todo, 1n, u4, h4)

def own5(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Con{5n, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> M.Both({Nat.is_eq(n5, 60n) == False{} : Bool}, {u5 == 1n : Nat}):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  O.seat_own(5n, done, rest, n5, u5, h5, {==})

def most5(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> T.Le(u5, O.awake(n5)):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  seat_most(Tu.Of{5n}, done, todo, O.awake(n5), u5, h5)

def own7(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Con{7n, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> M.Both({Nat.is_eq(n7, 60n) == False{} : Bool}, {u7 == 1n : Nat}):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  O.seat_own(7n, done, rest, n7, u7, h7, {==})

def most7(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> T.Le(u7, O.awake(n7)):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  seat_most(Tu.Of{7n}, done, todo, O.awake(n7), u7, h7)

def own8(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Con{8n, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> M.Both({Nat.is_eq(n8, 60n) == False{} : Bool}, {u8 == 1n : Nat}):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  O.seat_own(8n, done, rest, n8, u8, h8, {==})

def most8(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> T.Le(u8, O.awake(n8)):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  seat_most(Tu.Of{8n}, done, todo, O.awake(n8), u8, h8)

def far(i: Nat) -> M.Yes(Nat.is_le(12n, 12n+i)):
  match i:
    case 0n:
      {==}
    case 1n+c:
      {==}

def none_outside(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Con{12n+i, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Empty:
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, more)) = h
  O.in_range(12n+i, 12n, done, rest, past, far(i))

def ended(+k: Tu.Meter, +done: +List<Nat>, +v: Nat, +u: Nat, h: O.Seat(k, done, Nil{}, v, u)) -> {0n == u : Nat}:
  (a, b) = h
  b

# Every block had its turn.
def all_done(+f: Nat, +done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Nil{}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> M.Both({0n == u0 : Nat}, M.Both({0n == u1 : Nat}, M.Both({0n == u2 : Nat}, M.Both({0n == u4 : Nat}, M.Both({0n == u5 : Nat}, M.Both({0n == u7 : Nat}, {0n == u8 : Nat})))))):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), more) = h
  (ended(Tu.Of{0n}, done, 1n, u0, h0), (ended(Tu.Of{1n}, done, 1n, u1, h1), (ended(Tu.Of{2n}, done, 1n, u2, h2), (ended(Tu.Of{4n}, done, 1n, u4, h4), (ended(Tu.Of{5n}, done, O.awake(n5), u5, h5), (ended(Tu.Of{7n}, done, O.awake(n7), u7, h7), ended(Tu.Of{8n}, done, O.awake(n8), u8, h8)))))))

# ---- The next tick ----

def seat_day(+k: Tu.Meter, +done: +List<Nat>, +v: Nat, +u: Nat, h: O.Seat(k, done, Nil{}, v, u)) -> O.Seat(k, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), v, v):
  (+a, b) = h
  +e = {Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k), Nat.add(Tu.tally(done, k), 0n), v, Tu.tally_turn(done, Nil{}, k), a) : {Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), k) == v : Nat}}
  (e, e)

def past_day(+done: +List<Nat>, +h: O.Cnt(Tu.Past{12n}, done, Nil{}, 0n)) -> O.Cnt(Tu.Past{12n}, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n):
  Equal.trans(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), Tu.Past{12n}), Nat.add(Tu.tally(done, Tu.Past{12n}), 0n), 0n, Tu.tally_turn(done, Nil{}, Tu.Past{12n}), h)

def room_day(+done: +List<Nat>, +s: Nat, +h: O.Room(done, Nil{}, s, 10n)) -> M.Both(O.Room(Nil{}, List.reverse.go(&2, Nat, done, Nil{}), s, 10n), Or.Fuel(List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n, 1n, 48n)):
  %Equal.sym(Nat, Tu.tally(List.reverse.go(&2, Nat, done, Nil{}), Tu.Each{}), Nat.add(Tu.tally(done, Tu.Each{}), 0n), Tu.tally_turn(done, Nil{}, Tu.Each{})) :
    M.Both(T.Le(Nat.add(_, s), 10n), T.Le(Nat.add(_, 3n), 48n))
  +g = {h : T.Le(Nat.add(Tu.tally(done, Tu.Each{}), Nat.add(0n, s)), 10n)}
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{10n}}], [Tu.tally(done, Tu.Each{}), s], (g, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{3n}}, T.K{48n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}, T.K{10n}}], [Tu.tally(done, Tu.Each{}), s], (g, Unit{}), {==}))

def morning(+f: Nat, +done: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(f, done, Nil{}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Or.Ord(48n, Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 1n, 1n, 1n, 1n, O.awake(n5), O.awake(n7), O.awake(n8), n5, n7, n8):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel))) = h
  ((seat_day(Tu.Of{0n}, done, 1n, u0, h0), (seat_day(Tu.Of{1n}, done, 1n, u1, h1), (seat_day(Tu.Of{2n}, done, 1n, u2, h2), (seat_day(Tu.Of{4n}, done, 1n, u4, h4), (seat_day(Tu.Of{5n}, done, O.awake(n5), u5, h5), (seat_day(Tu.Of{7n}, done, O.awake(n7), u7, h7), seat_day(Tu.Of{8n}, done, O.awake(n8), u8, h8))))))), (past_day(done, past), room_day(done, Or.asleep(n5, n7, n8), room)))
