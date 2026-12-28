import Base
import ../../model/Arith.bend as A
import ../../Inventory.bend as Inv

def quot(x: A.DivSpec(7n, 2n)) -> Nat:
  (q, w) = x
  q

def rem(x: A.DivSpec(7n, 2n)) -> Nat:
  (q, w) = x
  (r, w2) = w
  r

def seven_by_three() -> {(quot(A.divmod_spec(7n, 2n)), rem(A.divmod_spec(7n, 2n))) == (2n, 1n) : Nat & Nat}:
  {==}

def differs(x: {1n == 2n : Nat} | ({1n == 2n : Nat} -> Empty)) -> Bool:
  match x:
    case Inl{e}:
      False{}
    case Inr{ne}:
      True{}

# Negative: 1 and 2 are decided unequal.
def one_is_not_two() -> {differs(A.dec_eq(1n, 2n)) == True{} : Bool}:
  {==}

def three_not_le_two() -> {Nat.is_le(3n, 2n) == False{} : Bool}:
  {==}

def two_lt_three() -> {Nat.is_lt(2n, 3n) == True{} : Bool}:
  A.lt_of_le_false(3n, 2n, three_not_le_two())

def no_cover(x: Inv.covers(3n, 2n)) -> Empty:
  A.false_true(A.le_of_covers(3n, 2n, x))

def five_covers_three() -> Inv.covers(3n, 5n):
  A.covers_of_le(3n, 5n, {==})

# An affine value reaches a lemma once; a reusable one as often as needed.
def from_reusable(+a: Nat, +b: Nat) -> {Nat.mul(a, b) == Nat.mul(b, a) : Nat}:
  A.mul_comm(a, b)

def keep(-n: Nat, -e: {Nat.add(n, 0n) == n : Nat}) -> Unit:
  Unit{}

# Erased values reach a + slot only inside an erased argument.
def from_erased(-n: Nat) -> Unit:
  keep(n, A.add_zero(n))

def cancel(e: {Nat.add(2n, 3n) == Nat.add(2n, 3n) : Nat}) -> {3n == 3n : Nat}:
  A.add_cancel_l(2n, 3n, 3n, e)
