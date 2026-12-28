import Base

# Exact nonnegative rates: num / (1 + pred), so a zero denominator cannot be written.
type Rate is Data:
  Rate{num: Nat, pred: Nat}

def num(r: Rate) -> Nat:
  match r:
    case Rate{n, p}:
      n

def den(r: Rate) -> Nat:
  match r:
    case Rate{n, p}:
      1n+p

# Silicon wanted, and the coal and sand supply budgets, all in one time unit.
type Request is Data:
  Request{wanted: Rate, coal: Rate, sand: Rate}

# Cross products.
def is_eq(+a: Rate, +b: Rate) -> Bool:
  Nat.is_eq(Nat.mul(num(a), den(b)), Nat.mul(num(b), den(a)))

def is_le(+a: Rate, +b: Rate) -> Bool:
  Nat.is_le(Nat.mul(num(a), den(b)), Nat.mul(num(b), den(a)))

def Eq(a: Rate, b: Rate) -> Data:
  {Nat.mul(num(a), den(b)) == Nat.mul(num(b), den(a)) : Nat}

def Le(a: Rate, b: Rate) -> Data:
  {is_le(a, b) == True{} : Bool}

def add(a: Rate, b: Rate) -> Rate:
  match a b:
    case Rate{n, +p} Rate{m, +q}:
      Rate{Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p)), Nat.add(q, Nat.mul(p, 1n+q))}

def scale(k: Nat, r: Rate) -> Rate:
  match r:
    case Rate{n, p}:
      Rate{Nat.mul(k, n), p}

# Items per second to items per tick: divide by 60.
def per_tick(r: Rate) -> Rate:
  match r:
    case Rate{n, +p}:
      Rate{n, Nat.add(p, Nat.mul(59n, 1n+p))}

# Local Nat facts.

def NatLe(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}

def IsFalse(b: Bool) -> Type:
  match b:
    case True{}:
      Empty
    case False{}:
      Unit

def clash(e: {False{} == True{} : Bool}) -> Empty:
  %e : IsFalse(_)
  Unit{}

def explode(-A: Type, e: Empty) -> A:
  match e:

