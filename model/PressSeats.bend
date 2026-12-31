import Base
import ./Arith.bend as A
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PressOrder.bend as O
import ./PressTurns.bend as U
import ./Timing.bend as T

# PressOrder for a print with any number of blocks. naps: how long each has had
# nothing to do (60: it sleeps, and a block with no turns at all counts as asleep).
# fs: 1 for each block whose turn in this tick is still to come, else 0.
# Written by explore/graphite/proof/pre.py from seats.src.

def at(xs: +List<Nat>, i: Nat) -> Nat:
  match xs i:
    case Nil{} i:
      0n
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+p:
      at(r, p)

def set(xs: +List<Nat>, i: Nat, +y: Nat) -> +List<Nat>:
  match xs i:
    case Nil{} i:
      Nil{}
    case Con{x, r} 0n:
      y <> r
    case Con{x, r} 1n+p:
      x <> set(r, p, y)

# From block j on.
def Seats(naps: +List<Nat>, fs: +List<Nat>, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match naps fs:
    case Nil{} fs:
      Unit
    case Con{n, r} Nil{}:
      M.Yes(False{})
    case Con{n, r} Con{f, q}:
      M.Both(U.Turn(j, todo, done, n, f), Seats(r, q, 1n+j, todo, done))

# Every number listed is that of a block.
def Low(+n: Nat, xs: +List<Nat>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(T.Le(1n+x, n), Low(n, r))

def All(+naps: +List<Nat>, +fs: +List<Nat>, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(Seats(naps, fs, 0n, todo, done), M.Both(Low(M.len(naps), todo), Low(M.len(naps), done)))

# ---- Different numbers ----

def ne_up(i: Nat, k: Nat, +h: T.Le(1n+i, k)) -> {Nat.is_eq(i, k) == False{} : Bool}:
  match i k:
    case i 0n:
      Empty.absurd({Nat.is_eq(i, 0n) == False{} : Bool}, M.clash(h))
    case 0n 1n+q:
      {==}
    case 1n+p 1n+q:
      ne_up(p, q, h)

def ne_down(i: Nat, k: Nat, +h: T.Le(1n+i, k)) -> {Nat.is_eq(k, i) == False{} : Bool}:
  match i k:
    case i 0n:
      Empty.absurd({Nat.is_eq(0n, i) == False{} : Bool}, M.clash(h))
    case 0n 1n+q:
      {==}
    case 1n+p 1n+q:
      ne_down(p, q, h)

def below_sum(+i: Nat, +j: Nat, +p: Nat, +e: {i == Nat.add(j, 1n+p) : Nat}) -> T.Le(1n+j, i):
  %Equal.sym(Nat, i, Nat.add(j, 1n+p), e) : T.Le(1n+j, _)
  %Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : T.Le(1n+j, _)
  A.le_add_r(j, p)

def onward(+i: Nat, +j: Nat, +p: Nat, +e: {i == Nat.add(j, 1n+p) : Nat}) -> {i == Nat.add(1n+j, p) : Nat}:
  Equal.trans(Nat, i, Nat.add(j, 1n+p), 1n+Nat.add(j, p), e, A.add_succ(j, p))

def at_first(+i: Nat, +j: Nat, +e: {i == Nat.add(j, 0n) : Nat}) -> {j == i : Nat}:
  Equal.sym(Nat, i, j, Equal.trans(Nat, i, Nat.add(j, 0n), j, e, A.add_zero(j)))

# ---- A block has had its turn ----

# Blocks after i.
def rest_had(naps: +List<Nat>, fs: +List<Nat>, +i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +lt: T.Le(1n+i, j), h: Seats(naps, fs, j, i <> rest, done)) -> Seats(naps, fs, j, rest, i <> done):
  match naps fs:
    case Nil{} fs:
      Unit{}
    case Con{+n, +r} Nil{}:
      h
    case Con{+n, +r} Con{+f, +q}:
      (one, more) = h
      (U.turn_by(i, j, rest, done, n, f, ne_up(i, j, lt), one), rest_had(r, q, i, 1n+j, rest, done, A.le_trans(1n+i, j, 1n+j, lt, A.le_succ(j)), more))

def rest_slept(naps: +List<Nat>, fs: +List<Nat>, +i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +lt: T.Le(1n+i, j), h: Seats(naps, fs, j, i <> rest, done)) -> Seats(naps, fs, j, M.swap(rest), done):
  match naps fs:
    case Nil{} fs:
      Unit{}
    case Con{+n, +r} Nil{}:
      h
    case Con{+n, +r} Con{+f, +q}:
      (one, more) = h
      (U.turn_past(i, j, rest, done, n, f, ne_up(i, j, lt), one), rest_slept(r, q, i, 1n+j, rest, done, A.le_trans(1n+i, j, 1n+j, lt, A.le_succ(j)), more))

def rest_woke(naps: +List<Nat>, fs: +List<Nat>, +b: Bool, +i: Nat, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +lt: T.Le(1n+i, j), h: Seats(naps, fs, j, todo, done)) -> Seats(naps, fs, j, M.wake(b, i, todo), done):
  match naps fs:
    case Nil{} fs:
      Unit{}
    case Con{+n, +r} Nil{}:
      h
    case Con{+n, +r} Con{+f, +q}:
      (one, more) = h
      (U.turn_still(b, i, j, todo, done, n, f, ne_up(i, j, lt), one), rest_woke(r, q, b, i, 1n+j, todo, done, A.le_trans(1n+i, j, 1n+j, lt, A.le_succ(j)), more))

def had_from(naps: +List<Nat>, fs: +List<Nat>, p: Nat, +i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +new: Nat, +up: {O.rests(new) == 0n : Nat}, +e: {i == Nat.add(j, p) : Nat}, +in: T.Le(1n+p, M.len(naps)), h: Seats(naps, fs, j, i <> rest, done)) ->
    M.Both({at(fs, p) == 1n : Nat}, Seats(set(naps, p, new), set(fs, p, 0n), j, rest, i <> done)):
  match naps fs p:
    case Nil{} fs p:
      Empty.absurd(M.Both({at(fs, p) == 1n : Nat}, Unit), M.clash(in))
    case Con{+n, +r} Nil{} p:
      Empty.absurd(M.Both({0n == 1n : Nat}, Seats(set(n <> r, p, new), Nil{}, j, rest, i <> done)), M.clash(h))
    case Con{+n, +r} Con{+f, +q} 0n:
      (one, more) = h
      +ji = {at_first(i, j, e) : {j == i : Nat}}
      +both = {U.turn_had(i, rest, done, n, new, f, up, (%ji : U.Turn(_, i <> rest, done, n, f); one)) : M.Both({f == 1n : Nat}, U.Turn(i, rest, i <> done, new, 0n))}
      (T.first({f == 1n : Nat}, U.Turn(i, rest, i <> done, new, 0n), both),
        ((%Equal.sym(Nat, j, i, ji) : U.Turn(_, rest, i <> done, new, 0n); T.second({f == 1n : Nat}, U.Turn(i, rest, i <> done, new, 0n), both)),
          rest_had(r, q, i, 1n+j, rest, done, (%ji : T.Le(1n+_, 1n+j); A.le_refl(j)), more)))
    case Con{+n, +r} Con{+f, +q} 1n++p:
      (one, more) = h
      +got = {had_from(r, q, p, i, 1n+j, rest, done, new, up, onward(i, j, p, e), in, more) : M.Both({at(q, p) == 1n : Nat}, Seats(set(r, p, new), set(q, p, 0n), 1n+j, rest, i <> done))}
      (T.first({at(q, p) == 1n : Nat}, Seats(set(r, p, new), set(q, p, 0n), 1n+j, rest, i <> done), got), (U.turn_by(i, j, rest, done, n, f, ne_down(j, i, below_sum(i, j, p, e)), one), T.second({at(q, p) == 1n : Nat}, Seats(set(r, p, new), set(q, p, 0n), 1n+j, rest, i <> done), got)))

# ---- It falls asleep ----

def slept_from(naps: +List<Nat>, fs: +List<Nat>, p: Nat, +i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +new: Nat, +up: {O.rests(new) == 1n : Nat}, +e: {i == Nat.add(j, p) : Nat}, +in: T.Le(1n+p, M.len(naps)), h: Seats(naps, fs, j, i <> rest, done)) ->
    M.Both({at(fs, p) == 1n : Nat}, Seats(set(naps, p, new), set(fs, p, 0n), j, M.swap(rest), done)):
  match naps fs p:
    case Nil{} fs p:
      Empty.absurd(M.Both({at(fs, p) == 1n : Nat}, Unit), M.clash(in))
    case Con{+n, +r} Nil{} p:
      Empty.absurd(M.Both({0n == 1n : Nat}, Seats(set(n <> r, p, new), Nil{}, j, M.swap(rest), done)), M.clash(h))
    case Con{+n, +r} Con{+f, +q} 0n:
      (one, more) = h
      +ji = {at_first(i, j, e) : {j == i : Nat}}
      +both = {U.turn_slept(i, rest, done, n, new, f, up, (%ji : U.Turn(_, i <> rest, done, n, f); one)) : M.Both({f == 1n : Nat}, U.Turn(i, M.swap(rest), done, new, 0n))}
      (T.first({f == 1n : Nat}, U.Turn(i, M.swap(rest), done, new, 0n), both),
        ((%Equal.sym(Nat, j, i, ji) : U.Turn(_, M.swap(rest), done, new, 0n); T.second({f == 1n : Nat}, U.Turn(i, M.swap(rest), done, new, 0n), both)),
          rest_slept(r, q, i, 1n+j, rest, done, (%ji : T.Le(1n+_, 1n+j); A.le_refl(j)), more)))
    case Con{+n, +r} Con{+f, +q} 1n++p:
      (one, more) = h
      +got = {slept_from(r, q, p, i, 1n+j, rest, done, new, up, onward(i, j, p, e), in, more) : M.Both({at(q, p) == 1n : Nat}, Seats(set(r, p, new), set(q, p, 0n), 1n+j, M.swap(rest), done))}
      (T.first({at(q, p) == 1n : Nat}, Seats(set(r, p, new), set(q, p, 0n), 1n+j, M.swap(rest), done), got), (U.turn_past(i, j, rest, done, n, f, ne_down(j, i, below_sum(i, j, p, e)), one), T.second({at(q, p) == 1n : Nat}, Seats(set(r, p, new), set(q, p, 0n), 1n+j, M.swap(rest), done), got)))

# ---- A block is woken ----

def woke_from(naps: +List<Nat>, fs: +List<Nat>, p: Nat, +b: Bool, +i: Nat, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +e: {i == Nat.add(j, p) : Nat}, +in: T.Le(1n+p, M.len(naps)), +eb: {Nat.is_eq(at(naps, p), 60n) == b : Bool}, h: Seats(naps, fs, j, todo, done)) ->
    Seats(set(naps, p, 0n), set(fs, p, L.count(M.wake(b, i, todo), i)), j, M.wake(b, i, todo), done):
  match naps fs p:
    case Nil{} fs p:
      Unit{}
    case Con{+n, +r} Nil{} p:
      Empty.absurd(Seats(set(n <> r, p, 0n), Nil{}, j, M.wake(b, i, todo), done), M.clash(h))
    case Con{+n, +r} Con{+f, +q} 0n:
      (one, more) = h
      +ji = {at_first(i, j, e) : {j == i : Nat}}
      ((%Equal.sym(Nat, j, i, ji) : U.Turn(_, M.wake(b, i, todo), done, 0n, L.count(M.wake(b, i, todo), i))
        %eb : U.Turn(i, M.wake(_, i, todo), done, 0n, L.count(M.wake(_, i, todo), i))
        U.turn_woke(i, todo, done, n, f, (%ji : U.Turn(_, todo, done, n, f); one))),
          rest_woke(r, q, b, i, 1n+j, todo, done, (%ji : T.Le(1n+_, 1n+j); A.le_refl(j)), more))
    case Con{+n, +r} Con{+f, +q} 1n++p:
      (one, more) = h
      (U.turn_still(b, i, j, todo, done, n, f, ne_down(j, i, below_sum(i, j, p, e)), one), woke_from(r, q, p, b, i, 1n+j, todo, done, onward(i, j, p, e), in, eb, more))

# ---- The numbers listed ----

def low_reverse(xs: +List<Nat>, +n: Nat, +ys: +List<Nat>, +b: Low(n, ys), h: Low(n, xs)) -> Low(n, List.reverse.go(&2, Nat, xs, ys)):
  match xs:
    case Nil{}:
      b
    case Con{+x, +r}:
      (one, more) = h
      low_reverse(r, n, x <> ys, (one, b), more)

def low_end(xs: +List<Nat>, +n: Nat, +i: Nat, +g: T.Le(1n+i, n), h: Low(n, xs)) -> Low(n, List.append(&2, Nat, xs, [i])):
  match xs:
    case Nil{}:
      (g, Unit{})
    case Con{+x, +r}:
      (one, more) = h
      (one, low_end(r, n, i, g, more))

def low_wake(b: Bool, +n: Nat, +i: Nat, +xs: +List<Nat>, +g: T.Le(1n+i, n), h: Low(n, xs)) -> Low(n, M.wake(b, i, xs)):
  match b:
    case True{}:
      low_end(xs, n, i, g, h)
    case False{}:
      h

def low_swap_go(t: +List<Nat>, +n: Nat, +x: Nat, +acc: +List<Nat>, +g: T.Le(1n+x, n), +b: Low(n, acc), h: Low(n, t)) -> Low(n, M.swap.go(t, x, acc)):
  match t:
    case Nil{}:
      (g, low_reverse(acc, n, Nil{}, Unit{}, b))
    case Con{+y, +r}:
      (one, more) = h
      low_swap_go(r, n, y, x <> acc, one, (g, b), more)

def low_swap(xs: +List<Nat>, +n: Nat, h: Low(n, xs)) -> Low(n, M.swap(xs)):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (one, more) = h
      low_swap_go(r, n, x, Nil{}, one, Unit{}, more)

def len_set(xs: +List<Nat>, i: Nat, +y: Nat) -> {M.len(set(xs, i, y)) == M.len(xs) : Nat}:
  match xs i:
    case Nil{} i:
      {==}
    case Con{+x, +r} 0n:
      {==}
    case Con{+x, +r} 1n+p:
      A.succ_cong(M.len(set(r, p, y)), M.len(r), len_set(r, p, y))

# ---- All together ----

law had:
  for +i: Nat
  for +naps: +List<Nat>
  for +fs: +List<Nat>
  for +rest: +List<Nat>
  for +done: +List<Nat>
  for +new: Nat
  for +up: {O.rests(new) == 0n : Nat}
  for h: All(naps, fs, i <> rest, done)
  M.Both({at(fs, i) == 1n : Nat}, All(set(naps, i, new), set(fs, i, 0n), rest, i <> done))

def had(i, naps, fs, rest, done, new, up, h):
  (seats, ((this_, more), was)) = h
  +this = {this_ : T.Le(1n+i, M.len(naps))}
  +got = {had_from(naps, fs, i, i, 0n, rest, done, new, up, {==}, this, seats) : M.Both({at(fs, i) == 1n : Nat}, Seats(set(naps, i, new), set(fs, i, 0n), 0n, rest, i <> done))}
  (T.first({at(fs, i) == 1n : Nat}, Seats(set(naps, i, new), set(fs, i, 0n), 0n, rest, i <> done), got), (T.second({at(fs, i) == 1n : Nat}, Seats(set(naps, i, new), set(fs, i, 0n), 0n, rest, i <> done), got), (%Equal.sym(Nat, M.len(set(naps, i, new)), M.len(naps), len_set(naps, i, new)) : M.Both(Low(_, rest), M.Both(T.Le(1n+i, _), Low(_, done)))
    (more, (this, was)))))

law slept:
  for +i: Nat
  for +naps: +List<Nat>
  for +fs: +List<Nat>
  for +rest: +List<Nat>
  for +done: +List<Nat>
  for +new: Nat
  for +up: {O.rests(new) == 1n : Nat}
  for h: All(naps, fs, i <> rest, done)
  M.Both({at(fs, i) == 1n : Nat}, All(set(naps, i, new), set(fs, i, 0n), M.swap(rest), done))

def slept(i, naps, fs, rest, done, new, up, h):
  (seats, ((this_, more), was)) = h
  +this = {this_ : T.Le(1n+i, M.len(naps))}
  +got = {slept_from(naps, fs, i, i, 0n, rest, done, new, up, {==}, this, seats) : M.Both({at(fs, i) == 1n : Nat}, Seats(set(naps, i, new), set(fs, i, 0n), 0n, M.swap(rest), done))}
  (T.first({at(fs, i) == 1n : Nat}, Seats(set(naps, i, new), set(fs, i, 0n), 0n, M.swap(rest), done), got), (T.second({at(fs, i) == 1n : Nat}, Seats(set(naps, i, new), set(fs, i, 0n), 0n, M.swap(rest), done), got), (%Equal.sym(Nat, M.len(set(naps, i, new)), M.len(naps), len_set(naps, i, new)) : M.Both(Low(_, M.swap(rest)), Low(_, done))
    (low_swap(rest, M.len(naps), more), was))))

# A belt that gets an item is awake after it.
law woke:
  for +i: Nat
  for +b: Bool
  for +naps: +List<Nat>
  for +fs: +List<Nat>
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +in: T.Le(1n+i, M.len(naps))
  for +eb: {Nat.is_eq(at(naps, i), 60n) == b : Bool}
  for h: All(naps, fs, todo, done)
  All(set(naps, i, 0n), set(fs, i, L.count(M.wake(b, i, todo), i)), M.wake(b, i, todo), done)

def woke(i, b, naps, fs, todo, done, in, eb, h):
  (seats, (more, was)) = h
  (woke_from(naps, fs, i, b, i, 0n, todo, done, {==}, in, eb, seats), (%Equal.sym(Nat, M.len(set(naps, i, 0n)), M.len(naps), len_set(naps, i, 0n)) : M.Both(Low(_, M.wake(b, i, todo)), Low(_, done))
    (low_wake(b, M.len(naps), i, todo, in, more), was)))

# The next tick: all that was done is still to come, in the other order.
def counts(naps: +List<Nat>, +j: Nat, +xs: +List<Nat>) -> +List<Nat>:
  match naps:
    case Nil{}:
      Nil{}
    case Con{n, r}:
      L.count(xs, j) <> counts(r, 1n+j, xs)

def again_from(naps: +List<Nat>, fs: +List<Nat>, +j: Nat, +done: +List<Nat>, h: Seats(naps, fs, j, Nil{}, done)) -> Seats(naps, counts(naps, j, List.reverse.go(&2, Nat, done, Nil{})), j, List.reverse.go(&2, Nat, done, Nil{}), Nil{}):
  match naps fs:
    case Nil{} fs:
      Unit{}
    case Con{+n, +r} Nil{}:
      Empty.absurd(Seats(n <> r, counts(n <> r, j, List.reverse.go(&2, Nat, done, Nil{})), j, List.reverse.go(&2, Nat, done, Nil{}), Nil{}), M.clash(h))
    case Con{+n, +r} Con{+f, +q}:
      (one, more) = h
      (U.turn_again(j, done, n, f, one), again_from(r, q, 1n+j, done, more))

law again:
  for +naps: +List<Nat>
  for +fs: +List<Nat>
  for +done: +List<Nat>
  for h: All(naps, fs, Nil{}, done)
  All(naps, counts(naps, 0n, List.reverse.go(&2, Nat, done, Nil{})), List.reverse.go(&2, Nat, done, Nil{}), Nil{})

def again(naps, fs, done, h):
  (seats, (none, was)) = h
  (again_from(naps, fs, 0n, done, seats), (low_reverse(done, M.len(naps), Nil{}, Unit{}, was), Unit{}))

# When nobody is left, no turn is to come.
def Over(naps: +List<Nat>, fs: +List<Nat>) -> Data:
  match naps fs:
    case Nil{} fs:
      Unit
    case Con{n, r} Nil{}:
      Unit
    case Con{n, r} Con{f, q}:
      M.Both({0n == f : Nat}, Over(r, q))

def over_from(naps: +List<Nat>, fs: +List<Nat>, +j: Nat, +done: +List<Nat>, h: Seats(naps, fs, j, Nil{}, done)) -> Over(naps, fs):
  match naps fs:
    case Nil{} fs:
      Unit{}
    case Con{+n, +r} Nil{}:
      Unit{}
    case Con{+n, +r} Con{+f, +q}:
      ((a, b), more) = h
      (b, over_from(r, q, 1n+j, done, more))

def over(+naps: +List<Nat>, +fs: +List<Nat>, +done: +List<Nat>, h: All(naps, fs, Nil{}, done)) -> Over(naps, fs):
  (seats, more) = h
  over_from(naps, fs, 0n, done, seats)

# A turn is to come once at most.
def Once(fs: +List<Nat>) -> Data:
  match fs:
    case Nil{}:
      Unit
    case Con{f, q}:
      M.Both(T.Le(f, 1n), Once(q))

def once_one(+j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +n: Nat, +f: Nat, h: U.Turn(j, todo, done, n, f)) -> T.Le(f, 1n):
  (a, b) = h
  %b : T.Le(_, 1n)
  U.most(j, todo, done, n, a)

def Same(naps: +List<Nat>, fs: +List<Nat>) -> Data:
  match naps fs:
    case Nil{} Nil{}:
      Unit
    case Nil{} Con{f, q}:
      M.Yes(False{})
    case Con{n, r} Nil{}:
      M.Yes(False{})
    case Con{n, r} Con{f, q}:
      Same(r, q)

def once_from(naps: +List<Nat>, fs: +List<Nat>, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, same: Same(naps, fs), h: Seats(naps, fs, j, todo, done)) -> Once(fs):
  match naps fs:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{+f, +q}:
      Empty.absurd(Once(f <> q), M.clash(same))
    case Con{+n, +r} Nil{}:
      Unit{}
    case Con{+n, +r} Con{+f, +q}:
      (one, more) = h
      (once_one(j, todo, done, n, f, one), once_from(r, q, 1n+j, todo, done, same, more))

def once(+naps: +List<Nat>, +fs: +List<Nat>, +todo: +List<Nat>, +done: +List<Nat>, +same: Same(naps, fs), h: All(naps, fs, todo, done)) -> Once(fs):
  (seats, more) = h
  once_from(naps, fs, 0n, todo, done, same, seats)

# ---- How many are listed: no more than there are blocks ----

def total(n: Nat, +xs: +List<Nat>) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++p:
      Nat.add(L.count(xs, p), total(p, xs))

def total_none(n: Nat) -> {0n == total(n, Nil{}) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++p:
      total_none(p)

def total_grows(n: Nat, +x: Nat, +r: +List<Nat>) -> T.Le(total(n, r), total(n, Con{x, r})):
  match n:
    case 0n:
      {==}
    case 1n++p:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [L.count(r, p), total(p, r), L.count(Con{x, r}, p), total(p, Con{x, r})], (A.le_add_l(M.ones(Nat.is_eq(x, p)), L.count(r, p)), (total_grows(p, x, r), Unit{})), {==})

def total_step(b: Bool, +p: Nat, +x: Nat, +r: +List<Nat>, +h: T.Le(1n+x, 1n+p), +e: {Nat.is_eq(x, p) == b : Bool}, or: {Nat.is_le(p, x) == True{} : Bool} | {Nat.is_lt(x, p) == True{} : Bool},
  rec: T.Le(1n+x, p) -> T.Le(1n+total(p, r), total(p, Con{x, r}))) -> T.Le(1n+total(1n+p, r), total(1n+p, Con{x, r})):
  match b or:
    case True{} or:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [L.count(r, p), total(p, r), L.count(Con{x, r}, p), total(p, Con{x, r})], ((%Equal.sym(Bool, Nat.is_eq(x, p), True{}, e) : T.Le(Nat.add(1n, L.count(r, p)), Nat.add(M.ones(_), L.count(r, p))); A.le_refl(L.count(r, p))), (total_grows(p, x, r), Unit{})), {==})
    case False{} Inl{le}:
      Empty.absurd(T.Le(1n+total(1n+p, r), total(1n+p, Con{x, r})), A.ne_of_is_eq_false(x, p, e, A.le_antisym(x, p, h, le)))
    case False{} Inr{lt}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}], [L.count(r, p), total(p, r), L.count(Con{x, r}, p), total(p, Con{x, r})], (A.le_add_l(M.ones(Nat.is_eq(x, p)), L.count(r, p)), (rec(A.succ_le_of_lt(x, p, lt)), Unit{})), {==})

