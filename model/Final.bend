import Base
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorTight.bend as Ft
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Place.bend as Pl
import ./PortFacts.bend as Pf
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Yield.bend as Y

# The best print and copy count for a silicon request, for all blocks.
#
# The score of n copies of a print of a tiles is a * n * 1.2^(n-1), lowest
# wins, ties go to fewer copies, then to lower total cost. Objective.no_worse is
# that order, exactly, with powers of 5 and 6; Objective.total and
# Objective.trans prove it total and transitive.
#
# The main theorem is `best`: for every request, against every design that meets
# Law.works, from one argument, that the prints of the table work. `answer` is
# its general form:
#   Works   the rule a print has to meet, at least as strict as Law.works
#   Size    a copy whose share of q needs j smelters covers at least limit(j) tiles
#   Serves  each print of the table serves q in the number of copies it is used in
# limit is any function with its least value at 1. Yield.bend proves that prints that serve
# q hold enough powered smelters and need no more than its coal and sand, and
# PortFacts.bend proves Size for the limits `tight` and `counted`.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Exact comparison
# ----------------
#
# Scores hold powers of 5 and 6. A Nat of the compiled program stops at 2^48 and
# the kernel counts in unary, so the comparison works on decimal digits.

# d + 10 rest. The last digit may be any number.
type Big is Data:
  Top{n: Nat}
  Dig{d: Nat, rest: Big}

def value(x: Big) -> Nat:
  match x:
    case Top{n}:
      n
    case Dig{d, r}:
      Nat.add(d, Nat.mul(10n, value(r)))

def Tidy(x: Big) -> Type:
  match x:
    case Top{n}:
      Unit
    case Dig{d, r}:
      Yes(Nat.is_lt(d, 10n)) & Tidy(r)

# k x + c
def times(x: Big, +k: Nat, +c: Nat) -> Big:
  match x:
    case Top{n}:
      +s = Nat.add(Nat.mul(k, n), c)
      Dig{Nat.mod(s, 10n), Top{Nat.div(s, 10n)}}
    case Dig{d, r}:
      +s = Nat.add(Nat.mul(k, d), c)
      Dig{Nat.mod(s, 10n), times(r, k, Nat.div(s, 10n))}

# x k^t
def raise(t: Nat, +k: Nat, x: Big) -> Big:
  match t:
    case 0n:
      x
    case 1n+p:
      raise(p, k, times(x, k, 0n))

# Objective.weight, in digits.
def weigh(+a: Nat, +n: Nat, +m: Nat) -> Big:
  raise(A.pred(m), 5n, raise(A.pred(n), 6n, Top{Nat.mul(a, n)}))

def finer(c: Cmp, +d: Nat, +e: Nat) -> Cmp:
  match c:
    case LT{}:
      LT{}
    case EQ{}:
      Nat.cmp(d, e)
    case GT{}:
      GT{}

def order(x: Big, y: Big) -> Cmp:
  match x y:
    case Top{n} Top{m}:
      Nat.cmp(n, m)
    case Dig{+d, r} Dig{+e, s}:
      finer(order(r, s), d, e)
    case Top{n} Dig{d, r}:
      Nat.cmp(n, value(Dig{d, r}))
    case Dig{d, r} Top{m}:
      Nat.cmp(value(Dig{d, r}), m)

# Its proof
# ---------

def split_go(+s: Nat, dm: A.DivMod(s, 10n)) -> {Nat.add(Nat.mod(s, 10n), Nat.mul(10n, Nat.div(s, 10n))) == s : Nat}:
  (e, lt) = dm
  Equal.sym(Nat, s, Nat.add(Nat.mod(s, 10n), Nat.mul(10n, Nat.div(s, 10n))),
    %A.mul_comm(Nat.div(s, 10n), 10n) : {s == Nat.add(Nat.mod(s, 10n), _) : Nat}
    %A.add_comm(Nat.mul(Nat.div(s, 10n), 10n), Nat.mod(s, 10n)) : {s == _ : Nat}
    e)

def split_ten(+s: Nat) -> {Nat.add(Nat.mod(s, 10n), Nat.mul(10n, Nat.div(s, 10n))) == s : Nat}:
  split_go(s, A.div_mod(s, 10n, {==}))

def small_go(-s: Nat, dm: A.DivMod(s, 10n)) -> Yes(Nat.is_lt(Nat.mod(s, 10n), 10n)):
  (e, lt) = dm
  lt

def small_mod(+s: Nat) -> Yes(Nat.is_lt(Nat.mod(s, 10n), 10n)):
  small_go(s, A.div_mod(s, 10n, {==}))

def tidy_times(x: Big, +k: Nat, +c: Nat) -> Tidy(times(x, k, c)):
  match x:
    case Top{+n}:
      (small_mod(Nat.add(Nat.mul(k, n), c)), Unit{})
    case Dig{+d, r}:
      (small_mod(Nat.add(Nat.mul(k, d), c)), tidy_times(r, k, Nat.div(Nat.add(Nat.mul(k, d), c), 10n)))

def tidy_raise(t: Nat, +k: Nat, +x: Big, ok: Tidy(x)) -> Tidy(raise(t, k, x)):
  match t:
    case 0n:
      ok
    case 1n+p:
      tidy_raise(p, k, times(x, k, 0n), tidy_times(x, k, 0n))

# m + 10 (k v + q) = (m + 10 q) + 10 (k v)
def carry(+m: Nat, +z: Nat, +q: Nat) ->
    {Nat.add(m, Nat.mul(10n, Nat.add(z, q))) == Nat.add(Nat.add(m, Nat.mul(10n, q)), Nat.mul(10n, z)) : Nat}:
  %Equal.sym(Nat, Nat.mul(10n, Nat.add(z, q)), Nat.add(Nat.mul(10n, z), Nat.mul(10n, q)), A.mul_add(10n, z, q)) :
    {Nat.add(m, _) == Nat.add(Nat.add(m, Nat.mul(10n, q)), Nat.mul(10n, z)) : Nat}
  %A.add_comm(Nat.mul(10n, q), Nat.mul(10n, z)) :
    {Nat.add(m, _) == Nat.add(Nat.add(m, Nat.mul(10n, q)), Nat.mul(10n, z)) : Nat}
  Equal.sym(Nat, Nat.add(Nat.add(m, Nat.mul(10n, q)), Nat.mul(10n, z)), Nat.add(m, Nat.add(Nat.mul(10n, q), Nat.mul(10n, z))),
    A.add_assoc(m, Nat.mul(10n, q), Nat.mul(10n, z)))

# (k d + c) + 10 (k v) = k (d + 10 v) + c
def gather(+k: Nat, +d: Nat, +c: Nat, +v: Nat) ->
    {Nat.add(Nat.add(Nat.mul(k, d), c), Nat.mul(10n, Nat.mul(k, v))) ==
      Nat.add(Nat.mul(k, Nat.add(d, Nat.mul(10n, v))), c) : Nat}:
  %Equal.sym(Nat, Nat.mul(k, Nat.add(d, Nat.mul(10n, v))), Nat.add(Nat.mul(k, d), Nat.mul(k, Nat.mul(10n, v))),
      A.mul_add(k, d, Nat.mul(10n, v))) :
    {Nat.add(Nat.add(Nat.mul(k, d), c), Nat.mul(10n, Nat.mul(k, v))) == Nat.add(_, c) : Nat}
  %R.mul_left(10n, k, v) :
    {Nat.add(Nat.add(Nat.mul(k, d), c), Nat.mul(10n, Nat.mul(k, v))) == Nat.add(Nat.add(Nat.mul(k, d), _), c) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(k, d), c), Nat.mul(10n, Nat.mul(k, v))),
      Nat.add(Nat.mul(k, d), Nat.add(c, Nat.mul(10n, Nat.mul(k, v)))), A.add_assoc(Nat.mul(k, d), c, Nat.mul(10n, Nat.mul(k, v)))) :
    {_ == Nat.add(Nat.add(Nat.mul(k, d), Nat.mul(10n, Nat.mul(k, v))), c) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(k, d), Nat.mul(10n, Nat.mul(k, v))), c),
      Nat.add(Nat.mul(k, d), Nat.add(Nat.mul(10n, Nat.mul(k, v)), c)), A.add_assoc(Nat.mul(k, d), Nat.mul(10n, Nat.mul(k, v)), c)) :
    {Nat.add(Nat.mul(k, d), Nat.add(c, Nat.mul(10n, Nat.mul(k, v)))) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(k, d), z), Nat.add(c, Nat.mul(10n, Nat.mul(k, v))),
    Nat.add(Nat.mul(10n, Nat.mul(k, v)), c), A.add_comm(c, Nat.mul(10n, Nat.mul(k, v))))

def times_value(x: Big, +k: Nat, +c: Nat) -> {value(times(x, k, c)) == Nat.add(Nat.mul(k, value(x)), c) : Nat}:
  match x:
    case Top{+n}:
      split_ten(Nat.add(Nat.mul(k, n), c))
    case Dig{+d, +r}:
      +s = Nat.add(Nat.mul(k, d), c)
      %Equal.sym(Nat, value(times(r, k, Nat.div(s, 10n))), Nat.add(Nat.mul(k, value(r)), Nat.div(s, 10n)),
          times_value(r, k, Nat.div(s, 10n))) :
        {Nat.add(Nat.mod(s, 10n), Nat.mul(10n, _)) == Nat.add(Nat.mul(k, Nat.add(d, Nat.mul(10n, value(r)))), c) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.mod(s, 10n), Nat.mul(10n, Nat.add(Nat.mul(k, value(r)), Nat.div(s, 10n)))),
          Nat.add(Nat.add(Nat.mod(s, 10n), Nat.mul(10n, Nat.div(s, 10n))), Nat.mul(10n, Nat.mul(k, value(r)))),
          carry(Nat.mod(s, 10n), Nat.mul(k, value(r)), Nat.div(s, 10n))) :
        {_ == Nat.add(Nat.mul(k, Nat.add(d, Nat.mul(10n, value(r)))), c) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.mod(s, 10n), Nat.mul(10n, Nat.div(s, 10n))), s, split_ten(s)) :
        {Nat.add(_, Nat.mul(10n, Nat.mul(k, value(r)))) == Nat.add(Nat.mul(k, Nat.add(d, Nat.mul(10n, value(r)))), c) : Nat}
      gather(k, d, c, value(r))

def raise_value(t: Nat, +k: Nat, +x: Big) -> {value(raise(t, k, x)) == Nat.mul(value(x), Nat.pow(k, t)) : Nat}:
  match t:
    case 0n:
      Equal.sym(Nat, Nat.mul(value(x), 1n), value(x), A.mul_one(value(x)))
    case 1n++p:
      Equal.trans(Nat, value(raise(p, k, times(x, k, 0n))), Nat.mul(value(times(x, k, 0n)), Nat.pow(k, p)),
        Nat.mul(value(x), Nat.mul(k, Nat.pow(k, p))),
        raise_value(p, k, times(x, k, 0n)),
        %Equal.sym(Nat, value(times(x, k, 0n)), Nat.add(Nat.mul(k, value(x)), 0n), times_value(x, k, 0n)) :
          {Nat.mul(_, Nat.pow(k, p)) == Nat.mul(value(x), Nat.mul(k, Nat.pow(k, p))) : Nat}
        %Equal.sym(Nat, Nat.add(Nat.mul(k, value(x)), 0n), Nat.mul(k, value(x)), A.add_zero(Nat.mul(k, value(x)))) :
          {Nat.mul(_, Nat.pow(k, p)) == Nat.mul(value(x), Nat.mul(k, Nat.pow(k, p))) : Nat}
        %A.mul_comm(value(x), k) : {Nat.mul(_, Nat.pow(k, p)) == Nat.mul(value(x), Nat.mul(k, Nat.pow(k, p))) : Nat}
        A.mul_assoc(value(x), k, Nat.pow(k, p)))

law weigh_value:
  for +a: Nat
  for +n: Nat
  for +m: Nat
  {value(weigh(a, n, m)) == Obj.weight(a, n, m) : Nat}

def weigh_value(a, n, m):
  Equal.trans(Nat, value(weigh(a, n, m)),
    Nat.mul(value(raise(A.pred(n), 6n, Top{Nat.mul(a, n)})), Obj.den(m)), Obj.weight(a, n, m),
    raise_value(A.pred(m), 5n, raise(A.pred(n), 6n, Top{Nat.mul(a, n)})),
    Equal.cong(Nat, Nat, z => Nat.mul(z, Obj.den(m)), value(raise(A.pred(n), 6n, Top{Nat.mul(a, n)})), Obj.num(a, n),
      Equal.trans(Nat, value(raise(A.pred(n), 6n, Top{Nat.mul(a, n)})), Nat.mul(Nat.mul(a, n), Nat.pow(6n, A.pred(n))), Obj.num(a, n),
        raise_value(A.pred(n), 6n, Top{Nat.mul(a, n)}), A.mul_assoc(a, n, Nat.pow(6n, A.pred(n))))))

def tidy_weigh(+a: Nat, +n: Nat, +m: Nat) -> Tidy(weigh(a, n, m)):
  tidy_raise(A.pred(m), 5n, raise(A.pred(n), 6n, Top{Nat.mul(a, n)}),
    tidy_raise(A.pred(n), 6n, Top{Nat.mul(a, n)}, Unit{}))

# What a comparison says about two numbers.
def Told(c: Cmp, x: Nat, y: Nat) -> Data:
  match c:
    case LT{}:
      Yes(Nat.is_lt(x, y))
    case EQ{}:
      {x == y : Nat}
    case GT{}:
      Yes(Nat.is_lt(y, x))

def told_succ(c: Cmp, -x: Nat, -y: Nat, h: Told(c, x, y)) -> Told(c, 1n+x, 1n+y):
  match c:
    case LT{}:
      h
    case EQ{}:
      A.succ_cong(x, y, h)
    case GT{}:
      h

def told_nat(+x: Nat, +y: Nat) -> Told(Nat.cmp(x, y), x, y):
  match x y:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      {==}
    case 1n++p 1n++q:
      told_succ(Nat.cmp(p, q), p, q, told_nat(p, q))

