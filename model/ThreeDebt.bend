import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The supply of AnySupply as an Arrive.Arrival. In a tick an inlet brings one
# item or none, and its debt (AnySupply.owed) stays below one item. What waits
# and the debt together cover the credit that the print's proof counts with: an
# item and a debt of 1 + p are worth the same.

# n / (1 + p) items are promised a tick, d is the debt before it and e after it,
# unless the inlet is full then. some: what the tick brought in all, n or more.
def Booked(+n: Nat, +p: Nat, +b: Nat, +d: Nat, +e: Nat) -> Data:
  Sigma<&2, &2, Nat, +some => M.Both(T.Le(n, some), {Nat.add(e, Nat.mul(b, 1n+p)) == Nat.add(some, d) : Nat})>

def paid(over: Bool, +n: Nat, +p: Nat, +d: Nat, +low: T.Le(d, p), +is0: {Nat.is_le(1n+p, Nat.add(n, d)) == over : Bool}) -> Booked(n, p, 1n, d, Nat.sub(Nat.add(n, d), 1n+p)):
  match over:
    case True{}:
      (n, (A.le_refl(n), (%Equal.sym(Nat, Nat.mul(1n, 1n+p), 1n+p, A.one_mul(1n+p)) : {Nat.add(Nat.sub(Nat.add(n, d), 1n+p), _) == Nat.add(n, d) : Nat}
        Equal.trans(Nat, Nat.add(Nat.sub(Nat.add(n, d), 1n+p), 1n+p), Nat.add(1n+p, Nat.sub(Nat.add(n, d), 1n+p)), Nat.add(n, d),
          A.add_comm(Nat.sub(Nat.add(n, d), 1n+p), 1n+p), A.add_sub_of_le(1n+p, Nat.add(n, d), is0)))))
    case False{}:
      +back = {A.add_sub_of_le(d, 1n+p, A.le_trans(d, p, 1n+p, low, A.le_succ(p))) : {Nat.add(d, Nat.sub(1n+p, d)) == 1n+p : Nat}}
      +less = {A.succ_le_of_lt(Nat.add(n, d), 1n+p, A.lt_of_le_false(1n+p, Nat.add(n, d), is0)) : T.Le(1n+Nat.add(n, d), 1n+p)}
      %Equal.sym(Nat, Nat.sub(Nat.add(n, d), 1n+p), 0n, S.sub_none(Nat.add(n, d), 1n+p, is0)) : Booked(n, p, 1n, d, _)
      (Nat.sub(1n+p, d), (T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.Plus{T.V{2n}, T.V{1n}}}],
          [n, Nat.sub(1n+p, d), d, p], (less, (A.le_of_eq(1n+p, Nat.add(d, Nat.sub(1n+p, d)), Equal.sym(Nat, Nat.add(d, Nat.sub(1n+p, d)), 1n+p, back)), Unit{})), {==}),
        (%Equal.sym(Nat, Nat.mul(1n, 1n+p), 1n+p, A.one_mul(1n+p)) : {_ == Nat.add(Nat.sub(1n+p, d), d) : Nat}
          %A.add_comm(d, Nat.sub(1n+p, d)) : {1n+p == _ : Nat}
          Equal.sym(Nat, Nat.add(d, Nat.sub(1n+p, d)), 1n+p, back))))

def booked(came: Bool, +n: Nat, +p: Nat, +d: Nat, +low: T.Le(d, p)) -> Booked(n, p, M.ones(came), d, S.owed(False{}, R.Rate{n, p}, came, d)):
  match came:
    case True{}:
      paid(Nat.is_le(1n+p, Nat.add(n, d)), n, p, d, low, {==})
    case False{}:
      (n, (A.le_refl(n), A.add_zero(Nat.add(n, d))))

