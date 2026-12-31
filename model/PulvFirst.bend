import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./PulvMade.bend as Md
import ./PulvUp.bend as Pu
import ./PulvOne.bend as P
import ./Rate.bend as R
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The law of the 3x1 for one pulverizer. Written by explore/pulver/proof/pre.py
# from first.src, after PressFirst of claude/bend2-graphite.


# The two belts: a plain one takes the sand away, a titanium one brings scrap.
def slow() -> P.Gear(18790482, M.one(), M.gap(), T.val(18790450)):
  Pu.slow_of(M.one(), M.gap(), 18790482, T.val(18790450), Fe.slow_belt())

def quick() -> P.Gear(43003360, M.one(), M.gap(), T.val(18790450)):
  Pu.quick_of(M.one(), M.gap(), 43003360, 18790482, T.val(18790450), T.val(43003328), {==}, slow(), Fe.quick_belt())

def sold(+l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(3n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l)):
  %Md.begins_ready(M.Nominal{}, l, n, d) : GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], _)
  Pu.goal_kept(43003360, 18790482, M.one(), M.gap(), T.val(18790450), quick(), slow(), n, d, rn, rp, gn, gd, top, en)

def toiled(+l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(3n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.Floats(G.toils_of(Rs.sand()), R.Rate{rn, rp}, 1n, [R.per_tick(R.Rate{gn, gd})], Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Float{}, l)):
  %Md.begins_ready(M.Float{}, l, n, d) : GL.Floats(G.toils_of(Rs.sand()), R.Rate{rn, rp}, 1n, [R.per_tick(R.Rate{gn, gd})], _)
  (Pu.toil_kept(43003360, 18790482, M.one(), M.gap(), T.val(18790450), quick(), slow(), n, d, rn, rp, gn, gd, top, en), Unit{})

# One inlet, so one rate.
def Only(+r: R.Rate, +gs: +List<R.Rate>) -> Type:
  &n:Nat -> &d:Nat -> M.Both({[R.Rate{n, d}] == gs : +List<R.Rate>}, R.Le(GL.use(Up.asks(Rs.sand(), r), 1n), R.Rate{n, d}))

def only(+r: R.Rate, gs: +List<R.Rate>, h: Up.Enough(GL.inlets(Up.base_of(Md.print())), gs, Rs.sand(), r, G.tiles_of(Up.base_of(Md.print())))) -> Only(r, gs):
  match gs:
    case Nil{}:
      Empty.absurd(Only(r, Nil{}), A.true_false(h))
    case Con{R.Rate{+n, +d}, Nil{}}:
      ((need, cap), more) = h
      (n, d, ({==}, need))
    case Con{+c, Con{+x, +y}}:
      (one, more) = h
      Empty.absurd(Only(r, c <> x <> y), A.true_false(more))

def each(r: R.Rate, +n: Nat, +d: Nat, +gn: Nat, +gd: Nat, +l: B.Luck, +le: R.Le(r, R.Rate{3n, 1n}), +en: R.Le(GL.use(Up.asks(Rs.sand(), r), 1n), R.Rate{gn, gd})) -> GL.Steady(Rs.sand(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), [R.Rate{gn, gd}])), Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l), Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Float{}, l)):
  match r:
    case R.Rate{+rn, +rp}:
      (sold(l, n, d, rn, rp, gn, gd, le, en), toiled(l, n, d, rn, rp, gn, gd, le, en))

def both(+r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, R.Rate{3n, 1n}), h: Only(r, rs), g: Only(r, gs)) -> GL.Steady(Rs.sand(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), gs)), Up.begin(Rs.sand(), Md.print(), rs, M.Nominal{}, l), Up.begin(Rs.sand(), Md.print(), rs, M.Float{}, l)):
  (+n, (+d, (e, cap))) = h
  (+gn, (+gd, (f, +en))) = g
  %e : GL.Steady(Rs.sand(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), gs)), Up.begin(Rs.sand(), Md.print(), _, M.Nominal{}, l), Up.begin(Rs.sand(), Md.print(), _, M.Float{}, l))
  %f : GL.Steady(Rs.sand(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), _)), Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l), Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Float{}, l))
  each(r, n, d, gn, gd, l, le, en)

# The 3x1 of cost 67 keeps up at every rate up to 3/2 sand a second, for every
# pattern of arrivals that keeps the guarantee, for every order of the
# neighbours and under both timings. Nothing is left open.
law one_pulverizer:
  Up.AnyUp(Rs.sand(), Md.print(), R.Rate{3n, 1n})

def one_pulverizer():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => both(r, rs, gs, l, le, only(r, rs, h), only(r, gs, g))