# d < 10 and v < w give d + 10 v < e + 10 w.
def lower(+d: Nat, +v: Nat, +e: Nat, +w: Nat, small: Yes(Nat.is_lt(d, 10n)), h: Yes(Nat.is_lt(v, w))) ->
    Yes(Nat.is_lt(Nat.add(d, Nat.mul(10n, v)), Nat.add(e, Nat.mul(10n, w)))):
  A.lt_le_trans(Nat.add(d, Nat.mul(10n, v)), Nat.mul(10n, 1n+v), Nat.add(e, Nat.mul(10n, w)),
    (%Equal.sym(Nat, Nat.mul(10n, 1n+v), Nat.add(10n, Nat.mul(10n, v)), A.mul_succ(10n, v)) :
      Yes(Nat.is_lt(Nat.add(d, Nat.mul(10n, v)), _))
     A.add_lt_add_r(d, 10n, Nat.mul(10n, v), small)),
    A.le_trans(Nat.mul(10n, 1n+v), Nat.mul(10n, w), Nat.add(e, Nat.mul(10n, w)),
      A.mul_le_mul_l(10n, 1n+v, w, A.succ_le_of_lt(v, w, h)),
      A.le_add_l(e, Nat.mul(10n, w))))

def told_low(c: Cmp, +d: Nat, +e: Nat, +z: Nat, h: Told(c, d, e)) -> Told(c, Nat.add(d, z), Nat.add(e, z)):
  match c:
    case LT{}:
      A.add_lt_add_r(d, e, z, h)
    case EQ{}:
      Equal.cong(Nat, Nat, x => Nat.add(x, z), d, e, h)
    case GT{}:
      A.add_lt_add_r(e, d, z, h)

def told_digit(c: Cmp, +d: Nat, +v: Nat, +e: Nat, +w: Nat, sd: Yes(Nat.is_lt(d, 10n)), se: Yes(Nat.is_lt(e, 10n)),
    h: Told(c, v, w)) -> Told(finer(c, d, e), Nat.add(d, Nat.mul(10n, v)), Nat.add(e, Nat.mul(10n, w))):
  match c:
    case LT{}:
      lower(d, v, e, w, sd, h)
    case EQ{}:
      %h : Told(Nat.cmp(d, e), Nat.add(d, Nat.mul(10n, v)), Nat.add(e, Nat.mul(10n, _)))
      told_low(Nat.cmp(d, e), d, e, Nat.mul(10n, v), told_nat(d, e))
    case GT{}:
      lower(e, w, d, v, se, h)

law order_tells:
  for x: Big
  for y: Big
  for tx: Tidy(x)
  for ty: Tidy(y)
  Told(order(x, y), value(x), value(y))

def order_tells(x, y, tx, ty):
  match x y:
    case Top{+n} Top{+m}:
      told_nat(n, m)
    case Dig{+d, +r} Dig{+e, +s}:
      (dx, rx) = tx
      (dy, ry) = ty
      told_digit(order(r, s), d, value(r), e, value(s), dx, dy, order_tells(r, s, rx, ry))
    case Top{+n} Dig{+d, +r}:
      told_nat(n, value(Dig{d, r}))
    case Dig{+d, +r} Top{+m}:
      told_nat(value(Dig{d, r}), m)

# Smelters wanted
# ---------------
#
# wanted, Wants, Enough and powered are those of Yield.bend: n smelters, each
# crafting once per 40 ticks, can make what q wants per tick.

# ceil(x / (1 + k))
def ceil(x: Nat, +k: Nat) -> Nat:
  Nat.div(Nat.add(x, k), 1n+k)

def ceil_rem(+x: Nat, +k: Nat, lt: Yes(Nat.is_lt(Nat.mod(Nat.add(x, k), 1n+k), 1n+k))) ->
    Yes(Nat.is_le(Nat.mod(Nat.add(x, k), 1n+k), k)):
  A.succ_le_of_lt(Nat.mod(Nat.add(x, k), 1n+k), 1n+k, lt)

def ceil_top(+x: Nat, +k: Nat,
    d: {Nat.add(x, k) == Nat.add(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k)) : Nat},
    lt: Yes(Nat.is_lt(Nat.mod(Nat.add(x, k), 1n+k), 1n+k))) ->
    Yes(Nat.is_le(Nat.add(x, k), Nat.add(Nat.mul(ceil(x, k), 1n+k), k))):
  %Equal.sym(Nat, Nat.add(x, k), Nat.add(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k)), d) :
    Yes(Nat.is_le(_, Nat.add(Nat.mul(ceil(x, k), 1n+k), k)))
  A.add_le_add_l(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k), k, ceil_rem(x, k, lt))

def cancel_k(+x: Nat, +k: Nat, +y: Nat, h: Yes(Nat.is_le(Nat.add(x, k), Nat.add(y, k)))) -> Yes(Nat.is_le(x, y)):
  R.le_add_cancel(k, x, y,
    %A.add_comm(x, k) : Yes(Nat.is_le(_, Nat.add(k, y)))
    %A.add_comm(y, k) : Yes(Nat.is_le(Nat.add(x, k), _))
    h)

law ceil_enough:
  for +x: Nat
  for +k: Nat
  Yes(Nat.is_le(x, Nat.mul(ceil(x, k), 1n+k)))

def ceil_enough_go(+x: Nat, +k: Nat, dm: A.DivMod(Nat.add(x, k), 1n+k)) ->
    Yes(Nat.is_le(x, Nat.mul(ceil(x, k), 1n+k))):
  (d, lt) = dm
  cancel_k(x, k, Nat.mul(ceil(x, k), 1n+k), ceil_top(x, k, d, lt))

def ceil_enough(x, k):
  ceil_enough_go(x, k, A.div_mod(Nat.add(x, k), 1n+k, {==}))

def ceil_bottom(+x: Nat, +k: Nat,
    d: {Nat.add(x, k) == Nat.add(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k)) : Nat}) ->
    Yes(Nat.is_le(Nat.mul(ceil(x, k), 1n+k), Nat.add(x, k))):
  %Equal.sym(Nat, Nat.add(x, k), Nat.add(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k)), d) :
    Yes(Nat.is_le(Nat.mul(ceil(x, k), 1n+k), _))
  A.le_add_r(Nat.mul(ceil(x, k), 1n+k), Nat.mod(Nat.add(x, k), 1n+k))

def ceil_clash(+x: Nat, +k: Nat, +m: Nat, e: Yes(Nat.is_le(x, Nat.mul(m, 1n+k))),
    gt: Yes(Nat.is_lt(m, ceil(x, k))), dm: A.DivMod(Nat.add(x, k), 1n+k)) -> Empty:
  (d, lt) = dm
  +z = Nat.add(k, Nat.mul(m, 1n+k))
  A.lt_not_le(z, 1n+z, A.lt_succ(z),
    %A.add_comm(Nat.mul(m, 1n+k), k) : Yes(Nat.is_le(Nat.mul(1n+m, 1n+k), _))
    A.le_trans(Nat.mul(1n+m, 1n+k), Nat.mul(ceil(x, k), 1n+k), Nat.add(Nat.mul(m, 1n+k), k),
      A.mul_le_mul_r(1n+m, ceil(x, k), 1n+k, A.succ_le_of_lt(m, ceil(x, k), gt)),
      A.le_trans(Nat.mul(ceil(x, k), 1n+k), Nat.add(x, k), Nat.add(Nat.mul(m, 1n+k), k),
        ceil_bottom(x, k, d), A.add_le_add_r(x, Nat.mul(m, 1n+k), k, e))))

def ceil_pick(+x: Nat, +k: Nat, +m: Nat, e: Yes(Nat.is_le(x, Nat.mul(m, 1n+k))),
    o: Yes(Nat.is_le(ceil(x, k), m)) | Yes(Nat.is_lt(m, ceil(x, k)))) -> Yes(Nat.is_le(ceil(x, k), m)):
  match o:
    case Inl{le}:
      le
    case Inr{gt}:
      Empty.absurd(Yes(Nat.is_le(ceil(x, k), m)), ceil_clash(x, k, m, e, gt, A.div_mod(Nat.add(x, k), 1n+k, {==})))

law ceil_least:
  for +x: Nat
  for +k: Nat
  for +m: Nat
  for e: Yes(Nat.is_le(x, Nat.mul(m, 1n+k)))
  Yes(Nat.is_le(ceil(x, k), m))

def ceil_least(x, k, m, e):
  ceil_pick(x, k, m, e, A.le_or_gt(ceil(x, k), m))

law ceil_pos:
  for +x: Nat
  for +k: Nat
  for pos: Yes(Nat.is_lt(0n, x))
  Yes(Nat.is_lt(0n, ceil(x, k)))

def ceil_pos(x, k, pos):
  A.pos_of_mul_l(ceil(x, k), 1n+k, A.lt_le_trans(0n, x, Nat.mul(ceil(x, k), 1n+k), pos, ceil_enough(x, k)))

# 60 (1 + p) - 1: the per-tick denominator of Rate{_, p}, less one.
def tick(+p: Nat) -> Nat:
  Nat.add(p, Nat.mul(59n, 1n+p))

def count_of(w: R.Rate) -> Nat:
  match w:
    case R.Rate{0n, p}:
      1n
    case R.Rate{1n+a, +p}:
      ceil(Nat.mul(1n+a, 40n), tick(p))

# The number of smelters q needs.
def needed(q: R.Request) -> Nat:
  match q:
    case R.Request{w, c, s}:
      count_of(w)

# 3 (1 + p) - 1
def thrice(+p: Nat) -> Nat:
  Nat.add(p, Nat.mul(2n, 1n+p))

def units_of(w: R.Rate) -> Nat:
  match w:
    case R.Rate{0n, p}:
      1n
    case R.Rate{1n+a, +p}:
      ceil(Nat.mul(1n+a, 20n), thrice(p))

# The rate q wants in units of 0.15 silicon a second, a tenth of a smelter,
# rounded up. A print whose largest rate is u units serves q in n copies if
# units(q) <= n u, and the share of one of n copies is units(q) / n, rounded up
# (share_units). So the rate matters between full steps too.
def units(q: R.Request) -> Nat:
  match q:
    case R.Request{w, c, s}:
      units_of(w)

def ask(a: Nat, p: Nat, c: R.Rate, s: R.Rate) -> R.Request:
  R.Request{R.Rate{1n+a, p}, c, s}

def least_of(+a: Nat, +p: Nat, -c: R.Rate, -s: R.Rate, +m: Nat, e: Y.Enough(ask(a, p, c, s), m)) ->
    Yes(Nat.is_le(needed(ask(a, p, c, s)), m)):
  ceil_least(Nat.mul(1n+a, 40n), tick(p), m, e)


# The order on score and copies
# -----------------------------

type Plan is Data:
  Plan{area: Nat, copies: Nat}

def area_in(p: Plan) -> Nat:
  match p:
    case Plan{a, n}:
      a

def copies_in(p: Plan) -> Nat:
  match p:
    case Plan{a, n}:
      n

# p scores lower than r, or scores the same with no more copies. Costs are left
# out: a rival with the same score and copies may be cheaper (see Cheapest).
def Beats(p: Plan, r: Plan) -> Type:
  match p r:
    case Plan{+a, +n} Plan{+b, +m}:
      Obj.no_worse(a, n, 0n, b, m, 0n)

def rank(c: Cmp, few: Bool) -> Bool:
  match c:
    case LT{}:
      True{}
    case EQ{}:
      few
    case GT{}:
      False{}

# Decides Beats.
def wins(p: Plan, r: Plan) -> Bool:
  match p r:
    case Plan{+a, +n} Plan{+b, +m}:
      rank(order(weigh(a, n, m), weigh(b, m, n)), Nat.is_le(n, m))

def fewer_le(+n: Nat, +m: Nat, +le: Yes(Nat.is_le(n, m)), o: Yes(Nat.is_lt(n, m)) | Yes(Nat.is_le(m, n))) ->
    Obj.fewer(n, 0n, m, 0n):
  match o:
    case Inl{lt}:
      Inl{lt}
    case Inr{ge}:
      Inr{(A.le_antisym(n, m, le, ge), {==})}

def told_weights(+a: Nat, +n: Nat, +b: Nat, +m: Nat) ->
    Told(order(weigh(a, n, m), weigh(b, m, n)), Obj.weight(a, n, m), Obj.weight(b, m, n)):
  %weigh_value(a, n, m) : Told(order(weigh(a, n, m), weigh(b, m, n)), _, Obj.weight(b, m, n))
  %weigh_value(b, m, n) : Told(order(weigh(a, n, m), weigh(b, m, n)), value(weigh(a, n, m)), _)
  order_tells(weigh(a, n, m), weigh(b, m, n), tidy_weigh(a, n, m), tidy_weigh(b, m, n))

def ranked(c: Cmp, +a: Nat, +n: Nat, +b: Nat, +m: Nat, +h: Told(c, Obj.weight(a, n, m), Obj.weight(b, m, n)),
    +e: Yes(rank(c, Nat.is_le(n, m)))) -> Obj.no_worse(a, n, 0n, b, m, 0n):
  match c:
    case LT{}:
      Inl{h}
    case EQ{}:
      Inr{(h, fewer_le(n, m, e, A.lt_or_ge(n, m)))}
    case GT{}:
      Empty.absurd(Obj.no_worse(a, n, 0n, b, m, 0n), A.false_true(e))

# Equal scores with m < n: the other way fails.
def tie_back(+a: Nat, +n: Nat, +b: Nat, +m: Nat, +eq: {Obj.weight(a, n, m) == Obj.weight(b, m, n) : Nat},
    +gt: Yes(Nat.is_lt(m, n)), back: Obj.no_worse(a, n, 0n, b, m, 0n)) -> Empty:
  match back:
    case Inl{lt}:
      A.true_false(Equal.trans(Bool, True{}, Nat.is_lt(Obj.weight(a, n, m), Obj.weight(b, m, n)), False{},
        Equal.sym(Bool, Nat.is_lt(Obj.weight(a, n, m), Obj.weight(b, m, n)), True{}, lt),
        (%eq : {Nat.is_lt(Obj.weight(a, n, m), _) == False{} : Bool}
         A.lt_irrefl(Obj.weight(a, n, m)))))
    case Inr{(e, f)}:
      match f:
        case Inl{lt}:
          A.lt_not_le(m, n, gt, A.lt_le(n, m, lt))
        case Inr{(same, z)}:
          A.lt_not_le(m, n, gt, A.le_of_eq(n, m, same))

