import Base
import ./Arith.bend as A
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# Who still has its turn in a tick, for a print of any recipe.
# Written by explore/graphite/proof/pre.py from order.src.
#
# Once(i, todo, done, nap): block i is on one of the two lists exactly once, or it
# is a belt asleep (nap 60) and on neither. So count(todo, i) is 1 while its turn is
# still to come, and 0 after it. Nothing else about the order matters to a proof
# that follows each block by that count, so no list of orders is needed.
# A block that never sleeps has nap 0.

def rests(+nap: Nat) -> Nat:
  M.ones(Nat.is_eq(nap, 60n))

def Once(+i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat) -> Data:
  {Nat.add(L.count(todo, i), Nat.add(L.count(done, i), rests(nap))) == 1n : Nat}

# ---- Small steps ----

def tight(x: Nat, y: Nat, h: {1n+Nat.add(x, y) == 1n : Nat}) -> M.Both({x == 0n : Nat}, {y == 0n : Nat}):
  match x y:
    case 0n 0n:
      ({==}, {==})
    case 0n 1n+b:
      Empty.absurd(M.Both({0n == 0n : Nat}, {1n+b == 0n : Nat}), A.succ_zero(b, A.succ_inj(1n+b, 0n, h)))
    case 1n+a +y:
      Empty.absurd(M.Both({1n+a == 0n : Nat}, {y == 0n : Nat}), A.succ_zero(Nat.add(a, y), A.succ_inj(1n+Nat.add(a, y), 0n, h)))

def self_one(+i: Nat) -> {M.ones(Nat.is_eq(i, i)) == 1n : Nat}:
  Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(i, i), True{}, A.is_eq_refl(i))

def count_self(+i: Nat, +xs: +List<Nat>) -> {L.count(i <> xs, i) == 1n+L.count(xs, i) : Nat}:
  Equal.cong(Nat, Nat, x => Nat.add(x, L.count(xs, i)), M.ones(Nat.is_eq(i, i)), 1n, self_one(i))

# ---- Taking the next block ----

# The block whose turn it is comes nowhere else, and is awake.
law taken:
  for +i: Nat
  for +rest: +List<Nat>
  for +done: +List<Nat>
  for +nap: Nat
  for h: Once(i, i <> rest, done, nap)
  M.Both({L.count(rest, i) == 0n : Nat}, M.Both({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat}))

def both_none(y: Nat, z: Nat, h: {Nat.add(y, z) == 0n : Nat}) -> M.Both({y == 0n : Nat}, {z == 0n : Nat}):
  match y:
    case 0n:
      ({==}, h)
    case 1n+a:
      Empty.absurd(M.Both({1n+a == 0n : Nat}, {z == 0n : Nat}), A.succ_zero(Nat.add(a, z), h))

def taken_two(+x: Nat, +y: Nat, +z: Nat, h: M.Both({x == 0n : Nat}, {Nat.add(y, z) == 0n : Nat})) -> M.Both({x == 0n : Nat}, M.Both({y == 0n : Nat}, {z == 0n : Nat})):
  (a, b) = h
  (a, both_none(y, z, b))

def taken(i, rest, done, nap, h):
  +c = {L.count(rest, i) : Nat}
  +y = {Nat.add(L.count(done, i), rests(nap)) : Nat}
  taken_two(c, L.count(done, i), rests(nap), tight(c, y,
    (%count_self(i, rest) : {Nat.add(_, y) == 1n : Nat}
      h)))

# ---- Putting it back ----

# It stays awake: it has had its turn.
law had:
  for +i: Nat
  for +rest: +List<Nat>
  for +done: +List<Nat>
  for +nap: Nat
  for +new: Nat
  for +h: Once(i, i <> rest, done, nap)
  for +up: {rests(new) == 0n : Nat}
  Once(i, rest, i <> done, new)

def had(i, rest, done, nap, new, h, up):
  +t = {taken(i, rest, done, nap, h) : M.Both({L.count(rest, i) == 0n : Nat}, M.Both({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat}))}
  +u = {T.second({L.count(rest, i) == 0n : Nat}, M.Both({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat}), t) : M.Both({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat})}
  %Equal.sym(Nat, L.count(rest, i), 0n, T.first({L.count(rest, i) == 0n : Nat}, M.Both({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat}), t)) :
    {Nat.add(_, Nat.add(L.count(i <> done, i), rests(new))) == 1n : Nat}
  %Equal.sym(Nat, L.count(i <> done, i), 1n+L.count(done, i), count_self(i, done)) : {Nat.add(_, rests(new)) == 1n : Nat}
  %Equal.sym(Nat, L.count(done, i), 0n, T.first({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat}, u)) : {Nat.add(1n+_, rests(new)) == 1n : Nat}
  %Equal.sym(Nat, rests(new), 0n, up) : {Nat.add(1n, _) == 1n : Nat}
  {==}

