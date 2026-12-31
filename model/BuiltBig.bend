import Base
import ./Blocks.bend as B
import ./BuiltFour.bend as B4
import ./BuiltThree.bend as B3
import ./BuiltUp.bend as Bd
import ./FourPrint.bend as Pr
import ./FourSmelters.bend as Four
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./ThreeAny.bend as Three
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Table.bend as Tb
import ./ThreeGood.bend as G
import ./Yield.bend as Y

# The named prints under the stronger form of the official law
# (BuiltUp.works_built): the blocks may update in any order, so it doesn't matter
# in which order they are built. That includes the belts outside the ports. Every
# timer still starts at tick 0, as in the rest of the model.

def three_in_file() -> Bd.InFile(G.three(), B3.filed()):
  +c => +s => Equal.cong(B.Live, +List<Nat>, x => L.filed_order(x), K.begin(G.three(), c, s, M.Nominal{}, B.no_luck()), Three.live0(M.Nominal{}, B.no_luck(), c, s), Equal.sym(B.Live, Three.live0(M.Nominal{}, B.no_luck(), c, s), K.begin(G.three(), c, s, M.Nominal{}, B.no_luck()), Three.begin_is(M.Nominal{}, B.no_luck(), c, s)))

# The 6x3 with three, in n copies that together make enough: it
# meets the official law in whatever order its blocks and those outside its
# ports were built.
law three_any_order:
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, 90n))
  Bd.works_built(q, Tb.design_of(G.three(), q, n), n)

def three_any_order(q, n, want, fit, enough):
  Bd.core_built(90n, 3n, G.three(), B3.filed(), G.core(), G.core(), G.core(), G.core(), Three.three_any(), B3.built_three(), three_in_file(), G.ports(), G.ports(), q, n, want, fit, enough)

def four_in_file() -> Bd.InFile(Pr.four(), B4.filed()):
  +c => +s => Equal.cong(B.Live, +List<Nat>, x => L.filed_order(x), K.begin(Pr.four(), c, s, M.Nominal{}, B.no_luck()), Four.live0(M.Nominal{}, B.no_luck(), c, s), Equal.sym(B.Live, Four.live0(M.Nominal{}, B.no_luck(), c, s), K.begin(Pr.four(), c, s, M.Nominal{}, B.no_luck()), Four.begin_is(M.Nominal{}, B.no_luck(), c, s)))

# The 6x4 with four, in n copies that together make enough: it
# meets the official law in whatever order its blocks and those outside its
# ports were built.
law four_any_order:
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, 120n))
  Bd.works_built(q, Tb.design_of(Pr.four(), q, n), n)

def four_any_order(q, n, want, fit, enough):
  Bd.core_built(120n, 4n, Pr.four(), B4.filed(), Tb.core_of(4n, Pr.four(), Pr.good()), Tb.core_of(4n, Pr.four(), Pr.good()), Tb.core_of(4n, Pr.four(), Pr.good()), Tb.core_of(4n, Pr.four(), Pr.good()), Four.four_any(), B4.built_four(), four_in_file(), Pr.ports(), Pr.ports(), q, n, want, fit, enough)