def add_zero(a: Nat) -> {Nat.add(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(p, 0n), p, add_zero(p))

def add_succ(a: Nat, +b: Nat) -> {Nat.add(a, 1n+b) == 1n+Nat.add(a, b) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(p, 1n+b), 1n+Nat.add(p, b), add_succ(p, b))

def add_comm(a: Nat, +b: Nat) -> {Nat.add(a, b) == Nat.add(b, a) : Nat}:
  match a:
    case 0n:
      Equal.sym(Nat, Nat.add(b, 0n), b, add_zero(b))
    case 1n++p:
      Equal.trans(Nat, 1n+Nat.add(p, b), 1n+Nat.add(b, p), Nat.add(b, 1n+p),
        Equal.cong(Nat, Nat, n => 1n+n, Nat.add(p, b), Nat.add(b, p), add_comm(p, b)),
        Equal.sym(Nat, Nat.add(b, 1n+p), 1n+Nat.add(b, p), add_succ(b, p)))

def add_assoc(a: Nat, +b: Nat, +c: Nat) ->
    {Nat.add(Nat.add(a, b), c) == Nat.add(a, Nat.add(b, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(Nat.add(p, b), c),
        Nat.add(p, Nat.add(b, c)), add_assoc(p, b, c))

def add_swap(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}:
  Equal.trans(Nat, Nat.add(a, Nat.add(b, c)), Nat.add(Nat.add(a, b), c), Nat.add(b, Nat.add(a, c)),
    Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), add_assoc(a, b, c)),
    Equal.trans(Nat, Nat.add(Nat.add(a, b), c), Nat.add(Nat.add(b, a), c), Nat.add(b, Nat.add(a, c)),
      Equal.cong(Nat, Nat, n => Nat.add(n, c), Nat.add(a, b), Nat.add(b, a), add_comm(a, b)),
      add_assoc(b, a, c)))

def mul_zero(a: Nat) -> {Nat.mul(a, 0n) == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      mul_zero(p)

def mul_succ(a: Nat, +b: Nat) -> {Nat.mul(a, 1n+b) == Nat.add(a, Nat.mul(a, b)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(b, Nat.mul(p, 1n+b)),
        Nat.add(p, Nat.add(b, Nat.mul(p, b))),
        Equal.trans(Nat, Nat.add(b, Nat.mul(p, 1n+b)), Nat.add(b, Nat.add(p, Nat.mul(p, b))),
          Nat.add(p, Nat.add(b, Nat.mul(p, b))),
          Equal.cong(Nat, Nat, n => Nat.add(b, n), Nat.mul(p, 1n+b),
            Nat.add(p, Nat.mul(p, b)), mul_succ(p, b)),
          add_swap(b, p, Nat.mul(p, b))))

def mul_comm(a: Nat, +b: Nat) -> {Nat.mul(a, b) == Nat.mul(b, a) : Nat}:
  match a:
    case 0n:
      Equal.sym(Nat, Nat.mul(b, 0n), 0n, mul_zero(b))
    case 1n++p:
      Equal.trans(Nat, Nat.add(b, Nat.mul(p, b)), Nat.add(b, Nat.mul(b, p)), Nat.mul(b, 1n+p),
        Equal.cong(Nat, Nat, n => Nat.add(b, n), Nat.mul(p, b), Nat.mul(b, p), mul_comm(p, b)),
        Equal.sym(Nat, Nat.mul(b, 1n+p), Nat.add(b, Nat.mul(b, p)), mul_succ(b, p)))

def distrib(a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(Nat.add(a, b), c) == Nat.add(Nat.mul(a, c), Nat.mul(b, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      Equal.trans(Nat, Nat.add(c, Nat.mul(Nat.add(p, b), c)),
        Nat.add(c, Nat.add(Nat.mul(p, c), Nat.mul(b, c))),
        Nat.add(Nat.add(c, Nat.mul(p, c)), Nat.mul(b, c)),
        Equal.cong(Nat, Nat, n => Nat.add(c, n), Nat.mul(Nat.add(p, b), c),
          Nat.add(Nat.mul(p, c), Nat.mul(b, c)), distrib(p, b, c)),
        Equal.sym(Nat, Nat.add(Nat.add(c, Nat.mul(p, c)), Nat.mul(b, c)),
          Nat.add(c, Nat.add(Nat.mul(p, c), Nat.mul(b, c))),
          add_assoc(c, Nat.mul(p, c), Nat.mul(b, c))))

def mul_assoc(a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(Nat.mul(a, b), c) == Nat.mul(a, Nat.mul(b, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      Equal.trans(Nat, Nat.mul(Nat.add(b, Nat.mul(p, b)), c),
        Nat.add(Nat.mul(b, c), Nat.mul(Nat.mul(p, b), c)),
        Nat.add(Nat.mul(b, c), Nat.mul(p, Nat.mul(b, c))),
        distrib(b, Nat.mul(p, b), c),
        Equal.cong(Nat, Nat, n => Nat.add(Nat.mul(b, c), n), Nat.mul(Nat.mul(p, b), c),
          Nat.mul(p, Nat.mul(b, c)), mul_assoc(p, b, c)))

# (a b) c == (a c) b
def mul_right(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(Nat.mul(a, b), c) == Nat.mul(Nat.mul(a, c), b) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, c), b),
    mul_assoc(a, b, c),
    Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(a, Nat.mul(c, b)), Nat.mul(Nat.mul(a, c), b),
      Equal.cong(Nat, Nat, n => Nat.mul(a, n), Nat.mul(b, c), Nat.mul(c, b), mul_comm(b, c)),
      Equal.sym(Nat, Nat.mul(Nat.mul(a, c), b), Nat.mul(a, Nat.mul(c, b)), mul_assoc(a, c, b))))

# a (b c) == b (a c)
def mul_left(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), Nat.mul(b, Nat.mul(a, c)),
    Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), mul_assoc(a, b, c)),
    Equal.trans(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(Nat.mul(b, a), c), Nat.mul(b, Nat.mul(a, c)),
      Equal.cong(Nat, Nat, n => Nat.mul(n, c), Nat.mul(a, b), Nat.mul(b, a), mul_comm(a, b)),
      mul_assoc(b, a, c)))

# (a b) (c d) == (a c) (b d)
def mul_mid(+a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {Nat.mul(Nat.mul(a, b), Nat.mul(c, d)) == Nat.mul(Nat.mul(a, c), Nat.mul(b, d)) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(a, b), Nat.mul(c, d)), Nat.mul(a, Nat.mul(b, Nat.mul(c, d))),
    Nat.mul(Nat.mul(a, c), Nat.mul(b, d)),
    mul_assoc(a, b, Nat.mul(c, d)),
    Equal.trans(Nat, Nat.mul(a, Nat.mul(b, Nat.mul(c, d))), Nat.mul(a, Nat.mul(c, Nat.mul(b, d))),
      Nat.mul(Nat.mul(a, c), Nat.mul(b, d)),
      Equal.cong(Nat, Nat, n => Nat.mul(a, n), Nat.mul(b, Nat.mul(c, d)),
        Nat.mul(c, Nat.mul(b, d)), mul_left(b, c, d)),
      Equal.sym(Nat, Nat.mul(Nat.mul(a, c), Nat.mul(b, d)), Nat.mul(a, Nat.mul(c, Nat.mul(b, d))),
        mul_assoc(a, c, Nat.mul(b, d)))))

def le_refl(a: Nat) -> NatLe(a, a):
  match a:
    case 0n:
      {==}
    case 1n+p:
      le_refl(p)

def le_of_eq(+a: Nat, -b: Nat, e: {a == b : Nat}) -> NatLe(a, b):
  %e : NatLe(a, _)
  le_refl(a)

def le_trans(a: Nat, b: Nat, c: Nat, ab: NatLe(a, b), bc: NatLe(b, c)) -> NatLe(a, c):
  match a b c:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n+z:
      {==}
    case 0n 1n+y 0n:
      {==}
    case 0n 1n+y 1n+z:
      {==}
    case 1n+x 0n _:
      explode(NatLe(1n+x, c), clash(ab))
    case 1n+x 1n+y 0n:
      bc
    case 1n+x 1n+y 1n+z:
      le_trans(x, y, z, ab, bc)

def le_total(a: Nat, b: Nat) -> {Bool.or(Nat.is_le(a, b), Nat.is_le(b, a)) == True{} : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      {==}
    case 1n+x 0n:
      {==}
    case 1n+x 1n+y:
      le_total(x, y)

def le_antisym(a: Nat, b: Nat, ab: NatLe(a, b), ba: NatLe(b, a)) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      explode({0n == 1n+y : Nat}, clash(ba))
    case 1n+x 0n:
      explode({1n+x == 0n : Nat}, clash(ab))
    case 1n+x 1n+y:
      Equal.cong(Nat, Nat, n => 1n+n, x, y, le_antisym(x, y, ab, ba))

# Rewrite both sides of an inequality.
def le_cast(-a: Nat, -a2: Nat, -b: Nat, -b2: Nat, ea: {a == a2 : Nat}, eb: {b == b2 : Nat},
    h: NatLe(a, b)) -> NatLe(a2, b2):
  %ea : NatLe(_, b2)
  %eb : NatLe(a, _)
  h

def le_add_left(c: Nat, -a: Nat, -b: Nat, h: NatLe(a, b)) -> NatLe(Nat.add(c, a), Nat.add(c, b)):
  match c:
    case 0n:
      h
    case 1n+p:
      le_add_left(p, a, b, h)

def le_add_right(+c: Nat, +a: Nat, +b: Nat, h: NatLe(a, b)) -> NatLe(Nat.add(a, c), Nat.add(b, c)):
  le_cast(Nat.add(c, a), Nat.add(a, c), Nat.add(c, b), Nat.add(b, c),
    add_comm(c, a), add_comm(c, b), le_add_left(c, a, b, h))

def le_add_cancel(c: Nat, -a: Nat, -b: Nat, h: NatLe(Nat.add(c, a), Nat.add(c, b))) -> NatLe(a, b):
  match c:
    case 0n:
      h
    case 1n+p:
      le_add_cancel(p, a, b, h)

def le_mul_left(c: Nat, +a: Nat, +b: Nat, +h: NatLe(a, b)) -> NatLe(Nat.mul(c, a), Nat.mul(c, b)):
  match c:
    case 0n:
      {==}
    case 1n++p:
      le_trans(Nat.add(a, Nat.mul(p, a)), Nat.add(a, Nat.mul(p, b)), Nat.add(b, Nat.mul(p, b)),
        le_add_left(a, Nat.mul(p, a), Nat.mul(p, b), le_mul_left(p, a, b, h)),
        le_add_right(Nat.mul(p, b), a, b, h))

def le_mul_right(+c: Nat, +a: Nat, +b: Nat, +h: NatLe(a, b)) -> NatLe(Nat.mul(a, c), Nat.mul(b, c)):
  le_cast(Nat.mul(c, a), Nat.mul(a, c), Nat.mul(c, b), Nat.mul(b, c),
    mul_comm(c, a), mul_comm(c, b), le_mul_left(c, a, b, h))

def le_mul_cancel(a: Nat, b: Nat, +c: Nat, h: NatLe(Nat.mul(a, 1n+c), Nat.mul(b, 1n+c))) ->
    NatLe(a, b):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      {==}
    case 1n+x 0n:
      explode(NatLe(1n+x, 0n), clash(h))
    case 1n+x 1n+y:
      le_mul_cancel(x, y, c, le_add_cancel(c, Nat.mul(x, 1n+c), Nat.mul(y, 1n+c), h))

# Order.

law refl:
  for a: Rate
  Le(a, a)

def refl(a):
  match a:
    case Rate{n, p}:
      le_refl(Nat.mul(n, 1n+p))

law trans:
  for a: Rate
  for b: Rate
  for c: Rate
  for ab: Le(a, b)
  for bc: Le(b, c)
  Le(a, c)

def trans(a, b, c, ab, bc):
  match a b c:
    case Rate{+n, +p} Rate{+m, +q} Rate{+k, +s}:
      le_mul_cancel(Nat.mul(n, 1n+s), Nat.mul(k, 1n+p), q,
        le_cast(Nat.mul(Nat.mul(n, 1n+q), 1n+s), Nat.mul(Nat.mul(n, 1n+s), 1n+q),
          Nat.mul(Nat.mul(k, 1n+q), 1n+p), Nat.mul(Nat.mul(k, 1n+p), 1n+q),
          mul_right(n, 1n+q, 1n+s), mul_right(k, 1n+q, 1n+p),
          le_trans(Nat.mul(Nat.mul(n, 1n+q), 1n+s), Nat.mul(Nat.mul(m, 1n+p), 1n+s),
            Nat.mul(Nat.mul(k, 1n+q), 1n+p),
            le_mul_right(1n+s, Nat.mul(n, 1n+q), Nat.mul(m, 1n+p), ab),
            le_cast(Nat.mul(Nat.mul(m, 1n+s), 1n+p), Nat.mul(Nat.mul(m, 1n+p), 1n+s),
              Nat.mul(Nat.mul(k, 1n+q), 1n+p), Nat.mul(Nat.mul(k, 1n+q), 1n+p),
              mul_right(m, 1n+s, 1n+p), {==},
              le_mul_right(1n+p, Nat.mul(m, 1n+s), Nat.mul(k, 1n+q), bc)))))

law total:
  for a: Rate
  for b: Rate
  {Bool.or(is_le(a, b), is_le(b, a)) == True{} : Bool}

def total(a, b):
  match a b:
    case Rate{n, p} Rate{m, q}:
      le_total(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p))

# Equality.

law eq_refl:
  for a: Rate
  Eq(a, a)

def eq_refl(a):
  {==}

law eq_sym:
  for a: Rate
  for b: Rate
  for e: Eq(a, b)
  Eq(b, a)

def eq_sym(a, b, e):
  Equal.sym(Nat, Nat.mul(num(a), den(b)), Nat.mul(num(b), den(a)), e)

law eq_le:
  for +a: Rate
  for +b: Rate
  for e: Eq(a, b)
  Le(a, b)

def eq_le(a, b, e):
  le_of_eq(Nat.mul(num(a), den(b)), Nat.mul(num(b), den(a)), e)

law antisym:
  for +a: Rate
  for +b: Rate
  for ab: Le(a, b)
  for ba: Le(b, a)
  Eq(a, b)

def antisym(a, b, ab, ba):
  le_antisym(Nat.mul(num(a), den(b)), Nat.mul(num(b), den(a)), ab, ba)

law eq_trans:
  for +a: Rate
  for +b: Rate
  for +c: Rate
  for +ab: Eq(a, b)
  for +bc: Eq(b, c)
  Eq(a, c)

def eq_trans(a, b, c, ab, bc):
  antisym(a, c,
    trans(a, b, c, eq_le(a, b, ab), eq_le(b, c, bc)),
    trans(c, b, a, eq_le(c, b, eq_sym(b, c, bc)), eq_le(b, a, eq_sym(a, b, ab))))

law le_respects:
  for +a: Rate
  for +a2: Rate
  for +b: Rate
  for +b2: Rate
  for ea: Eq(a, a2)
  for eb: Eq(b, b2)
  for h: Le(a, b)
  Le(a2, b2)

def le_respects(a, a2, b, b2, ea, eb, h):
  trans(a2, a, b2, eq_le(a2, a, eq_sym(a, a2, ea)),
    trans(a, b, b2, h, eq_le(b, b2, eb)))

# Monotonicity.

law scale_mono:
  for +k: Nat
  for a: Rate
  for b: Rate
  for h: Le(a, b)
  Le(scale(k, a), scale(k, b))

def scale_mono(k, a, b, h):
  match a b:
    case Rate{+n, +p} Rate{+m, +q}:
      le_cast(Nat.mul(k, Nat.mul(n, 1n+q)), Nat.mul(Nat.mul(k, n), 1n+q),
        Nat.mul(k, Nat.mul(m, 1n+p)), Nat.mul(Nat.mul(k, m), 1n+p),
        Equal.sym(Nat, Nat.mul(Nat.mul(k, n), 1n+q), Nat.mul(k, Nat.mul(n, 1n+q)),
          mul_assoc(k, n, 1n+q)),
        Equal.sym(Nat, Nat.mul(Nat.mul(k, m), 1n+p), Nat.mul(k, Nat.mul(m, 1n+p)),
          mul_assoc(k, m, 1n+p)),
        le_mul_left(k, Nat.mul(n, 1n+q), Nat.mul(m, 1n+p), h))

law scale_grows:
  for +k: Nat
  for +l: Nat
  for a: Rate
  for +h: {Nat.is_le(k, l) == True{} : Bool}
  Le(scale(k, a), scale(l, a))

def scale_grows(k, l, a, h):
  match a:
    case Rate{+n, +p}:
      le_mul_right(1n+p, Nat.mul(k, n), Nat.mul(l, n), le_mul_right(n, k, l, h))

law add_mono_left:
  for a: Rate
  for b: Rate
  for c: Rate
  for h: Le(a, b)
  Le(add(a, c), add(b, c))

def add_mono_left(a, b, c, h):
  match a b c:
    case Rate{+n, +p} Rate{+m, +q} Rate{+k, +s}:
      +x = Nat.mul(Nat.mul(n, 1n+s), Nat.mul(1n+q, 1n+s))
      +y = Nat.mul(Nat.mul(m, 1n+s), Nat.mul(1n+p, 1n+s))
      +u = Nat.mul(Nat.mul(k, 1n+p), Nat.mul(1n+q, 1n+s))
      +v = Nat.mul(Nat.mul(k, 1n+q), Nat.mul(1n+p, 1n+s))
      +xy = le_cast(
        Nat.mul(Nat.mul(n, 1n+q), Nat.mul(1n+s, 1n+s)), x,
        Nat.mul(Nat.mul(m, 1n+p), Nat.mul(1n+s, 1n+s)), y,
        mul_mid(n, 1n+q, 1n+s, 1n+s), mul_mid(m, 1n+p, 1n+s, 1n+s),
        le_mul_right(Nat.mul(1n+s, 1n+s), Nat.mul(n, 1n+q), Nat.mul(m, 1n+p), h))
      +sum = le_cast(Nat.add(x, u), Nat.add(x, u), Nat.add(y, u), Nat.add(y, v), {==},
        Equal.cong(Nat, Nat, t => Nat.add(y, t), u, v, mul_mid(k, 1n+p, 1n+q, 1n+s)),
        le_add_right(u, x, y, xy))
      le_cast(Nat.add(x, u),
        Nat.mul(Nat.add(Nat.mul(n, 1n+s), Nat.mul(k, 1n+p)), Nat.mul(1n+q, 1n+s)),
        Nat.add(y, v),
        Nat.mul(Nat.add(Nat.mul(m, 1n+s), Nat.mul(k, 1n+q)), Nat.mul(1n+p, 1n+s)),
        Equal.sym(Nat,
          Nat.mul(Nat.add(Nat.mul(n, 1n+s), Nat.mul(k, 1n+p)), Nat.mul(1n+q, 1n+s)),
          Nat.add(x, u),
          distrib(Nat.mul(n, 1n+s), Nat.mul(k, 1n+p), Nat.mul(1n+q, 1n+s))),
        Equal.sym(Nat,
          Nat.mul(Nat.add(Nat.mul(m, 1n+s), Nat.mul(k, 1n+q)), Nat.mul(1n+p, 1n+s)),
          Nat.add(y, v),
          distrib(Nat.mul(m, 1n+s), Nat.mul(k, 1n+q), Nat.mul(1n+p, 1n+s))),
        sum)

law add_comm_eq:
  for a: Rate
  for b: Rate
  Eq(add(a, b), add(b, a))

def add_comm_eq(a, b):
  match a b:
    case Rate{+n, +p} Rate{+m, +q}:
      +l = Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p))
      +r = Nat.add(Nat.mul(m, 1n+p), Nat.mul(n, 1n+q))
      Equal.trans(Nat, Nat.mul(l, Nat.mul(1n+q, 1n+p)), Nat.mul(r, Nat.mul(1n+q, 1n+p)),
        Nat.mul(r, Nat.mul(1n+p, 1n+q)),
        Equal.cong(Nat, Nat, t => Nat.mul(t, Nat.mul(1n+q, 1n+p)), l, r,
          add_comm(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p))),
        Equal.cong(Nat, Nat, t => Nat.mul(r, t), Nat.mul(1n+q, 1n+p), Nat.mul(1n+p, 1n+q),
          mul_comm(1n+q, 1n+p)))