def unranked(c: Cmp, +a: Nat, +n: Nat, +b: Nat, +m: Nat, +h: Told(c, Obj.weight(a, n, m), Obj.weight(b, m, n)),
    e: {rank(c, Nat.is_le(n, m)) == False{} : Bool}) -> Obj.better(b, m, 0n, a, n, 0n):
  match c:
    case LT{}:
      Empty.absurd(Obj.better(b, m, 0n, a, n, 0n), A.true_false(e))
    case EQ{}:
      +gt = A.lt_of_le_false(n, m, e)
      (Inr{(Equal.sym(Nat, Obj.weight(a, n, m), Obj.weight(b, m, n), h), Inl{gt})},
        back => tie_back(a, n, b, m, h, gt, back))
    case GT{}:
      Obj.strict(b, m, 0n, a, n, 0n, h)

law wins_true:
  for p: Plan
  for r: Plan
  for e: {wins(p, r) == True{} : Bool}
  Beats(p, r)

def wins_true(p, r, e):
  match p r:
    case Plan{+a, +n} Plan{+b, +m}:
      ranked(order(weigh(a, n, m), weigh(b, m, n)), a, n, b, m, told_weights(a, n, b, m), e)

def Strictly(p: Plan, r: Plan) -> Type:
  Beats(p, r) & (Beats(r, p) -> Empty)

law wins_false:
  for p: Plan
  for r: Plan
  for e: {wins(p, r) == False{} : Bool}
  Strictly(r, p)

def wins_false(p, r, e):
  match p r:
    case Plan{+a, +n} Plan{+b, +m}:
      unranked(order(weigh(a, n, m), weigh(b, m, n)), a, n, b, m, told_weights(a, n, b, m), e)

law beats_refl:
  for p: Plan
  Beats(p, p)

def beats_refl(p):
  match p:
    case Plan{+a, +n}:
      Obj.refl(a, n, 0n)

law beats_trans:
  for p: Plan
  for q: Plan
  for r: Plan
  for x: Beats(p, q)
  for y: Beats(q, r)
  Beats(p, r)

def beats_trans(p, q, r, x, y):
  match p q r:
    case Plan{+a, +n} Plan{+b, +m} Plan{+c, +k}:
      Obj.trans(a, n, 0n, b, m, 0n, c, k, 0n, x, y)

law beats_total:
  for p: Plan
  for r: Plan
  Beats(p, r) | Beats(r, p)

def beats_total(p, r):
  match p r:
    case Plan{+a, +n} Plan{+b, +m}:
      Obj.total(a, n, 0n, b, m, 0n)

def bigger_go(+a: Nat, +b: Nat, +n: Nat, +le: Yes(Nat.is_le(Obj.weight(a, n, n), Obj.weight(b, n, n))),
    o: Yes(Nat.is_lt(Obj.weight(a, n, n), Obj.weight(b, n, n))) | Yes(Nat.is_le(Obj.weight(b, n, n), Obj.weight(a, n, n)))) ->
    Beats(Plan{a, n}, Plan{b, n}):
  match o:
    case Inl{lt}:
      Inl{lt}
    case Inr{ge}:
      Inr{(A.le_antisym(Obj.weight(a, n, n), Obj.weight(b, n, n), le, ge), Inr{({==}, {==})})}

# More tiles in as many copies are no better.
law bigger:
  for +a: Nat
  for +b: Nat
  for +n: Nat
  for h: Yes(Nat.is_le(a, b))
  Beats(Plan{a, n}, Plan{b, n})

def bigger(a, b, n, h):
  bigger_go(a, b, n,
    A.mul_le_mul_r(Obj.num(a, n), Obj.num(b, n), Obj.den(n), A.mul_le_mul_r(a, b, Obj.lead(n), h)),
    A.lt_or_ge(Obj.weight(a, n, n), Obj.weight(b, n, n)))

def first(-X: Type, -Y: Type, p: X & Y) -> X:
  (x, y) = p
  x

def second(-X: Type, -Y: Type, p: X & Y) -> Y:
  (x, y) = p
  y

# More copies of as many tiles are no better.
law longer:
  for t: Nat
  for +a: Nat
  for +n: Nat
  Beats(Plan{a, n}, Plan{a, Nat.add(t, n)})

def longer(t, a, n):
  match t:
    case 0n:
      Obj.refl(a, n, 0n)
    case 1n++s:
      Obj.trans(a, n, 0n, a, Nat.add(s, n), 0n, a, 1n+Nat.add(s, n), 0n, longer(s, a, n),
        first(Obj.no_worse(a, Nat.add(s, n), 0n, a, 1n+Nat.add(s, n), 0n),
          Obj.no_worse(a, 1n+Nat.add(s, n), 0n, a, Nat.add(s, n), 0n) -> Empty,
          Obj.extra_copy(a, Nat.add(s, n), 0n, 0n)))

def more_go(+a: Nat, +n: Nat, -m: Nat, d: (&t: Nat -> {Nat.add(n, t) == m : Nat})) -> Beats(Plan{a, n}, Plan{a, m}):
  (+t, e) = d
  %e : Beats(Plan{a, n}, Plan{a, _})
  %A.add_comm(t, n) : Beats(Plan{a, n}, Plan{a, _})
  longer(t, a, n)

law more:
  for +a: Nat
  for +n: Nat
  for +m: Nat
  for h: Yes(Nat.is_le(n, m))
  Beats(Plan{a, n}, Plan{a, m})

def more(a, n, m, h):
  more_go(a, n, m, A.le_diff(n, m, h))

def pick(b: Bool, p: Plan, r: Plan) -> Plan:
  match b:
    case True{}:
      p
    case False{}:
      r

def better(+p: Plan, +r: Plan) -> Plan:
  pick(wins(p, r), p, r)

def pick_l(b: Bool, +p: Plan, +r: Plan, +e: {wins(p, r) == b : Bool}) -> Beats(pick(b, p, r), p):
  match b:
    case True{}:
      beats_refl(p)
    case False{}:
      first(Beats(r, p), Beats(p, r) -> Empty, wins_false(p, r, e))

def pick_r(b: Bool, +p: Plan, +r: Plan, +e: {wins(p, r) == b : Bool}) -> Beats(pick(b, p, r), r):
  match b:
    case True{}:
      wins_true(p, r, e)
    case False{}:
      beats_refl(r)

def better_l(+p: Plan, +r: Plan) -> Beats(better(p, r), p):
  pick_l(wins(p, r), p, r, {==})

def better_r(+p: Plan, +r: Plan) -> Beats(better(p, r), r):
  pick_r(wins(p, r), p, r, {==})

# The limit on every rival
# ------------------------
#
# A rival is c copies, and each copy has to make its share of q. The share needs
# exactly ceil(K / c) smelters if q needs K (share_exact), so a copy covers at
# least limit(ceil(K / c)) tiles, whatever smelters it holds. From some c on even
# limit(1) tiles a copy score no better. So the lowest possible score is the best
# of finitely many pairs (limit(ceil(K/c)), c).

def Rises(limit: Nat -> Nat) -> Type:
  @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m)))

def rises_by(~limit: Nat -> Nat, ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m))), t: Nat, +m: Nat) ->
    Yes(Nat.is_le(limit(m), limit(Nat.add(t, m)))):
  match t:
    case 0n:
      A.le_refl(limit(m))
    case 1n++s:
      A.le_trans(limit(m), limit(Nat.add(s, m)), limit(1n+Nat.add(s, m)), rises_by(~limit, ~rises, s, m), rises(Nat.add(s, m)))

def rises_go(~limit: Nat -> Nat, ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m))), +n: Nat, -m: Nat,
    d: (&t: Nat -> {Nat.add(n, t) == m : Nat})) -> Yes(Nat.is_le(limit(n), limit(m))):
  (+t, e) = d
  %e : Yes(Nat.is_le(limit(n), limit(_)))
  %A.add_comm(t, n) : Yes(Nat.is_le(limit(n), limit(_)))
  rises_by(~limit, ~rises, t, n)

def rises_le(~limit: Nat -> Nat, ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m))), +n: Nat, +m: Nat,
    h: Yes(Nat.is_le(n, m))) -> Yes(Nat.is_le(limit(n), limit(m))):
  rises_go(~limit, ~rises, n, m, A.le_diff(n, m, h))

# best is the lowest so far, of c <= j copies. fuel only bounds the work: with
# K or more the result is one of the pairs above, with less it is lower still.
def seek(~limit: Nat -> Nat, fuel: Nat, done: Bool, +K: Nat, +j: Nat, +best: Plan) -> Plan:
  match fuel done:
    case 0n _:
      better(best, Plan{limit(1n), 1n+j})
    case 1n+f True{}:
      best
    case 1n+f False{}:
      +next = better(best, Plan{limit(ceil(K, j)), 1n+j})
      seek(~limit, f, wins(next, Plan{limit(1n), 2n+j}), K, 1n+j, next)

# No copy count whose prints keep to limit scores lower for K smelters.
def lowest(~limit: Nat -> Nat, +K: Nat) -> Plan:
  seek(~limit, K, wins(Plan{limit(K), 1n}, Plan{limit(1n), 1n}), K, 0n, Plan{limit(K), 1n})

def seek_best(~limit: Nat -> Nat, fuel: Nat, +done: Bool, +K: Nat, +j: Nat, +best: Plan) ->
    Beats(seek(~limit, fuel, done, K, j, best), best):
  match fuel done:
    case 0n _:
      better_l(best, Plan{limit(1n), 1n+j})
    case 1n+f True{}:
      beats_refl(best)
    case 1n++f False{}:
      +next = better(best, Plan{limit(ceil(K, j)), 1n+j})
      +last = seek(~limit, f, wins(next, Plan{limit(1n), 2n+j}), K, 1n+j, next)
      beats_trans(last, next, best, seek_best(~limit, f, wins(next, Plan{limit(1n), 2n+j}), K, 1n+j, next),
        better_l(best, Plan{limit(ceil(K, j)), 1n+j}))

def low_le(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), m: Nat, pm: Yes(Nat.is_lt(0n, m))) ->
    Yes(Nat.is_le(limit(1n), limit(m))):
  match m:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(limit(1n), limit(0n))), A.false_true(pm))
    case 1n+p:
      least(p)

# From 1 + j copies on, limit(1) tiles a copy are too many.
def past(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), +best: Plan, +j: Nat, +m: Nat, +c: Nat,
    pm: Yes(Nat.is_lt(0n, m)), hc: Yes(Nat.is_le(1n+j, c)), h: Beats(best, Plan{limit(1n), 1n+j})) ->
    Beats(best, Plan{limit(m), c}):
  beats_trans(best, Plan{limit(1n), 1n+j}, Plan{limit(m), c}, h,
    beats_trans(Plan{limit(1n), 1n+j}, Plan{limit(1n), c}, Plan{limit(m), c}, more(limit(1n), 1n+j, c, hc),
      bigger(limit(1n), limit(m), c, low_le(~limit, ~least, m, pm))))

def at_or_after(~limit: Nat -> Nat, +K: Nat, +j: Nat, +best: Plan, +last: Plan, +k: Nat, +hc: Yes(Nat.is_le(j, k)),
    head: Beats(last, better(best, Plan{limit(ceil(K, j)), 1n+j})),
    rest: Yes(Nat.is_le(1n+j, k)) -> Beats(last, Plan{limit(ceil(K, k)), 1n+k}),
    o: Yes(Nat.is_lt(j, k)) | Yes(Nat.is_le(k, j))) -> Beats(last, Plan{limit(ceil(K, k)), 1n+k}):
  match o:
    case Inl{lt}:
      rest(A.succ_le_of_lt(j, k, lt))
    case Inr{ge}:
      +new = {Plan{limit(ceil(K, j)), 1n+j} : Plan}
      %A.le_antisym(j, k, hc, ge) : Beats(last, Plan{limit(ceil(K, _)), 1n+_})
      beats_trans(last, better(best, new), new, head, better_r(best, new))

def seek_rest(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), fuel: Nat, +done: Bool, +K: Nat, +j: Nat,
    +best: Plan, +k: Nat, +pk: Yes(Nat.is_lt(0n, ceil(K, k))), +hc: Yes(Nat.is_le(j, k)),
    +e: {wins(best, Plan{limit(1n), 1n+j}) == done : Bool}) ->
    Beats(seek(~limit, fuel, done, K, j, best), Plan{limit(ceil(K, k)), 1n+k}):
  match fuel done:
    case 0n _:
      past(~limit, ~least, better(best, Plan{limit(1n), 1n+j}), j, ceil(K, k), 1n+k, pk, hc, better_r(best, Plan{limit(1n), 1n+j}))
    case 1n+f True{}:
      past(~limit, ~least, best, j, ceil(K, k), 1n+k, pk, hc, wins_true(best, Plan{limit(1n), 1n+j}, e))
    case 1n++f False{}:
      +next = better(best, Plan{limit(ceil(K, j)), 1n+j})
      +stop = wins(next, Plan{limit(1n), 2n+j})
      at_or_after(~limit, K, j, best, seek(~limit, f, stop, K, 1n+j, next), k, hc,
        seek_best(~limit, f, stop, K, 1n+j, next),
        later => seek_rest(~limit, ~least, f, stop, K, 1n+j, next, k, pk, later, {==}),
        A.lt_or_ge(j, k))

