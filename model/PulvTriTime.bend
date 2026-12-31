import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvTri.bend as F
import ./Timing.bend as T

# When the unloader of PulvTri is due: every 6th turn at least.
# Written by explore/pulver/proof/lift.py and pre.py.

# The least the timer shows when it is due in v turns at most.
def marks(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      [11439011, 9341859, 7244707, 5147555, 3050403, 953251, 0]
    case M.Nominal{}:
      [60, 49, 38, 27, 16, 5, 0]

def mark(+t: M.Timing, +v: Nat) -> U32:
  C.at(marks(t), v)

def Timed(+t: M.Timing, +v: Nat, +timer: U32) -> Data:
  M.Both(T.Below(mark(t, v), timer), T.Below(timer, F.due(t)))

def climbs(t: M.Timing, j: Nat, +le: T.Le(1n+j, 6n)) -> T.Below(mark(t, j), (mark(t, 1n+j) + F.unit(t) : U32)):
  match t j:
    case M.Float{} 0n:
      {==}
    case M.Float{} 1n:
      {==}
    case M.Float{} 2n:
      {==}
    case M.Float{} 3n:
      {==}
    case M.Float{} 4n:
      {==}
    case M.Float{} 5n:
      {==}
    case M.Nominal{} 0n:
      {==}
    case M.Nominal{} 1n:
      {==}
    case M.Nominal{} 2n:
      {==}
    case M.Nominal{} 3n:
      {==}
    case M.Nominal{} 4n:
      {==}
    case M.Nominal{} 5n:
      {==}
    case +t 6n+j:
      Empty.absurd(T.Below(mark(t, 6n+j), (mark(t, 7n+j) + F.unit(t) : U32)), M.clash(le))

def due_short(t: M.Timing) -> M.No(T.tall32(F.due(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def unit_short(t: M.Timing) -> M.No(T.tall32(F.unit(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def wide(t: M.Timing) -> T.Below((F.due(t) + F.unit(t) : U32), (F.due(t) + F.due(t) : U32)):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def nearer(+t: M.Timing, +j: Nat, +timer: U32, +le: T.Le(1n+j, 6n), h: Timed(t, 1n+j, timer)) -> T.Below(mark(t, j), (timer + F.unit(t) : U32)):
  (a, +b) = h
  T.below_trans(mark(t, j), (mark(t, 1n+j) + F.unit(t) : U32), (timer + F.unit(t) : U32), climbs(t, j, le), T.shift_le(mark(t, 1n+j), timer, F.unit(t), T.small(timer, F.due(t), b, due_short(t)), unit_short(t), a))

def first_mark(t: M.Timing) -> {F.due(t) == mark(t, 0n) : U32}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# It isn't due yet, so it is due in j turns, and j isn't 0.
def not_yet(j: Nat, +t: M.Timing, +timer: U32, +le: T.Le(1n+j, 6n), h: Timed(t, 1n+j, timer), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == True{} : Bool}) -> M.Both(T.Le(1n, j), Timed(t, j, (timer + F.unit(t) : U32))):
  match j:
    case 0n:
      Empty.absurd(M.Both(T.Le(1n, 0n), Timed(t, 0n, (timer + F.unit(t) : U32))), M.clash(Equal.trans(Bool, False{}, U32.is_lt((timer + F.unit(t) : U32), F.due(t)), True{},
        Equal.sym(Bool, U32.is_lt((timer + F.unit(t) : U32), F.due(t)), False{}, C.not_under((timer + F.unit(t) : U32), F.due(t), (%Equal.sym(U32, F.due(t), mark(t, 0n), first_mark(t)) : T.Below(_, (timer + F.unit(t) : U32)); nearer(t, 0n, timer, le, h)), U32.is_lt((timer + F.unit(t) : U32), F.due(t)), {==})), now)))
    case 1n++i:
      (A.zero_le(i), (nearer(t, 1n+i, timer, le, h), T.lt_le((timer + F.unit(t) : U32), F.due(t), now)))

def six(t: M.Timing, +timer: U32) -> T.Below(mark(t, 6n), timer):
  match t:
    case M.Float{}:
      C.zero_least(timer)
    case M.Nominal{}:
      C.zero_least(timer)

# What is left on the timer once it was due.
def over_low(+t: M.Timing, +timer: U32, +b: T.Below(timer, F.due(t)), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == False{} : Bool}) -> Timed(t, 6n, ((timer + F.unit(t) : U32) - F.due(t) : U32)):
  (six(t, ((timer + F.unit(t) : U32) - F.due(t) : U32)), T.drop_le((timer + F.unit(t) : U32), F.due(t), F.due(t), due_short(t), due_short(t), T.below_trans((timer + F.unit(t) : U32), (F.due(t) + F.unit(t) : U32), (F.due(t) + F.due(t) : U32), T.shift_le(timer, F.due(t), F.unit(t), due_short(t), unit_short(t), b), wide(t)), now))

def self_le(+x: U32) -> T.Below(x, x):
  T.val_le(x, x, A.le_refl(T.val(x)))

def lower_at(c: Bool, +x: U32, +y: U32, +e: {U32.is_lt(y, x) == c : Bool}) -> T.Below(M.pick(c, y, x), y):
  match c:
    case True{}:
      self_le(y)
    case False{}:
      T.val_le(x, y, T.nlt_val(y, x, e))

def held_low(+t: M.Timing, +timer: U32) -> Timed(t, 6n, M.lower((timer + F.unit(t) : U32), F.due(t))):
  (six(t, M.lower((timer + F.unit(t) : U32), F.due(t))), lower_at(U32.is_lt(F.due(t), (timer + F.unit(t) : U32)), (timer + F.unit(t) : U32), F.due(t), {==}))

def timer_of(x: F.Lift) -> U32:
  match x:
    case F.Lift{timer, west, u, v}:
      timer

# In v turns at most, and that is 6 at most.
def Near(+t: M.Timing, +v: Nat, +timer: U32) -> Data:
  M.Both(T.Le(v, 6n), Timed(t, v, timer))

def up_one(t: M.Timing) -> T.Below(mark(t, 0n), (mark(t, 0n) + F.unit(t) : U32)):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def past(+t: M.Timing, +timer: U32, h: Timed(t, 0n, timer)) -> T.Below(mark(t, 0n), (timer + F.unit(t) : U32)):
  (a, +b) = h
  T.below_trans(mark(t, 0n), (mark(t, 0n) + F.unit(t) : U32), (timer + F.unit(t) : U32), up_one(t), T.shift_le(mark(t, 0n), timer, F.unit(t), T.small(timer, F.due(t), b, due_short(t)), unit_short(t), a))

def not_now(+t: M.Timing, +timer: U32, h: Timed(t, 0n, timer), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == True{} : Bool}) -> Empty:
  M.clash(Equal.trans(Bool, False{}, U32.is_lt((timer + F.unit(t) : U32), F.due(t)), True{},
    Equal.sym(Bool, U32.is_lt((timer + F.unit(t) : U32), F.due(t)), False{}, C.not_under((timer + F.unit(t) : U32), F.due(t), (%Equal.sym(U32, F.due(t), mark(t, 0n), first_mark(t)) : T.Below(_, (timer + F.unit(t) : U32)); past(t, timer, h)), U32.is_lt((timer + F.unit(t) : U32), F.due(t)), {==})), now))

# A turn in which it isn't due.
def Soon(+t: M.Timing, +v: Nat, +timer: U32) -> Type:
  &j:Nat -> {v == 1n+j : Nat} & M.Both(T.Le(1n, j), Near(t, j, (timer + F.unit(t) : U32)))

def one_less(+j: Nat, +t: M.Timing, +timer: U32, +le: T.Le(1n+j, 6n), x: M.Both(T.Le(1n, j), Timed(t, j, (timer + F.unit(t) : U32)))) -> Soon(t, 1n+j, timer):
  (some, h) = x
  (j, ({==}, (some, (A.le_trans(j, 1n+j, 6n, A.le_succ(j), le), h))))

def soon(v: Nat, +t: M.Timing, +timer: U32, h: Near(t, v, timer), +now: {U32.is_lt((timer + F.unit(t) : U32), F.due(t)) == True{} : Bool}) -> Soon(t, v, timer):
  match v:
    case 0n:
      (le, x) = h
      Empty.absurd(Soon(t, 0n, timer), not_now(t, timer, x, now))
    case 1n++j:
      (+le, x) = h
      one_less(j, t, timer, le, not_yet(j, t, timer, le, x, now))
