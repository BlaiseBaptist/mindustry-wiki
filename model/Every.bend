import Base
import ../Objective.bend as O
import ./Arith.bend as A
import ./Finite.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T
import ./Cycle.bend as C
import ../Inventory.bend as I
import ./Blocks.bend as B
import ./Law.bend as L

# Exact search over all designs of a finite class, for all blocks and the
# score of LAWS.bend.
#
# search: the best (design, copies) of a list, given a decision for one.
# designs: the list of every legal design of a class; in_designs proves it
# complete. best puts the two together for any Works that implies Blocks.legal.
# any_rates: for Law.works and a request of at most 15 silicon a second, a
# finite table of rates is enough. nothing_beats: what is left for the claim on all designs.

# ---- Lists without repeats are short ----

# x stands at place k of us.
def At(A: Data, us: +List<A>, k: Nat, x: A) -> Data:
  match us:
    case Nil{}:
      {False{} == True{} : Bool}
    case Con{h, t}:
      match k:
        case 0n:
          {h == x : A}
        case 1n+j:
          At(A, t, j, x)

def next_place(-A: Data, -h: A, -t: +List<A>, -x: A, s: &k:Nat -> At(A, t, k, x)) -> &k:Nat -> At(A, h <> t, k, x):
  (k, e) = s
  (1n+k, e)

def place_of(-A: Data, -x: A, us: +List<A>, m: F.In(A, x, us)) -> &k:Nat -> At(A, us, k, x):
  match us:
    case Nil{}:
      match m:
    case Con{h, t}:
      match m:
        case Inl{e}:
          (0n, e)
        case Inr{r}:
          next_place(A, h, t, x, place_of(A, x, t, r))

def cut(-A: Data, us: +List<A>, k: Nat) -> +List<A>:
  match us:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      match k:
        case 0n:
          t
        case 1n+j:
          h <> cut(A, t, j)

def cut_length(-A: Data, us: +List<A>, k: Nat, -x: A, e: At(A, us, k, x)) ->
    {List.length(&2, A, us) == 1n+List.length(&2, A, cut(A, us, k)) : Nat}:
  match us:
    case Nil{}:
      Empty.absurd({0n == 1n+0n : Nat}, M.clash(e))
    case Con{h, t}:
      match k:
        case 0n:
          {==}
        case 1n+j:
          A.succ_cong(List.length(&2, A, t), 1n+List.length(&2, A, cut(A, t, j)), cut_length(A, t, j, x, e))

def cut_in(-A: Data, us: +List<A>, k: Nat, -x: A, -y: A, e: At(A, us, k, x), ne: {x == y : A} -> Empty,
  m: F.In(A, y, us)) -> F.In(A, y, cut(A, us, k)):
  match us:
    case Nil{}:
      match m:
    case Con{h, t}:
      match k:
        case 0n:
          match m:
            case Inl{same}:
              Empty.absurd(F.In(A, y, t), ne(Equal.trans(A, x, h, y, Equal.sym(A, h, x, e), same)))
            case Inr{r}:
              r
        case 1n+j:
          match m:
            case Inl{same}:
              Inl{same}
            case Inr{r}:
              Inr{cut_in(A, t, j, x, y, e, ne, r)}

# x is none of xs.
def Off(A: Data, x: A, xs: +List<A>) -> Type:
  match xs:
    case Nil{}:
      Unit
    case Con{h, t}:
      ({x == h : A} -> Empty) & Off(A, x, t)

def Distinct(A: Data, xs: +List<A>) -> Type:
  match xs:
    case Nil{}:
      Unit
    case Con{h, t}:
      Off(A, h, t) & Distinct(A, t)

def cut_all(-A: Data, xs: +List<A>, +us: +List<A>, +k: Nat, -x: A, +e: At(A, us, k, x), off: Off(A, x, xs),
  all: F.All(A, us, xs)) -> F.All(A, cut(A, us, k), xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{h, t}:
      (ne, more) = off
      (m, rest) = all
      (cut_in(A, us, k, x, h, e, ne, m), cut_all(A, t, us, k, x, e, more, rest))

def short_at(-A: Data, h: A, t: +List<A>, +us: +List<A>, off: Off(A, h, t), rest: F.All(A, us, t), +k: Nat,
  +e: At(A, us, k, h),
  more: F.All(A, cut(A, us, k), t) -> M.Yes(Nat.is_le(List.length(&2, A, t), List.length(&2, A, cut(A, us, k))))) ->
    M.Yes(Nat.is_le(1n+List.length(&2, A, t), List.length(&2, A, us))):
  %Equal.sym(Nat, List.length(&2, A, us), 1n+List.length(&2, A, cut(A, us, k)), cut_length(A, us, k, h, e)) :
    M.Yes(Nat.is_le(1n+List.length(&2, A, t), _))
  more(cut_all(A, t, us, k, h, e, off, rest))

def short_step(-A: Data, h: A, t: +List<A>, +us: +List<A>, off: Off(A, h, t), rest: F.All(A, us, t),
  s: &k:Nat -> At(A, us, k, h),
  more: @k:Nat -> F.All(A, cut(A, us, k), t) -> M.Yes(Nat.is_le(List.length(&2, A, t), List.length(&2, A, cut(A, us, k))))) ->
    M.Yes(Nat.is_le(1n+List.length(&2, A, t), List.length(&2, A, us))):
  (+k, e) = s
  short_at(A, h, t, us, off, rest, k, e, more(k))

# The pigeonhole: a list without repeats over us is no longer than us.
def short(-A: Data, xs: +List<A>, +us: +List<A>, all: F.All(A, us, xs), sep: Distinct(A, xs)) ->
    M.Yes(Nat.is_le(List.length(&2, A, xs), List.length(&2, A, us))):
  match xs:
    case Nil{}:
      A.zero_le(List.length(&2, A, us))
    case Con{h, +t}:
      (m, rest) = all
      (off, more) = sep
      short_step(A, h, t, us, off, rest, place_of(A, h, us, m), k => a => short(A, t, cut(A, us, k), a, more))

# ---- More about the lists of Finite ----

def length_map(~Q: Data, ~X: Data, ~Y: Data, ~f: Q -> X -> Y, -q: Q, xs: +List<X>) ->
    {List.length(&2, Y, F.map(~Q, ~X, ~Y, ~f, q, xs)) == List.length(&2, X, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{h, t}:
      A.succ_cong(List.length(&2, Y, F.map(~Q, ~X, ~Y, ~f, q, t)), List.length(&2, X, t),
        length_map(~Q, ~X, ~Y, ~f, q, t))

def in_count_step(-k: Nat, +start: Nat, +y: Nat, o: M.Yes(Nat.is_lt(start, y)) | ({start == y : Nat} | M.Yes(Nat.is_lt(y, start))),
  lo: M.Yes(Nat.is_le(start, y)), more: M.Yes(Nat.is_le(1n+start, y)) -> F.In(Nat, y, F.count(k, 1n+start))) ->
    F.In(Nat, y, start <> F.count(k, 1n+start)):
  match o:
    case Inl{lt}:
      Inr{more(A.succ_le_of_lt(start, y, lt))}
    case Inr{Inl{e}}:
      Inl{e}
    case Inr{Inr{gt}}:
      Empty.absurd(F.In(Nat, y, start <> F.count(k, 1n+start)), A.lt_not_le(y, start, gt, lo))

# The numbers from start up to start + n.
def in_count(n: Nat, +start: Nat, +y: Nat, lo: M.Yes(Nat.is_le(start, y)), hi: M.Yes(Nat.is_lt(y, Nat.add(n, start)))) ->
    F.In(Nat, y, F.count(n, start)):
  match n:
    case 0n:
      A.lt_not_le(y, start, hi, lo)
    case 1n++k:
      in_count_step(k, start, y, A.trichotomy(start, y), lo,
        l => in_count(k, 1n+start, y, l,
          %Equal.sym(Nat, Nat.add(k, 1n+start), 1n+Nat.add(k, start), A.add_succ(k, start)) : M.Yes(Nat.is_lt(y, _)); hi))

# The members of xs that pass f.
def sift.put(-X: Data, keep: Bool, x: X, rest: +List<X>) -> +List<X>:
  match keep:
    case True{}:
      x <> rest
    case False{}:
      rest

def sift(~Q: Data, ~X: Data, ~f: Q -> X -> Bool, +q: Q, xs: +List<X>) -> +List<X>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+h, t}:
      sift.put(X, f(q, h), h, sift(~Q, ~X, ~f, q, t))

def in_put(-X: Data, -y: X, keep: Bool, -h: X, -t: +List<X>, -s: +List<X>, yes: {h == y : X} -> M.Yes(keep),
  more: F.In(X, y, t) -> F.In(X, y, s), m: F.In(X, y, h <> t)) -> F.In(X, y, sift.put(X, keep, h, s)):
  match keep:
    case True{}:
      match m:
        case Inl{e}:
          Inl{e}
        case Inr{r}:
          Inr{more(r)}
    case False{}:
      match m:
        case Inl{e}:
          Empty.absurd(F.In(X, y, s), M.clash(yes(e)))
        case Inr{r}:
          more(r)

def in_sift(~Q: Data, ~X: Data, ~f: Q -> X -> Bool, +q: Q, -x: X, xs: +List<X>, +yes: M.Yes(f(q, x)),
  m: F.In(X, x, xs)) -> F.In(X, x, sift(~Q, ~X, ~f, q, xs)):
  match xs:
    case Nil{}:
      match m:
    case Con{+h, t}:
      in_put(X, x, f(q, h), h, t, sift(~Q, ~X, ~f, q, t),
        e => %Equal.sym(X, h, x, e) : M.Yes(f(q, _)); yes, r => in_sift(~Q, ~X, ~f, q, x, t, yes, r), m)

# Every part of xs from some place on passes ok.
def Tails(X: Data, ok: +List<X> -> Bool, xs: +List<X>) -> Type:
  match xs:
    case Nil{}:
      Unit
    case Con{h, t}:
      M.Yes(ok(h <> t)) & Tails(X, ok, t)

def told(~X: Data, ~ok: +List<X> -> Bool, u: Unit, xs: +List<X>) -> Bool:
  ok(xs)

# Finite.lists, but a list is dropped as soon as one of its tails fails ok.
def packs(~X: Data, ~ok: +List<X> -> Bool, n: Nat, +us: +List<X>) -> +List<+List<X>>:
  match n:
    case 0n:
      [Nil{}]
    case 1n+k:
      Nil{} <> sift(~Unit, ~(+List<X>), ~told(~X, ~ok), Unit{},
        F.map(~Unit, ~F.Both(X, +List<X>), ~(+List<X>), ~F.cons(~X), Unit{},
          F.pairs(X, +List<X>, us, packs(~X, ~ok, k, us))))

def in_packs(~X: Data, ~ok: +List<X> -> Bool, xs: +List<X>, n: Nat, +us: +List<X>, w: F.Within(X, xs, n, us),
  g: Tails(X, ok, xs)) -> F.In(+List<X>, xs, packs(~X, ~ok, n, us)):
  match xs:
    case Nil{}:
      match n:
        case 0n:
          Inl{{==}}
        case 1n+k:
          Inl{{==}}
    case Con{h, t}:
      match n:
        case 0n:
          match w:
        case 1n++k:
          (m, rest) = w
          (yes, more) = g
          Inr{in_sift(~Unit, ~(+List<X>), ~told(~X, ~ok), Unit{}, h <> t,
            F.map(~Unit, ~F.Both(X, +List<X>), ~(+List<X>), ~F.cons(~X), Unit{},
              F.pairs(X, +List<X>, us, packs(~X, ~ok, k, us))), yes,
            F.in_map(~Unit, ~F.Both(X, +List<X>), ~(+List<X>), ~F.cons(~X), Unit{}, (h, t),
              F.pairs(X, +List<X>, us, packs(~X, ~ok, k, us)),
              F.in_pairs(X, +List<X>, h, t, us, packs(~X, ~ok, k, us), m, in_packs(~X, ~ok, t, k, us, rest, more))))}

# ---- The score of n copies of a design ----

def side_product(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{left, bottom, right, top}:
      Nat.mul(Nat.sub(right, left), Nat.sub(top, bottom))

# The tiles of the tight box, whatever the header says.
def area(d: B.Design) -> Nat:
  side_product(B.bounds(B.tiles_of(d)))

def items(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, rest}:
      Nat.add(B.cost(B.block_of(t)), items(rest))

def cost(d: B.Design) -> Nat:
  items(B.tiles_of(d))

# n copies of d are no worse than m copies of e: the smaller of
# area * copies * 1.2^(copies - 1), then fewer copies, then the lower total cost.
def no_worse(+d: B.Design, +n: Nat, +e: B.Design, +m: Nat) -> Type:
  O.no_worse(area(d), n, Nat.mul(n, cost(d)), area(e), m, Nat.mul(m, cost(e)))

def nw_trans(+d: B.Design, +n: Nat, +e: B.Design, +m: Nat, +f: B.Design, +k: Nat, x: no_worse(d, n, e, m),
  y: no_worse(e, m, f, k)) -> no_worse(d, n, f, k):
  O.trans(area(d), n, Nat.mul(n, cost(d)), area(e), m, Nat.mul(m, cost(e)), area(f), k, Nat.mul(k, cost(f)), x, y)

def nw_refl(+d: B.Design, +n: Nat) -> no_worse(d, n, d, n):
  O.refl(area(d), n, Nat.mul(n, cost(d)))

def nw_total(+d: B.Design, +n: Nat, +e: B.Design, +m: Nat) -> no_worse(d, n, e, m) | no_worse(e, m, d, n):
  O.total(area(d), n, Nat.mul(n, cost(d)), area(e), m, Nat.mul(m, cost(e)))

def one_more(-a: Nat, -n: Nat, -c: Nat, -d: Nat, b: O.better(a, n, c, a, 1n+n, d)) -> O.no_worse(a, n, c, a, 1n+n, d):
  (x, y) = b
  x

# The score grows with the copies.
def more_copies(j: Nat, +d: B.Design, +n: Nat) -> no_worse(d, n, d, Nat.add(j, n)):
  match j:
    case 0n:
      nw_refl(d, n)
    case 1n++i:
      nw_trans(d, n, d, Nat.add(i, n), d, 1n+Nat.add(i, n), more_copies(i, d, n),
        one_more(area(d), Nat.add(i, n), Nat.mul(Nat.add(i, n), cost(d)), Nat.mul(1n+Nat.add(i, n), cost(d)),
          O.extra_copy(area(d), Nat.add(i, n), Nat.mul(Nat.add(i, n), cost(d)), Nat.mul(1n+Nat.add(i, n), cost(d)))))

# ---- The search ----
# R is the request with whatever else is fixed, W the property asked for, ok a
# test that the class makes of a design, cap a number of copies past which W
# fails for a design that passes ok (`capped` proves it). A design is asked for
# 1, 2, .. copies, and only while the best so far doesn't beat it.

def Pos(n: Nat) -> Data:
  M.Yes(Nat.is_lt(0n, n))

# (d, n) is no worse than whatever works among xs.
def Beats(R: Data, W: R -> B.Design -> Nat -> Type, ok: R -> B.Design -> Bool, +r: R, xs: +List<B.Design>,
  +d: B.Design, +n: Nat) -> Type:
  @e:B.Design -> @m:Nat -> F.In(B.Design, e, xs) -> M.Yes(ok(r, e)) -> Pos(m) -> W(r, e, m) -> no_worse(d, n, e, m)

def None_works(R: Data, W: R -> B.Design -> Nat -> Type, ok: R -> B.Design -> Bool, +r: R, xs: +List<B.Design>) -> Type:
  @e:B.Design -> @m:Nat -> F.In(B.Design, e, xs) -> M.Yes(ok(r, e)) -> Pos(m) -> W(r, e, m) -> Empty

# What search returns: the best of xs, or that none works.
def Best(R: Data, W: R -> B.Design -> Nat -> Type, ok: R -> B.Design -> Bool, +r: R, +xs: +List<B.Design>) -> Type:
  (&d:B.Design -> &n:Nat -> F.In(B.Design, d, xs) & M.Yes(ok(r, d)) & Pos(n) & W(r, d, n) & Beats(R, W, ok, r, xs, d, n)) |
    None_works(R, W, ok, r, xs)

# The numbers of copies of h from m on, written j + m.
def Lost(R: Data, W: R -> B.Design -> Nat -> Type, +r: R, +h: B.Design, +m: Nat, +d: B.Design, +n: Nat) -> Type:
  @j:Nat -> W(r, h, Nat.add(j, m)) -> no_worse(d, n, h, Nat.add(j, m))

def Fails(R: Data, W: R -> B.Design -> Nat -> Type, +r: R, +h: B.Design, +m: Nat) -> Type:
  @j:Nat -> W(r, h, Nat.add(j, m)) -> Empty

# The first k copies of h that work, given that fewer than m don't.
def Wins(R: Data, W: R -> B.Design -> Nat -> Type, +r: R, +h: B.Design, +m: Nat) -> Type:
  &k:Nat -> Pos(k) & W(r, h, k) & Lost(R, W, r, h, m, h, k)

def past_first(-R: Data, -W: R -> B.Design -> Nat -> Type, -r: R, +h: B.Design, +m: Nat, -T: Nat -> Type,
  no: W(r, h, m) -> T(m), more: @j:Nat -> W(r, h, Nat.add(j, 1n+m)) -> T(Nat.add(j, 1n+m)), j: Nat,
  w: W(r, h, Nat.add(j, m))) -> T(Nat.add(j, m)):
  match j:
    case 0n:
      no(w)
    case 1n++i:
      %A.add_succ(i, m) : T(_)
      more(i, %Equal.sym(Nat, Nat.add(i, 1n+m), 1n+Nat.add(i, m), A.add_succ(i, m)) : W(r, h, _); w)

def first_wins(-R: Data, -W: R -> B.Design -> Nat -> Type, -r: R, +h: B.Design, +m: Nat, pos: Pos(m), w: W(r, h, m)) ->
    Wins(R, W, r, h, m):
  (m, pos, w, j => v => more_copies(j, h, m))

def later_wins(-R: Data, -W: R -> B.Design -> Nat -> Type, -r: R, +h: B.Design, +m: Nat, no: W(r, h, m) -> Empty,
  rest: Wins(R, W, r, h, 1n+m) | Fails(R, W, r, h, 1n+m)) -> Wins(R, W, r, h, m) | Fails(R, W, r, h, m):
  match rest:
    case Inl{win}:
      (+k, pos, w, lost) = win
      Inl{(k, pos, w, j => v => past_first(R, W, r, h, m, x => no_worse(h, k, h, x),
        u => Empty.absurd(no_worse(h, k, h, m), no(u)), lost, j, v))}
    case Inr{fails}:
      Inr{j => v => past_first(R, W, r, h, m, x => Empty, no, fails, j, v)}

def alone_step(-R: Data, -W: R -> B.Design -> Nat -> Type, -r: R, +h: B.Design, +m: Nat, pos: Pos(m),
  test: W(r, h, m) | (W(r, h, m) -> Empty), more: Unit -> Wins(R, W, r, h, 1n+m) | Fails(R, W, r, h, 1n+m)) ->
    Wins(R, W, r, h, m) | Fails(R, W, r, h, m):
  match test:
    case Inl{w}:
      Inl{first_wins(R, W, r, h, m, pos, w)}
    case Inr{no}:
      later_wins(R, W, r, h, m, no, more(Unit{}))

def past_cap(+c: Nat, +m: Nat, +j: Nat, gone: {m == 1n+c : Nat}, in: M.Yes(Nat.is_le(Nat.add(j, m), c))) -> Empty:
  A.lt_not_le(c, m, %Equal.sym(Nat, m, 1n+c, gone) : M.Yes(Nat.is_lt(c, _)); A.lt_succ(c),
    A.le_trans(m, Nat.add(j, m), c, A.le_add_l(j, m), in))

def next_fuel(+f: Nat, +m: Nat, -c: Nat, e: {1n+Nat.add(f, m) == c : Nat}) -> {Nat.add(f, 1n+m) == c : Nat}:
  Equal.trans(Nat, Nat.add(f, 1n+m), 1n+Nat.add(f, m), c, A.add_succ(f, m), e)

# The fewest copies of h that work, from m on.
def alone(~R: Data, ~W: R -> B.Design -> Nat -> Type, ~ok: R -> B.Design -> Bool, ~cap: R -> B.Design -> Nat,
  ~decide: @r:R -> @d:B.Design -> @n:Nat -> W(r, d, n) | (W(r, d, n) -> Empty),
  ~capped: @r:R -> @d:B.Design -> @n:Nat -> M.Yes(ok(r, d)) -> W(r, d, n) -> M.Yes(Nat.is_le(n, cap(r, d))),
  fuel: Nat, +m: Nat, +r: R, +h: B.Design, +yes: M.Yes(ok(r, h)), +e: {Nat.add(fuel, m) == 1n+cap(r, h) : Nat},
  +pos: Pos(m)) -> Wins(R, W, r, h, m) | Fails(R, W, r, h, m):
  match fuel:
    case 0n:
      Inr{+j => w => past_cap(cap(r, h), m, j, e, capped(r, h, Nat.add(j, m), yes, w))}
    case 1n++f:
      alone_step(R, W, r, h, m, pos, decide(r, h, m),
        u => alone(~R, ~W, ~ok, ~cap, ~decide, ~capped, f, 1n+m, r, h, yes, next_fuel(f, m, 1n+cap(r, h), e), {==}))

# As Wins, and no worse than the best so far.
def Takes(R: Data, W: R -> B.Design -> Nat -> Type, +r: R, +h: B.Design, +m: Nat, +d: B.Design, +n: Nat) -> Type:
  &k:Nat -> Pos(k) & W(r, h, k) & no_worse(h, k, d, n) & Lost(R, W, r, h, m, h, k)

def keeps(-R: Data, -W: R -> B.Design -> Nat -> Type, -r: R, +h: B.Design, +m: Nat, +d: B.Design, +n: Nat,
  k: no_worse(d, n, h, m)) -> Lost(R, W, r, h, m, d, n):
  +j => w => nw_trans(d, n, h, m, h, Nat.add(j, m), k, more_copies(j, h, m))

def later_takes(-R: Data, -W: R -> B.Design -> Nat -> Type, -r: R, +h: B.Design, +m: Nat, +d: B.Design, +n: Nat,
  no: W(r, h, m) -> Empty, rest: Takes(R, W, r, h, 1n+m, d, n) | Lost(R, W, r, h, 1n+m, d, n)) ->
    Takes(R, W, r, h, m, d, n) | Lost(R, W, r, h, m, d, n):
  match rest:
    case Inl{win}:
      (+k, pos, w, le, lost) = win
      Inl{(k, pos, w, le, j => v => past_first(R, W, r, h, m, x => no_worse(h, k, h, x),
        u => Empty.absurd(no_worse(h, k, h, m), no(u)), lost, j, v))}
    case Inr{lost}:
      Inr{j => v => past_first(R, W, r, h, m, x => no_worse(d, n, h, x),
        u => Empty.absurd(no_worse(d, n, h, m), no(u)), lost, j, v)}

def duel_test(-R: Data, -W: R -> B.Design -> Nat -> Type, -r: R, +h: B.Design, +m: Nat, +d: B.Design, +n: Nat,
  pos: Pos(m), le: no_worse(h, m, d, n), test: W(r, h, m) | (W(r, h, m) -> Empty),
  more: Unit -> Takes(R, W, r, h, 1n+m, d, n) | Lost(R, W, r, h, 1n+m, d, n)) ->
    Takes(R, W, r, h, m, d, n) | Lost(R, W, r, h, m, d, n):
  match test:
    case Inl{w}:
      Inl{(m, pos, w, le, j => v => more_copies(j, h, m))}
    case Inr{no}:
      later_takes(R, W, r, h, m, d, n, no, more(Unit{}))

def duel_step(-R: Data, -W: R -> B.Design -> Nat -> Type, -r: R, +h: B.Design, +m: Nat, +d: B.Design, +n: Nat,
  pos: Pos(m), o: no_worse(d, n, h, m) | no_worse(h, m, d, n), test: Unit -> W(r, h, m) | (W(r, h, m) -> Empty),
  more: Unit -> Takes(R, W, r, h, 1n+m, d, n) | Lost(R, W, r, h, 1n+m, d, n)) ->
    Takes(R, W, r, h, m, d, n) | Lost(R, W, r, h, m, d, n):
  match o:
    case Inl{k}:
      Inr{keeps(R, W, r, h, m, d, n, k)}
    case Inr{le}:
      duel_test(R, W, r, h, m, d, n, pos, le, test(Unit{}), more)

# h against the best so far, from m copies on.
def duel(~R: Data, ~W: R -> B.Design -> Nat -> Type, ~ok: R -> B.Design -> Bool, ~cap: R -> B.Design -> Nat,
  ~decide: @r:R -> @d:B.Design -> @n:Nat -> W(r, d, n) | (W(r, d, n) -> Empty),
  ~capped: @r:R -> @d:B.Design -> @n:Nat -> M.Yes(ok(r, d)) -> W(r, d, n) -> M.Yes(Nat.is_le(n, cap(r, d))),
  fuel: Nat, +m: Nat, +r: R, +h: B.Design, +d: B.Design, +n: Nat, +yes: M.Yes(ok(r, h)),
  +e: {Nat.add(fuel, m) == 1n+cap(r, h) : Nat}, +pos: Pos(m)) -> Takes(R, W, r, h, m, d, n) | Lost(R, W, r, h, m, d, n):
  match fuel:
    case 0n:
      Inr{+j => w => Empty.absurd(no_worse(d, n, h, Nat.add(j, m)),
        past_cap(cap(r, h), m, j, e, capped(r, h, Nat.add(j, m), yes, w)))}
    case 1n++f:
      duel_step(R, W, r, h, m, d, n, pos, nw_total(d, n, h, m), u => decide(r, h, m),
        u => duel(~R, ~W, ~ok, ~cap, ~decide, ~capped, f, 1n+m, r, h, d, n, yes, next_fuel(f, m, 1n+cap(r, h), e), {==}))

# Every positive number is j + 1.
def from_one(-T: Nat -> Type, -V: Nat -> Type, all: @j:Nat -> V(Nat.add(j, 1n)) -> T(Nat.add(j, 1n)), m: Nat, pos: Pos(m),
  v: V(m)) -> T(m):
  match m:
    case 0n:
      Empty.absurd(T(0n), M.clash(pos))
    case 1n++p:
      %A.add_comm(p, 1n) : T(_)
      all(p, %A.add_comm(1n, p) : V(_); v)

def Ending(R: Data, W: R -> B.Design -> Nat -> Type, ok: R -> B.Design -> Bool, +r: R, +h: B.Design, +t: +List<B.Design>,
  +d: B.Design, +n: Nat) -> Type:
  Beats(R, W, ok, r, h <> t, d, n)

def beats_both(-R: Data, -W: R -> B.Design -> Nat -> Type, -ok: R -> B.Design -> Bool, -r: R, -h: B.Design,
  -t: +List<B.Design>, -d: B.Design, -n: Nat, own: Lost(R, W, r, h, 1n, d, n), rest: Beats(R, W, ok, r, t, d, n),
  e: B.Design, m: Nat, i: F.In(B.Design, e, h <> t), y: M.Yes(ok(r, e)), pos: Pos(m), w: W(r, e, m)) ->
    no_worse(d, n, e, m):
  match i:
    case Inl{+same}:
      %same : no_worse(d, n, _, m)
      from_one(x => no_worse(d, n, h, x), x => W(r, h, x), own, m, pos,
        %Equal.sym(B.Design, h, e, same) : W(r, _, m); w)
    case Inr{k}:
      rest(e, m, k, y, pos, w)

def none_both(-R: Data, -W: R -> B.Design -> Nat -> Type, -ok: R -> B.Design -> Bool, -r: R, -h: B.Design,
  -t: +List<B.Design>, own: Fails(R, W, r, h, 1n), rest: None_works(R, W, ok, r, t),
  e: B.Design, m: Nat, i: F.In(B.Design, e, h <> t), y: M.Yes(ok(r, e)), pos: Pos(m), w: W(r, e, m)) -> Empty:
  match i:
    case Inl{+same}:
      from_one(x => Empty, x => W(r, h, x), own, m, pos, %Equal.sym(B.Design, h, e, same) : W(r, _, m); w)
    case Inr{k}:
      rest(e, m, k, y, pos, w)

def fails_beats(-R: Data, -W: R -> B.Design -> Nat -> Type, -ok: R -> B.Design -> Bool, -r: R, -t: +List<B.Design>,
  -d: B.Design, -n: Nat, no: None_works(R, W, ok, r, t)) -> Beats(R, W, ok, r, t, d, n):
  e => m => i => y => pos => w => Empty.absurd(no_worse(d, n, e, m), no(e, m, i, y, pos, w))

# After an empty tail.
def alone_best(-R: Data, -W: R -> B.Design -> Nat -> Type, -ok: R -> B.Design -> Bool, -r: R, +h: B.Design,
  -t: +List<B.Design>, yes: M.Yes(ok(r, h)), no: None_works(R, W, ok, r, t),
  o: Wins(R, W, r, h, 1n) | Fails(R, W, r, h, 1n)) -> Best(R, W, ok, r, h <> t):
  match o:
    case Inl{win}:
      (+k, pos, w, lost) = win
      Inl{(h, k, Inl{{==}}, yes, pos, w, e => m => i => y => p => v =>
        beats_both(R, W, ok, r, h, t, h, k, lost, fails_beats(R, W, ok, r, t, h, k, no), e, m, i, y, p, v))}
    case Inr{fails}:
      Inr{e => m => i => y => p => v => none_both(R, W, ok, r, h, t, fails, no, e, m, i, y, p, v)}

def beats_trans(-R: Data, -W: R -> B.Design -> Nat -> Type, -ok: R -> B.Design -> Bool, -r: R, -t: +List<B.Design>,
  +h: B.Design, +k: Nat, +d: B.Design, +n: Nat, le: no_worse(h, k, d, n), all: Beats(R, W, ok, r, t, d, n)) ->
    Beats(R, W, ok, r, t, h, k):
  +e => +m => i => y => pos => w => nw_trans(h, k, d, n, e, m, le, all(e, m, i, y, pos, w))

def duel_best(-R: Data, -W: R -> B.Design -> Nat -> Type, -ok: R -> B.Design -> Bool, -r: R, +h: B.Design,
  -t: +List<B.Design>, +d: B.Design, +n: Nat, yes: M.Yes(ok(r, h)), i: F.In(B.Design, d, t), dok: M.Yes(ok(r, d)),
  dpos: Pos(n), dw: W(r, d, n), all: Beats(R, W, ok, r, t, d, n),
  o: Takes(R, W, r, h, 1n, d, n) | Lost(R, W, r, h, 1n, d, n)) -> Best(R, W, ok, r, h <> t):
  match o:
    case Inl{win}:
      (+k, pos, w, le, lost) = win
      Inl{(h, k, Inl{{==}}, yes, pos, w, e => m => j => y => p => v =>
        beats_both(R, W, ok, r, h, t, h, k, lost, beats_trans(R, W, ok, r, t, h, k, d, n, le, all), e, m, j, y, p, v))}
    case Inr{lost}:
      Inl{(d, n, Inr{i}, dok, dpos, dw, e => m => j => y => p => v =>
        beats_both(R, W, ok, r, h, t, d, n, lost, all, e, m, j, y, p, v))}

def skip_beats(-R: Data, -W: R -> B.Design -> Nat -> Type, -ok: R -> B.Design -> Bool, -r: R, -h: B.Design,
  -t: +List<B.Design>, no: {ok(r, h) == False{} : Bool}, -T: B.Design -> Nat -> Type,
  rest: @e:B.Design -> @m:Nat -> F.In(B.Design, e, t) -> M.Yes(ok(r, e)) -> Pos(m) -> W(r, e, m) -> T(e, m),
  e: B.Design, m: Nat, i: F.In(B.Design, e, h <> t), y: M.Yes(ok(r, e)), pos: Pos(m), w: W(r, e, m)) -> T(e, m):
  match i:
    case Inl{same}:
      Empty.absurd(T(e, m), F.clash(ok(r, e), %same : {ok(r, _) == False{} : Bool}; no, y))
    case Inr{k}:
      rest(e, m, k, y, pos, w)

# A design outside the class is passed over.
def skip_best(-R: Data, -W: R -> B.Design -> Nat -> Type, -ok: R -> B.Design -> Bool, -r: R, -h: B.Design,
  -t: +List<B.Design>, no: {ok(r, h) == False{} : Bool}, b: Best(R, W, ok, r, t)) -> Best(R, W, ok, r, h <> t):
  match b:
    case Inl{hit}:
      (d, n, i, y, pos, w, all) = hit
      Inl{(d, n, Inr{i}, y, pos, w, e => m => j => z => p => v =>
        skip_beats(R, W, ok, r, h, t, no, x => k => no_worse(d, n, x, k), all, e, m, j, z, p, v))}
    case Inr{none}:
      Inr{e => m => j => z => p => v => skip_beats(R, W, ok, r, h, t, no, x => k => Empty, none, e, m, j, z, p, v)}

def on_top(~R: Data, ~W: R -> B.Design -> Nat -> Type, ~ok: R -> B.Design -> Bool, ~cap: R -> B.Design -> Nat,
  ~decide: @r:R -> @d:B.Design -> @n:Nat -> W(r, d, n) | (W(r, d, n) -> Empty),
  ~capped: @r:R -> @d:B.Design -> @n:Nat -> M.Yes(ok(r, d)) -> W(r, d, n) -> M.Yes(Nat.is_le(n, cap(r, d))),
  +r: R, +h: B.Design, -t: +List<B.Design>, +yes: M.Yes(ok(r, h)), b: Best(R, W, ok, r, t)) ->
    Best(R, W, ok, r, h <> t):
  match b:
    case Inl{hit}:
      (+d, +n, i, y, pos, w, all) = hit
      duel_best(R, W, ok, r, h, t, d, n, yes, i, y, pos, w, all,
        duel(~R, ~W, ~ok, ~cap, ~decide, ~capped, cap(r, h), 1n, r, h, d, n, yes, A.add_comm(cap(r, h), 1n), {==}))
    case Inr{none}:
      alone_best(R, W, ok, r, h, t, yes, none,
        alone(~R, ~W, ~ok, ~cap, ~decide, ~capped, cap(r, h), 1n, r, h, yes, A.add_comm(cap(r, h), 1n), {==}))

def head(~R: Data, ~W: R -> B.Design -> Nat -> Type, ~ok: R -> B.Design -> Bool, ~cap: R -> B.Design -> Nat,
  ~decide: @r:R -> @d:B.Design -> @n:Nat -> W(r, d, n) | (W(r, d, n) -> Empty),
  ~capped: @r:R -> @d:B.Design -> @n:Nat -> M.Yes(ok(r, d)) -> W(r, d, n) -> M.Yes(Nat.is_le(n, cap(r, d))),
  +r: R, +h: B.Design, -t: +List<B.Design>, test: M.Yes(ok(r, h)) | {ok(r, h) == False{} : Bool},
  b: Best(R, W, ok, r, t)) -> Best(R, W, ok, r, h <> t):
  match test:
    case Inl{yes}:
      on_top(~R, ~W, ~ok, ~cap, ~decide, ~capped, r, h, t, yes, b)
    case Inr{no}:
      skip_best(R, W, ok, r, h, t, no, b)

law search:
  for ~R: Data
  for ~W: R -> B.Design -> Nat -> Type
  for ~ok: R -> B.Design -> Bool
  for ~cap: R -> B.Design -> Nat
  for ~decide: @r:R -> @d:B.Design -> @n:Nat -> W(r, d, n) | (W(r, d, n) -> Empty)
  for ~capped: @r:R -> @d:B.Design -> @n:Nat -> M.Yes(ok(r, d)) -> W(r, d, n) -> M.Yes(Nat.is_le(n, cap(r, d)))
  for xs: +List<B.Design>
  for +r: R
  Best(R, W, ok, r, xs)

def search(R, W, ok, cap, decide, capped, xs, r):
  match xs:
    case Nil{}:
      Inr{e => m => i => y => p => w => i}
    case Con{+h, t}:
      head(~R, ~W, ~ok, ~cap, ~decide, ~capped, r, h, t, F.cases(ok(r, h)),
        search(~R, ~W, ~ok, ~cap, ~decide, ~capped, t, r))

# ---- A finite class of designs ----
# at: where the tight box starts, on both axes (0: at the origin).
# area: the most tiles its box may have.
# reach: how far past the box's right and top edge a target or a link may
# point. links: the most links in one tile's configuration.
# rates: what an inlet may be given.

type Class is Data:
  Class{at: Nat, area: Nat, reach: Nat, links: Nat, rates: +List<Rate.Rate>}

def framed(b: B.Bounds, +at: Nat, area: Nat, +w: Nat, +h: Nat) -> Bool:
  match b:
    case B.Bounds{left, bottom, +right, +top}:
      Nat.is_eq(left, at) && (Nat.is_eq(bottom, at) && (Nat.is_eq(right, w) && (Nat.is_eq(top, h) &&
        Nat.is_le(Nat.mul(Nat.sub(w, at), Nat.sub(h, at)), area))))

def near(k: Game.Link, x: Nat, y: Nat) -> Bool:
  match k:
    case Game.Link{a, b}:
      Nat.is_lt(a, x) && Nat.is_lt(b, y)

def all_near(ks: +List<Game.Link>, +x: Nat, +y: Nat) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{k, rest}:
      near(k, x, y) && all_near(rest, x, y)

# Any block may carry a target or links: only bridges use the one and only nodes
# the other, but Blocks.legal allows both on all.
def target_ok(to: Maybe<&2, Game.Link>, x: Nat, y: Nat) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{k}:
      near(k, x, y)

def links_ok(ks: +List<Game.Link>, n: Nat, x: Nat, y: Nat) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{k, +rest}:
      Nat.is_le(1n+List.length(&2, Game.Link, rest), n) && all_near(k <> rest, x, y)

def neat(t: B.Tile, n: Nat, +x: Nat, +y: Nat) -> Bool:
  match t:
    case B.Tile{b, tx, ty, rot, item, to, links}:
      target_ok(to, x, y) && links_ok(links, n, x, y)

def all_neat(ts: +List<B.Tile>, +n: Nat, +x: Nat, +y: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, rest}:
      neat(t, n, x, y) && all_neat(rest, n, x, y)

def rate_in(rs: +List<Rate.Rate>, +r: Rate.Rate) -> Bool:
  match rs:
    case Nil{}:
      False{}
    case Con{s, rest}:
      M.same_rate(s, r) || rate_in(rest, r)

def rates_in(ins: +List<P.Inlet>, +rs: +List<Rate.Rate>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      rate_in(rs, rate) && rates_in(rest, rs)

# Some coal comes in.
def fed(ins: +List<P.Inlet>) -> Bool:
  Nat.is_lt(0n, Rate.num(P.total(ins, M.Coal{})))

# What the class asks of a design besides Blocks.legal: its tight box starts at
# at, at, holds at most area tiles, and is what the header says; targets and
# links are within the limits, on any block; every inlet's rate is one of rates;
# and the coal inlets bring something.
def fits(c: Class, d: B.Design) -> Bool:
  match c:
    case Class{+at, area, +reach, +links, +rates}:
      match d:
        case B.Design{B.Layout{+w, +h, +ts}, +ins, outs, grid}:
          framed(B.bounds(ts), at, area, w, h) && (all_neat(ts, links, Nat.add(reach, w), Nat.add(reach, h)) &&
            (rates_in(ins, rates) && fed(ins)))

# ---- The list ----

# One shape of the class: the box is w by h.
type Zone is Data:
  Zone{at: Nat, w: Nat, h: Nat, reach: Nat, links: Nat, rates: +List<Rate.Rate>, inlets: Nat}

def link_of(u: Unit, p: F.Both(Nat, Nat)) -> Game.Link:
  (x, y) = p
  Game.Link{x, y}

# The tiles of the box.
def places(z: Zone) -> +List<Game.Link>:
  match z:
    case Zone{+at, w, h, reach, links, rates, inlets}:
      F.map(~Unit, ~F.Both(Nat, Nat), ~Game.Link, ~link_of, Unit{}, F.pairs(Nat, Nat, F.count(w, at), F.count(h, at)))

# What a target or a link may name.
def window(z: Zone) -> +List<Game.Link>:
  match z:
    case Zone{+at, w, h, +reach, links, rates, inlets}:
      F.map(~Unit, ~F.Both(Nat, Nat), ~Game.Link, ~link_of, Unit{},
        F.pairs(Nat, Nat, F.below(Nat.add(reach, Nat.add(at, w))), F.below(Nat.add(reach, Nat.add(at, h)))))

def blocks() -> +List<B.Block>:
  [B.Smelter{}, B.Node{}, B.Conveyor{}, B.Titanium{}, B.Armored{}, B.Plastanium{}, B.Junction{}, B.Bridge{}, B.Phase{},
   B.Sorter{}, B.Inverted{}, B.Router{}, B.Distributor{}, B.Overflow{}, B.Underflow{}, B.Unloader{}, B.Driver{}]

def rots() -> +List<Game.Rot>:
  [Game.East{}, Game.North{}, Game.West{}, Game.South{}]

def settings() -> +List<Maybe<&2, M.Item>>:
  [None{}, Some{M.Coal{}}, Some{M.Sand{}}, Some{M.Silicon{}}]

def some_link(u: Unit, k: Game.Link) -> Maybe<&2, Game.Link>:
  Some{k}

def targets(win: +List<Game.Link>) -> +List<Maybe<&2, Game.Link>>:
  None{} <> F.map(~Unit, ~Game.Link, ~Maybe<&2, Game.Link>, ~some_link, Unit{}, win)

def links_of(z: Zone) -> Nat:
  match z:
    case Zone{at, w, h, reach, links, rates, inlets}:
      links

# The settings of a tile apart from its block.
def Wiring() -> Data:
  F.Both(Maybe<&2, Game.Link>, +List<Game.Link>)

def Setting() -> Data:
  F.Both(Maybe<&2, M.Item>, Wiring())

def Turn() -> Data:
  F.Both(Game.Rot, Setting())

def Body() -> Data:
  F.Both(Game.Link, Turn())

def tile_of(b: B.Block, p: Body()) -> B.Tile:
  (Game.Link{x, y}, (rot, (item, (to, links)))) = p
  B.Tile{b, x, y, rot, item, to, links}

def wirings_of(+z: Zone) -> +List<Wiring()>:
  F.pairs(Maybe<&2, Game.Link>, +List<Game.Link>, targets(window(z)), F.lists(~Game.Link, links_of(z), window(z)))

def settings_of(+z: Zone) -> +List<Setting()>:
  F.pairs(Maybe<&2, M.Item>, Wiring(), settings(), wirings_of(z))

def turns_of(+z: Zone) -> +List<Turn()>:
  F.pairs(Game.Rot, Setting(), rots(), settings_of(z))

def bodies_of(+z: Zone) -> +List<Body()>:
  F.pairs(Game.Link, Turn(), places(z), turns_of(z))

def tiles_with(+z: Zone, +b: B.Block) -> +List<B.Tile>:
  F.map(~B.Block, ~Body(), ~B.Tile, ~tile_of, b, bodies_of(z))

# Every tile that the class allows in this box.
def palette(+z: Zone) -> +List<B.Tile>:
  F.flat_map(~Zone, ~B.Block, ~B.Tile, ~(+q => +b => tiles_with(q, b)), z, blocks())

def Supply() -> Data:
  F.Both(M.Item, Rate.Rate)

def Entering() -> Data:
  F.Both(Game.Rot, Supply())

def inlet_of(u: Unit, p: F.Both(Game.Link, Entering())) -> P.Inlet:
  (Game.Link{x, y}, (from, (item, rate))) = p
  P.Inlet{x, y, from, item, rate}

def rates_of(z: Zone) -> +List<Rate.Rate>:
  match z:
    case Zone{at, w, h, reach, links, rates, inlets}:
      rates

def inlets_of(z: Zone) -> Nat:
  match z:
    case Zone{at, w, h, reach, links, rates, inlets}:
      inlets

def supplies(+z: Zone) -> +List<Supply()>:
  F.pairs(M.Item, Rate.Rate, [M.Coal{}, M.Sand{}], rates_of(z))

def enterings(+z: Zone) -> +List<Entering()>:
  F.pairs(Game.Rot, Supply(), rots(), supplies(z))

def all_inlets(+z: Zone) -> +List<P.Inlet>:
  F.map(~Unit, ~F.Both(Game.Link, Entering()), ~P.Inlet, ~inlet_of, Unit{},
    F.pairs(Game.Link, Entering(), places(z), enterings(z)))

def outlet_of(u: Unit, p: F.Both(Game.Link, Game.Rot)) -> P.Outlet:
  (Game.Link{x, y}, dir) = p
  P.Outlet{x, y, dir}

def all_outlets(+z: Zone) -> +List<P.Outlet>:
  F.map(~Unit, ~F.Both(Game.Link, Game.Rot), ~P.Outlet, ~outlet_of, Unit{}, F.pairs(Game.Link, Game.Rot, places(z), rots()))

# The first tile overlaps none of the others.
def clear_first(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, rest}:
      B.clear_of(rest, t)

def same_outlet(a: P.Outlet, b: P.Outlet) -> Bool:
  match a b:
    case P.Outlet{x, y, d} P.Outlet{u, v, e}:
      Nat.is_eq(x, u) && (Nat.is_eq(y, v) && P.same_rot(d, e))

def outlet_in(os: +List<P.Outlet>, +o: P.Outlet) -> Bool:
  match os:
    case Nil{}:
      False{}
    case Con{p, rest}:
      same_outlet(p, o) || outlet_in(rest, o)

def new_outlet(os: +List<P.Outlet>) -> Bool:
  match os:
    case Nil{}:
      True{}
    case Con{o, rest}:
      Bool.not(outlet_in(rest, o))

def new_link(ks: +List<Game.Link>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{Game.Link{x, y}, rest}:
      Bool.not(P.listed(rest, x, y))

def tight(z: Zone, ts: +List<B.Tile>) -> Bool:
  match z:
    case Zone{+at, +w, +h, reach, links, rates, inlets}:
      framed(B.bounds(ts), at, Nat.mul(w, h), Nat.add(at, w), Nat.add(at, h))

# Every order of the tiles is another print: the order decides who updates first.
def prints(+z: Zone) -> +List<+List<B.Tile>>:
  sift(~Zone, ~(+List<B.Tile>), ~tight, z,
    packs(~B.Tile, ~clear_first, List.length(&2, Game.Link, places(z)), palette(z)))

def inlet_lists(+z: Zone) -> +List<+List<P.Inlet>>:
  F.lists(~P.Inlet, inlets_of(z), all_inlets(z))

def outlet_lists(+z: Zone) -> +List<+List<P.Outlet>>:
  packs(~P.Outlet, ~new_outlet, List.length(&2, P.Outlet, all_outlets(z)), all_outlets(z))

def grids(+z: Zone) -> +List<+List<Game.Link>>:
  packs(~Game.Link, ~new_link, List.length(&2, Game.Link, places(z)), places(z))

def Outside() -> Data:
  F.Both(+List<P.Outlet>, +List<Game.Link>)

def Ports() -> Data:
  F.Both(+List<P.Inlet>, Outside())

def design_of(z: Zone, p: F.Both(+List<B.Tile>, Ports())) -> B.Design:
  match z:
    case Zone{+at, w, h, reach, links, rates, inlets}:
      (ts, (ins, (outs, grid))) = p
      B.Design{B.Layout{Nat.add(at, w), Nat.add(at, h), ts}, ins, outs, grid}

def outsides(+z: Zone) -> +List<Outside()>:
  F.pairs(+List<P.Outlet>, +List<Game.Link>, outlet_lists(z), grids(z))

def port_lists(+z: Zone) -> +List<Ports()>:
  F.pairs(+List<P.Inlet>, Outside(), inlet_lists(z), outsides(z))

def in_zone(+z: Zone) -> +List<B.Design>:
  F.map(~Zone, ~F.Both(+List<B.Tile>, Ports()), ~B.Design, ~design_of, z,
    F.pairs(+List<B.Tile>, Ports(), prints(z), port_lists(z)))

# The class, and the most inlets a print may have.
def zone_of(p: F.Both(Class, Nat), s: F.Both(Nat, Nat)) -> Zone:
  (Class{at, area, reach, links, rates}, inlets) = p
  (w, h) = s
  Zone{at, w, h, reach, links, rates, inlets}

def small(area: Nat, s: F.Both(Nat, Nat)) -> Bool:
  (w, +h) = s
  Nat.is_le(Nat.mul(w, h), area)

def shapes(+area: Nat) -> +List<F.Both(Nat, Nat)>:
  sift(~Nat, ~F.Both(Nat, Nat), ~small, area, F.pairs(Nat, Nat, F.below(1n+area), F.below(1n+area)))

# The most inlets that rule P10 allows a supply of r a second, over all numbers of copies.
def most_inlets(r: Rate.Rate) -> Nat:
  match r:
    case Rate.Rate{n, p}:
      1n+Nat.div(n, Nat.mul(30n, 1n+p))

def slots(q: Rate.Request) -> Nat:
  match q:
    case Rate.Request{wanted, coal, sand}:
      Nat.add(most_inlets(coal), most_inlets(sand))

def area_limit(c: Class) -> Nat:
  match c:
    case Class{at, area, reach, links, rates}:
      area

def designs(+q: Rate.Request, +c: Class) -> +List<B.Design>:
  F.flat_map(~F.Both(Class, Nat), ~F.Both(Nat, Nat), ~B.Design, ~(+p => +s => in_zone(zone_of(p, s))), (c, slots(q)),
    shapes(area_limit(c)))

# ---- Everything the class allows is in the lists ----

def in_places(+at: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat, +rates: +List<Rate.Rate>, +inlets: Nat, +x: Nat, +y: Nat,
  xl: M.Yes(Nat.is_le(at, x)), xr: M.Yes(Nat.is_lt(x, Nat.add(at, w))),
  yl: M.Yes(Nat.is_le(at, y)), yr: M.Yes(Nat.is_lt(y, Nat.add(at, h)))) ->
    F.In(Game.Link, Game.Link{x, y}, places(Zone{at, w, h, reach, links, rates, inlets})):
  F.in_map(~Unit, ~F.Both(Nat, Nat), ~Game.Link, ~link_of, Unit{}, (x, y), F.pairs(Nat, Nat, F.count(w, at), F.count(h, at)),
    F.in_pairs(Nat, Nat, x, y, F.count(w, at), F.count(h, at),
      in_count(w, at, x, xl, %A.add_comm(at, w) : M.Yes(Nat.is_lt(x, _)); xr),
      in_count(h, at, y, yl, %A.add_comm(at, h) : M.Yes(Nat.is_lt(y, _)); yr)))

def in_window(+at: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat, +rates: +List<Rate.Rate>, +inlets: Nat, k: Game.Link,
  +e: M.Yes(near(k, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))))) ->
    F.In(Game.Link, k, window(Zone{at, w, h, reach, links, rates, inlets})):
  match k:
    case Game.Link{+x, +y}:
      +X = Nat.add(reach, Nat.add(at, w))
      +Y = Nat.add(reach, Nat.add(at, h))
      F.in_map(~Unit, ~F.Both(Nat, Nat), ~Game.Link, ~link_of, Unit{}, (x, y), F.pairs(Nat, Nat, F.below(X), F.below(Y)),
        F.in_pairs(Nat, Nat, x, y, F.below(X), F.below(Y),
          F.in_below(X, x, M.left(Nat.is_lt(x, X), Nat.is_lt(y, Y), e)),
          F.in_below(Y, y, M.right(Nat.is_lt(x, X), Nat.is_lt(y, Y), e))))

def all_window(+at: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat, +rates: +List<Rate.Rate>, +inlets: Nat,
  ks: +List<Game.Link>, +e: M.Yes(all_near(ks, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))))) ->
    F.All(Game.Link, window(Zone{at, w, h, reach, links, rates, inlets}), ks):
  match ks:
    case Nil{}:
      Unit{}
    case Con{+k, +rest}:
      +X = Nat.add(reach, Nat.add(at, w))
      +Y = Nat.add(reach, Nat.add(at, h))
      (in_window(at, w, h, reach, links, rates, inlets, k, M.left(near(k, X, Y), all_near(rest, X, Y), e)),
       all_window(at, w, h, reach, links, rates, inlets, rest, M.right(near(k, X, Y), all_near(rest, X, Y), e)))

def in_rots(r: Game.Rot) -> F.In(Game.Rot, r, rots()):
  match r:
    case Game.East{}:
      Inl{{==}}
    case Game.North{}:
      Inr{Inl{{==}}}
    case Game.West{}:
      Inr{Inr{Inl{{==}}}}
    case Game.South{}:
      Inr{Inr{Inr{Inl{{==}}}}}

def in_settings(i: Maybe<&2, M.Item>) -> F.In(Maybe<&2, M.Item>, i, settings()):
  match i:
    case None{}:
      Inl{{==}}
    case Some{M.Coal{}}:
      Inr{Inl{{==}}}
    case Some{M.Sand{}}:
      Inr{Inr{Inl{{==}}}}
    case Some{M.Silicon{}}:
      Inr{Inr{Inr{Inl{{==}}}}}

def in_inputs(i: M.Item, e: M.Yes(B.is_input(i))) -> F.In(M.Item, i, [M.Coal{}, M.Sand{}]):
  match i:
    case M.Coal{}:
      Inl{{==}}
    case M.Sand{}:
      Inr{Inl{{==}}}
    case M.Silicon{}:
      Empty.absurd(F.In(M.Item, M.Silicon{}, [M.Coal{}, M.Sand{}]), M.clash(e))

# The tile's block is one that a print may hold.
def in_blocks(b: B.Block, -to: Maybe<&2, Game.Link>, e: M.Yes(B.modelled(b) || B.unlinked(b, to))) ->
    F.In(B.Block, b, blocks()):
  match b:
    case B.Smelter{}:
      Inl{{==}}
    case B.Node{}:
      Inr{Inl{{==}}}
    case B.Conveyor{}:
      Inr{Inr{Inl{{==}}}}
    case B.Titanium{}:
      Inr{Inr{Inr{Inl{{==}}}}}
    case B.Armored{}:
      Inr{Inr{Inr{Inr{Inl{{==}}}}}}
    case B.Plastanium{}:
      Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}
    case B.Junction{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}
    case B.Bridge{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}
    case B.Phase{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}
    case B.Sorter{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}
    case B.Inverted{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}
    case B.Router{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}
    case B.Distributor{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}
    case B.Overflow{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}
    case B.Underflow{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}}
    case B.Unloader{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}}}
    case B.Driver{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}}}}
    case B.Void{}:
      Empty.absurd(F.In(B.Block, B.Void{}, blocks()), M.clash(e))

def in_targets(+at: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat, +rates: +List<Rate.Rate>, +inlets: Nat,
  to: Maybe<&2, Game.Link>, +e: M.Yes(target_ok(to, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))))) ->
    F.In(Maybe<&2, Game.Link>, to, targets(window(Zone{at, w, h, reach, links, rates, inlets}))):
  match to:
    case None{}:
      Inl{{==}}
    case Some{+k}:
      Inr{F.in_map(~Unit, ~Game.Link, ~Maybe<&2, Game.Link>, ~some_link, Unit{}, k,
        window(Zone{at, w, h, reach, links, rates, inlets}), in_window(at, w, h, reach, links, rates, inlets, k, e))}


def in_wirings(+at: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat, +rates: +List<Rate.Rate>, +inlets: Nat,
  ks: +List<Game.Link>, +e: M.Yes(links_ok(ks, links, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))))) ->
    F.In(+List<Game.Link>, ks, F.lists(~Game.Link, links, window(Zone{at, w, h, reach, links, rates, inlets}))):
  match ks:
    case Nil{}:
      F.in_lists(~Game.Link, Nil{}, links, window(Zone{at, w, h, reach, links, rates, inlets}), Unit{})
    case Con{+k, +rest}:
      +X = Nat.add(reach, Nat.add(at, w))
      +Y = Nat.add(reach, Nat.add(at, h))
      +n = Nat.is_le(1n+List.length(&2, Game.Link, rest), links)
      +win = window(Zone{at, w, h, reach, links, rates, inlets})
      F.in_lists(~Game.Link, k <> rest, links, win, F.within(Game.Link, k <> rest, links, win,
        M.left(n, all_near(k <> rest, X, Y), e),
        all_window(at, w, h, reach, links, rates, inlets, k <> rest, M.right(n, all_near(k <> rest, X, Y), e))))

def in_palette(+at: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat, +rates: +List<Rate.Rate>, +inlets: Nat,
  +b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>,
  here: F.In(Game.Link, Game.Link{x, y}, places(Zone{at, w, h, reach, links, rates, inlets})),
  real: M.Yes(B.modelled(b) || B.unlinked(b, to)),
  +e: M.Yes(target_ok(to, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))) &&
    links_ok(ks, links, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))))) ->
    F.In(B.Tile, B.Tile{b, x, y, rot, item, to, ks}, palette(Zone{at, w, h, reach, links, rates, inlets})):
  +X = Nat.add(reach, Nat.add(at, w))
  +Y = Nat.add(reach, Nat.add(at, h))
  +z = {Zone{at, w, h, reach, links, rates, inlets} : Zone}
  F.in_flat_map(~Zone, ~B.Block, ~B.Tile, ~(+q => +c => tiles_with(q, c)), z, b, B.Tile{b, x, y, rot, item, to, ks}, blocks(),
    in_blocks(b, to, real),
    F.in_map(~B.Block, ~Body(), ~B.Tile, ~tile_of, b, (Game.Link{x, y}, (rot, (item, (to, ks)))), bodies_of(z),
      F.in_pairs(Game.Link, Turn(), Game.Link{x, y}, (rot, (item, (to, ks))), places(z), turns_of(z), here,
        F.in_pairs(Game.Rot, Setting(), rot, (item, (to, ks)), rots(), settings_of(z), in_rots(rot),
          F.in_pairs(Maybe<&2, M.Item>, Wiring(), item, (to, ks), settings(), wirings_of(z), in_settings(item),
            F.in_pairs(Maybe<&2, Game.Link>, +List<Game.Link>, to, ks, targets(window(z)),
              F.lists(~Game.Link, links_of(z), window(z)),
              in_targets(at, w, h, reach, links, rates, inlets, to,
                M.left(target_ok(to, X, Y), links_ok(ks, links, X, Y), e)),
              in_wirings(at, w, h, reach, links, rates, inlets, ks,
                M.right(target_ok(to, X, Y), links_ok(ks, links, X, Y), e))))))))

def in_rates_step(+s: Rate.Rate, -rest: +List<Rate.Rate>, +r: Rate.Rate,
  o: M.Yes(M.same_rate(s, r)) | M.Yes(rate_in(rest, r)), more: M.Yes(rate_in(rest, r)) -> F.In(Rate.Rate, r, rest)) ->
    F.In(Rate.Rate, r, s <> rest):
  match o:
    case Inl{+e}:
      Inl{M.rate_sound(s, r, e)}
    case Inr{y}:
      Inr{more(y)}

def in_rates(rs: +List<Rate.Rate>, +r: Rate.Rate, +e: M.Yes(rate_in(rs, r))) -> F.In(Rate.Rate, r, rs):
  match rs:
    case Nil{}:
      M.clash(e)
    case Con{+s, +rest}:
      in_rates_step(s, rest, r, F.or_elim(M.same_rate(s, r), rate_in(rest, r), e), y => in_rates(rest, r, y))

def in_all_inlets(+z: Zone, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate,
  here: F.In(Game.Link, Game.Link{x, y}, places(z)), input: M.Yes(B.is_input(item)), known: M.Yes(rate_in(rates_of(z), rate))) ->
    F.In(P.Inlet, P.Inlet{x, y, from, item, rate}, all_inlets(z)):
  F.in_map(~Unit, ~F.Both(Game.Link, Entering()), ~P.Inlet, ~inlet_of, Unit{}, (Game.Link{x, y}, (from, (item, rate))),
    F.pairs(Game.Link, Entering(), places(z), enterings(z)),
    F.in_pairs(Game.Link, Entering(), Game.Link{x, y}, (from, (item, rate)), places(z), enterings(z), here,
      F.in_pairs(Game.Rot, Supply(), from, (item, rate), rots(), supplies(z), in_rots(from),
        F.in_pairs(M.Item, Rate.Rate, item, rate, [M.Coal{}, M.Sand{}], rates_of(z), in_inputs(item, input),
          in_rates(rates_of(z), rate, known)))))

def in_all_outlets(+z: Zone, +x: Nat, +y: Nat, +dir: Game.Rot, here: F.In(Game.Link, Game.Link{x, y}, places(z))) ->
    F.In(P.Outlet, P.Outlet{x, y, dir}, all_outlets(z)):
  F.in_map(~Unit, ~F.Both(Game.Link, Game.Rot), ~P.Outlet, ~outlet_of, Unit{}, (Game.Link{x, y}, dir),
    F.pairs(Game.Link, Game.Rot, places(z), rots()),
    F.in_pairs(Game.Link, Game.Rot, Game.Link{x, y}, dir, places(z), rots(), here, in_rots(dir)))

# ---- What legality says about places ----

def min_left(+a: Nat, +b: Nat) -> M.Yes(Nat.is_le(Nat.min(a, b), a)):
  match a b:
    case 0n _:
      {==}
    case 1n+p 0n:
      {==}
    case 1n++p 1n++q:
      min_left(p, q)

def min_right(+a: Nat, +b: Nat) -> M.Yes(Nat.is_le(Nat.min(a, b), b)):
  match a b:
    case 0n _:
      A.zero_le(b)
    case 1n+p 0n:
      {==}
    case 1n++p 1n++q:
      min_right(p, q)

def max_left(+a: Nat, +b: Nat) -> M.Yes(Nat.is_le(a, Nat.max(a, b))):
  match a b:
    case 0n _:
      A.zero_le(b)
    case 1n++p 0n:
      A.le_refl(p)
    case 1n++p 1n++q:
      max_left(p, q)

def max_right(+a: Nat, +b: Nat) -> M.Yes(Nat.is_le(b, Nat.max(a, b))):
  match a b:
    case 0n _:
      A.le_refl(b)
    case 1n+p 0n:
      {==}
    case 1n++p 1n++q:
      max_right(p, q)

# The whole of t lies in b.
def held(b: B.Bounds, t: B.Tile) -> Bool:
  match b:
    case B.Bounds{left, bottom, right, top}:
      match t:
        case B.Tile{+k, +x, +y, rot, item, to, links}:
          (Nat.is_le(left, x) && Nat.is_le(bottom, y)) &&
            (Nat.is_le(Nat.add(x, B.size(k)), right) && Nat.is_le(Nat.add(y, B.size(k)), top))

def all_held(ts: +List<B.Tile>, +b: B.Bounds) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, rest}:
      held(b, t) && all_held(rest, b)

def four_and(-a: Bool, -b: Bool, -c: Bool, -d: Bool, x: M.Yes(a), y: M.Yes(b), z: M.Yes(c), w: M.Yes(d)) ->
    M.Yes((a && b) && (c && d)):
  M.joined(a && b, c && d, M.joined(a, b, x, y), M.joined(c, d, z, w))

def held_wider(b: B.Bounds, t: B.Tile, +x: Nat, +y: Nat, +s: Nat, +e: M.Yes(held(b, t))) ->
    M.Yes(held(B.widen(b, x, y, s), t)):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      match t:
        case B.Tile{+k, +tx, +ty, rot, item, to, links}:
          +e1 = M.left(Nat.is_le(l, tx) && Nat.is_le(o, ty),
            Nat.is_le(Nat.add(tx, B.size(k)), r) && Nat.is_le(Nat.add(ty, B.size(k)), p), e)
          +e2 = M.right(Nat.is_le(l, tx) && Nat.is_le(o, ty),
            Nat.is_le(Nat.add(tx, B.size(k)), r) && Nat.is_le(Nat.add(ty, B.size(k)), p), e)
          four_and(Nat.is_le(Nat.min(l, x), tx), Nat.is_le(Nat.min(o, y), ty),
            Nat.is_le(Nat.add(tx, B.size(k)), Nat.max(r, Nat.add(x, s))),
            Nat.is_le(Nat.add(ty, B.size(k)), Nat.max(p, Nat.add(y, s))),
            A.le_trans(Nat.min(l, x), l, tx, min_left(l, x), M.left(Nat.is_le(l, tx), Nat.is_le(o, ty), e1)),
            A.le_trans(Nat.min(o, y), o, ty, min_left(o, y), M.right(Nat.is_le(l, tx), Nat.is_le(o, ty), e1)),
            A.le_trans(Nat.add(tx, B.size(k)), r, Nat.max(r, Nat.add(x, s)),
              M.left(Nat.is_le(Nat.add(tx, B.size(k)), r), Nat.is_le(Nat.add(ty, B.size(k)), p), e2), max_left(r, Nat.add(x, s))),
            A.le_trans(Nat.add(ty, B.size(k)), p, Nat.max(p, Nat.add(y, s)),
              M.right(Nat.is_le(Nat.add(tx, B.size(k)), r), Nat.is_le(Nat.add(ty, B.size(k)), p), e2), max_left(p, Nat.add(y, s))))

def all_wider(ts: +List<B.Tile>, +b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, +e: M.Yes(all_held(ts, b))) ->
    M.Yes(all_held(ts, B.widen(b, x, y, s))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      M.joined(held(B.widen(b, x, y, s), t), all_held(rest, B.widen(b, x, y, s)),
        held_wider(b, t, x, y, s, M.left(held(b, t), all_held(rest, b), e)),
        all_wider(rest, b, x, y, s, M.right(held(b, t), all_held(rest, b), e)))

def held_new(b: B.Bounds, +k: B.Block, +x: Nat, +y: Nat, -rot: Game.Rot, -item: Maybe<&2, M.Item>,
  -to: Maybe<&2, Game.Link>, -links: +List<Game.Link>) ->
    M.Yes(held(B.widen(b, x, y, B.size(k)), B.Tile{k, x, y, rot, item, to, links})):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      four_and(Nat.is_le(Nat.min(l, x), x), Nat.is_le(Nat.min(o, y), y),
        Nat.is_le(Nat.add(x, B.size(k)), Nat.max(r, Nat.add(x, B.size(k)))),
        Nat.is_le(Nat.add(y, B.size(k)), Nat.max(p, Nat.add(y, B.size(k)))),
        min_right(l, x), min_right(o, y), max_right(r, Nat.add(x, B.size(k))), max_right(p, Nat.add(y, B.size(k))))

# Every tile lies in the tight box.
def in_bounds(ts: +List<B.Tile>) -> M.Yes(all_held(ts, B.bounds(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +links}, Nil{}}:
      M.joined(held(B.Bounds{x, y, Nat.add(x, B.size(k)), Nat.add(y, B.size(k))}, B.Tile{k, x, y, rot, item, to, links}), True{},
        four_and(Nat.is_le(x, x), Nat.is_le(y, y), Nat.is_le(Nat.add(x, B.size(k)), Nat.add(x, B.size(k))),
          Nat.is_le(Nat.add(y, B.size(k)), Nat.add(y, B.size(k))), A.le_refl(x), A.le_refl(y),
          A.le_refl(Nat.add(x, B.size(k))), A.le_refl(Nat.add(y, B.size(k)))), {==})
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +links}, Con{+t, +rest}}:
      +b = B.bounds(t <> rest)
      M.joined(held(B.widen(b, x, y, B.size(k)), B.Tile{k, x, y, rot, item, to, links}),
        all_held(t <> rest, B.widen(b, x, y, B.size(k))), held_new(b, k, x, y, rot, item, to, links),
        all_wider(t <> rest, b, x, y, B.size(k), in_bounds(t <> rest)))

# x, y is a tile of the box.
def in_box(b: B.Bounds, +x: Nat, +y: Nat) -> Bool:
  match b:
    case B.Bounds{left, bottom, right, top}:
      (Nat.is_le(left, x) && Nat.is_le(bottom, y)) && (Nat.is_lt(x, right) && Nat.is_lt(y, top))

def covered_box(b: B.Bounds, t: B.Tile, +x: Nat, +y: Nat, +e: M.Yes(held(b, t)), +c: M.Yes(B.covers(t, x, y))) ->
    M.Yes(in_box(b, x, y)):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      match t:
        case B.Tile{+k, +tx, +ty, rot, item, to, links}:
          +s = B.size(k)
          +e1 = M.left(Nat.is_le(l, tx) && Nat.is_le(o, ty), Nat.is_le(Nat.add(tx, s), r) && Nat.is_le(Nat.add(ty, s), p), e)
          +e2 = M.right(Nat.is_le(l, tx) && Nat.is_le(o, ty), Nat.is_le(Nat.add(tx, s), r) && Nat.is_le(Nat.add(ty, s), p), e)
          +cx = M.left(M.inside(x, tx, s), M.inside(y, ty, s), c)
          +cy = M.right(M.inside(x, tx, s), M.inside(y, ty, s), c)
          four_and(Nat.is_le(l, x), Nat.is_le(o, y), Nat.is_lt(x, r), Nat.is_lt(y, p),
            A.le_trans(l, tx, x, M.left(Nat.is_le(l, tx), Nat.is_le(o, ty), e1),
              M.left(Nat.is_le(tx, x), Nat.is_lt(x, Nat.add(tx, s)), cx)),
            A.le_trans(o, ty, y, M.right(Nat.is_le(l, tx), Nat.is_le(o, ty), e1),
              M.left(Nat.is_le(ty, y), Nat.is_lt(y, Nat.add(ty, s)), cy)),
            A.lt_le_trans(x, Nat.add(tx, s), r, M.right(Nat.is_le(tx, x), Nat.is_lt(x, Nat.add(tx, s)), cx),
              M.left(Nat.is_le(Nat.add(tx, s), r), Nat.is_le(Nat.add(ty, s), p), e2)),
            A.lt_le_trans(y, Nat.add(ty, s), p, M.right(Nat.is_le(ty, y), Nat.is_lt(y, Nat.add(ty, s)), cy),
              M.right(Nat.is_le(Nat.add(tx, s), r), Nat.is_le(Nat.add(ty, s), p), e2)))

def some_spot(s: Maybe<&2, B.Spot>) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{v}:
      True{}

def found_step(c: Bool, -c0: Bool, same: {c0 == c : Bool}, -k: Nat, -t: B.Tile, -rest: Unit -> Maybe<&2, B.Spot>, -G: Type,
  here: M.Yes(c0) -> G, more: M.Yes(some_spot(rest(Unit{}))) -> G, e: M.Yes(some_spot(B.hit(c, k, t, rest)))) -> G:
  match c:
    case True{}:
      here(same)
    case False{}:
      more(e)

# Whatever stands on x, y puts it in the box.
def found_box(ts: +List<B.Tile>, -k: Nat, +x: Nat, +y: Nat, +b: B.Bounds, +all: M.Yes(all_held(ts, b)),
  e: M.Yes(some_spot(B.find(ts, k, x, y)))) -> M.Yes(in_box(b, x, y)):
  match ts:
    case Nil{}:
      Empty.absurd(M.Yes(in_box(b, x, y)), M.clash(e))
    case Con{+t, +rest}:
      found_step(B.covers(t, x, y), B.covers(t, x, y), {==}, k, t, u => B.find(rest, 1n+k, x, y), M.Yes(in_box(b, x, y)),
        c => covered_box(b, t, x, y, M.left(held(b, t), all_held(rest, b), all), c),
        m => found_box(rest, 1n+k, x, y, b, M.right(held(b, t), all_held(rest, b), all), m), e)

def size_pos(b: B.Block) -> Pos(B.size(b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def lt_add(+x: Nat, +s: Nat, pos: Pos(s)) -> M.Yes(Nat.is_lt(x, Nat.add(x, s))):
  %A.add_zero(x) : M.Yes(Nat.is_lt(_, Nat.add(x, s)))
  A.add_lt_add_l(x, 0n, s, pos)

def held_box(b: B.Bounds, +k: B.Block, +x: Nat, +y: Nat, -rot: Game.Rot, -item: Maybe<&2, M.Item>,
  -to: Maybe<&2, Game.Link>, -links: +List<Game.Link>, +e: M.Yes(held(b, B.Tile{k, x, y, rot, item, to, links}))) ->
    M.Yes(in_box(b, x, y)):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +s = B.size(k)
      +e1 = M.left(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_le(Nat.add(x, s), r) && Nat.is_le(Nat.add(y, s), p), e)
      +e2 = M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_le(Nat.add(x, s), r) && Nat.is_le(Nat.add(y, s), p), e)
      four_and(Nat.is_le(l, x), Nat.is_le(o, y), Nat.is_lt(x, r), Nat.is_lt(y, p),
        M.left(Nat.is_le(l, x), Nat.is_le(o, y), e1), M.right(Nat.is_le(l, x), Nat.is_le(o, y), e1),
        A.lt_le_trans(x, Nat.add(x, s), r, lt_add(x, s, size_pos(k)),
          M.left(Nat.is_le(Nat.add(x, s), r), Nat.is_le(Nat.add(y, s), p), e2)),
        A.lt_le_trans(y, Nat.add(y, s), p, lt_add(y, s, size_pos(k)),
          M.right(Nat.is_le(Nat.add(x, s), r), Nat.is_le(Nat.add(y, s), p), e2)))

# The tiles of the tight box are the places of its zone.
def box_places(b: B.Bounds, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat, +rates: +List<Rate.Rate>,
  +inlets: Nat, +x: Nat, +y: Nat, +f: M.Yes(framed(b, at, area, Nat.add(at, w), Nat.add(at, h))), +i: M.Yes(in_box(b, x, y))) ->
    F.In(Game.Link, Game.Link{x, y}, places(Zone{at, w, h, reach, links, rates, inlets})):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +R = Nat.add(at, w)
      +T = Nat.add(at, h)
      +small = Nat.is_le(Nat.mul(Nat.sub(R, at), Nat.sub(T, at)), area)
      +f1 = M.right(Nat.is_eq(l, at), Nat.is_eq(o, at) && (Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small)), f)
      +f2 = M.right(Nat.is_eq(o, at), Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small), f1)
      +f3 = M.right(Nat.is_eq(r, R), Nat.is_eq(p, T) && small, f2)
      +i1 = M.left(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      +i2 = M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      in_places(at, w, h, reach, links, rates, inlets, x, y,
        (%A.eq_of_is_eq(l, at, M.left(Nat.is_eq(l, at), Nat.is_eq(o, at) && (Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small)), f)) :
          M.Yes(Nat.is_le(_, x)); M.left(Nat.is_le(l, x), Nat.is_le(o, y), i1)),
        (%A.eq_of_is_eq(r, R, M.left(Nat.is_eq(r, R), Nat.is_eq(p, T) && small, f2)) :
          M.Yes(Nat.is_lt(x, _)); M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), i2)),
        (%A.eq_of_is_eq(o, at, M.left(Nat.is_eq(o, at), Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small), f1)) :
          M.Yes(Nat.is_le(_, y)); M.right(Nat.is_le(l, x), Nat.is_le(o, y), i1)),
        (%A.eq_of_is_eq(p, T, M.left(Nat.is_eq(p, T), small, f3)) :
          M.Yes(Nat.is_lt(y, _)); M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), i2)))

def modelled_one(+t: B.Tile) -> Bool:
  B.modelled(B.block_of(t)) || B.idle_driver(t)

# Every tile of a legal print is in the palette, and its anchor in the box.
def tiles_in(ts: +List<B.Tile>, +b: B.Bounds, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +inlets: Nat, +f: M.Yes(framed(b, at, area, Nat.add(at, w), Nat.add(at, h))),
  +all: M.Yes(all_held(ts, b)), +n: M.Yes(all_neat(ts, links, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h)))),
  +real: M.Yes(B.all_modelled(ts))) -> F.All(B.Tile, palette(Zone{at, w, h, reach, links, rates, inlets}), ts):
  match ts:
    case Nil{}:
      Unit{}
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +ks}, +rest}:
      +t = {B.Tile{k, x, y, rot, item, to, ks} : B.Tile}
      +X = Nat.add(reach, Nat.add(at, w))
      +Y = Nat.add(reach, Nat.add(at, h))
      (in_palette(at, w, h, reach, links, rates, inlets, k, x, y, rot, item, to, ks,
        box_places(b, at, area, w, h, reach, links, rates, inlets, x, y, f,
          held_box(b, k, x, y, rot, item, to, ks, M.left(held(b, t), all_held(rest, b), all))),
        M.left(modelled_one(t), B.all_modelled(rest), real),
        M.left(neat(t, links, X, Y), all_neat(rest, links, X, Y), n)),
       tiles_in(rest, b, at, area, w, h, reach, links, rates, inlets, f, M.right(held(b, t), all_held(rest, b), all),
        M.right(neat(t, links, X, Y), all_neat(rest, links, X, Y), n), M.right(modelled_one(t), B.all_modelled(rest), real)))

def root(t: B.Tile) -> Game.Link:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      Game.Link{x, y}

def roots(ts: +List<B.Tile>) -> +List<Game.Link>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      root(t) <> roots(rest)

def roots_length(ts: +List<B.Tile>) ->
    {List.length(&2, Game.Link, roots(ts)) == List.length(&2, B.Tile, ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, rest}:
      A.succ_cong(List.length(&2, Game.Link, roots(rest)), List.length(&2, B.Tile, rest), roots_length(rest))

def roots_in(ts: +List<B.Tile>, +b: B.Bounds, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +inlets: Nat, +f: M.Yes(framed(b, at, area, Nat.add(at, w), Nat.add(at, h))),
  +all: M.Yes(all_held(ts, b))) -> F.All(Game.Link, places(Zone{at, w, h, reach, links, rates, inlets}), roots(ts)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +ks}, +rest}:
      +t = {B.Tile{k, x, y, rot, item, to, ks} : B.Tile}
      (box_places(b, at, area, w, h, reach, links, rates, inlets, x, y, f,
        held_box(b, k, x, y, rot, item, to, ks, M.left(held(b, t), all_held(rest, b), all))),
       roots_in(rest, b, at, area, w, h, reach, links, rates, inlets, f, M.right(held(b, t), all_held(rest, b), all)))

def link_x(k: Game.Link) -> Nat:
  match k:
    case Game.Link{x, y}:
      x

def link_y(k: Game.Link) -> Nat:
  match k:
    case Game.Link{x, y}:
      y

# Two tiles with one anchor overlap.
def same_root(p: B.Tile, q: B.Tile, +e: {root(p) == root(q) : Game.Link}) -> M.Yes(B.overlap(p, q)):
  match p:
    case B.Tile{+pb, +px, +py, pr, pi, pt, pl}:
      match q:
        case B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
          %Equal.cong(Game.Link, Nat, k => link_x(k), Game.Link{px, py}, Game.Link{qx, qy}, e) :
            M.Yes((Nat.is_lt(px, Nat.add(_, B.size(qb))) && Nat.is_lt(_, Nat.add(px, B.size(pb)))) &&
              (Nat.is_lt(py, Nat.add(qy, B.size(qb))) && Nat.is_lt(qy, Nat.add(py, B.size(pb)))))
          %Equal.cong(Game.Link, Nat, k => link_y(k), Game.Link{px, py}, Game.Link{qx, qy}, e) :
            M.Yes((Nat.is_lt(px, Nat.add(px, B.size(qb))) && Nat.is_lt(px, Nat.add(px, B.size(pb)))) &&
              (Nat.is_lt(py, Nat.add(_, B.size(qb))) && Nat.is_lt(_, Nat.add(py, B.size(pb)))))
          four_and(Nat.is_lt(px, Nat.add(px, B.size(qb))), Nat.is_lt(px, Nat.add(px, B.size(pb))),
            Nat.is_lt(py, Nat.add(py, B.size(qb))), Nat.is_lt(py, Nat.add(py, B.size(pb))),
            lt_add(px, B.size(qb), size_pos(qb)), lt_add(px, B.size(pb), size_pos(pb)),
            lt_add(py, B.size(qb), size_pos(qb)), lt_add(py, B.size(pb), size_pos(pb)))

def not_both(-a: Bool, no: M.Yes(Bool.not(a)), yes: M.Yes(a)) -> Empty:
  M.clash(%yes : M.Yes(Bool.not(_)); no)

def root_off(ts: +List<B.Tile>, +p: B.Tile, +e: M.Yes(B.clear_of(ts, p))) -> Off(Game.Link, root(p), roots(ts)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+q, +rest}:
      +no = M.left(Bool.not(B.overlap(p, q)), B.clear_of(rest, p), e)
      (+same => not_both(B.overlap(p, q), no, same_root(p, q, same)),
       root_off(rest, p, M.right(Bool.not(B.overlap(p, q)), B.clear_of(rest, p), e)))

def roots_apart(ts: +List<B.Tile>, +e: M.Yes(B.apart(ts))) -> Distinct(Game.Link, roots(ts)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+p, +rest}:
      (root_off(rest, p, M.left(B.clear_of(rest, p), B.apart(rest), e)),
       roots_apart(rest, M.right(B.clear_of(rest, p), B.apart(rest), e)))

def apart_tails(ts: +List<B.Tile>, +e: M.Yes(B.apart(ts))) -> Tails(B.Tile, x => clear_first(x), ts):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+p, +rest}:
      (M.left(B.clear_of(rest, p), B.apart(rest), e), apart_tails(rest, M.right(B.clear_of(rest, p), B.apart(rest), e)))

# ---- The print within the site ----

def clear_front(xs: +List<B.Tile>, +ys: +List<B.Tile>, +p: B.Tile, +e: M.Yes(B.clear_of(List.append(&2, B.Tile, xs, ys), p))) ->
    M.Yes(B.clear_of(xs, p)):
  match xs:
    case Nil{}:
      {==}
    case Con{+q, +rest}:
      +more = B.clear_of(List.append(&2, B.Tile, rest, ys), p)
      M.joined(Bool.not(B.overlap(p, q)), B.clear_of(rest, p), M.left(Bool.not(B.overlap(p, q)), more, e),
        clear_front(rest, ys, p, M.right(Bool.not(B.overlap(p, q)), more, e)))

def apart_front(xs: +List<B.Tile>, +ys: +List<B.Tile>, +e: M.Yes(B.apart(List.append(&2, B.Tile, xs, ys)))) -> M.Yes(B.apart(xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+p, +rest}:
      +all = List.append(&2, B.Tile, rest, ys)
      M.joined(B.clear_of(rest, p), B.apart(rest), clear_front(rest, ys, p, M.left(B.clear_of(all, p), B.apart(all), e)),
        apart_front(rest, ys, M.right(B.clear_of(all, p), B.apart(all), e)))

def apart_back(xs: +List<B.Tile>, +ys: +List<B.Tile>, +e: M.Yes(B.apart(List.append(&2, B.Tile, xs, ys)))) -> M.Yes(B.apart(ys)):
  match xs:
    case Nil{}:
      e
    case Con{+p, +rest}:
      +all = List.append(&2, B.Tile, rest, ys)
      apart_back(rest, ys, M.right(B.clear_of(all, p), B.apart(all), e))

def shifted(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}

def clear_unshift(ts: +List<B.Tile>, +p: B.Tile, +e: M.Yes(B.clear_of(B.shift(ts), shifted(p)))) -> M.Yes(B.clear_of(ts, p)):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, +links}, +rest}:
      match p:
        case B.Tile{+pb, +px, +py, +pr, +pi, +pt, +pl}:
          +q = {B.Tile{b, x, y, rot, item, to, links} : B.Tile}
          +u = {B.Tile{pb, px, py, pr, pi, pt, pl} : B.Tile}
          M.joined(Bool.not(B.overlap(u, q)), B.clear_of(rest, u),
            M.left(Bool.not(B.overlap(u, q)), B.clear_of(B.shift(rest), shifted(u)), e),
            clear_unshift(rest, u, M.right(Bool.not(B.overlap(u, q)), B.clear_of(B.shift(rest), shifted(u)), e)))

def apart_unshift(ts: +List<B.Tile>, +e: M.Yes(B.apart(B.shift(ts)))) -> M.Yes(B.apart(ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, +links}, +rest}:
      +q = {B.Tile{b, x, y, rot, item, to, links} : B.Tile}
      M.joined(B.clear_of(rest, q), B.apart(rest),
        clear_unshift(rest, q, M.left(B.clear_of(B.shift(rest), shifted(q)), B.apart(B.shift(rest)), e)),
        apart_unshift(rest, M.right(B.clear_of(B.shift(rest), shifted(q)), B.apart(B.shift(rest)), e)))

# ---- What legality says about the ports ----

def sub_add(+a: Nat, +b: Nat) -> {Nat.sub(Nat.add(a, b), a) == b : Nat}:
  match a:
    case 0n:
      match b:
        case 0n:
          {==}
        case 1n+p:
          {==}
    case 1n++p:
      sub_add(p, b)

def tight_in(b: B.Bounds, +at: Nat, +area: Nat, +w: Nat, +h: Nat,
  +f: M.Yes(framed(b, at, area, Nat.add(at, w), Nat.add(at, h)))) ->
    M.Yes(framed(b, at, Nat.mul(w, h), Nat.add(at, w), Nat.add(at, h))):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +R = Nat.add(at, w)
      +T = Nat.add(at, h)
      +full = Nat.mul(Nat.sub(R, at), Nat.sub(T, at))
      +s0 = Nat.is_le(full, area)
      +s1 = Nat.is_le(full, Nat.mul(w, h))
      +a = Nat.is_eq(l, at)
      +c = Nat.is_eq(o, at)
      +d = Nat.is_eq(r, R)
      +g = Nat.is_eq(p, T)
      +f1 = M.right(a, c && (d && (g && s0)), f)
      +f2 = M.right(c, d && (g && s0), f1)
      +f3 = M.right(d, g && s0, f2)
      M.joined(a, c && (d && (g && s1)), M.left(a, c && (d && (g && s0)), f),
        M.joined(c, d && (g && s1), M.left(c, d && (g && s0), f1),
          M.joined(d, g && s1, M.left(d, g && s0, f2),
            M.joined(g, s1, M.left(g, s0, f3),
              (%Equal.sym(Nat, Nat.sub(R, at), w, sub_add(at, w)) : M.Yes(Nat.is_le(Nat.mul(_, Nat.sub(T, at)), Nat.mul(w, h)))
               %Equal.sym(Nat, Nat.sub(T, at), h, sub_add(at, h)) : M.Yes(Nat.is_le(Nat.mul(w, _), Nat.mul(w, h)))
               A.le_refl(Nat.mul(w, h)))))))

def in_prints(+ts: +List<B.Tile>, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +inlets: Nat, +f: M.Yes(framed(B.bounds(ts), at, area, Nat.add(at, w), Nat.add(at, h))),
  +n: M.Yes(all_neat(ts, links, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h)))),
  +real: M.Yes(B.all_modelled(ts)), +sep: M.Yes(B.apart(ts))) ->
    F.In(+List<B.Tile>, ts, prints(Zone{at, w, h, reach, links, rates, inlets})):
  +z = {Zone{at, w, h, reach, links, rates, inlets} : Zone}
  +len = List.length(&2, Game.Link, places(z))
  in_sift(~Zone, ~(+List<B.Tile>), ~tight, z, ts, packs(~B.Tile, ~clear_first, len, palette(z)),
    tight_in(B.bounds(ts), at, area, w, h, f),
    in_packs(~B.Tile, ~clear_first, ts, len, palette(z),
      F.within(B.Tile, ts, len, palette(z),
        (%roots_length(ts) : M.Yes(Nat.is_le(_, len))
         short(Game.Link, roots(ts), places(z),
           roots_in(ts, B.bounds(ts), at, area, w, h, reach, links, rates, inlets, f, in_bounds(ts)), roots_apart(ts, sep))),
        tiles_in(ts, B.bounds(ts), at, area, w, h, reach, links, rates, inlets, f, in_bounds(ts), n, real)),
      apart_tails(ts, sep)))

# Inlets

def inlet_facts(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate,
  +e: M.Yes(B.inlet_at(s, b, x, y, from, item, rate))) -> M.Yes(some_spot(s)) & M.Yes(B.is_input(item)):
  match s:
    case None{}:
      Empty.absurd(M.Yes(False{}) & M.Yes(B.is_input(item)), M.clash(e))
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, links}}}:
      +out = B.looks_out(b, x, y, from)
      +in = B.is_input(item)
      +le = Rate.is_le(rate, B.carries(blk))
      ({==}, M.left(in, le, M.right(out, in && le, M.right(B.is_port(blk), out && (in && le), e))))

def inlet_here(+ts: +List<B.Tile>, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +inlets: Nat, +f: M.Yes(framed(B.bounds(ts), at, area, Nat.add(at, w), Nat.add(at, h))),
  +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, known: M.Yes(rate_in(rates, rate)),
  p: M.Yes(some_spot(B.find(ts, 0n, x, y))) & M.Yes(B.is_input(item))) ->
    F.In(P.Inlet, P.Inlet{x, y, from, item, rate}, all_inlets(Zone{at, w, h, reach, links, rates, inlets})):
  (spot, input) = p
  in_all_inlets(Zone{at, w, h, reach, links, rates, inlets}, x, y, from, item, rate,
    box_places(B.bounds(ts), at, area, w, h, reach, links, rates, inlets, x, y, f,
      found_box(ts, 0n, x, y, B.bounds(ts), in_bounds(ts), spot)), input, known)

def inlets_in(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +inlets: Nat, +f: M.Yes(framed(B.bounds(ts), at, area, Nat.add(at, w), Nat.add(at, h))),
  +ok: M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))), +known: M.Yes(rates_in(ins, rates))) ->
    F.All(P.Inlet, all_inlets(Zone{at, w, h, reach, links, rates, inlets}), ins):
  match ins:
    case Nil{}:
      Unit{}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +b = B.bounds(ts)
      +one = B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate)
      (inlet_here(ts, at, area, w, h, reach, links, rates, inlets, f, x, y, from, item, rate,
        M.left(rate_in(rates, rate), rates_in(rest, rates), known),
        inlet_facts(B.find(ts, 0n, x, y), b, x, y, from, item, rate, M.left(one, B.inlets_ok(rest, ts, b), ok))),
       inlets_in(rest, ts, at, area, w, h, reach, links, rates, inlets, f, M.right(one, B.inlets_ok(rest, ts, b), ok),
        M.right(rate_in(rates, rate), rates_in(rest, rates), known)))

def count_one(+item: M.Item, +c: Nat, +s: Nat, -n: Nat, e: {n == Nat.add(c, s) : Nat}, input: M.Yes(B.is_input(item))) ->
    {1n+n == Nat.add(Nat.add(M.ones(M.same_item(item, M.Coal{})), c), Nat.add(M.ones(M.same_item(item, M.Sand{})), s)) : Nat}:
  match item:
    case M.Coal{}:
      A.succ_cong(n, Nat.add(c, s), e)
    case M.Sand{}:
      %Equal.sym(Nat, Nat.add(c, 1n+s), 1n+Nat.add(c, s), A.add_succ(c, s)) : {1n+n == _ : Nat}
      A.succ_cong(n, Nat.add(c, s), e)
    case M.Silicon{}:
      Empty.absurd({1n+n == Nat.add(Nat.add(0n, c), Nat.add(0n, s)) : Nat}, M.clash(input))

def snd_input(-a: Bool, -item: M.Item, p: M.Yes(a) & M.Yes(B.is_input(item))) -> M.Yes(B.is_input(item)):
  (x, y) = p
  y

# Every inlet brings coal or sand.
def inlets_count(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +ok: M.Yes(B.inlets_ok(ins, ts, b))) ->
    {List.length(&2, P.Inlet, ins) == Nat.add(B.inlets_of(ins, M.Coal{}), B.inlets_of(ins, M.Sand{})) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +one = B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate)
      count_one(item, B.inlets_of(rest, M.Coal{}), B.inlets_of(rest, M.Sand{}), List.length(&2, P.Inlet, rest),
        inlets_count(rest, ts, b, M.right(one, B.inlets_ok(rest, ts, b), ok)),
        snd_input(some_spot(B.find(ts, 0n, x, y)), item,
          inlet_facts(B.find(ts, 0n, x, y), b, x, y, from, item, rate, M.left(one, B.inlets_ok(rest, ts, b), ok))))

def turn_product(+c: Nat, +k: Nat, +d: Nat) -> {Nat.mul(c, Nat.mul(k, d)) == Nat.mul(k, Nat.mul(c, d)) : Nat}:
  %A.mul_assoc(c, k, d) : {_ == Nat.mul(k, Nat.mul(c, d)) : Nat}
  %A.mul_assoc(k, c, d) : {Nat.mul(Nat.mul(c, k), d) == _ : Nat}
  Equal.cong(Nat, Nat, x => Nat.mul(x, d), Nat.mul(c, k), Nat.mul(k, c), A.mul_comm(c, k))

# Rule P10 for a share of the supply bounds the inlets by the whole supply.
def minimal_most(c: Nat, +r: Rate.Rate, +e: Nat, +m: M.Yes(B.minimal(c, M.share(r, e)))) -> M.Yes(Nat.is_le(c, most_inlets(r))):
  match c:
    case 0n:
      Empty.absurd(M.Yes(Nat.is_le(0n, most_inlets(r))), M.clash(m))
    case 1n++k:
      match r:
        case Rate.Rate{+n, +p}:
          +D = {1n+Nat.add(p, Nat.mul(e, 1n+p)) : Nat}
          O.le_div(k, Nat.mul(30n, 1n+p), n, A.mul_pos(30n, 1n+p, {==}, {==}),
            (%Equal.sym(Nat, Nat.mul(k, Nat.mul(30n, 1n+p)), Nat.mul(30n, Nat.mul(k, 1n+p)), turn_product(k, 30n, 1n+p)) :
              M.Yes(Nat.is_le(_, n))
             A.le_trans(Nat.mul(30n, Nat.mul(k, 1n+p)), Nat.mul(30n, Nat.mul(k, D)), n,
               A.mul_le_mul_l(30n, Nat.mul(k, 1n+p), Nat.mul(k, D),
                 A.mul_le_mul_l(k, 1n+p, D, A.le_add_r(p, Nat.mul(e, 1n+p)))),
               A.lt_le(Nat.mul(30n, Nat.mul(k, D)), n, m))))

def in_inlet_lists(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +coal: Rate.Rate, +sand: Rate.Rate, +e: Nat,
  +f: M.Yes(framed(B.bounds(ts), at, area, Nat.add(at, w), Nat.add(at, h))),
  +ok: M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))), +known: M.Yes(rates_in(ins, rates)),
  mc: M.Yes(B.minimal(B.inlets_of(ins, M.Coal{}), M.share(coal, e))),
  ms: M.Yes(B.minimal(B.inlets_of(ins, M.Sand{}), M.share(sand, e)))) ->
    F.In(+List<P.Inlet>, ins, inlet_lists(Zone{at, w, h, reach, links, rates, Nat.add(most_inlets(coal), most_inlets(sand))})):
  +most = Nat.add(most_inlets(coal), most_inlets(sand))
  +us = all_inlets(Zone{at, w, h, reach, links, rates, most})
  F.in_lists(~P.Inlet, ins, most, us, F.within(P.Inlet, ins, most, us,
    (%Equal.sym(Nat, List.length(&2, P.Inlet, ins), Nat.add(B.inlets_of(ins, M.Coal{}), B.inlets_of(ins, M.Sand{})),
        inlets_count(ins, ts, B.bounds(ts), ok)) : M.Yes(Nat.is_le(_, most))
     A.add_le_add(B.inlets_of(ins, M.Coal{}), most_inlets(coal), B.inlets_of(ins, M.Sand{}), most_inlets(sand),
       minimal_most(B.inlets_of(ins, M.Coal{}), coal, e, mc), minimal_most(B.inlets_of(ins, M.Sand{}), sand, e, ms))),
    inlets_in(ins, ts, at, area, w, h, reach, links, rates, most, f, ok, known)))

# Outlets: two alike would put two sinks on one tile outside.

def hop(direct: Bool) -> Nat:
  match direct:
    case True{}:
      1n
    case False{}:
      2n

def sink_of(+ts: +List<B.Tile>, o: P.Outlet) -> B.Tile:
  match o:
    case P.Outlet{+x, +y, +dir}:
      B.outside(B.Void{}, B.ahead(4n+x, 4n+y, dir, hop(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), dir))), dir, None{})

def sinks(outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> +List<B.Tile>:
  match outs:
    case Nil{}:
      Nil{}
    case Con{o, rest}:
      sink_of(ts, o) <> sinks(rest, ts)

def drained(direct: Bool, -x: Nat, -y: Nat, -dir: Game.Rot, r: B.Drains) ->
    {B.voids_of(B.drain(direct, x, y, dir, r)) ==
      B.outside(B.Void{}, B.ahead(x, y, dir, hop(direct)), dir, None{}) <> B.voids_of(r) : +List<B.Tile>}:
  match direct:
    case True{}:
      match r:
        case B.Drains{es, vs}:
          {==}
    case False{}:
      match r:
        case B.Drains{es, vs}:
          {==}

def sinks_are(outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> {B.voids_of(B.drains(outs, ts)) == sinks(outs, ts) : +List<B.Tile>}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      %sinks_are(rest, ts) : {B.voids_of(B.drains(P.Outlet{x, y, dir} <> rest, ts)) == sink_of(ts, P.Outlet{x, y, dir}) <> _ : +List<B.Tile>}
      drained(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, B.drains(rest, ts))

def outlet_off(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +o: P.Outlet, +e: M.Yes(B.clear_of(sinks(outs, ts), sink_of(ts, o)))) ->
    Off(P.Outlet, o, outs):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+p, +rest}:
      +hit = B.overlap(sink_of(ts, o), sink_of(ts, p))
      +more = B.clear_of(sinks(rest, ts), sink_of(ts, o))
      (+same => not_both(hit, M.left(Bool.not(hit), more, e), same_root(sink_of(ts, o), sink_of(ts, p),
        Equal.cong(P.Outlet, Game.Link, q => root(sink_of(ts, q)), o, p, same))),
       outlet_off(rest, ts, o, M.right(Bool.not(hit), more, e)))

def outlets_apart(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +e: M.Yes(B.apart(sinks(outs, ts)))) -> Distinct(P.Outlet, outs):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+o, +rest}:
      +one = B.clear_of(sinks(rest, ts), sink_of(ts, o))
      (outlet_off(rest, ts, o, M.left(one, B.apart(sinks(rest, ts)), e)),
       outlets_apart(rest, ts, M.right(one, B.apart(sinks(rest, ts)), e)))

def rot_sound(a: Game.Rot, b: Game.Rot, e: M.Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(e))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(e))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(e))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(e))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(e))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(e))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(e))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(e))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(e))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(e))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(e))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(e))
    case Game.South{} Game.South{}:
      {==}

def outlet_sound(a: P.Outlet, b: P.Outlet, +e: M.Yes(same_outlet(a, b))) -> {a == b : P.Outlet}:
  match a b:
    case P.Outlet{+x, +y, +d} P.Outlet{+u, +v, +r}:
      +e1 = M.right(Nat.is_eq(x, u), Nat.is_eq(y, v) && P.same_rot(d, r), e)
      %A.eq_of_is_eq(x, u, M.left(Nat.is_eq(x, u), Nat.is_eq(y, v) && P.same_rot(d, r), e)) :
        {P.Outlet{x, y, d} == P.Outlet{_, v, r} : P.Outlet}
      %A.eq_of_is_eq(y, v, M.left(Nat.is_eq(y, v), P.same_rot(d, r), e1)) : {P.Outlet{x, y, d} == P.Outlet{x, _, r} : P.Outlet}
      %rot_sound(d, r, M.right(Nat.is_eq(y, v), P.same_rot(d, r), e1)) : {P.Outlet{x, y, d} == P.Outlet{x, y, _} : P.Outlet}
      {==}

def new_step(+p: P.Outlet, +o: P.Outlet, -rest: Bool, ne: {o == p : P.Outlet} -> Empty,
  t: M.Yes(same_outlet(p, o)) | {same_outlet(p, o) == False{} : Bool}, more: M.Yes(Bool.not(rest))) ->
    M.Yes(Bool.not(same_outlet(p, o) || rest)):
  match t:
    case Inl{+y}:
      Empty.absurd(M.Yes(Bool.not(same_outlet(p, o) || rest)), ne(Equal.sym(P.Outlet, p, o, outlet_sound(p, o, y))))
    case Inr{n}:
      %Equal.sym(Bool, same_outlet(p, o), False{}, n) : M.Yes(Bool.not(_ || rest))
      more

def outlet_new(rest: +List<P.Outlet>, +o: P.Outlet, off: Off(P.Outlet, o, rest)) -> M.Yes(Bool.not(outlet_in(rest, o))):
  match rest:
    case Nil{}:
      {==}
    case Con{+p, +more}:
      (ne, others) = off
      new_step(p, o, outlet_in(more, o), ne, F.cases(same_outlet(p, o)), outlet_new(more, o, others))

def outlet_tails(outs: +List<P.Outlet>, d: Distinct(P.Outlet, outs)) -> Tails(P.Outlet, x => new_outlet(x), outs):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+o, +rest}:
      (off, more) = d
      (outlet_new(rest, o, off), outlet_tails(rest, more))

def outlet_spot(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot, e: M.Yes(B.outlet_at(s, b, x, y, dir))) ->
    M.Yes(some_spot(s)):
  match s:
    case None{}:
      e
    case Some{v}:
      {==}

def outlets_in(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +inlets: Nat, +f: M.Yes(framed(B.bounds(ts), at, area, Nat.add(at, w), Nat.add(at, h))),
  +ok: M.Yes(B.outlets_ok(outs, ts, B.bounds(ts)))) ->
    F.All(P.Outlet, all_outlets(Zone{at, w, h, reach, links, rates, inlets}), outs):
  match outs:
    case Nil{}:
      Unit{}
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      +b = B.bounds(ts)
      +one = B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir)
      (in_all_outlets(Zone{at, w, h, reach, links, rates, inlets}, x, y, dir,
        box_places(b, at, area, w, h, reach, links, rates, inlets, x, y, f,
          found_box(ts, 0n, x, y, b, in_bounds(ts),
            outlet_spot(B.find(ts, 0n, x, y), b, x, y, dir, M.left(one, B.outlets_ok(rest, ts, b), ok))))),
       outlets_in(rest, ts, at, area, w, h, reach, links, rates, inlets, f, M.right(one, B.outlets_ok(rest, ts, b), ok)))

def in_outlet_lists(+outs: +List<P.Outlet>, +ts: +List<B.Tile>, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat,
  +links: Nat, +rates: +List<Rate.Rate>, +inlets: Nat,
  +f: M.Yes(framed(B.bounds(ts), at, area, Nat.add(at, w), Nat.add(at, h))),
  +ok: M.Yes(B.outlets_ok(outs, ts, B.bounds(ts))), +far: M.Yes(B.apart(sinks(outs, B.shift(ts))))) ->
    F.In(+List<P.Outlet>, outs, outlet_lists(Zone{at, w, h, reach, links, rates, inlets})):
  +us = all_outlets(Zone{at, w, h, reach, links, rates, inlets})
  in_packs(~P.Outlet, ~new_outlet, outs, List.length(&2, P.Outlet, us), us,
    F.within(P.Outlet, outs, List.length(&2, P.Outlet, us), us,
      short(P.Outlet, outs, us, outlets_in(outs, ts, at, area, w, h, reach, links, rates, inlets, f, ok),
        outlets_apart(outs, B.shift(ts), far)),
      outlets_in(outs, ts, at, area, w, h, reach, links, rates, inlets, f, ok)),
    outlet_tails(outs, outlets_apart(outs, B.shift(ts), far)))

# The nodes that the grid links to.

def at_self(+x: Nat, +y: Nat) -> M.Yes(P.at(x, y, Game.Link{x, y})):
  M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y))

def nor_left(a: Bool, -b: Bool, e: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(a)):
  match a:
    case True{}:
      e
    case False{}:
      {==}

def nor_right(a: Bool, -b: Bool, e: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(b)):
  match a:
    case True{}:
      Empty.absurd(M.Yes(Bool.not(b)), M.clash(e))
    case False{}:
      e

def link_off(ks: +List<Game.Link>, +x: Nat, +y: Nat, +e: M.Yes(Bool.not(P.listed(ks, x, y)))) -> Off(Game.Link, Game.Link{x, y}, ks):
  match ks:
    case Nil{}:
      Unit{}
    case Con{+k, +rest}:
      +no = nor_left(P.at(x, y, k), P.listed(rest, x, y), e)
      (+same => not_both(P.at(x, y, k), no, %same : M.Yes(P.at(x, y, _)); at_self(x, y)),
       link_off(rest, x, y, nor_right(P.at(x, y, k), P.listed(rest, x, y), e)))

def grid_distinct(ks: +List<Game.Link>, +e: M.Yes(P.distinct(ks))) -> Distinct(Game.Link, ks):
  match ks:
    case Nil{}:
      Unit{}
    case Con{Game.Link{+x, +y}, +rest}:
      +new = Bool.not(P.listed(rest, x, y))
      (link_off(rest, x, y, M.left(new, P.distinct(rest), e)), grid_distinct(rest, M.right(new, P.distinct(rest), e)))

def grid_tails(ks: +List<Game.Link>, +e: M.Yes(P.distinct(ks))) -> Tails(Game.Link, x => new_link(x), ks):
  match ks:
    case Nil{}:
      Unit{}
    case Con{Game.Link{+x, +y}, +rest}:
      +new = Bool.not(P.listed(rest, x, y))
      (M.left(new, P.distinct(rest), e), grid_tails(rest, M.right(new, P.distinct(rest), e)))

def node_spot(s: Maybe<&2, B.Spot>, e: M.Yes(B.is_some(B.is_node_spot(s)))) -> M.Yes(some_spot(s)):
  match s:
    case None{}:
      e
    case Some{v}:
      {==}

def grid_in(ks: +List<Game.Link>, +ts: +List<B.Tile>, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +inlets: Nat, +f: M.Yes(framed(B.bounds(ts), at, area, Nat.add(at, w), Nat.add(at, h))),
  +ok: M.Yes(B.all_nodes(ks, ts))) -> F.All(Game.Link, places(Zone{at, w, h, reach, links, rates, inlets}), ks):
  match ks:
    case Nil{}:
      Unit{}
    case Con{Game.Link{+x, +y}, +rest}:
      +one = B.is_some(B.is_node_spot(B.find(ts, 0n, x, y)))
      (box_places(B.bounds(ts), at, area, w, h, reach, links, rates, inlets, x, y, f,
        found_box(ts, 0n, x, y, B.bounds(ts), in_bounds(ts),
          node_spot(B.find(ts, 0n, x, y), M.left(one, B.all_nodes(rest, ts), ok)))),
       grid_in(rest, ts, at, area, w, h, reach, links, rates, inlets, f, M.right(one, B.all_nodes(rest, ts), ok)))

def in_grids(+ks: +List<Game.Link>, +ts: +List<B.Tile>, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +inlets: Nat, +f: M.Yes(framed(B.bounds(ts), at, area, Nat.add(at, w), Nat.add(at, h))),
  +ok: M.Yes(B.all_nodes(ks, ts)), +sep: M.Yes(P.distinct(ks))) ->
    F.In(+List<Game.Link>, ks, grids(Zone{at, w, h, reach, links, rates, inlets})):
  +us = places(Zone{at, w, h, reach, links, rates, inlets})
  in_packs(~Game.Link, ~new_link, ks, List.length(&2, Game.Link, us), us,
    F.within(Game.Link, ks, List.length(&2, Game.Link, us), us,
      short(Game.Link, ks, us, grid_in(ks, ts, at, area, w, h, reach, links, rates, inlets, f, ok), grid_distinct(ks, sep)),
      grid_in(ks, ts, at, area, w, h, reach, links, rates, inlets, f, ok)), grid_tails(ks, sep))

# ---- The list is complete ----

def spread_to(b: B.Bounds, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +x: Nat, +y: Nat,
  +f: M.Yes(framed(b, at, area, Nat.add(at, w), Nat.add(at, h))), +i: M.Yes(in_box(b, x, y))) ->
    M.Yes(Nat.is_lt(at, Nat.add(at, w)) && Nat.is_lt(at, Nat.add(at, h))):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +R = Nat.add(at, w)
      +T = Nat.add(at, h)
      +small = Nat.is_le(Nat.mul(Nat.sub(R, at), Nat.sub(T, at)), area)
      +f1 = M.right(Nat.is_eq(l, at), Nat.is_eq(o, at) && (Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small)), f)
      +f2 = M.right(Nat.is_eq(o, at), Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small), f1)
      +f3 = M.right(Nat.is_eq(r, R), Nat.is_eq(p, T) && small, f2)
      +i1 = M.left(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      +i2 = M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      M.joined(Nat.is_lt(at, R), Nat.is_lt(at, T),
        (%A.eq_of_is_eq(l, at, M.left(Nat.is_eq(l, at), Nat.is_eq(o, at) && (Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small)), f)) :
          M.Yes(Nat.is_lt(_, R))
         %A.eq_of_is_eq(r, R, M.left(Nat.is_eq(r, R), Nat.is_eq(p, T) && small, f2)) : M.Yes(Nat.is_lt(l, _))
         A.le_lt_trans(l, x, r, M.left(Nat.is_le(l, x), Nat.is_le(o, y), i1), M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))),
        (%A.eq_of_is_eq(o, at, M.left(Nat.is_eq(o, at), Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small), f1)) :
          M.Yes(Nat.is_lt(_, T))
         %A.eq_of_is_eq(p, T, M.left(Nat.is_eq(p, T), small, f3)) : M.Yes(Nat.is_lt(o, _))
         A.le_lt_trans(o, y, p, M.right(Nat.is_le(l, x), Nat.is_le(o, y), i1), M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))))

# A print with a smelter has a tile, so its box has both sides positive.
def wide(ts: +List<B.Tile>, +at: Nat, +area: Nat, +w: Nat, +h: Nat, some: M.Yes(Nat.is_lt(0n, B.smelters(ts))),
  +f: M.Yes(framed(B.bounds(ts), at, area, Nat.add(at, w), Nat.add(at, h)))) ->
    M.Yes(Nat.is_lt(at, Nat.add(at, w)) && Nat.is_lt(at, Nat.add(at, h))):
  match ts:
    case Nil{}:
      Empty.absurd(M.Yes(Nat.is_lt(at, Nat.add(at, w)) && Nat.is_lt(at, Nat.add(at, h))), M.clash(some))
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +ks}, +rest}:
      +t = {B.Tile{k, x, y, rot, item, to, ks} : B.Tile}
      +b = B.bounds(t <> rest)
      spread_to(b, at, area, w, h, x, y, f,
        held_box(b, k, x, y, rot, item, to, ks, M.left(held(b, t), all_held(rest, b), in_bounds(t <> rest))))

def pos_side(+at: Nat, w: Nat, e: M.Yes(Nat.is_lt(at, Nat.add(at, w)))) -> Pos(w):
  match w:
    case 0n:
      Empty.absurd(Pos(0n), F.clash(Nat.is_lt(at, at), A.lt_irrefl(at),
        %A.add_zero(at) : M.Yes(Nat.is_lt(at, _)); e))
    case 1n+p:
      {==}

def framed_area(b: B.Bounds, +at: Nat, +area: Nat, +w: Nat, +h: Nat,
  +f: M.Yes(framed(b, at, area, Nat.add(at, w), Nat.add(at, h)))) -> M.Yes(Nat.is_le(Nat.mul(w, h), area)):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +R = Nat.add(at, w)
      +T = Nat.add(at, h)
      +small = Nat.is_le(Nat.mul(Nat.sub(R, at), Nat.sub(T, at)), area)
      +f1 = M.right(Nat.is_eq(l, at), Nat.is_eq(o, at) && (Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small)), f)
      +f2 = M.right(Nat.is_eq(o, at), Nat.is_eq(r, R) && (Nat.is_eq(p, T) && small), f1)
      +f3 = M.right(Nat.is_eq(r, R), Nat.is_eq(p, T) && small, f2)
      %sub_add(at, w) : M.Yes(Nat.is_le(Nat.mul(_, h), area))
      %sub_add(at, h) : M.Yes(Nat.is_le(Nat.mul(Nat.sub(R, at), _), area))
      M.right(Nat.is_eq(p, T), small, f3)

def in_shapes(+area: Nat, +w: Nat, +h: Nat, +pw: Pos(w), +ph: Pos(h), +le: M.Yes(Nat.is_le(Nat.mul(w, h), area))) ->
    F.In(F.Both(Nat, Nat), (w, h), shapes(area)):
  in_sift(~Nat, ~F.Both(Nat, Nat), ~small, area, (w, h), F.pairs(Nat, Nat, F.below(1n+area), F.below(1n+area)), le,
    F.in_pairs(Nat, Nat, w, h, F.below(1n+area), F.below(1n+area),
      F.in_below(1n+area, w, A.le_lt_trans(w, area, 1n+area, A.le_trans(w, Nat.mul(w, h), area, A.le_mul_r(w, h, ph), le), A.lt_succ(area))),
      F.in_below(1n+area, h, A.le_lt_trans(h, area, 1n+area, A.le_trans(h, Nat.mul(w, h), area, A.le_mul_l(w, h, pw), le), A.lt_succ(area)))))

# The facts of Blocks.ports_ok that the list needs.
def in_designs_at(+wanted: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate, +e: Nat, +at: Nat, +area: Nat, +reach: Nat,
  +links: Nat, +rates: +List<Rate.Rate>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +grid: +List<Game.Link>,
  +yes: M.Yes(fits(Class{at, area, reach, links, rates}, B.Design{B.Layout{Nat.add(at, w), Nat.add(at, h), ts}, ins, outs, grid})),
  +ok: M.Yes(B.legal(B.Design{B.Layout{Nat.add(at, w), Nat.add(at, h), ts}, ins, outs, grid},
    M.split(Rate.Request{wanted, coal, sand}, e)))) ->
    F.In(B.Design, B.Design{B.Layout{Nat.add(at, w), Nat.add(at, h), ts}, ins, outs, grid},
      designs(Rate.Request{wanted, coal, sand}, Class{at, area, reach, links, rates})):
  +d = {B.Design{B.Layout{Nat.add(at, w), Nat.add(at, h), ts}, ins, outs, grid} : B.Design}
  +q = {M.split(Rate.Request{wanted, coal, sand}, e) : Rate.Request}
  +c = {Class{at, area, reach, links, rates} : Class}
  +most = Nat.add(most_inlets(coal), most_inlets(sand))
  +z = {Zone{at, w, h, reach, links, rates, most} : Zone}
  +b = B.bounds(ts)
  +X = Nat.add(reach, Nat.add(at, w))
  +Y = Nat.add(reach, Nat.add(at, h))
  +g0 = framed(b, at, area, Nat.add(at, w), Nat.add(at, h))
  +g1 = all_neat(ts, links, X, Y)
  +g2 = rates_in(ins, rates)
  +f = {M.left(g0, g1 && (g2 && fed(ins)), yes) : M.Yes(g0)}
  +n = {M.left(g1, g2 && fed(ins), M.right(g0, g1 && (g2 && fed(ins)), yes)) : M.Yes(g1)}
  +known = {M.left(g2, fed(ins), M.right(g1, g2 && fed(ins), M.right(g0, g1 && (g2 && fed(ins)), yes))) : M.Yes(g2)}
  +pl = {M.left(B.placed(d), B.ports_ok(d, q), ok) : M.Yes(B.placed(d))}
  +po = {M.right(B.placed(d), B.ports_ok(d, q), ok) : M.Yes(B.ports_ok(d, q))}
  +real = {M.left(B.all_modelled(ts), B.apart(B.places_of(B.site(d))), pl) : M.Yes(B.all_modelled(ts))}
  +site = {M.right(B.all_modelled(ts), B.apart(B.places_of(B.site(d))), pl) : M.Yes(B.apart(B.places_of(B.site(d))))}
  +us = B.shift(ts)
  +ld = B.leads(ins, us, B.tlen(us))
  +dr = B.drains(outs, us)
  +t3 = List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))
  +t2 = List.append(&2, B.Tile, B.drain_extra(dr), t3)
  +t1 = List.append(&2, B.Tile, B.extra_of(ld), t2)
  +sep = apart_unshift(ts, apart_front(us, t1, site))
  +voids = apart_back(B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr), apart_back(B.drain_extra(dr), t3,
    apart_back(B.extra_of(ld), t2, apart_back(us, t1, site))))
  +far = {(%sinks_are(outs, us) : M.Yes(B.apart(_)); voids) : M.Yes(B.apart(sinks(outs, us)))}
  +c1 = Nat.is_lt(0n, B.smelters(ts))
  +c2 = B.some_outlet(outs)
  +c3 = B.inlets_ok(ins, ts, b)
  +c4 = B.outlets_ok(outs, ts, b)
  +c5 = Rate.is_le(P.total(ins, M.Coal{}), M.share(coal, e))
  +c6 = Rate.is_le(P.total(ins, M.Sand{}), M.share(sand, e))
  +c7 = B.minimal(B.inlets_of(ins, M.Coal{}), M.share(coal, e))
  +c8 = B.minimal(B.inlets_of(ins, M.Sand{}), M.share(sand, e))
  +c9 = B.some_link(grid)
  +c10 = P.distinct(grid)
  +c11 = B.all_nodes(grid, ts)
  +p1 = M.right(B.box_ok(b), c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))))))), po)
  +p2 = M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))))), p1)
  +p3 = M.right(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))))), p2)
  +p4 = M.right(c3, c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))), p3)
  +p5 = M.right(c4, c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))), p4)
  +p6 = M.right(c5, c6 && (c7 && (c8 && (c9 && (c10 && c11)))), p5)
  +p7 = M.right(c6, c7 && (c8 && (c9 && (c10 && c11))), p6)
  +p8 = M.right(c7, c8 && (c9 && (c10 && c11)), p7)
  +p9 = M.right(c8, c9 && (c10 && c11), p8)
  +p10 = M.right(c9, c10 && c11, p9)
  +open = wide(ts, at, area, w, h, M.left(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))))), p1), f)
  +s1 = Nat.is_lt(at, Nat.add(at, w))
  +s2 = Nat.is_lt(at, Nat.add(at, h))
  F.in_flat_map(~F.Both(Class, Nat), ~F.Both(Nat, Nat), ~B.Design, ~(+p => +s => in_zone(zone_of(p, s))), (c, most),
    (w, h), d, shapes(area),
    in_shapes(area, w, h, pos_side(at, w, M.left(s1, s2, open)), pos_side(at, h, M.right(s1, s2, open)), framed_area(b, at, area, w, h, f)),
    F.in_map(~Zone, ~F.Both(+List<B.Tile>, Ports()), ~B.Design, ~design_of, z, (ts, (ins, (outs, grid))),
      F.pairs(+List<B.Tile>, Ports(), prints(z), port_lists(z)),
      F.in_pairs(+List<B.Tile>, Ports(), ts, (ins, (outs, grid)), prints(z), port_lists(z),
        in_prints(ts, at, area, w, h, reach, links, rates, most, f, n, real, sep),
        F.in_pairs(+List<P.Inlet>, Outside(), ins, (outs, grid), inlet_lists(z), outsides(z),
          in_inlet_lists(ins, ts, at, area, w, h, reach, links, rates, coal, sand, e, f,
            M.left(c3, c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))), p3), known,
            M.left(c7, c8 && (c9 && (c10 && c11)), p7), M.left(c8, c9 && (c10 && c11), p8)),
          F.in_pairs(+List<P.Outlet>, +List<Game.Link>, outs, grid, outlet_lists(z), grids(z),
            in_outlet_lists(outs, ts, at, area, w, h, reach, links, rates, most, f,
              M.left(c4, c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))), p4), far),
            in_grids(grid, ts, at, area, w, h, reach, links, rates, most, f, M.right(c10, c11, p10), M.left(c10, c11, p10)))))))

# The tight box starts before it ends.
def ordered(b: B.Bounds) -> Bool:
  match b:
    case B.Bounds{l, o, r, p}:
      Nat.is_le(l, r) && Nat.is_le(o, p)

def box_ordered(b: B.Bounds, +x: Nat, +y: Nat, +i: M.Yes(in_box(b, x, y))) -> M.Yes(ordered(b)):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +i1 = M.left(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      +i2 = M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      M.joined(Nat.is_le(l, r), Nat.is_le(o, p),
        A.le_trans(l, x, r, M.left(Nat.is_le(l, x), Nat.is_le(o, y), i1), A.lt_le(x, r, M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))),
        A.le_trans(o, y, p, M.right(Nat.is_le(l, x), Nat.is_le(o, y), i1), A.lt_le(y, p, M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))))

def bounds_ordered(ts: +List<B.Tile>) -> M.Yes(ordered(B.bounds(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +ks}, +rest}:
      +t = {B.Tile{k, x, y, rot, item, to, ks} : B.Tile}
      +b = B.bounds(t <> rest)
      box_ordered(b, x, y, held_box(b, k, x, y, rot, item, to, ks, M.left(held(b, t), all_held(rest, b), in_bounds(t <> rest))))

def header_right(b: B.Bounds, +at: Nat, +area: Nat, +w: Nat, +h: Nat, +f: M.Yes(framed(b, at, area, w, h)), +o: M.Yes(ordered(b))) ->
    M.Yes(Nat.is_le(at, w) && Nat.is_le(at, h)):
  match b:
    case B.Bounds{+l, +m, +r, +p}:
      +small = Nat.is_le(Nat.mul(Nat.sub(w, at), Nat.sub(h, at)), area)
      +f1 = M.right(Nat.is_eq(l, at), Nat.is_eq(m, at) && (Nat.is_eq(r, w) && (Nat.is_eq(p, h) && small)), f)
      +f2 = M.right(Nat.is_eq(m, at), Nat.is_eq(r, w) && (Nat.is_eq(p, h) && small), f1)
      +f3 = M.right(Nat.is_eq(r, w), Nat.is_eq(p, h) && small, f2)
      M.joined(Nat.is_le(at, w), Nat.is_le(at, h),
        (%A.eq_of_is_eq(l, at, M.left(Nat.is_eq(l, at), Nat.is_eq(m, at) && (Nat.is_eq(r, w) && (Nat.is_eq(p, h) && small)), f)) :
          M.Yes(Nat.is_le(_, w))
         %A.eq_of_is_eq(r, w, M.left(Nat.is_eq(r, w), Nat.is_eq(p, h) && small, f2)) : M.Yes(Nat.is_le(l, _))
         M.left(Nat.is_le(l, r), Nat.is_le(m, p), o)),
        (%A.eq_of_is_eq(m, at, M.left(Nat.is_eq(m, at), Nat.is_eq(r, w) && (Nat.is_eq(p, h) && small), f1)) :
          M.Yes(Nat.is_le(_, h))
         %A.eq_of_is_eq(p, h, M.left(Nat.is_eq(p, h), small, f3)) : M.Yes(Nat.is_le(m, _))
         M.right(Nat.is_le(l, r), Nat.is_le(m, p), o)))

# Every legal design of the class is in the list, for any share of the supply.
law in_designs:
  for q: Rate.Request
  for c: Class
  for d: B.Design
  for +e: Nat
  for +yes: M.Yes(fits(c, d))
  for +ok: M.Yes(B.legal(d, M.split(q, e)))
  F.In(B.Design, d, designs(q, c))

def in_designs(q, c, d, e, yes, ok):
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      match c:
        case Class{+at, +area, +reach, +links, +rates}:
          match d:
            case B.Design{B.Layout{+w, +h, +ts}, +ins, +outs, +grid}:
              +b = B.bounds(ts)
              +g = all_neat(ts, links, Nat.add(reach, w), Nat.add(reach, h)) && (rates_in(ins, rates) && fed(ins))
              +le = header_right(b, at, area, w, h, M.left(framed(b, at, area, w, h), g, yes), bounds_ordered(ts))
              +ew = A.add_sub_of_le(at, w, M.left(Nat.is_le(at, w), Nat.is_le(at, h), le))
              +eh = A.add_sub_of_le(at, h, M.right(Nat.is_le(at, w), Nat.is_le(at, h), le))
              +u = Nat.sub(w, at)
              +v = Nat.sub(h, at)
              +c0 = {Class{at, area, reach, links, rates} : Class}
              +q0 = {Rate.Request{wanted, coal, sand} : Rate.Request}
              %ew : F.In(B.Design, B.Design{B.Layout{_, h, ts}, ins, outs, grid}, designs(q0, c0))
              %eh : F.In(B.Design, B.Design{B.Layout{Nat.add(at, u), _, ts}, ins, outs, grid}, designs(q0, c0))
              in_designs_at(wanted, coal, sand, e, at, area, reach, links, rates, u, v, ts, ins, outs, grid,
                (%Equal.sym(Nat, Nat.add(at, u), w, ew) : M.Yes(fits(c0, B.Design{B.Layout{_, Nat.add(at, v), ts}, ins, outs, grid}))
                 %Equal.sym(Nat, Nat.add(at, v), h, eh) : M.Yes(fits(c0, B.Design{B.Layout{w, _, ts}, ins, outs, grid}))
                 yes), ok)

# ---- Finitely many copies are enough ----

def coal_of(q: Rate.Request) -> Rate.Rate:
  match q:
    case Rate.Request{wanted, coal, sand}:
      coal

def inlets_in_design(d: B.Design) -> +List<P.Inlet>:
  match d:
    case B.Design{layout, ins, outs, grid}:
      ins

def times_fit(+budget: Rate.Rate, +use: Rate.Rate) -> Nat:
  Nat.div(Nat.mul(Rate.num(budget), Rate.den(use)), Nat.mul(Rate.num(use), Rate.den(budget)))

# How many copies the coal is enough for: what the coal inlets take, divided into the supply.
def most_copies(q: Rate.Request, d: B.Design) -> Nat:
  times_fit(coal_of(q), P.total(inlets_in_design(d), M.Coal{}))

def sub_zero(+k: Nat) -> {Nat.sub(k, 0n) == k : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      {==}

def share_fits(coal: Rate.Rate, +t: Rate.Rate, +k: Nat, +some: Pos(Rate.num(t)),
  +le: M.Yes(Rate.is_le(t, M.share(coal, k)))) -> M.Yes(Nat.is_le(1n+k, times_fit(coal, t))):
  match coal:
    case Rate.Rate{+n, +p}:
      O.le_div(1n+k, Nat.mul(Rate.num(t), 1n+p), Nat.mul(n, Rate.den(t)), A.mul_pos(Rate.num(t), 1n+p, some, {==}),
        (%Equal.sym(Nat, Nat.mul(1n+k, Nat.mul(Rate.num(t), 1n+p)), Nat.mul(Rate.num(t), Nat.mul(1n+k, 1n+p)),
            turn_product(1n+k, Rate.num(t), 1n+p)) : M.Yes(Nat.is_le(_, Nat.mul(n, Rate.den(t))))
         le))

def coal_fits(+wanted: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate, +at: Nat, +area: Nat, +reach: Nat, +links: Nat,
  +rates: +List<Rate.Rate>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +grid: +List<Game.Link>, +k: Nat,
  +yes: M.Yes(fits(Class{at, area, reach, links, rates}, B.Design{B.Layout{w, h, ts}, ins, outs, grid})),
  +ok: M.Yes(B.legal(B.Design{B.Layout{w, h, ts}, ins, outs, grid}, M.split(Rate.Request{wanted, coal, sand}, k)))) ->
    M.Yes(Nat.is_le(1n+k, times_fit(coal, P.total(ins, M.Coal{})))):
  +d = {B.Design{B.Layout{w, h, ts}, ins, outs, grid} : B.Design}
  +q = {M.split(Rate.Request{wanted, coal, sand}, k) : Rate.Request}
  +b = B.bounds(ts)
  +g0 = framed(b, at, area, w, h)
  +g1 = all_neat(ts, links, Nat.add(reach, w), Nat.add(reach, h))
  +g2 = rates_in(ins, rates)
  +c1 = Nat.is_lt(0n, B.smelters(ts))
  +c2 = B.some_outlet(outs)
  +c3 = B.inlets_ok(ins, ts, b)
  +c4 = B.outlets_ok(outs, ts, b)
  +c5 = Rate.is_le(P.total(ins, M.Coal{}), M.share(coal, k))
  +c6 = Rate.is_le(P.total(ins, M.Sand{}), M.share(sand, k)) && (B.minimal(B.inlets_of(ins, M.Coal{}), M.share(coal, k)) &&
    (B.minimal(B.inlets_of(ins, M.Sand{}), M.share(sand, k)) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts)))))
  +po = {M.right(B.placed(d), B.ports_ok(d, q), ok) : M.Yes(B.ports_ok(d, q))}
  share_fits(coal, P.total(ins, M.Coal{}), k,
    M.right(g2, fed(ins), M.right(g1, g2 && fed(ins), M.right(g0, g1 && (g2 && fed(ins)), yes))),
    M.left(c5, c6, M.right(c4, c5 && c6, M.right(c3, c4 && (c5 && c6), M.right(c2, c3 && (c4 && (c5 && c6)),
      M.right(c1, c2 && (c3 && (c4 && (c5 && c6))), M.right(B.box_ok(b), c1 && (c2 && (c3 && (c4 && (c5 && c6)))), po)))))))

# n copies share the coal, so their number is bounded, whatever they are asked to make.
law few_copies:
  for q: Rate.Request
  for c: Class
  for d: B.Design
  for n: Nat
  for +yes: M.Yes(fits(c, d))
  for +ok: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))
  M.Yes(Nat.is_le(n, most_copies(q, d)))

def few_copies(q, c, d, n, yes, ok):
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      match c:
        case Class{+at, +area, +reach, +links, +rates}:
          match d:
            case B.Design{B.Layout{+w, +h, +ts}, +ins, +outs, +grid}:
              match n:
                case 0n:
                  A.zero_le(times_fit(coal, P.total(ins, M.Coal{})))
                case 1n++k:
                  coal_fits(wanted, coal, sand, at, area, reach, links, rates, w, h, ts, ins, outs, grid, k, yes,
                    (%sub_zero(k) : M.Yes(B.legal(B.Design{B.Layout{w, h, ts}, ins, outs, grid},
                      M.split(Rate.Request{wanted, coal, sand}, _))); ok))

# ---- The best design of a class ----
# Works is what a deployment has to do, Law.works or any other property that
# implies Blocks.legal for one copy's share of the request.

def Asked() -> Data:
  F.Both(Rate.Request, Class)

def request(r: Asked()) -> Rate.Request:
  (q, c) = r
  q

def class(r: Asked()) -> Class:
  (q, c) = r
  c

def in_class(r: Asked(), d: B.Design) -> Bool:
  (q, c) = r
  fits(c, d)

def copies_cap(r: Asked(), d: B.Design) -> Nat:
  (q, c) = r
  most_copies(q, d)

# No design of the class, in any number of copies, works and beats (d, n).
def Unbeaten(Works: Rate.Request -> B.Design -> Nat -> Type, +q: Rate.Request, +c: Class, +d: B.Design, +n: Nat) -> Type:
  @e:B.Design -> @m:Nat -> M.Yes(fits(c, e)) -> Pos(m) -> Works(q, e, m) -> no_worse(d, n, e, m)

def Answer(Works: Rate.Request -> B.Design -> Nat -> Type, +q: Rate.Request, +c: Class) -> Type:
  (&d:B.Design -> &n:Nat -> M.Yes(fits(c, d)) & Pos(n) & Works(q, d, n) & Unbeaten(Works, q, c, d, n)) |
    (@e:B.Design -> @m:Nat -> M.Yes(fits(c, e)) -> Pos(m) -> Works(q, e, m) -> Empty)

# The two halves of what `legal_of` hands back.
def first_half(-X: Type, -Y: Type, p: X & Y) -> X:
  (x, y) = p
  x

def listed_beats(-Works: Rate.Request -> B.Design -> Nat -> Type, +q: Rate.Request, +c: Class, -T: B.Design -> Nat -> Type,
  all: @e:B.Design -> @m:Nat -> F.In(B.Design, e, designs(q, c)) -> M.Yes(in_class((q, c), e)) -> Pos(m) -> Works(q, e, m) -> T(e, m),
  +e: B.Design, +m: Nat, +yes: M.Yes(fits(c, e)), pos: Pos(m),
  w: M.Yes(B.legal(e, M.split(q, Nat.sub(m, 1n)))) & Works(q, e, m)) -> T(e, m):
  (+ok, v) = w
  all(e, m, in_designs(q, c, e, Nat.sub(m, 1n), yes, ok), yes, pos, v)

def over_class(~Works: Rate.Request -> B.Design -> Nat -> Type,
  ~legal_of: @q:Rate.Request -> @d:B.Design -> @n:Nat -> Works(q, d, n) ->
    M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & Works(q, d, n),
  +q: Rate.Request, +c: Class,
  b: Best(Asked(), r => d => n => Works(request(r), d, n), r => d => in_class(r, d), (q, c), designs(q, c))) ->
    Answer(Works, q, c):
  match b:
    case Inl{hit}:
      (+d, +n, i, y, pos, w, all) = hit
      Inl{(d, n, y, pos, w, +e => +m => yes => p => v =>
        listed_beats(Works, q, c, x => k => no_worse(d, n, x, k), all, e, m, yes, p, legal_of(q, e, m, v)))}
    case Inr{none}:
      Inr{+e => +m => yes => p => v => listed_beats(Works, q, c, x => k => Empty, none, e, m, yes, p, legal_of(q, e, m, v))}

def capped_class(~Works: Rate.Request -> B.Design -> Nat -> Type,
  ~legal_of: @q:Rate.Request -> @d:B.Design -> @n:Nat -> Works(q, d, n) ->
    M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & Works(q, d, n),
  r: Asked(), +d: B.Design, +n: Nat, yes: M.Yes(in_class(r, d)), w: Works(request(r), d, n)) ->
    M.Yes(Nat.is_le(n, copies_cap(r, d))):
  (+q, c) = r
  few_copies(q, c, d, n, yes, first_half(M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), Works(q, d, n), legal_of(q, d, n, w)))

# The best design of the class and its number of copies, or the proof that
# none works. legal_of hands the evidence back, because evidence is used once.
law best:
  for ~Works: Rate.Request -> B.Design -> Nat -> Type
  for ~decide_works: @q:Rate.Request -> @d:B.Design -> @n:Nat -> Works(q, d, n) | (Works(q, d, n) -> Empty)
  for ~legal_of: @q:Rate.Request -> @d:B.Design -> @n:Nat -> Works(q, d, n) ->
    M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & Works(q, d, n)
  for +q: Rate.Request
  for +c: Class
  Answer(Works, q, c)

def best(Works, decide_works, legal_of, q, c):
  over_class(~Works, ~legal_of, q, c,
    search(~Asked(), ~(r => d => n => Works(request(r), d, n)), ~(r => d => in_class(r, d)), ~(r => d => copies_cap(r, d)),
      ~(r => d => n => decide_works(request(r), d, n)),
      ~(r => +d => +n => yes => w => capped_class(~Works, ~legal_of, r, d, n, yes, w)), designs(q, c), (q, c)))

def works_legal(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) ->
    M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & L.works(q, d, n):
  (+ok, runs) = w
  +s = M.split(q, Nat.sub(n, 1n))
  (M.left(B.legal(d, s), L.enough(L.inlets(d), M.Coal{}, L.use(s, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(s, M.Sand{})), ok),
    (ok, runs))

# Law.works is one instance. With a closed decision
#   decide_works(q, d, n) -> L.works(q, d, n) | (L.works(q, d, n) -> Empty)
# the best design of a class for the real law is
#   best(~(x => y => k => L.works(x, y, k)), ~(x => y => k => decide_works(x, y, k)),
#     ~(+x => +y => +k => w => works_legal(x, y, k, w)), q, c)
# The kernel checks a template only where it is used with closed arguments, so
# that line can't stand here before the decision exists.

# ---- A stand-in: the best legal design ----
# Works is legality alone, which is decidable. It keeps best checked.

def Legal(q: Rate.Request, d: B.Design, n: Nat) -> Data:
  M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))

def legal_test(-b: Bool, t: M.Yes(b) | {b == False{} : Bool}) -> M.Yes(b) | (M.Yes(b) -> Empty):
  match t:
    case Inl{y}:
      Inl{y}
    case Inr{+n}:
      Inr{y => F.clash(b, n, y)}

def decide_legal(q: Rate.Request, +d: B.Design, n: Nat) -> Legal(q, d, n) | (Legal(q, d, n) -> Empty):
  legal_test(B.legal(d, M.split(q, Nat.sub(n, 1n))), F.cases(B.legal(d, M.split(q, Nat.sub(n, 1n)))))

def legal_twice(-q: Rate.Request, -d: B.Design, -n: Nat, +w: Legal(q, d, n)) -> Legal(q, d, n) & Legal(q, d, n):
  (w, w)

def best_legal(+q: Rate.Request, +c: Class) -> Answer(q => d => n => Legal(q, d, n), q, c):
  best(~(q => d => n => Legal(q, d, n)), ~(q => +d => n => decide_legal(q, d, n)),
    ~(q => d => n => w => legal_twice(q, d, n, w)), q, c)

# ---- From the class to every design ----

# A design of the class that does what e does, at the same area and cost.
def Twin(Works: Rate.Request -> B.Design -> Nat -> Type, +q: Rate.Request, +c: Class, +e: B.Design, +m: Nat) -> Type:
  &f:B.Design -> M.Yes(fits(c, f)) & Works(q, f, m) & {area(f) == area(e) : Nat} & {cost(f) == cost(e) : Nat}

# What Unbeaten says of the class holds for every design with a twin in it.
def beats_twin(-Works: Rate.Request -> B.Design -> Nat -> Type, -q: Rate.Request, -c: Class, +d: B.Design, +n: Nat,
  all: Unbeaten(Works, q, c, d, n), -e: B.Design, +m: Nat, pos: Pos(m), t: Twin(Works, q, c, e, m)) -> no_worse(d, n, e, m):
  (+f, yes, w, ea, ec) = t
  %ea : O.no_worse(area(d), n, Nat.mul(n, cost(d)), _, m, Nat.mul(m, cost(e)))
  %ec : O.no_worse(area(d), n, Nat.mul(n, cost(d)), area(f), m, Nat.mul(m, _))
  all(f, m, yes, pos, w)

# A rival with a larger box than the score of (d, n) allows loses unseen.
def beats_larger(+d: B.Design, +n: Nat, +limit: Nat, +e: B.Design, +m: Nat, pos: Pos(m),
  +room: M.Yes(Nat.is_le(O.span(area(d), n), limit)), +big: M.Yes(Nat.is_lt(limit, area(e)))) -> no_worse(d, n, e, m):
  O.escape(area(d), n, Nat.mul(n, cost(d)), area(e), m, Nat.mul(m, cost(e)), limit,
    A.le_lt_trans(0n, limit, area(e), A.zero_le(limit), big), pos, room, Inl{big})

def beats_either(-Works: Rate.Request -> B.Design -> Nat -> Type, -q: Rate.Request, +c: Class, +d: B.Design, +n: Nat,
  all: Unbeaten(Works, q, c, d, n), +room: M.Yes(Nat.is_le(O.span(area(d), n), area_limit(c))), +e: B.Design, +m: Nat,
  pos: Pos(m), o: M.Yes(Nat.is_le(area(e), area_limit(c))) | M.Yes(Nat.is_lt(area_limit(c), area(e))),
  t: M.Yes(Nat.is_le(area(e), area_limit(c))) -> Twin(Works, q, c, e, m)) -> no_worse(d, n, e, m):
  match o:
    case Inl{le}:
      beats_twin(Works, q, c, d, n, all, e, m, pos, t(le))
    case Inr{big}:
      beats_larger(d, n, area_limit(c), e, m, pos, room, big)

# The best of a class is the best of all designs, if the class's area limit is
# at least the score of the answer and every working rival within that limit
# has a twin in the class.
law best_of_all:
  for -Works: Rate.Request -> B.Design -> Nat -> Type
  for -q: Rate.Request
  for +c: Class
  for +d: B.Design
  for +n: Nat
  for all: Unbeaten(Works, q, c, d, n)
  for +room: M.Yes(Nat.is_le(O.span(area(d), n), area_limit(c)))
  for +e: B.Design
  for +m: Nat
  for pos: Pos(m)
  for twin: M.Yes(Nat.is_le(area(e), area_limit(c))) -> Twin(Works, q, c, e, m)
  no_worse(d, n, e, m)

def best_of_all(Works, q, c, d, n, all, room, e, m, pos, twin):
  beats_either(Works, q, c, d, n, all, room, e, m, pos, A.le_or_gt(area(e), area_limit(c)), twin)

# ---- Rates ----
# An inlet's rate is any fraction, so no finite list has them all, and the
# budget doesn't help: below it there is always one more.

def all_dens(rs: +List<Rate.Rate>) -> Nat:
  match rs:
    case Nil{}:
      0n
    case Con{+r, rest}:
      Nat.add(Rate.den(r), all_dens(rest))

# Smaller than every positive rate of the list.
def next_rate(rs: +List<Rate.Rate>) -> Rate.Rate:
  Rate.Rate{1n, all_dens(rs)}

# None of the rates has r's value, except those that are zero.
def Fresh_rate(rs: +List<Rate.Rate>, +r: Rate.Rate) -> Type:
  match rs:
    case Nil{}:
      Unit
    case Con{+s, rest}:
      (Pos(Rate.num(s)) -> M.Yes(Rate.is_le(r, s)) & (Rate.Eq(r, s) -> Empty)) & Fresh_rate(rest, r)

def below_rate(s: Rate.Rate, +k: Nat, +le: M.Yes(Nat.is_le(Rate.den(s), k)), +pos: Pos(Rate.num(s))) ->
    M.Yes(Nat.is_lt(Nat.mul(1n, Rate.den(s)), Nat.mul(Rate.num(s), 1n+k))):
  match s:
    case Rate.Rate{+n, +p}:
      %Equal.sym(Nat, Nat.mul(1n, 1n+p), 1n+p, A.one_mul(1n+p)) : M.Yes(Nat.is_lt(_, Nat.mul(n, 1n+k)))
      A.le_lt_trans(1n+p, k, Nat.mul(n, 1n+k), le,
        A.lt_le_trans(k, 1n+k, Nat.mul(n, 1n+k), A.lt_succ(k), A.le_mul_l(n, 1n+k, pos)))

def fresh_one(+s: Rate.Rate, +k: Nat, +le: M.Yes(Nat.is_le(Rate.den(s), k)), +pos: Pos(Rate.num(s))) ->
    M.Yes(Rate.is_le(Rate.Rate{1n, k}, s)) & (Rate.Eq(Rate.Rate{1n, k}, s) -> Empty):
  +lt = below_rate(s, k, le, pos)
  +x = Nat.mul(1n, Rate.den(s))
  +y = Nat.mul(Rate.num(s), 1n+k)
  (A.lt_le(x, y, lt), same => A.lt_not_le(x, y, lt, A.le_of_eq(y, x, Equal.sym(Nat, x, y, same))))

def fresh_rates(rs: +List<Rate.Rate>, +k: Nat, +le: M.Yes(Nat.is_le(all_dens(rs), k))) -> Fresh_rate(rs, Rate.Rate{1n, k}):
  match rs:
    case Nil{}:
      Unit{}
    case Con{+s, +rest}:
      (+pos => fresh_one(s, k, A.le_trans(Rate.den(s), Nat.add(Rate.den(s), all_dens(rest)), k,
        A.le_add_r(Rate.den(s), all_dens(rest)), le), pos),
       fresh_rates(rest, k, A.le_trans(all_dens(rest), Nat.add(Rate.den(s), all_dens(rest)), k,
        A.le_add_l(Rate.den(s), all_dens(rest)), le)))

# For every finite list there is a positive rate, below each positive rate of
# the list (put the budget in the list to have it below the budget), that is
# worth none of them.
law one_more_rate:
  for +rs: +List<Rate.Rate>
  exs r: Rate.Rate
  Pos(Rate.num(r)) & Fresh_rate(rs, r)

def one_more_rate(rs):
  (next_rate(rs), ({==}, fresh_rates(rs, all_dens(rs), A.le_refl(all_dens(rs)))))

# ---- What the feeds take ----
# A feed saves its rate up and hands in an item for each unit saved, so over
# any time it brings no more than its rate, whatever the print does.

def when(yes: Bool, n: Nat) -> Nat:
  match yes:
    case True{}:
      n
    case False{}:
      0n

def rate_of_feed(f: B.Feed) -> Rate.Rate:
  match f:
    case B.Feed{entry, dir, back, item, rate}:
      rate

def is_for(f: B.Feed, +item: M.Item) -> Bool:
  M.same_item(B.item_of(f), item)

# What the feeds of one item save up in a tick, and what they have saved.
def income(feeds: +List<B.Feed>, +item: M.Item) -> Nat:
  match feeds:
    case Nil{}:
      0n
    case Con{+f, rest}:
      Nat.add(when(is_for(f, item), Rate.num(rate_of_feed(f))), income(rest, item))

def savings(feeds: +List<B.Feed>, +levels: +List<Nat>, +item: M.Item) -> Nat:
  match feeds:
    case Nil{}:
      0n
    case Con{+f, rest}:
      Nat.add(when(is_for(f, item), P.head0(levels)), savings(rest, P.tail0(levels), item))

# All feeds of the item count in units of 1/den.
def in_units(feeds: +List<B.Feed>, +item: M.Item, +den: Nat) -> Bool:
  match feeds:
    case Nil{}:
      True{}
    case Con{+f, rest}:
      (Bool.not(is_for(f, item)) || Nat.is_eq(Rate.den(rate_of_feed(f)), den)) && in_units(rest, item, den)

def worth(+unit: Nat, f: B.Fill) -> Nat:
  match f:
    case B.Fill{level, count, w}:
      Nat.add(Nat.mul(unit, count), level)

def pair_up(+a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))), A.add_assoc(a, b, Nat.add(c, d))) :
    {_ == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))), A.add_assoc(a, c, Nat.add(b, d))) :
    {Nat.add(a, Nat.add(b, Nat.add(c, d))) == _ : Nat}
  %A.add_left_comm(b, c, d) : {Nat.add(a, Nat.add(b, Nat.add(c, d))) == Nat.add(a, _) : Nat}
  {==}

def spend(+unit: Nat, +level: Nat, +count: Nat, +ok: M.Yes(Nat.is_le(unit, level))) ->
    {Nat.add(Nat.mul(unit, 1n+count), Nat.sub(level, unit)) == Nat.add(Nat.mul(unit, count), level) : Nat}:
  +c = Nat.mul(unit, count)
  +r = Nat.sub(level, unit)
  %Equal.sym(Nat, Nat.mul(unit, 1n+count), Nat.add(unit, c), A.mul_succ(unit, count)) : {Nat.add(_, r) == Nat.add(c, level) : Nat}
  %A.add_comm(c, unit) : {Nat.add(_, r) == Nat.add(c, level) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(c, unit), r), Nat.add(c, Nat.add(unit, r)), A.add_assoc(c, unit, r)) : {_ == Nat.add(c, level) : Nat}
  %Equal.sym(Nat, Nat.add(unit, r), level, A.add_sub_of_le(unit, level, ok)) : {Nat.add(c, _) == Nat.add(c, level) : Nat}
  {==}

def took_worth(took: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +ok: M.Yes(Nat.is_le(unit, level))) ->
    M.Yes(Nat.is_le(worth(unit, B.fed(took, level, unit, count, w)), Nat.add(Nat.mul(unit, count), level))):
  match took:
    case None{}:
      A.le_refl(Nat.add(Nat.mul(unit, count), level))
    case Some{v}:
      A.le_of_eq(Nat.add(Nat.mul(unit, 1n+count), Nat.sub(level, unit)), Nat.add(Nat.mul(unit, count), level), spend(unit, level, count, ok))

def fed_worth(ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +from: B.From,
  +item: M.Item, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +e: {Nat.is_le(unit, level) == ok : Bool}) ->
    M.Yes(Nat.is_le(worth(unit, B.fed(B.ripe_give(ok, parts, t, entry, dir, from, item, w), level, unit, count, w)),
      Nat.add(Nat.mul(unit, count), level))):
  match ok:
    case True{}:
      took_worth(B.ripe_give(True{}, parts, t, entry, dir, from, item, w), level, unit, count, w, e)
    case False{}:
      A.le_refl(Nat.add(Nat.mul(unit, count), level))

def go_worth(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat,
  +item: M.Item, f: B.Fill) ->
    M.Yes(Nat.is_le(worth(unit, B.fill.go(n, parts, t, entry, dir, back, unit, item, f)), worth(unit, f))):
  match n:
    case 0n:
      A.le_refl(worth(unit, f))
    case 1n++p:
      match f:
        case B.Fill{+level, +count, +w}:
          +g = B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w)
          A.le_trans(worth(unit, B.fill.go(p, parts, t, entry, dir, back, unit, item, g)), worth(unit, g),
            Nat.add(Nat.mul(unit, count), level), go_worth(p, parts, t, entry, dir, back, unit, item, g),
            fed_worth(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, level, unit, count, w, {==}))

def capped_worth(+unit: Nat, f: B.Fill) -> M.Yes(Nat.is_le(worth(unit, B.capped(unit, f)), worth(unit, f))):
  match f:
    case B.Fill{+level, +count, w}:
      A.add_le_add_l(Nat.mul(unit, count), Nat.min(level, Nat.mul(5n, unit)), level, min_left(level, Nat.mul(5n, unit)))

def fill_worth(f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work, +den: Nat,
  +ok: {Rate.den(rate_of_feed(f)) == den : Nat}) ->
    M.Yes(Nat.is_le(worth(den, B.fill(f, parts, t, level, w)), Nat.add(Rate.num(rate_of_feed(f)), level))):
  match f:
    case B.Feed{+entry, +dir, +back, +item, +rate}:
      +u = Rate.den(rate)
      +start = {B.Fill{Nat.add(Rate.num(rate), level), 0n, w} : B.Fill}
      +g = B.fill.go(6n, parts, t, entry, dir, back, u, item, start)
      %ok : M.Yes(Nat.is_le(worth(_, B.fill(B.Feed{entry, dir, back, item, rate}, parts, t, level, w)), Nat.add(Rate.num(rate), level)))
      A.le_trans(worth(u, B.capped(u, g)), worth(u, g), Nat.add(Rate.num(rate), level), capped_worth(u, g),
        (%A.mul_zero(u) : M.Yes(Nat.is_le(worth(u, g), Nat.add(_, Nat.add(Rate.num(rate), level))))
         go_worth(6n, parts, t, entry, dir, back, u, item, start)))

# ---- One tick of all feeds ----

def levels_in(p: B.Pour) -> +List<Nat>:
  match p:
    case B.Pour{levels, coal, sand, w}:
      levels

def taken(p: B.Pour, item: M.Item) -> Nat:
  match p:
    case B.Pour{levels, coal, sand, w}:
      match item:
        case M.Coal{}:
          coal
        case M.Sand{}:
          sand
        case M.Silicon{}:
          0n

def level_of(f: B.Fill) -> Nat:
  match f:
    case B.Fill{level, count, w}:
      level

def count_of(f: B.Fill) -> Nat:
  match f:
    case B.Fill{level, count, w}:
      count

def plus_add(+a: Nat, b: Nat) -> {P.plus(a, b) == Nat.add(b, a) : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+p:
      A.succ_cong(P.plus(a, p), Nat.add(p, a), plus_add(a, p))

def absorb_levels(f: B.Fill, acc: B.Pour, i: M.Item) ->
    {levels_in(B.absorb(f, acc, i)) == List.append(&2, Nat, levels_in(acc), [level_of(f)]) : +List<Nat>}:
  match f:
    case B.Fill{level, count, w}:
      match acc:
        case B.Pour{levels, coal, sand, old}:
          match i:
            case M.Coal{}:
              {==}
            case M.Sand{}:
              {==}
            case M.Silicon{}:
              {==}

def is_coal_or_sand(i: M.Item) -> Bool:
  Bool.not(M.same_item(i, M.Silicon{}))

def absorb_taken(f: B.Fill, acc: B.Pour, i: M.Item, item: M.Item, +real: M.Yes(is_coal_or_sand(item))) ->
    {taken(B.absorb(f, acc, i), item) == Nat.add(taken(acc, item), when(M.same_item(i, item), count_of(f))) : Nat}:
  match f:
    case B.Fill{+level, +count, w}:
      match acc:
        case B.Pour{levels, +coal, +sand, old}:
          match i item:
            case M.Coal{} M.Coal{}:
              plus_add(count, coal)
            case M.Sand{} M.Sand{}:
              plus_add(count, sand)
            case i2 M.Silicon{}:
              Empty.absurd({0n == Nat.add(0n, when(M.same_item(i2, M.Silicon{}), count)) : Nat}, M.clash(real))
            case M.Sand{} M.Coal{}:
              Equal.sym(Nat, Nat.add(coal, 0n), coal, A.add_zero(coal))
            case M.Silicon{} M.Coal{}:
              Equal.sym(Nat, Nat.add(coal, 0n), coal, A.add_zero(coal))
            case M.Coal{} M.Sand{}:
              Equal.sym(Nat, Nat.add(sand, 0n), sand, A.add_zero(sand))
            case M.Silicon{} M.Sand{}:
              Equal.sym(Nat, Nat.add(sand, 0n), sand, A.add_zero(sand))

def append_one(xs: +List<Nat>, -y: Nat, -ys: +List<Nat>) ->
    {List.append(&2, Nat, List.append(&2, Nat, xs, [y]), ys) == List.append(&2, Nat, xs, y <> ys) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, t}:
      Equal.cong(+List<Nat>, +List<Nat>, r => h <> r, List.append(&2, Nat, List.append(&2, Nat, t, [y]), ys),
        List.append(&2, Nat, t, y <> ys), append_one(t, y, ys))

# a: what the item took before, c: what this feed gives, l, m: its level before
# and after, n: its income; v, s, k: the rest's level after, income, level before.
def pour_sum(same: Bool, +d: Nat, +r: Nat, +a: Nat, +c: Nat, +l: Nat, +m: Nat, +n: Nat, +v: Nat, +s: Nat, +k: Nat,
  one: M.Yes(Bool.not(same)) | M.Yes(Nat.is_le(Nat.add(Nat.mul(d, c), m), Nat.add(n, l))),
  +rest: M.Yes(Nat.is_le(Nat.add(Nat.mul(d, r), v), Nat.add(Nat.mul(d, Nat.add(a, when(same, c))), Nat.add(s, k))))) ->
    M.Yes(Nat.is_le(Nat.add(Nat.mul(d, r), Nat.add(when(same, m), v)),
      Nat.add(Nat.mul(d, a), Nat.add(Nat.add(when(same, n), s), Nat.add(when(same, l), k))))):
  match same:
    case False{}:
      %A.add_zero(a) : M.Yes(Nat.is_le(Nat.add(Nat.mul(d, r), v), Nat.add(Nat.mul(d, _), Nat.add(s, k))))
      rest
    case True{}:
      match one:
        case Inl{no}:
          Empty.absurd(M.Yes(Nat.is_le(Nat.add(Nat.mul(d, r), Nat.add(m, v)),
            Nat.add(Nat.mul(d, a), Nat.add(Nat.add(n, s), Nat.add(l, k))))), M.clash(no))
        case Inr{+le}:
          +R = Nat.mul(d, r)
          +Q = Nat.mul(d, a)
          +C = Nat.mul(d, c)
          +sk = Nat.add(s, k)
          +top = Nat.add(Q, Nat.add(Nat.add(n, s), Nat.add(l, k)))
          %A.add_left_comm(m, R, v) : M.Yes(Nat.is_le(_, top))
          A.le_trans(Nat.add(m, Nat.add(R, v)), Nat.add(m, Nat.add(Nat.mul(d, Nat.add(a, c)), sk)), top,
            A.add_le_add_l(m, Nat.add(R, v), Nat.add(Nat.mul(d, Nat.add(a, c)), sk), rest),
            (%Equal.sym(Nat, Nat.mul(d, Nat.add(a, c)), Nat.add(Q, C), A.mul_add(d, a, c)) : M.Yes(Nat.is_le(Nat.add(m, Nat.add(_, sk)), top))
             %Equal.sym(Nat, Nat.add(Nat.add(Q, C), sk), Nat.add(Q, Nat.add(C, sk)), A.add_assoc(Q, C, sk)) :
               M.Yes(Nat.is_le(Nat.add(m, _), top))
             %A.add_left_comm(Q, m, Nat.add(C, sk)) : M.Yes(Nat.is_le(_, top))
             %A.add_assoc(m, C, sk) : M.Yes(Nat.is_le(Nat.add(Q, _), top))
             %A.add_comm(C, m) : M.Yes(Nat.is_le(Nat.add(Q, Nat.add(_, sk)), top))
             %pair_up(n, l, s, k) : M.Yes(Nat.is_le(Nat.add(Q, Nat.add(Nat.add(C, m), sk)), Nat.add(Q, _)))
             A.add_le_add_l(Q, Nat.add(Nat.add(C, m), sk), Nat.add(Nat.add(n, l), sk),
               A.add_le_add_r(Nat.add(C, m), Nat.add(n, l), sk, le))))

def Poured(+feeds: +List<B.Feed>, +levels: +List<Nat>, +acc: B.Pour, +end: B.Pour, +item: M.Item, +den: Nat, ls: +List<Nat>) -> Data:
  M.Both({levels_in(end) == List.append(&2, Nat, levels_in(acc), ls) : +List<Nat>},
    M.Yes(Nat.is_le(Nat.add(Nat.mul(den, taken(end, item)), savings(feeds, ls, item)),
      Nat.add(Nat.mul(den, taken(acc, item)), Nat.add(income(feeds, item), savings(feeds, levels, item))))))

def worth_split(f: B.Fill, +unit: Nat) -> {worth(unit, f) == Nat.add(Nat.mul(unit, count_of(f)), level_of(f)) : Nat}:
  match f:
    case B.Fill{level, count, w}:
      {==}

def append_end(xs: +List<Nat>) -> {List.append(&2, Nat, xs, Nil{}) == xs : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, t}:
      Equal.cong(+List<Nat>, +List<Nat>, r => h <> r, List.append(&2, Nat, t, Nil{}), t, append_end(t))

def one_fill(same: Bool, +f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work, +den: Nat,
  +ok: M.Yes(Bool.not(same) || Nat.is_eq(Rate.den(rate_of_feed(f)), den))) ->
    M.Yes(Bool.not(same)) | M.Yes(Nat.is_le(Nat.add(Nat.mul(den, count_of(B.fill(f, parts, t, level, w))),
      level_of(B.fill(f, parts, t, level, w))), Nat.add(Rate.num(rate_of_feed(f)), level))):
  match same:
    case False{}:
      Inl{{==}}
    case True{}:
      +g = B.fill(f, parts, t, level, w)
      Inr{(%worth_split(g, den) : M.Yes(Nat.is_le(_, Nat.add(Rate.num(rate_of_feed(f)), level)))
        fill_worth(f, parts, t, level, w, den, A.eq_of_is_eq(Rate.den(rate_of_feed(f)), den, ok)))}

def poured_step(+f: B.Feed, +rest: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour,
  +item: M.Item, +den: Nat, +real: M.Yes(is_coal_or_sand(item)),
  +ok: M.Yes(Bool.not(is_for(f, item)) || Nat.is_eq(Rate.den(rate_of_feed(f)), den)),
  +g: B.Fill, +eg: {B.fill(f, parts, t, P.head0(levels), B.work_of(acc)) == g : B.Fill}, +end: B.Pour, +ls: +List<Nat>,
  +h: Poured(rest, P.tail0(levels), B.absorb(g, acc, B.item_of(f)), end, item, den, ls)) ->
    Poured(f <> rest, levels, acc, end, item, den, level_of(g) <> ls):
  (+a, +b) = h
  +i = B.item_of(f)
  +same = is_for(f, item)
  ((%append_one(levels_in(acc), level_of(g), ls) : {levels_in(end) == _ : +List<Nat>}
    %absorb_levels(g, acc, i) : {levels_in(end) == List.append(&2, Nat, _, ls) : +List<Nat>}
    a),
   pour_sum(same, den, taken(end, item), taken(acc, item), count_of(g), P.head0(levels), level_of(g), Rate.num(rate_of_feed(f)),
     savings(rest, ls, item), income(rest, item), savings(rest, P.tail0(levels), item),
     (%eg : M.Yes(Bool.not(same)) | M.Yes(Nat.is_le(Nat.add(Nat.mul(den, count_of(_)), level_of(_)), Nat.add(Rate.num(rate_of_feed(f)), P.head0(levels))))
      one_fill(same, f, parts, t, P.head0(levels), B.work_of(acc), den, ok)),
     (%absorb_taken(g, acc, i, item, real) : M.Yes(Nat.is_le(Nat.add(Nat.mul(den, taken(end, item)), savings(rest, ls, item)),
        Nat.add(Nat.mul(den, _), Nat.add(income(rest, item), savings(rest, P.tail0(levels), item)))))
      b)))

def poured_more(+f: B.Feed, +rest: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour,
  +item: M.Item, +den: Nat, +real: M.Yes(is_coal_or_sand(item)),
  +ok: M.Yes(Bool.not(is_for(f, item)) || Nat.is_eq(Rate.den(rate_of_feed(f)), den)),
  +g: B.Fill, +eg: {B.fill(f, parts, t, P.head0(levels), B.work_of(acc)) == g : B.Fill}, +end: B.Pour,
  h: &ls:+List<Nat> -> Poured(rest, P.tail0(levels), B.absorb(g, acc, B.item_of(f)), end, item, den, ls)) ->
    &ls:+List<Nat> -> Poured(f <> rest, levels, acc, end, item, den, ls):
  (+ls, k) = h
  (level_of(g) <> ls, poured_step(f, rest, parts, t, levels, acc, item, den, real, ok, g, eg, end, ls, k))

def poured(feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +item: M.Item,
  +den: Nat, +real: M.Yes(is_coal_or_sand(item)), +ok: M.Yes(in_units(feeds, item, den))) ->
    &ls:+List<Nat> -> Poured(feeds, levels, acc, B.pour(feeds, parts, t, levels, acc), item, den, ls):
  match feeds:
    case Nil{}:
      (Nil{}, (Equal.sym(+List<Nat>, List.append(&2, Nat, levels_in(acc), Nil{}), levels_in(acc), append_end(levels_in(acc))),
        A.le_refl(Nat.add(Nat.mul(den, taken(acc, item)), 0n))))
    case Con{+f, +rest}:
      +mine = Bool.not(is_for(f, item)) || Nat.is_eq(Rate.den(rate_of_feed(f)), den)
      +g = B.fill(f, parts, t, P.head0(levels), B.work_of(acc))
      +next = B.absorb(g, acc, B.item_of(f))
      poured_more(f, rest, parts, t, levels, acc, item, den, real, M.left(mine, in_units(rest, item, den), ok), g, {==},
        B.pour(rest, parts, t, P.tail0(levels), next),
        poured(rest, parts, t, P.tail0(levels), next, item, den, real, M.right(mine, in_units(rest, item, den), ok)))

# ---- Any number of ticks ----

def takes_of(r: M.Report, item: M.Item) -> Nat:
  match item:
    case M.Coal{}:
      M.coal_in(r)
    case M.Sand{}:
      M.sand_in(r)
    case M.Silicon{}:
      0n

def intake(x: B.Live, item: M.Item) -> Nat:
  takes_of(B.report(x), item)

def levels_after(r: B.After) -> +List<Nat>:
  match r:
    case B.After{B.State{cells, order, levels, clock, warm, fault}, report}:
      levels

def levels_of(s: B.State) -> +List<Nat>:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      levels

def closed_work(-v: B.Work, w: B.Work, levels: +List<Nat>, coal: Nat, sand: Nat, clock: Nat, fault: Bool, item: M.Item) ->
    M.Both({levels_after(B.close(B.Pour{levels, coal, sand, w}, clock, fault)) == levels : +List<Nat>},
      {takes_of(B.report_of(B.close(B.Pour{levels, coal, sand, w}, clock, fault)), item) == taken(B.Pour{levels, coal, sand, v}, item) : Nat}):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      match item:
        case M.Coal{}:
          ({==}, {==})
        case M.Sand{}:
          ({==}, {==})
        case M.Silicon{}:
          ({==}, {==})

def closed_same(p: B.Pour, +parts: +List<B.Part>, +t: B.Tick, clock: Nat, fault: Bool, item: M.Item) ->
    M.Both({levels_after(B.close(B.ran(parts, t, p), clock, fault)) == levels_in(p) : +List<Nat>},
      {takes_of(B.report_of(B.close(B.ran(parts, t, p), clock, fault)), item) == taken(p, item) : Nat}):
  match p:
    case B.Pour{levels, coal, sand, +w}:
      closed_work(w, B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, w), levels, coal, sand, clock, fault, item)


def nothing_before(item: M.Item, +den: Nat, -cells: +List<B.Cell>, -order: +List<Nat>, -x: Nat, +top: Nat,
  b: M.Yes(Nat.is_le(x, Nat.add(Nat.mul(den, taken(B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, item)), top)))) ->
    M.Yes(Nat.is_le(x, top)):
  match item:
    case M.Coal{}:
      %A.mul_zero(den) : M.Yes(Nat.is_le(x, Nat.add(_, top)))
      b
    case M.Sand{}:
      %A.mul_zero(den) : M.Yes(Nat.is_le(x, Nat.add(_, top)))
      b
    case M.Silicon{}:
      %A.mul_zero(den) : M.Yes(Nat.is_le(x, Nat.add(_, top)))
      b

def ticked_at(+parts: +List<B.Part>, +feeds: +List<B.Feed>, +levels: +List<Nat>, +item: M.Item, +den: Nat,
  +real: M.Yes(is_coal_or_sand(item)), +now: Nat, +t: B.Tick, +fault: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +p: B.Pour,
  same: M.Both({levels_after(B.close(B.ran(parts, t, p), now, fault)) == levels_in(p) : +List<Nat>},
    {takes_of(B.report_of(B.close(B.ran(parts, t, p), now, fault)), item) == taken(p, item) : Nat}),
  h: &ls:+List<Nat> -> Poured(feeds, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, p, item, den, ls)) ->
    M.Yes(Nat.is_le(Nat.add(Nat.mul(den, takes_of(B.report_of(B.close(B.ran(parts, t, p), now, fault)), item)),
      savings(feeds, levels_after(B.close(B.ran(parts, t, p), now, fault)), item)),
      Nat.add(income(feeds, item), savings(feeds, levels, item)))):
  (+el, +ec) = same
  (+ls, k) = h
  (+a, +b) = k
  +end = B.close(B.ran(parts, t, p), now, fault)
  +top = Nat.add(income(feeds, item), savings(feeds, levels, item))
  %Equal.sym(Nat, takes_of(B.report_of(end), item), taken(p, item), ec) :
    M.Yes(Nat.is_le(Nat.add(Nat.mul(den, _), savings(feeds, levels_after(end), item)), top))
  %Equal.sym(+List<Nat>, levels_after(end), levels_in(p), el) :
    M.Yes(Nat.is_le(Nat.add(Nat.mul(den, taken(p, item)), savings(feeds, _, item)), top))
  %Equal.sym(+List<Nat>, levels_in(p), ls, a) : M.Yes(Nat.is_le(Nat.add(Nat.mul(den, taken(p, item)), savings(feeds, _, item)), top))
  nothing_before(item, den, cells, order, Nat.add(Nat.mul(den, taken(p, item)), savings(feeds, ls, item)), top, b)

# A tick: what is taken and what stays saved is no more than the income and
# what was saved.
def ticked(+parts: +List<B.Part>, +feeds: +List<B.Feed>, s: B.State, +item: M.Item, +den: Nat,
  +real: M.Yes(is_coal_or_sand(item)), +ok: M.Yes(in_units(feeds, item, den))) ->
    M.Yes(Nat.is_le(Nat.add(Nat.mul(den, takes_of(B.report_of(B.tick(B.Plant{parts, feeds}, s)), item)),
      savings(feeds, levels_after(B.tick(B.Plant{parts, feeds}, s)), item)),
      Nat.add(income(feeds, item), savings(feeds, levels_of(s), item)))):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +acc = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
      +p = B.pour(feeds, parts, t, levels, acc)
      ticked_at(parts, feeds, levels, item, den, real, now, t, fault, cells, order, p,
        closed_same(p, parts, t, now, fault, item), poured(feeds, parts, t, levels, acc, item, den, real, ok))

def saved_in(x: B.Live, item: M.Item) -> Nat:
  match x:
    case B.Live{B.Plant{parts, feeds}, s}:
      savings(feeds, levels_of(s), item)

def tick_sum(+d: Nat, +i: Nat, +made: Nat, +x: Nat, +y: Nat, +gain: Nat, +p: Nat,
  +one: M.Yes(Nat.is_le(Nat.add(Nat.mul(d, i), y), Nat.add(gain, x))),
  +rest: M.Yes(Nat.is_le(Nat.mul(d, made), Nat.add(Nat.mul(gain, p), y)))) ->
    M.Yes(Nat.is_le(Nat.mul(d, Nat.add(i, made)), Nat.add(Nat.mul(gain, 1n+p), x))):
  +a = Nat.mul(d, i)
  +b = Nat.mul(gain, p)
  +top = Nat.add(Nat.mul(gain, 1n+p), x)
  %Equal.sym(Nat, Nat.mul(d, Nat.add(i, made)), Nat.add(a, Nat.mul(d, made)), A.mul_add(d, i, made)) : M.Yes(Nat.is_le(_, top))
  A.le_trans(Nat.add(a, Nat.mul(d, made)), Nat.add(a, Nat.add(b, y)), top, A.add_le_add_l(a, Nat.mul(d, made), Nat.add(b, y), rest),
    (%A.add_left_comm(b, a, y) : M.Yes(Nat.is_le(_, top))
     %Equal.sym(Nat, Nat.mul(gain, 1n+p), Nat.add(gain, b), A.mul_succ(gain, p)) : M.Yes(Nat.is_le(Nat.add(b, Nat.add(a, y)), Nat.add(_, x)))
     %A.add_comm(b, gain) : M.Yes(Nat.is_le(Nat.add(b, Nat.add(a, y)), Nat.add(_, x)))
     %Equal.sym(Nat, Nat.add(Nat.add(b, gain), x), Nat.add(b, Nat.add(gain, x)), A.add_assoc(b, gain, x)) :
       M.Yes(Nat.is_le(Nat.add(b, Nat.add(a, y)), _))
     A.add_le_add_l(b, Nat.add(a, y), Nat.add(gain, x), one)))

def Eats(~out: B.Live -> Nat, +t: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +item: M.Item, +den: Nat) -> Data:
  M.Yes(Nat.is_le(Nat.mul(den, C.made(~B.Live, ~B.step, ~out, t, B.Live{B.Plant{parts, feeds}, s})),
    Nat.add(Nat.mul(income(feeds, item), t), savings(feeds, levels_of(s), item))))

# r is what the next tick does.
def takes_step(~out: B.Live -> Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +item: M.Item, +den: Nat, +p: Nat,
  r: B.After,
  +one: M.Yes(Nat.is_le(Nat.add(Nat.mul(den, takes_of(B.report_of(r), item)), savings(feeds, levels_after(r), item)),
    Nat.add(income(feeds, item), savings(feeds, levels_of(s), item)))),
  rest: @+s2:B.State -> Eats(~out, p, parts, feeds, s2, item, den)) ->
    M.Yes(Nat.is_le(Nat.mul(den, Nat.add(takes_of(B.report_of(r), item),
        C.made(~B.Live, ~B.step, ~out, p, B.after(B.Plant{parts, feeds}, r)))),
      Nat.add(Nat.mul(income(feeds, item), 1n+p), savings(feeds, levels_of(s), item)))):
  match r:
    case B.After{B.State{+cells, +order, +levels, +clock, +warm, +fault}, +report}:
      +s2 = {B.State{cells, order, levels, clock, warm, fault} : B.State}
      tick_sum(den, takes_of(report, item), C.made(~B.Live, ~B.step, ~out, p, B.Live{B.Plant{parts, feeds}, s2}),
        savings(feeds, levels_of(s), item), savings(feeds, levels, item), income(feeds, item), p, one, rest(s2))

def takes_all(~item: M.Item, t: Nat,
  +parts: +List<B.Part>, +feeds: +List<B.Feed>, +den: Nat, +real: M.Yes(is_coal_or_sand(item)),
  +ok: M.Yes(in_units(feeds, item, den)), +s: B.State) -> Eats(~(x => intake(x, item)), t, parts, feeds, s, item, den):
  match t:
    case 0n:
      %Equal.sym(Nat, Nat.mul(den, 0n), 0n, A.mul_zero(den)) :
        M.Yes(Nat.is_le(_, Nat.add(Nat.mul(income(feeds, item), 0n), savings(feeds, levels_of(s), item))))
      A.zero_le(Nat.add(Nat.mul(income(feeds, item), 0n), savings(feeds, levels_of(s), item)))
    case 1n++p:
      takes_step(~(x => intake(x, item)), parts, feeds, s, item, den, p, B.tick(B.Plant{parts, feeds}, s), ticked(parts, feeds, s, item, den, real, ok),
        +s2 => takes_all(~item, p, parts, feeds, den, real, ok, s2))

def fleet_sum(+n: Nat, +d: Nat, +made: Nat, +i: Nat, +t: Nat, +c: Nat,
  +le: M.Yes(Nat.is_le(Nat.mul(d, made), Nat.add(Nat.mul(i, t), c)))) ->
    M.Yes(Nat.is_le(Nat.mul(d, Nat.mul(n, made)), Nat.add(Nat.mul(Nat.mul(n, i), t), Nat.mul(n, c)))):
  %turn_product(n, d, made) : M.Yes(Nat.is_le(_, Nat.add(Nat.mul(Nat.mul(n, i), t), Nat.mul(n, c))))
  %Equal.sym(Nat, Nat.mul(Nat.mul(n, i), t), Nat.mul(n, Nat.mul(i, t)), A.mul_assoc(n, i, t)) :
    M.Yes(Nat.is_le(Nat.mul(n, Nat.mul(d, made)), Nat.add(_, Nat.mul(n, c))))
  %A.mul_add(n, Nat.mul(i, t), c) : M.Yes(Nat.is_le(Nat.mul(n, Nat.mul(d, made)), _))
  A.mul_le_mul_l(n, Nat.mul(d, made), Nat.add(Nat.mul(i, t), c), le)

# n copies whose feeds bring no more than the budget draw no more than it.
def draws_within(~out: B.Live -> Nat, +item: M.Item,
  +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +n: Nat, +p: Nat, +budget: Rate.Rate,
  all: @+t:Nat -> Eats(~out, t, parts, feeds, s, item, 1n+p),
  +le: Rate.Le(Rate.Rate{Nat.mul(n, income(feeds, item)), p}, budget)) ->
    Service.draws(~B.Live, ~B.step, ~out, budget, B.Live{B.Plant{parts, feeds}, s}, n):
  +x = {B.Live{B.Plant{parts, feeds}, s} : B.Live}
  +i = income(feeds, item)
  +c = savings(feeds, levels_of(s), item)
  Service.draws_more(~B.Live, ~B.step, ~out, Rate.Rate{Nat.mul(n, i), p}, budget, x, n, le,
    (Nat.mul(n, c), +t =>
      (%Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, x)),
          Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, x)), Service.copies_made(~B.Live, ~B.step, ~out, t, n, x)) :
          I.covers(Nat.mul(1n+p, _), Nat.add(Nat.mul(Nat.mul(n, i), t), Nat.mul(n, c)))
       A.covers_of_le(Nat.mul(1n+p, Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, x))), Nat.add(Nat.mul(Nat.mul(n, i), t), Nat.mul(n, c)),
         fleet_sum(n, 1n+p, C.made(~B.Live, ~B.step, ~out, t, x), i, t, c,
           all(t))))))

def coal_made(t: Nat, +x: B.Live) ->
    {C.made(~B.Live, ~B.step, ~(y => intake(y, M.Coal{})), t, x) == C.made(~B.Live, ~B.step, ~B.coal, t, x) : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, m => Nat.add(B.coal(x), m), C.made(~B.Live, ~B.step, ~(y => intake(y, M.Coal{})), p, B.step(x)),
        C.made(~B.Live, ~B.step, ~B.coal, p, B.step(x)), coal_made(p, B.step(x)))

def coal_eats(+t: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +den: Nat, +ok: M.Yes(in_units(feeds, M.Coal{}, den)), +s: B.State) ->
    Eats(~B.coal, t, parts, feeds, s, M.Coal{}, den):
  %coal_made(t, B.Live{B.Plant{parts, feeds}, s}) : M.Yes(Nat.is_le(Nat.mul(den, _),
    Nat.add(Nat.mul(income(feeds, M.Coal{}), t), savings(feeds, levels_of(s), M.Coal{}))))
  takes_all(~M.Coal{}, t, parts, feeds, den, {==}, ok, s)

def sand_made(t: Nat, +x: B.Live) ->
    {C.made(~B.Live, ~B.step, ~(y => intake(y, M.Sand{})), t, x) == C.made(~B.Live, ~B.step, ~B.sand, t, x) : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, m => Nat.add(B.sand(x), m), C.made(~B.Live, ~B.step, ~(y => intake(y, M.Sand{})), p, B.step(x)),
        C.made(~B.Live, ~B.step, ~B.sand, p, B.step(x)), sand_made(p, B.step(x)))

def sand_eats(+t: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +den: Nat, +ok: M.Yes(in_units(feeds, M.Sand{}, den)), +s: B.State) ->
    Eats(~B.sand, t, parts, feeds, s, M.Sand{}, den):
  %sand_made(t, B.Live{B.Plant{parts, feeds}, s}) : M.Yes(Nat.is_le(Nat.mul(den, _),
    Nat.add(Nat.mul(income(feeds, M.Sand{}), t), savings(feeds, levels_of(s), M.Sand{}))))
  takes_all(~M.Sand{}, t, parts, feeds, den, {==}, ok, s)

# ---- Facts about rates ----

def none() -> Rate.Rate:
  Rate.Rate{0n, 0n}

def thirty() -> Rate.Rate:
  Rate.Rate{30n, 0n}

def eleven() -> Rate.Rate:
  Rate.Rate{11n, 0n}

def add_none(r: Rate.Rate) -> {Rate.add(r, none()) == r : Rate.Rate}:
  match r:
    case Rate.Rate{+n, +p}:
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : {Rate.Rate{Nat.add(_, 0n), Nat.mul(p, 1n)} == Rate.Rate{n, p} : Rate.Rate}
      %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {Rate.Rate{_, Nat.mul(p, 1n)} == Rate.Rate{n, p} : Rate.Rate}
      %Equal.sym(Nat, Nat.mul(p, 1n), p, A.mul_one(p)) : {Rate.Rate{n, _} == Rate.Rate{n, p} : Rate.Rate}
      {==}

def none_add(r: Rate.Rate) -> {Rate.add(none(), r) == r : Rate.Rate}:
  match r:
    case Rate.Rate{+n, +p}:
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : {Rate.Rate{_, Nat.add(p, 0n)} == Rate.Rate{n, p} : Rate.Rate}
      %Equal.sym(Nat, Nat.add(p, 0n), p, A.add_zero(p)) : {Rate.Rate{n, _} == Rate.Rate{n, p} : Rate.Rate}
      {==}

def none_least(+r: Rate.Rate) -> Rate.Le(none(), r):
  A.zero_le(Nat.mul(Rate.num(r), 1n))

def le_first(+r: Rate.Rate, +t: Rate.Rate) -> Rate.Le(r, Rate.add(r, t)):
  %add_none(r) : Rate.Le(_, Rate.add(r, t))
  Rate.add_mono(r, r, none(), t, Rate.refl(r), none_least(t))

def le_second(+r: Rate.Rate, +t: Rate.Rate) -> Rate.Le(t, Rate.add(r, t)):
  %none_add(t) : Rate.Le(_, Rate.add(r, t))
  Rate.add_mono(none(), r, t, t, none_least(r), Rate.refl(t))

def share_small(r: Rate.Rate, t: Rate.Rate, +k: Nat, +le: Rate.Le(r, t)) -> Rate.Le(M.share(r, k), t):
  match r t:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      A.le_trans(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p), Nat.mul(m, 1n+Nat.add(p, Nat.mul(k, 1n+p))), le,
        A.mul_le_mul_l(m, 1n+p, 1n+Nat.add(p, Nat.mul(k, 1n+p)), A.le_add_r(1n+p, Nat.mul(k, 1n+p))))

def share_whole(r: Rate.Rate, t: Rate.Rate, +k: Nat, +le: Rate.Le(r, M.share(t, k))) -> Rate.Le(Rate.scale(1n+k, r), t):
  match r t:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      %Equal.sym(Nat, Nat.mul(Nat.mul(1n+k, n), 1n+q), Nat.mul(1n+k, Nat.mul(n, 1n+q)), A.mul_assoc(1n+k, n, 1n+q)) :
        M.Yes(Nat.is_le(_, Nat.mul(m, 1n+p)))
      %turn_product(n, 1n+k, 1n+q) : M.Yes(Nat.is_le(_, Nat.mul(m, 1n+p)))
      le

def scale_share(+k: Nat, r: Rate.Rate, +e: Nat) -> {M.share(Rate.scale(k, r), e) == Rate.scale(k, M.share(r, e)) : Rate.Rate}:
  match r:
    case Rate.Rate{n, p}:
      {==}

# fast is more than eleven a second.
def not_fast(r: Rate.Rate, +slow: {B.fast(r) == False{} : Bool}) -> Rate.Le(r, eleven()):
  match r:
    case Rate.Rate{+n, +p}:
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : M.Yes(Nat.is_le(_, Nat.mul(11n, 1n+p)))
      A.le_of_lt_false(Nat.mul(11n, 1n+p), n, slow)

def fast_more(r: Rate.Rate, +fast: M.Yes(B.fast(r)), +le: Rate.Le(r, eleven())) -> Empty:
  match r:
    case Rate.Rate{+n, +p}:
      A.lt_not_le(Nat.mul(11n, 1n+p), n, fast,
        (%A.mul_one(n) : M.Yes(Nat.is_le(_, Nat.mul(11n, 1n+p))); le))

def faster_go(+r: Rate.Rate, +s: Rate.Rate, +fast: M.Yes(B.fast(r)), +le: Rate.Le(r, s),
  o: M.Yes(B.fast(s)) | {B.fast(s) == False{} : Bool}) -> M.Yes(B.fast(s)):
  match o:
    case Inl{y}:
      y
    case Inr{+n}:
      Empty.absurd(M.Yes(B.fast(s)), fast_more(r, fast, Rate.trans(r, s, eleven(), le, not_fast(s, n))))

def faster(+r: Rate.Rate, +s: Rate.Rate, +fast: M.Yes(B.fast(r)), +le: Rate.Le(r, s)) -> M.Yes(B.fast(s)):
  faster_go(r, s, fast, le, F.cases(B.fast(s)))

def slower_go(+r: Rate.Rate, +s: Rate.Rate, +slow: {B.fast(s) == False{} : Bool}, +le: Rate.Le(r, s),
  o: M.Yes(B.fast(r)) | {B.fast(r) == False{} : Bool}) -> {B.fast(r) == False{} : Bool}:
  match o:
    case Inl{+y}:
      Empty.absurd({B.fast(r) == False{} : Bool}, fast_more(r, y, Rate.trans(r, s, eleven(), le, not_fast(s, slow))))
    case Inr{n}:
      n

def slower(+r: Rate.Rate, +s: Rate.Rate, +slow: {B.fast(s) == False{} : Bool}, +le: Rate.Le(r, s)) -> {B.fast(r) == False{} : Bool}:
  slower_go(r, s, slow, le, F.cases(B.fast(r)))

def first_of(-X: Data, -Y: Data, p: M.Both(X, Y)) -> X:
  (x, y) = p
  x

def second_of(-X: Data, -Y: Data, p: M.Both(X, Y)) -> Y:
  (x, y) = p
  y

# ---- A new rate for an inlet ----
# u: what one copy uses of the item, b: its share of the supply. An inlet that
# brings at most 11 a second gets u, a faster one min(b, 30).

def pick_least(yes: Bool, b: Rate.Rate) -> Rate.Rate:
  match yes:
    case True{}:
      b
    case False{}:
      thirty()

def top_rate(+b: Rate.Rate) -> Rate.Rate:
  pick_least(Rate.is_le(b, thirty()), b)

def new_rate(fast: Bool, +u: Rate.Rate, +b: Rate.Rate) -> Rate.Rate:
  match fast:
    case True{}:
      top_rate(b)
    case False{}:
      u

def least_facts(yes: Bool, +b: Rate.Rate, +e: {Rate.is_le(b, thirty()) == yes : Bool}) ->
    M.Both(Rate.Le(pick_least(yes, b), b), Rate.Le(pick_least(yes, b), thirty())):
  match yes:
    case True{}:
      (Rate.refl(b), e)
    case False{}:
      (A.lt_le(Nat.mul(30n, Rate.den(b)), Nat.mul(Rate.num(b), 1n), A.lt_of_le_false(Nat.mul(Rate.num(b), 1n), Nat.mul(30n, Rate.den(b)), e)),
        Rate.refl(thirty()))

def least_above(yes: Bool, +b: Rate.Rate, -r: Rate.Rate, rb: Rate.Le(r, b), r30: Rate.Le(r, thirty())) -> Rate.Le(r, pick_least(yes, b)):
  match yes:
    case True{}:
      rb
    case False{}:
      r30

def new_below(fast: Bool, +u: Rate.Rate, +b: Rate.Rate, +ub: Rate.Le(u, b)) -> Rate.Le(new_rate(fast, u, b), b):
  match fast:
    case True{}:
      first_of(Rate.Le(top_rate(b), b), Rate.Le(top_rate(b), thirty()), least_facts(Rate.is_le(b, thirty()), b, {==}))
    case False{}:
      ub

def new_above(fast: Bool, +u: Rate.Rate, +b: Rate.Rate, +ub: Rate.Le(u, b), +u30: Rate.Le(u, thirty())) -> Rate.Le(u, new_rate(fast, u, b)):
  match fast:
    case True{}:
      least_above(Rate.is_le(b, thirty()), b, u, ub, u30)
    case False{}:
      Rate.refl(u)

# Only a phase conveyor takes more than eleven a second, and that one takes 30.
def takes_top(b: B.Block, +r: Rate.Rate, +s: Rate.Rate, +fast: M.Yes(B.fast(r)), +ok: Rate.Le(r, B.carries(b)), +le: Rate.Le(s, thirty())) ->
    Rate.Le(s, B.carries(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Node{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Conveyor{}:
      Empty.absurd(Rate.Le(s, Rate.Rate{4n, 0n}), fast_more(r, fast, Rate.trans(r, Rate.Rate{4n, 0n}, eleven(), ok, {==})))
    case B.Titanium{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Armored{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Plastanium{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Junction{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Bridge{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Phase{}:
      le
    case B.Sorter{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Inverted{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Router{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Distributor{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Overflow{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Underflow{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Unloader{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Driver{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))
    case B.Void{}:
      Empty.absurd(Rate.Le(s, eleven()), fast_more(r, fast, ok))

def new_carried(fast: Bool, +blk: B.Block, +r: Rate.Rate, +e: {B.fast(r) == fast : Bool}, +u: Rate.Rate, +b: Rate.Rate,
  +ur: Rate.Le(u, r), +ok: Rate.Le(r, B.carries(blk))) -> Rate.Le(new_rate(fast, u, b), B.carries(blk)):
  match fast:
    case True{}:
      takes_top(blk, r, top_rate(b), e, ok, second_of(Rate.Le(top_rate(b), b), Rate.Le(top_rate(b), thirty()), least_facts(Rate.is_le(b, thirty()), b, {==})))
    case False{}:
      Rate.trans(u, r, B.carries(blk), ur, ok)

def new_pace(fast: Bool, +r: Rate.Rate, +e: {B.fast(r) == fast : Bool}, +u: Rate.Rate, +b: Rate.Rate,
  +ur: Rate.Le(u, r), +rb: Rate.Le(r, b), +ok: Rate.Le(r, thirty())) -> {B.fast(new_rate(fast, u, b)) == B.fast(r) : Bool}:
  match fast:
    case True{}:
      Equal.trans(Bool, B.fast(top_rate(b)), True{}, B.fast(r),
        faster(r, top_rate(b), e, least_above(Rate.is_le(b, thirty()), b, r, rb, ok)), Equal.sym(Bool, B.fast(r), True{}, e))
    case False{}:
      Equal.trans(Bool, B.fast(u), False{}, B.fast(r), slower(u, r, e, ur), Equal.sym(Bool, B.fast(r), False{}, e))

# ---- Inlets with new rates ----

def price_of(item: M.Item, kc: Rate.Rate, ks: Rate.Rate) -> Rate.Rate:
  match item:
    case M.Coal{}:
      kc
    case o:
      ks

# Every coal inlet brings kc, every other one ks.
def priced(ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate) -> +List<P.Inlet>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, +item, rate}, rest}:
      P.Inlet{x, y, from, item, price_of(item, kc, ks)} <> priced(rest, kc, ks)

def prices(ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate) -> +List<Rate.Rate>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      price_of(item, kc, ks) <> prices(rest, kc, ks)

def refit_prices(ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate) ->
    {L.refit(ins, prices(ins, kc, ks)) == priced(ins, kc, ks) : +List<P.Inlet>}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, rate}, +rest}:
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, r => P.Inlet{x, y, from, item, price_of(item, kc, ks)} <> r,
        L.refit(rest, prices(rest, kc, ks)), priced(rest, kc, ks), refit_prices(rest, kc, ks))

def priced_count(ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate, +i: M.Item) ->
    {B.inlets_of(priced(ins, kc, ks), i) == B.inlets_of(ins, i) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, rate}, +rest}:
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(M.same_item(item, i)), n), B.inlets_of(priced(rest, kc, ks), i),
        B.inlets_of(rest, i), priced_count(rest, kc, ks, i))

# ---- The one inlet of an item ----

def head_fast(same: Bool, r: Bool, rest: Bool) -> Bool:
  match same:
    case True{}:
      r
    case False{}:
      rest

# Whether the first inlet of the item brings more than 11 a second.
def swift(ins: +List<P.Inlet>, +i: M.Item) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      head_fast(M.same_item(item, i), B.fast(rate), swift(rest, i))

def alike(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} c:
      c
    case False{} c:
      Bool.not(c)

def alike_self(a: Bool) -> M.Yes(alike(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def alike_eq(a: Bool, b: Bool, e: M.Yes(alike(a, b))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(e))

def eq_alike(-a: Bool, +b: Bool, e: {a == b : Bool}) -> M.Yes(alike(a, b)):
  %Equal.sym(Bool, a, b, e) : M.Yes(alike(_, b))
  alike_self(b)

# An inlet of the item brings from u to b, and more than 11 or not as sw says.
def in_range(same: Bool, +r: Rate.Rate, +u: Rate.Rate, +b: Rate.Rate, sw: Bool) -> Bool:
  Bool.not(same) || (Rate.is_le(u, r) && (Rate.is_le(r, b) && alike(B.fast(r), sw)))

def ranged(ins: +List<P.Inlet>, +i: M.Item, +u: Rate.Rate, +b: Rate.Rate, +sw: Bool) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, +rate}, rest}:
      in_range(M.same_item(item, i), rate, u, b, sw) && ranged(rest, i, u, b, sw)

def no_total_go(same: Bool, -r: Rate.Rate, -t: Rate.Rate, -n: Nat, e: {Nat.add(M.ones(same), n) == 0n : Nat},
  next: {n == 0n : Nat} -> {t == none() : Rate.Rate}) -> {P.counted(same, r, t) == none() : Rate.Rate}:
  match same:
    case True{}:
      Empty.absurd({Rate.add(r, t) == none() : Rate.Rate}, A.succ_zero(n, e))
    case False{}:
      next(e)

def no_total(ins: +List<P.Inlet>, +i: M.Item, e: {B.inlets_of(ins, i) == 0n : Nat}) -> {P.total(ins, i) == none() : Rate.Rate}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, rate}, +rest}:
      no_total_go(M.same_item(item, i), rate, P.total(rest, i), B.inlets_of(rest, i), e, h => no_total(rest, i, h))

def no_ranged_go(same: Bool, -r: Rate.Rate, -u: Rate.Rate, -b: Rate.Rate, -sw: Bool, -m: Bool, -n: Nat,
  e: {Nat.add(M.ones(same), n) == 0n : Nat}, next: {n == 0n : Nat} -> M.Yes(m)) -> M.Yes(in_range(same, r, u, b, sw) && m):
  match same:
    case True{}:
      Empty.absurd(M.Yes(in_range(True{}, r, u, b, sw) && m), A.succ_zero(n, e))
    case False{}:
      next(e)

def no_ranged(ins: +List<P.Inlet>, +i: M.Item, +u: Rate.Rate, +b: Rate.Rate, +sw: Bool, e: {B.inlets_of(ins, i) == 0n : Nat}) ->
    M.Yes(ranged(ins, i, u, b, sw)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +rate}, +rest}:
      no_ranged_go(M.same_item(item, i), rate, u, b, sw, ranged(rest, i, u, b, sw), B.inlets_of(rest, i), e,
        h => no_ranged(rest, i, u, b, sw, h))

def one_ranged_go(same: Bool, +r: Rate.Rate, +i: M.Item, +rest: +List<P.Inlet>, +u: Rate.Rate, +b: Rate.Rate,
  +e: {Nat.add(M.ones(same), B.inlets_of(rest, i)) == 1n : Nat}, +ut: Rate.Le(u, P.counted(same, r, P.total(rest, i))),
  +tb: Rate.Le(P.counted(same, r, P.total(rest, i)), b),
  next: {B.inlets_of(rest, i) == 1n : Nat} -> Rate.Le(u, P.total(rest, i)) -> Rate.Le(P.total(rest, i), b) ->
    M.Yes(ranged(rest, i, u, b, swift(rest, i)))) ->
    M.Yes(in_range(same, r, u, b, head_fast(same, B.fast(r), swift(rest, i))) &&
      ranged(rest, i, u, b, head_fast(same, B.fast(r), swift(rest, i)))):
  match same:
    case False{}:
      next(e, ut, tb)
    case True{}:
      +z = A.succ_inj(B.inlets_of(rest, i), 0n, e)
      +t = {Equal.trans(Rate.Rate, Rate.add(r, P.total(rest, i)), Rate.add(r, none()), r,
        Equal.cong(Rate.Rate, Rate.Rate, x => Rate.add(r, x), P.total(rest, i), none(), no_total(rest, i, z)), add_none(r)) :
          {Rate.add(r, P.total(rest, i)) == r : Rate.Rate}}
      M.joined(in_range(True{}, r, u, b, B.fast(r)), ranged(rest, i, u, b, B.fast(r)),
        M.joined(Rate.is_le(u, r), Rate.is_le(r, b) && alike(B.fast(r), B.fast(r)), (%t : Rate.Le(u, _); ut),
          M.joined(Rate.is_le(r, b), alike(B.fast(r), B.fast(r)), (%t : Rate.Le(_, b); tb), alike_self(B.fast(r)))),
        no_ranged(rest, i, u, b, B.fast(r), z))

# The only inlet of an item brings all of it.
def one_ranged(ins: +List<P.Inlet>, +i: M.Item, +u: Rate.Rate, +b: Rate.Rate, +e: {B.inlets_of(ins, i) == 1n : Nat},
  +ut: Rate.Le(u, P.total(ins, i)), +tb: Rate.Le(P.total(ins, i), b)) -> M.Yes(ranged(ins, i, u, b, swift(ins, i))):
  match ins:
    case Nil{}:
      Empty.absurd(M.Yes(True{}), A.zero_succ(0n, e))
    case Con{P.Inlet{x, y, from, +item, +rate}, +rest}:
      one_ranged_go(M.same_item(item, i), rate, i, rest, u, b, e, ut, tb, h => p => q => one_ranged(rest, i, u, b, h, p, q))

def carries_least(b: B.Block) -> Rate.Le(B.carries(b), thirty()):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

# ---- Each inlet block takes its new rate ----

def usable(+s: Maybe<&2, B.Spot>, +item: M.Item, +r: Rate.Rate, +k: Rate.Rate) -> Bool:
  L.takes(s, k) && (alike(B.fast(k), B.fast(r)) && B.is_input(item))

def usable_all(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +kc: Rate.Rate, +ks: Rate.Rate) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{+x, +y, from, +item, +rate}, rest}:
      usable(B.find(tiles, 0n, x, y), item, rate, price_of(item, kc, ks)) && usable_all(rest, tiles, kc, ks)

def one_usable(+blk: B.Block, +k: Nat, +tx: Nat, +ty: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>,
  +links: +List<Game.Link>, +bs: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate, +u: Rate.Rate,
  +b: Rate.Rate, +sw: Bool,
  +ok: M.Yes(B.inlet_at(Some{B.Spot{k, B.Tile{blk, tx, ty, rot, set, to, links}}}, bs, x, y, from, item, r)),
  +rg: M.Yes(in_range(True{}, r, u, b, sw))) ->
    M.Both(M.Yes(usable(Some{B.Spot{k, B.Tile{blk, tx, ty, rot, set, to, links}}}, item, r, new_rate(sw, u, b))),
      M.Yes(B.inlet_at(Some{B.Spot{k, B.Tile{blk, tx, ty, rot, set, to, links}}}, bs, x, y, from, item, new_rate(sw, u, b)))):
  +c1 = B.is_port(blk)
  +c2 = B.looks_out(bs, x, y, from)
  +c3 = B.is_input(item)
  +c4 = Rate.is_le(r, B.carries(blk))
  +o1 = M.right(c1, c2 && (c3 && c4), ok)
  +o2 = M.right(c2, c3 && c4, o1)
  +car = {M.right(c3, c4, o2) : Rate.Le(r, B.carries(blk))}
  +inp = M.left(c3, c4, o2)
  +g2 = M.right(Rate.is_le(u, r), Rate.is_le(r, b) && alike(B.fast(r), sw), rg)
  +ur = {M.left(Rate.is_le(u, r), Rate.is_le(r, b) && alike(B.fast(r), sw), rg) : Rate.Le(u, r)}
  +rb = {M.left(Rate.is_le(r, b), alike(B.fast(r), sw), g2) : Rate.Le(r, b)}
  +e = alike_eq(B.fast(r), sw, M.right(Rate.is_le(r, b), alike(B.fast(r), sw), g2))
  +n = new_rate(sw, u, b)
  +nc = {new_carried(sw, blk, r, e, u, b, ur, car) : Rate.Le(n, B.carries(blk))}
  +np = new_pace(sw, r, e, u, b, ur, rb, Rate.trans(r, B.carries(blk), thirty(), car, carries_least(blk)))
  (M.joined(Rate.is_le(n, B.carries(blk)), alike(B.fast(n), B.fast(r)) && c3, nc,
     M.joined(alike(B.fast(n), B.fast(r)), c3, eq_alike(B.fast(n), B.fast(r), np), inp)),
   M.joined(c1, c2 && (c3 && Rate.is_le(n, B.carries(blk))), M.left(c1, c2 && (c3 && c4), ok),
     M.joined(c2, c3 && Rate.is_le(n, B.carries(blk)), M.left(c2, c3 && c4, o1),
       M.joined(c3, Rate.is_le(n, B.carries(blk)), inp, nc))))

def one_usable_at(s: Maybe<&2, B.Spot>, +bs: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate,
  +u: Rate.Rate, +b: Rate.Rate, +sw: Bool, +ok: M.Yes(B.inlet_at(s, bs, x, y, from, item, r)),
  +rg: M.Yes(in_range(True{}, r, u, b, sw))) ->
    M.Both(M.Yes(usable(s, item, r, new_rate(sw, u, b))), M.Yes(B.inlet_at(s, bs, x, y, from, item, new_rate(sw, u, b)))):
  match s:
    case None{}:
      Empty.absurd(M.Both(M.Yes(usable(None{}, item, r, new_rate(sw, u, b))), M.Yes(B.inlet_at(None{}, bs, x, y, from, item, new_rate(sw, u, b)))), M.clash(ok))
    case Some{B.Spot{+k, B.Tile{+blk, +tx, +ty, +rot, +set, +to, +links}}}:
      one_usable(blk, k, tx, ty, rot, set, to, links, bs, x, y, from, item, r, u, b, sw, ok, rg)

def no_silicon(s: Maybe<&2, B.Spot>, +bs: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +r: Rate.Rate,
  +ok: M.Yes(B.inlet_at(s, bs, x, y, from, M.Silicon{}, r))) -> Empty:
  match s:
    case None{}:
      M.clash(ok)
    case Some{B.Spot{+k, B.Tile{+blk, +tx, +ty, +rot, +set, +to, +links}}}:
      +c1 = B.is_port(blk)
      +c2 = B.looks_out(bs, x, y, from)
      M.clash(M.right(c2, False{} && Rate.is_le(r, B.carries(blk)), M.right(c1, c2 && (False{} && Rate.is_le(r, B.carries(blk))), ok)))

def item_usable(item: M.Item, +s: Maybe<&2, B.Spot>, +bs: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +r: Rate.Rate,
  +uc: Rate.Rate, +bc: Rate.Rate, +sc: Bool, +us: Rate.Rate, +bs2: Rate.Rate, +ss: Bool,
  +ok: M.Yes(B.inlet_at(s, bs, x, y, from, item, r)), +rc: M.Yes(in_range(M.same_item(item, M.Coal{}), r, uc, bc, sc)),
  +rs: M.Yes(in_range(M.same_item(item, M.Sand{}), r, us, bs2, ss))) ->
    M.Both(M.Yes(usable(s, item, r, price_of(item, new_rate(sc, uc, bc), new_rate(ss, us, bs2)))),
      M.Yes(B.inlet_at(s, bs, x, y, from, item, price_of(item, new_rate(sc, uc, bc), new_rate(ss, us, bs2))))):
  match item:
    case M.Coal{}:
      one_usable_at(s, bs, x, y, from, M.Coal{}, r, uc, bc, sc, ok, rc)
    case M.Sand{}:
      one_usable_at(s, bs, x, y, from, M.Sand{}, r, us, bs2, ss, ok, rs)
    case M.Silicon{}:
      Empty.absurd(M.Both(M.Yes(usable(s, M.Silicon{}, r, new_rate(ss, us, bs2))),
        M.Yes(B.inlet_at(s, bs, x, y, from, M.Silicon{}, new_rate(ss, us, bs2)))), no_silicon(s, bs, x, y, from, r, ok))

def both_and(-a: Bool, -b: Bool, -c: Bool, -d: Bool, p: M.Both(M.Yes(a), M.Yes(b)), q: M.Both(M.Yes(c), M.Yes(d))) ->
    M.Both(M.Yes(a && c), M.Yes(b && d)):
  (x, y) = p
  (z, w) = q
  (M.joined(a, c, x, z), M.joined(b, d, y, w))

def all_usable(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +bs: B.Bounds,
  +uc: Rate.Rate, +bc: Rate.Rate, +sc: Bool, +us: Rate.Rate, +bs2: Rate.Rate, +ss: Bool,
  +ok: M.Yes(B.inlets_ok(ins, tiles, bs)), +rc: M.Yes(ranged(ins, M.Coal{}, uc, bc, sc)), +rs: M.Yes(ranged(ins, M.Sand{}, us, bs2, ss))) ->
    M.Both(M.Yes(usable_all(ins, tiles, new_rate(sc, uc, bc), new_rate(ss, us, bs2))),
      M.Yes(B.inlets_ok(priced(ins, new_rate(sc, uc, bc), new_rate(ss, us, bs2)), tiles, bs))):
  match ins:
    case Nil{}:
      ({==}, {==})
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(tiles, 0n, x, y)
      +k = price_of(item, new_rate(sc, uc, bc), new_rate(ss, us, bs2))
      +o = B.inlet_at(s, bs, x, y, from, item, r)
      +a = in_range(M.same_item(item, M.Coal{}), r, uc, bc, sc)
      +b = in_range(M.same_item(item, M.Sand{}), r, us, bs2, ss)
      +kc = new_rate(sc, uc, bc)
      +ks = new_rate(ss, us, bs2)
      both_and(usable(s, item, r, k), B.inlet_at(s, bs, x, y, from, item, k), usable_all(rest, tiles, kc, ks),
        B.inlets_ok(priced(rest, kc, ks), tiles, bs),
        item_usable(item, s, bs, x, y, from, r, uc, bc, sc, us, bs2, ss, M.left(o, B.inlets_ok(rest, tiles, bs), ok),
          M.left(a, ranged(rest, M.Coal{}, uc, bc, sc), rc), M.left(b, ranged(rest, M.Sand{}, us, bs2, ss), rs)),
        all_usable(rest, tiles, bs, uc, bc, sc, us, bs2, ss, M.right(o, B.inlets_ok(rest, tiles, bs), ok),
          M.right(a, ranged(rest, M.Coal{}, uc, bc, sc), rc), M.right(b, ranged(rest, M.Sand{}, us, bs2, ss), rs)))

# ---- The new rates are offered, and what they are offered is offered (P11) ----

# At least what a copy uses, for either item.
def Covers_use(+q: Rate.Request, +kc: Rate.Rate, +ks: Rate.Rate) -> Data:
  M.Both(Rate.Le(L.use(q, M.Coal{}), kc), Rate.Le(L.use(q, M.Sand{}), ks))

def use_price(item: M.Item, +q: Rate.Request, +kc: Rate.Rate, +ks: Rate.Rate, c: Covers_use(q, kc, ks)) ->
    Rate.Le(L.use(q, item), price_of(item, kc, ks)):
  match item:
    case M.Coal{}:
      first_of(Rate.Le(L.use(q, M.Coal{}), kc), Rate.Le(L.use(q, M.Sand{}), ks), c)
    case M.Sand{}:
      second_of(Rate.Le(L.use(q, M.Coal{}), kc), Rate.Le(L.use(q, M.Sand{}), ks), c)
    case M.Silicon{}:
      none_least(ks)

def or_right(a: Bool, +b: Bool, e: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def hit_total(+item: M.Item, +r: Rate.Rate, +t: Rate.Rate) -> {P.counted(M.same_item(item, item), r, t) == Rate.add(r, t) : Rate.Rate}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

# An inlet that brings what is used is offered, whatever the others bring.
def enough_alone(+u: Rate.Rate, +item: M.Item, +r: Rate.Rate, +others: +List<P.Inlet>, +x: Nat, +y: Nat, +from: Game.Rot,
  +le: Rate.Le(u, r)) -> Rate.Le(u, P.total(P.Inlet{x, y, from, item, r} <> others, item)):
  %Equal.sym(Rate.Rate, P.counted(M.same_item(item, item), r, P.total(others, item)), Rate.add(r, P.total(others, item)),
      hit_total(item, r, P.total(others, item))) : Rate.Le(u, _)
  Rate.trans(u, r, Rate.add(r, P.total(others, item)), le, le_first(r, P.total(others, item)))

# Rates offered to the priced inlets, as rates offered to the inlets before.
def through(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +kc: Rate.Rate, +ks: Rate.Rate) -> +List<Rate.Rate>:
  match ins rs:
    case Nil{} _:
      Nil{}
    case Con{P.Inlet{x, y, from, item, rate}, rest} Nil{}:
      price_of(item, kc, ks) <> through(rest, Nil{}, kc, ks)
    case Con{P.Inlet{x, y, from, item, rate}, rest} Con{r, more}:
      r <> through(rest, more, kc, ks)

def refit_none(ins: +List<P.Inlet>) -> {L.refit(ins, Nil{}) == ins : +List<P.Inlet>}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      {==}

def refit_through(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +kc: Rate.Rate, +ks: Rate.Rate) ->
    {L.refit(ins, through(ins, rs, kc, ks)) == L.refit(priced(ins, kc, ks), rs) : +List<P.Inlet>}:
  match ins rs:
    case Nil{} _:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, rate}, +rest} Nil{}:
      +k = price_of(item, kc, ks)
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, r => P.Inlet{x, y, from, item, k} <> r, L.refit(rest, through(rest, Nil{}, kc, ks)),
        priced(rest, kc, ks), Equal.trans(+List<P.Inlet>, L.refit(rest, through(rest, Nil{}, kc, ks)), L.refit(priced(rest, kc, ks), Nil{}),
          priced(rest, kc, ks), refit_through(rest, Nil{}, kc, ks), refit_none(priced(rest, kc, ks))))
    case Con{P.Inlet{+x, +y, +from, +item, rate}, +rest} Con{+r, +more}:
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, t => P.Inlet{x, y, from, item, r} <> t, L.refit(rest, through(rest, more, kc, ks)),
        L.refit(priced(rest, kc, ks), more), refit_through(rest, more, kc, ks))

# Together, xs and ys have one inlet of the item.
def One(+xs: +List<P.Inlet>, +ys: +List<P.Inlet>, +i: M.Item) -> Data:
  {Nat.add(B.inlets_of(xs, i), B.inlets_of(ys, i)) == 1n : Nat}

def count_append(xs: +List<P.Inlet>, +ys: +List<P.Inlet>, +i: M.Item) ->
    {B.inlets_of(List.append(&2, P.Inlet, xs, ys), i) == Nat.add(B.inlets_of(xs, i), B.inlets_of(ys, i)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, rate}, +rest}:
      +o = M.ones(M.same_item(item, i))
      %Equal.sym(Nat, Nat.add(Nat.add(o, B.inlets_of(rest, i)), B.inlets_of(ys, i)), Nat.add(o, Nat.add(B.inlets_of(rest, i), B.inlets_of(ys, i))),
          A.add_assoc(o, B.inlets_of(rest, i), B.inlets_of(ys, i))) :
        {Nat.add(o, B.inlets_of(List.append(&2, P.Inlet, rest, ys), i)) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(o, n), B.inlets_of(List.append(&2, P.Inlet, rest, ys), i),
        Nat.add(B.inlets_of(rest, i), B.inlets_of(ys, i)), count_append(rest, ys, i))

# One inlet moves from ys to xs.
def one_moves(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate, +s: Rate.Rate, +xs: +List<P.Inlet>,
  +ys: +List<P.Inlet>, +i: M.Item, +one: One(xs, P.Inlet{x, y, from, item, r} <> ys, i)) -> One(P.Inlet{x, y, from, item, s} <> xs, ys, i):
  +o = M.ones(M.same_item(item, i))
  +a = B.inlets_of(xs, i)
  +b = B.inlets_of(ys, i)
  %Equal.sym(Nat, Nat.add(Nat.add(o, a), b), Nat.add(o, Nat.add(a, b)), A.add_assoc(o, a, b)) : {_ == 1n : Nat}
  %A.add_left_comm(a, o, b) : {_ == 1n : Nat}
  one

def others_none(item: M.Item, +xs: +List<P.Inlet>, +ys: +List<P.Inlet>, +x: Nat, +y: Nat, +from: Game.Rot, +r: Rate.Rate,
  one: {Nat.add(B.inlets_of(xs, item), 1n+B.inlets_of(ys, item)) == 1n : Nat}) ->
    {P.total(List.append(&2, P.Inlet, xs, ys), item) == none() : Rate.Rate}:
  +j = item
  no_total(List.append(&2, P.Inlet, xs, ys), j,
    Equal.trans(Nat, B.inlets_of(List.append(&2, P.Inlet, xs, ys), j), Nat.add(B.inlets_of(xs, j), B.inlets_of(ys, j)), 0n,
      count_append(xs, ys, j), A.succ_inj(Nat.add(B.inlets_of(xs, j), B.inlets_of(ys, j)), 0n,
        (%A.add_succ(B.inlets_of(xs, j), B.inlets_of(ys, j)) : {_ == 1n : Nat}; one))))

# What the law asks of an offer to a priced inlet: at least its price or at
# least the use with the others. The others bring none, so at least the use.
def offer_uses(either: Bool, +item: M.Item, +u: Rate.Rate, +k: Rate.Rate, +r: Rate.Rate, +others: +List<P.Inlet>,
  +x: Nat, +y: Nat, +from: Game.Rot, +e: {Rate.is_le(k, r) == either : Bool}, +uk: Rate.Le(u, k),
  +zero: {P.total(others, item) == none() : Rate.Rate},
  +ok: M.Yes(either || Rate.is_le(u, P.total(P.Inlet{x, y, from, item, r} <> others, item)))) -> Rate.Le(u, r):
  match either:
    case True{}:
      Rate.trans(u, k, r, uk, e)
    case False{}:
      %add_none(r) : Rate.Le(u, _)
      %zero : Rate.Le(u, Rate.add(r, _))
      %hit_total(item, r, P.total(others, item)) : Rate.Le(u, _)
      ok

def offer_nothing(ins: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request) ->
    M.Yes(L.offer(ins, Nil{}, before, tiles, q)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      {==}

def one_of(item: M.Item, +xs: +List<P.Inlet>, +ys: +List<P.Inlet>, +x: Nat, +y: Nat, +from: Game.Rot, +r: Rate.Rate,
  +inp: M.Yes(B.is_input(item)), +hc: One(xs, P.Inlet{x, y, from, item, r} <> ys, M.Coal{}),
  +hs: One(xs, P.Inlet{x, y, from, item, r} <> ys, M.Sand{})) -> {P.total(List.append(&2, P.Inlet, xs, ys), item) == none() : Rate.Rate}:
  match item:
    case M.Coal{}:
      others_none(M.Coal{}, xs, ys, x, y, from, r, hc)
    case M.Sand{}:
      others_none(M.Sand{}, xs, ys, x, y, from, r, hs)
    case M.Silicon{}:
      Empty.absurd({P.total(List.append(&2, P.Inlet, xs, ys), M.Silicon{}) == none() : Rate.Rate}, M.clash(inp))

# bd, bp: the inlets before these, as the design and as the priced design has them.
def offer_through(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +bd: +List<P.Inlet>, +bp: +List<P.Inlet>, +tiles: +List<B.Tile>,
  +q: Rate.Request, +kc: Rate.Rate, +ks: Rate.Rate, +cover: Covers_use(q, kc, ks), +use_ok: M.Yes(usable_all(ins, tiles, kc, ks)),
  +hc: One(bp, priced(ins, kc, ks), M.Coal{}), +hs: One(bp, priced(ins, kc, ks), M.Sand{}),
  +ok: M.Yes(L.offer(priced(ins, kc, ks), rs, bp, tiles, q))) ->
    M.Yes(L.offer(ins, through(ins, rs, kc, ks), bd, tiles, q)):
  match ins rs:
    case Nil{} _:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Nil{}:
      +k = price_of(item, kc, ks)
      +s = B.find(tiles, 0n, x, y)
      +mine = usable(s, item, old, k)
      +t = {P.Inlet{x, y, from, item, k} <> List.append(&2, P.Inlet, bd, rest) : +List<P.Inlet>}
      +u1 = M.left(mine, usable_all(rest, tiles, kc, ks), use_ok)
      +e1 = Rate.is_le(old, k)
      +e2 = Rate.is_le(L.use(q, item), P.total(t, item))
      +more = L.offer(rest, through(rest, Nil{}, kc, ks), P.Inlet{x, y, from, item, old} <> bd, tiles, q)
      M.joined(L.takes(s, k), (e1 || e2) && more, M.left(L.takes(s, k), alike(B.fast(k), B.fast(old)) && B.is_input(item), u1),
        M.joined(e1 || e2, more,
          or_right(e1, e2, enough_alone(L.use(q, item), item, k, List.append(&2, P.Inlet, bd, rest), x, y, from, use_price(item, q, kc, ks, cover))),
          offer_through(rest, Nil{}, P.Inlet{x, y, from, item, old} <> bd, P.Inlet{x, y, from, item, k} <> bp, tiles, q, kc, ks, cover,
            M.right(mine, usable_all(rest, tiles, kc, ks), use_ok),
            one_moves(x, y, from, item, k, k, bp, priced(rest, kc, ks), M.Coal{}, hc),
            one_moves(x, y, from, item, k, k, bp, priced(rest, kc, ks), M.Sand{}, hs), offer_nothing(priced(rest, kc, ks), P.Inlet{x, y, from, item, k} <> bp, tiles, q))))
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +rmore}:
      +k = price_of(item, kc, ks)
      +s = B.find(tiles, 0n, x, y)
      +mine = usable(s, item, old, k)
      +u = L.use(q, item)
      +t = {P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, bd, rest) : +List<P.Inlet>}
      +tp = {P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, bp, priced(rest, kc, ks)) : +List<P.Inlet>}
      +u1 = M.left(mine, usable_all(rest, tiles, kc, ks), use_ok)
      +inp = M.right(alike(B.fast(k), B.fast(old)), B.is_input(item), M.right(L.takes(s, k), alike(B.fast(k), B.fast(old)) && B.is_input(item), u1))
      +f1 = Rate.is_le(k, r)
      +f2 = Rate.is_le(u, P.total(tp, item))
      +pmore = L.offer(priced(rest, kc, ks), rmore, P.Inlet{x, y, from, item, k} <> bp, tiles, q)
      +ok2 = M.right(L.takes(s, r), (f1 || f2) && pmore, ok)
      +ur = {offer_uses(f1, item, u, k, r, List.append(&2, P.Inlet, bp, priced(rest, kc, ks)), x, y, from, {==},
        use_price(item, q, kc, ks, cover), one_of(item, bp, priced(rest, kc, ks), x, y, from, k, inp, hc, hs), M.left(f1 || f2, pmore, ok2)) : Rate.Le(u, r)}
      +e1 = Rate.is_le(old, r)
      +e2 = Rate.is_le(u, P.total(t, item))
      +more = L.offer(rest, through(rest, rmore, kc, ks), P.Inlet{x, y, from, item, old} <> bd, tiles, q)
      M.joined(L.takes(s, r), (e1 || e2) && more, M.left(L.takes(s, r), (f1 || f2) && pmore, ok),
        M.joined(e1 || e2, more, or_right(e1, e2, enough_alone(u, item, r, List.append(&2, P.Inlet, bd, rest), x, y, from, ur)),
          offer_through(rest, rmore, P.Inlet{x, y, from, item, old} <> bd, P.Inlet{x, y, from, item, k} <> bp, tiles, q, kc, ks, cover,
            M.right(mine, usable_all(rest, tiles, kc, ks), use_ok),
            one_moves(x, y, from, item, k, k, bp, priced(rest, kc, ks), M.Coal{}, hc),
            one_moves(x, y, from, item, k, k, bp, priced(rest, kc, ks), M.Sand{}, hs), M.right(f1 || f2, pmore, ok2))))

def through_none(ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate) -> {through(ins, Nil{}, kc, ks) == prices(ins, kc, ks) : +List<Rate.Rate>}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, rate}, +rest}:
      Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, r => price_of(item, kc, ks) <> r, through(rest, Nil{}, kc, ks), prices(rest, kc, ks),
        through_none(rest, kc, ks))


# ---- The new rates move no block ----

def bare_lead(l: B.Lead) -> B.Lead:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      B.Lead{item, entry, at, dir, none()}

def bare_leads(ls: +List<B.Lead>) -> +List<B.Lead>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, rest}:
      bare_lead(l) <> bare_leads(rest)

def keep_bare(yes: Bool, l: B.Lead, rest: +List<B.Lead>) -> {bare_leads(B.keep(yes, l, rest)) == B.keep(yes, bare_lead(l), bare_leads(rest)) : +List<B.Lead>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def item_bare(l: B.Lead) -> {B.lead_item(bare_lead(l)) == B.lead_item(l) : M.Item}:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      {==}

def group_bare(ls: +List<B.Lead>, +i: M.Item, +want: Bool) -> {bare_leads(B.group(ls, i, want)) == B.group(bare_leads(ls), i, want) : +List<B.Lead>}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      +yes = Bool.not(Bool.xor(M.same_item(B.lead_item(l), i), want))
      %group_bare(rest, i, want) : {bare_leads(B.keep(yes, l, B.group(rest, i, want))) ==
        B.keep(Bool.not(Bool.xor(M.same_item(B.lead_item(bare_lead(l)), i), want)), bare_lead(l), _) : +List<B.Lead>}
      %Equal.sym(M.Item, B.lead_item(bare_lead(l)), B.lead_item(l), item_bare(l)) :
        {bare_leads(B.keep(yes, l, B.group(rest, i, want))) ==
          B.keep(Bool.not(Bool.xor(M.same_item(_, i), want)), bare_lead(l), bare_leads(B.group(rest, i, want))) : +List<B.Lead>}
      keep_bare(yes, l, B.group(rest, i, want))

def first_bare(ls: +List<B.Lead>) -> {B.first_item(bare_leads(ls)) == B.first_item(ls) : M.Item}:
  match ls:
    case Nil{}:
      {==}
    case Con{l, rest}:
      item_bare(l)

def bare_append(xs: +List<B.Lead>, -ys: +List<B.Lead>) ->
    {bare_leads(List.append(&2, B.Lead, xs, ys)) == List.append(&2, B.Lead, bare_leads(xs), bare_leads(ys)) : +List<B.Lead>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+l, rest}:
      Equal.cong(+List<B.Lead>, +List<B.Lead>, r => bare_lead(l) <> r, bare_leads(List.append(&2, B.Lead, rest, ys)),
        List.append(&2, B.Lead, bare_leads(rest), bare_leads(ys)), bare_append(rest, ys))

def grouped_bare(+ls: +List<B.Lead>) -> {bare_leads(B.grouped(ls)) == B.grouped(bare_leads(ls)) : +List<B.Lead>}:
  +i = B.first_item(ls)
  %Equal.sym(M.Item, B.first_item(bare_leads(ls)), i, first_bare(ls)) :
    {bare_leads(B.grouped(ls)) == List.append(&2, B.Lead, B.group(bare_leads(ls), _, True{}), B.group(bare_leads(ls), _, False{})) : +List<B.Lead>}
  %group_bare(ls, i, True{}) : {bare_leads(B.grouped(ls)) == List.append(&2, B.Lead, _, B.group(bare_leads(ls), i, False{})) : +List<B.Lead>}
  %group_bare(ls, i, False{}) : {bare_leads(B.grouped(ls)) == List.append(&2, B.Lead, bare_leads(B.group(ls, i, True{})), _) : +List<B.Lead>}
  bare_append(B.group(ls, i, True{}), B.group(ls, i, False{}))

def backs_bare(ls: +List<B.Lead>) -> {B.backs(bare_leads(ls)) == B.backs(ls) : +List<B.Tile>}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, +at, +dir, rate}, rest}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, r => B.outside(B.Conveyor{}, at, dir, None{}) <> r, B.backs(bare_leads(rest)), B.backs(rest), backs_bare(rest))

# The backs depend on the leads only up to their rates.
def backs_same(+xs: +List<B.Lead>, +ys: +List<B.Lead>, +e: {bare_leads(xs) == bare_leads(ys) : +List<B.Lead>}) ->
    {B.backs(B.grouped(xs)) == B.backs(B.grouped(ys)) : +List<B.Tile>}:
  %backs_bare(B.grouped(xs)) : {_ == B.backs(B.grouped(ys)) : +List<B.Tile>}
  %backs_bare(B.grouped(ys)) : {B.backs(bare_leads(B.grouped(xs))) == _ : +List<B.Tile>}
  %Equal.sym(+List<B.Lead>, bare_leads(B.grouped(xs)), B.grouped(bare_leads(xs)), grouped_bare(xs)) :
    {B.backs(_) == B.backs(bare_leads(B.grouped(ys))) : +List<B.Tile>}
  %Equal.sym(+List<B.Lead>, bare_leads(B.grouped(ys)), B.grouped(bare_leads(ys)), grouped_bare(ys)) :
    {B.backs(B.grouped(bare_leads(xs))) == B.backs(_) : +List<B.Tile>}
  %e : {B.backs(B.grouped(bare_leads(xs))) == B.backs(B.grouped(_)) : +List<B.Tile>}
  {==}

def bare_led(l: B.Led) -> B.Led:
  match l:
    case B.Led{extra, lead, own}:
      B.Led{extra, bare_lead(lead), own}

def led_bare(e: B.Entry, s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, r: Rate.Rate, t: Rate.Rate) ->
    {bare_led(B.led(e, s, k, x, y, from, item, r)) == bare_led(B.led(e, s, k, x, y, from, item, t)) : B.Led}:
  match e:
    case B.Direct{}:
      {==}
    case B.Pushed{b}:
      {==}
    case B.Beamed{+b}:
      {==}

def bare_joined(l: B.Leads) -> B.Leads:
  match l:
    case B.Leads{es, ls, gs}:
      B.Leads{es, bare_leads(ls), gs}

def join_bare(l: B.Led, +k: Nat, rest: B.Leads) -> {bare_joined(B.join(l, k, rest)) == B.join(bare_led(l), k, bare_joined(rest)) : B.Leads}:
  match l:
    case B.Led{extra, lead, own}:
      match rest:
        case B.Leads{es, ls, gs}:
          {==}

def next_bare(l: B.Led, k: Nat) -> {B.next(bare_led(l), k) == B.next(l, k) : Nat}:
  match l:
    case B.Led{None{}, lead, own}:
      {==}
    case B.Led{Some{t}, lead, own}:
      {==}

def kind_same(s: Maybe<&2, B.Spot>, +from: Game.Rot, r: Rate.Rate, +t: Rate.Rate, +e: {B.fast(r) == B.fast(t) : Bool}) ->
    {B.entry_kind(s, from, r) == B.entry_kind(s, from, t) : B.Entry}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+b, x, y, +rot, item, +to, links}}}:
      %e : {B.entry_kind(Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}, from, r) == B.entry_of(b, P.same_rot(rot, B.back(from)), B.no_link(to), _) : B.Entry}
      {==}

def join_same(+a: B.Led, +b: B.Led, +k: Nat, +ra: B.Leads, +rb: B.Leads, +e: {bare_led(a) == bare_led(b) : B.Led},
  +r: {bare_joined(ra) == bare_joined(rb) : B.Leads}) -> {bare_joined(B.join(a, k, ra)) == bare_joined(B.join(b, k, rb)) : B.Leads}:
  %Equal.sym(B.Leads, bare_joined(B.join(a, k, ra)), B.join(bare_led(a), k, bare_joined(ra)), join_bare(a, k, ra)) :
    {_ == bare_joined(B.join(b, k, rb)) : B.Leads}
  %Equal.sym(B.Leads, bare_joined(B.join(b, k, rb)), B.join(bare_led(b), k, bare_joined(rb)), join_bare(b, k, rb)) :
    {B.join(bare_led(a), k, bare_joined(ra)) == _ : B.Leads}
  %e : {B.join(bare_led(a), k, bare_joined(ra)) == B.join(_, k, bare_joined(rb)) : B.Leads}
  %r : {B.join(bare_led(a), k, bare_joined(ra)) == B.join(bare_led(a), k, _) : B.Leads}
  {==}

def next_same(+a: B.Led, +b: B.Led, +k: Nat, +e: {bare_led(a) == bare_led(b) : B.Led}) -> {B.next(a, k) == B.next(b, k) : Nat}:
  %next_bare(a, k) : {_ == B.next(b, k) : Nat}
  %next_bare(b, k) : {B.next(bare_led(a), k) == _ : Nat}
  %e : {B.next(bare_led(a), k) == B.next(_, k) : Nat}
  {==}

def led_same(+s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +t: Rate.Rate, +r: Rate.Rate,
  +e: {B.fast(t) == B.fast(r) : Bool}) ->
    {bare_led(B.led(B.entry_kind(s, from, t), s, k, x, y, from, item, t)) == bare_led(B.led(B.entry_kind(s, from, r), s, k, x, y, from, item, r)) : B.Led}:
  %kind_same(s, from, t, r, e) : {bare_led(B.led(B.entry_kind(s, from, t), s, k, x, y, from, item, t)) == bare_led(B.led(_, s, k, x, y, from, item, r)) : B.Led}
  led_bare(B.entry_kind(s, from, t), s, k, x, y, from, item, t, r)

def leads_step(+a: B.Led, +b: B.Led, +k: Nat, +ps: +List<P.Inlet>, +rest: +List<P.Inlet>, +ts: +List<B.Tile>,
  +e: {bare_led(a) == bare_led(b) : B.Led},
  +h: {bare_joined(B.leads(ps, ts, B.next(a, k))) == bare_joined(B.leads(rest, ts, B.next(a, k))) : B.Leads}) ->
    {bare_joined(B.join(a, k, B.leads(ps, ts, B.next(a, k)))) == bare_joined(B.join(b, k, B.leads(rest, ts, B.next(b, k)))) : B.Leads}:
  join_same(a, b, k, B.leads(ps, ts, B.next(a, k)), B.leads(rest, ts, B.next(b, k)), e,
    (%next_same(a, b, k, e) : {bare_joined(B.leads(ps, ts, B.next(a, k))) == bare_joined(B.leads(rest, ts, _)) : B.Leads}; h))

def same_pace(+s: Maybe<&2, B.Spot>, +item: M.Item, +r: Rate.Rate, +t: Rate.Rate, +ok: M.Yes(usable(s, item, r, t))) -> {B.fast(t) == B.fast(r) : Bool}:
  alike_eq(B.fast(t), B.fast(r), M.left(alike(B.fast(t), B.fast(r)), B.is_input(item), M.right(L.takes(s, t), alike(B.fast(t), B.fast(r)) && B.is_input(item), ok)))

def leads_bare(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +tiles: +List<B.Tile>, +kc: Rate.Rate, +ks: Rate.Rate, +k: Nat,
  +ok: M.Yes(usable_all(ins, tiles, kc, ks))) ->
    {bare_joined(B.leads(priced(ins, kc, ks), ts, k)) == bare_joined(B.leads(ins, ts, k)) : B.Leads}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +t = price_of(item, kc, ks)
      +sp = B.find(tiles, 0n, x, y)
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      leads_step(B.led(B.entry_kind(s, from, t), s, k, 4n+x, 4n+y, from, item, t), B.led(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r),
        k, priced(rest, kc, ks), rest, ts,
        led_same(s, k, 4n+x, 4n+y, from, item, t, r, same_pace(sp, item, r, t, M.left(usable(sp, item, r, t), usable_all(rest, tiles, kc, ks), ok))),
        leads_bare(rest, ts, tiles, kc, ks, B.next(B.led(B.entry_kind(s, from, t), s, k, 4n+x, 4n+y, from, item, t), k),
          M.right(usable(sp, item, r, t), usable_all(rest, tiles, kc, ks), ok)))

def extra_bare(l: B.Leads) -> {B.extra_of(bare_joined(l)) == B.extra_of(l) : +List<B.Tile>}:
  match l:
    case B.Leads{es, ls, gs}:
      {==}

def lead_list_bare(l: B.Leads) -> {B.leads_of(bare_joined(l)) == bare_leads(B.leads_of(l)) : +List<B.Lead>}:
  match l:
    case B.Leads{es, ls, gs}:
      {==}

def places_list(+ts: +List<B.Tile>, es: +List<B.Tile>, +dr: B.Drains, bs: +List<B.Tile>) -> +List<B.Tile>:
  List.append(&2, B.Tile, ts, List.append(&2, B.Tile, es, List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, bs, B.voids_of(dr)))))

# The site's blocks are the same if the leads are, up to their rates.
def places_same(+ts: +List<B.Tile>, +a: B.Leads, +b: B.Leads, +dr: B.Drains, +grid: +List<Game.Link>,
  +e: {bare_joined(a) == bare_joined(b) : B.Leads}) ->
    {B.places_of(B.site_of(ts, a, dr, grid)) == B.places_of(B.site_of(ts, b, dr, grid)) : +List<B.Tile>}:
  +ea = {Equal.trans(+List<B.Tile>, B.extra_of(a), B.extra_of(bare_joined(a)), B.extra_of(b),
    Equal.sym(+List<B.Tile>, B.extra_of(bare_joined(a)), B.extra_of(a), extra_bare(a)),
    (%Equal.sym(B.Leads, bare_joined(a), bare_joined(b), e) : {B.extra_of(_) == B.extra_of(b) : +List<B.Tile>}; extra_bare(b))) :
      {B.extra_of(a) == B.extra_of(b) : +List<B.Tile>}}
  +el = {(%lead_list_bare(a) : {_ == bare_leads(B.leads_of(b)) : +List<B.Lead>}
    %lead_list_bare(b) : {B.leads_of(bare_joined(a)) == _ : +List<B.Lead>}
    %e : {B.leads_of(bare_joined(a)) == B.leads_of(_) : +List<B.Lead>}
    {==}) : {bare_leads(B.leads_of(a)) == bare_leads(B.leads_of(b)) : +List<B.Lead>}}
  %ea : {places_list(ts, B.extra_of(a), dr, B.backs(B.grouped(B.leads_of(a)))) == places_list(ts, _, dr, B.backs(B.grouped(B.leads_of(b)))) : +List<B.Tile>}
  %backs_same(B.leads_of(a), B.leads_of(b), el) :
    {places_list(ts, B.extra_of(a), dr, B.backs(B.grouped(B.leads_of(a)))) == places_list(ts, B.extra_of(a), dr, _) : +List<B.Tile>}
  {==}

# ---- What the priced inlets bring ----

def lead_rate(l: B.Lead) -> Rate.Rate:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      rate

# The same as income and in_units of the leads' feeds.
def lead_income(ls: +List<B.Lead>, +i: M.Item) -> Nat:
  match ls:
    case Nil{}:
      0n
    case Con{+l, rest}:
      Nat.add(when(M.same_item(B.lead_item(l), i), Rate.num(Rate.per_tick(lead_rate(l)))), lead_income(rest, i))

def unit_of(+l: B.Lead, +i: M.Item, +den: Nat) -> Bool:
  Bool.not(M.same_item(B.lead_item(l), i)) || Nat.is_eq(Rate.den(Rate.per_tick(lead_rate(l))), den)

def lead_units(ls: +List<B.Lead>, +i: M.Item, +den: Nat) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+l, rest}:
      unit_of(l, i, den) && lead_units(rest, i, den)

def feeds_income(ls: +List<B.Lead>, +k: Nat, +i: M.Item) -> {income(B.feeds_of(ls, k), i) == lead_income(ls, i) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, entry, at, dir, +rate}, +rest}:
      Equal.cong(Nat, Nat, n => Nat.add(when(M.same_item(item, i), Rate.num(Rate.per_tick(rate))), n), income(B.feeds_of(rest, 1n+k), i),
        lead_income(rest, i), feeds_income(rest, 1n+k, i))

def feeds_units(ls: +List<B.Lead>, +k: Nat, +i: M.Item, +den: Nat, +ok: M.Yes(lead_units(ls, i, den))) -> M.Yes(in_units(B.feeds_of(ls, k), i, den)):
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, +entry, +at, +dir, +rate}, +rest}:
      +a = Bool.not(M.same_item(item, i)) || Nat.is_eq(Rate.den(Rate.per_tick(rate)), den)
      M.joined(a, in_units(B.feeds_of(rest, 1n+k), i, den), M.left(a, lead_units(rest, i, den), ok),
        feeds_units(rest, 1n+k, i, den, M.right(a, lead_units(rest, i, den), ok)))

def income_append(xs: +List<B.Lead>, +ys: +List<B.Lead>, +i: M.Item) ->
    {lead_income(List.append(&2, B.Lead, xs, ys), i) == Nat.add(lead_income(xs, i), lead_income(ys, i)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      +o = when(M.same_item(B.lead_item(l), i), Rate.num(Rate.per_tick(lead_rate(l))))
      %Equal.sym(Nat, Nat.add(Nat.add(o, lead_income(rest, i)), lead_income(ys, i)), Nat.add(o, Nat.add(lead_income(rest, i), lead_income(ys, i))),
          A.add_assoc(o, lead_income(rest, i), lead_income(ys, i))) :
        {Nat.add(o, lead_income(List.append(&2, B.Lead, rest, ys), i)) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(o, n), lead_income(List.append(&2, B.Lead, rest, ys), i),
        Nat.add(lead_income(rest, i), lead_income(ys, i)), income_append(rest, ys, i))

def units_append(xs: +List<B.Lead>, +ys: +List<B.Lead>, +i: M.Item, +den: Nat, +a: M.Yes(lead_units(xs, i, den)), +b: M.Yes(lead_units(ys, i, den))) ->
    M.Yes(lead_units(List.append(&2, B.Lead, xs, ys), i, den)):
  match xs:
    case Nil{}:
      b
    case Con{+l, +rest}:
      M.joined(unit_of(l, i, den), lead_units(List.append(&2, B.Lead, rest, ys), i, den), M.left(unit_of(l, i, den), lead_units(rest, i, den), a),
        units_append(rest, ys, i, den, M.right(unit_of(l, i, den), lead_units(rest, i, den), a), b))

def keep_units(yes: Bool, +l: B.Lead, +rest: +List<B.Lead>, +i: M.Item, +den: Nat, +a: M.Yes(unit_of(l, i, den)), +b: M.Yes(lead_units(rest, i, den))) ->
    M.Yes(lead_units(B.keep(yes, l, rest), i, den)):
  match yes:
    case True{}:
      M.joined(unit_of(l, i, den), lead_units(rest, i, den), a, b)
    case False{}:
      b

def group_units(ls: +List<B.Lead>, +j: M.Item, +want: Bool, +i: M.Item, +den: Nat, +ok: M.Yes(lead_units(ls, i, den))) ->
    M.Yes(lead_units(B.group(ls, j, want), i, den)):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      keep_units(Bool.not(Bool.xor(M.same_item(B.lead_item(l), j), want)), l, B.group(rest, j, want), i, den,
        M.left(unit_of(l, i, den), lead_units(rest, i, den), ok), group_units(rest, j, want, i, den, M.right(unit_of(l, i, den), lead_units(rest, i, den), ok)))

def grouped_units(+ls: +List<B.Lead>, +i: M.Item, +den: Nat, +ok: M.Yes(lead_units(ls, i, den))) -> M.Yes(lead_units(B.grouped(ls), i, den)):
  +j = B.first_item(ls)
  units_append(B.group(ls, j, True{}), B.group(ls, j, False{}), i, den, group_units(ls, j, True{}, i, den, ok), group_units(ls, j, False{}, i, den, ok))

# A lead is in one of the two groups.
def split_one(same: Bool, +a: +List<B.Lead>, +b: +List<B.Lead>, +l: B.Lead, +i: M.Item, +n: Nat,
  +e: {Nat.add(lead_income(a, i), lead_income(b, i)) == n : Nat}) ->
    {Nat.add(lead_income(B.keep(Bool.not(Bool.xor(same, True{})), l, a), i), lead_income(B.keep(Bool.not(Bool.xor(same, False{})), l, b), i)) ==
      Nat.add(when(M.same_item(B.lead_item(l), i), Rate.num(Rate.per_tick(lead_rate(l)))), n) : Nat}:
  match same:
    case True{}:
      +o = when(M.same_item(B.lead_item(l), i), Rate.num(Rate.per_tick(lead_rate(l))))
      %e : {Nat.add(Nat.add(o, lead_income(a, i)), lead_income(b, i)) == Nat.add(o, _) : Nat}
      A.add_assoc(o, lead_income(a, i), lead_income(b, i))
    case False{}:
      +o = when(M.same_item(B.lead_item(l), i), Rate.num(Rate.per_tick(lead_rate(l))))
      %e : {Nat.add(lead_income(a, i), Nat.add(o, lead_income(b, i))) == Nat.add(o, _) : Nat}
      A.add_left_comm(lead_income(a, i), o, lead_income(b, i))

def groups_income(ls: +List<B.Lead>, +j: M.Item, +i: M.Item) ->
    {Nat.add(lead_income(B.group(ls, j, True{}), i), lead_income(B.group(ls, j, False{}), i)) == lead_income(ls, i) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      split_one(M.same_item(B.lead_item(l), j), B.group(rest, j, True{}), B.group(rest, j, False{}), l, i, lead_income(rest, i), groups_income(rest, j, i))

def grouped_income(+ls: +List<B.Lead>, +i: M.Item) -> {lead_income(B.grouped(ls), i) == lead_income(ls, i) : Nat}:
  +j = B.first_item(ls)
  Equal.trans(Nat, lead_income(B.grouped(ls), i), Nat.add(lead_income(B.group(ls, j, True{}), i), lead_income(B.group(ls, j, False{}), i)), lead_income(ls, i),
    income_append(B.group(ls, j, True{}), B.group(ls, j, False{}), i), groups_income(ls, j, i))

def lead_in(l: B.Led) -> B.Lead:
  match l:
    case B.Led{extra, lead, own}:
      lead

def join_leads(l: B.Led, +k: Nat, rest: B.Leads) -> {B.leads_of(B.join(l, k, rest)) == lead_in(l) <> B.leads_of(rest) : +List<B.Lead>}:
  match l:
    case B.Led{extra, lead, own}:
      match rest:
        case B.Leads{es, ls, gs}:
          {==}

def Brings(l: B.Lead, item: M.Item, r: Rate.Rate) -> Data:
  M.Both({item == B.lead_item(l) : M.Item}, {r == lead_rate(l) : Rate.Rate})

def led_brings(e: B.Entry, s: Maybe<&2, B.Spot>, k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, item: M.Item, r: Rate.Rate) ->
    Brings(lead_in(B.led(e, s, k, x, y, from, item, r)), item, r):
  match e:
    case B.Direct{}:
      ({==}, {==})
    case B.Pushed{b}:
      ({==}, {==})
    case B.Beamed{+b}:
      ({==}, {==})

# Priced inlets of one item count in the units of its price and bring it once each.
def Income(+ls: +List<B.Lead>, +i: M.Item, +n: Nat, +k: Rate.Rate) -> Data:
  M.Both({lead_income(ls, i) == Nat.mul(n, Rate.num(Rate.per_tick(k))) : Nat}, M.Yes(lead_units(ls, i, Rate.den(Rate.per_tick(k)))))

def income_step(same: Bool, +r: Rate.Rate, +k: Rate.Rate, e: M.Yes(Bool.not(same)) | {k == r : Rate.Rate}, +x: Nat, +n: Nat, +m: Bool,
  +hx: {x == Nat.mul(n, Rate.num(Rate.per_tick(k))) : Nat}, +hm: M.Yes(m)) ->
    M.Both({Nat.add(when(same, Rate.num(Rate.per_tick(r))), x) == Nat.mul(Nat.add(M.ones(same), n), Rate.num(Rate.per_tick(k))) : Nat},
      M.Yes((Bool.not(same) || Nat.is_eq(Rate.den(Rate.per_tick(r)), Rate.den(Rate.per_tick(k)))) && m)):
  match same:
    case False{}:
      (hx, hm)
    case True{}:
      match e:
        case Inl{no}:
          Empty.absurd(M.Both({Nat.add(Rate.num(Rate.per_tick(r)), x) == Nat.mul(1n+n, Rate.num(Rate.per_tick(k))) : Nat},
            M.Yes(Nat.is_eq(Rate.den(Rate.per_tick(r)), Rate.den(Rate.per_tick(k))) && m)), M.clash(no))
        case Inr{+kr}:
          ((%kr : {Nat.add(Rate.num(Rate.per_tick(_)), x) == Nat.mul(1n+n, Rate.num(Rate.per_tick(k))) : Nat}
            Equal.cong(Nat, Nat, t => Nat.add(Rate.num(Rate.per_tick(k)), t), x, Nat.mul(n, Rate.num(Rate.per_tick(k))), hx)),
           (%kr : M.Yes(Nat.is_eq(Rate.den(Rate.per_tick(_)), Rate.den(Rate.per_tick(k))) && m)
            M.joined(Nat.is_eq(Rate.den(Rate.per_tick(k)), Rate.den(Rate.per_tick(k))), m, A.is_eq_refl(Rate.den(Rate.per_tick(k))), hm)))

def income_lead(+l: B.Lead, +item: M.Item, +r: Rate.Rate, br: Brings(l, item, r), +ls: +List<B.Lead>, +i: M.Item, +n: Nat, +k: Rate.Rate,
  e: M.Yes(Bool.not(M.same_item(item, i))) | {k == r : Rate.Rate}, h: Income(ls, i, n, k)) ->
    Income(l <> ls, i, Nat.add(M.ones(M.same_item(item, i)), n), k):
  (+a, +b) = br
  (+c, +d) = h
  +u = Rate.den(Rate.per_tick(k))
  %a : M.Both({Nat.add(when(M.same_item(_, i), Rate.num(Rate.per_tick(lead_rate(l)))), lead_income(ls, i)) ==
      Nat.mul(Nat.add(M.ones(M.same_item(item, i)), n), Rate.num(Rate.per_tick(k))) : Nat},
    M.Yes((Bool.not(M.same_item(_, i)) || Nat.is_eq(Rate.den(Rate.per_tick(lead_rate(l))), u)) && lead_units(ls, i, u)))
  %b : M.Both({Nat.add(when(M.same_item(item, i), Rate.num(Rate.per_tick(_))), lead_income(ls, i)) ==
      Nat.mul(Nat.add(M.ones(M.same_item(item, i)), n), Rate.num(Rate.per_tick(k))) : Nat},
    M.Yes((Bool.not(M.same_item(item, i)) || Nat.is_eq(Rate.den(Rate.per_tick(_)), u)) && lead_units(ls, i, u)))
  income_step(M.same_item(item, i), r, k, e, lead_income(ls, i), n, lead_units(ls, i, u), c, d)

def same_price(item: M.Item, i: M.Item, +kc: Rate.Rate, +ks: Rate.Rate) ->
    M.Yes(Bool.not(M.same_item(item, i))) | {price_of(i, kc, ks) == price_of(item, kc, ks) : Rate.Rate}:
  match item i:
    case M.Coal{} M.Coal{}:
      Inr{{==}}
    case M.Sand{} M.Sand{}:
      Inr{{==}}
    case M.Silicon{} M.Silicon{}:
      Inr{{==}}
    case M.Coal{} M.Sand{}:
      Inl{{==}}
    case M.Coal{} M.Silicon{}:
      Inl{{==}}
    case M.Sand{} M.Coal{}:
      Inl{{==}}
    case M.Sand{} M.Silicon{}:
      Inl{{==}}
    case M.Silicon{} M.Coal{}:
      Inl{{==}}
    case M.Silicon{} M.Sand{}:
      Inl{{==}}

def income_join(+l: B.Led, +k: Nat, +rest: B.Leads, +i: M.Item, +n: Nat, +p: Rate.Rate, h: Income(lead_in(l) <> B.leads_of(rest), i, n, p)) ->
    Income(B.leads_of(B.join(l, k, rest)), i, n, p):
  %Equal.sym(+List<B.Lead>, B.leads_of(B.join(l, k, rest)), lead_in(l) <> B.leads_of(rest), join_leads(l, k, rest)) : Income(_, i, n, p)
  h

def leads_income(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +kc: Rate.Rate, +ks: Rate.Rate, +k: Nat, +i: M.Item) ->
    Income(B.leads_of(B.leads(priced(ins, kc, ks), ts, k)), i, B.inlets_of(ins, i), price_of(i, kc, ks)):
  match ins:
    case Nil{}:
      ({==}, {==})
    case Con{P.Inlet{+x, +y, +from, +item, r}, +rest}:
      +t = price_of(item, kc, ks)
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +e = B.entry_kind(s, from, t)
      +l = B.led(e, s, k, 4n+x, 4n+y, from, item, t)
      income_join(l, k, B.leads(priced(rest, kc, ks), ts, B.next(l, k)), i, Nat.add(M.ones(M.same_item(item, i)), B.inlets_of(rest, i)), price_of(i, kc, ks),
        income_lead(lead_in(l), item, t, led_brings(e, s, k, 4n+x, 4n+y, from, item, t), B.leads_of(B.leads(priced(rest, kc, ks), ts, B.next(l, k))), i,
          B.inlets_of(rest, i), price_of(i, kc, ks), same_price(item, i, kc, ks), leads_income(rest, ts, kc, ks, B.next(l, k), i)))

def feeds_bring_at(+ls: +List<B.Lead>, +j: Nat, +i: M.Item, +p: Rate.Rate, h: Income(ls, i, 1n, p)) ->
    M.Both({income(B.feeds_of(B.grouped(ls), j), i) == Rate.num(Rate.per_tick(p)) : Nat},
      M.Yes(in_units(B.feeds_of(B.grouped(ls), j), i, Rate.den(Rate.per_tick(p))))):
  (+a, +b) = h
  +v = Rate.num(Rate.per_tick(p))
  (Equal.trans(Nat, income(B.feeds_of(B.grouped(ls), j), i), lead_income(B.grouped(ls), i), v, feeds_income(B.grouped(ls), j, i),
    Equal.trans(Nat, lead_income(B.grouped(ls), i), lead_income(ls, i), v, grouped_income(ls, i),
      Equal.trans(Nat, lead_income(ls, i), Nat.mul(1n, v), v, a, A.one_mul(v)))),
   feeds_units(B.grouped(ls), j, i, Rate.den(Rate.per_tick(p)), grouped_units(ls, i, Rate.den(Rate.per_tick(p)), b)))

# The feeds of a site whose priced inlets hold one of the item.
def feeds_bring(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +kc: Rate.Rate, +ks: Rate.Rate, +k: Nat, +j: Nat, +i: M.Item,
  +one: {B.inlets_of(ins, i) == 1n : Nat}) ->
    M.Both({income(B.feeds_of(B.grouped(B.leads_of(B.leads(priced(ins, kc, ks), ts, k))), j), i) == Rate.num(Rate.per_tick(price_of(i, kc, ks))) : Nat},
      M.Yes(in_units(B.feeds_of(B.grouped(B.leads_of(B.leads(priced(ins, kc, ks), ts, k))), j), i, Rate.den(Rate.per_tick(price_of(i, kc, ks)))))):
  feeds_bring_at(B.leads_of(B.leads(priced(ins, kc, ks), ts, k)), j, i, price_of(i, kc, ks),
    (%one : Income(B.leads_of(B.leads(priced(ins, kc, ks), ts, k)), i, _, price_of(i, kc, ks)); leads_income(ins, ts, kc, ks, k, i)))

# ---- The design with new rates ----

def one_total_go(same: Bool, +r: Rate.Rate, +k: Rate.Rate, e: M.Yes(Bool.not(same)) | {k == r : Rate.Rate}, +t: Rate.Rate, -n: Nat,
  c: {Nat.add(M.ones(same), n) == 1n : Nat}, zero: {n == 0n : Nat} -> {t == none() : Rate.Rate}, next: {n == 1n : Nat} -> {t == k : Rate.Rate}) ->
    {P.counted(same, r, t) == k : Rate.Rate}:
  match same:
    case False{}:
      next(c)
    case True{}:
      match e:
        case Inl{no}:
          Empty.absurd({Rate.add(r, t) == k : Rate.Rate}, M.clash(no))
        case Inr{+kr}:
          %kr : {Rate.add(_, t) == k : Rate.Rate}
          Equal.trans(Rate.Rate, Rate.add(k, t), Rate.add(k, none()), k, Equal.cong(Rate.Rate, Rate.Rate, x => Rate.add(k, x), t, none(), zero(A.succ_inj(n, 0n, c))), add_none(k))

# With one inlet of an item, its price is the item's total.
def one_total(ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate, +i: M.Item, c: {B.inlets_of(ins, i) == 1n : Nat}) ->
    {P.total(priced(ins, kc, ks), i) == price_of(i, kc, ks) : Rate.Rate}:
  match ins:
    case Nil{}:
      Empty.absurd({none() == price_of(i, kc, ks) : Rate.Rate}, A.zero_succ(0n, c))
    case Con{P.Inlet{x, y, from, +item, r}, +rest}:
      one_total_go(M.same_item(item, i), price_of(item, kc, ks), price_of(i, kc, ks), same_price(item, i, kc, ks), P.total(priced(rest, kc, ks), i),
        B.inlets_of(rest, i), c,
        z => no_total(priced(rest, kc, ks), i, Equal.trans(Nat, B.inlets_of(priced(rest, kc, ks), i), B.inlets_of(rest, i), 0n, priced_count(rest, kc, ks, i), z)),
        h => one_total(rest, kc, ks, i, h))

def ones_and(a: Bool, b: Bool) -> M.Yes(Nat.is_le(M.ones(a && b), M.ones(a))):
  match a b:
    case False{} b:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}

def slack_most(ins: +List<P.Inlet>, +i: M.Item) -> M.Yes(Nat.is_le(L.slack(ins, i), B.inlets_of(ins, i))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +r}, +rest}:
      A.add_le_add(M.ones(M.same_item(item, i) && Bool.not(L.full(r))), M.ones(M.same_item(item, i)), L.slack(rest, i), B.inlets_of(rest, i),
        ones_and(M.same_item(item, i), Bool.not(L.full(r))), slack_most(rest, i))

# Up to 30 a second need one inlet, and the law allows no more.
def one_inlet(c: Nat, +u: Rate.Rate, +ok: M.Yes(B.minimal(c, u)), +small: Rate.Le(u, thirty())) -> {c == 1n : Nat}:
  match c:
    case 0n:
      Empty.absurd({0n == 1n : Nat}, M.clash(ok))
    case 1n:
      {==}
    case 2n++p:
      +d = Rate.den(u)
      +n = Rate.num(u)
      Empty.absurd({2n+p == 1n : Nat}, A.lt_not_le(Nat.mul(30n, Nat.mul(1n+p, d)), n, ok,
        A.le_trans(n, Nat.mul(30n, d), Nat.mul(30n, Nat.mul(1n+p, d)), (%A.mul_one(n) : M.Yes(Nat.is_le(_, Nat.mul(30n, d))); small),
          A.mul_le_mul_l(30n, d, Nat.mul(1n+p, d), A.le_mul_l(1n+p, d, {==})))))

def price_enough(+ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate, +i: M.Item, +u: Rate.Rate, +c: {B.inlets_of(ins, i) == 1n : Nat},
  +up: Rate.Le(u, price_of(i, kc, ks)), +least: M.Yes(B.minimal(B.inlets_of(ins, i), u))) -> M.Yes(L.enough(priced(ins, kc, ks), i, u)):
  +ps = priced(ins, kc, ks)
  +e = priced_count(ins, kc, ks, i)
  M.joined(Rate.is_le(u, P.total(ps, i)), B.minimal(B.inlets_of(ps, i), u) && Nat.is_le(L.slack(ps, i), 1n),
    (%Equal.sym(Rate.Rate, P.total(ps, i), price_of(i, kc, ks), one_total(ins, kc, ks, i, c)) : Rate.Le(u, _); up),
    M.joined(B.minimal(B.inlets_of(ps, i), u), Nat.is_le(L.slack(ps, i), 1n),
      (%Equal.sym(Nat, B.inlets_of(ps, i), B.inlets_of(ins, i), e) : M.Yes(B.minimal(_, u)); least),
      A.le_trans(L.slack(ps, i), B.inlets_of(ps, i), 1n, slack_most(ps, i),
        A.le_of_eq(B.inlets_of(ps, i), 1n, Equal.trans(Nat, B.inlets_of(ps, i), B.inlets_of(ins, i), 1n, e, c)))))

# What is known of the inlets' new rates.
def Below(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +q: Rate.Request, +cb: Rate.Rate, +sb: Rate.Rate, +kc: Rate.Rate, +ks: Rate.Rate) -> Data:
  M.Both(M.Both(Rate.Le(kc, cb), Rate.Le(ks, sb)), M.Both({B.inlets_of(ins, M.Coal{}) == 1n : Nat}, {B.inlets_of(ins, M.Sand{}) == 1n : Nat}))

def Between(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +q: Rate.Request, +cb: Rate.Rate, +sb: Rate.Rate, +kc: Rate.Rate, +ks: Rate.Rate) -> Data:
  M.Both(Covers_use(q, kc, ks), Below(ins, ts, q, cb, sb, kc, ks))

def Valid(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +q: Rate.Request, +cb: Rate.Rate, +sb: Rate.Rate, +kc: Rate.Rate, +ks: Rate.Rate) -> Data:
  M.Both(M.Yes(B.inlets_ok(priced(ins, kc, ks), ts, B.bounds(ts))), Between(ins, ts, q, cb, sb, kc, ks))

def Prices(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +q: Rate.Request, +cb: Rate.Rate, +sb: Rate.Rate, +kc: Rate.Rate, +ks: Rate.Rate) -> Data:
  M.Both(M.Yes(usable_all(ins, ts, kc, ks)), Valid(ins, ts, q, cb, sb, kc, ks))

def coal_price(q: Rate.Request, +k: Nat, +ins: +List<P.Inlet>) -> Rate.Rate:
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      new_rate(swift(ins, M.Coal{}), M.share(wanted, k), M.share(coal, k))

def sand_price(q: Rate.Request, +k: Nat, +ins: +List<P.Inlet>) -> Rate.Rate:
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      new_rate(swift(ins, M.Sand{}), Rate.scale(2n, M.share(wanted, k)), M.share(sand, k))

# The design as the best of its layout is built: k + 1 copies.
def repriced(+q: Rate.Request, +k: Nat, d: B.Design) -> B.Design:
  match d:
    case B.Design{layout, +ins, outs, grid}:
      B.Design{layout, priced(ins, coal_price(q, k, ins), sand_price(q, k, ins)), outs, grid}

def half_of(+w: Rate.Rate) -> Rate.Le(w, Rate.scale(2n, w)):
  match w:
    case Rate.Rate{+n, +p}:
      A.mul_le_mul_r(n, Nat.mul(2n, n), 1n+p, A.le_add_r(n, Nat.mul(1n, n)))

def prices_good(+w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +k: Nat, +ins: +List<P.Inlet>, +ts: +List<B.Tile>,
  +small: Rate.Le(Rate.scale(2n, w), thirty()), +ok: M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))),
  +tc: Rate.Le(P.total(ins, M.Coal{}), M.share(cb, k)), +ts2: Rate.Le(P.total(ins, M.Sand{}), M.share(sb, k)),
  +ec: M.Yes(L.enough(ins, M.Coal{}, M.share(w, k))), +es: M.Yes(L.enough(ins, M.Sand{}, Rate.scale(2n, M.share(w, k))))) ->
    Prices(ins, ts, M.split(Rate.Request{w, cb, sb}, k), M.share(cb, k), M.share(sb, k),
      coal_price(Rate.Request{w, cb, sb}, k, ins), sand_price(Rate.Request{w, cb, sb}, k, ins)):
  +uc = M.share(w, k)
  +us = Rate.scale(2n, M.share(w, k))
  +bc = M.share(cb, k)
  +bs = M.share(sb, k)
  +uc30 = {share_small(w, thirty(), k, Rate.trans(w, Rate.scale(2n, w), thirty(), half_of(w), small)) : Rate.Le(uc, thirty())}
  +us30 = {(%scale_share(2n, w, k) : Rate.Le(_, thirty()); share_small(Rate.scale(2n, w), thirty(), k, small)) : Rate.Le(us, thirty())}
  +c1 = Rate.is_le(uc, P.total(ins, M.Coal{}))
  +c2 = B.minimal(B.inlets_of(ins, M.Coal{}), uc)
  +c3 = Nat.is_le(L.slack(ins, M.Coal{}), 1n)
  +s1 = Rate.is_le(us, P.total(ins, M.Sand{}))
  +s2 = B.minimal(B.inlets_of(ins, M.Sand{}), us)
  +s3 = Nat.is_le(L.slack(ins, M.Sand{}), 1n)
  +uct = {M.left(c1, c2 && c3, ec) : Rate.Le(uc, P.total(ins, M.Coal{}))}
  +ust = {M.left(s1, s2 && s3, es) : Rate.Le(us, P.total(ins, M.Sand{}))}
  +nc = one_inlet(B.inlets_of(ins, M.Coal{}), uc, M.left(c2, c3, M.right(c1, c2 && c3, ec)), uc30)
  +ns = one_inlet(B.inlets_of(ins, M.Sand{}), us, M.left(s2, s3, M.right(s1, s2 && s3, es)), us30)
  +fc = swift(ins, M.Coal{})
  +fs = swift(ins, M.Sand{})
  +ucb = Rate.trans(uc, P.total(ins, M.Coal{}), bc, uct, tc)
  +usb = Rate.trans(us, P.total(ins, M.Sand{}), bs, ust, ts2)
  +both = all_usable(ins, ts, B.bounds(ts), uc, bc, fc, us, bs, fs, ok, one_ranged(ins, M.Coal{}, uc, bc, nc, uct, tc), one_ranged(ins, M.Sand{}, us, bs, ns, ust, ts2))
  +kc = new_rate(fc, uc, bc)
  +ks = new_rate(fs, us, bs)
  (first_of(M.Yes(usable_all(ins, ts, kc, ks)), M.Yes(B.inlets_ok(priced(ins, kc, ks), ts, B.bounds(ts))), both), (second_of(M.Yes(usable_all(ins, ts, kc, ks)), M.Yes(B.inlets_ok(priced(ins, kc, ks), ts, B.bounds(ts))), both),
    ((new_above(fc, uc, bc, ucb, uc30), new_above(fs, us, bs, usb, us30)),
     ((new_below(fc, uc, bc, ucb), new_below(fs, us, bs, usb)), (nc, ns)))))

# ---- It works ----

def rate_within(~out: B.Live -> Nat, +item: M.Item, k: Rate.Rate,
  +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +n: Nat, +budget: Rate.Rate,
  eats: @+t:Nat -> @+den:Nat -> M.Yes(in_units(feeds, item, den)) -> Eats(~out, t, parts, feeds, s, item, den),
  +inc: {income(feeds, item) == Rate.num(Rate.per_tick(k)) : Nat}, +ok: M.Yes(in_units(feeds, item, Rate.den(Rate.per_tick(k)))),
  +le: Rate.Le(Rate.scale(n, k), budget)) ->
    Service.draws(~B.Live, ~B.step, ~out, Rate.per_tick(budget), B.Live{B.Plant{parts, feeds}, s}, n):
  match k:
    case Rate.Rate{+a, +b}:
      +p = Nat.add(b, Nat.mul(59n, 1n+b))
      draws_within(~out, item, parts, feeds, s, n, p, Rate.per_tick(budget), +t => eats(t, 1n+p, ok),
        (%Equal.sym(Nat, income(feeds, item), a, inc) : Rate.Le(Rate.Rate{Nat.mul(n, _), p}, Rate.per_tick(budget))
         Service.per_tick_mono(Rate.Rate{Nat.mul(n, a), b}, budget, le)))

def coal_rate(+k: Rate.Rate, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +n: Nat, +budget: Rate.Rate,
  +inc: {income(feeds, M.Coal{}) == Rate.num(Rate.per_tick(k)) : Nat}, +ok: M.Yes(in_units(feeds, M.Coal{}, Rate.den(Rate.per_tick(k)))),
  +le: Rate.Le(Rate.scale(n, k), budget)) -> Service.draws(~B.Live, ~B.step, ~B.coal, Rate.per_tick(budget), B.Live{B.Plant{parts, feeds}, s}, n):
  rate_within(~B.coal, M.Coal{}, k, parts, feeds, s, n, budget, +t => +den => +e => coal_eats(t, parts, feeds, den, e, s), inc, ok, le)

def sand_rate(+k: Rate.Rate, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +n: Nat, +budget: Rate.Rate,
  +inc: {income(feeds, M.Sand{}) == Rate.num(Rate.per_tick(k)) : Nat}, +ok: M.Yes(in_units(feeds, M.Sand{}, Rate.den(Rate.per_tick(k)))),
  +le: Rate.Le(Rate.scale(n, k), budget)) -> Service.draws(~B.Live, ~B.step, ~B.sand, Rate.per_tick(budget), B.Live{B.Plant{parts, feeds}, s}, n):
  rate_within(~B.sand, M.Sand{}, k, parts, feeds, s, n, budget, +t => +den => +e => sand_eats(t, parts, feeds, den, e, s), inc, ok, le)

def Draws_both(+x: B.Live, +n: Nat, +coal: Rate.Rate, +sand: Rate.Rate) -> Type:
  Service.draws(~B.Live, ~B.step, ~B.coal, Rate.per_tick(coal), x, n) & Service.draws(~B.Live, ~B.step, ~B.sand, Rate.per_tick(sand), x, n)

# s: any state the plant starts in.
def site_draws(l: B.Luck, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +dr: B.Drains, +grid: +List<Game.Link>, +kc: Rate.Rate,
  +ks: Rate.Rate, +t: M.Timing, +s: B.State, +n: Nat, +coal: Rate.Rate, +sand: Rate.Rate,
  +nc: {B.inlets_of(ins, M.Coal{}) == 1n : Nat}, +ns: {B.inlets_of(ins, M.Sand{}) == 1n : Nat},
  +lc: Rate.Le(Rate.scale(n, kc), coal), +ls: Rate.Le(Rate.scale(n, ks), sand)) ->
    Draws_both(B.Live{B.plant_of(B.site_of(ts, B.leads(priced(ins, kc, ks), ts, B.tlen(ts)), dr, grid), t, l), s}, n, coal, sand):
  match l:
    case B.Luck{+orders, +used}:
      +ld = B.leads(priced(ins, kc, ks), ts, B.tlen(ts))
      +j = Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr))))
      +feeds = B.feeds_of(B.grouped(B.leads_of(ld)), j)
      +places = B.places_of(B.site_of(ts, ld, dr, grid))
      +parts = B.trays(B.has_tray(places), B.parts(places, 0n, places, t, B.power(places, B.grid_nodes(grid, ts), B.grid_of(ld)), orders), places, orders)
      +hc = feeds_bring(ins, ts, kc, ks, B.tlen(ts), j, M.Coal{}, nc)
      +hs = feeds_bring(ins, ts, kc, ks, B.tlen(ts), j, M.Sand{}, ns)
      (coal_rate(kc, parts, feeds, s, n, coal,
         first_of({income(feeds, M.Coal{}) == Rate.num(Rate.per_tick(kc)) : Nat}, M.Yes(in_units(feeds, M.Coal{}, Rate.den(Rate.per_tick(kc)))), hc),
         second_of({income(feeds, M.Coal{}) == Rate.num(Rate.per_tick(kc)) : Nat}, M.Yes(in_units(feeds, M.Coal{}, Rate.den(Rate.per_tick(kc)))), hc), lc),
       sand_rate(ks, parts, feeds, s, n, sand,
         first_of({income(feeds, M.Sand{}) == Rate.num(Rate.per_tick(ks)) : Nat}, M.Yes(in_units(feeds, M.Sand{}, Rate.den(Rate.per_tick(ks)))), hs),
         second_of({income(feeds, M.Sand{}) == Rate.num(Rate.per_tick(ks)) : Nat}, M.Yes(in_units(feeds, M.Sand{}, Rate.den(Rate.per_tick(ks)))), hs), ls))

# What keeps gives of a design at offered rates.
def Goes(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck) -> Type:
  L.delivers(L.start(L.Filed{}, B.Job{d, M.Nominal{}, l}), q, n) & L.busy(L.start(L.Filed{}, B.Job{d, M.Float{}, l}), q, n)

def serves_from(+w: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate, +d: B.Design, +n: Nat, +l: B.Luck,
  g: Goes(Rate.Request{w, coal, sand}, d, n, l), both: Draws_both(L.start(L.Filed{}, B.Job{d, M.Nominal{}, l}), n, coal, sand)) ->
    L.serves(L.start(L.Filed{}, B.Job{d, M.Nominal{}, l}), Rate.Request{w, coal, sand}, n) &
      L.busy(L.start(L.Filed{}, B.Job{d, M.Float{}, l}), Rate.Request{w, coal, sand}, n):
  (a, b) = g
  ((a, both), b)

# Runs at its own rates and at every rate it may be offered.
def lasts(+w: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate, +lay: B.Layout, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +grid: +List<Game.Link>, +n: Nat, +rs: +List<Rate.Rate>, +to: +List<P.Inlet>,
  +e: {L.refit(ins, rs) == to : +List<P.Inlet>}, +q: Rate.Request,
  +ok: M.Yes(L.offers(B.Design{lay, ins, outs, grid}, rs, q)),
  keeps: @r:+List<Rate.Rate> -> M.Yes(L.offers(B.Design{lay, ins, outs, grid}, r, q)) -> @l:B.Luck ->
    Goes(Rate.Request{w, coal, sand}, L.supplied(B.Design{lay, ins, outs, grid}, r), n, l), +l: B.Luck) ->
    Goes(Rate.Request{w, coal, sand}, B.Design{lay, to, outs, grid}, n, l):
  %e : Goes(Rate.Request{w, coal, sand}, B.Design{lay, _, outs, grid}, n, l)
  keeps(rs, ok, l)

def total_below(+ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate, +i: M.Item, +b: Rate.Rate, +c: {B.inlets_of(ins, i) == 1n : Nat},
  +le: Rate.Le(price_of(i, kc, ks), b)) -> Rate.Le(P.total(priced(ins, kc, ks), i), b):
  %Equal.sym(Rate.Rate, P.total(priced(ins, kc, ks), i), price_of(i, kc, ks), one_total(ins, kc, ks, i, c)) : Rate.Le(_, b)
  le

def minimal_same(+ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate, +i: M.Item, +b: Rate.Rate, +ok: M.Yes(B.minimal(B.inlets_of(ins, i), b))) ->
    M.Yes(B.minimal(B.inlets_of(priced(ins, kc, ks), i), b)):
  %Equal.sym(Nat, B.inlets_of(priced(ins, kc, ks), i), B.inlets_of(ins, i), priced_count(ins, kc, ks, i)) : M.Yes(B.minimal(_, b))
  ok

# The conditions of Blocks.ports_ok with those on rates replaced.
def swap_ports(+c0: Bool, +c1: Bool, +c2: Bool, +c3: Bool, +c4: Bool, +c5: Bool, +c6: Bool, +c7: Bool, +c8: Bool, +rest: Bool,
  +d3: Bool, +d5: Bool, +d6: Bool, +d7: Bool, +d8: Bool,
  +ok: M.Yes(c0 && (c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))))))),
  +h3: M.Yes(d3), +h5: M.Yes(d5), +h6: M.Yes(d6), +h7: M.Yes(d7), +h8: M.Yes(d8)) ->
    M.Yes(c0 && (c1 && (c2 && (d3 && (c4 && (d5 && (d6 && (d7 && (d8 && rest))))))))):
  +o1 = M.right(c0, c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))))), ok)
  +o2 = M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest)))))), o1)
  +o3 = M.right(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))), o2)
  +o4 = M.right(c3, c4 && (c5 && (c6 && (c7 && (c8 && rest)))), o3)
  +o5 = M.right(c4, c5 && (c6 && (c7 && (c8 && rest))), o4)
  +o6 = M.right(c5, c6 && (c7 && (c8 && rest)), o5)
  +o7 = M.right(c6, c7 && (c8 && rest), o6)
  +o8 = M.right(c7, c8 && rest, o7)
  +o9 = M.right(c8, rest, o8)
  M.joined(c0, c1 && (c2 && (d3 && (c4 && (d5 && (d6 && (d7 && (d8 && rest))))))), M.left(c0, c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))))), ok),
    M.joined(c1, c2 && (d3 && (c4 && (d5 && (d6 && (d7 && (d8 && rest)))))), M.left(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest)))))), o1),
    M.joined(c2, d3 && (c4 && (d5 && (d6 && (d7 && (d8 && rest))))), M.left(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))), o2),
    M.joined(d3, c4 && (d5 && (d6 && (d7 && (d8 && rest)))), h3,
    M.joined(c4, d5 && (d6 && (d7 && (d8 && rest))), M.left(c4, c5 && (c6 && (c7 && (c8 && rest))), o4),
    M.joined(d5, d6 && (d7 && (d8 && rest)), h5,
    M.joined(d6, d7 && (d8 && rest), h6,
    M.joined(d7, d8 && rest, h7,
    M.joined(d8, rest, h8,
    o9)))))))))

def port_three(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  +cb: Rate.Rate, +sb: Rate.Rate, +w: Rate.Rate, +lw: Nat, +lh: Nat,
  +po: M.Yes(B.ports_ok(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, Rate.Request{w, cb, sb}))) ->
    M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))):
  +b = B.bounds(ts)
  +c1 = Nat.is_lt(0n, B.smelters(ts))
  +c2 = B.some_outlet(outs)
  +c3 = B.inlets_ok(ins, ts, b)
  +c4 = B.outlets_ok(outs, ts, b)
  +c5 = Rate.is_le(P.total(ins, M.Coal{}), cb)
  +c6 = Rate.is_le(P.total(ins, M.Sand{}), sb)
  +c7 = B.minimal(B.inlets_of(ins, M.Coal{}), cb)
  +c8 = B.minimal(B.inlets_of(ins, M.Sand{}), sb)
  +rest = B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts))
  M.left(c3, c4 && (c5 && (c6 && (c7 && (c8 && rest)))), M.right(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))), M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest)))))), M.right(B.box_ok(b), c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))))), po))))

def port_five(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  +cb: Rate.Rate, +sb: Rate.Rate, +w: Rate.Rate, +lw: Nat, +lh: Nat,
  +po: M.Yes(B.ports_ok(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, Rate.Request{w, cb, sb}))) ->
    Rate.Le(P.total(ins, M.Coal{}), cb):
  +b = B.bounds(ts)
  +c1 = Nat.is_lt(0n, B.smelters(ts))
  +c2 = B.some_outlet(outs)
  +c3 = B.inlets_ok(ins, ts, b)
  +c4 = B.outlets_ok(outs, ts, b)
  +c5 = Rate.is_le(P.total(ins, M.Coal{}), cb)
  +c6 = Rate.is_le(P.total(ins, M.Sand{}), sb)
  +c7 = B.minimal(B.inlets_of(ins, M.Coal{}), cb)
  +c8 = B.minimal(B.inlets_of(ins, M.Sand{}), sb)
  +rest = B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts))
  M.left(c5, c6 && (c7 && (c8 && rest)), M.right(c4, c5 && (c6 && (c7 && (c8 && rest))), M.right(c3, c4 && (c5 && (c6 && (c7 && (c8 && rest)))), M.right(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))), M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest)))))), M.right(B.box_ok(b), c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))))), po))))))

def port_six(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  +cb: Rate.Rate, +sb: Rate.Rate, +w: Rate.Rate, +lw: Nat, +lh: Nat,
  +po: M.Yes(B.ports_ok(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, Rate.Request{w, cb, sb}))) ->
    Rate.Le(P.total(ins, M.Sand{}), sb):
  +b = B.bounds(ts)
  +c1 = Nat.is_lt(0n, B.smelters(ts))
  +c2 = B.some_outlet(outs)
  +c3 = B.inlets_ok(ins, ts, b)
  +c4 = B.outlets_ok(outs, ts, b)
  +c5 = Rate.is_le(P.total(ins, M.Coal{}), cb)
  +c6 = Rate.is_le(P.total(ins, M.Sand{}), sb)
  +c7 = B.minimal(B.inlets_of(ins, M.Coal{}), cb)
  +c8 = B.minimal(B.inlets_of(ins, M.Sand{}), sb)
  +rest = B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts))
  M.left(c6, c7 && (c8 && rest), M.right(c5, c6 && (c7 && (c8 && rest)), M.right(c4, c5 && (c6 && (c7 && (c8 && rest))), M.right(c3, c4 && (c5 && (c6 && (c7 && (c8 && rest)))), M.right(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))), M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest)))))), M.right(B.box_ok(b), c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))))), po)))))))

def port_seven(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  +cb: Rate.Rate, +sb: Rate.Rate, +w: Rate.Rate, +lw: Nat, +lh: Nat,
  +po: M.Yes(B.ports_ok(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, Rate.Request{w, cb, sb}))) ->
    M.Yes(B.minimal(B.inlets_of(ins, M.Coal{}), cb)):
  +b = B.bounds(ts)
  +c1 = Nat.is_lt(0n, B.smelters(ts))
  +c2 = B.some_outlet(outs)
  +c3 = B.inlets_ok(ins, ts, b)
  +c4 = B.outlets_ok(outs, ts, b)
  +c5 = Rate.is_le(P.total(ins, M.Coal{}), cb)
  +c6 = Rate.is_le(P.total(ins, M.Sand{}), sb)
  +c7 = B.minimal(B.inlets_of(ins, M.Coal{}), cb)
  +c8 = B.minimal(B.inlets_of(ins, M.Sand{}), sb)
  +rest = B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts))
  M.left(c7, c8 && rest, M.right(c6, c7 && (c8 && rest), M.right(c5, c6 && (c7 && (c8 && rest)), M.right(c4, c5 && (c6 && (c7 && (c8 && rest))), M.right(c3, c4 && (c5 && (c6 && (c7 && (c8 && rest)))), M.right(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))), M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest)))))), M.right(B.box_ok(b), c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))))), po))))))))

def port_eight(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  +cb: Rate.Rate, +sb: Rate.Rate, +w: Rate.Rate, +lw: Nat, +lh: Nat,
  +po: M.Yes(B.ports_ok(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, Rate.Request{w, cb, sb}))) ->
    M.Yes(B.minimal(B.inlets_of(ins, M.Sand{}), sb)):
  +b = B.bounds(ts)
  +c1 = Nat.is_lt(0n, B.smelters(ts))
  +c2 = B.some_outlet(outs)
  +c3 = B.inlets_ok(ins, ts, b)
  +c4 = B.outlets_ok(outs, ts, b)
  +c5 = Rate.is_le(P.total(ins, M.Coal{}), cb)
  +c6 = Rate.is_le(P.total(ins, M.Sand{}), sb)
  +c7 = B.minimal(B.inlets_of(ins, M.Coal{}), cb)
  +c8 = B.minimal(B.inlets_of(ins, M.Sand{}), sb)
  +rest = B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts))
  M.left(c8, rest, M.right(c7, c8 && rest, M.right(c6, c7 && (c8 && rest), M.right(c5, c6 && (c7 && (c8 && rest)), M.right(c4, c5 && (c6 && (c7 && (c8 && rest))), M.right(c3, c4 && (c5 && (c6 && (c7 && (c8 && rest)))), M.right(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))), M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest)))))), M.right(B.box_ok(b), c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && rest))))))), po)))))))))

# The prices are as legal as the rates they replace.
def priced_legal(+lay_w: Nat, +lay_h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  +w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +kc: Rate.Rate, +ks: Rate.Rate,
  +use_ok: M.Yes(usable_all(ins, ts, kc, ks)), +ok3: M.Yes(B.inlets_ok(priced(ins, kc, ks), ts, B.bounds(ts))),
  +lc: Rate.Le(kc, cb), +ls: Rate.Le(ks, sb),
  +nc: {B.inlets_of(ins, M.Coal{}) == 1n : Nat}, +ns: {B.inlets_of(ins, M.Sand{}) == 1n : Nat},
  +ok: M.Yes(B.legal(B.Design{B.Layout{lay_w, lay_h, ts}, ins, outs, grid}, Rate.Request{w, cb, sb}))) ->
    M.Yes(B.legal(B.Design{B.Layout{lay_w, lay_h, ts}, priced(ins, kc, ks), outs, grid}, Rate.Request{w, cb, sb})):
  +lay = {B.Layout{lay_w, lay_h, ts} : B.Layout}
  +d = {B.Design{lay, ins, outs, grid} : B.Design}
  +ps = priced(ins, kc, ks)
  +d2 = {B.Design{lay, ps, outs, grid} : B.Design}
  +q = {Rate.Request{w, cb, sb} : Rate.Request}
  +us = B.shift(ts)
  +dr = B.drains(outs, us)
  +b = B.bounds(ts)
  +pl = M.left(B.placed(d), B.ports_ok(d, q), ok)
  +po = M.right(B.placed(d), B.ports_ok(d, q), ok)
  M.joined(B.placed(d2), B.ports_ok(d2, q),
    M.joined(B.all_modelled(ts), B.apart(B.places_of(B.site(d2))), M.left(B.all_modelled(ts), B.apart(B.places_of(B.site(d))), pl),
      (%Equal.sym(+List<B.Tile>, B.places_of(B.site_of(us, B.leads(ps, us, B.tlen(us)), dr, grid)), B.places_of(B.site_of(us, B.leads(ins, us, B.tlen(us)), dr, grid)),
          places_same(us, B.leads(ps, us, B.tlen(us)), B.leads(ins, us, B.tlen(us)), dr, grid, leads_bare(ins, us, ts, kc, ks, B.tlen(us), use_ok))) :
          M.Yes(B.apart(_))
       M.right(B.all_modelled(ts), B.apart(B.places_of(B.site(d))), pl))),
    swap_ports(B.box_ok(b), Nat.is_lt(0n, B.smelters(ts)), B.some_outlet(outs), B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b),
      Rate.is_le(P.total(ins, M.Coal{}), cb), Rate.is_le(P.total(ins, M.Sand{}), sb), B.minimal(B.inlets_of(ins, M.Coal{}), cb),
      B.minimal(B.inlets_of(ins, M.Sand{}), sb), B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts)),
      B.inlets_ok(ps, ts, b), Rate.is_le(P.total(ps, M.Coal{}), cb), Rate.is_le(P.total(ps, M.Sand{}), sb),
      B.minimal(B.inlets_of(ps, M.Coal{}), cb), B.minimal(B.inlets_of(ps, M.Sand{}), sb), po, ok3,
      total_below(ins, kc, ks, M.Coal{}, cb, nc, lc), total_below(ins, kc, ks, M.Sand{}, sb, ns, ls),
      minimal_same(ins, kc, ks, M.Coal{}, cb, port_seven(ts, ins, outs, grid, cb, sb, w, lay_w, lay_h, po)),
      minimal_same(ins, kc, ks, M.Sand{}, sb, port_eight(ts, ins, outs, grid, cb, sb, w, lay_w, lay_h, po))))

# ---- The repriced design works ----

def pred_succ(n: Nat, +pos: Pos(n)) -> {1n+Nat.sub(n, 1n) == n : Nat}:
  match n:
    case 0n:
      Empty.absurd({1n+Nat.sub(0n, 1n) == 0n : Nat}, M.clash(pos))
    case 1n++k:
      A.succ_cong(Nat.sub(1n+k, 1n), k, sub_zero(k))

def all_copies(+n: Nat, +pos: Pos(n), +k: Rate.Rate, +b: Rate.Rate, +le: Rate.Le(k, M.share(b, Nat.sub(n, 1n)))) -> Rate.Le(Rate.scale(n, k), b):
  %pred_succ(n, pos) : Rate.Le(Rate.scale(_, k), b)
  share_whole(k, b, Nat.sub(n, 1n), le)

def Keeps(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @r:+List<Rate.Rate> -> M.Yes(L.offers(d, r, M.split(q, Nat.sub(n, 1n)))) -> @l:B.Luck -> Goes(q, L.supplied(d, r), n, l)

def only_one(+ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate, +i: M.Item, +c: {B.inlets_of(ins, i) == 1n : Nat}) -> One(Nil{}, priced(ins, kc, ks), i):
  Equal.trans(Nat, B.inlets_of(priced(ins, kc, ks), i), B.inlets_of(ins, i), 1n, priced_count(ins, kc, ks, i), c)

def priced_works(+lw: Nat, +lh: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  +w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +n: Nat, +pos: Pos(n), +kc: Rate.Rate, +ks: Rate.Rate,
  +pr: Prices(ins, ts, M.split(Rate.Request{w, cb, sb}, Nat.sub(n, 1n)), M.share(cb, Nat.sub(n, 1n)), M.share(sb, Nat.sub(n, 1n)), kc, ks),
  +ok: M.Yes(L.legal(B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, M.split(Rate.Request{w, cb, sb}, Nat.sub(n, 1n)))),
  one: Keeps(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n),
  two: Keeps(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n)) ->
    L.works(Rate.Request{w, cb, sb}, B.Design{B.Layout{lw, lh, ts}, priced(ins, kc, ks), outs, grid}, n):
  +j = Nat.sub(n, 1n)
  +r1 = second_of(M.Yes(usable_all(ins, ts, kc, ks)), Valid(ins, ts, M.split(Rate.Request{w, cb, sb}, j), M.share(cb, j), M.share(sb, j), kc, ks), pr)
  +use_ok = first_of(M.Yes(usable_all(ins, ts, kc, ks)), Valid(ins, ts, M.split(Rate.Request{w, cb, sb}, j), M.share(cb, j), M.share(sb, j), kc, ks), pr)
  +r2 = second_of(M.Yes(B.inlets_ok(priced(ins, kc, ks), ts, B.bounds(ts))), Between(ins, ts, M.split(Rate.Request{w, cb, sb}, j), M.share(cb, j), M.share(sb, j), kc, ks), r1)
  +ok3 = first_of(M.Yes(B.inlets_ok(priced(ins, kc, ks), ts, B.bounds(ts))), Between(ins, ts, M.split(Rate.Request{w, cb, sb}, j), M.share(cb, j), M.share(sb, j), kc, ks), r1)
  +r3 = second_of(Covers_use(M.split(Rate.Request{w, cb, sb}, j), kc, ks), Below(ins, ts, M.split(Rate.Request{w, cb, sb}, j), M.share(cb, j), M.share(sb, j), kc, ks), r2)
  +cover = first_of(Covers_use(M.split(Rate.Request{w, cb, sb}, j), kc, ks), Below(ins, ts, M.split(Rate.Request{w, cb, sb}, j), M.share(cb, j), M.share(sb, j), kc, ks), r2)
  +below = first_of(M.Both(Rate.Le(kc, M.share(cb, j)), Rate.Le(ks, M.share(sb, j))), M.Both({B.inlets_of(ins, M.Coal{}) == 1n : Nat}, {B.inlets_of(ins, M.Sand{}) == 1n : Nat}), r3)
  +counts = second_of(M.Both(Rate.Le(kc, M.share(cb, j)), Rate.Le(ks, M.share(sb, j))), M.Both({B.inlets_of(ins, M.Coal{}) == 1n : Nat}, {B.inlets_of(ins, M.Sand{}) == 1n : Nat}), r3)
  +lc = {first_of(Rate.Le(kc, M.share(cb, j)), Rate.Le(ks, M.share(sb, j)), below) : Rate.Le(kc, M.share(cb, j))}
  +ls = {second_of(Rate.Le(kc, M.share(cb, j)), Rate.Le(ks, M.share(sb, j)), below) : Rate.Le(ks, M.share(sb, j))}
  +nc = first_of({B.inlets_of(ins, M.Coal{}) == 1n : Nat}, {B.inlets_of(ins, M.Sand{}) == 1n : Nat}, counts)
  +ns = second_of({B.inlets_of(ins, M.Coal{}) == 1n : Nat}, {B.inlets_of(ins, M.Sand{}) == 1n : Nat}, counts)
  +lay = {B.Layout{lw, lh, ts} : B.Layout}
  +d = {B.Design{lay, ins, outs, grid} : B.Design}
  +ps = priced(ins, kc, ks)
  +d2 = {B.Design{lay, ps, outs, grid} : B.Design}
  +q = {Rate.Request{w, cb, sb} : Rate.Request}
  +s = M.split(q, j)
  +uc = M.share(w, j)
  +us = Rate.scale(2n, M.share(w, j))
  +ec = L.enough(ins, M.Coal{}, uc)
  +es = L.enough(ins, M.Sand{}, us)
  +ok1 = M.left(B.legal(d, s), ec && es, ok)
  +ok2 = M.right(B.legal(d, s), ec && es, ok)
  +c1 = Rate.is_le(uc, P.total(ins, M.Coal{}))
  +c2 = B.minimal(B.inlets_of(ins, M.Coal{}), uc)
  +c3 = Nat.is_le(L.slack(ins, M.Coal{}), 1n)
  +s1 = Rate.is_le(us, P.total(ins, M.Sand{}))
  +s2 = B.minimal(B.inlets_of(ins, M.Sand{}), us)
  +s3 = Nat.is_le(L.slack(ins, M.Sand{}), 1n)
  +shifted = B.shift(ts)
  +hc = only_one(ins, kc, ks, M.Coal{}, nc)
  +hs = only_one(ins, kc, ks, M.Sand{}, ns)
  (M.joined(B.legal(d2, s), L.enough(ps, M.Coal{}, uc) && L.enough(ps, M.Sand{}, us),
     priced_legal(lw, lh, ts, ins, outs, grid, uc, M.share(cb, j), M.share(sb, j), kc, ks, use_ok, ok3, lc, ls, nc, ns, ok1),
     M.joined(L.enough(ps, M.Coal{}, uc), L.enough(ps, M.Sand{}, us),
       price_enough(ins, kc, ks, M.Coal{}, uc, nc, first_of(Rate.Le(uc, kc), Rate.Le(us, ks), cover),
         M.left(c2, c3, M.right(c1, c2 && c3, M.left(ec, es, ok2)))),
       price_enough(ins, kc, ks, M.Sand{}, us, ns, second_of(Rate.Le(uc, kc), Rate.Le(us, ks), cover),
         M.left(s2, s3, M.right(s1, s2 && s3, M.right(ec, es, ok2)))))),
   (+l => serves_from(w, cb, sb, d2, n, l,
      lasts(w, cb, sb, lay, ins, outs, grid, n, prices(ins, kc, ks), ps, refit_prices(ins, kc, ks), s,
        (%through_none(ins, kc, ks) : M.Yes(L.offer(ins, _, Nil{}, ts, s))
         offer_through(ins, Nil{}, Nil{}, Nil{}, ts, s, kc, ks, cover, use_ok, hc, hs, offer_nothing(ps, Nil{}, ts, s))), one, l),
      site_draws(l, shifted, ins, B.drains(outs, shifted), grid, kc, ks, M.Nominal{},
        B.start(B.site(d2), l, Bool.not(B.placed(d2)) || B.dock_short(B.site(d2), l)), n, cb, sb, nc, ns,
        all_copies(n, pos, kc, cb, lc), all_copies(n, pos, ks, sb, ls))),
    +rs => +offered => +l => lasts(w, cb, sb, lay, ins, outs, grid, n, through(ins, rs, kc, ks), L.refit(ps, rs), refit_through(ins, rs, kc, ks), s,
      offer_through(ins, rs, Nil{}, Nil{}, ts, s, kc, ks, cover, use_ok, hc, hs, offered), two, l)))

# The best design's rates may be chosen: a design that works in n copies works
# with coal_price and sand_price too, if the request uses at most 30 sand a second.
# Evidence is used once and this uses it twice, so it is asked for twice; a
# decision hands out any number.
law new_rates_work:
  for q: Rate.Request
  for d: B.Design
  for +n: Nat
  for +pos: Pos(n)
  for +small: Rate.Le(Rate.scale(2n, T.wanted_of(q)), thirty())
  for one: L.works(q, d, n)
  for two: L.works(q, d, n)
  L.works(q, repriced(q, Nat.sub(n, 1n), d), n)

def new_rates_work(q, d, n, pos, small, one, two):
  match q:
    case Rate.Request{+w, +cb, +sb}:
      match d:
        case B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
          (+ok, more) = one
          (runs, keeps) = more
          (ok2, more2) = two
          (runs2, keeps2) = more2
          +j = Nat.sub(n, 1n)
          +d0 = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
          +q0 = {Rate.Request{w, cb, sb} : Rate.Request}
          +s = M.split(q0, j)
          +ec = L.enough(ins, M.Coal{}, M.share(w, j))
          +es = L.enough(ins, M.Sand{}, Rate.scale(2n, M.share(w, j)))
          +l1 = M.left(B.legal(d0, s), ec && es, ok)
          +l2 = M.right(B.legal(d0, s), ec && es, ok)
          +po = M.right(B.placed(d0), B.ports_ok(d0, s), l1)
          +wj = M.share(w, j)
          +cj = M.share(cb, j)
          +sj = M.share(sb, j)
          priced_works(lw, lh, ts, ins, outs, grid, w, cb, sb, n, pos, coal_price(q0, j, ins), sand_price(q0, j, ins),
            prices_good(w, cb, sb, j, ins, ts, small, port_three(ts, ins, outs, grid, cj, sj, wj, lw, lh, po),
              port_five(ts, ins, outs, grid, cj, sj, wj, lw, lh, po), port_six(ts, ins, outs, grid, cj, sj, wj, lw, lh, po),
              M.left(ec, es, l2), M.right(ec, es, l2)), ok, keeps, keeps2)

# ---- A finite list of rates is enough ----

# What one of k + 1 copies uses, and its share of the supply.
def four_rates(q: Rate.Request, +k: Nat) -> +List<Rate.Rate>:
  match q:
    case Rate.Request{+wanted, coal, sand}:
      [M.share(wanted, k), Rate.scale(2n, M.share(wanted, k)), M.share(coal, k), M.share(sand, k)]

# For 1 to m copies.
def rate_table(+q: Rate.Request, m: Nat) -> +List<Rate.Rate>:
  match m:
    case 0n:
      [thirty()]
    case 1n++k:
      List.append(&2, Rate.Rate, four_rates(q, k), rate_table(q, k))

def rate_left_go(a: Bool, b: Bool, -c: Bool, +ok: M.Yes(a || b), next: M.Yes(b) -> M.Yes(c)) -> M.Yes(a || c):
  match a:
    case True{}:
      {==}
    case False{}:
      next(ok)

def below_top_go(+k: Nat, +p: Nat, +lt: M.Yes(Nat.is_lt(k, 1n+p)), ne: {k == p : Nat} -> Empty, o: M.Yes(Nat.is_lt(k, p)) | M.Yes(Nat.is_le(p, k))) ->
    M.Yes(Nat.is_lt(k, p)):
  match o:
    case Inl{y}:
      y
    case Inr{+ge}:
      Empty.absurd(M.Yes(Nat.is_lt(k, p)), ne(A.le_antisym(k, p, A.succ_le_of_lt(k, 1n+p, lt), ge)))

def below_top(+k: Nat, +p: Nat, +lt: M.Yes(Nat.is_lt(k, 1n+p)), ne: {k == p : Nat} -> Empty) -> M.Yes(Nat.is_lt(k, p)):
  below_top_go(k, p, lt, ne, A.lt_or_ge(k, p))

def rate_left(xs: +List<Rate.Rate>, -ys: +List<Rate.Rate>, +r: Rate.Rate, +ok: M.Yes(rate_in(xs, r))) -> M.Yes(rate_in(List.append(&2, Rate.Rate, xs, ys), r)):
  match xs:
    case Nil{}:
      Empty.absurd(M.Yes(rate_in(ys, r)), M.clash(ok))
    case Con{+x, +rest}:
      rate_left_go(M.same_rate(x, r), rate_in(rest, r), rate_in(List.append(&2, Rate.Rate, rest, ys), r), ok, +h => rate_left(rest, ys, r, h))

def rate_right(xs: +List<Rate.Rate>, +ys: +List<Rate.Rate>, +r: Rate.Rate, +ok: M.Yes(rate_in(ys, r))) -> M.Yes(rate_in(List.append(&2, Rate.Rate, xs, ys), r)):
  match xs:
    case Nil{}:
      ok
    case Con{+x, +rest}:
      or_right(M.same_rate(x, r), rate_in(List.append(&2, Rate.Rate, rest, ys), r), rate_right(rest, ys, r, ok))

def in_table_go(+q: Rate.Request, +p: Nat, +k: Nat, +r: Rate.Rate, +lt: M.Yes(Nat.is_lt(k, 1n+p)), +ok: M.Yes(rate_in(four_rates(q, k), r)),
  o: {k == p : Nat} | ({k == p : Nat} -> Empty), next: M.Yes(Nat.is_lt(k, p)) -> M.Yes(rate_in(rate_table(q, p), r))) ->
    M.Yes(rate_in(List.append(&2, Rate.Rate, four_rates(q, p), rate_table(q, p)), r)):
  match o:
    case Inl{+e}:
      rate_left(four_rates(q, p), rate_table(q, p), r, (%e : M.Yes(rate_in(four_rates(q, _), r)); ok))
    case Inr{ne}:
      rate_right(four_rates(q, p), rate_table(q, p), r, next(below_top(k, p, lt, ne)))

def in_table(+q: Rate.Request, m: Nat, +k: Nat, +r: Rate.Rate, +lt: M.Yes(Nat.is_lt(k, m)), +ok: M.Yes(rate_in(four_rates(q, k), r))) ->
    M.Yes(rate_in(rate_table(q, m), r)):
  match m:
    case 0n:
      Empty.absurd(M.Yes(rate_in(rate_table(q, 0n), r)), A.not_lt_zero(k, lt))
    case 1n++p:
      in_table_go(q, p, k, r, lt, ok, A.dec_eq(k, p), +h => in_table(q, p, k, r, h, ok))

def thirty_in(+q: Rate.Request, m: Nat) -> M.Yes(rate_in(rate_table(q, m), thirty())):
  match m:
    case 0n:
      {==}
    case 1n++p:
      rate_right(four_rates(q, p), rate_table(q, p), thirty(), thirty_in(q, p))

def least_in(yes: Bool, +b: Rate.Rate, +rs: +List<Rate.Rate>, +ib: M.Yes(rate_in(rs, b)), +it: M.Yes(rate_in(rs, thirty()))) -> M.Yes(rate_in(rs, pick_least(yes, b))):
  match yes:
    case True{}:
      ib
    case False{}:
      it

def new_in(fast: Bool, +u: Rate.Rate, +b: Rate.Rate, +rs: +List<Rate.Rate>, +iu: M.Yes(rate_in(rs, u)), +ib: M.Yes(rate_in(rs, b)),
  +it: M.Yes(rate_in(rs, thirty()))) -> M.Yes(rate_in(rs, new_rate(fast, u, b))):
  match fast:
    case True{}:
      least_in(Rate.is_le(b, thirty()), b, rs, ib, it)
    case False{}:
      iu

def head_in(+r: Rate.Rate, -rest: +List<Rate.Rate>) -> M.Yes(rate_in(r <> rest, r)):
  %Equal.sym(Bool, M.same_rate(r, r), True{}, M.rate_same(r)) : M.Yes(_ || rate_in(rest, r))
  {==}

def tail_in(+x: Rate.Rate, +rest: +List<Rate.Rate>, +r: Rate.Rate, +ok: M.Yes(rate_in(rest, r))) -> M.Yes(rate_in(x <> rest, r)):
  or_right(M.same_rate(x, r), rate_in(rest, r), ok)

def price_in(item: M.Item, +kc: Rate.Rate, +ks: Rate.Rate, +rs: +List<Rate.Rate>, +ic: M.Yes(rate_in(rs, kc)), +iss: M.Yes(rate_in(rs, ks))) ->
    M.Yes(rate_in(rs, price_of(item, kc, ks))):
  match item:
    case M.Coal{}:
      ic
    case M.Sand{}:
      iss
    case M.Silicon{}:
      iss

def priced_in(ins: +List<P.Inlet>, +kc: Rate.Rate, +ks: Rate.Rate, +rs: +List<Rate.Rate>, +ic: M.Yes(rate_in(rs, kc)), +iss: M.Yes(rate_in(rs, ks))) ->
    M.Yes(rates_in(priced(ins, kc, ks), rs)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, r}, +rest}:
      M.joined(rate_in(rs, price_of(item, kc, ks)), rates_in(priced(rest, kc, ks), rs), price_in(item, kc, ks, rs, ic, iss), priced_in(rest, kc, ks, rs, ic, iss))

# The new rates are in the table.
def repriced_in(+w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +m: Nat, +k: Nat, +ins: +List<P.Inlet>, +lt: M.Yes(Nat.is_lt(k, m))) ->
    M.Yes(rates_in(priced(ins, coal_price(Rate.Request{w, cb, sb}, k, ins), sand_price(Rate.Request{w, cb, sb}, k, ins)), rate_table(Rate.Request{w, cb, sb}, m))):
  +q = {Rate.Request{w, cb, sb} : Rate.Request}
  +a = M.share(w, k)
  +b = Rate.scale(2n, M.share(w, k))
  +c = M.share(cb, k)
  +d = M.share(sb, k)
  +rs = rate_table(q, m)
  +ia = in_table(q, m, k, a, lt, head_in(a, [b, c, d]))
  +ib = in_table(q, m, k, b, lt, tail_in(a, [b, c, d], b, head_in(b, [c, d])))
  +ic = in_table(q, m, k, c, lt, tail_in(a, [b, c, d], c, tail_in(b, [c, d], c, head_in(c, [d]))))
  +id = in_table(q, m, k, d, lt, tail_in(a, [b, c, d], d, tail_in(b, [c, d], d, tail_in(c, [d], d, head_in(d, Nil{})))))
  priced_in(ins, new_rate(swift(ins, M.Coal{}), a, c), new_rate(swift(ins, M.Sand{}), b, d), rs,
    new_in(swift(ins, M.Coal{}), a, c, rs, ia, ic, thirty_in(q, m)), new_in(swift(ins, M.Sand{}), b, d, rs, ib, id, thirty_in(q, m)))

# The class's limits on the tiles alone.
def shaped(c: Class, d: B.Design) -> Bool:
  match c:
    case Class{+at, limit, +reach, +links, rates}:
      match d:
        case B.Design{B.Layout{+w, +h, +ts}, ins, outs, grid}:
          framed(B.bounds(ts), at, limit, w, h) && all_neat(ts, links, Nat.add(reach, w), Nat.add(reach, h))

def more_pos(u: Rate.Rate, k: Rate.Rate, +le: Rate.Le(u, k), +pos: Pos(Rate.num(u))) -> Pos(Rate.num(k)):
  match u k:
    case Rate.Rate{+a, +b} Rate.Rate{+n, +p}:
      A.pos_of_mul_l(n, 1n+b, A.lt_le_trans(0n, Nat.mul(a, 1n+p), Nat.mul(n, 1n+b), A.mul_pos(a, 1n+p, pos, {==}), le))

def share_pos(w: Rate.Rate, +k: Nat, +pos: Pos(Rate.num(w))) -> Pos(Rate.num(M.share(w, k))):
  match w:
    case Rate.Rate{+a, +b}:
      pos

# What the law's inlets bring is more than nothing.
def works_fed(+ins: +List<P.Inlet>, +u: Rate.Rate, +pos: Pos(Rate.num(u)), +ec: M.Yes(L.enough(ins, M.Coal{}, u))) -> M.Yes(fed(ins)):
  more_pos(u, P.total(ins, M.Coal{}),
    M.left(Rate.is_le(u, P.total(ins, M.Coal{})), B.minimal(B.inlets_of(ins, M.Coal{}), u) && Nat.is_le(L.slack(ins, M.Coal{}), 1n), ec), pos)

# Within the table's copies, the repriced design is in the class.
def repriced_fits(+w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, +e: B.Design, +m: Nat,
  +k: Nat, +ek: {k == Nat.sub(m, 1n) : Nat}, +lt: M.Yes(Nat.is_lt(k, limit)), +some: Pos(Rate.num(w)),
  +shape: M.Yes(shaped(Class{at, limit, reach, links, rate_table(Rate.Request{w, cb, sb}, limit)}, e)),
  +ok: M.Yes(L.legal(repriced(Rate.Request{w, cb, sb}, k, e), M.split(Rate.Request{w, cb, sb}, Nat.sub(m, 1n))))) ->
    M.Yes(fits(Class{at, limit, reach, links, rate_table(Rate.Request{w, cb, sb}, limit)}, repriced(Rate.Request{w, cb, sb}, k, e))):
  match e:
    case B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +q = {Rate.Request{w, cb, sb} : Rate.Request}
      +j = Nat.sub(m, 1n)
      +ps = priced(ins, coal_price(q, k, ins), sand_price(q, k, ins))
      +g0 = framed(B.bounds(ts), at, limit, lw, lh)
      +g1 = all_neat(ts, links, Nat.add(reach, lw), Nat.add(reach, lh))
      +g2 = rates_in(ps, rate_table(q, limit))
      +ec = L.enough(ps, M.Coal{}, M.share(w, j))
      +es = L.enough(ps, M.Sand{}, Rate.scale(2n, M.share(w, j)))
      M.joined(g0, g1 && (g2 && fed(ps)), M.left(g0, g1, shape), M.joined(g1, g2 && fed(ps), M.right(g0, g1, shape),
        M.joined(g2, fed(ps), repriced_in(w, cb, sb, limit, k, ins, lt),
          works_fed(ps, M.share(w, j), share_pos(w, j, some),
            M.left(ec, es, M.right(B.legal(B.Design{B.Layout{lw, lh, ts}, ps, outs, grid}, M.split(q, j)), ec && es, ok))))))

def legal_twice_of(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) ->
    M.Yes(L.legal(d, M.split(q, Nat.sub(n, 1n)))) & L.works(q, d, n):
  (+ok, more) = w
  (ok, (ok, more))

def same_size(e: B.Design, +q: Rate.Request, +k: Nat) -> {area(repriced(q, k, e)) == area(e) : Nat} & {cost(repriced(q, k, e)) == cost(e) : Nat}:
  match e:
    case B.Design{B.Layout{lw, lh, ts}, +ins, outs, grid}:
      ({==}, {==})

def few_enough(+w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, +d: B.Design, +n: Nat,
  all: Unbeaten(x => y => k => L.works(x, y, k), Rate.Request{w, cb, sb}, Class{at, limit, reach, links, rate_table(Rate.Request{w, cb, sb}, limit)}, d, n),
  +some: Pos(Rate.num(w)), +e: B.Design, +m: Nat, +pos: Pos(m), +lt: M.Yes(Nat.is_lt(Nat.sub(m, 1n), limit)),
  +shape: M.Yes(shaped(Class{at, limit, reach, links, rate_table(Rate.Request{w, cb, sb}, limit)}, e)),
  g: M.Yes(L.legal(repriced(Rate.Request{w, cb, sb}, Nat.sub(m, 1n), e), M.split(Rate.Request{w, cb, sb}, Nat.sub(m, 1n)))) &
    L.works(Rate.Request{w, cb, sb}, repriced(Rate.Request{w, cb, sb}, Nat.sub(m, 1n), e), m),
  same: {area(repriced(Rate.Request{w, cb, sb}, Nat.sub(m, 1n), e)) == area(e) : Nat} &
    {cost(repriced(Rate.Request{w, cb, sb}, Nat.sub(m, 1n), e)) == cost(e) : Nat}) -> no_worse(d, n, e, m):
  (+ok, works) = g
  (+ea, +ec) = same
  +f = repriced(Rate.Request{w, cb, sb}, Nat.sub(m, 1n), e)
  %ea : O.no_worse(area(d), n, Nat.mul(n, cost(d)), _, m, Nat.mul(m, cost(e)))
  %ec : O.no_worse(area(d), n, Nat.mul(n, cost(d)), area(f), m, Nat.mul(m, _))
  all(f, m, repriced_fits(w, cb, sb, at, limit, reach, links, e, m, Nat.sub(m, 1n), {==}, lt, some, shape, ok), pos, works)

# A print with a smelter covers a tile.
def shape_side(b: B.Bounds, +at: Nat, +limit: Nat, +w: Nat, +h: Nat, +f: M.Yes(framed(b, at, limit, Nat.add(at, w), Nat.add(at, h)))) ->
    {side_product(b) == Nat.mul(w, h) : Nat}:
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +R = Nat.add(at, w)
      +S = Nat.add(at, h)
      +small = Nat.is_le(Nat.mul(Nat.sub(R, at), Nat.sub(S, at)), limit)
      +f1 = M.right(Nat.is_eq(l, at), Nat.is_eq(o, at) && (Nat.is_eq(r, R) && (Nat.is_eq(p, S) && small)), f)
      +f2 = M.right(Nat.is_eq(o, at), Nat.is_eq(r, R) && (Nat.is_eq(p, S) && small), f1)
      +f3 = M.right(Nat.is_eq(r, R), Nat.is_eq(p, S) && small, f2)
      %Equal.sym(Nat, l, at, A.eq_of_is_eq(l, at, M.left(Nat.is_eq(l, at), Nat.is_eq(o, at) && (Nat.is_eq(r, R) && (Nat.is_eq(p, S) && small)), f))) :
        {Nat.mul(Nat.sub(r, _), Nat.sub(p, o)) == Nat.mul(w, h) : Nat}
      %Equal.sym(Nat, o, at, A.eq_of_is_eq(o, at, M.left(Nat.is_eq(o, at), Nat.is_eq(r, R) && (Nat.is_eq(p, S) && small), f1))) :
        {Nat.mul(Nat.sub(r, at), Nat.sub(p, _)) == Nat.mul(w, h) : Nat}
      %Equal.sym(Nat, r, R, A.eq_of_is_eq(r, R, M.left(Nat.is_eq(r, R), Nat.is_eq(p, S) && small, f2))) :
        {Nat.mul(Nat.sub(_, at), Nat.sub(p, at)) == Nat.mul(w, h) : Nat}
      %Equal.sym(Nat, p, S, A.eq_of_is_eq(p, S, M.left(Nat.is_eq(p, S), small, f3))) :
        {Nat.mul(Nat.sub(R, at), Nat.sub(_, at)) == Nat.mul(w, h) : Nat}
      %Equal.sym(Nat, Nat.sub(R, at), w, sub_add(at, w)) : {Nat.mul(_, Nat.sub(S, at)) == Nat.mul(w, h) : Nat}
      %Equal.sym(Nat, Nat.sub(S, at), h, sub_add(at, h)) : {Nat.mul(w, _) == Nat.mul(w, h) : Nat}
      {==}

def print_covers(+ts: +List<B.Tile>, +at: Nat, +limit: Nat, +w: Nat, +h: Nat, +f: M.Yes(framed(B.bounds(ts), at, limit, w, h)),
  +some: M.Yes(Nat.is_lt(0n, B.smelters(ts)))) -> Pos(side_product(B.bounds(ts))):
  +b = B.bounds(ts)
  +le = header_right(b, at, limit, w, h, f, bounds_ordered(ts))
  +u = Nat.sub(w, at)
  +v = Nat.sub(h, at)
  +g = {(%Equal.sym(Nat, Nat.add(at, u), w, A.add_sub_of_le(at, w, M.left(Nat.is_le(at, w), Nat.is_le(at, h), le))) :
      M.Yes(framed(b, at, limit, _, Nat.add(at, v)))
    %Equal.sym(Nat, Nat.add(at, v), h, A.add_sub_of_le(at, h, M.right(Nat.is_le(at, w), Nat.is_le(at, h), le))) : M.Yes(framed(b, at, limit, w, _))
    f) : M.Yes(framed(b, at, limit, Nat.add(at, u), Nat.add(at, v)))}
  +open = wide(ts, at, limit, u, v, some, g)
  +s1 = Nat.is_lt(at, Nat.add(at, u))
  +s2 = Nat.is_lt(at, Nat.add(at, v))
  %Equal.sym(Nat, side_product(b), Nat.mul(u, v), shape_side(b, at, limit, u, v, g)) : Pos(_)
  A.mul_pos(u, v, pos_side(at, u, M.left(s1, s2, open)), pos_side(at, v, M.right(s1, s2, open)))

def legal_covers(e: B.Design, +w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, +rs: +List<Rate.Rate>,
  +shape: M.Yes(shaped(Class{at, limit, reach, links, rs}, e)), +ok: M.Yes(L.legal(e, Rate.Request{w, cb, sb}))) -> Pos(area(e)):
  match e:
    case B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +d = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
      +q = {Rate.Request{w, cb, sb} : Rate.Request}
      +b = B.bounds(ts)
      +c1 = Nat.is_lt(0n, B.smelters(ts))
      +rest = B.some_outlet(outs) && (B.inlets_ok(ins, ts, b) && (B.outlets_ok(outs, ts, b) &&
        (Rate.is_le(P.total(ins, M.Coal{}), cb) && (Rate.is_le(P.total(ins, M.Sand{}), sb) &&
        (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) &&
        (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts)))))))))
      +ok1 = M.left(B.legal(d, q), L.enough(ins, M.Coal{}, w) && L.enough(ins, M.Sand{}, Rate.scale(2n, w)), ok)
      print_covers(ts, at, limit, lw, lh, M.left(framed(b, at, limit, lw, lh), all_neat(ts, links, Nat.add(reach, lw), Nat.add(reach, lh)), shape),
        M.left(c1, rest, M.right(B.box_ok(b), c1 && rest, M.right(B.placed(d), B.ports_ok(d, q), ok1))))

def any_rates_go(+w: Rate.Rate, +cb: Rate.Rate, +sb: Rate.Rate, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, +d: B.Design, +n: Nat,
  all: Unbeaten(x => y => k => L.works(x, y, k), Rate.Request{w, cb, sb}, Class{at, limit, reach, links, rate_table(Rate.Request{w, cb, sb}, limit)}, d, n),
  +room: M.Yes(Nat.is_le(O.span(area(d), n), limit)), +some: Pos(Rate.num(w)), +small: Rate.Le(Rate.scale(2n, w), thirty()),
  +e: B.Design, +m: Nat, +pos: Pos(m), +shape: M.Yes(shaped(Class{at, limit, reach, links, rate_table(Rate.Request{w, cb, sb}, limit)}, e)),
  o: M.Yes(Nat.is_le(m, limit)) | M.Yes(Nat.is_lt(limit, m)),
  one: M.Yes(L.legal(e, M.split(Rate.Request{w, cb, sb}, Nat.sub(m, 1n)))) & L.works(Rate.Request{w, cb, sb}, e, m),
  two: L.works(Rate.Request{w, cb, sb}, e, m)) -> no_worse(d, n, e, m):
  match o:
    case Inl{+le}:
      (+ok, first) = one
      +q = {Rate.Request{w, cb, sb} : Rate.Request}
      +j = Nat.sub(m, 1n)
      few_enough(w, cb, sb, at, limit, reach, links, d, n, all, some, e, m, pos,
        A.lt_of_succ_le(j, limit, (%Equal.sym(Nat, 1n+j, m, pred_succ(m, pos)) : M.Yes(Nat.is_le(_, limit)); le)), shape,
        legal_twice_of(q, repriced(q, j, e), m, new_rates_work(q, e, m, pos, small, first, two)), same_size(e, q, j))
    case Inr{+big}:
      (+ok, first) = one
      +j = Nat.sub(m, 1n)
      O.escape(area(d), n, Nat.mul(n, cost(d)), area(e), m, Nat.mul(m, cost(e)), limit,
        legal_covers(e, M.share(w, j), M.share(cb, j), M.share(sb, j), at, limit, reach, links, rate_table(Rate.Request{w, cb, sb}, limit), shape, ok),
        pos, room, Inr{big})

# The finite table of rates loses nothing. Let (d, n) be the best of the class
# with rate_table(q, limit), its score at most limit, and let the whole
# request use at most 30 sand a second (15 silicon). Then no design whose
# tiles are of the class beats it, whatever its inlets' rates are.
law any_rates:
  for q: Rate.Request
  for +at: Nat
  for +limit: Nat
  for +reach: Nat
  for +links: Nat
  for +d: B.Design
  for +n: Nat
  for all: Unbeaten(x => y => k => L.works(x, y, k), q, Class{at, limit, reach, links, rate_table(q, limit)}, d, n)
  for +room: M.Yes(Nat.is_le(O.span(area(d), n), limit))
  for +some: Pos(Rate.num(T.wanted_of(q)))
  for +small: Rate.Le(Rate.scale(2n, T.wanted_of(q)), thirty())
  for +e: B.Design
  for +m: Nat
  for +pos: Pos(m)
  for +shape: M.Yes(shaped(Class{at, limit, reach, links, rate_table(q, limit)}, e))
  for one: L.works(q, e, m)
  for two: L.works(q, e, m)
  no_worse(d, n, e, m)

def any_rates(q, at, limit, reach, links, d, n, all, room, some, small, e, m, pos, shape, one, two):
  match q:
    case Rate.Request{+w, +cb, +sb}:
      any_rates_go(w, cb, sb, at, limit, reach, links, d, n, all, room, some, small, e, m, pos, shape, A.le_or_gt(m, limit),
        legal_twice_of(Rate.Request{w, cb, sb}, e, m, one), two)

# ---- The header ----
# The model reads the tiles alone, so a design with a wrong header works, and
# scores, as the same tiles with the right one.

def right_layout(ts: +List<B.Tile>, b: B.Bounds) -> B.Layout:
  match b:
    case B.Bounds{left, bottom, right, top}:
      B.Layout{right, top, ts}

def headed(d: B.Design) -> B.Design:
  match d:
    case B.Design{B.Layout{w, h, +ts}, ins, outs, grid}:
      B.Design{right_layout(ts, B.bounds(ts)), ins, outs, grid}

def headed_go(q: Rate.Request, b: B.Bounds, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>,
  +grid: +List<Game.Link>, +n: Nat, works: L.works(q, B.Design{B.Layout{w, h, ts}, ins, outs, grid}, n)) ->
    L.works(q, B.Design{right_layout(ts, b), ins, outs, grid}, n):
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      match b:
        case B.Bounds{left, bottom, +right, +top}:
          works

law any_header:
  for +q: Rate.Request
  for d: B.Design
  for +n: Nat
  for works: L.works(q, d, n)
  L.works(q, headed(d), n)

def any_header(q, d, n, works):
  match d:
    case B.Design{B.Layout{+w, +h, +ts}, +ins, +outs, +grid}:
      headed_go(q, B.bounds(ts), w, h, ts, ins, outs, grid, n, works)

# ---- All designs ----

# A design whose tiles the class allows and that does what e does.
def Home(+q: Rate.Request, +c: Class, +e: B.Design, +m: Nat) -> Type:
  &f:B.Design -> M.Yes(shaped(c, f)) & L.works(q, f, m) & L.works(q, f, m) & {area(f) == area(e) : Nat} & {cost(f) == cost(e) : Nat}

def beats_home(+q: Rate.Request, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, +d: B.Design, +n: Nat,
  all: Unbeaten(x => y => k => L.works(x, y, k), q, Class{at, limit, reach, links, rate_table(q, limit)}, d, n),
  +room: M.Yes(Nat.is_le(O.span(area(d), n), limit)), +some: Pos(Rate.num(T.wanted_of(q))),
  +small: Rate.Le(Rate.scale(2n, T.wanted_of(q)), thirty()), +e: B.Design, +m: Nat, +pos: Pos(m),
  h: Home(q, Class{at, limit, reach, links, rate_table(q, limit)}, e, m)) -> no_worse(d, n, e, m):
  (+f, +shape, one, two, ea, ec) = h
  %ea : O.no_worse(area(d), n, Nat.mul(n, cost(d)), _, m, Nat.mul(m, cost(e)))
  %ec : O.no_worse(area(d), n, Nat.mul(n, cost(d)), area(f), m, Nat.mul(m, _))
  any_rates(q, at, limit, reach, links, d, n, all, room, some, small, f, m, pos, shape, one, two)

def nothing_beats_go(+q: Rate.Request, +at: Nat, +limit: Nat, +reach: Nat, +links: Nat, +d: B.Design, +n: Nat,
  all: Unbeaten(x => y => k => L.works(x, y, k), q, Class{at, limit, reach, links, rate_table(q, limit)}, d, n),
  +room: M.Yes(Nat.is_le(O.span(area(d), n), limit)), +some: Pos(Rate.num(T.wanted_of(q))),
  +small: Rate.Le(Rate.scale(2n, T.wanted_of(q)), thirty()), +e: B.Design, +m: Nat, +pos: Pos(m),
  o: M.Yes(Nat.is_le(area(e), limit)) | M.Yes(Nat.is_lt(limit, area(e))),
  home: M.Yes(Nat.is_le(area(e), limit)) -> Home(q, Class{at, limit, reach, links, rate_table(q, limit)}, e, m)) -> no_worse(d, n, e, m):
  match o:
    case Inl{le}:
      beats_home(q, at, limit, reach, links, d, n, all, room, some, small, e, m, pos, home(le))
    case Inr{big}:
      beats_larger(d, n, limit, e, m, pos, room, big)

# No design at all beats the best of the class, if each working rival of at
# most limit tiles has a home in it. That is what is left to prove elsewhere:
# moving to the origin, and targets and links beyond the class's limits.
law nothing_beats:
  for +q: Rate.Request
  for +at: Nat
  for +limit: Nat
  for +reach: Nat
  for +links: Nat
  for +d: B.Design
  for +n: Nat
  for all: Unbeaten(x => y => k => L.works(x, y, k), q, Class{at, limit, reach, links, rate_table(q, limit)}, d, n)
  for +room: M.Yes(Nat.is_le(O.span(area(d), n), limit))
  for +some: Pos(Rate.num(T.wanted_of(q)))
  for +small: Rate.Le(Rate.scale(2n, T.wanted_of(q)), thirty())
  for +e: B.Design
  for +m: Nat
  for +pos: Pos(m)
  for home: M.Yes(Nat.is_le(area(e), limit)) -> Home(q, Class{at, limit, reach, links, rate_table(q, limit)}, e, m)
  no_worse(d, n, e, m)

def nothing_beats(q, at, limit, reach, links, d, n, all, room, some, small, e, m, pos, home):
  nothing_beats_go(q, at, limit, reach, links, d, n, all, room, some, small, e, m, pos, A.le_or_gt(area(e), limit), home)

