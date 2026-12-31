import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# How many of the next items an inlet on a phase conveyor may refuse (lag), and what follows for the credit of its line:
# all laws of AutoNight, AutoMorn, AutoHop, AutoExit and AutoIntake that name no block and no item, so they hold for any
# recipe. Collected by explore/genphase/pure.py. q: what an item is worth, owed: what a tick asks, h and g: credits.

# How many of the next items the inlet may refuse while the conveyor is full. shut: nothing fits its end;
# due: unless the end is updated before it.
def lag(fresh: Bool, had: Bool, odd: Bool, full: Bool, end: Bool) -> Nat:
  match fresh had odd full end:
    case True{} False{} False{} f e:
      2n
    case True{} False{} True{} False{} e:
      1n
    case True{} False{} True{} True{} True{}:
      1n
    case True{} False{} True{} True{} False{}:
      3n
    case False{} False{} o f e:
      3n
    case False{} True{} False{} f e:
      2n
    case False{} True{} True{} False{} e:
      1n
    case False{} True{} True{} True{} True{}:
      1n
    case False{} True{} True{} True{} False{}:
      3n
    case True{} True{} False{} False{} e:
      1n
    case True{} True{} False{} True{} True{}:
      1n
    case True{} True{} False{} True{} False{}:
      3n
    case True{} True{} True{} False{} e:
      0n
    case True{} True{} True{} True{} e:
      2n

def lag_of(room: Bool, n: Nat) -> Nat:
  match room:
    case True{}:
      0n
    case False{}:
      n

def is_full(n: Nat) -> Bool:
  Bool.not(Nat.is_lt(n, 10n))

def two(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: {a == b : Nat}, +y: {c == d : Nat}) -> {Nat.add(a, c) == Nat.add(b, d) : Nat}:
  Equal.trans(Nat, Nat.add(a, c), Nat.add(b, c), Nat.add(b, d), Equal.cong(Nat, Nat, z => Nat.add(z, c), a, b, x), Equal.cong(Nat, Nat, z => Nat.add(b, z), c, d, y))

# s ran on: down by one, or from none to at most four.
def Lagged(+s: Nat, +s2: Nat) -> Data:
  St.OneOf({s == 1n+s2 : Nat}, M.Both({s == 0n : Nat}, T.Le(s2, 4n)))

def no_left(a: Nat, +b: Nat, h: {Nat.add(a, b) == 0n : Nat}) -> {a == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++x:
      Empty.absurd({1n+x == 0n : Nat}, A.false_true(A.le_of_eq(1n+Nat.add(x, b), 0n, h)))

def no_right(a: Nat, +b: Nat, h: {Nat.add(a, b) == 0n : Nat}) -> {b == 0n : Nat}:
  match a:
    case 0n:
      h
    case 1n++x:
      Empty.absurd({b == 0n : Nat}, A.false_true(A.le_of_eq(1n+Nat.add(x, b), 0n, h)))

def zero_low(+n: Nat) -> T.Le(0n, n):
  A.zero_le(n)

def add_low(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: T.Le(a, Nat.mul(c, 39n)), +y: T.Le(b, Nat.mul(d, 39n))) -> T.Le(Nat.add(a, b), Nat.mul(Nat.add(c, d), 39n)):
  %Equal.sym(Nat, Nat.mul(Nat.add(c, d), 39n), Nat.add(Nat.mul(c, 39n), Nat.mul(d, 39n)), A.add_mul(c, d, 39n)) : T.Le(Nat.add(a, b), _)
  A.add_le_add(a, Nat.mul(c, 39n), b, Nat.mul(d, 39n), x, y)

def debt_zero(+pot: Nat, +own: Nat, +s2: Nat, +few: T.Le(own, 40n), +low: T.Le(pot, Nat.mul(own, 39n)), +u: T.Le(s2, 4n)) -> T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)):
  +m = {A.mul_le_mul_r(own, 40n, 39n, few) : T.Le(Nat.mul(own, 39n), 1560n)}
  +n = {A.mul_le_mul_l(40n, s2, 4n, u) : T.Le(Nat.mul(40n, s2), 160n)}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.K{1760n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.K{1560n}}, T.Claim{T.V{1n}, T.K{40n}}, T.Claim{T.V{3n}, T.K{160n}}], [pot, own, Nat.mul(own, 39n), Nat.mul(40n, s2)], (low, (m, (few, (n, Unit{})))), {==})

