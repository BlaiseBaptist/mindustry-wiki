import Base
import ./Blocks.bend as B
import ./BuiltOne.bend as B1
import ./BuiltTwo.bend as B2
import ./BuiltUp.bend as Bd
import ./FourRuns.bend as F
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./OneAny.bend as One
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Table.bend as Tb
import ./TwoAny.bend as Two
import ./Yield.bend as Y

# The named prints under the stronger form of the official law
# (BuiltUp.works_built): the blocks may update in any order, so it doesn't matter
# in which order they are built. That includes the belts outside the ports. Every
# timer still starts at tick 0, as in the rest of the model.

def one_filed(c: R.Rate, s: R.Rate) -> {L.filed_order(B.init(B.job(Tb.made(Tb.chosen(1n), c, s)))) == B1.filed() : +List<Nat>}:
  match c s:
    case R.Rate{+cn, +cd} R.Rate{+sn, +sd}:
      Equal.cong(B.Live, +List<Nat>, x => L.filed_order(x), B.init(B.Job{F.p4x2(cn, cd, sn, sd), M.Nominal{}, B.no_luck()}), F.emb(F.run0(M.Nominal{}, B.no_luck(), cn, cd, sn, sd)), F.init_eq(M.Nominal{}, B.no_luck(), cn, cd, sn, sd))

def one_in_file() -> Bd.InFile(Tb.chosen(1n), B1.filed()):
  +c => +s => one_filed(c, s)

# The 4x2 with one smelter, in n copies that together make enough: it
# meets the official law in whatever order its blocks and those outside its
# ports were built.
law one_any_order:
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, 30n))
  Bd.works_built(q, Tb.design_of(Tb.chosen(1n), q, n), n)

def one_any_order(q, n, want, fit, enough):
  Bd.core_built(30n, 1n, Tb.chosen(1n), B1.filed(), Tb.core(1n, {==}), Tb.core(1n, {==}), Tb.core(1n, {==}), Tb.core(1n, {==}), One.one_any(), B1.built_one(), one_in_file(), K.ports(1n, {==}), K.ports(1n, {==}), q, n, want, fit, enough)

def two_in_file() -> Bd.InFile(Tb.chosen(2n), B2.filed()):
  +c => +s => Equal.cong(B.Live, +List<Nat>, x => L.filed_order(x), K.begin(Tb.chosen(2n), c, s, M.Nominal{}, B.no_luck()), Two.live0(M.Nominal{}, B.no_luck(), c, s), Equal.sym(B.Live, Two.live0(M.Nominal{}, B.no_luck(), c, s), K.begin(Tb.chosen(2n), c, s, M.Nominal{}, B.no_luck()), Two.start_is(M.Nominal{}, B.no_luck(), c, s)))

# The 2x6 with two, in n copies that together make enough: it
# meets the official law in whatever order its blocks and those outside its
# ports were built.
law two_any_order:
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Tb.Covers(q, Nat.mul(n, 60n))
  Bd.works_built(q, Tb.design_of(Tb.chosen(2n), q, n), n)

def two_any_order(q, n, want, fit, enough):
  Bd.core_built(60n, 2n, Tb.chosen(2n), B2.filed(), Tb.core(2n, {==}), Tb.core(2n, {==}), Tb.core(2n, {==}), Tb.core(2n, {==}), Two.two_any(), B2.built_two(), two_in_file(), K.ports(2n, {==}), K.ports(2n, {==}), q, n, want, fit, enough)
