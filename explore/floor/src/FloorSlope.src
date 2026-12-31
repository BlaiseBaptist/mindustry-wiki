import Base
import ./Arith.bend as A
import ./FloorRoom.bend as R
import ./FloorSums.bend as U
import ./FloorTouch.bend as T
import ./Machine.bend as M

# A LIMIT THAT GROWS WITH THE NUMBER OF MACHINES (slope). A tile that carries
# items has four sides, so at most four machines lie beside it. Every machine
# needs one beside it, so to s x s tiles for each machine comes a quarter.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- Four sides ----

# How often the squares ts cover the four neighbours of c.
def arms(+ts: +List<R.Sq>, c: T.Cell) -> Nat:
  match c:
    case T.Cell{+i, +j}:
      Nat.add(Nat.add(R.cover(ts, 1n+i, j), R.cover(ts, i, 1n+j)), Nat.add(R.cover(ts, Nat.sub(i, 1n), j), R.cover(ts, i, Nat.sub(j, 1n))))

def total(+ts: +List<R.Sq>, xs: +List<T.Cell>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{+c, r}:
      Nat.add(arms(ts, c), total(ts, r))

def arms_four(+ts: +List<R.Sq>, c: T.Cell, +a: Yes(R.apart(ts))) -> Le(arms(ts, c), 4n):
  match c:
    case T.Cell{+i, +j}:
      A.add_le_add(Nat.add(R.cover(ts, 1n+i, j), R.cover(ts, i, 1n+j)), 2n, Nat.add(R.cover(ts, Nat.sub(i, 1n), j), R.cover(ts, i, Nat.sub(j, 1n))), 2n,
        A.add_le_add(R.cover(ts, 1n+i, j), 1n, R.cover(ts, i, 1n+j), 1n, R.once(ts, 1n+i, j, a), R.once(ts, i, 1n+j, a)),
        A.add_le_add(R.cover(ts, Nat.sub(i, 1n), j), 1n, R.cover(ts, i, Nat.sub(j, 1n)), 1n, R.once(ts, Nat.sub(i, 1n), j, a), R.once(ts, i, Nat.sub(j, 1n), a)))

def total_four(+ts: +List<R.Sq>, xs: +List<T.Cell>, +a: Yes(R.apart(ts))) -> Le(total(ts, xs), Nat.mul(T.len(xs), 4n)):
  match xs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      A.add_le_add(arms(ts, c), 4n, total(ts, r), Nat.mul(T.len(r), 4n), arms_four(ts, c, a), total_four(ts, r, a))

def arms_cons(+t: R.Sq, +r: +List<R.Sq>, c: T.Cell) -> Le(Nat.add(arms([t], c), arms(r, c)), arms(t <> r, c)):
  match c:
    case T.Cell{+i, +j}:
      U.plain([R.bit(R.covers(t, 1n+i, j)), R.bit(R.covers(t, i, 1n+j)), R.bit(R.covers(t, Nat.sub(i, 1n), j)), R.bit(R.covers(t, i, Nat.sub(j, 1n))),
          R.cover(r, 1n+i, j), R.cover(r, i, 1n+j), R.cover(r, Nat.sub(i, 1n), j), R.cover(r, i, Nat.sub(j, 1n))],
        U.P{U.P{U.P{U.P{U.V{0n}, U.O{}}, U.P{U.V{1n}, U.O{}}}, U.P{U.P{U.V{2n}, U.O{}}, U.P{U.V{3n}, U.O{}}}}, U.P{U.P{U.V{4n}, U.V{5n}}, U.P{U.V{6n}, U.V{7n}}}},
        U.P{U.P{U.P{U.V{0n}, U.V{4n}}, U.P{U.V{1n}, U.V{5n}}}, U.P{U.P{U.V{2n}, U.V{6n}}, U.P{U.V{3n}, U.V{7n}}}}, {==})

def total_cons(+t: R.Sq, +r: +List<R.Sq>, xs: +List<T.Cell>) -> Le(Nat.add(total([t], xs), total(r, xs)), total(t <> r, xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+c, +rest}:
      +a = {arms([t], c) : Nat}
      +b = {total([t], rest) : Nat}
      +d = {arms(r, c) : Nat}
      +e = {total(r, rest) : Nat}
      +f = {arms(t <> r, c) : Nat}
      +g = {total(t <> r, rest) : Nat}
      A.le_trans(Nat.add(Nat.add(a, b), Nat.add(d, e)), Nat.add(Nat.add(a, d), Nat.add(b, e)), Nat.add(f, g),
        U.plain([a, b, d, e], U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{3n}}}, {==}),
        A.add_le_add(Nat.add(a, d), f, Nat.add(b, e), g, arms_cons(t, r, c), total_cons(t, r, rest)))

