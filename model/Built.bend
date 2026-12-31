import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Calm.bend as C
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Repeat.bend as Rep

# Two orders that Law.shuffled calls the same blocks in another order give the
# same sum for every weight a block may have (sum_same), and what holds for
# every entry of the one holds for every entry of the other (all_same). The
# invariants of the prints ask no more of the order of the updates than that.

def sum(~f: Nat -> Nat, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(f(x), sum(~f, r))

# The same sum, block by block: how often block k occurs, times its weight.
def by_block(~f: Nat -> Nat, n: Nat, +xs: +List<Nat>) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+(+k):
      Nat.add(Nat.mul(L.count(xs, k), f(k)), by_block(~f, k, xs))

def less(+x: Nat, +k: Nat, d: {Nat.is_eq(x, k) == False{} : Bool}, lt: I.covers(1n+x, 1n+k)) -> I.covers(1n+x, k):
  match x k:
    case 0n 0n:
      Empty.absurd(I.covers(1n, 0n), M.clash(Equal.sym(Bool, True{}, False{}, d)))
    case 0n 1n+q:
      Unit{}
    case 1n+p 0n:
      lt
    case 1n+(+p) 1n+(+q):
      less(p, q, d, lt)

def lower(k: Nat, +x: Nat, h: I.covers(1n+k, x)) -> I.covers(k, x):
  match k x:
    case 0n _:
      Unit{}
    case 1n+p 0n:
      h
    case 1n+p 1n+(+q):
      lower(p, q, h)

# A block that isn't below n doesn't count.
def by_high(~f: Nat -> Nat, n: Nat, +x: Nat, +r: +List<Nat>, +h: I.covers(n, x)) -> {by_block(~f, n, x <> r) == by_block(~f, n, r) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+(+k):
      %Equal.sym(Bool, Nat.is_eq(x, k), False{}, C.not_same(x, k, h)) :
        {Nat.add(Nat.mul(Nat.add(M.ones(_), L.count(r, k)), f(k)), by_block(~f, k, x <> r)) == Nat.add(Nat.mul(L.count(r, k), f(k)), by_block(~f, k, r)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(L.count(r, k), f(k)), z), by_block(~f, k, x <> r), by_block(~f, k, r), by_high(~f, k, x, r, lower(k, x, h)))

def by_at(~f: Nat -> Nat, same: Bool, +k: Nat, +x: Nat, +r: +List<Nat>, +e: {Nat.is_eq(x, k) == same : Bool}, +h: I.covers(1n+x, 1n+k),
  rest: I.covers(1n+x, k) -> {by_block(~f, k, x <> r) == Nat.add(f(x), by_block(~f, k, r)) : Nat}) ->
    {Nat.add(Nat.mul(Nat.add(M.ones(same), L.count(r, k)), f(k)), by_block(~f, k, x <> r)) == Nat.add(f(x), Nat.add(Nat.mul(L.count(r, k), f(k)), by_block(~f, k, r))) : Nat}:
  match same:
    case True{}:
      +i = {A.eq_of_is_eq(x, k, e) : {x == k : Nat}}
      %Equal.sym(Nat, by_block(~f, k, x <> r), by_block(~f, k, r), by_high(~f, k, x, r, (%i : I.covers(_, x); Rep.le_refl(x)))) :
        {Nat.add(Nat.mul(Nat.add(1n, L.count(r, k)), f(k)), _) == Nat.add(f(x), Nat.add(Nat.mul(L.count(r, k), f(k)), by_block(~f, k, r))) : Nat}
      %Equal.sym(Nat, x, k, i) : {Nat.add(Nat.add(f(k), Nat.mul(L.count(r, k), f(k))), by_block(~f, k, r)) == Nat.add(f(_), Nat.add(Nat.mul(L.count(r, k), f(k)), by_block(~f, k, r))) : Nat}
      A.add_assoc(f(k), Nat.mul(L.count(r, k), f(k)), by_block(~f, k, r))
    case False{}:
      Equal.trans(Nat, Nat.add(Nat.mul(L.count(r, k), f(k)), by_block(~f, k, x <> r)), Nat.add(Nat.mul(L.count(r, k), f(k)), Nat.add(f(x), by_block(~f, k, r))),
        Nat.add(f(x), Nat.add(Nat.mul(L.count(r, k), f(k)), by_block(~f, k, r))),
        Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(L.count(r, k), f(k)), z), by_block(~f, k, x <> r), Nat.add(f(x), by_block(~f, k, r)), rest(less(x, k, e, h))),
        A.add_left_comm(Nat.mul(L.count(r, k), f(k)), f(x), by_block(~f, k, r)))

