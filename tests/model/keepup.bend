import Base
import ../../model/Arith.bend as A
import ../../model/Behind.bend as H
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/KeepUp.bend as K
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/SevenRuns.bend as Z
import ../../model/Supply.bend as Supply
import ../../model/Table.bend as Tb
import ../../model/Yield.bend as Y

# ---- The 8x5 again: SevenRuns.seven_runs from the general law ----

def enough7(+r: R.Rate, +c: R.Rate, +s: R.Rate, h: K.Enough(Tb.base_of(Tb.chosen(7n)), r, c, s)) -> Z.Enough7(r, c, s):
  h

def same7(+c: R.Rate, +s: R.Rate, +t: M.Timing, +l: B.Luck) -> {Z.start7(c, s, t, l) == K.begin(Tb.chosen(7n), c, s, t, l) : B.Live}:
  {==}

def steady_as(-x: B.Live, -y: B.Live, -u: B.Live, -v: B.Live, -r: R.Rate, e: {x == u : B.Live}, f: {y == v : B.Live}, h: H.Steady(x, y, r)) -> H.Steady(u, v, r):
  %e : H.Steady(_, v, r)
  %f : H.Steady(x, _, r)
  h

def seven_claim(a: Z.AllKeepUp()) -> K.KeepUp(Tb.chosen(7n), Tb.most(7n)):
  +r => +some => +le => +c => +s => +h => +l =>
    steady_as(Z.start7(c, s, M.Nominal{}, l), Z.start7(c, s, M.Float{}, l),
      K.begin(Tb.chosen(7n), c, s, M.Nominal{}, l), K.begin(Tb.chosen(7n), c, s, M.Float{}, l), r,
      same7(c, s, M.Nominal{}, l), same7(c, s, M.Float{}, l), a(r, le, c, s, enough7(r, c, s, h), l))

def seven_runs(a: Z.AllKeepUp(), b: Z.AllKeepUp(), +q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q)) -> Tb.Runs(7n, q):
  K.row_run(7n, K.lower(Tb.chosen(7n), Tb.rate(210n), Tb.most(7n), {==}, seven_claim(a)), K.lower(Tb.chosen(7n), Tb.rate(210n), Tb.most(7n), {==}, seven_claim(b)), q, {==}, want, fit)

# ---- A smaller largest rate ----

# The 6x3 taken as good for 3 a second only: 6 a second are two copies.
def six_a_second() -> R.Request:
  R.Request{R.Rate{6n, 0n}, R.Rate{6n, 0n}, R.Rate{12n, 0n}}

def slower_shared() -> K.Shared(six_a_second(), 2n, R.Rate{3n, 0n}):
  {==}

def slower_caps() -> K.Caps(Tb.chosen(3n), R.Rate{3n, 0n}):
  ({==}, {==})

def slower_runs(one: K.KeepUp(Tb.chosen(3n), R.Rate{3n, 0n}), all: K.KeepUp(Tb.chosen(3n), R.Rate{3n, 0n})) ->
    L.runs(L.Filed{}, six_a_second(), Tb.design_of(Tb.chosen(3n), six_a_second(), 2n), 2n) & L.keeps(L.Filed{}, six_a_second(), Tb.design_of(Tb.chosen(3n), six_a_second(), 2n), 2n):
  K.copies_run(Tb.chosen(3n), R.Rate{3n, 0n}, one, all, K.ports_3(), slower_caps(), six_a_second(), 2n, {==}, ({==}, {==}), slower_shared())

def one_is_not_enough(h: K.Shared(six_a_second(), 1n, R.Rate{3n, 0n})) -> Empty:
  A.false_true(h)

# ---- False variants ----

# The claim says nothing of a supply below the use, nor of one no inlet carries.
def not_below(h: K.Enough(Tb.base_of(Tb.chosen(3n)), R.Rate{9n, 1n}, R.Rate{4n, 0n}, R.Rate{9n, 0n})) -> Empty:
  (a, b) = h
  (c, d) = a
  A.false_true(c)

def not_above(h: K.Enough(Tb.base_of(Tb.chosen(3n)), R.Rate{9n, 1n}, R.Rate{5n, 0n}, R.Rate{31n, 0n})) -> Empty:
  (a, b) = h
  (c, d) = b
  A.false_true(d)

# Sand first and coal second is not TwoPorts.
def turned() -> +List<P.Inlet>:
  [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}}]

def is_coal(ins: +List<P.Inlet>) -> Bool:
  match ins:
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      M.same_item(item, M.Coal{})
    case o:
      False{}

def not_turned(h: {turned() == K.two_in(turned()) : +List<P.Inlet>}) -> Empty:
  A.false_true(Equal.cong(+List<P.Inlet>, Bool, x => is_coal(x), turned(), K.two_in(turned()), h))

def main() -> Unit:
  Unit{}
