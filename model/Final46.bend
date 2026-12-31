import Base
import ./Blocks.bend as B
import ./BuiltUp.bend as Bd
import ./Final.bend as F
import ./Final46Low.bend as Low
import ./Final46Size.bend as Z
import ./Final46Small.bend as Sm
import ./LastAnyBuild.bend as Lb
import ./LastColumnsBuilt.bend as Co
import ./Law.bend as L
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./RuleAnswers.bend as Q
import ./RuleCertain4.bend as Four
import ./RuleClosed.bend as Closed
import ./RuleNamed.bend as N
import ./RuleTop.bend as Top
import ./SwapFourBuilt.bend as Sf

# The best silicon print, among prints that work in whatever order they are built.
#
#   best_6x4     9/2 < w <= 6 silicon a second: one 6x4 of 24 tiles
#   best_low     0 < w <= 9/2: the 4x2, 2x6 or 6x3, if it passes the same test
#   best_loose   0 < w <= 9/2: the same prints, by a test they do pass
#
# The test (LastAnyBuild.BuiltRule) is the official law, Rule.works, in every order of the
# print's tiles, inlets and outlets: it keeps up however unevenly coal and sand arrive, and it
# doesn't matter which block was placed first. Sm.Best says that a print passes and that no
# print that passes, in any number of copies, has a lower score, or the same with fewer copies.
#
# Open, as arguments of best_6x4 and nowhere else (both in LastColumnsBuilt.bend):
#   strip     StripBuilt: no print on the strip of 11 x 2 with four smelters, all needed, works in
#             every building order if coal or sand has a trail there from its inlet to an outlet.
#   crossed   CrossedBuilt: nor does one of at most 23 tiles with a crossed inlet: an inlet for
#             more than 11 a second on a phase conveyor that is itself linked to the spot two
#             tiles outside that inlet.

# You want more than 4.5 and at most 6 silicon a second, and have the coal and sand for it.
# Then build the 6x4 once. It keeps up in whatever order you place its blocks, and no other
# print that does so scores better, however many copies you build.
law best_6x4:
  for strip: Co.StripBuilt()
  for crossed: Co.CrossedBuilt()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Sm.Best(R.Request{w, c, s}, Four.six_by_four(w), 24n, 1n)

def best_6x4(strip, crossed, w, c, s, more, le, coal, sand):
  Sm.best_6x4(w2 => c2 => s2 => m => l => co => sa => Sf.six_rule(w2, c2, s2, m, l, co, sa), Co.small_built(strip, crossed), w, c, s, more, le, coal, sand)

# ---- Up to 4.5 a second ----

# In the file's own order the test is the official law.
def own_order(+q: R.Request, +d: B.Design, +n: Nat, b: Lb.BuiltRule(q, d, n)) -> Rule.works(q, d, n):
  %Lb.laid_self(d) : Rule.works(q, _, n)
  b(B.tiles_of(d), Lb.same_order(B.tiles_of(d)), L.inlets(d), Lb.same_inlets(L.inlets(d)), Lb.outlets(d), Lb.same_outlets(Lb.outlets(d)))

def own_loose(+q: R.Request, +d: B.Design, +n: Nat, b: Low.Loose(q, d, n)) -> Rule.works(q, d, n):
  %Lb.laid_self(d) : Rule.works(q, _, n)
  Bd.works_filed(q, Lb.laid(d, B.tiles_of(d), L.inlets(d), Lb.outlets(d)), n, b(B.tiles_of(d), Lb.same_order(B.tiles_of(d)), Lb.outlets(d), Lb.same_outlets(Lb.outlets(d))))

def loosely(q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  Low.Loose(a, b, c)

def low_go(+q: R.Request, +d: B.Design, +a: Nat, +n: Nat, own: Lb.BuiltRule(q, d, n), best: N.Best(q, d, a, n)) -> Sm.Best(q, d, a, n):
  (w, more) = best
  (area, low) = more
  (own, (area, +e => +m => pm => b => low(e, m, pm, own_order(q, e, m, b))))

# Like Sm.Best, with the test Low.Loose.
def BestLoose(+q: R.Request, +d: B.Design, +a: Nat, +n: Nat) -> Type:
  Low.Loose(q, d, n) & ({F.area(d) == a : Nat} & F.Floor(loosely, q, F.Plan{a, n}))

def loose_go(+q: R.Request, +d: B.Design, +a: Nat, +n: Nat, own: Low.Loose(q, d, n), best: N.Best(q, d, a, n)) -> BestLoose(q, d, a, n):
  (w, more) = best
  (area, low) = more
  (own, (area, +e => +m => pm => b => low(e, m, pm, own_loose(q, e, m, b))))

# You want at most 4.5 silicon a second: build one 4x2 (up to 1.5), one 2x6 (up to 3) or one
# 6x3 (up to 4.5). If that print works in whatever order you place its blocks, no other that
# does scores better. own is that "if". It isn't proved, because of the order of the two
# inlets: in the 4x2 both inlet belts can be asleep, and then the machine runs differently with
# the other inlet first (tests/model/rename_ports.bend). For the 2x6 and the 6x3 it hasn't been
# looked at. No case is known where one of the three fails.
law best_low:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  for own: Lb.BuiltRule(R.Request{w, c, s}, Q.design_for(w), Q.copies_for(w))
  Sm.Best(R.Request{w, c, s}, Q.design_for(w), Q.tiles_for(w), Q.copies_for(w))

def best_low(w, c, s, some, le, coal, sand, own):
  low_go(R.Request{w, c, s}, Q.design_for(w), Q.tiles_for(w), Q.copies_for(w), own, Closed.answers_free(w, c, s, some, le, coal, sand))

# The same with nothing open, by a test these three do pass: a print must keep up in whatever
# order its blocks are placed, the belts that bring coal and sand too, and with its tiles and
# outlets listed in any order. Only the two inlets stay in the order the file gives.
law best_loose:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  BestLoose(R.Request{w, c, s}, Q.design_for(w), Q.tiles_for(w), Q.copies_for(w))

def best_loose(w, c, s, some, le, coal, sand):
  loose_go(R.Request{w, c, s}, Q.design_for(w), Q.tiles_for(w), Q.copies_for(w), Low.low_loose(w, c, s, some, le, coal, sand), Closed.answers_free(w, c, s, some, le, coal, sand))