law add_mono:
  for +a: Rate
  for +b: Rate
  for +c: Rate
  for +d: Rate
  for ab: Le(a, b)
  for cd: Le(c, d)
  Le(add(a, c), add(b, d))

def add_mono(a, b, c, d, ab, cd):
  trans(add(a, c), add(b, c), add(b, d), add_mono_left(a, b, c, ab),
    le_respects(add(c, b), add(b, c), add(d, b), add(b, d),
      add_comm_eq(c, b), add_comm_eq(d, b), add_mono_left(c, d, b, cd)))

# Sixty ticks of the per-tick rate give back the per-second rate.
law per_tick_sixty:
  for r: Rate
  Eq(scale(60n, per_tick(r)), r)

def per_tick_sixty(r):
  match r:
    case Rate{+n, +p}:
      Equal.trans(Nat, Nat.mul(Nat.mul(60n, n), 1n+p), Nat.mul(60n, Nat.mul(n, 1n+p)),
        Nat.mul(n, Nat.mul(60n, 1n+p)),
        mul_assoc(60n, n, 1n+p),
        mul_left(60n, n, 1n+p))

# Decimal text.

type Digit is Data:
  D0{}
  D1{}
  D2{}
  D3{}
  D4{}
  D5{}
  D6{}
  D7{}
  D8{}
  D9{}

