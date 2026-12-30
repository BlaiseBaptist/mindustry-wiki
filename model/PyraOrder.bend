import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# What a visit does to the counts of the update order, split in done and todo.
# For any print. Written by explore/pyratite/fill.py from explore/pyratite/src_bend.

def Cnt(+k: Tu.Meter, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat) -> Data:
  {Nat.add(Tu.tally(done, k), Tu.tally(todo, k)) == v : Nat}

def awake(nap: Nat) -> Nat:
  M.ones(Bool.not(Nat.is_eq(nap, 60n)))

def slept(nap: Nat) -> Nat:
  M.ones(Nat.is_eq(nap, 60n))

# a + (x + b) = x + (a + b)
def past(+a: Nat, +x: Nat, +b: Nat) -> {Nat.add(a, Nat.add(x, b)) == Nat.add(x, Nat.add(a, b)) : Nat}:
  A.le_antisym(Nat.add(a, Nat.add(x, b)), Nat.add(x, Nat.add(a, b)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [a, x, b], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [x, a, b], Unit{}, {==}))

# The visited block goes to done.
def cnt_go(+k: Tu.Meter, +i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +v: Nat, +h: Cnt(k, done, Con{i, rest}, v)) -> Cnt(k, Con{i, done}, rest, v):
  Equal.trans(Nat, Nat.add(Nat.add(Tu.one(k, i), Tu.tally(done, k)), Tu.tally(rest, k)), Nat.add(Tu.tally(done, k), Nat.add(Tu.one(k, i), Tu.tally(rest, k))), v,
    Equal.sym(Nat, Nat.add(Tu.tally(done, k), Nat.add(Tu.one(k, i), Tu.tally(rest, k))), Nat.add(Nat.add(Tu.one(k, i), Tu.tally(done, k)), Tu.tally(rest, k)), Tu.shift(Tu.one(k, i), Tu.tally(done, k), Tu.tally(rest, k))), h)

# It falls asleep: it isn't in the order any more.
def cnt_nap(+k: Tu.Meter, +i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +v: Nat, +h: Cnt(k, done, Con{i, rest}, v)) -> {Nat.add(Tu.one(k, i), Nat.add(Tu.tally(done, k), Tu.tally(M.swap(rest), k))) == v : Nat}:
  %Equal.sym(Nat, Tu.tally(M.swap(rest), k), Tu.tally(rest, k), Tu.tally_swap(rest, k)) : {Nat.add(Tu.one(k, i), Nat.add(Tu.tally(done, k), _)) == v : Nat}
  Equal.trans(Nat, Nat.add(Tu.one(k, i), Nat.add(Tu.tally(done, k), Tu.tally(rest, k))), Nat.add(Tu.tally(done, k), Nat.add(Tu.one(k, i), Tu.tally(rest, k))), v,
    Equal.sym(Nat, Nat.add(Tu.tally(done, k), Nat.add(Tu.one(k, i), Tu.tally(rest, k))), Nat.add(Tu.one(k, i), Nat.add(Tu.tally(done, k), Tu.tally(rest, k))), past(Tu.tally(done, k), Tu.one(k, i), Tu.tally(rest, k))), h)

# A block that wakes counts once more.
def cnt_wake(+k: Tu.Meter, +woke: Bool, +i: Nat, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +h: Cnt(k, done, todo, v)) -> Cnt(k, done, M.wake(woke, i, todo), Nat.add(v, Nat.mul(M.ones(woke), Tu.one(k, i)))):
  %Equal.sym(Nat, Tu.tally(M.wake(woke, i, todo), k), Nat.add(Tu.tally(todo, k), Nat.mul(M.ones(woke), Tu.one(k, i))), Tu.tally_wake(woke, i, todo, k)) : {Nat.add(Tu.tally(done, k), _) == Nat.add(v, Nat.mul(M.ones(woke), Tu.one(k, i))) : Nat}
  %h : {Nat.add(Tu.tally(done, k), Nat.add(Tu.tally(todo, k), Nat.mul(M.ones(woke), Tu.one(k, i)))) == Nat.add(_, Nat.mul(M.ones(woke), Tu.one(k, i))) : Nat}
  Equal.sym(Nat, Nat.add(Nat.add(Tu.tally(done, k), Tu.tally(todo, k)), Nat.mul(M.ones(woke), Tu.one(k, i))), Nat.add(Tu.tally(done, k), Nat.add(Tu.tally(todo, k), Nat.mul(M.ones(woke), Tu.one(k, i)))),
    A.add_assoc(Tu.tally(done, k), Tu.tally(todo, k), Nat.mul(M.ones(woke), Tu.one(k, i))))

