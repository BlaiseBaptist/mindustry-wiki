import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# How far a smelter is with its craft, under both timings, for any print.
# Craft(t, r, p): at least r more full steps come before the one that ends the
# craft, and under Nominal exactly r.

def gain(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      13421773
    case M.Nominal{}:
      1

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      536870912
    case M.Nominal{}:
      40

# The Nominal progress with r more steps to come before the last.
def left(r: Nat) -> U32:
  match r:
    case 0n:
      39
    case 1n:
      38
    case 2n:
      37
    case 3n:
      36
    case 4n:
      35
    case 5n:
      34
    case 6n:
      33
    case 7n:
      32
    case 8n:
      31
    case 9n:
      30
    case 10n:
      29
    case 11n:
      28
    case 12n:
      27
    case 13n:
      26
    case 14n:
      25
    case 15n:
      24
    case 16n:
      23
    case 17n:
      22
    case 18n:
      21
    case 19n:
      20
    case 20n:
      19
    case 21n:
      18
    case 22n:
      17
    case 23n:
      16
    case 24n:
      15
    case 25n:
      14
    case 26n:
      13
    case 27n:
      12
    case 28n:
      11
    case 29n:
      10
    case 30n:
      9
    case 31n:
      8
    case 32n:
      7
    case 33n:
      6
    case 34n:
      5
    case 35n:
      4
    case 36n:
      3
    case 37n:
      2
    case 38n:
      1
    case 39n:
      0
    case 40n+x:
      0

def Craft(t: M.Timing, +r: Nat, +p: U32) -> Data:
  match t:
    case M.Float{}:
      T.Ahead(r, p)
    case M.Nominal{}:
      M.Both(T.Le(r, 39n), {left(r) == p : U32})

def craft_most(t: M.Timing, +r: Nat, +p: U32, +c: Craft(t, r, p)) -> T.Le(r, 39n):
  match t:
    case M.Float{}:
      M.fst(T.Le(r, 39n), T.Below(p, T.lim(r)), c)
    case M.Nominal{}:
      M.fst(T.Le(r, 39n), {left(r) == p : U32}, c)

def craft_new(t: M.Timing) -> Craft(t, 39n, 0):
  match t:
    case M.Float{}:
      ({==}, {==})
    case M.Nominal{}:
      ({==}, {==})

def raised(+t: M.Timing, +p: U32) -> U32:
  M.rounded((p + gain(t) : U32))

# A step that doesn't end the craft. Exact: under Nominal it was not the last.
def Exact(t: M.Timing, +r: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(1n, r)

def nom_on(r: Nat, +le: T.Le(r, 39n), +e: {U32.is_lt(M.rounded((left(r) + 1 : U32)), 40) == True{} : Bool}) ->
    M.Both(T.Le(1n, r), M.Both({left(A.pred(r)) == M.within(M.rounded((left(r) + 1 : U32))) : U32},
      {T.pace(M.Nominal{}, left(r)) == M.within(M.rounded((left(r) + 1 : U32))) : U32})):
  match r:
    case 0n:
      Empty.absurd(M.Both(T.Le(1n, 0n), M.Both({left(0n) == M.within(M.rounded((left(0n) + 1 : U32))) : U32},
        {T.pace(M.Nominal{}, left(0n)) == M.within(M.rounded((left(0n) + 1 : U32))) : U32})), A.false_true(e))
    case 1n:
      ({==}, ({==}, {==}))
    case 2n:
      ({==}, ({==}, {==}))
    case 3n:
      ({==}, ({==}, {==}))
    case 4n:
      ({==}, ({==}, {==}))
    case 5n:
      ({==}, ({==}, {==}))
    case 6n:
      ({==}, ({==}, {==}))
    case 7n:
      ({==}, ({==}, {==}))
    case 8n:
      ({==}, ({==}, {==}))
    case 9n:
      ({==}, ({==}, {==}))
    case 10n:
      ({==}, ({==}, {==}))
    case 11n:
      ({==}, ({==}, {==}))
    case 12n:
      ({==}, ({==}, {==}))
    case 13n:
      ({==}, ({==}, {==}))
    case 14n:
      ({==}, ({==}, {==}))
    case 15n:
      ({==}, ({==}, {==}))
    case 16n:
      ({==}, ({==}, {==}))
    case 17n:
      ({==}, ({==}, {==}))
    case 18n:
      ({==}, ({==}, {==}))
    case 19n:
      ({==}, ({==}, {==}))
    case 20n:
      ({==}, ({==}, {==}))
    case 21n:
      ({==}, ({==}, {==}))
    case 22n:
      ({==}, ({==}, {==}))
    case 23n:
      ({==}, ({==}, {==}))
    case 24n:
      ({==}, ({==}, {==}))
    case 25n:
      ({==}, ({==}, {==}))
    case 26n:
      ({==}, ({==}, {==}))
    case 27n:
      ({==}, ({==}, {==}))
    case 28n:
      ({==}, ({==}, {==}))
    case 29n:
      ({==}, ({==}, {==}))
    case 30n:
      ({==}, ({==}, {==}))
    case 31n:
      ({==}, ({==}, {==}))
    case 32n:
      ({==}, ({==}, {==}))
    case 33n:
      ({==}, ({==}, {==}))
    case 34n:
      ({==}, ({==}, {==}))
    case 35n:
      ({==}, ({==}, {==}))
    case 36n:
      ({==}, ({==}, {==}))
    case 37n:
      ({==}, ({==}, {==}))
    case 38n:
      ({==}, ({==}, {==}))
    case 39n:
      ({==}, ({==}, {==}))
    case 40n++x:
      Empty.absurd(M.Both(T.Le(1n, 40n+x), M.Both({left(A.pred(40n+x)) == M.within(M.rounded((left(40n+x) + 1 : U32))) : U32},
        {T.pace(M.Nominal{}, left(40n+x)) == M.within(M.rounded((left(40n+x) + 1 : U32))) : U32})), A.false_true(le))

def nom_over(r: Nat, +le: T.Le(r, 39n), +e: {U32.is_lt(M.rounded((left(r) + 1 : U32)), 40) == False{} : Bool}) -> {r == 0n : Nat}:
  match r:
    case 0n:
      {==}
    case 1n:
      Empty.absurd({1n == 0n : Nat}, A.true_false(e))
    case 2n:
      Empty.absurd({2n == 0n : Nat}, A.true_false(e))
    case 3n:
      Empty.absurd({3n == 0n : Nat}, A.true_false(e))
    case 4n:
      Empty.absurd({4n == 0n : Nat}, A.true_false(e))
    case 5n:
      Empty.absurd({5n == 0n : Nat}, A.true_false(e))
    case 6n:
      Empty.absurd({6n == 0n : Nat}, A.true_false(e))
    case 7n:
      Empty.absurd({7n == 0n : Nat}, A.true_false(e))
    case 8n:
      Empty.absurd({8n == 0n : Nat}, A.true_false(e))
    case 9n:
      Empty.absurd({9n == 0n : Nat}, A.true_false(e))
    case 10n:
      Empty.absurd({10n == 0n : Nat}, A.true_false(e))
    case 11n:
      Empty.absurd({11n == 0n : Nat}, A.true_false(e))
    case 12n:
      Empty.absurd({12n == 0n : Nat}, A.true_false(e))
    case 13n:
      Empty.absurd({13n == 0n : Nat}, A.true_false(e))
    case 14n:
      Empty.absurd({14n == 0n : Nat}, A.true_false(e))
    case 15n:
      Empty.absurd({15n == 0n : Nat}, A.true_false(e))
    case 16n:
      Empty.absurd({16n == 0n : Nat}, A.true_false(e))
    case 17n:
      Empty.absurd({17n == 0n : Nat}, A.true_false(e))
    case 18n:
      Empty.absurd({18n == 0n : Nat}, A.true_false(e))
    case 19n:
      Empty.absurd({19n == 0n : Nat}, A.true_false(e))
    case 20n:
      Empty.absurd({20n == 0n : Nat}, A.true_false(e))
    case 21n:
      Empty.absurd({21n == 0n : Nat}, A.true_false(e))
    case 22n:
      Empty.absurd({22n == 0n : Nat}, A.true_false(e))
    case 23n:
      Empty.absurd({23n == 0n : Nat}, A.true_false(e))
    case 24n:
      Empty.absurd({24n == 0n : Nat}, A.true_false(e))
    case 25n:
      Empty.absurd({25n == 0n : Nat}, A.true_false(e))
    case 26n:
      Empty.absurd({26n == 0n : Nat}, A.true_false(e))
    case 27n:
      Empty.absurd({27n == 0n : Nat}, A.true_false(e))
    case 28n:
      Empty.absurd({28n == 0n : Nat}, A.true_false(e))
    case 29n:
      Empty.absurd({29n == 0n : Nat}, A.true_false(e))
    case 30n:
      Empty.absurd({30n == 0n : Nat}, A.true_false(e))
    case 31n:
      Empty.absurd({31n == 0n : Nat}, A.true_false(e))
    case 32n:
      Empty.absurd({32n == 0n : Nat}, A.true_false(e))
    case 33n:
      Empty.absurd({33n == 0n : Nat}, A.true_false(e))
    case 34n:
      Empty.absurd({34n == 0n : Nat}, A.true_false(e))
    case 35n:
      Empty.absurd({35n == 0n : Nat}, A.true_false(e))
    case 36n:
      Empty.absurd({36n == 0n : Nat}, A.true_false(e))
    case 37n:
      Empty.absurd({37n == 0n : Nat}, A.true_false(e))
    case 38n:
      Empty.absurd({38n == 0n : Nat}, A.true_false(e))
    case 39n:
      Empty.absurd({39n == 0n : Nat}, A.true_false(e))
    case 40n++x:
      Empty.absurd({40n+x == 0n : Nat}, A.false_true(le))

def nom_still(r: Nat, +le: T.Le(r, 39n)) -> {U32.is_eq(left(r), T.pace(M.Nominal{}, left(r))) == False{} : Bool}:
  match r:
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
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n:
      {==}
    case 20n:
      {==}
    case 21n:
      {==}
    case 22n:
      {==}
    case 23n:
      {==}
    case 24n:
      {==}
    case 25n:
      {==}
    case 26n:
      {==}
    case 27n:
      {==}
    case 28n:
      {==}
    case 29n:
      {==}
    case 30n:
      {==}
    case 31n:
      {==}
    case 32n:
      {==}
    case 33n:
      {==}
    case 34n:
      {==}
    case 35n:
      {==}
    case 36n:
      {==}
    case 37n:
      {==}
    case 38n:
      {==}
    case 39n:
      {==}
    case 40n++x:
      Empty.absurd({U32.is_eq(left(40n+x), T.pace(M.Nominal{}, left(40n+x))) == False{} : Bool}, A.false_true(le))

def On(+t: M.Timing, +r: Nat, +p: U32, +q: U32) -> Data:
  M.Both(Craft(t, A.pred(r), q), M.Both({q == T.pace(t, p) : U32}, Exact(t, r)))

law craft_on:
  for t: M.Timing
  for +r: Nat
  for +p: U32
  for +c: Craft(t, r, p)
  for +e: {U32.is_lt(M.rounded((p + gain(t) : U32)), full(t)) == True{} : Bool}
  On(t, r, p, M.within(M.rounded((p + gain(t) : U32))))

def pred_le(r: Nat) -> T.Le(A.pred(r), r):
  match r:
    case 0n:
      {==}
    case 1n++x:
      A.le_succ(x)

def nom_put(+r: Nat, +le: T.Le(r, 39n), +x: M.Both(T.Le(1n, r), M.Both({left(A.pred(r)) == M.within(M.rounded((left(r) + 1 : U32))) : U32},
  {T.pace(M.Nominal{}, left(r)) == M.within(M.rounded((left(r) + 1 : U32))) : U32}))) -> On(M.Nominal{}, r, left(r), M.within(M.rounded((left(r) + 1 : U32)))):
  (+some, y) = x
  (+a, b) = y
  ((A.le_trans(A.pred(r), r, 39n, pred_le(r), le), a), (Equal.sym(U32, T.pace(M.Nominal{}, left(r)), M.within(M.rounded((left(r) + 1 : U32))), b), some))

def nom_go(+r: Nat, +p: U32, +le: T.Le(r, 39n), +q: {left(r) == p : U32}, +e: {U32.is_lt(M.rounded((p + 1 : U32)), 40) == True{} : Bool}) ->
    On(M.Nominal{}, r, p, M.within(M.rounded((p + 1 : U32)))):
  +x = {nom_on(r, le, (%Equal.sym(U32, left(r), p, q) : {U32.is_lt(M.rounded((_ + 1 : U32)), 40) == True{} : Bool}
      e)) : M.Both(T.Le(1n, r), M.Both({left(A.pred(r)) == M.within(M.rounded((left(r) + 1 : U32))) : U32},
        {T.pace(M.Nominal{}, left(r)) == M.within(M.rounded((left(r) + 1 : U32))) : U32}))}
  %q : On(M.Nominal{}, r, _, M.within(M.rounded((_ + 1 : U32))))
  nom_put(r, le, x)

def craft_on(t, r, p, c, e):
  match t:
    case M.Float{}:
      (T.turn_on(r, p, c, e), (Equal.sym(U32, T.pace(M.Float{}, p), M.within(T.stepped(p)), T.pace_on(p, e)), Unit{}))
    case M.Nominal{}:
      nom_go(r, p, M.fst(T.Le(r, 39n), {left(r) == p : U32}, c), M.snd(T.Le(r, 39n), {left(r) == p : U32}, c), e)

def Ended(+t: M.Timing, +r: Nat, +p: U32, +q: U32) -> Data:
  M.Both({r == 0n : Nat}, M.Both(Craft(t, 39n, q), {q == T.pace(t, p) : U32}))

law craft_over:
  for t: M.Timing
  for +r: Nat
  for +p: U32
  for +c: Craft(t, r, p)
  for +e: {U32.is_lt(M.rounded((p + gain(t) : U32)), full(t)) == False{} : Bool}
  Ended(t, r, p, M.within((M.rounded((p + gain(t) : U32)) - full(t) : U32)))

def nom_end(+r: Nat, +p: U32, +z: {r == 0n : Nat}, +q: {left(r) == p : U32}) -> Ended(M.Nominal{}, r, p, M.within((M.rounded((p + 1 : U32)) - 40 : U32))):
  +q0 = {(%z : {left(_) == p : U32}
      q) : {39 == p : U32}}
  %q0 : Ended(M.Nominal{}, r, _, M.within((M.rounded((_ + 1 : U32)) - 40 : U32)))
  (z, (({==}, {==}), {==}))

def craft_over(t, r, p, c, e):
  match t:
    case M.Float{}:
      +x = {T.turn_over(r, p, c, e) : M.Both({r == 0n : Nat}, T.Ahead(39n, M.within((T.stepped(p) - M.one() : U32))))}
      (M.fst({r == 0n : Nat}, T.Ahead(39n, M.within((T.stepped(p) - M.one() : U32))), x),
        (M.snd({r == 0n : Nat}, T.Ahead(39n, M.within((T.stepped(p) - M.one() : U32))), x),
          Equal.sym(U32, T.pace(M.Float{}, p), M.within((T.stepped(p) - M.one() : U32)), T.pace_over(p, e))))
    case M.Nominal{}:
      nom_end(r, p, nom_over(r, M.fst(T.Le(r, 39n), {left(r) == p : U32}, c),
          (%Equal.sym(U32, left(r), p, M.snd(T.Le(r, 39n), {left(r) == p : U32}, c)) : {U32.is_lt(M.rounded((_ + 1 : U32)), 40) == False{} : Bool}
            e)), M.snd(T.Le(r, 39n), {left(r) == p : U32}, c))

# Under Nominal a smelter that stands still is not counted as working.
def craft_still(+r: Nat, +p: U32, +c: Craft(M.Nominal{}, r, p)) -> {U32.is_eq(p, T.pace(M.Nominal{}, p)) == False{} : Bool}:
  %M.snd(T.Le(r, 39n), {left(r) == p : U32}, c) : {U32.is_eq(_, T.pace(M.Nominal{}, _)) == False{} : Bool}
  nom_still(r, M.fst(T.Le(r, 39n), {left(r) == p : U32}, c))