def value(d: Digit) -> Nat:
  match d:
    case D0{}:
      0n
    case D1{}:
      1n
    case D2{}:
      2n
    case D3{}:
      3n
    case D4{}:
      4n
    case D5{}:
      5n
    case D6{}:
      6n
    case D7{}:
      7n
    case D8{}:
      8n
    case D9{}:
      9n

def glyph(d: Digit) -> Char:
  match d:
    case D0{}:
      '0'
    case D1{}:
      '1'
    case D2{}:
      '2'
    case D3{}:
      '3'
    case D4{}:
      '4'
    case D5{}:
      '5'
    case D6{}:
      '6'
    case D7{}:
      '7'
    case D8{}:
      '8'
    case D9{}:
      '9'

type Sym is Data:
  Num{d: Digit}
  Point{}
  Bad{}

def back(y: Sym) -> Char:
  match y:
    case Num{d}:
      glyph(d)
    case Point{}:
      '.'
    case Bad{}:
      'x'

def choose(found: Bool, y: Sym, other: Sym) -> Sym:
  match found:
    case True{}:
      y
    case False{}:
      other

def pick(+c: Char, ys: +List<Sym>) -> Sym:
  match ys:
    case Nil{}:
      Bad{}
    case Con{+y, t}:
      choose(Char.is_eq(c, back(y)), y, pick(c, t))

def accepted() -> +List<Sym>:
  [Num{D0{}}, Num{D1{}}, Num{D2{}}, Num{D3{}}, Num{D4{}}, Num{D5{}}, Num{D6{}}, Num{D7{}},
   Num{D8{}}, Num{D9{}}, Point{}]

def classify(c: Char) -> Sym:
  pick(c, accepted())

def lex(s: String) -> +List<Sym>:
  match s:
    case SNil{}:
      Nil{}
    case SCon{c, t}:
      classify(c) <> lex(t)

def push(n: Nat, d: Digit) -> Nat:
  Nat.add(Nat.mul(n, 10n), value(d))

# The predecessor of ten times the denominator 1 + p.
def tenth(+p: Nat) -> Nat:
  Nat.add(p, Nat.mul(9n, 1n+p))

def after(ss: +List<Sym>, n: Nat, p: Nat) -> Maybe<&2, Rate>:
  match ss:
    case Nil{}:
      Some{Rate{n, p}}
    case Con{Num{d}, t}:
      after(t, push(n, d), tenth(p))
    case Con{_, t}:
      None{}