# It falls asleep: it leaves the lists, and the last entry takes its place.
law slept:
  for +i: Nat
  for +rest: +List<Nat>
  for +done: +List<Nat>
  for +nap: Nat
  for +new: Nat
  for +h: Once(i, i <> rest, done, nap)
  for +down: {rests(new) == 1n : Nat}
  Once(i, M.swap(rest), done, new)

def slept(i, rest, done, nap, new, h, down):
  +t = {taken(i, rest, done, nap, h) : M.Both({L.count(rest, i) == 0n : Nat}, M.Both({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat}))}
  +u = {T.second({L.count(rest, i) == 0n : Nat}, M.Both({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat}), t) : M.Both({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat})}
  %Equal.sym(Nat, L.count(M.swap(rest), i), L.count(rest, i), Or.count_swap(rest, i)) : {Nat.add(_, Nat.add(L.count(done, i), rests(new))) == 1n : Nat}
  %Equal.sym(Nat, L.count(rest, i), 0n, T.first({L.count(rest, i) == 0n : Nat}, M.Both({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat}), t)) :
    {Nat.add(_, Nat.add(L.count(done, i), rests(new))) == 1n : Nat}
  %Equal.sym(Nat, L.count(done, i), 0n, T.first({L.count(done, i) == 0n : Nat}, {rests(nap) == 0n : Nat}, u)) : {Nat.add(0n, Nat.add(_, rests(new))) == 1n : Nat}
  down

# ---- The others ----

# What another block sees when i has had its turn.
def skip(+i: Nat, +j: Nat, +xs: +List<Nat>, +ne: {Nat.is_eq(i, j) == False{} : Bool}) -> {L.count(i <> xs, j) == L.count(xs, j) : Nat}:
  Equal.cong(Bool, Nat, b => Nat.add(M.ones(b), L.count(xs, j)), Nat.is_eq(i, j), False{}, ne)

def other_had(+i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, h: Once(j, i <> rest, done, nap)) -> Once(j, rest, i <> done, nap):
  %Equal.sym(Nat, L.count(i <> done, j), L.count(done, j), skip(i, j, done, ne)) : {Nat.add(L.count(rest, j), Nat.add(_, rests(nap))) == 1n : Nat}
  %skip(i, j, rest, ne) : {Nat.add(_, Nat.add(L.count(done, j), rests(nap))) == 1n : Nat}
  h

def other_slept(+i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +nap: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, h: Once(j, i <> rest, done, nap)) -> Once(j, M.swap(rest), done, nap):
  %Equal.sym(Nat, L.count(M.swap(rest), j), L.count(rest, j), Or.count_swap(rest, j)) : {Nat.add(_, Nat.add(L.count(done, j), rests(nap))) == 1n : Nat}
  %skip(i, j, rest, ne) : {Nat.add(_, Nat.add(L.count(done, j), rests(nap))) == 1n : Nat}
  h

# ---- Waking ----

def wake_count(b: Bool, +i: Nat, +j: Nat, +todo: +List<Nat>) -> {L.count(M.wake(b, i, todo), j) == Nat.add(L.count(todo, j), Nat.mul(M.ones(b), M.ones(Nat.is_eq(i, j)))) : Nat}:
  match b:
    case True{}:
      %Equal.sym(Nat, Nat.add(M.ones(Nat.is_eq(i, j)), 0n), M.ones(Nat.is_eq(i, j)), A.add_zero(M.ones(Nat.is_eq(i, j)))) :
        {L.count(M.wake(True{}, i, todo), j) == Nat.add(L.count(todo, j), _) : Nat}
      Or.count_wake(todo, i, j)
    case False{}:
      Equal.sym(Nat, Nat.add(L.count(todo, j), 0n), L.count(todo, j), A.add_zero(L.count(todo, j)))

# A belt that gets an item is awake after it, whether it slept or not.
law woke:
  for +i: Nat
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +nap: Nat
  for +h: Once(i, todo, done, nap)
  Once(i, M.wake(Nat.is_eq(nap, 60n), i, todo), done, 0n)

def moved(+x: Nat, +y: Nat) -> {Nat.add(Nat.add(x, 1n), Nat.add(y, 0n)) == Nat.add(x, Nat.add(y, 1n)) : Nat}:
  A.le_antisym(Nat.add(Nat.add(x, 1n), Nat.add(y, 0n)), Nat.add(x, Nat.add(y, 1n)),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}}, [], [x, y], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [x, y], Unit{}, {==}))

