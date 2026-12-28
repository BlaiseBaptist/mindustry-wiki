import Base
import ../../Inventory.bend as I
import ../../model/Repeat.bend as R

# A counter that runs 0..9 and then falls back to 4: start 4, period 6.
# Its bound is 2^(4+e), with e a run-time value, so e = 1000 gives a bound
# no Nat can hold at run time.

def next(n: Nat) -> Nat:
  match n:
    case 9n:
      4n
    case m:
      1n+m

def eq(a: Nat, b: Nat) -> Bool:
  match a b:
    case 0n 0n:
      True{}
    case 0n 1n+q:
      False{}
    case 1n+p 0n:
      False{}
    case 1n+p 1n+q:
      eq(p, q)

def sound(a: Nat, b: Nat, e: {eq(a, b) == True{} : Bool}) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, R.clash(e))
    case 1n+p 0n:
      Empty.absurd({1n+p == 0n : Nat}, R.clash(e))
    case 1n+p 1n+q:
      Equal.cong(Nat, Nat, n => 1n+n, p, q, sound(p, q, e))

def eq_same(a: Nat) -> {eq(a, a) == True{} : Bool}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      eq_same(p)

def complete(+a: Nat, b: Nat, e: {a == b : Nat}) -> {eq(a, b) == True{} : Bool}:
  %e : {eq(a, _) == True{} : Bool}
  eq_same(a)

def bits(e: Nat) -> Nat:
  Nat.add(e, 4n)

def bound(e: Nat) -> Nat:
  R.pow2(bits(e))

def safe(e: Nat, n: Nat) -> Data:
  I.covers(1n+n, 10n)

def closed(e: Nat, n: Nat, ok: safe(e, n)) -> safe(e, next(n)):
  match n:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n:
      Unit{}
    case 3n:
      Unit{}
    case 4n:
      Unit{}
    case 5n:
      Unit{}
    case 6n:
      Unit{}
    case 7n:
      Unit{}
    case 8n:
      Unit{}
    case 9n:
      Unit{}
    case 10n+m:
      match ok:

def ten(e: Nat) -> I.covers(10n, bound(e)):
  match e:
    case 0n:
      Unit{}
    case 1n++p:
      I.prepend(10n, bound(p), bound(p), ten(p))

def coded(+e: Nat, +n: Nat, ok: safe(e, n)) -> I.covers(1n+n, bound(e)):
  R.le_trans(1n+n, 10n, bound(e), ok, ten(e))

def found(+e: Nat, +s: Nat, +ok: safe(e, s)) -> R.cycle(~Nat, ~next, s):
  R.first_repeat(~Nat, ~next, ~eq, ~sound, ~(+x => y => e => complete(x, y, e)),
    ~Nat, ~(e => n => n), ~safe, ~bound, ~closed, ~(+e => +n => ok => coded(e, n, ok)),
    ~(e => x => y => a => b => same => same), ~bits, ~(e => R.le_refl(bound(e))), e, s, ok)

def ends(-s: Nat, c: R.cycle(~Nat, ~next, s)) -> Nat & Nat:
  (i, p, pos, e) = c
  (i, p)

# The bound here is 2^1004.
def from_start() -> {ends(0n, found(1000n, 0n, Unit{})) == (4n, 6n) : Nat & Nat}:
  {==}

def inside() -> {ends(7n, found(1000n, 7n, Unit{})) == (0n, 6n) : Nat & Nat}:
  {==}

# Too few doublings: the raw search gives no answer, and `solved` maps that
# to Empty, so it can't pass for a repeat.
def short_fuel() -> {R.search(~Nat, ~next, ~eq, 1n, 0n) == None{} : Maybe<(Nat & Nat)>}:
  {==}

def enough_fuel() -> {R.search(~Nat, ~next, ~eq, 3n, 0n) == Some{(4n, 5n)} : Maybe<(Nat & Nat)>}:
  {==}

# Three steps is not a period at 4.
def not_three(e: R.repeat_at(~Nat, ~next, 0n, 4n, 3n)) -> Empty:
  R.clash(%e : {eq(4n, _) == True{} : Bool}; {==})

# A list of distinct numbers has no repeat; one number too many has.
def distinct(r: R.repeats([1n, 0n])) -> Empty:
  match r:
    case Inl{here}:
      match here:
        case Inl{e}:
          R.clash(%e : {eq(1n, _) == True{} : Bool}; {==})
        case Inr{no}:
          no
    case Inr{rest}:
      match rest:
        case Inl{no}:
          no
        case Inr{no}:
          no

def crowded() -> R.repeats([1n, 0n, 1n]):
  R.pigeonhole(2n, [1n, 0n, 1n], (Unit{}, Unit{}, Unit{}, Unit{}), Unit{})