# The finiteness of the search: with any number 1 + k of copies, of the
# endlessly many, prints for the share score no lower than lowest(K). limit
# needs only to have its least value at 1.
def lowest_holds(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), +K: Nat, +k: Nat, pK: Yes(Nat.is_lt(0n, K))) ->
    Beats(lowest(~limit, K), Plan{limit(ceil(K, k)), 1n+k}):
  seek_rest(~limit, ~least, K, wins(Plan{limit(K), 1n}, Plan{limit(1n), 1n}), K, 0n, Plan{limit(K), 1n}, k, ceil_pos(K, k, pK),
    A.zero_le(k), {==})

# What the facts say
# ------------------

def area_of(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{left, bottom, right, top}:
      Nat.mul(Nat.sub(right, left), Nat.sub(top, bottom))

# The tight box of a design's tiles.
def area(d: B.Design) -> Nat:
  area_of(B.bounds(B.tiles_of(d)))

def cost_sum(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{B.Tile{b, x, y, rot, item, to, links}, r}:
      Nat.add(B.cost(b), cost_sum(r))

def cost(d: B.Design) -> Nat:
  cost_sum(B.tiles_of(d))

# What it means that n copies of a design serve a request. The theorems below
# hold for every such rule that is at least as strict as Law.works, so a rule
# added to the law later changes nothing here.
def Rule() -> Type:
  R.Request -> B.Design -> Nat -> Type

def Stricter(-Works: Rule()) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Works(q, d, n) -> L.works(q, d, n)

# The smelters that one of n copies needs for its share of q.
def share_needs(+q: R.Request, +n: Nat) -> Nat:
  needed(M.split(q, Nat.sub(n, 1n)))

# A copy that makes the share of j smelters covers at least limit(j) tiles. The
# smelters it holds do not count: some of them may stand idle.
def Size(-Works: Rule(), limit: Nat -> Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) ->
    Works(q, d, n) -> Yes(Nat.is_le(limit(share_needs(q, n)), area(d)))

# A design with m powered smelters covers at least limit(m) tiles: what counting
# tiles gives. by_share turns it into Size if limit rises.
def Power(-Works: Rule(), limit: Nat -> Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> Yes(Nat.is_lt(0n, Y.powered(d))) ->
    Works(q, d, n) -> Yes(Nat.is_le(limit(Y.powered(d)), area(d)))

# No design and no count that serve q score lower than p, or the same with
# fewer copies.
def Floor(-Works: Rule(), +q: R.Request, +p: Plan) -> Type:
  @e:B.Design -> @c:Nat -> Yes(Nat.is_lt(0n, c)) -> Works(q, e, c) -> Beats(p, Plan{area(e), c})

def Unserved(-Works: Rule(), +q: R.Request) -> Type:
  @e:B.Design -> @c:Nat -> Works(q, e, c) -> Empty

# The limit holds for every rival
# -------------------------------

def held_pos(+m: Nat, +c: Nat, +K: Nat, pk: Yes(Nat.is_lt(0n, K)), hold: Yes(Nat.is_le(K, Nat.mul(m, c)))) -> Yes(Nat.is_lt(0n, m)):
  A.pos_of_mul_l(m, c, A.lt_le_trans(0n, K, Nat.mul(m, c), pk, hold))

def hold_of(+a: Nat, +p: Nat, -cb: R.Rate, -sb: R.Rate, +m: Nat, +c: Nat, e: Y.Enough(ask(a, p, cb, sb), Nat.mul(c, m))) ->
    Yes(Nat.is_le(needed(ask(a, p, cb, sb)), Nat.mul(m, c))):
  %A.mul_comm(c, m) : Yes(Nat.is_le(needed(ask(a, p, cb, sb)), _))
  least_of(a, p, cb, sb, Nat.mul(c, m), e)

# t (1 + k) b, written in two ways.
def share_mul(+t: Nat, +k: Nat, +b: Nat) -> {Nat.mul(t, Nat.mul(1n+k, b)) == Nat.mul(1n+k, Nat.mul(t, b)) : Nat}:
  Equal.trans(Nat, Nat.mul(t, Nat.mul(1n+k, b)), Nat.mul(Nat.mul(1n+k, t), b), Nat.mul(1n+k, Nat.mul(t, b)),
    (%A.mul_comm(t, 1n+k) : {Nat.mul(t, Nat.mul(1n+k, b)) == Nat.mul(_, b) : Nat}
     Equal.sym(Nat, Nat.mul(Nat.mul(t, 1n+k), b), Nat.mul(t, Nat.mul(1n+k, b)), A.mul_assoc(t, 1n+k, b))),
    A.mul_assoc(1n+k, t, b))

def share_den(+p: Nat, +k: Nat) -> {1n+tick(Nat.add(p, Nat.mul(k, 1n+p))) == Nat.mul(1n+k, 1n+tick(p)) : Nat}:
  share_mul(60n, k, 1n+p)

def share_den_3(+p: Nat, +k: Nat) -> {1n+thrice(Nat.add(p, Nat.mul(k, 1n+p))) == Nat.mul(1n+k, 1n+thrice(p)) : Nat}:
  share_mul(3n, k, 1n+p)

# Rounding up twice is rounding up once.
def ceil_twice(+x: Nat, +t: Nat, +k: Nat, +u: Nat, +e: {1n+u == Nat.mul(1n+k, 1n+t) : Nat}) -> {ceil(x, u) == ceil(ceil(x, t), k) : Nat}:
  A.le_antisym(ceil(x, u), ceil(ceil(x, t), k),
    ceil_least(x, u, ceil(ceil(x, t), k),
      (%Equal.sym(Nat, 1n+u, Nat.mul(1n+k, 1n+t), e) : Yes(Nat.is_le(x, Nat.mul(ceil(ceil(x, t), k), _)))
       %A.mul_assoc(ceil(ceil(x, t), k), 1n+k, 1n+t) : Yes(Nat.is_le(x, _))
       A.le_trans(x, Nat.mul(ceil(x, t), 1n+t), Nat.mul(Nat.mul(ceil(ceil(x, t), k), 1n+k), 1n+t), ceil_enough(x, t),
         A.mul_le_mul_r(ceil(x, t), Nat.mul(ceil(ceil(x, t), k), 1n+k), 1n+t, ceil_enough(ceil(x, t), k))))),
    ceil_least(ceil(x, t), k, ceil(x, u), ceil_least(x, t, Nat.mul(ceil(x, u), 1n+k),
      (%Equal.sym(Nat, Nat.mul(Nat.mul(ceil(x, u), 1n+k), 1n+t), Nat.mul(ceil(x, u), Nat.mul(1n+k, 1n+t)), A.mul_assoc(ceil(x, u), 1n+k, 1n+t)) :
          Yes(Nat.is_le(x, _))
       %e : Yes(Nat.is_le(x, Nat.mul(ceil(x, u), _)))
       ceil_enough(x, u)))))

def less_one(k: Nat) -> {Nat.sub(1n+k, 1n) == k : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      {==}

# If q needs K smelters, the share of one of 1 + k copies needs ceil(K / (1 + k)).
law share_exact:
  for +a: Nat
  for +p: Nat
  for +cb: R.Rate
  for +sb: R.Rate
  for +k: Nat
  {share_needs(ask(a, p, cb, sb), 1n+k) == ceil(needed(ask(a, p, cb, sb)), k) : Nat}

def share_exact(a, p, cb, sb, k):
  %Equal.sym(Nat, Nat.sub(1n+k, 1n), k, less_one(k)) : {needed(M.split(ask(a, p, cb, sb), _)) == ceil(needed(ask(a, p, cb, sb)), k) : Nat}
  ceil_twice(Nat.mul(1n+a, 40n), tick(p), k, tick(Nat.add(p, Nat.mul(k, 1n+p))), share_den(p, k))

# The share of one of 1 + k copies is ceil(U / (1 + k)) units if q wants U.
law share_units:
  for +a: Nat
  for +p: Nat
  for +cb: R.Rate
  for +sb: R.Rate
  for +k: Nat
  {units(M.split(ask(a, p, cb, sb), Nat.sub(1n+k, 1n))) == ceil(units(ask(a, p, cb, sb)), k) : Nat}

def share_units(a, p, cb, sb, k):
  %Equal.sym(Nat, Nat.sub(1n+k, 1n), k, less_one(k)) : {units(M.split(ask(a, p, cb, sb), _)) == ceil(units(ask(a, p, cb, sb)), k) : Nat}
  ceil_twice(Nat.mul(1n+a, 20n), thrice(p), k, thrice(Nat.add(p, Nat.mul(k, 1n+p))), share_den_3(p, k))

# Ten units are a smelter.
def ceil_double(+x: Nat, +t: Nat, +u: Nat, +e: {1n+u == Nat.mul(2n, 1n+t) : Nat}) -> {ceil(Nat.mul(x, 2n), u) == ceil(x, t) : Nat}:
  A.le_antisym(ceil(Nat.mul(x, 2n), u), ceil(x, t),
    ceil_least(Nat.mul(x, 2n), u, ceil(x, t),
      (%Equal.sym(Nat, 1n+u, Nat.mul(2n, 1n+t), e) : Yes(Nat.is_le(Nat.mul(x, 2n), Nat.mul(ceil(x, t), _)))
       %A.mul_comm(1n+t, 2n) : Yes(Nat.is_le(Nat.mul(x, 2n), Nat.mul(ceil(x, t), _)))
       %A.mul_assoc(ceil(x, t), 1n+t, 2n) : Yes(Nat.is_le(Nat.mul(x, 2n), _))
       A.mul_le_mul_r(x, Nat.mul(ceil(x, t), 1n+t), 2n, ceil_enough(x, t)))),
    ceil_least(x, t, ceil(Nat.mul(x, 2n), u), R.le_mul_cancel(x, Nat.mul(ceil(Nat.mul(x, 2n), u), 1n+t), 1n,
      (%Equal.sym(Nat, Nat.mul(Nat.mul(ceil(Nat.mul(x, 2n), u), 1n+t), 2n), Nat.mul(ceil(Nat.mul(x, 2n), u), Nat.mul(1n+t, 2n)),
          A.mul_assoc(ceil(Nat.mul(x, 2n), u), 1n+t, 2n)) : Yes(Nat.is_le(Nat.mul(x, 2n), _))
       %Equal.sym(Nat, Nat.mul(1n+t, 2n), Nat.mul(2n, 1n+t), A.mul_comm(1n+t, 2n)) :
         Yes(Nat.is_le(Nat.mul(x, 2n), Nat.mul(ceil(Nat.mul(x, 2n), u), _)))
       %e : Yes(Nat.is_le(Nat.mul(x, 2n), Nat.mul(ceil(Nat.mul(x, 2n), u), _)))
       ceil_enough(Nat.mul(x, 2n), u)))))

law needed_units:
  for +a: Nat
  for +p: Nat
  for +cb: R.Rate
  for +sb: R.Rate
  {needed(ask(a, p, cb, sb)) == ceil(units(ask(a, p, cb, sb)), 9n) : Nat}

def needed_units(a, p, cb, sb):
  +x = {Nat.mul(1n+a, 20n) : Nat}
  +b = {1n+p : Nat}
  %A.mul_assoc(1n+a, 20n, 2n) : {ceil(_, tick(p)) == ceil(ceil(x, thrice(p)), 9n) : Nat}
  Equal.trans(Nat, ceil(Nat.mul(x, 2n), tick(p)), ceil(x, A.pred(Nat.mul(30n, b))), ceil(ceil(x, thrice(p)), 9n),
    ceil_double(x, A.pred(Nat.mul(30n, b)), tick(p), A.mul_assoc(2n, 30n, b)),
    ceil_twice(x, thrice(p), 9n, A.pred(Nat.mul(30n, b)), A.mul_assoc(10n, 3n, b)))

def rival(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))),
    -Works: Rule(), +a: Nat, +p: Nat, +cb: R.Rate, +sb: R.Rate, size: Size(Works, limit),
    +d: B.Design, c: Nat, pc: Yes(Nat.is_lt(0n, c)), w: Works(ask(a, p, cb, sb), d, c)) ->
    Beats(lowest(~limit, needed(ask(a, p, cb, sb))), Plan{area(d), c}):
  match c:
    case 0n:
      Empty.absurd(Beats(lowest(~limit, needed(ask(a, p, cb, sb))), Plan{area(d), 0n}), A.false_true(pc))
    case 1n++k:
      +K = {needed(ask(a, p, cb, sb)) : Nat}
      beats_trans(lowest(~limit, K), Plan{limit(ceil(K, k)), 1n+k}, Plan{area(d), 1n+k},
        lowest_holds(~limit, ~least, K, k, ceil_pos(Nat.mul(1n+a, 40n), tick(p), {==})),
        bigger(limit(ceil(K, k)), area(d), 1n+k,
          (%share_exact(a, p, cb, sb, k) : Yes(Nat.is_le(limit(_), area(d)))
           size(ask(a, p, cb, sb), d, 1n+k, {==}, {==}, w))))

def floor_holds(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))),
    -Works: Rule(), +a: Nat, +p: Nat, +cb: R.Rate, +sb: R.Rate, size: Size(Works, limit)) ->
    Floor(Works, ask(a, p, cb, sb), lowest(~limit, needed(ask(a, p, cb, sb)))):
  +d => +c => pc => w => rival(~limit, ~least, Works, a, p, cb, sb, size, d, c, pc, w)

# From the smelters that have power to those the share needs
# ----------------------------------------------------------