def point(ss: +List<Sym>, n: Nat) -> Maybe<&2, Rate>:
  match ss:
    case Con{Num{d}, t}:
      after(t, push(n, d), 9n)
    case _:
      None{}

def whole(ss: +List<Sym>, n: Nat) -> Maybe<&2, Rate>:
  match ss:
    case Nil{}:
      Some{Rate{n, 0n}}
    case Con{Num{d}, t}:
      whole(t, push(n, d))
    case Con{Point{}, t}:
      point(t, n)
    case Con{Bad{}, t}:
      None{}

def start(ss: +List<Sym>) -> Maybe<&2, Rate>:
  match ss:
    case Con{Num{d}, t}:
      whole(t, value(d))
    case _:
      None{}

# digits, or digits "." digits. Everything else is None.
def parse(s: String) -> Maybe<&2, Rate>:
  start(lex(s))

# The accepted language: a nonempty whole part, then optionally a nonempty fraction.
type Numeral is Data:
  Whole{head: Digit, tail: +List<Digit>}
  Decimal{head: Digit, tail: +List<Digit>, first: Digit, rest: +List<Digit>}

def render(ds: +List<Digit>, end: String) -> String:
  match ds:
    case Nil{}:
      end
    case Con{d, t}:
      SCon{glyph(d), render(t, end)}

def text(x: Numeral) -> String:
  match x:
    case Whole{h, t}:
      SCon{glyph(h), render(t, "")}
    case Decimal{h, t, f, r}:
      SCon{glyph(h), render(t, SCon{'.', SCon{glyph(f), render(r, "")}})}

def digits(ds: +List<Digit>, n: Nat) -> Nat:
  match ds:
    case Nil{}:
      n
    case Con{d, t}:
      digits(t, push(n, d))

def shift(ds: +List<Digit>, p: Nat) -> Nat:
  match ds:
    case Nil{}:
      p
    case Con{d, t}:
      shift(t, tenth(p))

def meaning(x: Numeral) -> Rate:
  match x:
    case Whole{h, t}:
      Rate{digits(t, value(h)), 0n}
    case Decimal{h, t, f, +r}:
      Rate{digits(r, push(digits(t, value(h)), f)), shift(r, 9n)}

# All the written digits, read as one integer.
def written(x: Numeral) -> Nat:
  match x:
    case Whole{h, t}:
      digits(t, value(h))
    case Decimal{h, t, f, r}:
      digits(r, push(digits(t, value(h)), f))

# How many digits follow the point.
def places(x: Numeral) -> Nat:
  match x:
    case Whole{h, t}:
      0n
    case Decimal{h, t, f, r}:
      1n+List.length(&2, Digit, r)

def shift_pow(ds: +List<Digit>, +p: Nat) ->
    {1n+shift(ds, p) == Nat.mul(Nat.pow(10n, List.length(&2, Digit, ds)), 1n+p) : Nat}:
  match ds:
    case Nil{}:
      Equal.cong(Nat, Nat, t => 1n+t, p, Nat.add(p, 0n),
        Equal.sym(Nat, Nat.add(p, 0n), p, add_zero(p)))
    case Con{d, +t}:
      +w = Nat.pow(10n, List.length(&2, Digit, t))
      Equal.trans(Nat, 1n+shift(t, tenth(p)), Nat.mul(w, Nat.mul(10n, 1n+p)),
        Nat.mul(Nat.mul(10n, w), 1n+p),
        shift_pow(t, tenth(p)),
        Equal.trans(Nat, Nat.mul(w, Nat.mul(10n, 1n+p)), Nat.mul(10n, Nat.mul(w, 1n+p)),
          Nat.mul(Nat.mul(10n, w), 1n+p),
          mul_left(w, 10n, 1n+p),
          Equal.sym(Nat, Nat.mul(Nat.mul(10n, w), 1n+p), Nat.mul(10n, Nat.mul(w, 1n+p)),
            mul_assoc(10n, w, 1n+p))))

# The value is written / 10^places.
law meaning_value:
  for x: Numeral
  {num(meaning(x)) == written(x) : Nat} &
  {den(meaning(x)) == Nat.pow(10n, places(x)) : Nat}

def meaning_value(x):
  match x:
    case Whole{h, t}:
      ({==}, {==})
    case Decimal{h, t, f, +r}:
      +w = Nat.pow(10n, List.length(&2, Digit, r))
      ({==}, Equal.trans(Nat, 1n+shift(r, 9n), Nat.mul(w, 10n), Nat.mul(10n, w),
        shift_pow(r, 9n), mul_comm(w, 10n)))

def classify_glyph(d: Digit) -> {classify(glyph(d)) == Num{d} : Sym}:
  match d:
    case D0{}:
      {==}
    case D1{}:
      {==}
    case D2{}:
      {==}
    case D3{}:
      {==}
    case D4{}:
      {==}
    case D5{}:
      {==}
    case D6{}:
      {==}
    case D7{}:
      {==}
    case D8{}:
      {==}
    case D9{}:
      {==}

def nums(ds: +List<Digit>, end: +List<Sym>) -> +List<Sym>:
  match ds:
    case Nil{}:
      end
    case Con{d, t}:
      Num{d} <> nums(t, end)

def lex_render(ds: +List<Digit>, +end: String) -> {lex(render(ds, end)) == nums(ds, lex(end)) : +List<Sym>}:
  match ds:
    case Nil{}:
      {==}
    case Con{+d, +t}:
      %Equal.sym(Sym, classify(glyph(d)), Num{d}, classify_glyph(d)) :
        {Con{_, lex(render(t, end))} == Con{Num{d}, nums(t, lex(end))} : +List<Sym>}
      Equal.cong(+List<Sym>, +List<Sym>, l => Con{Num{d}, l}, lex(render(t, end)),
        nums(t, lex(end)), lex_render(t, end))

def after_nums(ds: +List<Digit>, +n: Nat, +p: Nat) ->
    {after(nums(ds, Nil{}), n, p) == Some{Rate{digits(ds, n), shift(ds, p)}} : Maybe<&2, Rate>}:
  match ds:
    case Nil{}:
      {==}
    case Con{d, t}:
      after_nums(t, push(n, d), tenth(p))

def whole_nums(ds: +List<Digit>, +n: Nat, +end: +List<Sym>) ->
    {whole(nums(ds, end), n) == whole(end, digits(ds, n)) : Maybe<&2, Rate>}:
  match ds:
    case Nil{}:
      {==}
    case Con{d, t}:
      whole_nums(t, push(n, d), end)

