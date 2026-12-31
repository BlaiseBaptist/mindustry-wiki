import Base
import ../../model/Blocks.bend as B
import ../../model/Flow.bend as Fl
import ../../model/Law.bend as L
import ../../model/LeakRun.bend as Run
import ../../model/LeakSetup.bend as S
import ../../model/Rate.bend as R
import ../../model/Yield.bend as Y
import ./leaksetup.bend as T

# LeakRun.leak_run on the print of leaksetup.bend: it can't make 3 silicon a second,
# which needs both of its smelters and is within their number.

def want() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def both_needed() -> Fl.All_needed(want(), T.leaky(), 1n):
  {==}

def wanted() -> Y.Wants(want()):
  {==}

def one_print() -> Run.Yes(Nat.is_lt(0n, 1n)):
  {==}

# Said of any q and d equal to them: put in directly, the kernel would run the whole law.
def leaky_fails(+q: R.Request, +d: B.Design, +l: B.Luck, +s: S.Spots, +eq: {want() == q : R.Request}, +ed: {T.leaky() == d : B.Design}, +el: {T.luck() == l : B.Luck}, +es: {T.spots() == s : S.Spots}, w: L.works(q, d, 1n)) -> Empty:
  Run.leak_run(q, d, 1n, l, s,
    (%ed : S.Setup(_, l, s)
      %el : S.Setup(T.leaky(), _, s)
      %es : S.Setup(T.leaky(), T.luck(), _)
      T.leaky_meets()),
    (%eq : Y.Wants(_)
      wanted()), one_print(),
    (%eq : Fl.All_needed(_, d, 1n)
      %ed : Fl.All_needed(want(), _, 1n)
      both_needed()), w)