# A design that serves q in n copies has power for the smelters its share needs
# (Yield.yield). L.works can be used only once and is needed twice. Enough is a
# test, so it is computed, and yield is only called to refute that it fails.
def share_go(~limit: Nat -> Nat, ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m))),
    -Works: Rule(), b: Bool, +a: Nat, +p: Nat, +cb: R.Rate, +sb: R.Rate, strict: Stricter(Works), size: Power(Works, limit),
    +d: B.Design, +k: Nat, w: Works(ask(a, p, cb, sb), d, 1n+k),
    +e: {Nat.is_le(Nat.mul(R.num(R.per_tick(Y.wanted(ask(a, p, cb, sb)))), 40n),
      Nat.mul(Nat.mul(1n+k, Y.powered(d)), R.den(R.per_tick(Y.wanted(ask(a, p, cb, sb)))))) == b : Bool}) ->
    Yes(Nat.is_le(limit(share_needs(ask(a, p, cb, sb), 1n+k)), area(d))):
  match b:
    case True{}:
      +K = {needed(ask(a, p, cb, sb)) : Nat}
      +m = {Y.powered(d) : Nat}
      +hold = {hold_of(a, p, cb, sb, m, 1n+k, e) : Yes(Nat.is_le(K, Nat.mul(m, 1n+k)))}
      %Equal.sym(Nat, share_needs(ask(a, p, cb, sb), 1n+k), ceil(K, k), share_exact(a, p, cb, sb, k)) : Yes(Nat.is_le(limit(_), area(d)))
      A.le_trans(limit(ceil(K, k)), limit(m), area(d), rises_le(~limit, ~rises, ceil(K, k), m, ceil_least(K, k, m, hold)),
        size(ask(a, p, cb, sb), d, 1n+k, {==}, {==}, held_pos(m, 1n+k, K, ceil_pos(Nat.mul(1n+a, 40n), tick(p), {==}), hold), w))
    case False{}:
      Empty.absurd(Yes(Nat.is_le(limit(share_needs(ask(a, p, cb, sb), 1n+k)), area(d))),
        A.true_false(Equal.trans(Bool, True{}, Nat.is_le(Nat.mul(R.num(R.per_tick(Y.wanted(ask(a, p, cb, sb)))), 40n),
            Nat.mul(Nat.mul(1n+k, Y.powered(d)), R.den(R.per_tick(Y.wanted(ask(a, p, cb, sb)))))), False{},
          Equal.sym(Bool, Nat.is_le(Nat.mul(R.num(R.per_tick(Y.wanted(ask(a, p, cb, sb)))), 40n),
            Nat.mul(Nat.mul(1n+k, Y.powered(d)), R.den(R.per_tick(Y.wanted(ask(a, p, cb, sb)))))), True{},
            Y.yield(ask(a, p, cb, sb), d, 1n+k, {==}, {==}, strict(ask(a, p, cb, sb), d, 1n+k, w))), e)))

def share_for(~limit: Nat -> Nat, ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m))),
    -Works: Rule(), strict: Stricter(Works), size: Power(Works, limit), q: R.Request, +d: B.Design, n: Nat, want: Y.Wants(q),
    pn: Yes(Nat.is_lt(0n, n)), w: Works(q, d, n)) -> Yes(Nat.is_le(limit(share_needs(q, n)), area(d))):
  match q n:
    case R.Request{R.Rate{0n, p}, cb, sb} +n:
      Empty.absurd(Yes(Nat.is_le(limit(share_needs(R.Request{R.Rate{0n, p}, cb, sb}, n)), area(d))), A.false_true(want))
    case R.Request{R.Rate{1n++a, +p}, +cb, +sb} 0n:
      Empty.absurd(Yes(Nat.is_le(limit(share_needs(R.Request{R.Rate{1n+a, p}, cb, sb}, 0n)), area(d))), A.false_true(pn))
    case R.Request{R.Rate{1n++a, +p}, +cb, +sb} 1n++k:
      share_go(~limit, ~rises, Works, Nat.is_le(Nat.mul(R.num(R.per_tick(Y.wanted(ask(a, p, cb, sb)))), 40n),
        Nat.mul(Nat.mul(1n+k, Y.powered(d)), R.den(R.per_tick(Y.wanted(ask(a, p, cb, sb)))))), a, p, cb, sb, strict, size, d, k, w, {==})

law by_share:
  for ~limit: Nat -> Nat
  for ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m)))
  for -Works: Rule()
  for strict: Stricter(Works)
  for size: Power(Works, limit)
  Size(Works, limit)

def by_share(limit, rises, Works, strict, size):
  +q => +d => +n => want => pn => w => share_for(~limit, ~rises, Works, strict, size, q, d, n, want, pn, w)

# The table of prints
# -------------------

# A print whose largest rate is 1 + less units (`units`), and its area.
type Row is Data:
  Row{less: Nat, area: Nat}

# A print of k smelters that all work: 1.5 a second for each.
def row(k: Nat, a: Nat) -> Row:
  Row{A.pred(Nat.mul(k, 10n)), a}

# A print of any largest rate, u units of 0.15 a second. Round it down.
def part(u: Nat, a: Nat) -> Row:
  Row{A.pred(u), a}

def tiles(r: Row) -> Nat:
  match r:
    case Row{less, a}:
      a

def holds(r: Row) -> Nat:
  match r:
    case Row{less, a}:
      1n+less

# How many copies of the print make K units.
def times_used(r: Row, +K: Nat) -> Nat:
  match r:
    case Row{+less, a}:
      ceil(K, less)

def offer(+r: Row, +K: Nat) -> Plan:
  Plan{tiles(r), times_used(r, K)}

def keep(b: Bool, r: Row, s: Row) -> Row:
  match b:
    case True{}:
      r
    case False{}:
      s

# The row that scores lowest for K units, each in its own least number of copies.
def choose(rows: +List<Row>, +K: Nat, +best: Row) -> Row:
  match rows:
    case Nil{}:
      best
    case Con{+r, t}:
      choose(t, K, keep(wins(offer(best, K), offer(r, K)), best, r))

def Member(+r: Row, rows: +List<Row>) -> Type:
  match rows:
    case Nil{}:
      Empty
    case Con{s, t}:
      {r == s : Row} | Member(r, t)

def keep_in(b: Bool, +got: Row, +best: Row, +r: Row, +t: +List<Row>,
    o: Member(got, keep(b, best, r) <> t)) -> Member(got, best <> (r <> t)):
  match b o:
    case True{} Inl{e}:
      Inl{e}
    case True{} Inr{x}:
      Inr{Inr{x}}
    case False{} Inl{e}:
      Inr{Inl{e}}
    case False{} Inr{x}:
      Inr{Inr{x}}

def choose_in(rows: +List<Row>, +K: Nat, +best: Row) -> Member(choose(rows, K, best), best <> rows):
  match rows:
    case Nil{}:
      Inl{{==}}
    case Con{+r, +t}:
      +b = wins(offer(best, K), offer(r, K))
      keep_in(b, choose(t, K, keep(b, best, r)), best, r, t, choose_in(t, K, keep(b, best, r)))

def keep_l(b: Bool, +r: Row, +s: Row, +K: Nat, +e: {wins(offer(r, K), offer(s, K)) == b : Bool}) ->
    Beats(offer(keep(b, r, s), K), offer(r, K)):
  match b:
    case True{}:
      beats_refl(offer(r, K))
    case False{}:
      first(Beats(offer(s, K), offer(r, K)), Beats(offer(r, K), offer(s, K)) -> Empty, wins_false(offer(r, K), offer(s, K), e))

def keep_r(b: Bool, +r: Row, +s: Row, +K: Nat, +e: {wins(offer(r, K), offer(s, K)) == b : Bool}) ->
    Beats(offer(keep(b, r, s), K), offer(s, K)):
  match b:
    case True{}:
      wins_true(offer(r, K), offer(s, K), e)
    case False{}:
      beats_refl(offer(s, K))

def choose_best(rows: +List<Row>, +K: Nat, +best: Row) -> Beats(offer(choose(rows, K, best), K), offer(best, K)):
  match rows:
    case Nil{}:
      beats_refl(offer(best, K))
    case Con{+r, +t}:
      +b = wins(offer(best, K), offer(r, K))
      beats_trans(offer(choose(t, K, keep(b, best, r)), K), offer(keep(b, best, r), K), offer(best, K),
        choose_best(t, K, keep(b, best, r)), keep_l(b, best, r, K, {==}))

# The chosen row is no worse than any row of the table.
def choose_all(rows: +List<Row>, +K: Nat, +best: Row, +x: Row, i: Member(x, rows)) ->
    Beats(offer(choose(rows, K, best), K), offer(x, K)):
  match rows:
    case Nil{}:
      Empty.absurd(Beats(offer(best, K), offer(x, K)), i)
    case Con{+r, +t}:
      match i:
        case Inl{e}:
          +b = wins(offer(best, K), offer(r, K))
          %Equal.sym(Row, x, r, e) : Beats(offer(choose(t, K, keep(b, best, r)), K), offer(_, K))
          beats_trans(offer(choose(t, K, keep(b, best, r)), K), offer(keep(b, best, r), K), offer(r, K),
            choose_best(t, K, keep(b, best, r)), keep_r(b, best, r, K, {==}))
        case Inr{j}:
          choose_all(t, K, keep(wins(offer(best, K), offer(r, K)), best, r), x, j)

def choose_any(+K: Nat, +best: Row, +rows: +List<Row>, +x: Row, i: Member(x, best <> rows)) ->
    Beats(offer(choose(rows, K, best), K), offer(x, K)):
  match i:
    case Inl{e}:
      %Equal.sym(Row, x, best, e) : Beats(offer(choose(rows, K, best), K), offer(_, K))
      choose_best(rows, K, best)
    case Inr{j}:
      choose_all(rows, K, best, x, j)

def enough_copies(+K: Nat, x: Row, +c: Nat, hold: Yes(Nat.is_le(K, Nat.mul(c, holds(x))))) -> Beats(offer(x, K), Plan{tiles(x), c}):
  match x:
    case Row{+less, +a}:
      more(a, ceil(K, less), c, ceil_least(K, less, c, hold))

# The best known: no print of the table, in any number of copies that makes K
# units, beats the chosen one.
law best_known:
  for +K: Nat
  for +best: Row
  for +rows: +List<Row>
  for +x: Row
  for i: Member(x, best <> rows)
  for +c: Nat
  for hold: Yes(Nat.is_le(K, Nat.mul(c, holds(x))))
  Beats(offer(choose(rows, K, best), K), Plan{tiles(x), c})

def best_known(K, best, rows, x, i, c, hold):
  beats_trans(offer(choose(rows, K, best), K), offer(x, K), Plan{tiles(x), c},
    choose_any(K, best, rows, x, i), enough_copies(K, x, c, hold))

# The answer
# ----------

# The print of a row as a design that serves q.
def Served(-Works: Rule(), +q: R.Request, +r: Row) -> Type:
  &d:B.Design -> {area(d) == tiles(r) : Nat} & Works(q, d, times_used(r, units(q)))

def Serves(-Works: Rule(), +q: R.Request, +rows: +List<Row>) -> Type:
  @r:Row -> Member(r, rows) -> Served(Works, q, r)

# The same for the one row that is chosen for q, which is all that is used.
def Chosen(-Works: Rule(), +q: R.Request, rows: +List<Row>) -> Type:
  match rows:
    case Nil{}:
      Unit
    case Con{+r, t}:
      Served(Works, q, choose(t, units(q), r))

def chosen_of(-Works: Rule(), +q: R.Request, rows: +List<Row>, serve: Serves(Works, q, rows)) -> Chosen(Works, q, rows):
  match rows:
    case Nil{}:
      Unit{}
    case Con{+r, +t}:
      serve(choose(t, units(q), r), choose_in(t, units(q), r))

# d in n copies serves q, and nothing that serves q has a lower score, or the
# same score with fewer copies. About cost it says nothing.
def Certain(-Works: Rule(), +q: R.Request) -> Type:
  &d:B.Design -> &n:Nat -> Yes(Nat.is_lt(0n, n)) & (Works(q, d, n) & Floor(Works, q, Plan{area(d), n}))

# d in n copies serves q, nothing scores lower than low, and low scores lower
# than d in n copies (wins_false).
def Gap(-Works: Rule(), +q: R.Request) -> Type:
  &d:B.Design -> &n:Nat -> &low:Plan ->
    Yes(Nat.is_lt(0n, n)) & (Works(q, d, n) & (Floor(Works, q, low) & {wins(Plan{area(d), n}, low) == False{} : Bool}))

# No print is known, and nothing scores lower than low.
def Unknown(-Works: Rule(), +q: R.Request) -> Type:
  &low:Plan -> Floor(Works, q, low)

# q wants nothing: the answer is no print and no copies, as Law.answers has it.
# Its score is 0, and no print and no count score lower.
def Blank(-Works: Rule(), +q: R.Request) -> Type:
  L.answers(q, L.Blank{}) & Floor(Works, q, Plan{0n, 0n})

# Certain, a gap, only a limit, proved that nothing serves q (too little coal or
# sand), or nothing wanted.
def Verdict(-Works: Rule(), +q: R.Request) -> Type:
  Certain(Works, q) | (Gap(Works, q) | (Unknown(Works, q) | (Unserved(Works, q) | Blank(Works, q))))

def judged(-Works: Rule(), b: Bool, +q: R.Request, +d: B.Design, +n: Nat, +low: Plan, pos: Yes(Nat.is_lt(0n, n)), w: Works(q, d, n),
    floor: Floor(Works, q, low), +e: {wins(Plan{area(d), n}, low) == b : Bool}) -> Verdict(Works, q):
  match b:
    case True{}:
      Inl{(d, (n, (pos, (w, +r => +c => +pc => x =>
        beats_trans(Plan{area(d), n}, low, Plan{area(r), c}, wins_true(Plan{area(d), n}, low, e), floor(r, c, pc, x))))))}
    case False{}:
      Inr{Inl{(d, (n, (low, (pos, (w, (floor, e))))))}}

def used_pos(r: Row, +K: Nat, pk: Yes(Nat.is_lt(0n, K))) -> Yes(Nat.is_lt(0n, times_used(r, K))):
  match r:
    case Row{+less, a}:
      ceil_pos(K, less, pk)

def with_print(-Works: Rule(), +q: R.Request, +r: Row, +low: Plan, pk: Yes(Nat.is_lt(0n, units(q))), s: Served(Works, q, r), floor: Floor(Works, q, low)) ->
    Verdict(Works, q):
  (+d, rest) = s
  (e, w) = rest
  judged(Works, wins(Plan{area(d), times_used(r, units(q))}, low), q, d, times_used(r, units(q)), low,
    used_pos(r, units(q), pk), w, floor, {==})