def debt_rest(+pot: Nat, +own: Nat, +adds: Nat, +s: Nat, +s2: Nat, +waits: Nat, +few: T.Le(own, 40n), x: M.Both({s == 0n : Nat}, T.Le(s2, 4n)), wa: St.OneOf(T.Le(1n, s), {waits == 0n : Nat}), low: @+z:{waits == 0n : Nat} -> T.Le(pot, Nat.mul(own, 39n))) -> T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)):
  (+e, u) = x
  match wa:
    case Inl{z}:
      Empty.absurd(T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)), A.false_true((%e : T.Le(1n, _)
        z)))
    case Inr{+z}:
      debt_zero(pot, own, s2, few, low(z), u)

def debt_new(+pot: Nat, +own: Nat, +adds: Nat, +s: Nat, +s2: Nat, +waits: Nat, +few: T.Le(own, 40n), +old: T.Le(Nat.add(Nat.add(pot, adds), Nat.mul(40n, s)), Nat.add(1760n, 0n)), lg: Lagged(s, s2), wa: St.OneOf(T.Le(1n, s), {waits == 0n : Nat}), low: @+z:{waits == 0n : Nat} -> T.Le(pot, Nat.mul(own, 39n))) ->
    T.Le(Nat.add(Nat.add(pot, own), Nat.mul(40n, s2)), Nat.add(1760n, 0n)):
  match lg wa:
    case Inl{+x} z:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{40n, T.V{3n}}}, T.K{1760n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Times{40n, T.Plus{T.K{1n}, T.V{3n}}}}, T.K{1760n}}, T.Claim{T.V{1n}, T.K{40n}}], [pot, own, adds, s2], ((%x : T.Le(Nat.add(Nat.add(pot, adds), Nat.mul(40n, _)), 1760n)
        old), (few, Unit{})), {==})
    case Inr{x} z:
      debt_rest(pot, own, adds, s, s2, waits, few, x, z, low)

def lag_low(had: Bool, odd: Bool, full: Bool) -> T.Le(lag(True{}, had, odd, full, True{}), lag(False{}, had, odd, full, False{})):
  match had odd full:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def lag_fall(room: Bool, +a: Nat, +b: Nat, +r: Nat, +l: T.Le(a, b), +h: T.Le(lag_of(room, b), r)) -> T.Le(lag_of(room, a), r):
  match room:
    case True{}:
      A.zero_le(r)
    case False{}:
      A.le_trans(a, b, r, l, h)

def none_due(b: Bool, +h: {0n == M.ones(b) : Nat}) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(A.le_of_eq(1n, 0n, Equal.sym(Nat, 0n, 1n, h))))
    case False{}:
      {==}

# A night takes one tick off the wait.
def lag_night(had: Bool, odd: Bool, full: Bool) -> T.Le(1n+lag(True{}, had, odd, full, True{}), lag(False{}, had, odd, full, False{})):
  match had odd full:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def fuel_num(+d: Nat, +x: Nat, +top: Nat, +h: T.Le(Nat.add(Nat.add(0n, d), x), top)) -> M.Both(T.Le(Nat.add(Nat.mul(3n, d), Nat.mul(2n, x)), Nat.mul(3n, top)), T.Le(Nat.add(Nat.add(d, 0n), x), top)):
  (T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Times{3n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [d, x, top], (h, (h, (h, Unit{}))), {==}),
    (%Equal.sym(Nat, Nat.add(d, 0n), d, A.add_zero(d)) : T.Le(Nat.add(_, x), top)
      h))

def len_rev(xs: +List<Nat>, +ys: +List<Nat>) -> {M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, x <> ys)), Nat.add(M.len(r), 1n+M.len(ys)), 1n+Nat.add(M.len(r), M.len(ys)), len_rev(r, x <> ys), A.add_succ(M.len(r), M.len(ys)))

