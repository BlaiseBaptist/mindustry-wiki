import Base
import ../Inventory.bend as Inv

# Nat lemmas. Parameters a proof recurses on are +; those only named in types
# are -. A rewrite needs live evidence, so erased values can reach a + slot
# only from inside another erased argument.

def pred(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      p

def IsZero(n: Nat) -> Data:
  match n:
    case 0n:
      Unit
    case 1n+p:
      Empty

def succ_cong(-a: Nat, -b: Nat, e: {a == b : Nat}) -> {1n+a == 1n+b : Nat}:
  Equal.cong(Nat, Nat, n => 1n+n, a, b, e)

def succ_inj(-a: Nat, -b: Nat, e: {1n+a == 1n+b : Nat}) -> {a == b : Nat}:
  Equal.cong(Nat, Nat, n => pred(n), 1n+a, 1n+b, e)

def zero_succ(-n: Nat, e: {0n == 1n+n : Nat}) -> Empty:
  %e : IsZero(_)
  Unit{}

def succ_zero(-n: Nat, e: {1n+n == 0n : Nat}) -> Empty:
  zero_succ(n, Equal.sym(Nat, 1n+n, 0n, e))

def false_true(e: {False{} == True{} : Bool}) -> Empty:
  %e : Inv.covers(Bool.pick(Nat, _, 1n, 0n), 0n)
  Unit{}

def true_false(e: {True{} == False{} : Bool}) -> Empty:
  false_true(Equal.sym(Bool, True{}, False{}, e))

# Addition

def add_zero(+a: Nat) -> {Nat.add(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      succ_cong(Nat.add(p, 0n), p, add_zero(p))

def add_succ(+a: Nat, -b: Nat) -> {Nat.add(a, 1n+b) == 1n+Nat.add(a, b) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      succ_cong(Nat.add(p, 1n+b), 1n+Nat.add(p, b), add_succ(p, b))

def add_comm(+a: Nat, +b: Nat) -> {Nat.add(a, b) == Nat.add(b, a) : Nat}:
  match a:
    case 0n:
      Equal.sym(Nat, Nat.add(b, 0n), b, add_zero(b))
    case 1n++p:
      Equal.trans(Nat, 1n+Nat.add(p, b), 1n+Nat.add(b, p), Nat.add(b, 1n+p),
        succ_cong(Nat.add(p, b), Nat.add(b, p), add_comm(p, b)),
        Equal.sym(Nat, Nat.add(b, 1n+p), 1n+Nat.add(b, p), add_succ(b, p)))

def add_assoc(+a: Nat, -b: Nat, -c: Nat) ->
    {Nat.add(Nat.add(a, b), c) == Nat.add(a, Nat.add(b, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      succ_cong(Nat.add(Nat.add(p, b), c), Nat.add(p, Nat.add(b, c)), add_assoc(p, b, c))

def add_left_comm(+a: Nat, +b: Nat, -c: Nat) ->
    {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}:
  %add_assoc(a, b, c) : {_ == Nat.add(b, Nat.add(a, c)) : Nat}
  %add_assoc(b, a, c) : {Nat.add(Nat.add(a, b), c) == _ : Nat}
  %add_comm(a, b) : {Nat.add(Nat.add(a, b), c) == Nat.add(_, c) : Nat}
  {==}

def add_cancel_l(+a: Nat, -b: Nat, -c: Nat, e: {Nat.add(a, b) == Nat.add(a, c) : Nat}) ->
    {b == c : Nat}:
  match a:
    case 0n:
      e
    case 1n++p:
      add_cancel_l(p, b, c, succ_inj(Nat.add(p, b), Nat.add(p, c), e))

# Multiplication

def mul_zero(+a: Nat) -> {Nat.mul(a, 0n) == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      mul_zero(p)

def mul_succ(+a: Nat, +b: Nat) -> {Nat.mul(a, 1n+b) == Nat.add(a, Nat.mul(a, b)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      succ_cong(Nat.add(b, Nat.mul(p, 1n+b)), Nat.add(p, Nat.add(b, Nat.mul(p, b))),
        Equal.trans(Nat, Nat.add(b, Nat.mul(p, 1n+b)), Nat.add(b, Nat.add(p, Nat.mul(p, b))),
          Nat.add(p, Nat.add(b, Nat.mul(p, b))),
          Equal.cong(Nat, Nat, x => Nat.add(b, x), Nat.mul(p, 1n+b), Nat.add(p, Nat.mul(p, b)),
            mul_succ(p, b)),
          add_left_comm(b, p, Nat.mul(p, b))))

def mul_comm(+a: Nat, +b: Nat) -> {Nat.mul(a, b) == Nat.mul(b, a) : Nat}:
  match a:
    case 0n:
      Equal.sym(Nat, Nat.mul(b, 0n), 0n, mul_zero(b))
    case 1n++p:
      %Equal.sym(Nat, Nat.mul(b, 1n+p), Nat.add(b, Nat.mul(b, p)), mul_succ(b, p)) :
        {Nat.add(b, Nat.mul(p, b)) == _ : Nat}
      Equal.cong(Nat, Nat, x => Nat.add(b, x), Nat.mul(p, b), Nat.mul(b, p), mul_comm(p, b))

# (a + b) * c
def add_mul(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(Nat.add(a, b), c) == Nat.add(Nat.mul(a, c), Nat.mul(b, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, Nat.add(Nat.add(c, Nat.mul(p, c)), Nat.mul(b, c)),
        Nat.add(c, Nat.add(Nat.mul(p, c), Nat.mul(b, c))),
        add_assoc(c, Nat.mul(p, c), Nat.mul(b, c))) :
        {Nat.add(c, Nat.mul(Nat.add(p, b), c)) == _ : Nat}
      Equal.cong(Nat, Nat, x => Nat.add(c, x), Nat.mul(Nat.add(p, b), c),
        Nat.add(Nat.mul(p, c), Nat.mul(b, c)), add_mul(p, b, c))

# a * (b + c)
def mul_add(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(a, Nat.add(b, c)) == Nat.add(Nat.mul(a, b), Nat.mul(a, c)) : Nat}:
  %mul_comm(Nat.add(b, c), a) : {_ == Nat.add(Nat.mul(a, b), Nat.mul(a, c)) : Nat}
  %mul_comm(b, a) : {Nat.mul(Nat.add(b, c), a) == Nat.add(_, Nat.mul(a, c)) : Nat}
  %mul_comm(c, a) : {Nat.mul(Nat.add(b, c), a) == Nat.add(Nat.mul(b, a), _) : Nat}
  add_mul(b, c, a)

def mul_assoc(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(Nat.mul(a, b), c) == Nat.mul(a, Nat.mul(b, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      Equal.trans(Nat, Nat.mul(Nat.add(b, Nat.mul(p, b)), c),
        Nat.add(Nat.mul(b, c), Nat.mul(Nat.mul(p, b), c)),
        Nat.add(Nat.mul(b, c), Nat.mul(p, Nat.mul(b, c))),
        add_mul(b, Nat.mul(p, b), c),
        Equal.cong(Nat, Nat, x => Nat.add(Nat.mul(b, c), x), Nat.mul(Nat.mul(p, b), c),
          Nat.mul(p, Nat.mul(b, c)), mul_assoc(p, b, c)))

def mul_one(+a: Nat) -> {Nat.mul(a, 1n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      succ_cong(Nat.mul(p, 1n), p, mul_one(p))

def one_mul(+a: Nat) -> {Nat.mul(1n, a) == a : Nat}:
  add_zero(a)

def mul_eq_zero(+a: Nat, +b: Nat, e: {Nat.mul(a, b) == 0n : Nat}) ->
    {a == 0n : Nat} | {b == 0n : Nat}:
  match a:
    case 0n:
      Inl{{==}}
    case 1n++p:
      match b:
        case 0n:
          Inr{{==}}
        case 1n++q:
          Empty.absurd({1n+p == 0n : Nat} | {1n+q == 0n : Nat},
            succ_zero(Nat.add(q, Nat.mul(p, 1n+q)), e))

# Equality

def is_eq_refl(+a: Nat) -> {Nat.is_eq(a, a) == True{} : Bool}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      is_eq_refl(p)

def eq_of_is_eq(+a: Nat, +b: Nat, e: {Nat.is_eq(a, b) == True{} : Bool}) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n++q:
      Empty.absurd({0n == 1n+q : Nat}, false_true(e))
    case 1n++p 0n:
      Empty.absurd({1n+p == 0n : Nat}, false_true(e))
    case 1n++p 1n++q:
      succ_cong(p, q, eq_of_is_eq(p, q, e))

def is_eq_of_eq(+a: Nat, -b: Nat, e: {a == b : Nat}) -> {Nat.is_eq(a, b) == True{} : Bool}:
  %e : {Nat.is_eq(a, _) == True{} : Bool}
  is_eq_refl(a)

def ne_of_is_eq_false(+a: Nat, -b: Nat, f: {Nat.is_eq(a, b) == False{} : Bool},
    e: {a == b : Nat}) -> Empty:
  true_false(Equal.trans(Bool, True{}, Nat.is_eq(a, b), False{},
    Equal.sym(Bool, Nat.is_eq(a, b), True{}, is_eq_of_eq(a, b, e)), f))

def is_eq_false_of_ne(+a: Nat, +b: Nat, ne: {a == b : Nat} -> Empty) ->
    {Nat.is_eq(a, b) == False{} : Bool}:
  match a b:
    case 0n 0n:
      Empty.absurd({True{} == False{} : Bool}, ne({==}))
    case 0n 1n++q:
      {==}
    case 1n++p 0n:
      {==}
    case 1n++p 1n++q:
      is_eq_false_of_ne(p, q, e => ne(succ_cong(p, q, e)))

def dec_succ(-a: Nat, -b: Nat, d: {a == b : Nat} | ({a == b : Nat} -> Empty)) ->
    {1n+a == 1n+b : Nat} | ({1n+a == 1n+b : Nat} -> Empty):
  match d:
    case Inl{e}:
      Inl{succ_cong(a, b, e)}
    case Inr{ne}:
      Inr{e => ne(succ_inj(a, b, e))}

def dec_eq(+a: Nat, +b: Nat) -> {a == b : Nat} | ({a == b : Nat} -> Empty):
  match a b:
    case 0n 0n:
      Inl{{==}}
    case 0n 1n++q:
      Inr{e => zero_succ(q, e)}
    case 1n++p 0n:
      Inr{e => succ_zero(p, e)}
    case 1n++p 1n++q:
      dec_succ(p, q, dec_eq(p, q))

# Order

def le_refl(+a: Nat) -> {Nat.is_le(a, a) == True{} : Bool}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      le_refl(p)

def lt_irrefl(+a: Nat) -> {Nat.is_lt(a, a) == False{} : Bool}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      lt_irrefl(p)

def zero_le(+a: Nat) -> {Nat.is_le(0n, a) == True{} : Bool}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def le_of_eq(+a: Nat, -b: Nat, e: {a == b : Nat}) -> {Nat.is_le(a, b) == True{} : Bool}:
  %e : {Nat.is_le(a, _) == True{} : Bool}
  le_refl(a)

def le_zero(+a: Nat, e: {Nat.is_le(a, 0n) == True{} : Bool}) -> {a == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      Empty.absurd({1n+p == 0n : Nat}, false_true(e))

def not_lt_zero(+a: Nat, e: {Nat.is_lt(a, 0n) == True{} : Bool}) -> Empty:
  match a:
    case 0n:
      false_true(e)
    case 1n+p:
      false_true(e)

def lt_succ(+a: Nat) -> {Nat.is_lt(a, 1n+a) == True{} : Bool}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      lt_succ(p)

def le_succ(+a: Nat) -> {Nat.is_le(a, 1n+a) == True{} : Bool}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      le_succ(p)

def le_trans(+a: Nat, +b: Nat, +c: Nat, x: {Nat.is_le(a, b) == True{} : Bool},
    y: {Nat.is_le(b, c) == True{} : Bool}) -> {Nat.is_le(a, c) == True{} : Bool}:
  match a b c:
    case 0n _ _:
      zero_le(c)
    case 1n++p 0n _:
      Empty.absurd({Nat.is_le(1n+p, c) == True{} : Bool}, false_true(x))
    case 1n++p 1n++q 0n:
      Empty.absurd({Nat.is_le(1n+p, 0n) == True{} : Bool}, false_true(y))
    case 1n++p 1n++q 1n++r:
      le_trans(p, q, r, x, y)

def le_antisym(+a: Nat, +b: Nat, x: {Nat.is_le(a, b) == True{} : Bool},
    y: {Nat.is_le(b, a) == True{} : Bool}) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n++q:
      Empty.absurd({0n == 1n+q : Nat}, false_true(y))
    case 1n++p 0n:
      Empty.absurd({1n+p == 0n : Nat}, false_true(x))
    case 1n++p 1n++q:
      succ_cong(p, q, le_antisym(p, q, x, y))

def lt_le(+a: Nat, +b: Nat, e: {Nat.is_lt(a, b) == True{} : Bool}) ->
    {Nat.is_le(a, b) == True{} : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n++q:
      {==}
    case 1n++p 0n:
      Empty.absurd({Nat.is_le(1n+p, 0n) == True{} : Bool}, false_true(e))
    case 1n++p 1n++q:
      lt_le(p, q, e)

# a < b is 1+a <= b
def lt_succ_le(+a: Nat, +b: Nat) -> {Nat.is_lt(a, b) == Nat.is_le(1n+a, b) : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n++q:
      Equal.sym(Bool, Nat.is_le(0n, q), True{}, zero_le(q))
    case 1n++p 0n:
      {==}
    case 1n++p 1n++q:
      lt_succ_le(p, q)

def succ_le_of_lt(+a: Nat, +b: Nat, e: {Nat.is_lt(a, b) == True{} : Bool}) ->
    {Nat.is_le(1n+a, b) == True{} : Bool}:
  %lt_succ_le(a, b) : {_ == True{} : Bool}
  e

def lt_of_succ_le(+a: Nat, +b: Nat, e: {Nat.is_le(1n+a, b) == True{} : Bool}) ->
    {Nat.is_lt(a, b) == True{} : Bool}:
  Equal.trans(Bool, Nat.is_lt(a, b), Nat.is_le(1n+a, b), True{}, lt_succ_le(a, b), e)

def le_lt_trans(+a: Nat, +b: Nat, +c: Nat, x: {Nat.is_le(a, b) == True{} : Bool},
    y: {Nat.is_lt(b, c) == True{} : Bool}) -> {Nat.is_lt(a, c) == True{} : Bool}:
  lt_of_succ_le(a, c, le_trans(1n+a, 1n+b, c, x, succ_le_of_lt(b, c, y)))

def lt_le_trans(+a: Nat, +b: Nat, +c: Nat, x: {Nat.is_lt(a, b) == True{} : Bool},
    y: {Nat.is_le(b, c) == True{} : Bool}) -> {Nat.is_lt(a, c) == True{} : Bool}:
  lt_of_succ_le(a, c, le_trans(1n+a, b, c, succ_le_of_lt(a, b, x), y))

def lt_trans(+a: Nat, +b: Nat, +c: Nat, x: {Nat.is_lt(a, b) == True{} : Bool},
    y: {Nat.is_lt(b, c) == True{} : Bool}) -> {Nat.is_lt(a, c) == True{} : Bool}:
  lt_le_trans(a, b, c, x, lt_le(b, c, y))

def lt_not_le(+a: Nat, +b: Nat, x: {Nat.is_lt(a, b) == True{} : Bool},
    y: {Nat.is_le(b, a) == True{} : Bool}) -> Empty:
  true_false(Equal.trans(Bool, True{}, Nat.is_lt(a, a), False{},
    Equal.sym(Bool, Nat.is_lt(a, a), True{}, lt_le_trans(a, b, a, x, y)), lt_irrefl(a)))

def lt_or_ge(+a: Nat, +b: Nat) ->
    {Nat.is_lt(a, b) == True{} : Bool} | {Nat.is_le(b, a) == True{} : Bool}:
  match a b:
    case 0n 0n:
      Inr{{==}}
    case 0n 1n++q:
      Inl{{==}}
    case 1n++p 0n:
      Inr{{==}}
    case 1n++p 1n++q:
      lt_or_ge(p, q)

def le_or_gt(+a: Nat, +b: Nat) ->
    {Nat.is_le(a, b) == True{} : Bool} | {Nat.is_lt(b, a) == True{} : Bool}:
  match a b:
    case 0n 0n:
      Inl{{==}}
    case 0n 1n++q:
      Inl{{==}}
    case 1n++p 0n:
      Inr{{==}}
    case 1n++p 1n++q:
      le_or_gt(p, q)

def tri_succ(-a: Nat, -b: Nat,
    t: {Nat.is_lt(a, b) == True{} : Bool} | ({a == b : Nat} | {Nat.is_lt(b, a) == True{} : Bool})) ->
    {Nat.is_lt(1n+a, 1n+b) == True{} : Bool} |
      ({1n+a == 1n+b : Nat} | {Nat.is_lt(1n+b, 1n+a) == True{} : Bool}):
  match t:
    case Inl{x}:
      Inl{x}
    case Inr{u}:
      match u:
        case Inl{e}:
          Inr{Inl{succ_cong(a, b, e)}}
        case Inr{y}:
          Inr{Inr{y}}

def trichotomy(+a: Nat, +b: Nat) ->
    {Nat.is_lt(a, b) == True{} : Bool} | ({a == b : Nat} | {Nat.is_lt(b, a) == True{} : Bool}):
  match a b:
    case 0n 0n:
      Inr{Inl{{==}}}
    case 0n 1n++q:
      Inl{{==}}
    case 1n++p 0n:
      Inr{Inr{{==}}}
    case 1n++p 1n++q:
      tri_succ(p, q, trichotomy(p, q))

def lt_of_le_false(+a: Nat, +b: Nat, e: {Nat.is_le(a, b) == False{} : Bool}) ->
    {Nat.is_lt(b, a) == True{} : Bool}:
  match a b:
    case 0n 0n:
      Empty.absurd({False{} == True{} : Bool}, true_false(e))
    case 0n 1n++q:
      Empty.absurd({Nat.is_lt(1n+q, 0n) == True{} : Bool}, true_false(e))
    case 1n++p 0n:
      {==}
    case 1n++p 1n++q:
      lt_of_le_false(p, q, e)

def le_of_lt_false(+a: Nat, +b: Nat, e: {Nat.is_lt(a, b) == False{} : Bool}) ->
    {Nat.is_le(b, a) == True{} : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n++q:
      Empty.absurd({Nat.is_le(1n+q, 0n) == True{} : Bool}, true_false(e))
    case 1n++p 0n:
      {==}
    case 1n++p 1n++q:
      le_of_lt_false(p, q, e)

# Order with addition and multiplication

def add_le_add_l(+c: Nat, -a: Nat, -b: Nat, e: {Nat.is_le(a, b) == True{} : Bool}) ->
    {Nat.is_le(Nat.add(c, a), Nat.add(c, b)) == True{} : Bool}:
  match c:
    case 0n:
      e
    case 1n++p:
      add_le_add_l(p, a, b, e)

def add_lt_add_l(+c: Nat, -a: Nat, -b: Nat, e: {Nat.is_lt(a, b) == True{} : Bool}) ->
    {Nat.is_lt(Nat.add(c, a), Nat.add(c, b)) == True{} : Bool}:
  match c:
    case 0n:
      e
    case 1n++p:
      add_lt_add_l(p, a, b, e)

def add_le_add_r(+a: Nat, +b: Nat, +c: Nat, e: {Nat.is_le(a, b) == True{} : Bool}) ->
    {Nat.is_le(Nat.add(a, c), Nat.add(b, c)) == True{} : Bool}:
  %add_comm(c, a) : {Nat.is_le(_, Nat.add(b, c)) == True{} : Bool}
  %add_comm(c, b) : {Nat.is_le(Nat.add(c, a), _) == True{} : Bool}
  add_le_add_l(c, a, b, e)

def add_lt_add_r(+a: Nat, +b: Nat, +c: Nat, e: {Nat.is_lt(a, b) == True{} : Bool}) ->
    {Nat.is_lt(Nat.add(a, c), Nat.add(b, c)) == True{} : Bool}:
  %add_comm(c, a) : {Nat.is_lt(_, Nat.add(b, c)) == True{} : Bool}
  %add_comm(c, b) : {Nat.is_lt(Nat.add(c, a), _) == True{} : Bool}
  add_lt_add_l(c, a, b, e)

def add_le_add(+a: Nat, +b: Nat, +c: Nat, +d: Nat, x: {Nat.is_le(a, b) == True{} : Bool},
    y: {Nat.is_le(c, d) == True{} : Bool}) ->
    {Nat.is_le(Nat.add(a, c), Nat.add(b, d)) == True{} : Bool}:
  le_trans(Nat.add(a, c), Nat.add(b, c), Nat.add(b, d),
    add_le_add_r(a, b, c, x), add_le_add_l(b, c, d, y))

def le_add_r(+a: Nat, +b: Nat) -> {Nat.is_le(a, Nat.add(a, b)) == True{} : Bool}:
  match a:
    case 0n:
      zero_le(b)
    case 1n++p:
      le_add_r(p, b)

def le_add_l(+a: Nat, +b: Nat) -> {Nat.is_le(b, Nat.add(a, b)) == True{} : Bool}:
  %add_comm(b, a) : {Nat.is_le(b, _) == True{} : Bool}
  le_add_r(b, a)

def mul_le_mul_l(+c: Nat, +a: Nat, +b: Nat, +e: {Nat.is_le(a, b) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(c, a), Nat.mul(c, b)) == True{} : Bool}:
  match c:
    case 0n:
      {==}
    case 1n++p:
      add_le_add(a, b, Nat.mul(p, a), Nat.mul(p, b), e, mul_le_mul_l(p, a, b, e))

def mul_le_mul_r(+a: Nat, +b: Nat, +c: Nat, e: {Nat.is_le(a, b) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(a, c), Nat.mul(b, c)) == True{} : Bool}:
  %mul_comm(c, a) : {Nat.is_le(_, Nat.mul(b, c)) == True{} : Bool}
  %mul_comm(c, b) : {Nat.is_le(Nat.mul(c, a), _) == True{} : Bool}
  mul_le_mul_l(c, a, b, e)

def mul_le_mul(+a: Nat, +b: Nat, +c: Nat, +d: Nat, x: {Nat.is_le(a, b) == True{} : Bool},
    y: {Nat.is_le(c, d) == True{} : Bool}) ->
    {Nat.is_le(Nat.mul(a, c), Nat.mul(b, d)) == True{} : Bool}:
  le_trans(Nat.mul(a, c), Nat.mul(b, c), Nat.mul(b, d),
    mul_le_mul_r(a, b, c, x), mul_le_mul_l(b, c, d, y))

# The multiplier is 1+c, so it is positive.
def mul_lt_mul_l(+c: Nat, +a: Nat, +b: Nat, +e: {Nat.is_lt(a, b) == True{} : Bool}) ->
    {Nat.is_lt(Nat.mul(1n+c, a), Nat.mul(1n+c, b)) == True{} : Bool}:
  lt_le_trans(Nat.add(a, Nat.mul(c, a)), Nat.add(b, Nat.mul(c, a)), Nat.add(b, Nat.mul(c, b)),
    add_lt_add_r(a, b, Nat.mul(c, a), e),
    add_le_add_l(b, Nat.mul(c, a), Nat.mul(c, b), mul_le_mul_l(c, a, b, lt_le(a, b, e))))

# Positive products

def mul_pos(+a: Nat, +b: Nat, x: {Nat.is_lt(0n, a) == True{} : Bool},
    y: {Nat.is_lt(0n, b) == True{} : Bool}) -> {Nat.is_lt(0n, Nat.mul(a, b)) == True{} : Bool}:
  match a b:
    case 0n 0n:
      Empty.absurd({False{} == True{} : Bool}, false_true(x))
    case 0n 1n++q:
      Empty.absurd({False{} == True{} : Bool}, false_true(x))
    case 1n++p 0n:
      Empty.absurd({Nat.is_lt(0n, Nat.mul(1n+p, 0n)) == True{} : Bool}, false_true(y))
    case 1n++p 1n++q:
      {==}

def pos_of_mul_l(+a: Nat, -b: Nat, e: {Nat.is_lt(0n, Nat.mul(a, b)) == True{} : Bool}) ->
    {Nat.is_lt(0n, a) == True{} : Bool}:
  match a:
    case 0n:
      e
    case 1n+p:
      {==}

def pos_of_mul_r(+a: Nat, +b: Nat, e: {Nat.is_lt(0n, Nat.mul(a, b)) == True{} : Bool}) ->
    {Nat.is_lt(0n, b) == True{} : Bool}:
  match b:
    case 0n:
      Equal.trans(Bool, False{}, Nat.is_lt(0n, Nat.mul(a, 0n)), True{},
        Equal.cong(Nat, Bool, x => Nat.is_lt(0n, x), 0n, Nat.mul(a, 0n),
          Equal.sym(Nat, Nat.mul(a, 0n), 0n, mul_zero(a))),
        e)
    case 1n+p:
      {==}

def le_mul_l(+a: Nat, +b: Nat, pa: {Nat.is_lt(0n, a) == True{} : Bool}) ->
    {Nat.is_le(b, Nat.mul(a, b)) == True{} : Bool}:
  match a:
    case 0n:
      Empty.absurd({Nat.is_le(b, 0n) == True{} : Bool}, false_true(pa))
    case 1n++p:
      le_add_r(b, Nat.mul(p, b))

def le_mul_r(+a: Nat, +b: Nat, pb: {Nat.is_lt(0n, b) == True{} : Bool}) ->
    {Nat.is_le(a, Nat.mul(a, b)) == True{} : Bool}:
  %mul_comm(b, a) : {Nat.is_le(a, _) == True{} : Bool}
  le_mul_l(b, a, pb)

def factor_le_l(+a: Nat, +b: Nat, e: {Nat.is_lt(0n, Nat.mul(a, b)) == True{} : Bool}) ->
    {Nat.is_le(a, Nat.mul(a, b)) == True{} : Bool}:
  le_mul_r(a, b, pos_of_mul_r(a, b, e))

def factor_le_r(+a: Nat, +b: Nat, e: {Nat.is_lt(0n, Nat.mul(a, b)) == True{} : Bool}) ->
    {Nat.is_le(b, Nat.mul(a, b)) == True{} : Bool}:
  le_mul_l(a, b, pos_of_mul_l(a, b, e))

# Inventory.covers and differences

def covers_of_le(+a: Nat, +b: Nat, e: {Nat.is_le(a, b) == True{} : Bool}) -> Inv.covers(a, b):
  match a b:
    case 0n _:
      Unit{}
    case 1n++p 0n:
      Empty.absurd(Empty, false_true(e))
    case 1n++p 1n++q:
      covers_of_le(p, q, e)

def le_of_covers(+a: Nat, +b: Nat, x: Inv.covers(a, b)) -> {Nat.is_le(a, b) == True{} : Bool}:
  match a:
    case 0n:
      zero_le(b)
    case 1n++p:
      match b:
        case 0n:
          match x:
        case 1n++q:
          le_of_covers(p, q, x)

def le_diff(+a: Nat, +b: Nat, e: {Nat.is_le(a, b) == True{} : Bool}) ->
    (&d: Nat -> {Nat.add(a, d) == b : Nat}):
  Inv.slack(a, b, covers_of_le(a, b, e))

def le_of_diff(+a: Nat, -b: Nat, +d: Nat, e: {Nat.add(a, d) == b : Nat}) ->
    {Nat.is_le(a, b) == True{} : Bool}:
  %e : {Nat.is_le(a, _) == True{} : Bool}
  le_add_r(a, d)

def add_sub_of_le(+a: Nat, +b: Nat, e: {Nat.is_le(a, b) == True{} : Bool}) ->
    {Nat.add(a, Nat.sub(b, a)) == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n++q:
      {==}
    case 1n++p 0n:
      Empty.absurd({Nat.add(1n+p, Nat.sub(0n, 1n+p)) == 0n : Nat}, false_true(e))
    case 1n++p 1n++q:
      succ_cong(Nat.add(p, Nat.sub(q, p)), q, add_sub_of_le(p, q, e))

# Division

# The wrap-around step: a full remainder 1+r moves into the quotient.
def divmod_wrap(+x: Nat, +r: Nat, +n: Nat) ->
    {Nat.add(x, Nat.add(r, 1n+n)) == Nat.add(Nat.add(1n+r, x), n) : Nat}:
  Equal.trans(Nat, Nat.add(x, Nat.add(r, 1n+n)), Nat.add(x, 1n+Nat.add(r, n)),
    1n+Nat.add(Nat.add(r, x), n),
    Equal.cong(Nat, Nat, y => Nat.add(x, y), Nat.add(r, 1n+n), 1n+Nat.add(r, n), add_succ(r, n)),
    Equal.trans(Nat, Nat.add(x, 1n+Nat.add(r, n)), 1n+Nat.add(x, Nat.add(r, n)),
      1n+Nat.add(Nat.add(r, x), n),
      add_succ(x, Nat.add(r, n)),
      succ_cong(Nat.add(x, Nat.add(r, n)), Nat.add(Nat.add(r, x), n),
        Equal.sym(Nat, Nat.add(Nat.add(r, x), n), Nat.add(x, Nat.add(r, n)),
          Equal.trans(Nat, Nat.add(Nat.add(r, x), n), Nat.add(r, Nat.add(x, n)),
            Nat.add(x, Nat.add(r, n)),
            add_assoc(r, x, n), add_left_comm(r, x, n))))))

# Loop invariant: the divisor is 1+k and lhs is what the loop has consumed.
def DivInv(-res: Nat & Nat, -lhs: Nat, -k: Nat) -> Type:
  &q: Nat -> &s: Nat ->
    ({res == (q, s) : Nat & Nat} &
    ({lhs == Nat.add(Nat.mul(q, 1n+k), s) : Nat} &
    {Nat.is_le(s, k) == True{} : Bool}))

def div_shift(-res: Nat & Nat, -a: Nat, -b: Nat, -k: Nat, e: {a == b : Nat},
    x: DivInv(res, b, k)) -> DivInv(res, a, k):
  %Equal.sym(Nat, a, b, e) : DivInv(res, _, k)
  x

def divmod_go(+n: Nat, +m: Nat, +d: Nat, +r: Nat, -k: Nat, e: {Nat.add(m, r) == k : Nat}) ->
    DivInv(Nat.divmod.go(n, m, d, r), Nat.add(Nat.mul(d, 1n+k), Nat.add(r, n)), k):
  match n:
    case 0n:
      (d, (r, ({==}, (
        Equal.cong(Nat, Nat, x => Nat.add(Nat.mul(d, 1n+k), x), Nat.add(r, 0n), r, add_zero(r)),
        Equal.trans(Bool, Nat.is_le(r, k), Nat.is_le(r, Nat.add(m, r)), True{},
          Equal.cong(Nat, Bool, x => Nat.is_le(r, x), k, Nat.add(m, r),
            Equal.sym(Nat, Nat.add(m, r), k, e)),
          le_add_l(m, r))))))
    case 1n++np:
      match m:
        case 0n:
          %e : DivInv(Nat.divmod.go(np, r, 1n+d, 0n),
            Nat.add(Nat.mul(d, 1n+_), Nat.add(r, 1n+np)), _)
          div_shift(Nat.divmod.go(np, r, 1n+d, 0n),
            Nat.add(Nat.mul(d, 1n+r), Nat.add(r, 1n+np)), Nat.add(Nat.mul(1n+d, 1n+r), np), r,
            divmod_wrap(Nat.mul(d, 1n+r), r, np),
            divmod_go(np, r, 1n+d, 0n, r, add_zero(r)))
        case 1n++mp:
          div_shift(Nat.divmod.go(np, mp, d, 1n+r),
            Nat.add(Nat.mul(d, 1n+k), Nat.add(r, 1n+np)),
            Nat.add(Nat.mul(d, 1n+k), 1n+Nat.add(r, np)), k,
            Equal.cong(Nat, Nat, x => Nat.add(Nat.mul(d, 1n+k), x), Nat.add(r, 1n+np),
              1n+Nat.add(r, np), add_succ(r, np)),
            divmod_go(np, mp, d, 1n+r, k,
              Equal.trans(Nat, Nat.add(mp, 1n+r), 1n+Nat.add(mp, r), k, add_succ(mp, r), e)))

# q and r are Nat.divmod's own result.
def DivSpec(-a: Nat, -k: Nat) -> Type:
  &q: Nat -> &r: Nat ->
    ({Nat.divmod(a, 1n+k) == (q, r) : Nat & Nat} &
    ({a == Nat.add(Nat.mul(q, 1n+k), r) : Nat} & {Nat.is_lt(r, 1n+k) == True{} : Bool}))

def divmod_done(-a: Nat, +k: Nat, x: DivInv(Nat.divmod(a, 1n+k), a, k)) -> DivSpec(a, k):
  (q, w) = x
  (+r, w2) = w
  (run, w3) = w2
  (val, bound) = w3
  (q, (r, (run, (val,
    Equal.trans(Bool, Nat.is_lt(r, 1n+k), Nat.is_le(r, k), True{},
      lt_succ_le(r, 1n+k), bound)))))

def divmod_spec(+a: Nat, +k: Nat) -> DivSpec(a, k):
  divmod_done(a, k, divmod_go(a, k, 0n, 0n, k, add_zero(k)))

def DivMod(-a: Nat, -b: Nat) -> Type:
  {a == Nat.add(Nat.mul(Nat.div(a, b), b), Nat.mod(a, b)) : Nat} &
    {Nat.is_lt(Nat.mod(a, b), b) == True{} : Bool}

def div_mod_done(-a: Nat, -k: Nat, x: DivSpec(a, k)) -> DivMod(a, 1n+k):
  (q, w) = x
  (r, w2) = w
  (run, w3) = w2
  %Equal.sym(Nat & Nat, Nat.divmod(a, 1n+k), (q, r), run) :
    ({a == Nat.add(Nat.mul(Nat.div.go(_), 1n+k), Nat.mod.go(_)) : Nat} &
    {Nat.is_lt(Nat.mod.go(_), 1n+k) == True{} : Bool})
  w3

def div_mod(+a: Nat, +b: Nat, pb: {Nat.is_lt(0n, b) == True{} : Bool}) -> DivMod(a, b):
  match b:
    case 0n:
      Empty.absurd(DivMod(a, 0n), false_true(pb))
    case 1n++k:
      div_mod_done(a, k, divmod_spec(a, k))
