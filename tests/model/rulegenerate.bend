import Base
import ../../model/Blocks.bend as B
import ../../model/Every.bend as E
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/RuleGenerate.bend as G
import ../../model/RuleHome.bend as RH

# 3 silicon a second from 3 coal and 6 sand: a best design exists.
def three() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def three_best() -> RH.Best(three()):
  G.always_best(three(), {==}, ({==}, {==}))

# 3 silicon a second from 2 coal: no design does it.
def short() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{2n, 0n}, R.Rate{6n, 0n}}

def short_never() -> G.Never(short()):
  G.nothing_unfit(short(), f => G.fits_left(short(), {==}, f))

# The theorem gives a claim about whatever the function answers.
def answered(+q: R.Request) -> G.Right(q, G.generate(q)):
  G.generate_right(q)

def beaten_by_none(+q: R.Request, +d: B.Design, +n: Nat, g: G.Right(q, G.Build{d, n}), +e: B.Design, +m: Nat, p: E.Pos(m), w: Rule.works(q, e, m)) -> E.no_worse(d, n, e, m):
  (pos, ok, top) = g
  top(e, m, p, w)
