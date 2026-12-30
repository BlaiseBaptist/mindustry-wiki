import Base
import ../../model/Final.bend as F
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/RuleTop.bend as Top
import ../../model/Supply.bend as Supply
import ../../model/Yield.bend as Y

# Where nothing can serve q, or q wants nothing, no print has to run. The
# requests stay variables, so that the kernel need not unfold a whole print.

def unfit_run(+q: R.Request, no: Supply.Fits(q) -> Empty) -> Top.Run(q):
  want => fit => Empty.absurd(Top.claim(q), no(fit))

def unfit(+q: R.Request, no: Supply.Fits(q) -> Empty) -> F.Verdict(Top.official, q):
  Top.plain(q, unfit_run(q, no))

def idle_run(+q: R.Request, no: Y.Wants(q) -> Empty) -> Top.Run(q):
  want => fit => Empty.absurd(Top.claim(q), no(want))

def idle(+q: R.Request, no: Y.Wants(q) -> Empty) -> F.Verdict(Top.official, q):
  Top.plain(q, idle_run(q, no))

# Too little sand for 1.5 silicon a second.
def short(h: Supply.Fits(F.ask(2n, 1n, R.Rate{3n, 1n}, R.Rate{1n, 0n}))) -> Empty:
  (a, b) = h
  M.clash(b)

def nothing(h: Y.Wants(R.Request{R.Rate{0n, 0n}, R.Rate{1n, 0n}, R.Rate{1n, 0n}})) -> Empty:
  M.clash(h)