def lag_wait(odd: Bool, had: Bool, full: Bool, end: Bool, +no: M.No(odd && had)) -> T.Le(lag(False{}, True{}, odd || had, full, end), lag(True{}, had, odd, full, end)):
  match odd had full end:
    case True{} True{} True{} True{}:
      Empty.absurd(T.Le(lag(False{}, True{}, True{}, True{}, True{}), lag(True{}, True{}, True{}, True{}, True{})), A.true_false(no))
    case True{} True{} True{} False{}:
      Empty.absurd(T.Le(lag(False{}, True{}, True{}, True{}, False{}), lag(True{}, True{}, True{}, True{}, False{})), A.true_false(no))
    case True{} True{} False{} True{}:
      Empty.absurd(T.Le(lag(False{}, True{}, True{}, False{}, True{}), lag(True{}, True{}, True{}, False{}, True{})), A.true_false(no))
    case True{} True{} False{} False{}:
      Empty.absurd(T.Le(lag(False{}, True{}, True{}, False{}, False{}), lag(True{}, True{}, True{}, False{}, False{})), A.true_false(no))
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
      {==}

def lag_room(b: Bool, +n: Nat, +m: Nat, +r: Nat, +le: T.Le(n, m), +h: T.Le(lag_of(b, m), r)) -> T.Le(lag_of(b, n), r):
  match b:
    case True{}:
      h
    case False{}:
      A.le_trans(n, m, r, le, h)

def lag_open(b: Bool, +n: Nat, +r: Nat, +yes: M.Yes(b)) -> T.Le(lag_of(b, n), r):
  match b:
    case True{}:
      A.zero_le(r)
    case False{}:
      Empty.absurd(T.Le(lag_of(False{}, n), r), M.clash(yes))

# With both signs up the lag was the one of a link that just sent, if the end is full.
def lag_same(full: Bool, end: Bool, +yes: M.Yes(full)) -> T.Le(lag(False{}, True{}, False{}, full, end), lag(True{}, True{}, True{}, full, end)):
  match full end:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      Empty.absurd(T.Le(lag(False{}, True{}, False{}, False{}, True{}), lag(True{}, True{}, True{}, False{}, True{})), M.clash(yes))
    case False{} False{}:
      Empty.absurd(T.Le(lag(False{}, True{}, False{}, False{}, False{}), lag(True{}, True{}, True{}, False{}, False{})), M.clash(yes))

# It counts only with power, and had an update before only then.
def counts(had: Bool, warm: Bool, +h: M.Yes(Bool.not(had) || warm)) -> {M.ones(warm && (True{} && had)) == M.ones(had) : Nat}:
  match had warm:
    case True{} True{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({M.ones(False{} && (True{} && True{})) == M.ones(True{}) : Nat}, M.clash(h))

def four_moved(+u: Nat, +a: Nat, +b: Nat, +h: Nat) -> {Nat.add(Nat.add(b, h), Nat.add(u, a)) == Nat.add(Nat.add(Nat.add(u, b), h), a) : Nat}:
  A.le_antisym(Nat.add(Nat.add(b, h), Nat.add(u, a)), Nat.add(Nat.add(Nat.add(u, b), h), a),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.V{1n}}}, [], [u, a, b, h], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}}, [], [u, a, b, h], Unit{}, {==}))

def eq_turn(i: Nat, j: Nat) -> {Nat.is_eq(i, j) == Nat.is_eq(j, i) : Bool}:
  match i j:
    case 0n 0n:
      {==}
    case 0n 1n+j:
      {==}
    case 1n+i 0n:
      {==}
    case 1n+i 1n+j:
      eq_turn(i, j)

def turn_ne(+i: Nat, +j: Nat, +ne: M.No(Nat.is_eq(i, j))) -> M.No(Nat.is_eq(j, i)):
  %eq_turn(i, j) : M.No(_)
  ne