def total_one(n: Nat, +x: Nat, +r: +List<Nat>, +h: T.Le(1n+x, n)) -> T.Le(1n+total(n, r), total(n, Con{x, r})):
  match n:
    case 0n:
      Empty.absurd(T.Le(1n+total(0n, r), total(0n, Con{x, r})), M.clash(h))
    case 1n++p:
      total_step(Nat.is_eq(x, p), p, x, r, h, {==}, A.le_or_gt(p, x), g => total_one(p, x, r, g))

def len_total(xs: +List<Nat>, +n: Nat, h: Low(n, xs)) -> T.Le(M.len(xs), total(n, xs)):
  match xs:
    case Nil{}:
      A.zero_le(total(n, Nil{}))
    case Con{+x, +r}:
      (one, more) = h
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{1n}}], [M.len(r), total(n, Con{x, r}), total(n, r)], (len_total(r, n, more), (total_one(n, x, r, one), Unit{})), {==})

# A belt that is woken: its turn is to come at least as often as before.
def count_woke(b: Bool, +i: Nat, +todo: +List<Nat>) -> T.Le(L.count(todo, i), L.count(M.wake(b, i, todo), i)):
  +c = b
  %Equal.sym(Nat, L.count(M.wake(c, i, todo), i), Nat.add(L.count(todo, i), Nat.mul(M.ones(c), M.ones(Nat.is_eq(i, i)))), O.wake_count(c, i, i, todo)) : T.Le(L.count(todo, i), _)
  A.le_add_r(L.count(todo, i), Nat.mul(M.ones(c), M.ones(Nat.is_eq(i, i))))
