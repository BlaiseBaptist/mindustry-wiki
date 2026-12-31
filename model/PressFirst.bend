import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./PressMade.bend as Md
import ./PressOne.bend as P
import ./PressUp.bend as Pu
import ./Rate.bend as R
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The law of the 3x2 for one graphite press. Written by
# explore/graphite/proof/pre.py from first.src.


def from_ready(+t: M.Timing, +l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 3n), Nat.mul(2n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), p: &o:P.Order2 -> {Md.ready(t, o, n, d) == Up.begin(Rs.graphite(), Md.print(), [R.Rate{n, d}], t, l) : G.Live}) ->
    GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], Up.begin(Rs.graphite(), Md.print(), [R.Rate{n, d}], t, l)):
  (+o, e) = p
  %e : GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], _)
  Pu.keeps_up(t, o, 18790482, M.one(), M.gap(), T.val(18790450), n, d, rn, rp, gn, gd, Pu.gear_of(M.one(), M.gap(), T.val(18790450), 18790482, Fe.slow_belt()), top, en)

def steady(+t: M.Timing, +l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 3n), Nat.mul(2n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], Up.begin(Rs.graphite(), Md.print(), [R.Rate{n, d}], t, l)):
  from_ready(t, l, n, d, rn, rp, gn, gd, top, en, Md.begins_ready(t, l, n, d))

# One inlet, so one rate.
def Only(+r: R.Rate, +gs: +List<R.Rate>) -> Type:
  &n:Nat -> &d:Nat -> M.Both({[R.Rate{n, d}] == gs : +List<R.Rate>}, R.Le(GL.use(Up.asks(Rs.graphite(), r), 1n), R.Rate{n, d}))

def only(+r: R.Rate, gs: +List<R.Rate>, h: Up.Enough(GL.inlets(Up.base_of(Md.print())), gs, Rs.graphite(), r, G.tiles_of(Up.base_of(Md.print())))) -> Only(r, gs):
  match gs:
    case Nil{}:
      Empty.absurd(Only(r, Nil{}), A.true_false(h))
    case Con{R.Rate{+n, +d}, Nil{}}:
      ((need, cap), more) = h
      (n, d, ({==}, need))
    case Con{+c, Con{+x, +y}}:
      (one, more) = h
      Empty.absurd(Only(r, c <> x <> y), A.true_false(more))

def each(r: R.Rate, +n: Nat, +d: Nat, +gn: Nat, +gd: Nat, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 2n}), +en: R.Le(GL.use(Up.asks(Rs.graphite(), r), 1n), R.Rate{gn, gd})) -> GL.Steady(Rs.graphite(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), [R.Rate{gn, gd}])), Up.begin(Rs.graphite(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l), Up.begin(Rs.graphite(), Md.print(), [R.Rate{n, d}], M.Float{}, l)):
  match r:
    case R.Rate{+rn, +rp}:
      (steady(M.Nominal{}, l, n, d, rn, rp, gn, gd, le, en), steady(M.Float{}, l, n, d, rn, rp, gn, gd, le, en))

def both(+r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 2n}), h: Only(r, rs), g: Only(r, gs)) -> GL.Steady(Rs.graphite(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), gs)), Up.begin(Rs.graphite(), Md.print(), rs, M.Nominal{}, l), Up.begin(Rs.graphite(), Md.print(), rs, M.Float{}, l)):
  (+n, (+d, (e, cap))) = h
  (+gn, (+gd, (f, +en))) = g
  %e : GL.Steady(Rs.graphite(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), gs)), Up.begin(Rs.graphite(), Md.print(), _, M.Nominal{}, l), Up.begin(Rs.graphite(), Md.print(), _, M.Float{}, l))
  %f : GL.Steady(Rs.graphite(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), _)), Up.begin(Rs.graphite(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l), Up.begin(Rs.graphite(), Md.print(), [R.Rate{n, d}], M.Float{}, l))
  each(r, n, d, gn, gd, l, le, en)

# The 3x2 of cost 107 keeps up at every rate up to 2/3 graphite a second, for
# every pattern of arrivals that keeps the guarantee, for every order of the
# neighbours and under both timings. Nothing is left open.
law one_press:
  Up.AnyUp(Rs.graphite(), Md.print(), R.Rate{2n, 2n})

def one_press():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => both(r, rs, gs, l, le, only(r, rs, h), only(r, gs, g))
