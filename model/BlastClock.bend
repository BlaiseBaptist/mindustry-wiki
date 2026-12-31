import Base
import ./Arith.bend as A
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./Timing.bend as T

# The craft clock of a blast mixer, 80 ticks, for the 2x6 with two mixers. cc: ticks
# left at least. Under Nominal timing a craft takes 80 ticks. Under Float timing it
# never ends early, but rounding can add a tick: overtime, counted by itself.

def gain_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      13421773
    case M.Nominal{}:
      1

def full_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      1073741824
    case M.Nominal{}:
      80

def step_of(+t: M.Timing, +pr: U32) -> U32:
  M.rounded((pr + gain_of(t) : U32))

def cap(+x: U32) -> U32:
  M.lower(x, 1073741824)

def Clk(t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  Be.Left(t, cc, pr)

# Overtime: a tick of work with none left.
def late(cc: Nat) -> Nat:
  match cc:
    case 0n:
      1n
    case 1n+k:
      0n

# Overtime comes under Float timing only.
def Over_ok(t: M.Timing, +o: Nat) -> Data:
  match t:
    case M.Nominal{}:
      T.Le(o, 0n)
    case M.Float{}:
      Unit

def over_none(t: M.Timing) -> Over_ok(t, 0n):
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      Unit{}

def over_add(t: M.Timing, +a: Nat, +b: Nat, x: Over_ok(t, a), y: Over_ok(t, b)) -> Over_ok(t, Nat.add(a, b)):
  match t:
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [a, b], (x, (y, Unit{})), {==})
    case M.Float{}:
      Unit{}

def over_real(t: M.Timing, cc: Nat, h: Be.Real(t, cc)) -> Over_ok(t, late(cc)):
  match t cc:
    case M.Nominal{} 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(h))
    case M.Nominal{} 1n+k:
      {==}
    case M.Float{} k:
      Unit{}

# The step counts as work in the law (GenLaw.worked).
def Full(t: M.Timing, +p: U32, +p1: U32) -> Data:
  match t:
    case M.Nominal{}:
      Unit
    case M.Float{}:
      {p1 == L.paced(13421773, 1073741824, p) : U32}

def On(+t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  M.Both(Clk(t, A.pred(cc), cap(step_of(t, pr))), M.Both(Over_ok(t, late(cc)), Full(t, pr, cap(step_of(t, pr)))))

def Over(+t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  M.Both(Clk(t, 79n, cap((step_of(t, pr) - full_of(t) : U32))), M.Both(T.Le(cc, 0n), Full(t, pr, cap((step_of(t, pr) - full_of(t) : U32)))))

def full_on(t: M.Timing, +pr: U32, +e: M.Yes(U32.is_lt(step_of(t, pr), full_of(t)))) -> Full(t, pr, cap(step_of(t, pr))):
  match t:
    case M.Nominal{}:
      Unit{}
    case M.Float{}:
      %Equal.sym(Bool, U32.is_lt(M.rounded((pr + 13421773 : U32)), 1073741824), True{}, e) : {M.lower(M.rounded((pr + 13421773 : U32)), 1073741824) == M.lower(M.pick(_, M.rounded((pr + 13421773 : U32)), (M.rounded((pr + 13421773 : U32)) - 1073741824 : U32)), 1073741824) : U32}
      {==}

def full_over(t: M.Timing, +pr: U32, +e: M.No(U32.is_lt(step_of(t, pr), full_of(t)))) -> Full(t, pr, cap((step_of(t, pr) - full_of(t) : U32))):
  match t:
    case M.Nominal{}:
      Unit{}
    case M.Float{}:
      %Equal.sym(Bool, U32.is_lt(M.rounded((pr + 13421773 : U32)), 1073741824), False{}, e) : {M.lower((M.rounded((pr + 13421773 : U32)) - 1073741824 : U32), 1073741824) == M.lower(M.pick(_, M.rounded((pr + 13421773 : U32)), (M.rounded((pr + 13421773 : U32)) - 1073741824 : U32)), 1073741824) : U32}
      {==}

def on_with(+t: M.Timing, +cc: Nat, +pr: U32, f: Full(t, pr, cap(step_of(t, pr))), b: M.Both(Be.Real(t, cc), Be.Left(t, A.pred(cc), cap(step_of(t, pr))))) -> On(t, cc, pr):
  (r, l) = b
  (l, (over_real(t, cc, r), f))

def clk_on(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr), +e: M.Yes(U32.is_lt(step_of(t, pr), full_of(t)))) -> On(t, cc, pr):
  match t:
    case M.Nominal{}:
      on_with(M.Nominal{}, cc, pr, full_on(M.Nominal{}, pr, e), Be.beat_on(M.Nominal{}, cc, pr, clk, e))
    case M.Float{}:
      on_with(M.Float{}, cc, pr, full_on(M.Float{}, pr, e), Be.beat_on(M.Float{}, cc, pr, clk, e))

def over_with(+t: M.Timing, +cc: Nat, +pr: U32, f: Full(t, pr, cap((step_of(t, pr) - full_of(t) : U32))), b: M.Both({cc == 0n : Nat}, Be.Left(t, 79n, cap((step_of(t, pr) - full_of(t) : U32))))) -> Over(t, cc, pr):
  (z, l) = b
  (l, (A.le_of_eq(cc, 0n, z), f))

def clk_over(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr), +e: M.No(U32.is_lt(step_of(t, pr), full_of(t)))) -> Over(t, cc, pr):
  match t:
    case M.Nominal{}:
      over_with(M.Nominal{}, cc, pr, full_over(M.Nominal{}, pr, e), Be.beat_over(M.Nominal{}, cc, pr, clk, e))
    case M.Float{}:
      over_with(M.Float{}, cc, pr, full_over(M.Float{}, pr, e), Be.beat_over(M.Float{}, cc, pr, clk, e))

def clk_le(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr)) -> T.Le(cc, 79n):
  Be.left_most(t, cc, pr, clk)

def clk0(t: M.Timing) -> Clk(t, 79n, 0):
  match t:
    case M.Nominal{}:
      ({==}, {==})
    case M.Float{}:
      ({==}, {==})
