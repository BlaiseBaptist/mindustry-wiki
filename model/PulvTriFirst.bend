import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./PulvManyLists.bend as Ls
import ./PulvTriLists.bend as Lt
import ./PulvTriMade.bend as Md
import ./PulvTriUp.bend as Pu
import ./PyraBelt.bend as Be
import ./PyraSlow.bend as Sl
import ./Rate.bend as R
import ./Timing.bend as T

# The law of the 7x1 for three pulverizers. Written by explore/pulver/proof/pre.py
# from triFirst.src, after PressFirst2 of claude/bend2-graphite.


def sold_by(+l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(9n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), p: &c0:+List<Nat> -> &c1:+List<Nat> -> &c2:+List<Nat> -> &west:Bool -> &u:Nat -> &v:Nat -> {Md.ready(M.Nominal{}, c0, c1, c2, west, u, v, n, d) == Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l) : G.Live}) -> GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l)):
  (+c0, p1) = p
  (+c1, p2) = p1
  (+c2, p3) = p2
  (+west, p4) = p3
  (+u, p5) = p4
  (+v, e) = p5
  %e : GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], _)
  Pu.goal_kept(43003360, 18790482, Be.ins(), Sl.slow(), Ls.fast_road(), Lt.fast_leads(), Ls.slow_road(), {==}, ({==}, {==}), ({==}, {==}), c0, c1, c2, west, u, v, n, d, rn, rp, gn, gd, top, en)

def sold(+l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(9n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l)):
  sold_by(l, n, d, rn, rp, gn, gd, top, en, Md.begins_ready(M.Nominal{}, l, n, d))

def toiled_by(+l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(9n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), p: &c0:+List<Nat> -> &c1:+List<Nat> -> &c2:+List<Nat> -> &west:Bool -> &u:Nat -> &v:Nat -> {Md.ready(M.Float{}, c0, c1, c2, west, u, v, n, d) == Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Float{}, l) : G.Live}) -> GL.Floats(G.toils_of(Rs.sand()), R.Rate{rn, rp}, 1n, [R.per_tick(R.Rate{gn, gd})], Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Float{}, l)):
  (+c0, p1) = p
  (+c1, p2) = p1
  (+c2, p3) = p2
  (+west, p4) = p3
  (+u, p5) = p4
  (+v, e) = p5
  %e : GL.Floats(G.toils_of(Rs.sand()), R.Rate{rn, rp}, 1n, [R.per_tick(R.Rate{gn, gd})], _)
  (Pu.toil_kept(43003360, 18790482, Be.ins(), Sl.slow(), Ls.fast_road(), Lt.fast_leads(), Ls.slow_road(), {==}, ({==}, {==}), ({==}, {==}), c0, c1, c2, west, u, v, n, d, rn, rp, gn, gd, top, en), Unit{})

def toiled(+l: B.Luck, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(9n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.Floats(G.toils_of(Rs.sand()), R.Rate{rn, rp}, 1n, [R.per_tick(R.Rate{gn, gd})], Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Float{}, l)):
  toiled_by(l, n, d, rn, rp, gn, gd, top, en, Md.begins_ready(M.Float{}, l, n, d))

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

def each(r: R.Rate, +n: Nat, +d: Nat, +gn: Nat, +gd: Nat, +l: B.Luck, +le: R.Le(r, R.Rate{9n, 1n}), +en: R.Le(GL.use(Up.asks(Rs.sand(), r), 1n), R.Rate{gn, gd})) -> GL.Steady(Rs.sand(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), [R.Rate{gn, gd}])), Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l), Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Float{}, l)):
  match r:
    case R.Rate{+rn, +rp}:
      (sold(l, n, d, rn, rp, gn, gd, le, en), toiled(l, n, d, rn, rp, gn, gd, le, en))

def both(+r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, R.Rate{9n, 1n}), h: Only(r, rs), g: Only(r, gs)) -> GL.Steady(Rs.sand(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), gs)), Up.begin(Rs.sand(), Md.print(), rs, M.Nominal{}, l), Up.begin(Rs.sand(), Md.print(), rs, M.Float{}, l)):
  (+n, (+d, (e, cap))) = h
  (+gn, (+gd, (f, +en))) = g
  %e : GL.Steady(Rs.sand(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), gs)), Up.begin(Rs.sand(), Md.print(), _, M.Nominal{}, l), Up.begin(Rs.sand(), Md.print(), _, M.Float{}, l))
  %f : GL.Steady(Rs.sand(), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.print()), _)), Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Nominal{}, l), Up.begin(Rs.sand(), Md.print(), [R.Rate{n, d}], M.Float{}, l))
  each(r, n, d, gn, gd, l, le, en)

# The 7x1 of cost 233 keeps up at every rate up to 9/2 sand a second, for every
# pattern of arrivals that keeps the guarantee, for every order of the
# neighbours and under both timings. Nothing is left open.
law three_pulverizers:
  Up.AnyUp(Rs.sand(), Md.print(), R.Rate{9n, 1n})

def three_pulverizers():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => both(r, rs, gs, l, le, only(r, rs, h), only(r, gs, g))