def pred_eq(+a: Nat, +b: Nat, +e: {1n+a == 1n+b : Nat}) -> {a == b : Nat}:
  Equal.cong(Nat, Nat, z => A.pred(z), 1n+a, 1n+b, e)

def two_on(+a: Nat, +v: Nat, +u: Nat, +s: Nat, +s2: Nat, +h: T.Le(Nat.add(a, v), s2), +e: {Nat.add(s2, u) == Nat.add(s, 0n) : Nat}) -> T.Le(Nat.add(a, Nat.add(v, u)), s):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{2n}}, T.Plus{T.V{3n}, T.K{0n}}}], [a, v, u, s, s2], (h, (A.le_of_eq(Nat.add(s2, u), Nat.add(s, 0n), e), Unit{})), {==})

def gave_num(+a: Nat, +q: Nat, +b: Nat) -> {Nat.add(Nat.add(a, q), b) == Nat.add(a, Nat.add(q, b)) : Nat}:
  A.add_assoc(a, q, b)

# The credit after a stuck update.
def Cut(+h: Nat, +owed: Nat, +q: Nat) -> Data:
  Sigma<&2, &2, Nat, +g => M.Both(T.Le(g, h), M.Both(T.Le(Nat.add(g, Nat.mul(3n, owed)), Nat.mul(5n, q)), St.OneOf({g == h : Nat}, T.Le(Nat.mul(5n, q), Nat.add(g, Nat.mul(3n, owed))))))>

def cut_low(+g: Nat, +h: Nat, +u: Nat, +f: Nat, +e: {Nat.add(g, u) == f : Nat}, +o: M.Yes(Nat.is_lt(f, Nat.add(h, u)))) -> T.Le(g, h):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [g, h, u, f], (A.le_of_eq(Nat.add(g, u), f, e), (A.lt_le(f, Nat.add(h, u), o), Unit{})), {==})

def cut(b: Bool, +h: Nat, +owed: Nat, +q: Nat, +is0: {Nat.is_le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q)) == b : Bool}, +few: T.Le(Nat.mul(3n, owed), Nat.mul(5n, q))) -> Cut(h, owed, q):
  match b:
    case True{}:
      (h, (A.le_refl(h), (is0, Inl{{==}})))
    case False{}:
      +u = {Nat.mul(3n, owed) : Nat}
      +g = {Nat.sub(Nat.mul(5n, q), u) : Nat}
      +e = {Equal.trans(Nat, Nat.add(g, u), Nat.add(u, g), Nat.mul(5n, q), A.add_comm(g, u), A.add_sub_of_le(u, Nat.mul(5n, q), few)) : {Nat.add(g, u) == Nat.mul(5n, q) : Nat}}
      (g, (cut_low(g, h, u, Nat.mul(5n, q), e, A.lt_of_le_false(Nat.add(h, u), Nat.mul(5n, q), is0)), (A.le_of_eq(Nat.add(g, u), Nat.mul(5n, q), e), Inr{A.le_of_eq(Nat.mul(5n, q), Nat.add(g, u), Equal.sym(Nat, Nat.add(g, u), Nat.mul(5n, q), e))})))

def twenty(+q: Nat, +n: Nat, +n3: Nat, +a: Nat, +g: Nat, +s: Nat, +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +h: T.Le(Nat.add(a, Nat.add(Nat.add(Nat.mul(q, n), g), Nat.mul(q, n3))), s)) -> T.Le(Nat.add(a, Nat.add(Nat.mul(q, 20n), g)), s):
  %Equal.sym(Nat, Nat.mul(q, 20n), Nat.add(Nat.mul(q, 10n), Nat.mul(q, 10n)), A.mul_add(q, 10n, 10n)) : T.Le(Nat.add(a, Nat.add(_, g)), s)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{1n}}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{1n}, T.V{5n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{4n}, T.V{2n}}, T.V{5n}}}, T.V{3n}}], [a, Nat.mul(q, 10n), g, s, Nat.mul(q, n), Nat.mul(q, n3)],
    (A.mul_le_mul_l(q, 10n, n, hn), (A.mul_le_mul_l(q, 10n, n3, h3), (h, Unit{}))), {==})

