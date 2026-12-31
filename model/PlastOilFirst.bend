import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidFirst.bend as Ff
import ./FourRuns.bend as Fo
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenGiftRecipes.bend as Rs
import ./GenGifts.bend as Gf
import ./GenLaw.bend as GL
import ./GenPour.bend as Gp
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./PlastOilBest.bend as Be
import ./PlastOilBoth.bend as Bo
import ./PlastOilClock.bend as Z
import ./PlastOilMade.bend as Md
import ./PlastOilUp.bend as Pu
import ./Rate.bend as R
import ./Timing.bend as T

# The laws of the 4x3 for one plastanium compressor with its own spore press: it keeps up,
# its press gives the oil for that, and it is the best answer. Nothing is left open.
# Written by explore/plastoil/join/pre.py from first.src.


# 5 crafts of the press for 2 plastanium, 3 crafts a second: enough for 1 plastanium a second.
def pods_top(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp))) -> T.Le(Nat.mul(20n, Nat.mul(5n, rn)), Nat.mul(60n, Nat.add(1n, Nat.add(Nat.mul(1n, Nat.add(1n, rp)), rp)))):
  +x = {T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{1n, T.Plus{T.K{1n}, T.V{1n}}}}], [rn, rp, Nat.mul(rn, 1n)], (A.le_of_eq(rn, Nat.mul(rn, 1n), Equal.sym(Nat, Nat.mul(rn, 1n), rn, A.mul_one(rn))), (le, Unit{})), {==}) : T.Le(rn, Nat.add(1n, rp))}
  A.mul_le_mul_l(20n, Nat.mul(5n, rn), Nat.mul(3n, 1n+Nat.add(Nat.mul(1n, 1n+rp), rp)), T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{3n, T.Plus{T.K{1n}, T.Plus{T.Times{1n, T.Plus{T.K{1n}, T.V{1n}}}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [rn, rp], (x, (x, (x, (x, (x, Unit{}))))), {==}))

def sold_from(+l: B.Luck, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +hn: Nat, +hd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +eh: T.Le(Nat.mul(Nat.mul(5n, rn), 1n+hd), Nat.mul(hn, 1n+Nat.add(Nat.mul(1n, 1n+rp), rp))), p: &o:Fo.Three -> &wz:+List<B.Way> ->  {Md.ready(M.Nominal{}, o, wz, 0n, n, d, nz, dz) == G.aim(0n, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Nominal{}, l)) : G.Live}) ->
    GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Nominal{}, l)):
  (+o, q) = p
  (+wz, e) = q
  %Equal.trans(G.Live, Md.ready(M.Nominal{}, o, wz, 0n, n, d, nz, dz), G.aim(0n, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Nominal{}, l)), Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Nominal{}, l), e, Md.aimless(M.Nominal{}, l, n, d, nz, dz)) : GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], _)
  Pu.keeps_sold(o, wz, n, d, nz, dz, rn, rp, gn, gd, Nat.mul(5n, rn), Nat.add(Nat.mul(1n, 1n+rp), rp), hn, hd, top, en, pods_top(rn, rp, top), Ff.crafts_fit(20n, Nat.mul(5n, rn), 1n+Nat.add(Nat.mul(1n, 1n+rp), rp), 1n+hd, hn, eh))

