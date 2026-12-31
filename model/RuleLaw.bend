import Base
import ../LAWS.bend as Laws
import ../Objective.bend as Obj
import ../PROOF.bend as Proof
import ./BlockPlace.bend as Pl
import ./Files.bend as W
import ./Finite.bend as F
import ./Machine.bend as M
import ./Rate.bend as R
import ./RuleFiles.bend as RF
import ./RuleGenerate.bend as RG
import ./Table.bend as Tb
import ./Timing.bend as T
import ./Yield.bend as Yi

# LAWS.bend `generate` for the game: every argument of it, given.
#
#   R       a measure of files (Files.Measure) and a request
#   P       RuleFiles.Has: some file has this area, number of copies and cost
#           and works
#   query   RuleFiles.decide_has
#   placed  our decoder reads the bytes as a blueprint file
#   serves  with some ports and grid links, that many copies of what a paste of
#           the file builds meet Rule.works
#   w, h    the box of the file's tiles, or of what a paste of it builds
#   items   the items that those cost
#   seed    copies of the 4x2 (RuleGenerate.always_served)
#   caps    RuleFiles.caps: no file costs more than all sheets together
#
# The seed exists for exactly the requests that some file serves: those that want
# silicon and have the coal and sand for it (every_request). LAWS.generate takes
# a seed, so it says nothing about the others; no_seed shows that they have none.

# LAWS.generate with nothing left open but what the request must be.
law generate:
  for +m: W.Measure
  for +q: R.Request
  for +want: Yi.Wants(q)
  for +fit: RG.FitsData(q)
  RF.Best(m, q)

def generate(m, q, want, fit):
  +l = Tb.layout_in(Tb.chosen(1n))
  +a = W.area(m, l)
  +n = Tb.times(30n, q)
  Laws.generate(~RF.Task(), ~(r => x => y => z => RF.Has(r, x, y, z)), ~(r => +x => +y => +z => RF.decide_has(r, x, y, z)), (m, q),
    x => RF.placed(x), t => x => k => RF.serves(RF.request_of(t), x, k), x => RF.wide(m, x), x => RF.high(m, x), x => RF.items(m, x), {==},
    a, n, Nat.mul(n, W.cost(m, l)), RF.seed(m, q, want, fit), RF.caps(m, q, Obj.span(a, n), Obj.span(a, n)))

# No file of any size, in any number of copies, serves q.
def None_has(+m: W.Measure, +q: R.Request) -> Type:
  @a:Nat -> @n:Nat -> @c:Nat -> RF.Has((m, q), a, n, c) -> Empty

def none_go(+m: W.Measure, +q: R.Request, no: RG.Never(q), -a: Nat, +n: Nat, -c: Nat, h: RF.Has((m, q), a, n, c)) -> Empty:
  (x, (pos, (legal, ((+ins, (+outs, (+grid, (+l, (e, (pos2, w)))))), rest)))) = h
  no(Pl.pasted(l, ins, outs, grid), n, w)

def no_seed(+m: W.Measure, +q: R.Request, no: RG.Never(q)) -> None_has(m, q):
  a => +n => c => h => none_go(m, q, no, a, n, c, h)

def every_fit(+m: W.Measure, +q: R.Request, +want: Yi.Wants(q), t: M.Yes(RG.fits_bool(q)) | {RG.fits_bool(q) == False{} : Bool}) -> RF.Best(m, q) | None_has(m, q):
  match t:
    case Inl{+yes}:
      Inl{generate(m, q, want, RG.fits_right(q, yes))}
    case Inr{+no}:
      Inr{no_seed(m, q, RG.nothing_unfit(q, f => RG.fits_left(q, no, f)))}

def every_go(+m: W.Measure, +q: R.Request, t: M.Yes(Nat.is_eq(R.num(T.wanted_of(q)), 0n)) | Yi.Wants(q)) -> RF.Best(m, q) | None_has(m, q):
  match t:
    case Inl{+none}:
      Inr{no_seed(m, q, RG.nothing_idle(q, none))}
    case Inr{+want}:
      every_fit(m, q, want, F.cases(RG.fits_bool(q)))

# For every request: LAWS.generate's answer, or a proof that there is no seed.
law every_request:
  for +m: W.Measure
  for +q: R.Request
  RF.Best(m, q) | None_has(m, q)

def every_request(m, q):
  every_go(m, q, RG.wants_go(q, R.num(T.wanted_of(q)), {==}))
