import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# The update order: how often a block is in it, how long it is, and how many
# entries are out of range. A belt that falls asleep is replaced by the last entry
# (Machine.swap), one that wakes goes to the end (Machine.wake). For any print.

# What is counted: one block, every entry, or the entries from n on.
type Meter is Data:
  Of{block: Nat}
  Each{}
  Past{n: Nat}

def one(k: Meter, x: Nat) -> Nat:
  match k:
    case Of{i}:
      M.ones(Nat.is_eq(x, i))
    case Each{}:
      1n
    case Past{n}:
      M.ones(Nat.is_le(n, x))

def tally(xs: +List<Nat>, +k: Meter) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(one(k, x), tally(r, k))

def eq3(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {d == Nat.add(b, c) : Nat}) -> {Nat.add(a, d) == Nat.add(Nat.add(a, b), c) : Nat}:
  %Equal.sym(Nat, d, Nat.add(b, c), e) : {Nat.add(a, _) == Nat.add(Nat.add(a, b), c) : Nat}
  Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), A.add_assoc(a, b, c))

def tally_app(xs: +List<Nat>, +ys: +List<Nat>, +k: Meter) -> {tally(List.append(&2, Nat, xs, ys), k) == Nat.add(tally(xs, k), tally(ys, k)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      eq3(one(k, x), tally(r, k), tally(ys, k), tally(List.append(&2, Nat, r, ys), k), tally_app(r, ys, k))

# (a + b) + c = b + (a + c)
def shift(+a: Nat, +b: Nat, +c: Nat) -> {Nat.add(b, Nat.add(a, c)) == Nat.add(Nat.add(a, b), c) : Nat}:
  A.le_antisym(Nat.add(b, Nat.add(a, c)), Nat.add(Nat.add(a, b), c),
    T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [a, b, c], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [a, b, c], Unit{}, {==}))

# The order of the next tick is the one of this tick turned round.
def tally_turn(xs: +List<Nat>, +ys: +List<Nat>, +k: Meter) -> {tally(List.reverse.go(&2, Nat, xs, ys), k) == Nat.add(tally(xs, k), tally(ys, k)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, tally(List.reverse.go(&2, Nat, r, x <> ys), k), Nat.add(tally(r, k), Nat.add(one(k, x), tally(ys, k))), Nat.add(Nat.add(one(k, x), tally(r, k)), tally(ys, k)),
        tally_turn(r, x <> ys, k), shift(one(k, x), tally(r, k), tally(ys, k)))

def zero_right(+a: Nat, +b: Nat, +e: {b == Nat.add(a, 0n) : Nat}) -> {b == a : Nat}:
  Equal.trans(Nat, b, Nat.add(a, 0n), a, e, A.add_zero(a))

def tally_swap.go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>, +k: Meter) -> {tally(M.swap.go(t, h, acc), k) == Nat.add(Nat.add(one(k, h), tally(t, k)), tally(acc, k)) : Nat}:
  match t:
    case Nil{}:
      %Equal.sym(Nat, tally(List.reverse.go(&2, Nat, acc, Nil{}), k), tally(acc, k), zero_right(tally(acc, k), tally(List.reverse.go(&2, Nat, acc, Nil{}), k), tally_turn(acc, Nil{}, k))) :
        {Nat.add(one(k, h), _) == Nat.add(Nat.add(one(k, h), 0n), tally(acc, k)) : Nat}
      eq3(one(k, h), 0n, tally(acc, k), tally(acc, k), {==})
    case Con{+x, +r}:
      Equal.trans(Nat, tally(M.swap.go(r, x, h <> acc), k), Nat.add(Nat.add(one(k, x), tally(r, k)), Nat.add(one(k, h), tally(acc, k))), Nat.add(Nat.add(one(k, h), Nat.add(one(k, x), tally(r, k))), tally(acc, k)),
        tally_swap.go(r, x, h <> acc, k), shift(one(k, h), Nat.add(one(k, x), tally(r, k)), tally(acc, k)))

def tally_swap(xs: +List<Nat>, +k: Meter) -> {tally(M.swap(xs), k) == tally(xs, k) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      zero_right(Nat.add(one(k, h), tally(t, k)), tally(M.swap.go(t, h, Nil{}), k), tally_swap.go(t, h, Nil{}, k))

# A block that wakes counts once more.
def tally_wake(woke: Bool, +i: Nat, +xs: +List<Nat>, +k: Meter) -> {tally(M.wake(woke, i, xs), k) == Nat.add(tally(xs, k), Nat.mul(M.ones(woke), one(k, i))) : Nat}:
  match woke:
    case False{}:
      Equal.sym(Nat, Nat.add(tally(xs, k), 0n), tally(xs, k), A.add_zero(tally(xs, k)))
    case True{}:
      tally_app(xs, [i], k)