# The books in units of a debt, 1 + p to an item.
def units(+rest: Nat, +k: Nat, +b: Nat, +l: Nat, +u: Nat, +sum: {Nat.add(rest, k) == Nat.add(b, l) : Nat}) -> {Nat.add(Nat.mul(rest, u), Nat.mul(k, u)) == Nat.add(Nat.mul(b, u), Nat.mul(l, u)) : Nat}:
  %A.add_mul(rest, k, u) : {_ == Nat.add(Nat.mul(b, u), Nat.mul(l, u)) : Nat}
  %A.add_mul(b, l, u) : {Nat.mul(Nat.add(rest, k), u) == _ : Nat}
  Equal.cong(Nat, Nat, x => Nat.mul(x, u), Nat.add(rest, k), Nat.add(b, l), sum)

def all_sum(+ru: Nat, +ku: Nat, +bu: Nat, +lu: Nat, +e: Nat, +d: Nat, +some: Nat, +a: {Nat.add(ru, ku) == Nat.add(bu, lu) : Nat}, +b: {Nat.add(e, bu) == Nat.add(some, d) : Nat}) ->
    {Nat.add(Nat.add(ru, e), ku) == Nat.add(some, Nat.add(lu, d)) : Nat}:
  A.le_antisym(Nat.add(Nat.add(ru, e), ku), Nat.add(some, Nat.add(lu, d)),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{1n}}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{4n}, T.V{2n}}, T.Plus{T.V{6n}, T.V{5n}}}],
      [ru, ku, bu, lu, e, d, some], (A.le_of_eq(Nat.add(ru, ku), Nat.add(bu, lu), a), (A.le_of_eq(Nat.add(e, bu), Nat.add(some, d), b), Unit{})), {==}),
    T.lin(T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.V{5n}}}, T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{1n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}, T.Claim{T.Plus{T.V{6n}, T.V{5n}}, T.Plus{T.V{4n}, T.V{2n}}}],
      [ru, ku, bu, lu, e, d, some], (A.le_of_eq(Nat.add(bu, lu), Nat.add(ru, ku), Equal.sym(Nat, Nat.add(ru, ku), Nat.add(bu, lu), a)), (A.le_of_eq(Nat.add(some, d), Nat.add(e, bu), Equal.sym(Nat, Nat.add(e, bu), Nat.add(some, d), b)), Unit{})), {==}))

def min_a(+a: Nat, +b: Nat) -> T.Le(Nat.min(a, b), a):
  match a b:
    case 0n y:
      {==}
    case 1n+x 0n:
      {==}
    case 1n++x 1n++y:
      min_a(x, y)

def min_b(+a: Nat, +b: Nat) -> T.Le(Nat.min(a, b), b):
  match a b:
    case 0n y:
      A.zero_le(y)
    case 1n+x 0n:
      {==}
    case 1n++x 1n++y:
      min_b(x, y)

def over_five(x: Nat, +is0: {Nat.is_le(5n, Nat.min(5n+x, 5n)) == False{} : Bool}) -> Empty:
  match x:
    case 0n:
      A.true_false(is0)
    case 1n+y:
      A.true_false(is0)

def under_five(rest: Nat, +is0: {Nat.is_le(5n, Nat.min(rest, 5n)) == False{} : Bool}) -> {Nat.min(rest, 5n) == rest : Nat}:
  match rest:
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
    case 5n+x:
      Empty.absurd({Nat.min(5n+x, 5n) == 5n+x : Nat}, over_five(x, is0))

