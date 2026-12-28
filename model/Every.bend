import Base
import ../Objective.bend as O
import ./Arith.bend as A
import ./Finite.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Blocks.bend as B
import ./Law.bend as L

# Exact search over all designs of a finite class, for all blocks and the
# score of LAWS.bend. Law.works is only ever asked, never unfolded, apart from
# its first half (Blocks.legal).
#
# search: the best (design, copies) of a list, given a decision for one.
# designs: the list of every legal design of a class; in_designs proves it
# complete. best puts the two together. The last part is about what the class
# leaves out: header sizes, dead settings, the place of the print, the rates.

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
# reach: how far past the box's right and top edge a bridge's target or a
# node's link may point. links: the most links in one node's configuration.
# rates: what an inlet may be given.

type Class is Data:
  Class{at: Nat, area: Nat, reach: Nat, links: Nat, rates: +List<Rate.Rate>}

def framed(b: B.Bounds, +at: Nat, area: Nat, +w: Nat, +h: Nat) -> Bool:
  match b:
    case B.Bounds{left, bottom, +right, +top}:
      Nat.is_eq(left, at) && (Nat.is_eq(bottom, at) && (Nat.is_eq(right, w) && (Nat.is_eq(top, h) &&
        Nat.is_le(Nat.mul(Nat.sub(w, at), Nat.sub(h, at)), area))))

def spans(b: B.Block) -> Bool:
  match b:
    case B.Bridge{}:
      True{}
    case B.Phase{}:
      True{}
    case o:
      False{}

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

# Only a bridge has a target.
def target_ok(b: B.Block, to: Maybe<&2, Game.Link>, x: Nat, y: Nat) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{k}:
      spans(b) && near(k, x, y)

# Only a node has links.
def links_ok(b: B.Block, ks: +List<Game.Link>, n: Nat, x: Nat, y: Nat) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{k, +rest}:
      B.is_node(b) && (Nat.is_le(1n+List.length(&2, Game.Link, rest), n) && all_near(k <> rest, x, y))

def neat(t: B.Tile, n: Nat, +x: Nat, +y: Nat) -> Bool:
  match t:
    case B.Tile{+b, tx, ty, rot, item, to, links}:
      target_ok(b, to, x, y) && links_ok(b, links, n, x, y)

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
# at, at, holds at most area tiles, and is what the header says; only bridges
# have targets and only nodes have links, within the limits; every inlet's rate
# is one of rates; and the coal inlets bring something.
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

def targets(span: Bool, win: +List<Game.Link>) -> +List<Maybe<&2, Game.Link>>:
  match span:
    case True{}:
      None{} <> F.map(~Unit, ~Game.Link, ~Maybe<&2, Game.Link>, ~some_link, Unit{}, win)
    case False{}:
      [None{}]

def wirings(node: Bool, n: Nat, win: +List<Game.Link>) -> +List<+List<Game.Link>>:
  match node:
    case True{}:
      F.lists(~Game.Link, n, win)
    case False{}:
      [Nil{}]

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

def wirings_of(+b: B.Block, +z: Zone) -> +List<Wiring()>:
  F.pairs(Maybe<&2, Game.Link>, +List<Game.Link>, targets(spans(b), window(z)), wirings(B.is_node(b), links_of(z), window(z)))

def settings_of(+b: B.Block, +z: Zone) -> +List<Setting()>:
  F.pairs(Maybe<&2, M.Item>, Wiring(), settings(), wirings_of(b, z))

def turns_of(+b: B.Block, +z: Zone) -> +List<Turn()>:
  F.pairs(Game.Rot, Setting(), rots(), settings_of(b, z))

def bodies_of(+b: B.Block, +z: Zone) -> +List<Body()>:
  F.pairs(Game.Link, Turn(), places(z), turns_of(b, z))

def tiles_with(+z: Zone, +b: B.Block) -> +List<B.Tile>:
  F.map(~B.Block, ~Body(), ~B.Tile, ~tile_of, b, bodies_of(b, z))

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
  +span: Bool, to: Maybe<&2, Game.Link>, -b: B.Block, +same: {spans(b) == span : Bool},
  +e: M.Yes(target_ok(b, to, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))))) ->
    F.In(Maybe<&2, Game.Link>, to, targets(span, window(Zone{at, w, h, reach, links, rates, inlets}))):
  match span:
    case True{}:
      match to:
        case None{}:
          Inl{{==}}
        case Some{+k}:
          Inr{F.in_map(~Unit, ~Game.Link, ~Maybe<&2, Game.Link>, ~some_link, Unit{}, k,
            window(Zone{at, w, h, reach, links, rates, inlets}),
            in_window(at, w, h, reach, links, rates, inlets, k,
              (%same : M.Yes(_ && near(k, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h)))); e)))}
    case False{}:
      match to:
        case None{}:
          Inl{{==}}
        case Some{+k}:
          Empty.absurd(F.In(Maybe<&2, Game.Link>, Some{k}, [None{}]),
            M.clash(%same : M.Yes(_ && near(k, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h)))); e))