def with_table(-Works: Rule(), +q: R.Request, rows: +List<Row>, +low: Plan, pk: Yes(Nat.is_lt(0n, units(q))), serve: Chosen(Works, q, rows),
    floor: Floor(Works, q, low)) -> Verdict(Works, q):
  match rows:
    case Nil{}:
      Inr{Inr{Inl{(low, floor)}}}
    case Con{+r, +t}:
      +got = choose(t, units(q), r)
      with_print(Works, q, got, low, pk, serve, floor)

# Nothing wanted, or too little for it
# ------------------------------------

def both_l(a: Bool, -b: Bool, e: Yes(Bool.and(a, b))) -> Yes(a):
  match a:
    case False{}:
      e
    case True{}:
      {==}

def both_r(a: Bool, -b: Bool, e: Yes(Bool.and(a, b))) -> Yes(b):
  match a:
    case False{}:
      Empty.absurd(Yes(b), A.false_true(e))
    case True{}:
      e

# No copies score 0: nothing is better.
def blank_go(+b: Nat, +m: Nat, z: {Obj.weight(b, m, 0n) == 0n : Nat} | Yes(Nat.is_lt(0n, Obj.weight(b, m, 0n))),
    o: Yes(Nat.is_lt(0n, m)) | {0n == m : Nat}) -> Beats(Plan{0n, 0n}, Plan{b, m}):
  match z:
    case Inr{lt}:
      Inl{lt}
    case Inl{e}:
      match o:
        case Inl{pos}:
          Inr{(Equal.sym(Nat, Obj.weight(b, m, 0n), 0n, e), Inl{pos})}
        case Inr{no}:
          Inr{(Equal.sym(Nat, Obj.weight(b, m, 0n), 0n, e), Inr{(no, {==})})}

def zero_or(x: Nat) -> {x == 0n : Nat} | Yes(Nat.is_lt(0n, x)):
  match x:
    case 0n:
      Inl{{==}}
    case 1n+p:
      Inr{{==}}

def pos_or(x: Nat) -> Yes(Nat.is_lt(0n, x)) | {0n == x : Nat}:
  match x:
    case 0n:
      Inr{{==}}
    case 1n+p:
      Inl{{==}}

law blank_least:
  for +p: Plan
  Beats(Plan{0n, 0n}, p)

def blank_least(p):
  match p:
    case Plan{+b, +m}:
      blank_go(b, m, zero_or(Obj.weight(b, m, 0n)), pos_or(m))

def blank(-Works: Rule(), +q: R.Request, none: L.answers(q, L.Blank{})) -> Blank(Works, q):
  (none, +e => +c => pc => w => blank_least(Plan{area(e), c}))

# No print makes more silicon than its coal, or half its sand, allows.
law starved:
  for -Works: Rule()
  for strict: Stricter(Works)
  for +q: R.Request
  for short: Supply.Short(q)
  Unserved(Works, q)

def starved(Works, strict, q, short):
  +d => +n => w => Y.starved(q, short, d, n, strict(q, d, n, w))

# The theorem
# -----------

# What is left when q wants something and has the coal and sand.
def supplied(-Works: Rule(), b1: Bool, b2: Bool, +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, strict: Stricter(Works),
    serve: Y.Wants(ask(a, p, c, s)) -> Supply.Fits(ask(a, p, c, s)) -> Verdict(Works, ask(a, p, c, s)),
    e1: {R.is_le(R.Rate{1n+a, p}, c) == b1 : Bool}, e2: {R.is_le(R.scale(2n, R.Rate{1n+a, p}), s) == b2 : Bool}) -> Verdict(Works, ask(a, p, c, s)):
  match b1 b2:
    case True{} True{}:
      serve({==}, (e1, e2))
    case False{} _:
      Inr{Inr{Inr{Inl{starved(Works, strict, ask(a, p, c, s), Inl{e1})}}}}
    case True{} False{}:
      Inr{Inr{Inr{Inl{starved(Works, strict, ask(a, p, c, s), Inr{e2})}}}}

def sorted(-Works: Rule(), strict: Stricter(Works), +q: R.Request, serve: Y.Wants(q) -> Supply.Fits(q) -> Verdict(Works, q)) -> Verdict(Works, q):
  match q:
    case R.Request{R.Rate{0n, +p}, +c, +s}:
      Inr{Inr{Inr{Inr{blank(Works, R.Request{R.Rate{0n, p}, c, s}, {==})}}}}
    case R.Request{R.Rate{1n++a, +p}, +c, +s}:
      supplied(Works, R.is_le(R.Rate{1n+a, p}, c), R.is_le(R.scale(2n, R.Rate{1n+a, p}), s), a, p, c, s, strict, serve, {==}, {==})

def units_pos(q: R.Request, want: Y.Wants(q)) -> Yes(Nat.is_lt(0n, units(q))):
  match q:
    case R.Request{R.Rate{0n, p}, c, s}:
      {==}
    case R.Request{R.Rate{1n++a, +p}, c, s}:
      ceil_pos(Nat.mul(1n+a, 20n), thrice(p), {==})

def floor_for(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))),
    -Works: Rule(), q: R.Request, want: Y.Wants(q), size: Size(Works, limit)) -> Floor(Works, q, lowest(~limit, needed(q))):
  match q:
    case R.Request{R.Rate{0n, p}, c, s}:
      Empty.absurd(Floor(Works, R.Request{R.Rate{0n, p}, c, s}, lowest(~limit, needed(R.Request{R.Rate{0n, p}, c, s}))), A.false_true(want))
    case R.Request{R.Rate{1n++a, +p}, +c, +s}:
      floor_holds(~limit, ~least, Works, a, p, c, s, size)

# For every request: the verdict, computed. rows is the table of known prints,
# which may be empty and may differ per request. The chosen print has to serve q
# only if q wants something: no design is legal for a request of nothing
# (Table.idle_never), so for that the argument could not be given.
def answer(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))),
    -Works: Rule(), strict: Stricter(Works), size: Size(Works, limit), +q: R.Request, rows: +List<Row>,
    serve: Y.Wants(q) -> Supply.Fits(q) -> Chosen(Works, q, rows)) -> Verdict(Works, q):
  sorted(Works, strict, q, +want => fit =>
    with_table(Works, q, rows, lowest(~limit, needed(q)), units_pos(q, want), serve(want, fit), floor_for(~limit, ~least, Works, q, want, size)))

# The limits for q itself
# -----------------------

# What serves q in n copies covers at least a tiles. This is about q alone, and
# not about other requests that need as many smelters.
def Area(-Works: Rule(), +q: R.Request, +n: Nat, +a: Nat) -> Type:
  @d:B.Design -> Works(q, d, n) -> Yes(Nat.is_le(a, area(d)))

# What serves q in n copies does not beat best.
def Room(-Works: Rule(), +q: R.Request, +best: Plan, +n: Nat) -> Type:
  @d:B.Design -> Works(q, d, n) -> Beats(best, Plan{area(d), n})

# An area is enough if best wins against it. The test is computed.
def room_of(-Works: Rule(), +q: R.Request, +best: Plan, +n: Nat, +a: Nat, +e: Yes(wins(best, Plan{a, n})), big: Area(Works, q, n, a)) ->
    Room(Works, q, best, n):
  +d => w => beats_trans(best, Plan{a, n}, Plan{area(d), n}, wins_true(best, Plan{a, n}, e), bigger(a, area(d), n, big(d, w)))

# The proved limit does not settle rivals in 1 + k copies.
def open(~limit: Nat -> Nat, +best: Plan, +K: Nat, +k: Nat) -> Bool:
  Bool.not(wins(best, Plan{limit(ceil(K, k)), 1n+k}))

# A Room for each number of copies that is open, and for no other.
def Rooms(~limit: Nat -> Nat, -Works: Rule(), +q: R.Request, +best: Plan) -> Type:
  @k:Nat -> Yes(open(~limit, best, needed(q), k)) -> Room(Works, q, best, 1n+k)

def closed(~limit: Nat -> Nat, -Works: Rule(), b: Bool, +a: Nat, +p: Nat, +cb: R.Rate, +sb: R.Rate, size: Size(Works, limit), +best: Plan,
    rooms: Rooms(~limit, Works, ask(a, p, cb, sb), best), +d: B.Design, +k: Nat, w: Works(ask(a, p, cb, sb), d, 1n+k),
    +e: {wins(best, Plan{limit(ceil(needed(ask(a, p, cb, sb)), k)), 1n+k}) == b : Bool}) -> Beats(best, Plan{area(d), 1n+k}):
  match b:
    case True{}:
      +j = {ceil(needed(ask(a, p, cb, sb)), k) : Nat}
      beats_trans(best, Plan{limit(j), 1n+k}, Plan{area(d), 1n+k}, wins_true(best, Plan{limit(j), 1n+k}, e),
        bigger(limit(j), area(d), 1n+k,
          (%share_exact(a, p, cb, sb, k) : Yes(Nat.is_le(limit(_), area(d)))
           size(ask(a, p, cb, sb), d, 1n+k, {==}, {==}, w))))
    case False{}:
      rooms(k, (%Equal.sym(Bool, wins(best, Plan{limit(ceil(needed(ask(a, p, cb, sb)), k)), 1n+k}), False{}, e) : Yes(Bool.not(_)); {==}), d, w)

def rooms_go(~limit: Nat -> Nat, -Works: Rule(), +a: Nat, +p: Nat, +cb: R.Rate, +sb: R.Rate, size: Size(Works, limit), +best: Plan,
    rooms: Rooms(~limit, Works, ask(a, p, cb, sb), best), +d: B.Design, c: Nat, pc: Yes(Nat.is_lt(0n, c)), w: Works(ask(a, p, cb, sb), d, c)) ->
    Beats(best, Plan{area(d), c}):
  match c:
    case 0n:
      Empty.absurd(Beats(best, Plan{area(d), 0n}), A.false_true(pc))
    case 1n++k:
      closed(~limit, Works, wins(best, Plan{limit(ceil(needed(ask(a, p, cb, sb)), k)), 1n+k}), a, p, cb, sb, size, best, rooms, d, k, w, {==})

# With its Rooms, nothing that serves q beats best.
law floor_rooms:
  for ~limit: Nat -> Nat
  for -Works: Rule()
  for q: R.Request
  for want: Y.Wants(q)
  for size: Size(Works, limit)
  for +best: Plan
  for rooms: Rooms(~limit, Works, q, best)
  Floor(Works, q, best)

def floor_rooms(limit, Works, q, want, size, best, rooms):
  match q:
    case R.Request{R.Rate{0n, p}, c, s}:
      Empty.absurd(Floor(Works, R.Request{R.Rate{0n, p}, c, s}, best), A.false_true(want))
    case R.Request{R.Rate{1n++a, +p}, +c, +s}:
      +d => +n => pn => w => rooms_go(~limit, Works, a, p, c, s, size, best, rooms, d, n, pn, w)

# The print of a row, once nothing beats its plan.
def certain_row(-Works: Rule(), +q: R.Request, +r: Row, pk: Yes(Nat.is_lt(0n, units(q))), s: Served(Works, q, r),
    floor: Floor(Works, q, offer(r, units(q)))) -> Certain(Works, q):
  (+d, rest) = s
  (+same, w) = rest
  (d, (times_used(r, units(q)), (used_pos(r, units(q), pk), (w,
    %Equal.sym(Nat, area(d), tiles(r), same) : Floor(Works, q, Plan{_, times_used(r, units(q))})
    floor))))

# Cost
# ----
#
# Certain is about score and copies only. A rival with the same score and
# copies has the same area, so what cost still needs is the least cost of a
# print of that one area.

def Cheapest(-Works: Rule(), +q: R.Request, +a: Nat, +n: Nat, +c: Nat) -> Type:
  @e:B.Design -> Works(q, e, n) -> {area(e) == a : Nat} -> Yes(Nat.is_le(c, cost(e)))

# Equal weights in equal copies are equal areas.
def same_area(+a: Nat, +b: Nat, +n: Nat, pn: Yes(Nat.is_lt(0n, n)), +e: {Obj.weight(a, n, n) == Obj.weight(b, n, n) : Nat}) -> {a == b : Nat}:
  +pn2 = pn
  +pl = A.mul_pos(n, Nat.pow(6n, A.pred(n)), pn2, Obj.pow_pos(5n, A.pred(n)))
  +pd = Obj.den_pos(n)
  A.le_antisym(a, b,
    Obj.cancel_le(a, b, Obj.lead(n), pl, Obj.cancel_le(Obj.num(a, n), Obj.num(b, n), Obj.den(n), pd,
      A.le_of_eq(Obj.weight(a, n, n), Obj.weight(b, n, n), e))),
    Obj.cancel_le(b, a, Obj.lead(n), pl, Obj.cancel_le(Obj.num(b, n), Obj.num(a, n), Obj.den(n), pd,
      Obj.le_of_eq_sym(Obj.weight(a, n, n), Obj.weight(b, n, n), e))))

def cost_go(-Works: Rule(), +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +e: B.Design, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), cheap: Cheapest(Works, q, a, n, c),
    w: Works(q, e, k), h: Beats(Plan{a, n}, Plan{area(e), k})) ->
    Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))):
  match h:
    case Inl{lt}:
      Inl{lt}
    case Inr{(+eq, few)}:
      match few:
        case Inl{lt}:
          Inr{(eq, Inl{lt})}
        case Inr{(+same, z)}:
          +ea = {same_area(a, area(e), n, pn, (%Equal.sym(Nat, n, k, same) : {Obj.weight(a, n, _) == Obj.weight(area(e), _, n) : Nat}; eq)) : {a == area(e) : Nat}}
          Inr{(eq, Inr{(same,
            (%same : Yes(Nat.is_le(Nat.mul(n, c), Nat.mul(_, cost(e))))
             A.mul_le_mul_l(n, c, cost(e),
               cheap(e, (%Equal.sym(Nat, n, k, same) : Works(q, e, _); w), Equal.sym(Nat, a, area(e), ea)))))})}

