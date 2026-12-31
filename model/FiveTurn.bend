import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveFacts.bend as Ff
import ./FiveOrder.bend as Od
import ./FiveSilicaMore.bend as Sm
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# From one tick to the next: the visiting order for any number of blocks, how
# long the list can be, the clock and the beat of the phase conveyor.

# ---- The list of the next tick ----

def back(+xs: +List<Nat>) -> +List<Nat>:
  List.reverse.go(&2, Nat, xs, Nil{})

def count_back(+xs: +List<Nat>, +k: Nat) -> {L.count(back(xs), k) == L.count(xs, k) : Nat}:
  Equal.trans(Nat, L.count(back(xs), k), Nat.add(L.count(xs, k), 0n), L.count(xs, k), Or.count_reverse(xs, Nil{}, k), A.add_zero(L.count(xs, k)))

def one_back(+s: Nat, +x: Nat, +y: Nat, +e: {y == x : Nat}, +h: {Nat.add(s, x) == 1n : Nat}) -> {Nat.add(s, Nat.add(y, 0n)) == 1n : Nat}:
  %Equal.sym(Nat, y, x, e) : {Nat.add(s, Nat.add(_, 0n)) == 1n : Nat}
  %Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x)) : {Nat.add(s, _) == 1n : Nat}
  h

# Who was visited is listed in the next tick.
def ord_back(ps: +List<Od.Place>, +done: +List<Nat>, h: Od.Ord(ps, Nil{}, done)) -> Od.Ord(ps, back(done), Nil{}):
  match ps:
    case Nil{}:
      Unit{}
    case Con{Od.Place{+i, +s}, r}:
      (e, t) = h
      (one_back(s, L.count(done, i), L.count(back(done), i), count_back(done, i), e), ord_back(r, done, t))

# ---- The length of the list ----

def slept(ps: +List<Od.Place>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{Od.Place{i, s}, r}:
      Nat.add(s, slept(r))

# How often the blocks are listed, all together.
def total(ps: +List<Od.Place>, +xs: +List<Nat>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{Od.Place{i, s}, r}:
      Nat.add(L.count(xs, i), total(r, xs))

def size(ps: +List<Od.Place>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{p, r}:
      1n+size(r)

def ones_or(a: Bool, +b: Bool) -> T.Le(M.ones(a || b), Nat.add(M.ones(a), M.ones(b))):
  match a:
    case True{}:
      A.zero_le(M.ones(b))
    case False{}:
      A.le_refl(M.ones(b))

def total_con(ps: +List<Od.Place>, +i: Nat, +xs: +List<Nat>) -> T.Le(Nat.add(M.ones(Od.listed(ps, i)), total(ps, xs)), total(ps, Con{i, xs})):
  match ps:
    case Nil{}:
      {==}
    case Con{Od.Place{+j, s}, +r}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.V{4n}}],
        [M.ones(Nat.is_eq(i, j) || Od.listed(r, i)), L.count(xs, j), total(r, xs), M.ones(Nat.is_eq(i, j)), total(r, Con{i, xs}), M.ones(Od.listed(r, i))],
        (ones_or(Nat.is_eq(i, j), Od.listed(r, i)), (total_con(r, i, xs), Unit{})), {==})

def len_total(xs: +List<Nat>, +ps: +List<Od.Place>, h: Od.Only(ps, xs)) -> T.Le(M.len(xs), total(ps, xs)):
  match xs:
    case Nil{}:
      A.zero_le(total(ps, Nil{}))
    case Con{+i, +r}:
      (+a, t) = h
      A.le_trans(1n+M.len(r), 1n+total(ps, r), total(ps, Con{i, r}), len_total(r, ps, t),
        (%a : T.Le(Nat.add(M.ones(_), total(ps, r)), total(ps, Con{i, r}))
          total_con(ps, i, r)))