# A block in the order isn't asleep.
def is_awake(c: Bool, +a: Nat, +h: {1n+a == M.ones(Bool.not(c)) : Nat}) -> M.Both({c == False{} : Bool}, {a == 0n : Nat}):
  match c:
    case True{}:
      Empty.absurd(M.Both({True{} == False{} : Bool}, {a == 0n : Nat}), A.succ_zero(a, h))
    case False{}:
      ({==}, Equal.cong(Nat, Nat, A.pred, 1n+a, 1n, h))

# The visited block, in short: it is awake and isn't there a second time.
def once(+i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +nap: Nat, +h: Cnt(Tu.Of{i}, done, Con{i, rest}, awake(nap)), +e: {Tu.one(Tu.Of{i}, i) == 1n : Nat}) ->
    M.Both({Nat.is_eq(nap, 60n) == False{} : Bool}, {Nat.add(Tu.tally(done, Tu.Of{i}), Tu.tally(rest, Tu.Of{i})) == 0n : Nat}):
  is_awake(Nat.is_eq(nap, 60n), Nat.add(Tu.tally(done, Tu.Of{i}), Tu.tally(rest, Tu.Of{i})),
    Equal.trans(Nat, 1n+Nat.add(Tu.tally(done, Tu.Of{i}), Tu.tally(rest, Tu.Of{i})), Nat.add(Tu.tally(done, Tu.Of{i}), 1n+Tu.tally(rest, Tu.Of{i})), awake(nap),
      Equal.sym(Nat, Nat.add(Tu.tally(done, Tu.Of{i}), 1n+Tu.tally(rest, Tu.Of{i})), 1n+Nat.add(Tu.tally(done, Tu.Of{i}), Tu.tally(rest, Tu.Of{i})), A.add_succ(Tu.tally(done, Tu.Of{i}), Tu.tally(rest, Tu.Of{i}))),
      (%e : {Nat.add(Tu.tally(done, Tu.Of{i}), Nat.add(_, Tu.tally(rest, Tu.Of{i}))) == awake(nap) : Nat}; h)))

# ---- Length and fuel ----

# s: sleeping belts. The order and the sleepers are at most top.
def Room(+done: +List<Nat>, +todo: +List<Nat>, +s: Nat, +top: Nat) -> Data:
  T.Le(Nat.add(Tu.tally(done, Tu.Each{}), Nat.add(Tu.tally(todo, Tu.Each{}), s)), top)

def Fuel(+todo: +List<Nat>, +s: Nat, +f: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(2n, Tu.tally(todo, Tu.Each{})), s), f)

def room_go(+i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +s: Nat, +top: Nat, +h: Room(done, Con{i, rest}, s, top)) -> Room(Con{i, done}, rest, s, top):
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.V{3n}}], [Tu.tally(done, Tu.Each{}), Tu.tally(rest, Tu.Each{}), s, top], (h, Unit{}), {==})