def cost_if(-Works: Rule(), b: Bool, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +e: B.Design, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), +pk: Yes(Nat.is_lt(0n, k)),
    cheap: Cheapest(Works, q, a, n, c), floor: Floor(Works, q, Plan{a, n}), w: Works(q, e, k), +t: {wins(Plan{a, n}, Plan{area(e), k}) == b : Bool}) ->
    Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))):
  match b:
    case True{}:
      cost_go(Works, q, a, n, c, e, k, pn, cheap, w, wins_true(Plan{a, n}, Plan{area(e), k}, t))
    case False{}:
      Empty.absurd(Obj.no_worse(a, n, Nat.mul(n, c), area(e), k, Nat.mul(k, cost(e))),
        second(Beats(Plan{area(e), k}, Plan{a, n}), Beats(Plan{a, n}, Plan{area(e), k}) -> Empty,
          wins_false(Plan{a, n}, Plan{area(e), k}, t))(floor(e, k, pk, w)))

# The whole order: with a limit on the cost of a print of the winning area, a
# certain answer is best in score, copies and total cost.
law with_cost:
  for -Works: Rule()
  for +q: R.Request
  for +d: B.Design
  for +n: Nat
  for +pn: Yes(Nat.is_lt(0n, n))
  for floor: Floor(Works, q, Plan{area(d), n})
  for cheap: Cheapest(Works, q, area(d), n, cost(d))
  @e:B.Design -> @k:Nat -> Yes(Nat.is_lt(0n, k)) -> Works(q, e, k) ->
    Obj.no_worse(area(d), n, Nat.mul(n, cost(d)), area(e), k, Nat.mul(k, cost(e)))

def with_cost(Works, q, d, n, pn, floor, cheap):
  +e => +k => +pk => w => cost_if(Works, wins(Plan{area(d), n}, Plan{area(e), k}), q, area(d), n, cost(d), e, k, pn, pk, cheap, floor, w, {==})

# The score grows without limit in both m and c: against a print of a tiles in
# n copies, a pair with more than span(a, n) smelters or copies loses. Any limit
# of at least one tile a smelter will do.
law outside:
  for +a: Nat
  for +n: Nat
  for +m: Nat
  for +c: Nat
  for +b: Nat
  for tile: Yes(Nat.is_le(m, b))
  for pm: Yes(Nat.is_lt(0n, m))
  for pc: Yes(Nat.is_lt(0n, c))
  for out: Yes(Nat.is_lt(Obj.span(a, n), m)) | Yes(Nat.is_lt(Obj.span(a, n), c))
  Beats(Plan{a, n}, Plan{b, c})

def outside_side(-k: Nat, +m: Nat, +c: Nat, +b: Nat, tile: Yes(Nat.is_le(m, b)), +kk: Nat,
    out: Yes(Nat.is_lt(kk, m)) | Yes(Nat.is_lt(kk, c))) -> Yes(Nat.is_lt(kk, b)) | Yes(Nat.is_lt(kk, c)):
  match out:
    case Inl{lt}:
      Inl{A.lt_le_trans(kk, m, b, lt, tile)}
    case Inr{lt}:
      Inr{lt}

def outside(a, n, m, c, b, tile, pm, pc, out):
  +t = tile
  Obj.escape(a, n, 0n, b, c, 0n, Obj.span(a, n), A.lt_le_trans(0n, m, b, pm, t), pc, A.le_refl(Obj.span(a, n)),
    outside_side(0n, m, c, b, t, Obj.span(a, n), out))

# The limits in use
# -----------------

# 4m + 3 + ceil((m + 1) / 14)
def counted(m: Nat) -> Nat:
  +k = m
  Nat.add(Nat.add(Nat.mul(4n, k), 3n), ceil(1n+k, 13n))

def ceil_rises(+x: Nat, +k: Nat) -> Yes(Nat.is_le(ceil(x, k), ceil(1n+x, k))):
  ceil_least(x, k, ceil(1n+x, k),
    A.le_trans(x, 1n+x, Nat.mul(ceil(1n+x, k), 1n+k), A.le_succ(x), ceil_enough(1n+x, k)))

def counted_rises(m: Nat) -> Yes(Nat.is_le(counted(m), counted(1n+m))):
  +k = m
  A.add_le_add(Nat.add(Nat.mul(4n, k), 3n), Nat.add(Nat.mul(4n, 1n+k), 3n), ceil(1n+k, 13n), ceil(2n+k, 13n),
    A.add_le_add_r(Nat.mul(4n, k), Nat.mul(4n, 1n+k), 3n, A.mul_le_mul_l(4n, k, 1n+k, A.le_succ(k))),
    ceil_rises(1n+k, 13n))

# What the searches found for exactly m smelters, and the counting law above 8.
# It does not rise: 42 tiles at 8, 40 at 9. It need not.
def searched(m: Nat) -> Nat:
  match m:
    case 0n:
      0n
    case 1n:
      8n
    case 2n:
      12n
    case 3n:
      18n
    case 4n:
      24n
    case 5n:
      28n
    case 6n:
      32n
    case 7n:
      40n
    case 8n:
      42n
    case 9n+k:
      counted(9n+k)

def counted_least(m: Nat) -> Yes(Nat.is_le(counted(1n), counted(1n+m))):
  +k = m
  rises_le(~counted, ~counted_rises, 1n, 1n+k, A.zero_le(k))

def searched_least(m: Nat) -> Yes(Nat.is_le(searched(1n), searched(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n+k:
      counted_least(8n+k)

# The rule of model/Law.bend, and nothing more.
def loose(q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  L.works(a, b, c)

# Law.works lets one block be two ports, a sorter that takes coal and sand or
# hands out silicon too. The 3 in counted is three port blocks, so it needs a
# rule that keeps them apart.
def spread(q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  L.works(a, b, c) & Yes(Pf.ports_differ(b))

def loose_strict() -> Stricter(loose):
  q => d => n => w => w

def legal_part(-q: R.Request, -d: B.Design, -n: Nat, w: L.works(q, d, n) & Yes(Pf.ports_differ(d))) -> L.works(q, d, n):
  (yes, apart) = w
  yes

def spread_strict() -> Stricter(spread):
  q => d => n => w => legal_part(q, d, n, w)

# 4m + 2 + ceil((m + 1) / 14): one block may be two of the ports.
def shared(m: Nat) -> Nat:
  +k = m
  Nat.add(Nat.add(Nat.mul(4n, k), 2n), ceil(1n+k, 13n))

def shared_rises(m: Nat) -> Yes(Nat.is_le(shared(m), shared(1n+m))):
  +k = m
  A.add_le_add(Nat.add(Nat.mul(4n, k), 2n), Nat.add(Nat.mul(4n, 1n+k), 2n), ceil(1n+k, 13n), ceil(2n+k, 13n),
    A.add_le_add_r(Nat.mul(4n, k), Nat.mul(4n, 1n+k), 2n, A.mul_le_mul_l(4n, k, 1n+k, A.le_succ(k))),
    ceil_rises(1n+k, 13n))

# The same, with 7 and 11 raised to 8 and 12: a smelter takes two rows and two
# columns, and 7 and 11 are prime.
def tight(m: Nat) -> Nat:
  match m:
    case 0n:
      3n
    case 1n:
      8n
    case 2n:
      12n
    case 3n+k:
      shared(3n+k)

def tight_rises(m: Nat) -> Yes(Nat.is_le(tight(m), tight(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n+k:
      shared_rises(3n+k)

def tight_least(m: Nat) -> Yes(Nat.is_le(tight(1n), tight(1n+m))):
  +k = m
  rises_le(~tight, ~tight_rises, 1n, 1n+k, A.zero_le(k))

# These limits hold
# -----------------

# PortFacts.bend has its own text for powered, area and the least nodes.
def lit_same(ps: +List<B.Part>) -> {Pf.lit_ovens(ps) == Y.lit_ovens(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Track{speed, armored, rot, front, aligned}, r}:
      lit_same(r)
    case Con{B.Oven{True{}, gain, full, near}, r}:
      Equal.cong(Nat, Nat, x => 1n+x, Pf.lit_ovens(r), Y.lit_ovens(r), lit_same(r))
    case Con{B.Oven{False{}, gain, full, near}, r}:
      lit_same(r)
    case Con{B.Hub{near}, r}:
      lit_same(r)
    case Con{B.Cross{near}, r}:
      lit_same(r)
    case Con{B.Span{phase, powered, to, open, ways}, r}:
      lit_same(r)
    case Con{B.Gate{kind, set, near}, r}:
      lit_same(r)
    case Con{B.Lifter{set, unit, full}, r}:
      lit_same(r)
    case Con{B.Stack{dock, front, near}, r}:
      lit_same(r)
    case Con{B.Sink{}, r}:
      lit_same(r)
    case Con{B.Fixed{}, r}:
      lit_same(r)

def plant_same(p: B.Plant) -> {Pf.lit_plant(p) == Y.lit_plant(p) : Nat}:
  match p:
    case B.Plant{parts, feeds}:
      lit_same(parts)

law powered_same:
  for +d: B.Design
  {Pf.powered(d) == Y.powered(d) : Nat}

def powered_same(d):
  plant_same(B.compile(B.job(d)))

def box_same(b: B.Bounds) -> {Pf.area_of(b) == area_of(b) : Nat}:
  match b:
    case B.Bounds{l, d, r, u}:
      {==}

law area_same:
  for d: B.Design
  {Pf.area(d) == area(d) : Nat}

def area_same(d):
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      box_same(B.bounds(tiles))

law poles_same:
  for +m: Nat
  {Ft.poles(m) == ceil(1n+m, 13n) : Nat}

def poles_same(m):
  A.le_antisym(Ft.poles(m), ceil(1n+m, 13n),
    Ft.groups_le(1n+m, 13n, 0n, ceil(1n+m, 13n),
      (%Equal.sym(Nat, Nat.add(Nat.mul(ceil(1n+m, 13n), 14n), 0n), Nat.mul(ceil(1n+m, 13n), 14n), A.add_zero(Nat.mul(ceil(1n+m, 13n), 14n))) :
          Yes(Nat.is_le(1n+m, _))
       ceil_enough(1n+m, 13n))),
    ceil_least(1n+m, 13n, Ft.poles(m), Pf.poles_enough(m)))

# PortFacts' limit with p port blocks, in the words used here.
def limit_same(+m: Nat, +p: Nat) -> {Pf.floor(m, p) == Nat.add(Nat.add(Nat.mul(4n, m), p), ceil(1n+m, 13n)) : Nat}:
  %poles_same(m) : {Pf.floor(m, p) == Nat.add(Nat.add(Nat.mul(4n, m), p), _) : Nat}
  Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(4n, m), p), Ft.poles(m)), Pf.floor(m, p), A.add_assoc(Nat.mul(4n, m), p, Ft.poles(m)))

def moved(+d: B.Design, +p: Nat, h: Yes(Nat.is_le(Pf.floor(Pf.powered(d), p), Pf.area(d)))) ->
    Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, Y.powered(d)), p), ceil(1n+Y.powered(d), 13n)), area(d))):
  %limit_same(Y.powered(d), p) : Yes(Nat.is_le(_, area(d)))
  %powered_same(d) : Yes(Nat.is_le(Pf.floor(_, p), area(d)))
  %area_same(d) : Yes(Nat.is_le(Pf.floor(Pf.powered(d), p), _))
  h

def lit_back(+d: B.Design, pm: Yes(Nat.is_lt(0n, Y.powered(d)))) -> Yes(Nat.is_lt(0n, Pf.powered(d))):
  %Equal.sym(Nat, Pf.powered(d), Y.powered(d), powered_same(d)) : Yes(Nat.is_lt(0n, _))
  pm

# Every design that serves a request that wants something.
law shared_power:
  Power(loose, shared)

def shared_power():
  +q => +d => +n => want => pn => pm => w => moved(d, 2n, Pf.floor_shared(q, d, n, lit_back(d, pm), w))

def spread_go(+q: R.Request, +d: B.Design, +n: Nat, +pm: Yes(Nat.is_lt(0n, Pf.powered(d))), w: spread(q, d, n)) ->
    Yes(Nat.is_le(Pf.floor(Pf.powered(d), 3n), Pf.area(d))):
  (yes, +differ) = w
  Pf.floor_differ(q, d, n, pm, differ, yes)

# Every such design in which no block is two ports.
law counted_power:
  Power(spread, counted)

def counted_power():
  +q => +d => +n => want => pn => pm => w => moved(d, 3n, spread_go(q, d, n, lit_back(d, pm), w))

def past_two(+l: Nat, +r: Nat, h: Yes(Nat.is_le(2n+l, r))) -> Yes(Nat.is_le(2n, Nat.sub(r, l))):
  match l r:
    case 0n 0n:
      h
    case 0n 1n+s:
      h
    case 1n++p 0n:
      h
    case 1n++p 1n++s:
      past_two(p, s, h)

# A box that holds a smelter has two rows and two columns.
def box_two(b: B.Bounds, x: Yes(Nat.is_le(2n+Pf.lo(Pl.X{}, b), Pf.hi(Pl.X{}, b))), y: Yes(Nat.is_le(2n+Pf.lo(Pl.Y{}, b), Pf.hi(Pl.Y{}, b)))) ->
    &w:Nat -> &h:Nat -> {Nat.mul(w, h) == area_of(b) : Nat} & (Yes(Nat.is_le(2n, w)) & Yes(Nat.is_le(2n, h))):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      (Nat.sub(r, l), (Nat.sub(u, d), ({==}, (past_two(l, r, x), past_two(d, u, y)))))

def Sides(+d: B.Design) -> Type:
  &w:Nat -> &h:Nat -> {Nat.mul(w, h) == area(d) : Nat} & (Yes(Nat.is_le(2n, w)) & Yes(Nat.is_le(2n, h)))

def sides_of(+d: B.Design, q: R.Request, ok: Yes(B.legal(d, q))) -> Sides(d):
  match d q:
    case B.Design{B.Layout{+wide, +high, +ts}, +ins, +outs, +grid} R.Request{+w, +c, +s}:
      +b = {B.bounds(ts) : B.Bounds}
      +t3 = {Bool.and(B.some_outlet(outs), Bool.and(B.inlets_ok(ins, ts, b), Bool.and(B.outlets_ok(outs, ts, b),
        Bool.and(R.is_le(P.total(ins, M.Coal{}), c), Bool.and(R.is_le(P.total(ins, M.Sand{}), s),
        Bool.and(B.minimal(B.inlets_of(ins, M.Coal{}), c), Bool.and(B.minimal(B.inlets_of(ins, M.Sand{}), s),
        Bool.and(B.some_link(grid), Bool.and(P.distinct(grid), B.all_nodes(grid, ts)))))))))) : Bool}
      +t2 = {Bool.and(Nat.is_lt(0n, B.smelters(ts)), t3) : Bool}
      +k = {(%Pf.smelters_are(ts) : Yes(Nat.is_lt(0n, _))
        both_l(Nat.is_lt(0n, B.smelters(ts)), t3, both_r(B.box_ok(b), t2,
          both_r(B.placed(B.Design{B.Layout{wide, high, ts}, ins, outs, grid}), Bool.and(B.box_ok(b), t2), ok)))) :
        Yes(Nat.is_lt(0n, Pf.smelter_count(ts)))}
      box_two(b,
        Pf.roomy(ts, Pl.X{}, Pf.lo(Pl.X{}, b), Pf.hi(Pl.X{}, b), Pf.box_floor(ts, Pl.X{}), Pf.box_roof(ts, Pl.X{}), k),
        Pf.roomy(ts, Pl.Y{}, Pf.lo(Pl.Y{}, b), Pf.hi(Pl.Y{}, b), Pf.box_floor(ts, Pl.Y{}), Pf.box_roof(ts, Pl.Y{}), k))

# w h is not 7 with w and h at least 2, and not 11.
def not_seven(+w: Nat, +h: Nat, x: Yes(Nat.is_le(2n, w)), y: Yes(Nat.is_le(2n, h)), z: Yes(Nat.is_le(7n, Nat.mul(w, h)))) ->
    Yes(Nat.is_le(8n, Nat.mul(w, h))):
  match w h:
    case 0n _:
      Empty.absurd(Yes(Nat.is_le(8n, Nat.mul(0n, h))), A.false_true(x))
    case 1n _:
      Empty.absurd(Yes(Nat.is_le(8n, Nat.mul(1n, h))), A.false_true(x))
    case 2n++i 0n:
      Empty.absurd(Yes(Nat.is_le(8n, Nat.mul(2n+i, 0n))), A.false_true(y))
    case 2n++i 1n:
      Empty.absurd(Yes(Nat.is_le(8n, Nat.mul(2n+i, 1n))), A.false_true(y))
    case 2n 2n:
      z
    case 2n 3n:
      z
    case 3n 2n:
      z
    case 3n 3n++j:
      A.le_trans(8n, 9n, Nat.mul(3n, 3n+j), {==}, A.mul_le_mul(3n, 3n, 3n, 3n+j, {==}, A.zero_le(j)))
    case 2n 4n++j:
      A.mul_le_mul(2n, 2n, 4n, 4n+j, {==}, A.zero_le(j))
    case 4n++i 2n++j:
      A.mul_le_mul(4n, 4n+i, 2n, 2n+j, A.zero_le(i), A.zero_le(j))

def not_eleven(+w: Nat, +h: Nat, x: Yes(Nat.is_le(2n, w)), y: Yes(Nat.is_le(2n, h)), z: Yes(Nat.is_le(11n, Nat.mul(w, h)))) ->
    Yes(Nat.is_le(12n, Nat.mul(w, h))):
  match w h:
    case 0n _:
      Empty.absurd(Yes(Nat.is_le(12n, Nat.mul(0n, h))), A.false_true(x))
    case 1n _:
      Empty.absurd(Yes(Nat.is_le(12n, Nat.mul(1n, h))), A.false_true(x))
    case 2n++i 0n:
      Empty.absurd(Yes(Nat.is_le(12n, Nat.mul(2n+i, 0n))), A.false_true(y))
    case 2n++i 1n:
      Empty.absurd(Yes(Nat.is_le(12n, Nat.mul(2n+i, 1n))), A.false_true(y))
    case 2n 2n:
      z
    case 2n 3n:
      z
    case 2n 4n:
      z
    case 2n 5n:
      z
    case 2n 6n++j:
      A.mul_le_mul(2n, 2n, 6n, 6n+j, {==}, A.zero_le(j))
    case 3n 2n:
      z
    case 3n 3n:
      z
    case 3n 4n++j:
      A.mul_le_mul(3n, 3n, 4n, 4n+j, {==}, A.zero_le(j))
    case 4n 2n:
      z
    case 4n 3n++j:
      A.mul_le_mul(4n, 4n, 3n, 3n+j, {==}, A.zero_le(j))
    case 5n 2n:
      z
    case 5n 3n++j:
      A.le_trans(12n, 15n, Nat.mul(5n, 3n+j), {==}, A.mul_le_mul(5n, 5n, 3n, 3n+j, {==}, A.zero_le(j)))
    case 6n++i 2n++j:
      A.mul_le_mul(6n, 6n+i, 2n, 2n+j, A.zero_le(i), A.zero_le(j))

def tight_go(m: Nat, +a: Nat, s: &w:Nat -> &h:Nat -> {Nat.mul(w, h) == a : Nat} & (Yes(Nat.is_le(2n, w)) & Yes(Nat.is_le(2n, h))),
    z: Yes(Nat.is_le(shared(m), a))) -> Yes(Nat.is_le(tight(m), a)):
  match m:
    case 0n:
      z
    case 1n:
      (+w, r) = s
      (+h, r) = r
      (+e, r) = r
      (x, y) = r
      %e : Yes(Nat.is_le(8n, _))
      not_seven(w, h, x, y, (%Equal.sym(Nat, Nat.mul(w, h), a, e) : Yes(Nat.is_le(7n, _))
        z))
    case 2n:
      (+w, r) = s
      (+h, r) = r
      (+e, r) = r
      (x, y) = r
      %e : Yes(Nat.is_le(12n, _))
      not_eleven(w, h, x, y, (%Equal.sym(Nat, Nat.mul(w, h), a, e) : Yes(Nat.is_le(11n, _))
        z))
    case 3n+k:
      z

# L.works is used for its legal part only, which may be used twice.
def tight_of(+q: R.Request, +d: B.Design, +n: Nat, +pm: Yes(Nat.is_lt(0n, Pf.powered(d))),
    +ok: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))) -> Yes(Nat.is_le(tight(Y.powered(d)), area(d))):
  tight_go(Y.powered(d), area(d), sides_of(d, M.split(q, Nat.sub(n, 1n)), ok),
    moved(d, 2n, Pf.second_law(d, Pf.laws(d, M.split(q, Nat.sub(n, 1n)), pm, ok))))