# Every numeral is accepted with its meaning.
law parse_text:
  for x: Numeral
  {parse(text(x)) == Some{meaning(x)} : Maybe<&2, Rate>}

def parse_text(x):
  match x:
    case Whole{+h, +t}:
      %Equal.sym(Sym, classify(glyph(h)), Num{h}, classify_glyph(h)) :
        {start(Con{_, lex(render(t, ""))}) == Some{meaning(Whole{h, t})} : Maybe<&2, Rate>}
      %Equal.sym(+List<Sym>, lex(render(t, "")), nums(t, Nil{}), lex_render(t, "")) :
        {whole(_, value(h)) == Some{meaning(Whole{h, t})} : Maybe<&2, Rate>}
      whole_nums(t, value(h), Nil{})
    case Decimal{+h, +t, +f, +r}:
      +end = {SCon{'.', SCon{glyph(f), render(r, "")}} : String}
      %Equal.sym(Sym, classify(glyph(h)), Num{h}, classify_glyph(h)) :
        {start(Con{_, lex(render(t, end))}) == Some{meaning(Decimal{h, t, f, r})} : Maybe<&2, Rate>}
      %Equal.sym(+List<Sym>, lex(render(t, end)), nums(t, lex(end)), lex_render(t, end)) :
        {whole(_, value(h)) == Some{meaning(Decimal{h, t, f, r})} : Maybe<&2, Rate>}
      %Equal.sym(Maybe<&2, Rate>, whole(nums(t, lex(end)), value(h)),
        whole(lex(end), digits(t, value(h))), whole_nums(t, value(h), lex(end))) :
        {_ == Some{meaning(Decimal{h, t, f, r})} : Maybe<&2, Rate>}
      %Equal.sym(Sym, classify(glyph(f)), Num{f}, classify_glyph(f)) :
        {point(Con{_, lex(render(r, ""))}, digits(t, value(h))) == Some{meaning(Decimal{h, t, f, r})} : Maybe<&2, Rate>}
      %Equal.sym(+List<Sym>, lex(render(r, "")), nums(r, Nil{}), lex_render(r, "")) :
        {after(_, push(digits(t, value(h)), f), 9n) == Some{meaning(Decimal{h, t, f, r})} : Maybe<&2, Rate>}
      after_nums(r, push(digits(t, value(h)), f), 9n)

def with_zero(ds: +List<Digit>) -> +List<Digit>:
  match ds:
    case Nil{}:
      [D0{}]
    case Con{d, t}:
      d <> with_zero(t)

# One more zero after the point, adding the point if there is none.
def pad(x: Numeral) -> Numeral:
  match x:
    case Whole{h, t}:
      Decimal{h, t, D0{}, Nil{}}
    case Decimal{h, t, f, r}:
      Decimal{h, t, f, with_zero(r)}

def digits_zero(ds: +List<Digit>, +n: Nat) ->
    {digits(with_zero(ds), n) == Nat.mul(digits(ds, n), 10n) : Nat}:
  match ds:
    case Nil{}:
      add_zero(Nat.mul(n, 10n))
    case Con{d, t}:
      digits_zero(t, push(n, d))

def shift_zero(ds: +List<Digit>, +p: Nat) ->
    {shift(with_zero(ds), p) == tenth(shift(ds, p)) : Nat}:
  match ds:
    case Nil{}:
      {==}
    case Con{d, t}:
      shift_zero(t, tenth(p))

# (10 n) / d and n / (10 d) cross-multiply equally.
def ten_eq(+n: Nat, +d: Nat) ->
    {Nat.mul(Nat.mul(n, 10n), d) == Nat.mul(n, Nat.mul(10n, d)) : Nat}:
  mul_assoc(n, 10n, d)

law pad_eq:
  for x: Numeral
  Eq(meaning(pad(x)), meaning(x))

def pad_eq(x):
  match x:
    case Whole{h, t}:
      +n = digits(t, value(h))
      %Equal.sym(Nat, Nat.add(Nat.mul(n, 10n), 0n), Nat.mul(n, 10n), add_zero(Nat.mul(n, 10n))) :
        {Nat.mul(_, 1n) == Nat.mul(n, 10n) : Nat}
      ten_eq(n, 1n)
    case Decimal{+h, +t, +f, +r}:
      +m = push(digits(t, value(h)), f)
      %Equal.sym(Nat, digits(with_zero(r), m), Nat.mul(digits(r, m), 10n), digits_zero(r, m)) :
        {Nat.mul(_, 1n+shift(r, 9n)) == Nat.mul(digits(r, m), 1n+shift(with_zero(r), 9n)) : Nat}
      %Equal.sym(Nat, shift(with_zero(r), 9n), tenth(shift(r, 9n)), shift_zero(r, 9n)) :
        {Nat.mul(Nat.mul(digits(r, m), 10n), 1n+shift(r, 9n)) == Nat.mul(digits(r, m), 1n+_) : Nat}
      ten_eq(digits(r, m), 1n+shift(r, 9n))

# Soundness: whatever is accepted is a numeral with that meaning.

def is_bad(y: Sym) -> Bool:
  match y:
    case Bad{}:
      True{}
    case _:
      False{}

def bool_eq(a: Bool, b: Bool, e: {Cmp.is_eq(Bool.cmp(a, b)) == True{} : Bool}) -> {a == b : Bool}:
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      explode({False{} == True{} : Bool}, clash(e))
    case True{} False{}:
      explode({True{} == False{} : Bool}, clash(e))
    case True{} True{}:
      {==}

def fin_eq(+a: Bool, +b: Bool, t: Cmp, e: {Cmp.is_eq(Word.cmp.fin(a, b, t)) == True{} : Bool}) ->
    {a == b : Bool} & {Cmp.is_eq(t) == True{} : Bool}:
  match t:
    case LT{}:
      explode({a == b : Bool} & {False{} == True{} : Bool}, clash(e))
    case EQ{}:
      (bool_eq(a, b, e), {==})
    case GT{}:
      explode({a == b : Bool} & {False{} == True{} : Bool}, clash(e))

def wcon_eq(-n: Nat, -a: Bool, -b: Bool, -x: Word(n), -y: Word(n), eh: {a == b : Bool},
    et: {x == y : Word(n)}) -> {WCon{a, x} == WCon{b, y} : Word(1n+n)}:
  %eh : {WCon{a, x} == WCon{_, y} : Word(1n+n)}
  %et : {WCon{a, x} == WCon{a, _} : Word(1n+n)}
  {==}

