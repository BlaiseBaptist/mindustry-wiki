import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Machine.bend as M
import ./Timing.bend as T

# The credit of one item's line, for any print: while the head can be stuck for
# r more updates, the credit leaves room for what r ticks ask. q: what an item
# is worth, owed: what a tick asks, z: an item with z or fewer updates to go
# leaves room behind it.

# How long the head may still refuse.
def wait(+r: Nat, +z: Nat) -> Nat:
  Nat.sub(r, z)

# In between: k items went in during this tick.
def Calm(+g: Nat, +owed: Nat, +q: Nat, +z: Nat, +k: Nat, +r: Nat) -> Data:
  T.Le(Nat.add(g, Nat.mul(wait(r, z), owed)), Nat.add(Nat.mul(5n, q), Nat.mul(k, q)))

# ---- Subtraction ----

def sub_le(z: Nat, +a: Nat) -> T.Le(Nat.sub(a, z), a):
  match z a:
    case 0n 0n:
      {==}
    case 0n 1n++x:
      A.le_refl(1n+x)
    case 1n+w 0n:
      {==}
    case 1n++w 1n++x:
      A.le_trans(Nat.sub(x, w), x, 1n+x, sub_le(w, x), A.le_succ(x))

# a <= b + c gives a - z <= (b - z) + c
def sub_over(z: Nat, +a: Nat, +b: Nat, +c: Nat, +h: T.Le(a, Nat.add(b, c))) -> T.Le(Nat.sub(a, z), Nat.add(Nat.sub(b, z), c)):
  match z a b:
    case 0n 0n +y:
      A.zero_le(Nat.add(Nat.sub(y, 0n), c))
    case 0n 1n++x 0n:
      h
    case 0n 1n++x 1n++y:
      h
    case 1n++w 0n +y:
      A.zero_le(Nat.add(Nat.sub(y, 1n+w), c))
    case 1n++w 1n++x 0n:
      A.le_trans(Nat.sub(x, w), x, c, sub_le(w, x), A.le_trans(x, 1n+x, c, A.le_succ(x), h))
    case 1n++w 1n++x 1n++y:
      sub_over(w, x, y, c, h)