def room_nap(+i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +s: Nat, +z: Nat, +top: Nat, +h: Room(done, Con{i, rest}, s, top), +g: T.Le(z, 1n+s)) -> Room(done, M.swap(rest), z, top):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Each{}), Tu.tally(rest, Tu.Each{}), Tu.tally_swap(rest, Tu.Each{})) : T.Le(Nat.add(Tu.tally(done, Tu.Each{}), Nat.add(_, z)), top)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{4n}}}, T.V{3n}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{4n}}}], [Tu.tally(done, Tu.Each{}), Tu.tally(rest, Tu.Each{}), z, top, s], (h, (g, Unit{})), {==})

def room_wake(+woke: Bool, +i: Nat, +done: +List<Nat>, +todo: +List<Nat>, +s: Nat, +z: Nat, +top: Nat, +h: Room(done, todo, s, top), +g: T.Le(Nat.add(M.ones(woke), z), s)) -> Room(done, M.wake(woke, i, todo), z, top):
  %Equal.sym(Nat, Tu.tally(M.wake(woke, i, todo), Tu.Each{}), Nat.add(Tu.tally(todo, Tu.Each{}), Nat.mul(M.ones(woke), 1n)), Tu.tally_wake(woke, i, todo, Tu.Each{})) : T.Le(Nat.add(Tu.tally(done, Tu.Each{}), Nat.add(_, z)), top)
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : T.Le(Nat.add(Tu.tally(done, Tu.Each{}), Nat.add(Nat.add(Tu.tally(todo, Tu.Each{}), _), z)), top)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.V{4n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{5n}}}, T.V{4n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{5n}}], [Tu.tally(done, Tu.Each{}), Tu.tally(todo, Tu.Each{}), M.ones(woke), z, top, s], (h, (g, Unit{})), {==})

def fuel_go(+i: Nat, +rest: +List<Nat>, +s: Nat, +z: Nat, +f: Nat, +h: Fuel(Con{i, rest}, s, 1n+f), +g: T.Le(z, 1n+s)) -> Fuel(rest, z, f):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}, T.V{3n}}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{3n}}}], [Tu.tally(rest, Tu.Each{}), z, f, s], (h, (g, Unit{})), {==})

def fuel_nap(+i: Nat, +rest: +List<Nat>, +s: Nat, +z: Nat, +f: Nat, +h: Fuel(Con{i, rest}, s, 1n+f), +g: T.Le(z, 1n+s)) -> Fuel(M.swap(rest), z, f):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Each{}), Tu.tally(rest, Tu.Each{}), Tu.tally_swap(rest, Tu.Each{})) : T.Le(Nat.add(Nat.mul(2n, _), z), f)
  fuel_go(i, rest, s, z, f, h, g)

def fuel_wake.at(woke: Bool, +r: Nat, +s: Nat, +f: Nat, +h: T.Le(Nat.add(Nat.mul(2n, 1n+r), s), 1n+f), +g: T.Le(M.ones(woke), s)) -> T.Le(Nat.add(Nat.mul(2n, Nat.add(r, M.ones(woke))), 0n), f):
  match woke:
    case True{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.K{0n}}}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}, T.V{2n}}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.K{1n}, T.V{2n}}], [r, f, s], (h, (g, Unit{})), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}, T.V{2n}}, T.Plus{T.K{1n}, T.V{1n}}}], [r, f, s], (h, Unit{}), {==})

# A block woken in this visit was a sleeper (s = 1).
def fuel_wake(+woke: Bool, +j: Nat, +i: Nat, +rest: +List<Nat>, +s: Nat, +f: Nat, +h: Fuel(Con{i, rest}, s, 1n+f), +g: T.Le(M.ones(woke), s)) -> Fuel(M.wake(woke, j, rest), 0n, f):
  %Equal.sym(Nat, Tu.tally(M.wake(woke, j, rest), Tu.Each{}), Nat.add(Tu.tally(rest, Tu.Each{}), Nat.mul(M.ones(woke), 1n)), Tu.tally_wake(woke, j, rest, Tu.Each{})) : T.Le(Nat.add(Nat.mul(2n, _), 0n), f)
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : T.Le(Nat.add(Nat.mul(2n, Nat.add(Tu.tally(rest, Tu.Each{}), _)), 0n), f)
  fuel_wake.at(woke, Tu.tally(rest, Tu.Each{}), s, f, h, g)

