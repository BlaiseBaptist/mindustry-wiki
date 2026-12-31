import Base
import ./Arith.bend as A
import ./GenLinePay.bend as Pa
import ./GenLineServe.bend as Se
import ./Machine.bend as M
import ./Timing.bend as T

# The items of a block by their ages, the oldest first, and its debt e: what (c) of explore/genlines/README.md takes from the ages.
# Arithmetic only; k, q, late, d as in GenLineServe.

def many(ages: +List<Nat>) -> Nat:
  match ages:
    case Nil{}:
      0n
    case Con{a, r}:
      1n+many(r)

# An item of age a and all that came after it: the debt has had only a ticks to fall since.
def Paid(+k: Nat, +q: Nat, +e: Nat, ages: +List<Nat>) -> Data:
  match ages:
    case Nil{}:
      Unit
    case Con{+a, +r}:
      M.Both(Se.Fresh(k, q, e, 1n+many(r), a), Paid(k, q, e, r))

def grown(ages: +List<Nat>) -> +List<Nat>:
  match ages:
    case Nil{}:
      Nil{}
    case Con{a, r}:
      Con{1n+a, grown(r)}

def more(ages: +List<Nat>) -> +List<Nat>:
  match ages:
    case Nil{}:
      [0n]
    case Con{a, r}:
      a <> more(r)

def many_grown(ages: +List<Nat>) -> {many(grown(ages)) == many(ages) : Nat}:
  match ages:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      Equal.cong(Nat, Nat, x => 1n+x, many(grown(r)), many(r), many_grown(r))

def many_more(ages: +List<Nat>) -> {many(more(ages)) == 1n+many(ages) : Nat}:
  match ages:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      Equal.cong(Nat, Nat, x => 1n+x, many(more(r)), 1n+many(r), many_more(r))

law paid_tick:
  for ages: +List<Nat>
  for +k: Nat
  for +q: Nat
  for +e: Nat
  for +h: Paid(k, q, e, ages)
  Paid(k, q, Pa.fall(k, 0n, e), grown(ages))

def paid_tick(ages, k, q, e, h):
  match ages:
    case Nil{}:
      Unit{}
    case Con{+a, +r}:
      ((%Equal.sym(Nat, many(grown(r)), many(r), many_grown(r)) : Se.Fresh(k, q, Pa.fall(k, 0n, e), 1n+_, 1n+a)
          Se.fresh_tick(k, q, e, 1n+many(r), a, M.fst(Se.Fresh(k, q, e, 1n+many(r), a), Paid(k, q, e, r), h))),
        paid_tick(r, k, q, e, M.snd(Se.Fresh(k, q, e, 1n+many(r), a), Paid(k, q, e, r), h)))

def none_yet(+k: Nat, +q: Nat, +e: Nat) -> Se.Fresh(k, q, e, 0n, 0n):
  %Equal.sym(Nat, Nat.mul(q, 0n), 0n, A.mul_zero(q)) : T.Le(_, Nat.add(e, Nat.mul(k, 0n)))
  A.zero_le(Nat.add(e, Nat.mul(k, 0n)))

def paid_new(+k: Nat, +q: Nat, +e: Nat) -> Se.Fresh(k, q, Nat.add(e, q), 1n, 0n):
  Se.fresh_came(k, q, e, 0n, 0n, none_yet(k, q, e))

law paid_came:
  for ages: +List<Nat>
  for +k: Nat
  for +q: Nat
  for +e: Nat
  for +h: Paid(k, q, e, ages)
  Paid(k, q, Nat.add(e, q), more(ages))

def paid_came(ages, k, q, e, h):
  match ages:
    case Nil{}:
      (paid_new(k, q, e), Unit{})
    case Con{+a, +r}:
      ((%Equal.sym(Nat, many(more(r)), 1n+many(r), many_more(r)) : Se.Fresh(k, q, Nat.add(e, q), 1n+_, a)
          Se.fresh_came(k, q, e, 1n+many(r), a, M.fst(Se.Fresh(k, q, e, 1n+many(r), a), Paid(k, q, e, r), h))),
        paid_came(r, k, q, e, M.snd(Se.Fresh(k, q, e, 1n+many(r), a), Paid(k, q, e, r), h)))