def sub_mono(+z: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(Nat.sub(a, z), Nat.sub(b, z)):
  %A.add_zero(Nat.sub(b, z)) : T.Le(Nat.sub(a, z), _)
  sub_over(z, a, b, 0n, A.le_trans(a, b, Nat.add(b, 0n), h, A.le_add_r(b, 0n)))

# One update less, if the item is behind the open part.
def sub_pred(z: Nat, +a: Nat, +h: T.Le(1n+z, a)) -> T.Le(1n+Nat.sub(A.pred(a), z), Nat.sub(a, z)):
  match z a:
    case +w 0n:
      Empty.absurd(T.Le(1n+Nat.sub(0n, w), Nat.sub(0n, w)), A.false_true(h))
    case 0n 1n++x:
      A.add_le_add_l(1n, Nat.sub(x, 0n), x, sub_le(0n, x))
    case 1n++w 1n+0n:
      Empty.absurd(T.Le(1n+Nat.sub(0n, 1n+w), Nat.sub(0n, w)), A.false_true(h))
    case 1n++w 1n+1n++y:
      sub_pred(w, 1n+y, h)

def sub_none(z: Nat, +a: Nat, +h: T.Le(a, z)) -> {Nat.sub(a, z) == 0n : Nat}:
  match z a:
    case +w 0n:
      {==}
    case 0n 1n++x:
      Empty.absurd({1n+x == 0n : Nat}, A.false_true(h))
    case 1n++w 1n++x:
      sub_none(w, x, h)

# ---- What a tick asks ----

def left_comm(+x: Nat, +m: Nat, +k: Nat) -> {Nat.mul(x, Nat.mul(m, k)) == Nat.mul(m, Nat.mul(x, k)) : Nat}:
  %A.mul_assoc(x, m, k) : {_ == Nat.mul(m, Nat.mul(x, k)) : Nat}
  %A.mul_assoc(m, x, k) : {Nat.mul(Nat.mul(x, m), k) == _ : Nat}
  Equal.cong(Nat, Nat, a => Nat.mul(a, k), Nat.mul(x, m), Nat.mul(m, x), A.mul_comm(x, m))

# x ticks ask no more than y items of w steps each, at any rate the k smelters can take.
def asked(+x: Nat, +y: Nat, +w: Nat, +k: Nat, +m: Nat, +owed: Nat, +few: T.Le(Nat.mul(x, k), Nat.mul(y, w)), +rate: T.Le(owed, Nat.mul(m, k))) ->
    T.Le(Nat.mul(x, owed), Nat.mul(y, Nat.mul(m, w))):
  A.le_trans(Nat.mul(x, owed), Nat.mul(x, Nat.mul(m, k)), Nat.mul(y, Nat.mul(m, w)), A.mul_le_mul_l(x, owed, Nat.mul(m, k), rate),
    (%Equal.sym(Nat, Nat.mul(x, Nat.mul(m, k)), Nat.mul(m, Nat.mul(x, k)), left_comm(x, m, k)) : T.Le(_, Nat.mul(y, Nat.mul(m, w)))
     %Equal.sym(Nat, Nat.mul(y, Nat.mul(m, w)), Nat.mul(m, Nat.mul(y, w)), left_comm(y, m, w)) : T.Le(Nat.mul(m, Nat.mul(x, k)), _)
     A.mul_le_mul_l(m, Nat.mul(x, k), Nat.mul(y, w), few)))

def times_le(+a: Nat, +b: Nat, +c: Nat, +owed: Nat, +h: T.Le(a, Nat.add(b, c))) -> T.Le(Nat.mul(a, owed), Nat.add(Nat.mul(b, owed), Nat.mul(c, owed))):
  %A.add_mul(b, c, owed) : T.Le(Nat.mul(a, owed), _)
  A.mul_le_mul_r(a, Nat.add(b, c), owed, h)

# ---- An item goes in ----

law calm_in:
  for +g: Nat
  for +owed: Nat
  for +q: Nat
  for +z: Nat
  for +k: Nat
  for +c: Nat
  for +j: Nat
  for +r: Nat
  for +s: Nat
  for +most: T.Le(g, Nat.mul(5n, q))
  for +gap: T.Le(Nat.mul(c, owed), q)
  for +way: T.Le(Nat.mul(wait(1n+j, z), owed), q)
  for +calm: Calm(g, owed, q, z, k, r)
  for grown: En.Grown(c, j, r, s)
  Calm(g, owed, q, z, 1n+k, s)

def calm_in(g, owed, q, z, k, c, j, r, s, most, gap, way, calm, grown):
  match grown:
    case Inl{+h}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{5n, T.V{2n}}, T.Plus{T.V{2n}, T.V{3n}}}},
        [T.Claim{T.V{0n}, T.Times{5n, T.V{2n}}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{4n}}],
        [g, Nat.mul(wait(s, z), owed), q, Nat.mul(k, q), Nat.mul(wait(1n+j, z), owed)],
        (most, (way, (A.mul_le_mul_r(wait(s, z), wait(1n+j, z), owed, sub_mono(z, s, 1n+j, h)), Unit{}))), {==})
    case Inr{+h}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{5n, T.V{2n}}, T.Plus{T.V{2n}, T.V{3n}}}},
        [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.Times{5n, T.V{2n}}, T.V{3n}}}, T.Claim{T.V{5n}, T.V{2n}}, T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{5n}}}],
        [g, Nat.mul(wait(s, z), owed), q, Nat.mul(k, q), Nat.mul(wait(r, z), owed), Nat.mul(c, owed)],
        (calm, (gap, (times_le(wait(s, z), wait(r, z), c, owed, sub_over(z, s, r, c, h)), Unit{}))), {==})

# ---- The feed is done and the head has had its turn ----

def on_sum(+g: Nat, +owed: Nat, +q: Nat, +kq: Nat, +h: Nat, +x: Nat, +y: Nat, +all: T.Le(Nat.add(owed, y), x), +far: T.Le(x, Nat.mul(4n, q)),
  +calm: T.Le(Nat.add(g, x), Nat.add(Nat.mul(5n, q), kq)), zero: {h == 0n : Nat} | T.Le(Nat.add(h, kq), Nat.add(g, owed))) ->
    T.Le(Nat.add(h, y), Nat.add(Nat.mul(5n, q), 0n)):
  match zero:
    case Inl{e}:
      %Equal.sym(Nat, h, 0n, e) : T.Le(Nat.add(_, y), Nat.add(Nat.mul(5n, q), 0n))
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{5n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{4n, T.V{1n}}}],
        [y, q, owed, x], (all, (far, Unit{})), {==})
    case Inr{+u}:
      T.lin(T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.K{0n}}},
        [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{2n}}}, T.Claim{T.Plus{T.V{6n}, T.V{3n}}, T.Plus{T.Times{5n, T.V{1n}}, T.V{5n}}}],
        [y, q, owed, x, h, kq, g], (all, (u, (calm, Unit{}))), {==})

