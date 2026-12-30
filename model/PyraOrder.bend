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