def woke_if(b: Bool, +i: Nat, +todo: +List<Nat>, +done: +List<Nat>, +h: {Nat.add(L.count(todo, i), Nat.add(L.count(done, i), M.ones(b))) == 1n : Nat}) -> Once(i, M.wake(b, i, todo), done, 0n):
  match b:
    case False{}:
      h
    case True{}:
      %Equal.sym(Nat, L.count(M.wake(True{}, i, todo), i), Nat.add(L.count(todo, i), M.ones(Nat.is_eq(i, i))), Or.count_wake(todo, i, i)) : {Nat.add(_, Nat.add(L.count(done, i), 0n)) == 1n : Nat}
      %Equal.sym(Nat, M.ones(Nat.is_eq(i, i)), 1n, self_one(i)) : {Nat.add(Nat.add(L.count(todo, i), _), Nat.add(L.count(done, i), 0n)) == 1n : Nat}
      %Equal.sym(Nat, Nat.add(Nat.add(L.count(todo, i), 1n), Nat.add(L.count(done, i), 0n)), Nat.add(L.count(todo, i), Nat.add(L.count(done, i), 1n)), moved(L.count(todo, i), L.count(done, i))) : {_ == 1n : Nat}
      h

def woke(i, todo, done, nap, h):
  woke_if(Nat.is_eq(nap, 60n), i, todo, done, h)

def still(b: Bool, +i: Nat, +j: Nat, +todo: +List<Nat>, +ne: {Nat.is_eq(i, j) == False{} : Bool}) -> {L.count(M.wake(b, i, todo), j) == L.count(todo, j) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Nat, L.count(M.wake(True{}, i, todo), j), Nat.add(L.count(todo, j), M.ones(Nat.is_eq(i, j))), Or.count_wake(todo, i, j)) : {_ == L.count(todo, j) : Nat}
      %Equal.sym(Bool, Nat.is_eq(i, j), False{}, ne) : {Nat.add(L.count(todo, j), M.ones(_)) == L.count(todo, j) : Nat}
      A.add_zero(L.count(todo, j))

def other_woke(b: Bool, +i: Nat, +j: Nat, +todo: +List<Nat>, +done: +List<Nat>, +nap: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, h: Once(j, todo, done, nap)) -> Once(j, M.wake(b, i, todo), done, nap):
  %Equal.sym(Nat, L.count(M.wake(b, i, todo), j), L.count(todo, j), still(b, i, j, todo, ne)) : {Nat.add(_, Nat.add(L.count(done, j), rests(nap))) == 1n : Nat}
  h

# Waking i doesn't change how often j comes.
# ---- The next tick ----

# The next tick's order is what was done, the other way round.
law again:
  for +i: Nat
  for +done: +List<Nat>
  for +nap: Nat
  for h: Once(i, Nil{}, done, nap)
  Once(i, List.reverse.go(&2, Nat, done, Nil{}), Nil{}, nap)

def again(i, done, nap, h):
  %Equal.sym(Nat, L.count(List.reverse.go(&2, Nat, done, Nil{}), i), Nat.add(L.count(done, i), 0n), Or.count_reverse(done, Nil{}, i)) :
    {Nat.add(_, rests(nap)) == 1n : Nat}
  %Equal.sym(Nat, Nat.add(L.count(done, i), 0n), L.count(done, i), A.add_zero(L.count(done, i))) : {Nat.add(_, rests(nap)) == 1n : Nat}
  h

# ---- How long the list is ----

def len_reverse(xs: +List<Nat>, +ys: +List<Nat>) -> {M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, Con{x, ys})), Nat.add(M.len(r), 1n+M.len(ys)), 1n+Nat.add(M.len(r), M.len(ys)),
        len_reverse(r, Con{x, ys}), A.add_succ(M.len(r), M.len(ys)))

def len_swap_go(t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {M.len(M.swap.go(t, h, acc)) == 1n+Nat.add(M.len(t), M.len(acc)) : Nat}:
  match t:
    case Nil{}:
      A.succ_cong(M.len(List.reverse.go(&2, Nat, acc, Nil{})), M.len(acc),
        Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(M.len(acc), 0n), M.len(acc), len_reverse(acc, Nil{}), A.add_zero(M.len(acc))))
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(M.swap.go(r, x, Con{h, acc})), 1n+Nat.add(M.len(r), 1n+M.len(acc)), 1n+(1n+Nat.add(M.len(r), M.len(acc))),
        len_swap_go(r, x, Con{h, acc}), A.succ_cong(Nat.add(M.len(r), 1n+M.len(acc)), 1n+Nat.add(M.len(r), M.len(acc)), A.add_succ(M.len(r), M.len(acc))))

def len_swap(xs: +List<Nat>) -> {M.len(M.swap(xs)) == M.len(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, M.len(M.swap.go(t, h, Nil{})), 1n+Nat.add(M.len(t), 0n), 1n+M.len(t), len_swap_go(t, h, Nil{}),
        A.succ_cong(Nat.add(M.len(t), 0n), M.len(t), A.add_zero(M.len(t))))

def len_woke(b: Bool, +i: Nat, +xs: +List<Nat>) -> T.Le(M.len(M.wake(b, i, xs)), 1n+M.len(xs)):
  match b:
    case True{}:
      A.le_of_eq(M.len(M.wake(True{}, i, xs)), 1n+M.len(xs), Or.len_wake(xs, i))
    case False{}:
      A.le_succ(M.len(xs))