def work_from(+l: B.Luck, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +hn: Nat, +hd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +eh: T.Le(Nat.mul(Nat.mul(5n, rn), 1n+hd), Nat.mul(hn, 1n+Nat.add(Nat.mul(1n, 1n+rp), rp))), p: &o:Fo.Three -> &wz:+List<B.Way> ->  {Md.ready(M.Float{}, o, wz, 5n, n, d, nz, dz) == G.aim(5n, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Float{}, l)) : G.Live}) ->
    GL.sure_from(~(y => GL.work(y)), R.per_tick(GL.times(R.Rate{60n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], G.aim(5n, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Float{}, l))):
  (+o, q) = p
  (+wz, e) = q
  %e : GL.sure_from(~(y => GL.work(y)), R.per_tick(GL.times(R.Rate{60n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], _)
  Pu.keeps_work(o, wz, n, d, nz, dz, rn, rp, gn, gd, Nat.mul(5n, rn), Nat.add(Nat.mul(1n, 1n+rp), rp), hn, hd, top, en, pods_top(rn, rp, top), Ff.crafts_fit(20n, Nat.mul(5n, rn), 1n+Nat.add(Nat.mul(1n, 1n+rp), rp), 1n+hd, hn, eh))

def press_from(+l: B.Luck, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +hn: Nat, +hd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +eh: T.Le(Nat.mul(Nat.mul(5n, rn), 1n+hd), Nat.mul(hn, 1n+Nat.add(Nat.mul(1n, 1n+rp), rp))), p: &o:Fo.Three -> &wz:+List<B.Way> ->  {Md.ready(M.Float{}, o, wz, 14n, n, d, nz, dz) == G.aim(14n, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Float{}, l)) : G.Live}) ->
    GL.sure_from(~(y => Gp.crafts(y)), R.per_tick(GL.times(R.Rate{5n, 1n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], G.aim(14n, Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Float{}, l))):
  (+o, q) = p
  (+wz, e) = q
  %e : GL.sure_from(~(y => Gp.crafts(y)), R.per_tick(GL.times(R.Rate{5n, 1n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], _)
  Pu.keeps_press(M.Float{}, Z.Oil{}, o, wz, n, d, nz, dz, rn, rp, gn, gd, Nat.mul(5n, rn), Nat.add(Nat.mul(1n, 1n+rp), rp), hn, hd, top, en, pods_top(rn, rp, top), Ff.crafts_fit(20n, Nat.mul(5n, rn), 1n+Nat.add(Nat.mul(1n, 1n+rp), rp), 1n+hd, hn, eh))

# ---- Two inlets, so two rates ----

def Two(+r: R.Rate, +gs: +List<R.Rate>) -> Type:
  &n:Nat -> &d:Nat -> &nz:Nat -> &dz:Nat -> M.Both({[R.Rate{n, d}, R.Rate{nz, dz}] == gs : +List<R.Rate>}, M.Both(R.Le(GL.use(Up.asks(Rs.plastanium_from_spores(), r), 0n), R.Rate{n, d}), R.Le(GL.use(Up.asks(Rs.plastanium_from_spores(), r), 2n), R.Rate{nz, dz})))

def two(+r: R.Rate, gs: +List<R.Rate>, h: Up.Enough(GL.inlets(Up.base_of(Be.items())), gs, Rs.plastanium_from_spores(), r, G.tiles_of(Up.base_of(Be.items())))) -> Two(r, gs):
  match gs:
    case Nil{}:
      Empty.absurd(Two(r, Nil{}), A.true_false(h))
    case Con{+c, Nil{}}:
      (one, more) = h
      Empty.absurd(Two(r, c <> Nil{}), A.true_false(more))
    case Con{R.Rate{+n, +d}, Con{R.Rate{+nz, +dz}, Nil{}}}:
      ((need, cap), ((needz, capz), more)) = h
      (n, (d, (nz, (dz, ({==}, (need, needz))))))
    case Con{+c, Con{+x, Con{+y, +z}}}:
      (one, (other, more)) = h
      Empty.absurd(Two(r, c <> x <> y <> z), A.true_false(more))

# ---- The laws ----

def each_up(r: R.Rate, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +gn: Nat, +gd: Nat, +hn: Nat, +hd: Nat, +l: B.Luck, +le: R.Le(r, R.Rate{1n, 0n}), +en: R.Le(GL.use(Up.asks(Rs.plastanium_from_spores(), r), 0n), R.Rate{gn, gd}), +eh: R.Le(GL.use(Up.asks(Rs.plastanium_from_spores(), r), 2n), R.Rate{hn, hd})) -> GL.Steady(Rs.plastanium_from_spores(), r, 1n, GL.asked(GL.supplied(Up.base_of(Be.items()), [R.Rate{gn, gd}, R.Rate{hn, hd}])), Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Nominal{}, l), Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Float{}, l)):
  match r:
    case R.Rate{+rn, +rp}:
      (sold_from(l, n, d, nz, dz, rn, rp, gn, gd, hn, hd, le, en, eh, Md.begins_ready(M.Nominal{}, 0n, l, n, d, nz, dz)), (work_from(l, n, d, nz, dz, rn, rp, gn, gd, hn, hd, le, en, eh, Md.begins_ready(M.Float{}, 5n, l, n, d, nz, dz)), Unit{}))

def each_give(r: R.Rate, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +gn: Nat, +gd: Nat, +hn: Nat, +hd: Nat, +l: B.Luck, +le: R.Le(r, R.Rate{1n, 0n}), +en: R.Le(GL.use(Up.asks(Rs.plastanium_from_spores(), r), 0n), R.Rate{gn, gd}), +eh: R.Le(GL.use(Up.asks(Rs.plastanium_from_spores(), r), 2n), R.Rate{hn, hd})) -> Gf.Gives(Rs.plastanium_from_spores_gifts(), r, 1n, GL.asked(GL.supplied(Up.base_of(Be.items()), [R.Rate{gn, gd}, R.Rate{hn, hd}])), Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Float{}, l)):
  match r:
    case R.Rate{+rn, +rp}:
      (press_from(l, n, d, nz, dz, rn, rp, gn, gd, hn, hd, le, en, eh, Md.begins_ready(M.Float{}, 14n, l, n, d, nz, dz)), Unit{})

def all_up(+r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, R.Rate{1n, 0n}), h: Two(r, rs), g: Two(r, gs)) -> GL.Steady(Rs.plastanium_from_spores(), r, 1n, GL.asked(GL.supplied(Up.base_of(Be.items()), gs)), Up.begin(Rs.plastanium_from_spores(), Be.items(), rs, M.Nominal{}, l), Up.begin(Rs.plastanium_from_spores(), Be.items(), rs, M.Float{}, l)):
  (+n, (+d, (+nz, (+dz, (e, needs))))) = h
  (+gn, (+gd, (+hn, (+hd, (f, (+en, +eh)))))) = g
  %e : GL.Steady(Rs.plastanium_from_spores(), r, 1n, GL.asked(GL.supplied(Up.base_of(Be.items()), gs)), Up.begin(Rs.plastanium_from_spores(), Be.items(), _, M.Nominal{}, l), Up.begin(Rs.plastanium_from_spores(), Be.items(), _, M.Float{}, l))
  %f : GL.Steady(Rs.plastanium_from_spores(), r, 1n, GL.asked(GL.supplied(Up.base_of(Be.items()), _)), Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Nominal{}, l), Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Float{}, l))
  each_up(r, n, d, nz, dz, gn, gd, hn, hd, l, le, en, eh)