def in_range.at(a: Nat, +b: Nat, +h: {Nat.add(a, 1n+b) == 0n : Nat}) -> Empty:
  match a:
    case 0n:
      A.succ_zero(b, h)
    case 1n++p:
      A.succ_zero(Nat.add(p, 1n+b), h)

# No entry is out of range.
def in_range(+i: Nat, +n: Nat, +done: +List<Nat>, +rest: +List<Nat>, +h: Cnt(Tu.Past{n}, done, Con{i, rest}, 0n), +e: M.Yes(Nat.is_le(n, i))) -> Empty:
  in_range.at(Tu.tally(done, Tu.Past{n}), Tu.tally(rest, Tu.Past{n}), (%e : {Nat.add(Tu.tally(done, Tu.Past{n}), Nat.add(M.ones(_), Tu.tally(rest, Tu.Past{n}))) == 0n : Nat}; h))

# ---- All the counts of the 4x2 ----

# u: visits of the block still to come in this tick. v: 1 if it is in the order.
def Seat(+k: Tu.Meter, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat) -> Data:
  M.Both(Cnt(k, done, todo, v), {Tu.tally(todo, k) == u : Nat})

def same_sum(+o: Nat, +a: Nat, +b: Nat, +u: Nat, +w: Nat, +h: {Nat.add(o, a) == u : Nat}, +g: {u == Nat.add(o, w) : Nat}, +e: {b == a : Nat}) -> {b == w : Nat}:
  Equal.trans(Nat, b, a, w, e, A.add_cancel_l(o, a, w, Equal.trans(Nat, Nat.add(o, a), u, Nat.add(o, w), h, g)))

def seat_go(+k: Tu.Meter, +i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +v: Nat, +u: Nat, +w: Nat, h: Seat(k, done, Con{i, rest}, v, u), +g: {u == Nat.add(Tu.one(k, i), w) : Nat}) -> Seat(k, Con{i, done}, rest, v, w):
  (+h1, +h2) = h
  (cnt_go(k, i, done, rest, v, h1), same_sum(Tu.one(k, i), Tu.tally(rest, k), Tu.tally(rest, k), u, w, h2, g, {==}))

def seat_nap(+k: Tu.Meter, +i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +v: Nat, +u: Nat, +w: Nat, +z: Nat, h: Seat(k, done, Con{i, rest}, v, u), +g: {u == Nat.add(Tu.one(k, i), w) : Nat}, +e: {v == Nat.add(Tu.one(k, i), z) : Nat}) -> Seat(k, done, M.swap(rest), z, w):
  (+h1, +h2) = h
  (A.add_cancel_l(Tu.one(k, i), Nat.add(Tu.tally(done, k), Tu.tally(M.swap(rest), k)), z, Equal.trans(Nat, Nat.add(Tu.one(k, i), Nat.add(Tu.tally(done, k), Tu.tally(M.swap(rest), k))), v, Nat.add(Tu.one(k, i), z), cnt_nap(k, i, done, rest, v, h1), e)),
   same_sum(Tu.one(k, i), Tu.tally(rest, k), Tu.tally(M.swap(rest), k), u, w, h2, g, Tu.tally_swap(rest, k)))

def seat_wake(+k: Tu.Meter, +woke: Bool, +i: Nat, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, h: Seat(k, done, todo, v, u)) -> Seat(k, done, M.wake(woke, i, todo), Nat.add(v, Nat.mul(M.ones(woke), Tu.one(k, i))), Nat.add(u, Nat.mul(M.ones(woke), Tu.one(k, i)))):
  (+h1, +h2) = h
  (cnt_wake(k, woke, i, done, todo, v, h1), (%h2 : {Tu.tally(M.wake(woke, i, todo), k) == Nat.add(_, Nat.mul(M.ones(woke), Tu.one(k, i))) : Nat}; Tu.tally_wake(woke, i, todo, k)))