def lag_gave(fr: Bool, had: Bool, odd: Bool, f: Bool) -> T.Le(lag(fr, had, odd, False{}, False{}), lag(fr, had, odd, f, True{})):
  match fr had odd f:
    case False{} False{} False{} False{}:
      {==}
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case True{} True{} False{} False{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case True{} True{} True{} True{}:
      {==}

def lag_three(b: Bool, fr: Bool, had: Bool, odd: Bool, f: Bool) -> T.Le(lag_of(b, lag(fr, had, odd, f, False{})), 3n):
  match b fr had odd f:
    case True{} fr had odd f:
      {==}
    case False{} False{} False{} False{} False{}:
      {==}
    case False{} True{} False{} False{} False{}:
      {==}
    case False{} False{} True{} False{} False{}:
      {==}
    case False{} True{} True{} False{} False{}:
      {==}
    case False{} False{} False{} True{} False{}:
      {==}
    case False{} True{} False{} True{} False{}:
      {==}
    case False{} False{} True{} True{} False{}:
      {==}
    case False{} True{} True{} True{} False{}:
      {==}
    case False{} False{} False{} False{} True{}:
      {==}
    case False{} True{} False{} False{} True{}:
      {==}
    case False{} False{} True{} False{} True{}:
      {==}
    case False{} True{} True{} False{} True{}:
      {==}
    case False{} False{} False{} True{} True{}:
      {==}
    case False{} True{} False{} True{} True{}:
      {==}
    case False{} False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} True{} True{}:
      {==}

def stuck_or(+h2: Nat, +h: Nat, +a: Nat, +b: Nat, -C: Data, ei: St.OneOf({h2 == h : Nat}, T.Le(a, b)), f: T.Le(a, b) -> C) -> St.OneOf({h2 == h : Nat}, C):
  match ei:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{f(x)}

def few_lag(+n: Nat, b: Bool, +fr: Bool, +had: Bool, +odd: Bool, +r: Nat, +is0: M.Yes(Nat.is_lt(n, 10n)), +h: T.Le(lag_of(b, lag(fr, had, odd, is_full(n), True{})), r)) -> T.Le(lag_of(b, lag(fr, had, odd, is_full(n), False{})), r):
  match b:
    case True{}:
      h
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(n, 10n), True{}, is0) : T.Le(lag(fr, had, odd, Bool.not(_), False{}), r)
      A.le_trans(lag(fr, had, odd, False{}, False{}), lag(fr, had, odd, is_full(n), True{}), r, lag_gave(fr, had, odd, is_full(n)), h)

def grew(+m: Nat, +w: Nat, +g: Nat, +h: Nat, +k: Nat, +owed: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat,
  +e: {Nat.add(b, Nat.add(Nat.mul(Nat.mul(m, w), u), g)) == Nat.add(a, Nat.add(Nat.mul(Nat.mul(m, w), v), h)) : Nat}, +mn: {v == Nat.add(k, u) : Nat}, +wn: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, Nat.mul(m, w))))) -> T.Le(Nat.add(a, owed), b):
  +q = {Nat.mul(m, w) : Nat}
  +e2 = {Equal.trans(Nat, Nat.add(b, Nat.add(Nat.mul(q, u), g)), Nat.add(a, Nat.add(Nat.mul(q, v), h)), Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), e,
    Equal.cong(Nat, Nat, y => Nat.add(a, Nat.add(y, h)), Nat.mul(q, v), Nat.add(Nat.mul(k, q), Nat.mul(q, u)),
      Equal.trans(Nat, Nat.mul(q, v), Nat.mul(q, Nat.add(k, u)), Nat.add(Nat.mul(k, q), Nat.mul(q, u)), Equal.cong(Nat, Nat, y => Nat.mul(q, y), v, Nat.add(k, u), mn),
        Equal.trans(Nat, Nat.mul(q, Nat.add(k, u)), Nat.add(Nat.mul(q, k), Nat.mul(q, u)), Nat.add(Nat.mul(k, q), Nat.mul(q, u)), A.mul_add(q, k, u), Equal.cong(Nat, Nat, y => Nat.add(y, Nat.mul(q, u)), Nat.mul(q, k), Nat.mul(k, q), A.mul_comm(q, k))))))
    : {Nat.add(b, Nat.add(Nat.mul(q, u), g)) == Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)) : Nat}}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{6n}, T.V{5n}}, T.V{4n}}}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{3n}}}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{6n}}}], [a, owed, b, g, h, Nat.mul(q, u), Nat.mul(k, q)],
    (A.le_of_eq(Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), Nat.add(b, Nat.add(Nat.mul(q, u), g)), Equal.sym(Nat, Nat.add(b, Nat.add(Nat.mul(q, u), g)), Nat.add(a, Nat.add(Nat.add(Nat.mul(k, q), Nat.mul(q, u)), h)), e2)), (wn, Unit{})), {==})