def calm_on(+g: Nat, +owed: Nat, +q: Nat, +z: Nat, +k: Nat, +h: Nat, +r: Nat, +s: Nat, +far: T.Le(Nat.mul(wait(r, z), owed), Nat.mul(4n, q)),
  +calm: Calm(g, owed, q, z, k, r), +less: T.Le(s, A.pred(r)),
  zero: {h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed)), +late: T.Le(1n+z, r)) -> Calm(h, owed, q, z, 0n, s):
  +one = {A.le_trans(1n+wait(s, z), 1n+wait(A.pred(r), z), wait(r, z), A.add_le_add_l(1n, wait(s, z), wait(A.pred(r), z), sub_mono(z, s, A.pred(r), less)), sub_pred(z, r, late)) : T.Le(1n+wait(s, z), wait(r, z))}
  on_sum(g, owed, q, Nat.mul(k, q), h, Nat.mul(wait(r, z), owed), Nat.mul(wait(s, z), owed),
    A.mul_le_mul_r(1n+wait(s, z), wait(r, z), owed, one), far, calm, zero)

# No item is that far back: nothing to wait for.
def calm_low(+h: Nat, +owed: Nat, +q: Nat, +z: Nat, +s: Nat, +most: T.Le(h, Nat.mul(5n, q)), +le: T.Le(s, z)) -> Calm(h, owed, q, z, 0n, s):
  %Equal.sym(Nat, wait(s, z), 0n, sub_none(z, s, le)) : T.Le(Nat.add(h, Nat.mul(_, owed)), Nat.add(Nat.mul(5n, q), 0n))
  %Equal.sym(Nat, Nat.add(h, 0n), h, A.add_zero(h)) : T.Le(_, Nat.add(Nat.mul(5n, q), 0n))
  A.le_trans(h, Nat.mul(5n, q), Nat.add(Nat.mul(5n, q), 0n), most, A.le_add_r(Nat.mul(5n, q), 0n))

def pred_le(r: Nat) -> T.Le(A.pred(r), r):
  match r:
    case 0n:
      {==}
    case 1n++x:
      A.le_succ(x)

def pred_low(+z: Nat, +r: Nat, +s: Nat, +less: T.Le(s, A.pred(r)), +le: T.Le(r, z)) -> T.Le(s, z):
  A.le_trans(s, A.pred(r), z, less, A.le_trans(A.pred(r), r, z, pred_le(r), le))

def calm_turn(late: Bool, +g: Nat, +owed: Nat, +q: Nat, +z: Nat, +k: Nat, +h: Nat, +r: Nat, +s: Nat, +far: T.Le(Nat.mul(wait(r, z), owed), Nat.mul(4n, q)),
  +calm: Calm(g, owed, q, z, k, r), +less: T.Le(s, A.pred(r)), +most: T.Le(h, Nat.mul(5n, q)),
  zero: {h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed)), +is0: {Nat.is_le(1n+z, r) == late : Bool}) -> Calm(h, owed, q, z, 0n, s):
  match late:
    case True{}:
      calm_on(g, owed, q, z, k, h, r, s, far, calm, less, zero, is0)
    case False{}:
      calm_low(h, owed, q, z, s, most, pred_low(z, r, s, less, A.succ_le_of_lt(r, 1n+z, A.lt_of_le_false(1n+z, r, is0))))

# The five items waiting are full only if the head refuses, and then the credit was not calm.
def no_loss(+g: Nat, +owed: Nat, +q: Nat, +z: Nat, +k: Nat, +r: Nat, +calm: Calm(g, owed, q, z, k, r),
  +over: T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)), +shut: T.Le(1n+z, r)) -> Empty:
  +one = {A.le_trans(1n, 1n+wait(A.pred(r), z), wait(r, z), A.le_add_r(1n, wait(A.pred(r), z)), sub_pred(z, r, shut)) : T.Le(1n, wait(r, z))}
  +all = {A.mul_le_mul_r(1n, wait(r, z), owed, one) : T.Le(Nat.add(owed, 0n), Nat.mul(wait(r, z), owed))}
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{0n}, T.V{1n}}},
      T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Times{5n, T.V{3n}}, T.V{4n}}}],
    [g, owed, Nat.mul(wait(r, z), owed), q, Nat.mul(k, q)], (all, (over, (calm, Unit{}))), {==}))

def lost(+g: Nat, +owed: Nat, +q: Nat, +z: Nat, +k: Nat, +r: Nat, +calm: Calm(g, owed, q, z, k, r),
  both: T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)) & T.Le(1n+z, r)) -> Empty:
  (over, shut) = both
  no_loss(g, owed, q, z, k, r, calm, over, shut)

# h is all that was left: nothing is lost while the credit is calm.
def Went(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat) -> Data:
  M.Both(T.Le(h, Nat.mul(5n, q)), M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))),
    Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))>))