def second_zero(a: Nat, +b: Nat, +h: {Nat.add(a, b) == 0n : Nat}) -> {b == 0n : Nat}:
  match a:
    case 0n:
      h
    case 1n++p:
      Empty.absurd({b == 0n : Nat}, A.succ_zero(Nat.add(p, b), h))

# A block that is visited is in the order, once.
def seat_own.at(+i: Nat, +a: Nat, +b: Nat, +c: Bool, +u: Nat, +h2: {Nat.add(Tu.one(Tu.Of{i}, i), b) == u : Nat}, o: M.Both({c == False{} : Bool}, {Nat.add(a, b) == 0n : Nat}), +e: {Tu.one(Tu.Of{i}, i) == 1n : Nat}) ->
    M.Both({c == False{} : Bool}, {u == 1n : Nat}):
  (o1, +o2) = o
  (o1, Equal.trans(Nat, u, Nat.add(Tu.one(Tu.Of{i}, i), b), 1n, Equal.sym(Nat, Nat.add(Tu.one(Tu.Of{i}, i), b), u, h2),
    (%Equal.sym(Nat, Tu.one(Tu.Of{i}, i), 1n, e) : {Nat.add(_, b) == 1n : Nat}; %Equal.sym(Nat, b, 0n, second_zero(a, b, o2)) : {1n+_ == 1n : Nat}; {==})))

def seat_own(+i: Nat, +done: +List<Nat>, +rest: +List<Nat>, +nap: Nat, +u: Nat, h: Seat(Tu.Of{i}, done, Con{i, rest}, awake(nap), u), +e: {Tu.one(Tu.Of{i}, i) == 1n : Nat}) ->
    M.Both({Nat.is_eq(nap, 60n) == False{} : Bool}, {u == 1n : Nat}):
  (+h1, +h2) = h
  seat_own.at(i, Tu.tally(done, Tu.Of{i}), Tu.tally(rest, Tu.Of{i}), Nat.is_eq(nap, 60n), u, h2, once(i, done, rest, nap, h1, e), e)

# u0, u1, u3, u5, u6: visits to come of the mixer and the four belts. v1 to v6: the
# belts in the order. s: how many belts sleep. o: 1 if the outlet belt does.
def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Seat(Tu.Of{0n}, done, todo, 1n, u0), M.Both(Seat(Tu.Of{1n}, done, todo, v1, u1), M.Both(Seat(Tu.Of{3n}, done, todo, v3, u3), M.Both(Seat(Tu.Of{5n}, done, todo, v5, u5), M.Both(Seat(Tu.Of{6n}, done, todo, v6, u6),
    M.Both(Seat(Tu.Past{11n}, done, todo, 0n, 0n), M.Both(Room(done, todo, s, 9n), Fuel(todo, o, f))))))))

def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +w0: Nat, +w1: Nat, +w3: Nat, +w5: Nat, +w6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g3: {u3 == Nat.add(Tu.one(Tu.Of{3n}, i), w3) : Nat}, +g5: {u5 == Nat.add(Tu.one(Tu.Of{5n}, i), w5) : Nat}, +g6: {u6 == Nat.add(Tu.one(Tu.Of{6n}, i), w6) : Nat}, +gp: {0n == Tu.one(Tu.Past{11n}, i) : Nat}) -> Ord(f, Con{i, done}, rest, w0, w1, w3, w5, w6, v1, v3, v5, v6, s, o):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (hr, hf) = r7
  (seat_go(Tu.Of{0n}, i, done, rest, 1n, u0, w0, h0, g0), (seat_go(Tu.Of{1n}, i, done, rest, v1, u1, w1, h1, g1), (seat_go(Tu.Of{3n}, i, done, rest, v3, u3, w3, h3, g3), (seat_go(Tu.Of{5n}, i, done, rest, v5, u5, w5, h5, g5), (seat_go(Tu.Of{6n}, i, done, rest, v6, u6, w6, h6, g6),
    (seat_go(Tu.Past{11n}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {0n == Nat.add(_, 0n) : Nat}; {==})), (room_go(i, done, rest, s, 9n, hr), fuel_go(i, rest, o, o, f, hf, A.le_succ(o)))))))))