def lag_any(b: Bool, had: Bool, odd: Bool, f: Bool) -> T.Le(lag_of(b, lag(True{}, had, odd, f, True{})), 3n):
  match b had odd f:
    case True{} had odd f:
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
      {==}

# r2: how many ticks the end may still wait.
def Pick(+h: Nat, +owed: Nat, +q: Nat, +k: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool) -> Data:
  Sigma<&2, &2, Nat, +r2 => M.Both(T.Le(Nat.add(h, Nat.mul(r2, owed)), Nat.mul(5n, q)), T.Le(lag_of(Nat.is_lt(Nat.add(k, n), 10n), lag(True{}, had, odd, f, True{})), r2))>

# An item went in, or less than an item is owed: three ticks are free.
def pick_three(+owed: Nat, +q: Nat, +h: Nat, +k: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +le: T.Le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q))) -> Pick(h, owed, q, k, n, had, odd, f):
  (3n, (le, lag_any(Nat.is_lt(Nat.add(k, n), 10n), had, odd, f)))

def went_in(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +kq: Nat, +r: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), up: Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, Nat.add(q, kq)), Nat.add(g, owed))>) -> T.Le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q)):
  match up:
    case Inl{+z}:
      %Equal.sym(Nat, h, 0n, z) : T.Le(Nat.add(_, Nat.mul(3n, owed)), Nat.mul(5n, q))
      T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{1n}}], [owed, q], (four, Unit{}), {==})
    case Inr{+u}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{5n, T.V{2n}}},
        [T.Claim{T.Times{4n, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.Times{5n, T.V{2n}}}], [h, owed, q, kq, g, Nat.mul(r, owed)],
        (four, (u, (low, Unit{}))), {==})

def less_one(+owed: Nat, +q: Nat, +h: Nat, +four: T.Le(Nat.mul(4n, owed), q), +l: T.Le(1n+h, q)) -> T.Le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Times{4n, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [h, owed, q], (four, (l, Unit{})), {==})

# It is full: the end has a tick more than it needs, and this is that tick.
def pick_full(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, r: Nat, +no: M.No(Nat.is_lt(n, 10n)), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(1n+lag(True{}, had, odd, f, True{}), r), +up: T.Le(h, Nat.add(g, owed))) -> Pick(h, owed, q, 0n, n, had, odd, f):
  match r:
    case 0n:
      Empty.absurd(Pick(h, owed, q, 0n, n, had, odd, f), A.false_true(st))
    case 1n++s:
      (s, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Times{5n, T.V{2n}}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}], [h, Nat.mul(s, owed), q, g, owed], (low, (up, Unit{})), {==}),
        (%Equal.sym(Bool, Nat.is_lt(n, 10n), False{}, no) : T.Le(lag_of(_, lag(True{}, had, odd, f, True{})), s)
          st)))

def open_tie(+n: Nat, +x: Nat, +r: Nat, +no: M.No(Nat.is_lt(n, 10n)), +h: T.Le(lag_of(Nat.is_lt(n, 10n), x), r)) -> T.Le(x, r):
  (%no : T.Le(lag_of(_, x), r)
    h)