law tight_power:
  Power(loose, tight)

def tight_power():
  +q => +d => +n => want => pn => pm => w => tight_of(q, d, n, lit_back(d, pm), Pf.works_legal(q, d, n, w))

# So the limits hold for the smelters a copy's share needs.
law tight_size:
  Size(loose, tight)

def tight_size():
  by_share(~tight, ~tight_rises, loose, loose_strict(), tight_power())

law counted_size:
  Size(spread, counted)

def counted_size():
  by_share(~counted, ~counted_rises, spread, spread_strict(), counted_power())

# For every request, against every design in any number of copies that meets
# Law.works. The one argument: each print of the table meets Law.works, for a
# request whose coal and sand suffice. Table.prints is the table in use.
law best:
  for +q: R.Request
  for +rows: +List<Row>
  for serve: Y.Wants(q) -> Supply.Fits(q) -> Serves(loose, q, rows)
  Verdict(loose, q)

def best(q, rows, serve):
  answer(~tight, ~tight_least, loose, loose_strict(), tight_size(), q, rows, want => fit => chosen_of(loose, q, rows, serve(want, fit)))

# Against designs in which no block is two ports, the limit is one tile higher.
# The filed 9x6 and 10x6 prints have two outlets on one block, so Table.prints
# may not be passed here as it is.
law best_counted:
  for +q: R.Request
  for +rows: +List<Row>
  for serve: Y.Wants(q) -> Supply.Fits(q) -> Serves(spread, q, rows)
  Verdict(spread, q)

def best_counted(q, rows, serve):
  answer(~counted, ~counted_least, spread, spread_strict(), counted_size(), q, rows, want => fit => chosen_of(spread, q, rows, serve(want, fit)))

# For any stricter rule, with the searched limits for a share of 1 to 8 smelters.
# They hold only for rivals the searches cover: Works has to say so.
law best_searched:
  for -Works: Rule()
  for strict: Stricter(Works)
  for size: Size(Works, searched)
  for +q: R.Request
  for +rows: +List<Row>
  for serve: Y.Wants(q) -> Supply.Fits(q) -> Serves(Works, q, rows)
  Verdict(Works, q)

def best_searched(Works, strict, size, q, rows, serve):
  answer(~searched, ~searched_least, Works, strict, size, q, rows, want => fit => chosen_of(Works, q, rows, serve(want, fit)))

# The same decisions in numbers
# -----------------------------

# The largest rate of the chosen print and its plan for U units, the lowest
# possible plan, and whether they decide it.
type Grade is Data:
  Grade{sure: Bool, holds: Nat, plan: Plan, low: Plan}

def grade_row(r: Row, +U: Nat, +low: Plan) -> Grade:
  +s = r
  Grade{wins(offer(s, U), low), holds(s), offer(s, U), low}

def grade_with(rows: +List<Row>, +U: Nat, +low: Plan) -> Grade:
  match rows:
    case Nil{}:
      Grade{False{}, 0n, Plan{0n, 0n}, low}
    case Con{+r, t}:
      grade_row(choose(t, U, r), U, low)

def grade(~limit: Nat -> Nat, rows: +List<Row>, +U: Nat) -> Grade:
  grade_with(rows, U, lowest(~limit, ceil(U, 9n)))

# Certain from one full print
# ---------------------------

# A full print of 1 + j smelters is used ceil(K / (1 + j)) times if q needs K.
law full_used:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +j: Nat
  for +t: Nat
  {offer(row(1n+j, t), units(ask(a, p, c, s))) == Plan{t, ceil(needed(ask(a, p, c, s)), j)} : Plan}

def full_used(a, p, c, s, j, t):
  +U = {units(ask(a, p, c, s)) : Nat}
  %Equal.sym(Nat, needed(ask(a, p, c, s)), ceil(U, 9n), needed_units(a, p, c, s)) : {Plan{t, ceil(U, A.pred(Nat.mul(1n+j, 10n)))} == Plan{t, ceil(_, j)} : Plan}
  %Equal.sym(Nat, ceil(U, A.pred(Nat.mul(1n+j, 10n))), ceil(ceil(U, 9n), j), ceil_twice(U, 9n, j, A.pred(Nat.mul(1n+j, 10n)), {==})) :
    {Plan{t, _} == Plan{t, ceil(ceil(U, 9n), j)} : Plan}
  {==}

# If q needs K smelters and a full print of the table reaches the limit at K,
# the chosen print, which is no worse, is certain for q.
law certain_for:
  for ~limit: Nat -> Nat
  for ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m)))
  for -Works: Rule()
  for size: Size(Works, limit)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +best: Row
  for +rows: +List<Row>
  for +j: Nat
  for +t: Nat
  for i: Member(row(1n+j, t), best <> rows)
  for +K: Nat
  for +need: {needed(ask(a, p, c, s)) == K : Nat}
  for +e: Yes(wins(Plan{t, ceil(K, j)}, lowest(~limit, K)))
  for serve: Served(Works, ask(a, p, c, s), choose(rows, units(ask(a, p, c, s)), best))
  Certain(Works, ask(a, p, c, s))

def reaches(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))),
    -Works: Rule(), size: Size(Works, limit), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +best: Row, +rows: +List<Row>, +j: Nat, +t: Nat,
    i: Member(row(1n+j, t), best <> rows), +K: Nat, +need: {needed(ask(a, p, c, s)) == K : Nat}, +e: Yes(wins(Plan{t, ceil(K, j)}, lowest(~limit, K)))) ->
    Floor(Works, ask(a, p, c, s), offer(choose(rows, units(ask(a, p, c, s)), best), units(ask(a, p, c, s)))):
  +q = {ask(a, p, c, s) : R.Request}
  +low = {lowest(~limit, needed(ask(a, p, c, s))) : Plan}
  +got = {offer(choose(rows, units(ask(a, p, c, s)), best), units(ask(a, p, c, s))) : Plan}
  +one = {Plan{t, ceil(needed(ask(a, p, c, s)), j)} : Plan}
  first = {(%full_used(a, p, c, s, j, t) : Beats(got, _); choose_any(units(ask(a, p, c, s)), best, rows, row(1n+j, t), i)) :
    Beats(offer(choose(rows, units(ask(a, p, c, s)), best), units(ask(a, p, c, s))), Plan{t, ceil(needed(ask(a, p, c, s)), j)})}
  next = {wins_true(one, low, (%Equal.sym(Nat, needed(ask(a, p, c, s)), K, need) : Yes(wins(Plan{t, ceil(_, j)}, lowest(~limit, _))); e)) :
    Beats(Plan{t, ceil(needed(ask(a, p, c, s)), j)}, lowest(~limit, needed(ask(a, p, c, s))))}
  +d => +n => pn => w => beats_trans(got, one, Plan{area(d), n}, first,
    beats_trans(one, low, Plan{area(d), n}, next, rival(~limit, ~least, Works, a, p, c, s, size, d, n, pn, w)))

def certain_for(limit, least, Works, size, a, p, c, s, best, rows, j, t, i, K, need, e, serve):
  certain_row(Works, ask(a, p, c, s), choose(rows, units(ask(a, p, c, s)), best), units_pos(ask(a, p, c, s), {==}), serve,
    reaches(~limit, ~least, Works, size, a, p, c, s, best, rows, j, t, i, K, need, e))