# Five or more wait: five stay. Else all do.
def stays(full: Bool, +rest: Nat, +u: Nat, +came: Bool, +n: Nat, +p: Nat, +d: Nat, +is0: {Nat.is_le(5n, Nat.min(rest, 5n)) == full : Bool}) ->
    T.Le(Nat.min(Nat.add(Nat.mul(rest, u), S.owed(False{}, R.Rate{n, p}, came, d)), Nat.mul(5n, u)), Nat.add(Nat.mul(Nat.min(rest, 5n), u), S.owed(full, R.Rate{n, p}, came, d))):
  match full:
    case True{}:
      %Equal.sym(Nat, Nat.add(Nat.mul(Nat.min(rest, 5n), u), 0n), Nat.mul(Nat.min(rest, 5n), u), A.add_zero(Nat.mul(Nat.min(rest, 5n), u))) : T.Le(Nat.min(Nat.add(Nat.mul(rest, u), S.owed(False{}, R.Rate{n, p}, came, d)), Nat.mul(5n, u)), _)
      A.le_trans(Nat.min(Nat.add(Nat.mul(rest, u), S.owed(False{}, R.Rate{n, p}, came, d)), Nat.mul(5n, u)), Nat.mul(5n, u), Nat.mul(Nat.min(rest, 5n), u),
        min_b(Nat.add(Nat.mul(rest, u), S.owed(False{}, R.Rate{n, p}, came, d)), Nat.mul(5n, u)), A.mul_le_mul_r(5n, Nat.min(rest, 5n), u, is0))
    case False{}:
      %Equal.sym(Nat, Nat.min(rest, 5n), rest, under_five(rest, is0)) : T.Le(Nat.min(Nat.add(Nat.mul(rest, u), S.owed(False{}, R.Rate{n, p}, came, d)), Nat.mul(5n, u)), Nat.add(Nat.mul(_, u), S.owed(False{}, R.Rate{n, p}, came, d)))
      min_a(Nat.add(Nat.mul(rest, u), S.owed(False{}, R.Rate{n, p}, came, d)), Nat.mul(5n, u))

# The last item that waits could not get in, or none waits.
def ends(rest: Nat, +u: Nat, +e: Nat, -Shut: Data, +low: T.Le(1n+e, u), shut: T.Le(1n+rest, 1n) | Shut) -> T.Le(1n+Nat.add(Nat.mul(rest, u), e), u) | Shut:
  match rest shut:
    case 0n x:
      Inl{low}
    case 1n+r Inl{x}:
      Empty.absurd(T.Le(1n+Nat.add(Nat.mul(1n+r, u), e), u) | Shut, A.false_true(x))
    case 1n+r Inr{x}:
      Inr{x}

# Full: the inlet owes nothing, but the item that waits shows that the belt is shut.
def ends_full(rest: Nat, -T0: Type, -Shut: Data, +is0: M.Yes(Nat.is_le(5n, Nat.min(rest, 5n))), shut: T.Le(1n+rest, 1n) | Shut) -> T0 | Shut:
  match rest shut:
    case 0n x:
      Empty.absurd(T0 | Shut, A.false_true(is0))
    case 1n+r Inl{x}:
      Empty.absurd(T0 | Shut, A.false_true(x))
    case 1n+r Inr{x}:
      Inr{x}

def ended(full: Bool, +rest: Nat, +came: Bool, +n: Nat, +p: Nat, +d: Nat, -Shut: Data, +is0: {Nat.is_le(5n, Nat.min(rest, 5n)) == full : Bool}, +low: T.Le(S.owed(full, R.Rate{n, p}, came, d), p), shut: T.Le(1n+rest, 1n) | Shut) ->
    T.Le(1n+Nat.add(Nat.mul(rest, 1n+p), S.owed(False{}, R.Rate{n, p}, came, d)), 1n+p) | Shut:
  match full:
    case True{}:
      ends_full(rest, T.Le(1n+Nat.add(Nat.mul(rest, 1n+p), S.owed(False{}, R.Rate{n, p}, came, d)), 1n+p), Shut, is0, shut)
    case False{}:
      ends(rest, 1n+p, S.owed(False{}, R.Rate{n, p}, came, d), Shut, low, shut)

# The debt after a tick that left rest items: the inlet is full if it holds five.
def debt(+rest: Nat, +n: Nat, +p: Nat, +came: Bool, +d: Nat) -> Nat:
  S.owed(Nat.is_le(5n, Nat.min(rest, 5n)), R.Rate{n, p}, came, d)

# l items waited and the debt was d. k went in, rest are left, five of them stay.
def Credited(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +unit: Nat, +level: Nat, -Shut: Data) -> Type:
  &h:Nat -> (Arr.Arrival(g, owed, q, k, h, Shut) & Arr.Covered(h, q, unit, level))

