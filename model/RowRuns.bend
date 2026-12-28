import Base
import ./Behind.bend as H
import ./Blocks.bend as B
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Table.bend as Tb
import ./TwoRuns.bend as Two
import ./Yield.bend as Y

# The rows of the table that run, for every request that wants something and
# fits, every supply and every luck. No argument is left open.

# ---- k = 2: the 2x6 of cost 127 (TwoRuns.bend) ----

def same_two(+c: R.Rate, +s: R.Rate, +t: M.Timing, +l: B.Luck) -> {Two.start_at(c, s, t, l) == K.begin(Tb.chosen(2n), c, s, t, l) : B.Live}:
  {==}

def keeps_two(+r: R.Rate, +top: R.Le(r, Tb.most(2n)), +c: R.Rate, +s: R.Rate, h: M.Both(R.Le(r, c), R.Le(R.scale(2n, r), s)), +l: B.Luck) ->
    H.Steady(Two.start_at(c, s, M.Nominal{}, l), Two.start_at(c, s, M.Float{}, l), r):
  (+a, +b) = h
  Two.two_keep_up(r, R.trans(r, Tb.most(2n), R.Rate{3n, 0n}, top, {==}), c, s, a, b, l)

def enough(-d: B.Design, -r: R.Rate, -c: R.Rate, -s: R.Rate, h: K.Enough(d, r, c, s)) -> M.Both(R.Le(r, c), R.Le(R.scale(2n, r), s)):
  (a, b) = h
  a

# The other start, for equal starts.
def steady_as(-x: B.Live, -y: B.Live, -u: B.Live, -v: B.Live, -r: R.Rate, e: {x == u : B.Live}, f: {y == v : B.Live}, h: H.Steady(x, y, r)) -> H.Steady(u, v, r):
  %e : H.Steady(_, v, r)
  %f : H.Steady(x, _, r)
  h

def two_keeps() -> K.KeepUp(Tb.chosen(2n), Tb.rate(20n)):
  +r => +some => +le => +c => +s => +h => +l =>
    steady_as(Two.start_at(c, s, M.Nominal{}, l), Two.start_at(c, s, M.Float{}, l),
      K.begin(Tb.chosen(2n), c, s, M.Nominal{}, l), K.begin(Tb.chosen(2n), c, s, M.Float{}, l), r,
      same_two(c, s, M.Nominal{}, l), same_two(c, s, M.Float{}, l),
      keeps_two(r, R.trans(r, Tb.rate(20n), Tb.most(2n), le, {==}), c, s, enough(Tb.base_of(Tb.chosen(2n)), r, c, s, h), l))

law runs_two:
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  Tb.Runs(2n, q)

def runs_two(q, want, fit):
  K.row_run(2n, two_keeps(), two_keeps(), q, {==}, want, fit)
