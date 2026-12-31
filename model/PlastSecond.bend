import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as Fo
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Wr
import ./Machine.bend as M
import ./PlastPlan.bend as Md
import ./PlastPair.bend as P
import ./PlastRise.bend as Pu
import ./Rate.bend as R
import ./Timing.bend as T

# The law of the 4x3 for two plastanium compressors. Written by
# explore/plast/proof/pre.py from second.src.


def sold_from(+l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(2n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), p: &oa:Fo.Three -> &ob:Fo.Three -> {Md.ready(M.Nominal{}, oa, ob, 0n, n, d) == G.aim(0n, Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l)) : G.Live}) ->
    GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l)):
  (+oa, (+ob, e)) = p
  %Equal.trans(G.Live, Md.ready(M.Nominal{}, oa, ob, 0n, n, d), G.aim(0n, Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l)), Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l), e, Md.aimless(M.Nominal{}, l, n, d)) : GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], _)
  Pu.keeps_sold(oa, ob, 43003360, 18790482, M.one(), M.gap(), T.val(43003328), T.val(18790450), 0n, n, d, rn, rp, gn, gd, Pu.fast(), Pu.slow(), top, en)

def work_from(+l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(2n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), p: &oa:Fo.Three -> &ob:Fo.Three -> {Md.ready(M.Float{}, oa, ob, 5n, n, d) == G.aim(5n, Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Float{}, l)) : G.Live}) ->
    GL.sure_from(~(y => GL.work(y)), R.per_tick(GL.times(R.Rate{60n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd})], G.aim(5n, Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Float{}, l))):
  (+oa, (+ob, e)) = p
  %e : GL.sure_from(~(y => GL.work(y)), R.per_tick(GL.times(R.Rate{60n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd})], _)
  Pu.keeps_work(oa, ob, 43003360, 18790482, M.one(), M.gap(), T.val(43003328), T.val(18790450), n, d, rn, rp, gn, gd, Pu.fast(), Pu.slow(), top, en)

# One inlet, so one rate.
def Only(+r: R.Rate, +gs: +List<R.Rate>) -> Type:
  &n:Nat -> &d:Nat -> M.Both({[R.Rate{n, d}] == gs : +List<R.Rate>}, R.Le(GL.use(Up.asks(Wr.plastanium(), r), 0n), R.Rate{n, d}))

def only(+r: R.Rate, gs: +List<R.Rate>, h: Up.Enough(GL.inlets(Up.base_of(Md.print())), gs, Wr.plastanium(), r, G.tiles_of(Up.base_of(Md.print())))) -> Only(r, gs):
  match gs:
    case Nil{}:
      Empty.absurd(Only(r, Nil{}), A.true_false(h))
    case Con{R.Rate{+n, +d}, Nil{}}:
      ((need, cap), more) = h
      (n, d, ({==}, need))
    case Con{+c, Con{+x, +y}}:
      (one, more) = h
      Empty.absurd(Only(r, c <> x <> y), A.true_false(more))

def each(r: R.Rate, +n: Nat, +d: Nat, +gn: Nat, +gd: Nat, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 0n}), +en: R.Le(GL.use(Up.asks(Wr.plastanium(), r), 0n), R.Rate{gn, gd})) -> GL.Steady(Wr.plastanium(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), [R.Rate{gn, gd}])), Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l), Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Float{}, l)):
  match r:
    case R.Rate{+rn, +rp}:
      (sold_from(l, n, d, rn, rp, gn, gd, le, en, Md.begins_ready(M.Nominal{}, 0n, l, n, d)), (work_from(l, n, d, rn, rp, gn, gd, le, en, Md.begins_ready(M.Float{}, 5n, l, n, d)), Unit{}))

def both(+r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 0n}), h: Only(r, rs), g: Only(r, gs)) -> GL.Steady(Wr.plastanium(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), gs)), Up.begin(Wr.plastanium(), Md.print(), rs, M.Nominal{}, l), Up.begin(Wr.plastanium(), Md.print(), rs, M.Float{}, l)):
  (+n, (+d, (e, cap))) = h
  (+gn, (+gd, (f, +en))) = g
  %e : GL.Steady(Wr.plastanium(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), gs)), Up.begin(Wr.plastanium(), Md.print(), _, M.Nominal{}, l), Up.begin(Wr.plastanium(), Md.print(), _, M.Float{}, l))
  %f : GL.Steady(Wr.plastanium(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), _)), Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l), Up.begin(Wr.plastanium(), Md.print(), [R.Rate{n, d}], M.Float{}, l))
  each(r, n, d, gn, gd, l, le, en)

# The 4x3 of cost 694 keeps up at every rate up to 2 plastanium a second, for every
# pattern of arrivals that keeps the guarantee and every order of the neighbours: under
# Nominal timing what comes out, under the game's floats, where now and then a craft takes
# 61 ticks for 60, the compressors' work. Nothing is left open.
law two_compressors:
  Up.AnyUp(Wr.plastanium(), Wet.dry_print(Md.wet()), R.Rate{2n, 0n})

def two_compressors():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => both(r, rs, gs, l, le, only(r, rs, h), only(r, gs, g))