def zero_up(+g: Nat, +owed: Nat, +h: Nat, up: Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, 0n), Nat.add(g, owed))>) -> T.Le(h, Nat.add(g, owed)):
  match up:
    case Inl{+z}:
      %Equal.sym(Nat, h, 0n, z) : T.Le(_, Nat.add(g, owed))
      A.zero_le(Nat.add(g, owed))
    case Inr{+u}:
      %A.add_zero(h) : T.Le(_, Nat.add(g, owed))
      u

def pick_shut(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +r: Nat, k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(lag_of(Nat.is_lt(n, 10n), 1n+lag(True{}, had, odd, f, True{})), r), +up: Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))>, end: St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k))) -> Pick(h, owed, q, k, n, had, odd, f):
  match k end:
    case 1n++i e:
      pick_three(owed, q, h, 1n+i, n, had, odd, f, went_in(g, owed, q, h, Nat.mul(i, q), r, four, low, up))
    case 0n Inl{+no}:
      pick_full(g, owed, q, h, n, had, odd, f, r, no, low, open_tie(n, 1n+lag(True{}, had, odd, f, True{}), r, no, st), zero_up(g, owed, h, up))
    case 0n Inr{+one}:
      Empty.absurd(Pick(h, owed, q, 0n, n, had, odd, f), A.false_true(one))

# The credit never passes five items.
def over_go(+g: Nat, +owed: Nat, +q: Nat, +n: Nat, r: Nat, +x: Nat, k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(lag_of(Nat.is_lt(n, 10n), 1n+x), r), +ov: T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)), end: St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k))) -> Empty:
  match r k end:
    case r 1n++i e:
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Times{5n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{1n}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.Plus{T.V{2n}, T.V{0n}}}], [owed, q, g, Nat.mul(r, owed), Nat.mul(i, q)], (four, (low, (ov, Unit{}))), {==}))
    case 0n 0n Inl{+no}:
      A.false_true(open_tie(n, 1n+x, 0n, no, st))
    case 1n++s 0n Inl{+no}:
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}, T.Times{5n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{1n}}, T.K{0n}}}, T.Plus{T.V{2n}, T.V{0n}}}], [owed, q, g, Nat.mul(s, owed)], (low, (ov, Unit{})), {==}))
    case 0n 0n Inr{+one}:
      A.false_true(one)
    case 1n++s 0n Inr{+one}:
      A.false_true(one)

def up_data(+h: Nat, +a: Nat, +b: Nat, u: {h == 0n : Nat} | T.Le(a, b)) -> Either<&2, &2, {h == 0n : Nat}, T.Le(a, b)>:
  match u:
    case Inl{+x}:
      Inl{x}
    case Inr{+x}:
      Inr{x}

def pick_end(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +r: Nat, +k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(lag_of(Nat.is_lt(n, 10n), 1n+lag(True{}, had, odd, f, True{})), r), +up: Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))>, end: T.Le(1n+h, q) | St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k))) -> Pick(h, owed, q, k, n, had, odd, f):
  match end:
    case Inl{+l}:
      pick_three(owed, q, h, k, n, had, odd, f, less_one(owed, q, h, four, l))
    case Inr{s}:
      pick_shut(g, owed, q, h, n, had, odd, f, r, k, four, low, st, up, s)

def pick_is(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +r: Nat, +k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(lag_of(Nat.is_lt(n, 10n), 1n+lag(True{}, had, odd, f, True{})), r), a: Arr.Arrival(g, owed, q, k, h, St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k)))) -> M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))), Pick(h, owed, q, k, n, had, odd, f)):
  (most, x) = a
  match x:
    case Inl{y}:
      (+in, y1) = y
      (up, end) = y1
      (in, pick_end(g, owed, q, h, n, had, odd, f, r, k, four, low, st, up_data(h, Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed), up), end))
    case Inr{y}:
      (e, y1) = y
      (ov, s) = y1
      Empty.absurd(M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))), Pick(h, owed, q, k, n, had, odd, f)), over_go(g, owed, q, n, r, lag(True{}, had, odd, f, True{}), k, four, low, st, ov, s))