law line_went:
  for +g: Nat
  for +owed: Nat
  for +q: Nat
  for +z: Nat
  for +k: Nat
  for +h: Nat
  for +r: Nat
  for +calm: Calm(g, owed, q, z, k, r)
  for came: Arr.Arrival(g, owed, q, k, h, T.Le(1n+z, r))
  Went(g, owed, q, k, h)

def line_went(g, owed, q, z, k, h, r, calm, came):
  (+most, x) = came
  match x:
    case Inl{y}:
      (+in, y1) = y
      (zero, end) = y1
      match zero:
        case Inl{+e}:
          (most, (in, Inl{e}))
        case Inr{+u}:
          (most, (in, Inr{u}))
    case Inr{y}:
      (e, y1) = y
      Empty.absurd(Went(g, owed, q, k, h), lost(g, owed, q, z, k, r, calm, y1))

# The head's update let its last item go on.
law line_turn:
  for +g: Nat
  for +owed: Nat
  for +q: Nat
  for +z: Nat
  for +k: Nat
  for +h: Nat
  for +r: Nat
  for +s: Nat
  for +far: T.Le(Nat.mul(wait(r, z), owed), Nat.mul(4n, q))
  for +calm: Calm(g, owed, q, z, k, r)
  for +less: T.Le(s, A.pred(r))
  for went: Went(g, owed, q, k, h)
  Calm(h, owed, q, z, 0n, s)

def line_turn(g, owed, q, z, k, h, r, s, far, calm, less, went):
  (+most, (+in, zero)) = went
  match zero:
    case Inl{e}:
      calm_turn(Nat.is_le(1n+z, r), g, owed, q, z, k, h, r, s, far, calm, less, most, Inl{e}, {==})
    case Inr{u}:
      calm_turn(Nat.is_le(1n+z, r), g, owed, q, z, k, h, r, s, far, calm, less, most, Inr{u}, {==})

# ---- The head is stuck ----

# The credit is cut to what the wait allows. Nothing is lost by it, or five
# items less the wait remain.
def Cut(+h: Nat, +owed: Nat, +q: Nat, +z: Nat, +s: Nat, +n: Nat) -> Data:
  M.Both(T.Le(n, h), M.Both(Calm(n, owed, q, z, 0n, s), Either<&2, &2, {n == h : Nat}, T.Le(Nat.mul(5n, q), Nat.add(n, Nat.mul(wait(s, z), owed)))>))

def cut_go(fits: Bool, +h: Nat, +a: Nat, +w: Nat, +all: T.Le(w, a), +is0: {Nat.is_le(Nat.add(h, w), a) == fits : Bool}) ->
    Sigma<&2, &2, Nat, +n => M.Both(T.Le(n, h), M.Both(T.Le(Nat.add(n, w), Nat.add(a, 0n)), Either<&2, &2, {n == h : Nat}, T.Le(a, Nat.add(n, w))>))>:
  match fits:
    case True{}:
      (h, (A.le_refl(h), (A.le_trans(Nat.add(h, w), a, Nat.add(a, 0n), is0, A.le_add_r(a, 0n)), Inl{{==}})))
    case False{}:
      +n = {Nat.sub(a, w) : Nat}
      +e = {A.add_sub_of_le(w, a, all) : {Nat.add(w, n) == a : Nat}}
      +up = {A.le_of_eq(Nat.add(w, n), a, e) : T.Le(Nat.add(w, n), a)}
      +dn = {A.le_of_eq(a, Nat.add(w, n), Equal.sym(Nat, Nat.add(w, n), a, e)) : T.Le(a, Nat.add(w, n))}
      +big = {A.lt_le(a, Nat.add(h, w), A.lt_of_le_false(Nat.add(h, w), a, is0)) : T.Le(a, Nat.add(h, w))}
      (n, (T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [n, h, w, a], (up, (big, Unit{})), {==}),
        (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}], [n, w, a], (up, Unit{}), {==}),
          Inr{T.lin(T.Claim{T.V{2n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{0n}}}], [n, w, a], (dn, Unit{}), {==})})))

law line_cut:
  for +h: Nat
  for +owed: Nat
  for +q: Nat
  for +z: Nat
  for +s: Nat
  for +all: T.Le(Nat.mul(wait(s, z), owed), Nat.mul(5n, q))
  Sigma<&2, &2, Nat, +n => Cut(h, owed, q, z, s, n)>

def line_cut(h, owed, q, z, s, all):
  cut_go(Nat.is_le(Nat.add(h, Nat.mul(wait(s, z), owed)), Nat.mul(5n, q)), h, Nat.mul(5n, q), Nat.mul(wait(s, z), owed), all, {==})