def by_cons(~f: Nat -> Nat, n: Nat, +x: Nat, +r: +List<Nat>, +h: I.covers(1n+x, n)) -> {by_block(~f, n, x <> r) == Nat.add(f(x), by_block(~f, n, r)) : Nat}:
  match n:
    case 0n:
      Empty.absurd({0n == Nat.add(f(x), 0n) : Nat}, h)
    case 1n+(+k):
      by_at(~f, Nat.is_eq(x, k), k, x, r, {==}, h, y => by_cons(~f, k, x, r, y))

def by_none(~f: Nat -> Nat, n: Nat) -> {by_block(~f, n, Nil{}) == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+(+k):
      by_none(~f, k)

def sum_blocks(~f: Nat -> Nat, xs: +List<Nat>, +n: Nat, l: M.Listed(n, xs)) -> {sum(~f, xs) == by_block(~f, n, xs) : Nat}:
  match xs:
    case Nil{}:
      Equal.sym(Nat, by_block(~f, n, Nil{}), 0n, by_none(~f, n))
    case Con{+x, +r}:
      (+lt, more) = l
      Equal.trans(Nat, Nat.add(f(x), sum(~f, r)), Nat.add(f(x), by_block(~f, n, r)), by_block(~f, n, x <> r),
        Equal.cong(Nat, Nat, z => Nat.add(f(x), z), sum(~f, r), by_block(~f, n, r), sum_blocks(~f, r, n, more)),
        Equal.sym(Nat, by_block(~f, n, x <> r), Nat.add(f(x), by_block(~f, n, r)), by_cons(~f, n, x, r, lt)))

# ---- Every block is as often in both ----

def as_often(a: Nat, b: Nat, +xs: +List<Nat>, +ys: +List<Nat>, +j: Nat, +ea: {L.count(xs, j) == a : Nat}, +eb: {L.count(ys, j) == b : Nat},
  +w: M.Yes(L.within(xs, xs, ys)), +v: M.Yes(L.within(ys, ys, xs))) -> {L.count(xs, j) == L.count(ys, j) : Nat}:
  match a b:
    case 0n 0n:
      Equal.trans(Nat, L.count(xs, j), 0n, L.count(ys, j), ea, Equal.sym(Nat, L.count(ys, j), 0n, eb))
    case 1n+p _:
      C.alike(xs, xs, ys, j, w, (%Equal.sym(Nat, L.count(xs, j), 1n+p, ea) : I.covers(1n, _); Unit{}))
    case 0n 1n+q:
      Equal.sym(Nat, L.count(ys, j), L.count(xs, j), C.alike(ys, ys, xs, j, v, (%Equal.sym(Nat, L.count(ys, j), 1n+q, eb) : I.covers(1n, _); Unit{})))

def count_same(+xs: +List<Nat>, +ys: +List<Nat>, +j: Nat, +s: M.Yes(L.shuffled(xs, ys))) -> {L.count(xs, j) == L.count(ys, j) : Nat}:
  as_often(L.count(xs, j), L.count(ys, j), xs, ys, j, {==}, {==}, M.left(L.within(xs, xs, ys), L.within(ys, ys, xs), s), M.right(L.within(xs, xs, ys), L.within(ys, ys, xs), s))

def blocks_same(~f: Nat -> Nat, n: Nat, +xs: +List<Nat>, +ys: +List<Nat>, +s: M.Yes(L.shuffled(xs, ys))) -> {by_block(~f, n, xs) == by_block(~f, n, ys) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+(+k):
      %count_same(xs, ys, k, s) : {Nat.add(Nat.mul(L.count(xs, k), f(k)), by_block(~f, k, xs)) == Nat.add(Nat.mul(_, f(k)), by_block(~f, k, ys)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(L.count(xs, k), f(k)), z), by_block(~f, k, xs), by_block(~f, k, ys), blocks_same(~f, k, xs, ys, s))

def listed_same(+xs: +List<Nat>, +ys: +List<Nat>, +n: Nat, +s: M.Yes(L.shuffled(xs, ys)), +l: M.Listed(n, ys)) -> M.Listed(n, xs):
  C.in_listed(xs, xs, ys, n, C.in_self(xs), M.left(L.within(xs, xs, ys), L.within(ys, ys, xs), s), l)

# ys: the order of the file. xs: any order the blocks may have been built in.
def sum_same(~f: Nat -> Nat, +xs: +List<Nat>, +ys: +List<Nat>, +n: Nat, +s: M.Yes(L.shuffled(xs, ys)), +l: M.Listed(n, ys)) ->
    {sum(~f, xs) == sum(~f, ys) : Nat}:
  Equal.trans(Nat, sum(~f, xs), by_block(~f, n, xs), sum(~f, ys), sum_blocks(~f, xs, n, listed_same(xs, ys, n, s, l)),
    Equal.trans(Nat, by_block(~f, n, xs), by_block(~f, n, ys), sum(~f, ys), blocks_same(~f, n, xs, ys, s), Equal.sym(Nat, sum(~f, ys), by_block(~f, n, ys), sum_blocks(~f, ys, n, l))))

def len_sum(xs: +List<Nat>) -> {M.len(xs) == sum(~(k => 1n), xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, z => 1n+z, M.len(r), sum(~(k => 1n), r), len_sum(r))

def len_same(+xs: +List<Nat>, +ys: +List<Nat>, +n: Nat, +s: M.Yes(L.shuffled(xs, ys)), +l: M.Listed(n, ys)) -> {M.len(xs) == M.len(ys) : Nat}:
  Equal.trans(Nat, M.len(xs), sum(~(k => 1n), xs), M.len(ys), len_sum(xs),
    Equal.trans(Nat, sum(~(k => 1n), xs), sum(~(k => 1n), ys), M.len(ys), sum_same(~(k => 1n), xs, ys, n, s, l), Equal.sym(Nat, M.len(ys), sum(~(k => 1n), ys), len_sum(ys))))

# ---- What holds for each block ----

def good_at(~Good: Nat -> Bool, same: Bool, +x: Nat, +j: Nat, -c: Nat, e: {Nat.is_eq(x, j) == same : Bool}, g: M.Yes(Good(x)), o: I.covers(1n, Nat.add(M.ones(same), c)),
  more: I.covers(1n, c) -> M.Yes(Good(j))) -> M.Yes(Good(j)):
  match same:
    case True{}:
      %A.eq_of_is_eq(x, j, e) : M.Yes(Good(_))
      g
    case False{}:
      more(o)

def good_in(~Good: Nat -> Bool, ys: +List<Nat>, +j: Nat, a: Or.All(~Good, ys), o: I.covers(1n, L.count(ys, j))) -> M.Yes(Good(j)):
  match ys:
    case Nil{}:
      Empty.absurd(M.Yes(Good(j)), o)
    case Con{+x, +r}:
      (g, more) = a
      good_at(~Good, Nat.is_eq(x, j), x, j, L.count(r, j), {==}, g, o, y => good_in(~Good, r, j, more, y))

def all_in(~Good: Nat -> Bool, xs: +List<Nat>, +all: +List<Nat>, +ys: +List<Nat>, o: C.In(xs, all), +w: M.Yes(L.within(xs, all, ys)), +a: Or.All(~Good, ys)) -> Or.All(~Good, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +rest}:
      (i, more) = o
      (good_in(~Good, ys, x, a, (%A.eq_of_is_eq(L.count(all, x), L.count(ys, x), M.left(Nat.is_eq(L.count(all, x), L.count(ys, x)), L.within(rest, all, ys), w)) : I.covers(1n, _); i)),
        all_in(~Good, rest, all, ys, more, M.right(Nat.is_eq(L.count(all, x), L.count(ys, x)), L.within(rest, all, ys), w), a))

def all_same(~Good: Nat -> Bool, +xs: +List<Nat>, +ys: +List<Nat>, +s: M.Yes(L.shuffled(xs, ys)), +a: Or.All(~Good, ys)) ->
    Or.All(~Good, xs):
  all_in(~Good, xs, xs, ys, C.in_self(xs), M.left(L.within(xs, xs, ys), L.within(ys, ys, xs), s), a)