def in_wirings(+at: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat, +rates: +List<Rate.Rate>, +inlets: Nat,
  node: Bool, ks: +List<Game.Link>, +b: B.Block, +same: {B.is_node(b) == node : Bool},
  +e: M.Yes(links_ok(b, ks, links, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))))) ->
    F.In(+List<Game.Link>, ks, wirings(node, links, window(Zone{at, w, h, reach, links, rates, inlets}))):
  match node:
    case True{}:
      match ks:
        case Nil{}:
          F.in_lists(~Game.Link, Nil{}, links, window(Zone{at, w, h, reach, links, rates, inlets}), Unit{})
        case Con{+k, +rest}:
          +X = Nat.add(reach, Nat.add(at, w))
          +Y = Nat.add(reach, Nat.add(at, h))
          +n = Nat.is_le(1n+List.length(&2, Game.Link, rest), links)
          +win = window(Zone{at, w, h, reach, links, rates, inlets})
          +both = M.right(B.is_node(b), n && all_near(k <> rest, X, Y), e)
          F.in_lists(~Game.Link, k <> rest, links, win, F.within(Game.Link, k <> rest, links, win,
            M.left(n, all_near(k <> rest, X, Y), both),
            all_window(at, w, h, reach, links, rates, inlets, k <> rest, M.right(n, all_near(k <> rest, X, Y), both))))
    case False{}:
      match ks:
        case Nil{}:
          Inl{{==}}
        case Con{+k, +rest}:
          Empty.absurd(F.In(+List<Game.Link>, k <> rest, [Nil{}]),
            M.clash(%same : M.Yes(_ && (Nat.is_le(1n+List.length(&2, Game.Link, rest), links) &&
              all_near(k <> rest, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))))); e))

def in_palette(+at: Nat, +w: Nat, +h: Nat, +reach: Nat, +links: Nat, +rates: +List<Rate.Rate>, +inlets: Nat,
  +b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ks: +List<Game.Link>,
  here: F.In(Game.Link, Game.Link{x, y}, places(Zone{at, w, h, reach, links, rates, inlets})),
  real: M.Yes(B.modelled(b) || B.unlinked(b, to)),
  +e: M.Yes(target_ok(b, to, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))) &&
    links_ok(b, ks, links, Nat.add(reach, Nat.add(at, w)), Nat.add(reach, Nat.add(at, h))))) ->
    F.In(B.Tile, B.Tile{b, x, y, rot, item, to, ks}, palette(Zone{at, w, h, reach, links, rates, inlets})):
  +X = Nat.add(reach, Nat.add(at, w))
  +Y = Nat.add(reach, Nat.add(at, h))
  +z = {Zone{at, w, h, reach, links, rates, inlets} : Zone}
  F.in_flat_map(~Zone, ~B.Block, ~B.Tile, ~(+q => +c => tiles_with(q, c)), z, b, B.Tile{b, x, y, rot, item, to, ks}, blocks(),
    in_blocks(b, to, real),
    F.in_map(~B.Block, ~Body(), ~B.Tile, ~tile_of, b, (Game.Link{x, y}, (rot, (item, (to, ks)))), bodies_of(b, z),
      F.in_pairs(Game.Link, Turn(), Game.Link{x, y}, (rot, (item, (to, ks))), places(z), turns_of(b, z), here,
        F.in_pairs(Game.Rot, Setting(), rot, (item, (to, ks)), rots(), settings_of(b, z), in_rots(rot),
          F.in_pairs(Maybe<&2, M.Item>, Wiring(), item, (to, ks), settings(), wirings_of(b, z), in_settings(item),
            F.in_pairs(Maybe<&2, Game.Link>, +List<Game.Link>, to, ks, targets(spans(b), window(z)),
              wirings(B.is_node(b), links_of(z), window(z)),
              in_targets(at, w, h, reach, links, rates, inlets, spans(b), to, b, {==},
                M.left(target_ok(b, to, X, Y), links_ok(b, ks, links, X, Y), e)),
              in_wirings(at, w, h, reach, links, rates, inlets, B.is_node(b), ks, b, {==},
                M.right(target_ok(b, to, X, Y), links_ok(b, ks, links, X, Y), e))))))))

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