def word_join(-n: Nat, -a: Bool, -b: Bool, -x: Word(n), -y: Word(n),
    both: {a == b : Bool} & {Cmp.is_eq(Word.cmp(n, x, y)) == True{} : Bool},
    next: {Cmp.is_eq(Word.cmp(n, x, y)) == True{} : Bool} -> {x == y : Word(n)}
) -> {WCon{a, x} == WCon{b, y} : Word(1n+n)}:
  (eh, et) = both
  wcon_eq(n, a, b, x, y, eh, next(et))

def word_eq(n: Nat, a: Word(n), b: Word(n), e: {Cmp.is_eq(Word.cmp(n, a, b)) == True{} : Bool}) ->
    {a == b : Word(n)}:
  match n:
    case 0n:
      match a b:
        case WNil{} WNil{}:
          {==}
    case 1n++p:
      match a b:
        case WCon{+ah, +at} WCon{+bh, +bt}:
          word_join(p, ah, bh, at, bt, fin_eq(ah, bh, Word.cmp(p, at, bt), e),
            et => word_eq(p, at, bt, et))

def char_eq(a: Char, b: Char, e: {Char.is_eq(a, b) == True{} : Bool}) -> {a == b : Char}:
  match a b:
    case Chr{U32{+x}} Chr{U32{+y}}:
      Equal.cong(Word(32n), Char, w => Chr{U32{w}}, x, y, word_eq(32n, x, y, e))

def pick_step(+c: Char, +y: Sym, +other: Sym, +found: Bool, ef: {Char.is_eq(c, back(y)) == found : Bool},
    ok: {is_bad(choose(found, y, other)) == False{} : Bool},
    next: {is_bad(other) == False{} : Bool} -> {c == back(other) : Char}
) -> {c == back(choose(found, y, other)) : Char}:
  match found:
    case True{}:
      char_eq(c, back(y), ef)
    case False{}:
      next(ok)

def pick_sound(+c: Char, ys: +List<Sym>, ok: {is_bad(pick(c, ys)) == False{} : Bool}) ->
    {c == back(pick(c, ys)) : Char}:
  match ys:
    case Nil{}:
      explode({c == back(Bad{}) : Char}, clash(Equal.sym(Bool, True{}, False{}, ok)))
    case Con{+y, +t}:
      pick_step(c, y, pick(c, t), Char.is_eq(c, back(y)), {==}, ok, o => pick_sound(c, t, o))

# A character classified as y (not Bad) is the character y stands for.
def char_of(+c: Char, +y: Sym, +ey: {classify(c) == y : Sym}, ok: {is_bad(y) == False{} : Bool}) ->
    {c == back(y) : Char}:
  %ey : {c == back(_) : Char}
  pick_sound(c, accepted(),
    %Equal.sym(Sym, classify(c), y, ey) : {is_bad(_) == False{} : Bool}
    ok)

# The text after the whole part.
type Suffix is Data:
  Stop{}
  Frac{first: Digit, rest: +List<Digit>}

def suffix(z: Suffix) -> String:
  match z:
    case Stop{}:
      ""
    case Frac{f, r}:
      SCon{'.', SCon{glyph(f), render(r, "")}}

def ended(z: Suffix, n: Nat) -> Rate:
  match z:
    case Stop{}:
      Rate{n, 0n}
    case Frac{f, +r}:
      Rate{digits(r, push(n, f)), shift(r, 9n)}

def numeral(h: Digit, t: +List<Digit>, z: Suffix) -> Numeral:
  match z:
    case Stop{}:
      Whole{h, t}
    case Frac{f, r}:
      Decimal{h, t, f, r}

def numeral_text(+h: Digit, +t: +List<Digit>, +z: Suffix) ->
    {SCon{glyph(h), render(t, suffix(z))} == text(numeral(h, t, z)) : String}:
  match z:
    case Stop{}:
      {==}
    case Frac{f, r}:
      {==}

def numeral_meaning(+h: Digit, +t: +List<Digit>, +z: Suffix) ->
    {ended(z, digits(t, value(h))) == meaning(numeral(h, t, z)) : Rate}:
  match z:
    case Stop{}:
      {==}
    case Frac{f, r}:
      {==}