def all_give(+r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, R.Rate{1n, 0n}), h: Two(r, rs), g: Two(r, gs)) -> Gf.Gives(Rs.plastanium_from_spores_gifts(), r, 1n, GL.asked(GL.supplied(Up.base_of(Be.items()), gs)), Up.begin(Rs.plastanium_from_spores(), Be.items(), rs, M.Float{}, l)):
  (+n, (+d, (+nz, (+dz, (e, needs))))) = h
  (+gn, (+gd, (+hn, (+hd, (f, (+en, +eh)))))) = g
  %e : Gf.Gives(Rs.plastanium_from_spores_gifts(), r, 1n, GL.asked(GL.supplied(Up.base_of(Be.items()), gs)), Up.begin(Rs.plastanium_from_spores(), Be.items(), _, M.Float{}, l))
  %f : Gf.Gives(Rs.plastanium_from_spores_gifts(), r, 1n, GL.asked(GL.supplied(Up.base_of(Be.items()), _)), Up.begin(Rs.plastanium_from_spores(), Be.items(), [R.Rate{n, d}, R.Rate{nz, dz}], M.Float{}, l))
  each_give(r, n, d, nz, dz, gn, gd, hn, hd, l, le, en, eh)

# THE 4x3 KEEPS UP at every rate up to 1 plastanium a second, for every pattern of arrivals on
# its two inlets that keeps the guarantees and for every order of the neighbours: under
# Nominal timing what comes out, under the game's floats the compressor's work.
law keeps_up:
  Be.Runs()

def keeps_up():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => all_up(r, rs, gs, l, le, two(r, rs, h), two(r, gs, g))

# ITS SPORE PRESS GIVES THE OIL: it finishes 5 crafts of 6 oil for every 2 plastanium.
law press_gives:
  Be.Presses()

def press_gives():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => all_give(r, rs, gs, l, le, two(r, rs, h), two(r, gs, g))

# THE BEST ANSWER for one compressor with its own oil, from titanium and spore pods. w: the
# rate that is asked for, up to 1 a second; fit: enough titanium and pods for it.
law best:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: C.Fits(Bo.ask(w, bs))
  for +water: Gf.Water(Be.deal(w, bs, there), Be.own(), 1n)
  for +le: R.Le(w, R.scale(1n, Be.one()))
  Gf.Best(Be.deal(w, bs, there), Gf.design_of(Be.deal(w, bs, there), Be.own(), 1n), 1n)

def best(w, bs, there, want, fit, water, le):
  Be.own_oil(keeps_up(), press_gives(), w, bs, there, want, fit, water, le)