def covers_more(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +unit: Nat, +rest: Nat, +level: Nat, -Shut: Data, +le: T.Le(Nat.min(rest, Nat.mul(5n, unit)), level), c: Arr.Credits(g, owed, q, k, unit, rest, Shut)) -> Credited(g, owed, q, k, unit, level, Shut):
  (+h, x) = c
  (came, +cov) = x
  (h, (came, A.le_trans(Nat.mul(h, unit), Nat.mul(q, Nat.min(rest, Nat.mul(5n, unit))), Nat.mul(q, level), cov, A.mul_le_mul_l(q, Nat.min(rest, Nat.mul(5n, unit)), level, le))))

law credit_on:
  for +g: Nat
  for +owed: Nat
  for +q: Nat
  for +k: Nat
  for +n: Nat
  for +p: Nat
  for +l: Nat
  for +d: Nat
  for +came: Bool
  for +rest: Nat
  for -Shut: Data
  for +qp: T.Le(1n, q)
  for +c: Arr.Covered(g, q, 1n+p, Nat.add(Nat.mul(l, 1n+p), d))
  for +in: T.Le(Nat.mul(owed, 1n+p), Nat.mul(q, n))
  for +was: T.Le(d, p)
  for +low: T.Le(debt(rest, n, p, came, d), p)
  for +sum: {Nat.add(rest, k) == Nat.add(M.ones(came), l) : Nat}
  for shut: T.Le(1n+rest, 1n) | Shut
  Credited(g, owed, q, k, 1n+p, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+p), debt(rest, n, p, came, d)), Shut)

def credit_go(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +n: Nat, +p: Nat, +l: Nat, +d: Nat, +came: Bool, +rest: Nat, -Shut: Data, +qp: T.Le(1n, q), +c: Arr.Covered(g, q, 1n+p, Nat.add(Nat.mul(l, 1n+p), d)),
  +in: T.Le(Nat.mul(owed, 1n+p), Nat.mul(q, n)), +low: T.Le(debt(rest, n, p, came, d), p), +sum: {Nat.add(rest, k) == Nat.add(M.ones(came), l) : Nat}, shut: T.Le(1n+rest, 1n) | Shut,
  b: Booked(n, p, M.ones(came), d, S.owed(False{}, R.Rate{n, p}, came, d))) -> Credited(g, owed, q, k, 1n+p, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+p), debt(rest, n, p, came, d)), Shut):
  (+some, x) = b
  (+more, +is0) = x
  covers_more(g, owed, q, k, 1n+p, Nat.add(Nat.mul(rest, 1n+p), S.owed(False{}, R.Rate{n, p}, came, d)), Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+p), debt(rest, n, p, came, d)), Shut,
    stays(Nat.is_le(5n, Nat.min(rest, 5n)), rest, 1n+p, came, n, p, d, {==}),
    Arr.arrival_of(g, owed, q, k, 1n+p, some, Nat.add(Nat.mul(l, 1n+p), d), Nat.add(Nat.mul(rest, 1n+p), S.owed(False{}, R.Rate{n, p}, came, d)), Shut, qp, c,
      A.le_trans(Nat.mul(owed, 1n+p), Nat.mul(q, n), Nat.mul(q, some), in, A.mul_le_mul_l(q, n, some, more)),
      all_sum(Nat.mul(rest, 1n+p), Nat.mul(k, 1n+p), Nat.mul(M.ones(came), 1n+p), Nat.mul(l, 1n+p), S.owed(False{}, R.Rate{n, p}, came, d), d, some, units(rest, k, M.ones(came), l, 1n+p, sum), is0),
      ended(Nat.is_le(5n, Nat.min(rest, 5n)), rest, came, n, p, d, Shut, {==}, low, shut)))

def credit_on(g, owed, q, k, n, p, l, d, came, rest, Shut, qp, c, in, was, low, sum, shut):
  credit_go(g, owed, q, k, n, p, l, d, came, rest, Shut, qp, c, in, low, sum, shut, booked(came, n, p, d, was))