def three_steps(+s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +t0: Nat, +tg: Nat, +th: Nat, +l0: Nat, +l1: Nat, +q: Nat, +n2: Nat, +n: Nat, +k: Nat, +g: Nat, +h: Nat, +owed: Nat,
  +e1: {Nat.add(s1, tg) == Nat.add(s0, t0) : Nat}, +e2: {Nat.add(s2, l0) == Nat.add(s1, l1) : Nat}, +e3: {Nat.add(s3, t0) == Nat.add(s2, th) : Nat},
  +vg: {tg == Nat.add(Nat.mul(q, n2), g) : Nat}, +vh: {th == Nat.add(Nat.mul(q, n2), h) : Nat}, +v0: {l0 == Nat.mul(q, n) : Nat}, +v1: {l1 == Nat.mul(q, Nat.add(k, n)) : Nat}, +in: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q)))) -> T.Le(Nat.add(s0, owed), s3):
  +mv = {Equal.trans(Nat, Nat.mul(q, Nat.add(k, n)), Nat.add(Nat.mul(q, k), Nat.mul(q, n)), Nat.add(Nat.mul(k, q), Nat.mul(q, n)), A.mul_add(q, k, n), Equal.cong(Nat, Nat, y => Nat.add(y, Nat.mul(q, n)), Nat.mul(q, k), Nat.mul(k, q), A.mul_comm(q, k))) : {Nat.mul(q, Nat.add(k, n)) == Nat.add(Nat.mul(k, q), Nat.mul(q, n)) : Nat}}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}},
    [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{4n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{8n}}}, T.Claim{T.Plus{T.V{7n}, T.V{9n}}, T.Plus{T.V{2n}, T.V{3n}}},
     T.Claim{T.V{5n}, T.Plus{T.V{10n}, T.V{11n}}}, T.Claim{T.Plus{T.V{10n}, T.V{12n}}, T.V{9n}}, T.Claim{T.V{8n}, T.V{13n}}, T.Claim{T.Plus{T.V{14n}, T.V{13n}}, T.V{6n}}, T.Claim{T.Plus{T.V{11n}, T.V{1n}}, T.Plus{T.V{12n}, T.V{14n}}}],
    [s0, owed, s3, t0, s1, tg, l1, s2, l0, th, Nat.mul(q, n2), g, h, Nat.mul(q, n), Nat.mul(k, q)],
    (A.le_of_eq(Nat.add(s0, t0), Nat.add(s1, tg), Equal.sym(Nat, Nat.add(s1, tg), Nat.add(s0, t0), e1)), (A.le_of_eq(Nat.add(s1, l1), Nat.add(s2, l0), Equal.sym(Nat, Nat.add(s2, l0), Nat.add(s1, l1), e2)), (A.le_of_eq(Nat.add(s2, th), Nat.add(s3, t0), Equal.sym(Nat, Nat.add(s3, t0), Nat.add(s2, th), e3)),
      (A.le_of_eq(tg, Nat.add(Nat.mul(q, n2), g), vg), (A.le_of_eq(Nat.add(Nat.mul(q, n2), h), th, Equal.sym(Nat, th, Nat.add(Nat.mul(q, n2), h), vh)), (A.le_of_eq(l0, Nat.mul(q, n), v0), (A.le_of_eq(Nat.add(Nat.mul(k, q), Nat.mul(q, n)), l1, Equal.sym(Nat, l1, Nat.add(Nat.mul(k, q), Nat.mul(q, n)), Equal.trans(Nat, l1, Nat.mul(q, Nat.add(k, n)), Nat.add(Nat.mul(k, q), Nat.mul(q, n)), v1, mv))), (in, Unit{})))))))), {==})

def shut_type(+rest: Nat, -Sh: Data, s: St.OneOf(T.Le(1n+rest, 1n), Sh)) -> T.Le(1n+rest, 1n) | Sh:
  match s:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{x}

def three_owed(+owed: Nat, +q: Nat, +four: T.Le(Nat.mul(4n, owed), q)) -> T.Le(Nat.add(0n, Nat.mul(3n, owed)), Nat.mul(5n, q)):
  T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{1n}}], [owed, q], (four, Unit{}), {==})