def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +w0: Nat, +w1: Nat, +w3: Nat, +w5: Nat, +w6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +z1: Nat, +z3: Nat, +z5: Nat, +z6: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{i, rest}, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o),
  +g0: {u0 == Nat.add(Tu.one(Tu.Of{0n}, i), w0) : Nat}, +g1: {u1 == Nat.add(Tu.one(Tu.Of{1n}, i), w1) : Nat}, +g3: {u3 == Nat.add(Tu.one(Tu.Of{3n}, i), w3) : Nat}, +g5: {u5 == Nat.add(Tu.one(Tu.Of{5n}, i), w5) : Nat}, +g6: {u6 == Nat.add(Tu.one(Tu.Of{6n}, i), w6) : Nat}, +gp: {0n == Tu.one(Tu.Past{11n}, i) : Nat}, +e0: {1n == Nat.add(Tu.one(Tu.Of{0n}, i), 1n) : Nat}, +e1: {v1 == Nat.add(Tu.one(Tu.Of{1n}, i), z1) : Nat}, +e3: {v3 == Nat.add(Tu.one(Tu.Of{3n}, i), z3) : Nat}, +e5: {v5 == Nat.add(Tu.one(Tu.Of{5n}, i), z5) : Nat}, +e6: {v6 == Nat.add(Tu.one(Tu.Of{6n}, i), z6) : Nat},
  +gs: T.Le(s2, 1n+s), +go: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), w0, w1, w3, w5, w6, z1, z3, z5, z6, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (hr, hf) = r7
  +p = {(%gp : {0n == Nat.add(_, 0n) : Nat}; {==}) : {0n == Nat.add(Tu.one(Tu.Past{11n}, i), 0n) : Nat}}
  (seat_nap(Tu.Of{0n}, i, done, rest, 1n, u0, w0, 1n, h0, g0, e0), (seat_nap(Tu.Of{1n}, i, done, rest, v1, u1, w1, z1, h1, g1, e1), (seat_nap(Tu.Of{3n}, i, done, rest, v3, u3, w3, z3, h3, g3, e3), (seat_nap(Tu.Of{5n}, i, done, rest, v5, u5, w5, z5, h5, g5, e5), (seat_nap(Tu.Of{6n}, i, done, rest, v6, u6, w6, z6, h6, g6, e6),
    (seat_nap(Tu.Past{11n}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p), (room_nap(i, done, rest, s, s2, 9n, hr, gs), fuel_nap(i, rest, o, o2, f, hf, go))))))))

def none_more(+k: Tu.Meter, +woke: Bool, +i: Nat, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, +e: {Tu.one(k, i) == 0n : Nat}, h: Seat(k, done, todo, v, u)) -> Seat(k, done, M.wake(woke, i, todo), v, u):
  +z = {(%Equal.sym(Nat, Tu.one(k, i), 0n, e) : {Nat.mul(M.ones(woke), _) == 0n : Nat}; A.mul_zero(M.ones(woke))) : {Nat.mul(M.ones(woke), Tu.one(k, i)) == 0n : Nat}}
  +a = {Equal.trans(Nat, Nat.add(v, Nat.mul(M.ones(woke), Tu.one(k, i))), Nat.add(v, 0n), v, Equal.cong(Nat, Nat, n => Nat.add(v, n), Nat.mul(M.ones(woke), Tu.one(k, i)), 0n, z), A.add_zero(v)) : {Nat.add(v, Nat.mul(M.ones(woke), Tu.one(k, i))) == v : Nat}}
  +b = {Equal.trans(Nat, Nat.add(u, Nat.mul(M.ones(woke), Tu.one(k, i))), Nat.add(u, 0n), u, Equal.cong(Nat, Nat, n => Nat.add(u, n), Nat.mul(M.ones(woke), Tu.one(k, i)), 0n, z), A.add_zero(u)) : {Nat.add(u, Nat.mul(M.ones(woke), Tu.one(k, i))) == u : Nat}}
  %a : Seat(k, done, M.wake(woke, i, todo), _, u)
  %b : Seat(k, done, M.wake(woke, i, todo), Nat.add(v, Nat.mul(M.ones(woke), Tu.one(k, i))), _)
  seat_wake(k, woke, i, done, todo, v, u, h)