def IsNone(m: Maybe<&2, Rate>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{r}:
      Empty

def none_some(-r: Rate, e: {None{} == Some{r} : Maybe<&2, Rate>}) -> Empty:
  %e : IsNone(_)
  Unit{}

def unsome(m: Maybe<&2, Rate>, d: Rate) -> Rate:
  match m:
    case None{}:
      d
    case Some{r}:
      r

def some_eq(+a: Rate, +r: Rate, e: {Some{a} == Some{r} : Maybe<&2, Rate>}) -> {r == a : Rate}:
  Equal.sym(Rate, a, r,
    Equal.cong(Maybe<&2, Rate>, Rate, m => unsome(m, a), Some{a}, Some{r}, e))

def cons_eq(-c: Char, -d: Char, -s: String, -t: String, ec: {c == d : Char}, es: {s == t : String}) ->
    {SCon{c, s} == SCon{d, t} : String}:
  %ec : {SCon{c, s} == SCon{_, t} : String}
  %es : {SCon{c, s} == SCon{c, _} : String}
  {==}

def AfterOk(s: String, n: Nat, p: Nat, r: Rate) -> Type:
  &ds: +List<Digit> ->
    {s == render(ds, "") : String} & {r == Rate{digits(ds, n), shift(ds, p)} : Rate}

def after_cons(+c: Char, +t: String, +d: Digit, +n: Nat, +p: Nat, +r: Rate,
    +ey: {classify(c) == Num{d} : Sym}, res: AfterOk(t, push(n, d), tenth(p), r)) ->
    AfterOk(SCon{c, t}, n, p, r):
  match res:
    case (+ds, es, er):
      (d <> ds, cons_eq(c, glyph(d), t, render(ds, ""), char_of(c, Num{d}, ey, {==}), es), er)

def after_step(+c: Char, +t: String, +n: Nat, +p: Nat, +r: Rate, +y: Sym, +ey: {classify(c) == y : Sym},
    e: {after(y <> lex(t), n, p) == Some{r} : Maybe<&2, Rate>},
    next: @+d: Digit -> {after(lex(t), push(n, d), tenth(p)) == Some{r} : Maybe<&2, Rate>} ->
      AfterOk(t, push(n, d), tenth(p), r)
) -> AfterOk(SCon{c, t}, n, p, r):
  match y:
    case Num{+d}:
      after_cons(c, t, d, n, p, r, ey, next(d, e))
    case Point{}:
      explode(AfterOk(SCon{c, t}, n, p, r), none_some(r, e))
    case Bad{}:
      explode(AfterOk(SCon{c, t}, n, p, r), none_some(r, e))

def after_sound(s: String, +n: Nat, +p: Nat, +r: Rate,
    e: {after(lex(s), n, p) == Some{r} : Maybe<&2, Rate>}) -> AfterOk(s, n, p, r):
  match s:
    case SNil{}:
      (Nil{}, {==}, some_eq(Rate{n, p}, r, e))
    case SCon{+c, +t}:
      after_step(c, t, n, p, r, classify(c), {==}, e,
        d => e2 => after_sound(t, push(n, d), tenth(p), r, e2))

def PointOk(s: String, n: Nat, r: Rate) -> Type:
  &f: Digit -> &rest: +List<Digit> ->
    {s == SCon{glyph(f), render(rest, "")} : String} &
    {r == Rate{digits(rest, push(n, f)), shift(rest, 9n)} : Rate}

def point_cons(+c: Char, +t: String, +d: Digit, +n: Nat, +r: Rate,
    +ey: {classify(c) == Num{d} : Sym}, res: AfterOk(t, push(n, d), 9n, r)) -> PointOk(SCon{c, t}, n, r):
  match res:
    case (+ds, es, er):
      (d, ds, cons_eq(c, glyph(d), t, render(ds, ""), char_of(c, Num{d}, ey, {==}), es), er)

def point_step(+c: Char, +t: String, +n: Nat, +r: Rate, +y: Sym, +ey: {classify(c) == y : Sym},
    e: {point(y <> lex(t), n) == Some{r} : Maybe<&2, Rate>}) -> PointOk(SCon{c, t}, n, r):
  match y:
    case Num{+d}:
      point_cons(c, t, d, n, r, ey, after_sound(t, push(n, d), 9n, r, e))
    case Point{}:
      explode(PointOk(SCon{c, t}, n, r), none_some(r, e))
    case Bad{}:
      explode(PointOk(SCon{c, t}, n, r), none_some(r, e))

def point_sound(s: String, +n: Nat, +r: Rate, e: {point(lex(s), n) == Some{r} : Maybe<&2, Rate>}) ->
    PointOk(s, n, r):
  match s:
    case SNil{}:
      explode(PointOk(SNil{}, n, r), none_some(r, e))
    case SCon{+c, +t}:
      point_step(c, t, n, r, classify(c), {==}, e)

def WholeOk(s: String, n: Nat, r: Rate) -> Type:
  &ds: +List<Digit> -> &z: Suffix ->
    {s == render(ds, suffix(z)) : String} & {r == ended(z, digits(ds, n)) : Rate}

def whole_cons(+c: Char, +t: String, +d: Digit, +n: Nat, +r: Rate,
    +ey: {classify(c) == Num{d} : Sym}, res: WholeOk(t, push(n, d), r)) -> WholeOk(SCon{c, t}, n, r):
  match res:
    case (+ds, +z, es, er):
      (d <> ds, z, cons_eq(c, glyph(d), t, render(ds, suffix(z)), char_of(c, Num{d}, ey, {==}), es), er)

def whole_point(+c: Char, +t: String, +n: Nat, +r: Rate, +ey: {classify(c) == Point{} : Sym},
    res: PointOk(t, n, r)) -> WholeOk(SCon{c, t}, n, r):
  match res:
    case (+f, +rest, es, er):
      (Nil{}, Frac{f, rest},
        cons_eq(c, '.', t, SCon{glyph(f), render(rest, "")}, char_of(c, Point{}, ey, {==}), es), er)

def whole_step(+c: Char, +t: String, +n: Nat, +r: Rate, +y: Sym, +ey: {classify(c) == y : Sym},
    e: {whole(y <> lex(t), n) == Some{r} : Maybe<&2, Rate>},
    next: @+d: Digit -> {whole(lex(t), push(n, d)) == Some{r} : Maybe<&2, Rate>} ->
      WholeOk(t, push(n, d), r)
) -> WholeOk(SCon{c, t}, n, r):
  match y:
    case Num{+d}:
      whole_cons(c, t, d, n, r, ey, next(d, e))
    case Point{}:
      whole_point(c, t, n, r, ey, point_sound(t, n, r, e))
    case Bad{}:
      explode(WholeOk(SCon{c, t}, n, r), none_some(r, e))

def whole_sound(s: String, +n: Nat, +r: Rate, e: {whole(lex(s), n) == Some{r} : Maybe<&2, Rate>}) ->
    WholeOk(s, n, r):
  match s:
    case SNil{}:
      (Nil{}, Stop{}, {==}, some_eq(Rate{n, 0n}, r, e))
    case SCon{+c, +t}:
      whole_step(c, t, n, r, classify(c), {==}, e,
        d => e2 => whole_sound(t, push(n, d), r, e2))

# Soundness: whatever is accepted is a numeral with that meaning.
law parse_sound:
  for s: String
  for r: Rate
  for e: {parse(s) == Some{r} : Maybe<&2, Rate>}
  exs x: Numeral
  {s == text(x) : String} & {r == meaning(x) : Rate}

def Parsed(s: String, r: Rate) -> Type:
  &x: Numeral -> {s == text(x) : String} & {r == meaning(x) : Rate}

def start_cons(+c: Char, +t: String, +d: Digit, +r: Rate, +ey: {classify(c) == Num{d} : Sym},
    res: WholeOk(t, value(d), r)) -> Parsed(SCon{c, t}, r):
  match res:
    case (+ds, +z, es, er):
      (numeral(d, ds, z),
        Equal.trans(String, SCon{c, t}, SCon{glyph(d), render(ds, suffix(z))}, text(numeral(d, ds, z)),
          cons_eq(c, glyph(d), t, render(ds, suffix(z)), char_of(c, Num{d}, ey, {==}), es),
          numeral_text(d, ds, z)),
        Equal.trans(Rate, r, ended(z, digits(ds, value(d))), meaning(numeral(d, ds, z)),
          er, numeral_meaning(d, ds, z)))

def start_step(+c: Char, +t: String, +r: Rate, +y: Sym, +ey: {classify(c) == y : Sym},
    e: {start(y <> lex(t)) == Some{r} : Maybe<&2, Rate>}) -> Parsed(SCon{c, t}, r):
  match y:
    case Num{+d}:
      start_cons(c, t, d, r, ey, whole_sound(t, value(d), r, e))
    case Point{}:
      explode(Parsed(SCon{c, t}, r), none_some(r, e))
    case Bad{}:
      explode(Parsed(SCon{c, t}, r), none_some(r, e))

def parse_sound(s, r, e):
  match s:
    case SNil{}:
      explode(Parsed(SNil{}, r), none_some(r, e))
    case SCon{+c, +t}:
      start_step(c, t, r, classify(c), {==}, e)
