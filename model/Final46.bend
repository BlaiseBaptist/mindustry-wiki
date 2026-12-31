import Base
import ./Blocks.bend as B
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
import ./RuleStep.bend as Step
import ./RuleTop.bend as Top
import ./SwapFourBuilt.bend as Sf

# The best silicon print up to 6 a second, among prints that work in whatever order they are
# built.
#
#   best_to_six  0 < w <= 6 silicon a second: the print and its tiles for every w
#   best_low     0 < w <= 9/2: the 4x2 up to 3/2, the 2x6 up to 3, the 6x3 up to 9/2
#   best_6x4     9/2 < w <= 6: one 6x4 of 24 tiles
#
# There is one test for all (LastAnyBuild.BuiltRule): the official law, Rule.works, in every
# order of the print's tiles, inlets and outlets. The print keeps up however unevenly coal and
# sand arrive, and it doesn't matter which block was placed first. Sm.Best says that a print
# passes and that no print that passes, in any number of copies, has a lower score, or the same
# with fewer copies.
#
# best_low has nothing open. Open, as arguments of best_6x4 and best_to_six and nowhere else
# (both in LastColumnsBuilt.bend):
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

def low_go(+q: R.Request, +d: B.Design, +a: Nat, +n: Nat, own: Lb.BuiltRule(q, d, n), best: N.Best(q, d, a, n)) -> Sm.Best(q, d, a, n):
  (w, more) = best
  (area, low) = more
  (own, (area, +e => +m => pm => b => low(e, m, pm, own_order(q, e, m, b))))

# You want at most 4.5 silicon a second, and have the coal and sand for it. Build one 4x2 (up to
# 1.5), one 2x6 (up to 3) or one 6x3 (up to 4.5). It keeps up in whatever order you place its
# blocks, and no other print that does so scores better, however many copies you build.
law best_low:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Sm.Best(R.Request{w, c, s}, Q.design_for(w), Q.tiles_for(w), Q.copies_for(w))

def best_low(w, c, s, some, le, coal, sand):
  low_go(R.Request{w, c, s}, Q.design_for(w), Q.tiles_for(w), Q.copies_for(w), Low.low_rule(w, c, s, some, le, coal, sand), Closed.answers_free(w, c, s, some, le, coal, sand))

# ---- All of silicon up to 6 a second ----

def Answer(+w: R.Rate, +c: R.Rate, +s: R.Rate, +k: Nat) -> Type:
  Sm.Best(R.Request{w, c, s}, Q.print_of(k, w), Q.tiles_of(k), 1n)

# More than 4.5 a second takes four smelters.
def four_at(+w: R.Rate, +more: N.More(w, R.Rate{9n, 1n}), +le: R.Le(w, R.Rate{6n, 0n})) -> {Q.smelters(w) == 4n : Nat}:
  %Equal.sym(Bool, R.is_le(w, R.Rate{3n, 1n}), False{}, Step.more_than(w, R.Rate{9n, 1n}, R.Rate{3n, 1n}, {==}, more)) : {Q.count(_, R.is_le(w, R.Rate{3n, 0n}), R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n})) == 4n : Nat}
  %Equal.sym(Bool, R.is_le(w, R.Rate{3n, 0n}), False{}, Step.more_than(w, R.Rate{9n, 1n}, R.Rate{3n, 0n}, {==}, more)) : {Q.count(False{}, _, R.is_le(w, R.Rate{9n, 1n}), R.is_le(w, R.Rate{6n, 0n})) == 4n : Nat}
  %Equal.sym(Bool, R.is_le(w, R.Rate{9n, 1n}), False{}, more) : {Q.count(False{}, False{}, _, R.is_le(w, R.Rate{6n, 0n})) == 4n : Nat}
  %Equal.sym(Bool, R.is_le(w, R.Rate{6n, 0n}), True{}, le) : {Q.count(False{}, False{}, False{}, _) == 4n : Nat}
  {==}

def six_go(b: Bool, strip: Co.StripBuilt(), crossed: Co.CrossedBuilt(), +w: R.Rate, +c: R.Rate, +s: R.Rate, +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}, +le: R.Le(w, R.Rate{6n, 0n}), +coal: R.Le(w, c), +sand: R.Le(R.scale(2n, w), s),
  +e: {R.is_le(w, R.Rate{9n, 1n}) == b : Bool}) -> Answer(w, c, s, Q.smelters(w)):
  match b:
    case True{}:
      best_low(w, c, s, some, e, coal, sand)
    case False{}:
      %Equal.sym(Nat, Q.smelters(w), 4n, four_at(w, e, le)) : Answer(w, c, s, _)
      best_6x4(strip, crossed, w, c, s, e, le, coal, sand)

# You want any amount of silicon up to 6 a second, and have the coal and sand for it. Build one
# print: the 4x2 (8 tiles) up to 1.5, the 2x6 (12) up to 3, the 6x3 (18) up to 4.5, the 6x4 (24)
# up to 6. It keeps up in whatever order you place its blocks, and no other print that does so
# scores better, however many copies you build.
law best_to_six:
  for strip: Co.StripBuilt()
  for crossed: Co.CrossedBuilt()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Sm.Best(R.Request{w, c, s}, Q.design_for(w), Q.tiles_for(w), Q.copies_for(w))

def best_to_six(strip, crossed, w, c, s, some, le, coal, sand):
  six_go(R.is_le(w, R.Rate{9n, 1n}), strip, crossed, w, c, s, some, le, coal, sand, {==})