# The oldest goes on.
law paid_went:
  for +a: Nat
  for +r: +List<Nat>
  for +k: Nat
  for +q: Nat
  for +e: Nat
  for h: Paid(k, q, e, a <> r)
  Paid(k, q, e, r)

def paid_went(a, r, k, q, e, h):
  M.snd(Se.Fresh(k, q, e, 1n+many(r), a), Paid(k, q, e, r), h)

# ---- No item is due ----

# far: through + lag, so late is k far.
def Young(ages: +List<Nat>, +far: Nat) -> Data:
  match ages:
    case Nil{}:
      Unit
    case Con{+a, r}:
      T.Le(a, far)

law young_serves:
  for ages: +List<Nat>
  for +k: Nat
  for +q: Nat
  for +e: Nat
  for +far: Nat
  for +y: Young(ages, far)
  for +h: Paid(k, q, e, ages)
  Se.Serves(q, Nat.mul(k, far), e, many(ages), 0n)

def young_serves(ages, k, q, e, far, y, h):
  match ages:
    case Nil{}:
      Se.serves_fresh(k, q, e, 0n, 0n, Nat.mul(k, far), A.mul_le_mul_l(k, 0n, far, A.zero_le(far)), none_yet(k, q, e))
    case Con{+a, +r}:
      Se.serves_fresh(k, q, e, 1n+many(r), a, Nat.mul(k, far), A.mul_le_mul_l(k, a, far, y), M.fst(Se.Fresh(k, q, e, 1n+many(r), a), Paid(k, q, e, r), h))

# ---- A whole tick for (c) ----

# 2 of the README, as the block is to show it: a target owes at least a tick, or no item is due after the tick.
def Timely(+k: Nat, +far: Nat, +ages: +List<Nat>, +d: Nat) -> Data:
  Either<&2, &2, T.Le(k, d), M.Both(T.Le(d, k), Young(grown(ages), far))>

law serves_on:
  for +ages: +List<Nat>
  for +k: Nat
  for +q: Nat
  for +e: Nat
  for +far: Nat
  for +d: Nat
  for +p: Paid(k, q, e, ages)
  for +h: Se.Serves(q, Nat.mul(k, far), e, many(ages), d)
  for b: Timely(k, far, ages, d)
  Se.Serves(q, Nat.mul(k, far), Pa.fall(k, 0n, e), many(grown(ages)), Pa.fall(k, 0n, d))

def sub_all(d: Nat, k: Nat, h: T.Le(d, k)) -> {Nat.max(0n, Nat.sub(d, k)) == 0n : Nat}:
  match d k:
    case 0n k:
      {==}
    case 1n+a 0n:
      Empty.absurd({Nat.max(0n, Nat.sub(1n+a, 0n)) == 0n : Nat}, A.false_true(h))
    case 1n+a 1n+b:
      sub_all(a, b, h)

def paid_off(+k: Nat, +d: Nat, +h: T.Le(d, k)) -> {Pa.fall(k, 0n, d) == 0n : Nat}:
  sub_all(d, k, h)

def serves_on(ages, k, q, e, far, d, p, h, b):
  match b:
    case Inl{+owes}:
      %Equal.sym(Nat, many(grown(ages)), many(ages), many_grown(ages)) : Se.Serves(q, Nat.mul(k, far), Pa.fall(k, 0n, e), _, Pa.fall(k, 0n, d))
      Se.serves_tick(k, q, Nat.mul(k, far), e, many(ages), d, owes, h)
    case Inr{+y}:
      %Equal.sym(Nat, Pa.fall(k, 0n, d), 0n, paid_off(k, d, M.fst(T.Le(d, k), Young(grown(ages), far), y))) : Se.Serves(q, Nat.mul(k, far), Pa.fall(k, 0n, e), many(grown(ages)), _)
      young_serves(grown(ages), k, q, Pa.fall(k, 0n, e), far, M.snd(T.Le(d, k), Young(grown(ages), far), y), paid_tick(ages, k, q, e, p))