# ---- What lies beside a machine is on one of its arms ----

def first_on(x: Nat, +s: Nat) -> Yes(R.on(x, x, 1n+s)):
  match x:
    case 0n:
      {==}
    case 1n+p:
      first_on(p, s)

def zero_on(s: Nat) -> Yes(R.on(s, 0n, 1n+s)):
  match s:
    case 0n:
      {==}
    case 1n+p:
      zero_on(p)

def last_on(x: Nat, +s: Nat) -> Yes(R.on(Nat.add(x, s), x, 1n+s)):
  match x:
    case 0n:
      zero_on(s)
    case 1n+p:
      last_on(p, s)

def sub_none(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def after_on(x: Nat, +s: Nat, +i: Nat, e: Yes(Nat.is_eq(1n+i, x))) -> Yes(R.on(1n+i, x, 1n+s)):
  match x:
    case 0n:
      Empty.absurd(Yes(R.on(1n+i, 0n, 1n+s)), M.clash(e))
    case 1n++p:
      %A.eq_of_is_eq(i, p, e) : Yes(R.on(i, _, 1n+s))
      first_on(i, s)

def before_on(+x: Nat, +s: Nat, +i: Nat, e: Yes(Nat.is_eq(i, Nat.add(x, 1n+s)))) -> Yes(R.on(Nat.sub(i, 1n), x, 1n+s)):
  %Equal.sym(Nat, i, 1n+Nat.add(x, s), Equal.trans(Nat, i, Nat.add(x, 1n+s), 1n+Nat.add(x, s), A.eq_of_is_eq(i, Nat.add(x, 1n+s), e), A.add_succ(x, s))) : Yes(R.on(Nat.sub(_, 1n), x, 1n+s))
  %Equal.sym(Nat, Nat.sub(Nat.add(x, s), 0n), Nat.add(x, s), sub_none(Nat.add(x, s))) : Yes(R.on(_, x, 1n+s))
  last_on(x, s)

# One of the four is there.
def some_arm(a: Bool, b: Bool, c: Bool, d: Bool, y: Yes(Bool.or(Bool.or(a, b), Bool.or(c, d)))) -> Le(1n, Nat.add(Nat.add(Nat.add(R.bit(a), 0n), Nat.add(R.bit(b), 0n)), Nat.add(Nat.add(R.bit(c), 0n), Nat.add(R.bit(d), 0n)))):
  match a b c d:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{}:
      y

def pick4(+a: Bool, +b: Bool, +c: Bool, +d: Bool, y: (Yes(a) | Yes(b)) | (Yes(c) | Yes(d))) -> Yes(Bool.or(Bool.or(a, b), Bool.or(c, d))):
  match y:
    case Inl{Inl{x}}:
      T.or_l(Bool.or(a, b), Bool.or(c, d), T.or_l(a, b, x))
    case Inl{Inr{x}}:
      T.or_l(Bool.or(a, b), Bool.or(c, d), T.or_r(a, b, x))
    case Inr{Inl{x}}:
      T.or_r(Bool.or(a, b), Bool.or(c, d), T.or_l(c, d, x))
    case Inr{Inr{x}}:
      T.or_r(Bool.or(a, b), Bool.or(c, d), T.or_r(c, d, x))

def beside_arm(g: T.Cell, +q: Nat, c: T.Cell, y: Yes(T.beside(g, 1n+q, c))) -> Le(1n, arms([T.at_sq(g, 1n+q)], c)):
  match g c:
    case T.Cell{+x, +y0} T.Cell{+i, +j}:
      +s = {1n+q : Nat}
      +cx = {Bool.or(T.next(i, x), Nat.is_eq(i, Nat.add(x, s))) : Bool}
      +cy = {Bool.or(T.next(j, y0), Nat.is_eq(j, Nat.add(y0, s))) : Bool}
      +a = {Bool.and(R.on(1n+i, x, s), R.on(j, y0, s)) : Bool}
      +b = {Bool.and(R.on(i, x, s), R.on(1n+j, y0, s)) : Bool}
      +c2 = {Bool.and(R.on(Nat.sub(i, 1n), x, s), R.on(j, y0, s)) : Bool}
      +d = {Bool.and(R.on(i, x, s), R.on(Nat.sub(j, 1n), y0, s)) : Bool}
      some_arm(a, b, c2, d,
        T.either(Bool.and(cx, R.on(j, y0, s)), Bool.and(cy, R.on(i, x, s)), Yes(Bool.or(Bool.or(a, b), Bool.or(c2, d))), y,
          +z => T.either(T.next(i, x), Nat.is_eq(i, Nat.add(x, s)), Yes(Bool.or(Bool.or(a, b), Bool.or(c2, d))), R.and_l(cx, R.on(j, y0, s), z),
            e => pick4(a, b, c2, d, Inl{Inl{R.and_i(R.on(1n+i, x, s), R.on(j, y0, s), after_on(x, q, i, e), R.and_r(cx, R.on(j, y0, s), z))}}),
            e => pick4(a, b, c2, d, Inr{Inl{R.and_i(R.on(Nat.sub(i, 1n), x, s), R.on(j, y0, s), before_on(x, q, i, e), R.and_r(cx, R.on(j, y0, s), z))}})),
          +z => T.either(T.next(j, y0), Nat.is_eq(j, Nat.add(y0, s)), Yes(Bool.or(Bool.or(a, b), Bool.or(c2, d))), R.and_l(cy, R.on(i, x, s), z),
            e => pick4(a, b, c2, d, Inl{Inr{R.and_i(R.on(i, x, s), R.on(1n+j, y0, s), R.and_r(cy, R.on(i, x, s), z), after_on(y0, q, j, e))}}),
            e => pick4(a, b, c2, d, Inr{Inr{R.and_i(R.on(i, x, s), R.on(Nat.sub(j, 1n), y0, s), R.and_r(cy, R.on(i, x, s), z), before_on(y0, q, j, e))}}))))

def reached_one(ys: +List<T.Cell>, +all: +List<T.Cell>, +g: T.Cell, +q: Nat, +w: Nat, +h: Nat, y: Yes(T.reached(ys, all, False{}, 0n, g, 1n+q, w, h))) -> Le(1n, total([T.at_sq(g, 1n+q)], ys)):
  match ys:
    case Nil{}:
      Empty.absurd(Le(1n, 0n), M.clash(y))
    case Con{+c, +r}:
      +t = {[T.at_sq(g, 1n+q)] : +List<R.Sq>}
      T.either(Bool.and(T.beside(g, 1n+q, c), True{}), T.reached(r, all, False{}, 0n, g, 1n+q, w, h), Le(1n, Nat.add(arms(t, c), total(t, r))), y,
        z => A.le_trans(1n, arms(t, c), Nat.add(arms(t, c), total(t, r)), beside_arm(g, q, c, R.and_l(T.beside(g, 1n+q, c), True{}, z)), A.le_add_r(arms(t, c), total(t, r))),
        z => A.le_trans(1n, total(t, r), Nat.add(arms(t, c), total(t, r)), reached_one(r, all, g, q, w, h, z), A.le_add_l(arms(t, c), total(t, r))))

def all_total(gs: +List<T.Cell>, +xs: +List<T.Cell>, +q: Nat, +w: Nat, +h: Nat, +y: Yes(T.all_reached(gs, xs, False{}, 0n, 1n+q, w, h))) -> Le(T.len(gs), total(T.squares(gs, 1n+q), xs)):
  match gs:
    case Nil{}:
      A.zero_le(total(Nil{}, xs))
    case Con{+g, +r}:
      +t = {T.at_sq(g, 1n+q) : R.Sq}
      +rs = {T.squares(r, 1n+q) : +List<R.Sq>}
      +a = {T.reached(xs, xs, False{}, 0n, g, 1n+q, w, h) : Bool}
      A.le_trans(1n+T.len(r), Nat.add(total([t], xs), total(rs, xs)), total(t <> rs, xs),
        A.add_le_add(1n, total([t], xs), T.len(r), total(rs, xs), reached_one(xs, xs, g, q, w, h, R.and_l(a, T.all_reached(r, xs, False{}, 0n, 1n+q, w, h), y)), all_total(r, xs, q, w, h, R.and_r(a, T.all_reached(r, xs, False{}, 0n, 1n+q, w, h), y))),
        total_cons(t, rs, xs))

# ---- Every tile counts once ----

def count(cs: +List<T.Cell>, +ts: +List<R.Sq>) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{+c, r}:
      Nat.add(T.times(ts, c), count(r, ts))

def times_once(+ts: +List<R.Sq>, c: T.Cell, +a: Yes(R.apart(ts))) -> Le(T.times(ts, c), 1n):
  match c:
    case T.Cell{+i, +j}:
      R.once(ts, i, j, a)

def held_bit(n: Nat) -> Le(R.bit(Nat.is_lt(0n, n)), n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      A.zero_le(p)

def keep_len(b: Bool, +c: T.Cell, +r: +List<T.Cell>) -> {T.len(T.keep(b, c, r)) == Nat.add(R.bit(b), T.len(r)) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def shared(cs: +List<T.Cell>, +ms: +List<R.Sq>, +os: +List<R.Sq>, +a: Yes(R.apart(R.join(ms, os)))) -> Le(Nat.add(count(cs, ms), T.len(T.carried(cs, os))), T.len(cs)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +m = {T.times(ms, c) : Nat}
      +o = {T.times(os, c) : Nat}
      +b = {R.bit(T.held(os, c)) : Nat}
      +x = {count(r, ms) : Nat}
      +y = {T.len(T.carried(r, os)) : Nat}
      %Equal.sym(Nat, T.len(T.keep(T.held(os, c), c, T.carried(r, os))), Nat.add(b, y), keep_len(T.held(os, c), c, T.carried(r, os))) : Le(Nat.add(Nat.add(m, x), _), 1n+T.len(r))
      A.le_trans(Nat.add(Nat.add(m, x), Nat.add(b, y)), Nat.add(Nat.add(m, b), Nat.add(x, y)), 1n+T.len(r),
        U.plain([m, x, b, y], U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{3n}}}, {==}),
        A.add_le_add(Nat.add(m, b), 1n, Nat.add(x, y), T.len(r),
          A.le_trans(Nat.add(m, b), Nat.add(m, o), 1n, A.add_le_add_l(m, b, o, held_bit(o)), (%T.times_join(ms, os, c) : Le(_, 1n); times_once(R.join(ms, os), c, a))),
          shared(r, ms, os, a)))

# ---- A square in the box covers its tiles ----

# How many of the first n places are among the s from x on.
def run(n: Nat, +x: Nat, +s: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++p:
      Nat.add(R.bit(R.on(p, x, s)), run(p, x, s))

def bit_le(a: Bool, b: Bool, f: Yes(a) -> Yes(b)) -> Le(R.bit(a), R.bit(b)):
  match a:
    case False{}:
      A.zero_le(R.bit(b))
    case True{}:
      %Equal.sym(Bool, b, True{}, f({==})) : Le(1n, R.bit(_))
      {==}

def on_more(i: Nat, x: Nat, s: Nat, y: Yes(R.on(i, x, s))) -> Yes(R.on(i, x, 1n+s)):
  match i x s:
    case 0n 0n s:
      {==}
    case 1n+k 0n 0n:
      Empty.absurd(Yes(R.on(1n+k, 0n, 1n)), M.clash(y))
    case 1n+k 0n 1n+q:
      on_more(k, 0n, q, y)
    case 0n 1n+p s:
      Empty.absurd(Yes(R.on(0n, 1n+p, 1n+s)), M.clash(y))
    case 1n+k 1n+p s:
      on_more(k, p, s, y)

def run_more(n: Nat, +x: Nat, +s: Nat) -> Le(run(n, x, s), run(n, x, 1n+s)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      A.add_le_add(R.bit(R.on(p, x, s)), R.bit(R.on(p, x, 1n+s)), run(p, x, s), run(p, x, 1n+s), bit_le(R.on(p, x, s), R.on(p, x, 1n+s), y => on_more(p, x, s, y)), run_more(p, x, s))

def or_up(+p: Nat, +q: Nat, y: Yes(Nat.is_le(p, q)) | {p == 1n+q : Nat}) -> Yes(Nat.is_le(p, q)) | {1n+p == 2n+q : Nat}:
  match y:
    case Inl{x}:
      Inl{x}
    case Inr{e}:
      Inr{A.succ_cong(p, 1n+q, e)}

def or_eq(a: Nat, b: Nat, y: Yes(Nat.is_le(a, 1n+b))) -> Yes(Nat.is_le(a, b)) | {a == 1n+b : Nat}:
  match a b:
    case 0n b:
      Inl{A.zero_le(b)}
    case 1n++p 0n:
      Inr{A.succ_cong(p, 0n, A.le_zero(p, y))}
    case 1n++p 1n++q:
      or_up(p, q, or_eq(p, q, y))

def full_on(+p: Nat, +x: Nat, +s: Nat, +e: {Nat.add(x, s) == p : Nat}, +f: Le(s, run(p, x, s))) -> Le(1n+s, Nat.add(R.bit(R.on(p, x, 1n+s)), run(p, x, 1n+s))):
  +y = {(%e : Yes(R.on(_, x, 1n+s)); last_on(x, s)) : Yes(R.on(p, x, 1n+s))}
  %Equal.sym(Bool, R.on(p, x, 1n+s), True{}, y) : Le(1n+s, Nat.add(R.bit(_), run(p, x, 1n+s)))
  A.le_trans(s, run(p, x, s), run(p, x, 1n+s), f, run_more(p, x, s))

def run_go(+p: Nat, +x: Nat, s: Nat, o: Yes(Nat.is_le(Nat.add(x, s), p)) | {Nat.add(x, s) == 1n+p : Nat}, f: Le(Nat.add(x, s), p) -> Le(s, run(p, x, s)), g: @+z:Nat -> Le(Nat.add(x, z), p) -> Le(z, run(p, x, z))) -> Le(s, run(1n+p, x, s)):
  match s o:
    case 0n o:
      A.zero_le(run(1n+p, x, 0n))
    case 1n++z Inl{l}:
      A.le_trans(1n+z, run(p, x, 1n+z), run(1n+p, x, 1n+z), f(l), A.le_add_l(R.bit(R.on(p, x, 1n+z)), run(p, x, 1n+z)))
    case 1n++z Inr{e}:
      +k = {A.succ_inj(Nat.add(x, z), p, Equal.trans(Nat, 1n+Nat.add(x, z), Nat.add(x, 1n+z), 1n+p, Equal.sym(Nat, Nat.add(x, 1n+z), 1n+Nat.add(x, z), A.add_succ(x, z)), e)) : {Nat.add(x, z) == p : Nat}}
      full_on(p, x, z, k, g(z, (%k : Le(Nat.add(x, z), _); A.le_refl(Nat.add(x, z)))))

def run_all(n: Nat, +x: Nat, +s: Nat, +l: Le(Nat.add(x, s), n)) -> Le(s, run(n, x, s)):
  match n:
    case 0n:
      A.le_trans(s, Nat.add(x, s), 0n, A.le_add_l(x, s), l)
    case 1n++p:
      run_go(p, x, s, or_eq(Nat.add(x, s), p, l), z => run_all(p, x, s, z), +s2 => z => run_all(p, x, s2, z))

def count_col(h: Nat, +i: Nat, +rest: +List<T.Cell>, +x: Nat, +y: Nat, +s: Nat) -> Le(Nat.add(Nat.mul(R.bit(R.on(i, x, s)), run(h, y, s)), count(rest, [R.Sq{x, y, s}])), count(T.col(i, h, rest), [R.Sq{x, y, s}])):
  match h:
    case 0n:
      %Equal.sym(Nat, Nat.mul(R.bit(R.on(i, x, s)), 0n), 0n, A.mul_zero(R.bit(R.on(i, x, s)))) : Le(Nat.add(_, count(rest, [R.Sq{x, y, s}])), count(rest, [R.Sq{x, y, s}]))
      A.le_refl(count(rest, [R.Sq{x, y, s}]))
    case 1n++p:
      +a = {R.bit(R.on(i, x, s)) : Nat}
      +b = {R.bit(R.on(p, y, s)) : Nat}
      +r = {run(p, y, s) : Nat}
      +c = {count(rest, [R.Sq{x, y, s}]) : Nat}
      +d = {count(T.col(i, p, rest), [R.Sq{x, y, s}]) : Nat}
      %Equal.sym(Nat, R.bit(Bool.and(R.on(i, x, s), R.on(p, y, s))), Nat.mul(a, b), R.bit_and(R.on(i, x, s), R.on(p, y, s))) : Le(Nat.add(Nat.mul(a, Nat.add(b, r)), c), Nat.add(Nat.add(_, 0n), d))
      %Equal.sym(Nat, Nat.mul(a, Nat.add(b, r)), Nat.add(Nat.mul(a, b), Nat.mul(a, r)), A.mul_add(a, b, r)) : Le(Nat.add(_, c), Nat.add(Nat.add(Nat.mul(a, b), 0n), d))
      U.by([Nat.mul(a, b), Nat.mul(a, r), c, d], U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, U.P{U.P{U.V{0n}, U.O{}}, U.V{3n}}, U.P{U.V{1n}, U.V{2n}}, U.V{3n}, {==}, count_col(p, i, rest, x, y, s))

def count_cells(w: Nat, +h: Nat, +x: Nat, +y: Nat, +s: Nat) -> Le(Nat.mul(run(w, x, s), run(h, y, s)), count(T.cells(w, h), [R.Sq{x, y, s}])):
  match w:
    case 0n:
      {==}
    case 1n++p:
      +a = {R.bit(R.on(p, x, s)) : Nat}
      +r = {run(p, x, s) : Nat}
      +q = {run(h, y, s) : Nat}
      +c = {count(T.cells(p, h), [R.Sq{x, y, s}]) : Nat}
      %Equal.sym(Nat, Nat.mul(Nat.add(a, r), q), Nat.add(Nat.mul(a, q), Nat.mul(r, q)), A.add_mul(a, r, q)) : Le(_, count(T.col(p, h, T.cells(p, h)), [R.Sq{x, y, s}]))
      A.le_trans(Nat.add(Nat.mul(a, q), Nat.mul(r, q)), Nat.add(Nat.mul(a, q), c), count(T.col(p, h, T.cells(p, h)), [R.Sq{x, y, s}]),
        A.add_le_add_l(Nat.mul(a, q), Nat.mul(r, q), c, count_cells(p, h, x, y, s)), count_col(h, p, T.cells(p, h), x, y, s))

def times_two(+t: R.Sq, +r: +List<R.Sq>, c: T.Cell) -> Le(Nat.add(T.times([t], c), T.times(r, c)), T.times(t <> r, c)):
  match c:
    case T.Cell{+i, +j}:
      U.plain([R.bit(R.covers(t, i, j)), R.cover(r, i, j)], U.P{U.P{U.V{0n}, U.O{}}, U.V{1n}}, U.P{U.V{0n}, U.V{1n}}, {==})

def count_cons(cs: +List<T.Cell>, +t: R.Sq, +r: +List<R.Sq>) -> Le(Nat.add(count(cs, [t]), count(cs, r)), count(cs, t <> r)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +rest}:
      +a = {T.times([t], c) : Nat}
      +b = {count(rest, [t]) : Nat}
      +d = {T.times(r, c) : Nat}
      +e = {count(rest, r) : Nat}
      A.le_trans(Nat.add(Nat.add(a, b), Nat.add(d, e)), Nat.add(Nat.add(a, d), Nat.add(b, e)), Nat.add(T.times(t <> r, c), count(rest, t <> r)),
        U.plain([a, b, d, e], U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{3n}}}, {==}),
        A.add_le_add(Nat.add(a, d), T.times(t <> r, c), Nat.add(b, e), count(rest, t <> r), times_two(t, r, c), count_cons(rest, t, r)))

def area_count(ts: +List<R.Sq>, +w: Nat, +h: Nat, +l: Yes(R.inside(ts, w, h))) -> Le(R.area(ts), count(T.cells(w, h), ts)):
  match ts:
    case Nil{}:
      A.zero_le(count(T.cells(w, h), Nil{}))
    case Con{R.Sq{+x, +y, +s}, +r}:
      +t = {R.Sq{x, y, s} : R.Sq}
      +cs = {T.cells(w, h) : +List<T.Cell>}
      +l1 = {R.and_l(R.lies(t, w, h), R.inside(r, w, h), l) : Yes(R.lies(t, w, h))}
      A.le_trans(Nat.add(Nat.mul(s, s), R.area(r)), Nat.add(count(cs, [t]), count(cs, r)), count(cs, t <> r),
        A.add_le_add(Nat.mul(s, s), count(cs, [t]), R.area(r), count(cs, r),
          A.le_trans(Nat.mul(s, s), Nat.mul(run(w, x, s), run(h, y, s)), count(cs, [t]),
            A.mul_le_mul(s, run(w, x, s), s, run(h, y, s), run_all(w, x, s, R.and_l(Nat.is_le(Nat.add(x, s), w), Nat.is_le(Nat.add(y, s), h), l1)), run_all(h, y, s, R.and_r(Nat.is_le(Nat.add(x, s), w), Nat.is_le(Nat.add(y, s), h), l1))),
            count_cells(w, h, x, y, s)),
          area_count(r, w, h, R.and_r(R.lies(t, w, h), R.inside(r, w, h), l))),
        count_cons(cs, t, r))

def len_col(h: Nat, +i: Nat, +rest: +List<T.Cell>) -> {T.len(T.col(i, h, rest)) == Nat.add(h, T.len(rest)) : Nat}:
  match h:
    case 0n:
      {==}
    case 1n++p:
      A.succ_cong(T.len(T.col(i, p, rest)), Nat.add(p, T.len(rest)), len_col(p, i, rest))

def len_cells(w: Nat, +h: Nat) -> {T.len(T.cells(w, h)) == Nat.mul(w, h) : Nat}:
  match w:
    case 0n:
      {==}
    case 1n++p:
      Equal.trans(Nat, T.len(T.col(p, h, T.cells(p, h))), Nat.add(h, T.len(T.cells(p, h))), Nat.add(h, Nat.mul(p, h)), len_col(h, p, T.cells(p, h)), Equal.cong(Nat, Nat, z => Nat.add(h, z), T.len(T.cells(p, h)), Nat.mul(p, h), len_cells(p, h)))

# ---- The limit ----

def join_two(a: +List<R.Sq>, -b: +List<R.Sq>, -c: +List<R.Sq>) -> {R.join(R.join(a, b), c) == R.join(a, R.join(b, c)) : +List<R.Sq>}:
  match a:
    case Nil{}:
      {==}
    case Con{t, r}:
      Equal.cong(+List<R.Sq>, +List<R.Sq>, z => t <> z, R.join(R.join(r, b), c), R.join(r, R.join(b, c)), join_two(r, b, c))

def head_in(a: +List<R.Sq>, +b: +List<R.Sq>, +w: Nat, +h: Nat, +y: Yes(R.inside(R.join(a, b), w, h))) -> Yes(R.inside(a, w, h)):
  match a:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      R.and_i(R.lies(t, w, h), R.inside(r, w, h), R.and_l(R.lies(t, w, h), R.inside(R.join(r, b), w, h), y), head_in(r, b, w, h, R.and_r(R.lies(t, w, h), R.inside(R.join(r, b), w, h), y)))

def times4(+n: Nat, +a: Nat) -> {Nat.mul(n, 1n+Nat.mul(4n, a)) == Nat.add(n, Nat.mul(4n, Nat.mul(n, a))) : Nat}:
  Equal.trans(Nat, Nat.mul(n, 1n+Nat.mul(4n, a)), Nat.add(n, Nat.mul(n, Nat.mul(4n, a))), Nat.add(n, Nat.mul(4n, Nat.mul(n, a))), A.mul_succ(n, Nat.mul(4n, a)),
    Equal.cong(Nat, Nat, z => Nat.add(n, z), Nat.mul(n, Nat.mul(4n, a)), Nat.mul(4n, Nat.mul(n, a)),
      Equal.trans(Nat, Nat.mul(n, Nat.mul(4n, a)), Nat.mul(Nat.mul(n, 4n), a), Nat.mul(4n, Nat.mul(n, a)), Equal.sym(Nat, Nat.mul(Nat.mul(n, 4n), a), Nat.mul(n, Nat.mul(4n, a)), A.mul_assoc(n, 4n, a)),
        Equal.trans(Nat, Nat.mul(Nat.mul(n, 4n), a), Nat.mul(Nat.mul(4n, n), a), Nat.mul(4n, Nat.mul(n, a)), Equal.cong(Nat, Nat, z => Nat.mul(z, a), Nat.mul(n, 4n), Nat.mul(4n, n), A.mul_comm(n, 4n)), A.mul_assoc(4n, n, a)))))

# Four times the tiles that n machines of side s and e more need.
def quarters(+n: Nat, +s: Nat, +e: Nat) -> Nat:
  Nat.add(Nat.mul(n, 1n+Nat.mul(4n, Nat.mul(s, s))), Nat.mul(4n, e))

# gs: the machines, 1+q wide. ns: other blocks with e tiles or more. os: the
# blocks that carry items. Every machine lies beside a tile of os.
law slope:
  for +gs: +List<T.Cell>
  for +ns: +List<R.Sq>
  for +os: +List<R.Sq>
  for +w: Nat
  for +h: Nat
  for +q: Nat
  for +n: Nat
  for +e: Nat
  for +ap: Yes(R.apart(R.join(T.squares(gs, 1n+q), R.join(ns, os))))
  for +ins: Yes(R.inside(R.join(T.squares(gs, 1n+q), R.join(ns, os)), w, h))
  for +hn: Le(n, T.len(gs))
  for +he: Le(e, R.area(ns))
  for +re: Yes(T.all_reached(gs, T.carried(T.cells(w, h), os), False{}, 0n, 1n+q, w, h))
  Le(quarters(n, 1n+q, e), Nat.mul(Nat.mul(w, h), 4n))

def slope(gs, ns, os, w, h, q, n, e, ap, ins, hn, he, re):
  +cs = {T.cells(w, h) : +List<T.Cell>}
  +xs = {T.carried(cs, os) : +List<T.Cell>}
  +sq = {T.squares(gs, 1n+q) : +List<R.Sq>}
  +ms = {R.join(sq, ns) : +List<R.Sq>}
  +a2 = {Nat.mul(1n+q, 1n+q) : Nat}
  +j = {join_two(sq, ns, os) : {R.join(ms, os) == R.join(sq, R.join(ns, os)) : +List<R.Sq>}}
  +ap2 = {(%Equal.sym(+List<R.Sq>, R.join(ms, os), R.join(sq, R.join(ns, os)), j) : Yes(R.apart(_)); ap) : Yes(R.apart(R.join(ms, os)))}
  +in2 = {head_in(ms, os, w, h, (%Equal.sym(+List<R.Sq>, R.join(ms, os), R.join(sq, R.join(ns, os)), j) : Yes(R.inside(_, w, h)); ins)) : Yes(R.inside(ms, w, h))}
  +g = {T.len(gs) : Nat}
  +x = {T.len(xs) : Nat}
  +wh = {Nat.mul(w, h) : Nat}
  +ga = {Nat.mul(g, a2) : Nat}
  +na = {Nat.mul(n, a2) : Nat}
  +ar = {R.area(ns) : Nat}
  +four = {(%A.mul_comm(x, 4n) : Le(g, _); A.le_trans(g, total(sq, xs), Nat.mul(x, 4n), all_total(gs, xs, q, w, h, re), total_four(sq, xs, T.head_apart(sq, R.join(ns, os), ap)))) : Le(g, Nat.mul(4n, x))}
  +same = {(%Equal.sym(Nat, T.len(gs), R.len(sq), T.same_len(gs, 1n+q)) : {R.area(ms) == Nat.add(Nat.mul(_, a2), ar) : Nat}; R.area_join(sq, ns, 1n+q, T.sides(gs, 1n+q))) : {R.area(ms) == Nat.add(ga, ar) : Nat}}
  +box = {(%len_cells(w, h) : Le(Nat.add(Nat.add(ga, ar), x), _); (%same : Le(Nat.add(_, x), T.len(cs)); A.le_trans(Nat.add(R.area(ms), x), Nat.add(count(cs, ms), x), T.len(cs), A.add_le_add_r(R.area(ms), count(cs, ms), x, area_count(ms, w, h, in2)), shared(cs, ms, os, ap2)))) :
    Le(Nat.add(Nat.add(ga, ar), x), wh)}
  +b1 = {A.le_trans(Nat.add(Nat.add(na, e), x), Nat.add(Nat.add(ga, ar), x), wh, A.add_le_add_r(Nat.add(na, e), Nat.add(ga, ar), x, A.add_le_add(na, ga, e, ar, A.mul_le_mul_r(n, g, a2, hn), he)), box) : Le(Nat.add(Nat.add(na, e), x), wh)}
  +b4 = {A.mul_le_mul_l(4n, Nat.add(Nat.add(na, e), x), wh, b1) : Le(Nat.mul(4n, Nat.add(Nat.add(na, e), x)), Nat.mul(4n, wh))}
  +nx = {A.le_trans(n, g, Nat.mul(4n, x), hn, four) : Le(n, Nat.mul(4n, x))}
  %A.mul_comm(4n, wh) : Le(quarters(n, 1n+q, e), _)
  %Equal.sym(Nat, Nat.mul(n, 1n+Nat.mul(4n, a2)), Nat.add(n, Nat.mul(4n, na)), times4(n, a2)) : Le(Nat.add(_, Nat.mul(4n, e)), Nat.mul(4n, wh))
  +fx = {Nat.mul(4n, x) : Nat}
  A.le_trans(Nat.add(Nat.add(n, Nat.mul(4n, na)), Nat.mul(4n, e)), Nat.mul(4n, Nat.add(Nat.add(na, e), x)), Nat.mul(4n, wh),
    U.by([n, na, e, x], U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{1n}, U.P{U.V{1n}, U.P{U.V{1n}, U.O{}}}}}}, U.P{U.V{2n}, U.P{U.V{2n}, U.P{U.V{2n}, U.P{U.V{2n}, U.O{}}}}}},
      U.P{U.P{U.P{U.V{1n}, U.V{2n}}, U.V{3n}}, U.P{U.P{U.P{U.V{1n}, U.V{2n}}, U.V{3n}}, U.P{U.P{U.P{U.V{1n}, U.V{2n}}, U.V{3n}}, U.P{U.P{U.P{U.V{1n}, U.V{2n}}, U.V{3n}}, U.O{}}}}},
      U.V{0n}, U.P{U.V{3n}, U.P{U.V{3n}, U.P{U.V{3n}, U.P{U.V{3n}, U.O{}}}}}, {==}, nx),
    b4)