def one_more(+woke: Bool, +i: Nat, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, +e: {Tu.one(Tu.Of{i}, i) == 1n : Nat}, h: Seat(Tu.Of{i}, done, todo, v, u)) -> Seat(Tu.Of{i}, done, M.wake(woke, i, todo), Nat.add(v, M.ones(woke)), Nat.add(u, M.ones(woke))):
  +z = {(%Equal.sym(Nat, Tu.one(Tu.Of{i}, i), 1n, e) : {Nat.mul(M.ones(woke), _) == M.ones(woke) : Nat}; A.mul_one(M.ones(woke))) : {Nat.mul(M.ones(woke), Tu.one(Tu.Of{i}, i)) == M.ones(woke) : Nat}}
  %z : Seat(Tu.Of{i}, done, M.wake(woke, i, todo), Nat.add(v, _), Nat.add(u, _))
  seat_wake(Tu.Of{i}, woke, i, done, todo, v, u, h)

# The mixer hands an item to the outlet belt and wakes it if it slept.
def ord_give(+woke: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +w0: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, +s2: Nat, h: Ord(1n+f, done, Con{0n, rest}, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o), +g0: {u0 == 1n+w0 : Nat}, +gs: T.Le(Nat.add(M.ones(woke), s2), s), +go: T.Le(M.ones(woke), o)) ->
    Ord(f, Con{0n, done}, M.wake(woke, 3n, rest), w0, u1, Nat.add(u3, M.ones(woke)), u5, u6, v1, Nat.add(v3, M.ones(woke)), v5, v6, s2, 0n):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (hr, hf) = r7
  (none_more(Tu.Of{0n}, woke, 3n, 0n <> done, rest, 1n, w0, {==}, seat_go(Tu.Of{0n}, 0n, done, rest, 1n, u0, w0, h0, g0)), (none_more(Tu.Of{1n}, woke, 3n, 0n <> done, rest, v1, u1, {==}, seat_go(Tu.Of{1n}, 0n, done, rest, v1, u1, u1, h1, {==})),
   (one_more(woke, 3n, 0n <> done, rest, v3, u3, {==}, seat_go(Tu.Of{3n}, 0n, done, rest, v3, u3, u3, h3, {==})), (none_more(Tu.Of{5n}, woke, 3n, 0n <> done, rest, v5, u5, {==}, seat_go(Tu.Of{5n}, 0n, done, rest, v5, u5, u5, h5, {==})),
   (none_more(Tu.Of{6n}, woke, 3n, 0n <> done, rest, v6, u6, {==}, seat_go(Tu.Of{6n}, 0n, done, rest, v6, u6, u6, h6, {==})), (none_more(Tu.Past{11n}, woke, 3n, 0n <> done, rest, 0n, 0n, {==}, seat_go(Tu.Past{11n}, 0n, done, rest, 0n, 0n, 0n, hp, {==})),
   (room_wake(woke, 3n, 0n <> done, rest, s, s2, 9n, room_go(0n, done, rest, s, 9n, hr), gs), fuel_wake(woke, 3n, 0n, rest, o, f, hf, go))))))))