def size_of(ps: +List<Od.Place>, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(ps, todo, done)) -> T.Le(Nat.add(slept(ps), total(ps, todo)), size(ps)):
  match ps:
    case Nil{}:
      {==}
    case Con{Od.Place{+i, +s}, +r}:
      (e, t) = h
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.K{1n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{5n}}}, T.K{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}],
        [s, slept(r), L.count(todo, i), total(r, todo), size(r), L.count(done, i)], (A.le_of_eq(Nat.add(s, Nat.add(L.count(todo, i), L.count(done, i))), 1n, e), (size_of(r, todo, done, t), Unit{})), {==})

def fuel_enough(+a: Nat, +n: Nat, +tl: Nat, +h: T.Le(Nat.add(a, tl), 18n), +l: T.Le(n, tl)) -> T.Le(Nat.add(a, Nat.mul(2n, n)), 88n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.K{88n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{18n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{18n}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [a, n, tl], (h, (h, (l, (l, Unit{})))), {==})

# A tick has steps enough for every visit.
def fuel_all(c: Ff.Core, +todo: +List<Nat>, +done: +List<Nat>, +h: Od.Ord(Ff.places(c), todo, done), +o: Od.Only(Ff.places(c), todo)) -> Ff.Fuel(88n, c, todo):
  match c:
    case Ff.Core{+ma, +mr, +mh, +ml, +me, +la, +lr, +lh, +ll, +le, +pa, +pr, +ph, +pl, +pe, +sc, +sj, +si, +sk, +n1, +n2, +u, +v, +ys}:
      fuel_enough(Ff.napping(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), M.len(todo), total(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo), size_of(Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), todo, done, h), len_total(todo, Ff.places(Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}), o))

# ---- Known blocks ----

def only_named(xs: +List<Nat>, c: Ff.Core, h: Od.Only(Ff.names(), xs)) -> Od.Only(Ff.places(c), xs):
  match xs c:
    case Nil{} d:
      Unit{}
    case Con{+i, r} Ff.Core{+ma, +mr, +mh, +ml, +me, +la, +lr, +lh, +ll, +le, +pa, +pr, +ph, +pl, +pe, +sc, +sj, +si, +sk, +n1, +n2, +u, +v, +ys}:
      (a, t) = h
      (a, only_named(r, Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}, t))

# ---- The clock ----

# The ticks until smelters offer again, after the tick with number c.
def phi_of(+c: Nat) -> Nat:
  Nat.sub(4n, B.rem5(c))

def Ticks(+c: Nat, +warm: Bool) -> Data:
  M.Both({B.fire_of(B.tick_of(B.later(c), warm)) == Sm.fire_next(phi_of(c)) : Bool}, M.Both({Sm.phi_next(phi_of(c)) == phi_of(B.later(c)) : Nat}, T.Le(B.later(c), 19n)))

def clock_on(c: Nat, +warm: Bool, +h: T.Le(c, 19n)) -> Ticks(c, warm):
  match c:
    case 0n:
      ({==}, ({==}, {==}))
    case 1n:
      ({==}, ({==}, {==}))
    case 2n:
      ({==}, ({==}, {==}))
    case 3n:
      ({==}, ({==}, {==}))
    case 4n:
      ({==}, ({==}, {==}))
    case 5n:
      ({==}, ({==}, {==}))
    case 6n:
      ({==}, ({==}, {==}))
    case 7n:
      ({==}, ({==}, {==}))
    case 8n:
      ({==}, ({==}, {==}))
    case 9n:
      ({==}, ({==}, {==}))
    case 10n:
      ({==}, ({==}, {==}))
    case 11n:
      ({==}, ({==}, {==}))
    case 12n:
      ({==}, ({==}, {==}))
    case 13n:
      ({==}, ({==}, {==}))
    case 14n:
      ({==}, ({==}, {==}))
    case 15n:
      ({==}, ({==}, {==}))
    case 16n:
      ({==}, ({==}, {==}))
    case 17n:
      ({==}, ({==}, {==}))
    case 18n:
      ({==}, ({==}, {==}))
    case 19n:
      ({==}, ({==}, {==}))
    case 20n+m:
      Empty.absurd(Ticks(20n+m, warm), A.false_true(h))
