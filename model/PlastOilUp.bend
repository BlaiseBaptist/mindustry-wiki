import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidAny.bend as Fa
import ./FluidClock.bend as Fc
import ./FluidGear.bend as Gr
import ./FluidOne.bend as Q0
import ./FluidSums.bend as S
import ./FluidUp.bend as Fu
import ./FourRuns.bend as Fo
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenPour.bend as Gp
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastAny.bend as Pa
import ./PlastClock.bend as Pc
import ./PlastOilAny.bend as An
import ./PlastOilClock.bend as Z
import ./PlastOilMade.bend as Md
import ./PlastOne.bend as P0
import ./PlastSums.bend as Sp
import ./PlastUp.bend as Pu
import ./Rate.bend as R
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The plant of the 4x3 keeps up at every rate up to 1 plastanium a second, and its press
# finishes 5 crafts for every 2 plastanium, for all arrivals on both inlets that keep the
# guarantees. Written by explore/plastoil/join/pre.py from up.src.


# ---- The first state ----

def good_start(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +c: Nat, +cz: Nat) -> An.Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, False{}, False{}, 0n, 0, Nat.mul(c, 0n), 0n, 0n, 0n, Nat.mul(cz, 0n), 0n, 0n, P0.St{0n, 0, 0n, P0.R0{}, M.one(), 0n, P0.O0{}, M.one(), 0n, 0n, 0n}, P0.Gh{60n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, Q0.St{0n, 0, 0n, Q0.R0{}, M.one(), 0n, 0n}, Q0.Gh{Z.span(z), 0n, S.W0{}, 0n, 0n, 0n}, [8n, 7n, 6n, 5n, 4n, 2n, 1n, 0n]):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : An.Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, False{}, False{}, 0n, 0, _, 0n, 0n, 0n, Nat.mul(cz, 0n), 0n, 0n, P0.St{0n, 0, 0n, P0.R0{}, M.one(), 0n, P0.O0{}, M.one(), 0n, 0n, 0n}, P0.Gh{60n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, Q0.St{0n, 0, 0n, Q0.R0{}, M.one(), 0n, 0n}, Q0.Gh{Z.span(z), 0n, S.W0{}, 0n, 0n, 0n}, [8n, 7n, 6n, 5n, 4n, 2n, 1n, 0n])
  %Equal.sym(Nat, Nat.mul(cz, 0n), 0n, A.mul_zero(cz)) : An.Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, False{}, False{}, 0n, 0, 0n, 0n, 0n, 0n, _, 0n, 0n, P0.St{0n, 0, 0n, P0.R0{}, M.one(), 0n, P0.O0{}, M.one(), 0n, 0n, 0n}, P0.Gh{60n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, Q0.St{0n, 0, 0n, Q0.R0{}, M.one(), 0n, 0n}, Q0.Gh{Z.span(z), 0n, S.W0{}, 0n, 0n, 0n}, [8n, 7n, 6n, 5n, 4n, 2n, 1n, 0n])
  ((((({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, ({==}, (({==}, {==}), (({==}, {==}), ({==}, (Unit{}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))))))))))),
      ((Sp.stock_start(k), (Sp.pay_start(t, k, False{}), Pc.wound_start(t))), (({==}, Unit{}), Unit{}))), {==}),
    ((S.stock_start(k2, Z.span(z), E, h), Fu.owes_start(Z.by_tick(z), k2, Z.span(z))), (Z.wound_start(z), (Unit{}, {==}))))

# ---- For all arrivals ----

# rn / (1 + rp) plastanium a second is asked for, cn / (1 + cb) crafts of the press;
# gn / (1 + gd) titanium and hn / (1 + hd) pods a second are guaranteed.

def settled_a(+w: +List<Any.Haul>, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +gg: Nat, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z))) -> M.Yes(Any.settles(GL.seen(w, 0n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), Any.settles(GL.seen(w, 0n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))

def settled_b(+w: +List<Any.Haul>, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +gg: Nat, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z))) -> M.Yes(Any.settles(GL.seen(w, 1n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{hn, hd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{hn, hd}), GL.seen(w, 1n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), Any.settles(GL.seen(w, 1n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{hn, hd}), 0n), {==}, fair(1n))

# The promise about the inlets can be used just once. So: either the first inlet is settled, and
# the promise is used for the second; or it is not, and the promise says otherwise.
def settled_as(b: Bool, +w: +List<Any.Haul>, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +gg: Nat, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, +its: {Any.settles(GL.seen(w, 0n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n) == b : Bool}, fair: GL.Fair([R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z))) -> M.Both(M.Yes(Any.settles(GL.seen(w, 0n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n)), M.Yes(Any.settles(GL.seen(w, 1n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{hn, hd}), 0n))):
  match b:
    case True{}:
      (its, settled_b(w, t, z, o, ws, gg, n, d, nz, dz, rn, rp, gn, gd, cn, cb, hn, hd, fair))
    case False{}:
      Empty.absurd(M.Both(M.Yes(Any.settles(GL.seen(w, 0n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n)), M.Yes(Any.settles(GL.seen(w, 1n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{hn, hd}), 0n))), A.false_true((%its : {_ == True{} : Bool}
        settled_a(w, t, z, o, ws, gg, n, d, nz, dz, rn, rp, gn, gd, cn, cb, hn, hd, fair))))

def settled(+w: +List<Any.Haul>, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +gg: Nat, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z))) -> M.Both(M.Yes(Any.settles(GL.seen(w, 0n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n)), M.Yes(Any.settles(GL.seen(w, 1n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{hn, hd}), 0n))):
  settled_as(Any.settles(GL.seen(w, 0n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n), w, t, z, o, ws, gg, n, d, nz, dz, rn, rp, gn, gd, cn, cb, hn, hd, {==}, fair)

# v: how far an item gets in a tick at least. It stays closed: the number is too large to unfold.
def Moves() -> Data:
  Sigma<&2, &2, Nat, v => P0.Gear(18790482, M.one(), M.gap(), v)>

def moves_at(+v: Nat, +g: P0.Gear(18790482, M.one(), M.gap(), v)) -> Moves():
  (v, g)

def moves() -> Moves():
  moves_at(T.val(18790450), Pu.gear_of(M.one(), M.gap(), T.val(18790450), 18790482, Fe.slow_belt()))


# What the press is asked for fits its time and its pods.
def fits_press(z: Z.Brew, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, +topz: T.Le(Nat.mul(20n, cn), Nat.mul(60n, 1n+cb)), +enz: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+hd)), Nat.mul(Nat.mul(20n, 1n+cb), hn))) ->
    Fa.Fits(Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)), Z.span(z), Nat.mul(20n, 1n+cb), hn, Nat.add(hd, Nat.mul(59n, 1n+hd)), Nat.mul(20n, Nat.mul(cn, 1n+hd))):
  match z:
    case Z.Oil{}:
      (Fu.fits_work(20n, cn, 1n+cb, 1n+hd, topz), (enz, Fu.items_are(20n, 1n+cb, 1n+hd)))
    case Z.Even{}:
      (Fu.fits_work(20n, cn, 1n+cb, 1n+hd, topz), (enz, Fu.items_are(20n, 1n+cb, 1n+hd)))

def sizes(z: Z.Brew, +k: Nat) -> S.Sizes(k, Z.span(z), 29n, 12n):
  match z:
    case Z.Oil{}:
      Gr.sizes_of(Fc.Oil{}, k)
    case Z.Even{}:
      Gr.sizes_of(Fc.Oil{}, k)

def tally_at(+m: An.Aim, +w: +List<Any.Haul>, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +gg: Nat, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +topz: T.Le(Nat.mul(20n, cn), Nat.mul(60n, 1n+cb)), +enz: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+hd)), Nat.mul(Nat.mul(20n, 1n+cb), hn)), +counted: An.Counted(m, t, gg), both: M.Both(M.Yes(Any.settles(GL.seen(w, 0n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n)), M.Yes(Any.settles(GL.seen(w, 1n, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), R.per_tick(R.Rate{hn, hd}), 0n))), g: Gr.Geared(18790482, 29n, 12n), ga: Moves()) -> An.Tally(m, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, Nat.mul(Z.span(z), Nat.mul(60n, Nat.mul(1n+cb, 1n+hd))), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)))), Nat.mul(29n, Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)))), Nat.mul(20n, Nat.mul(cn, 1n+hd)), 0n, Any.ticks(w), Nat.add(GL.gained(~G.report, w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), 0n), Nat.add(GL.gained(~(y => GL.work(y)), w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), Nat.add(Pc.worked(0, 0), 0n)), Nat.add(GL.gained(~(y => Gp.crafts(y)), w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), 0n)):
  (sa, sb) = both
  (+o2, g1) = g
  (+gq, g2) = g1
  (+v2, +geaz) = g2
  (+v, +gear) = ga
  An.runs(w, P0.St{0n, 0, 0n, P0.R0{}, M.one(), 0n, P0.O0{}, M.one(), 0n, 0n, 0n}, P0.Gh{60n, 0n, 0n, 29n, 0n, 0n, 0n, 0n}, Q0.St{0n, 0, 0n, Q0.R0{}, M.one(), 0n, 0n}, Q0.Gh{Z.span(z), 0n, S.W0{}, 0n, 0n, 0n}, m, t, z, o, ws, 18790482, Some{1n}, True{}, Some{5n}, True{}, M.one(), M.gap(), v, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), o2, gq, v2, Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)), 29n, 12n, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg,
    1n+rp, gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), Nat.mul(20n, 1n+cb), hn, Nat.add(hd, Nat.mul(59n, 1n+hd)), Nat.mul(20n, Nat.mul(cn, 1n+hd)),
    0n, 0n, 0n, False{}, [8n, 7n, 6n, 5n, 4n, 2n, 1n, 0n], 0n, 0n, 0n, 0n, 0n, False{}, 0n, 0, gear, geaz, sizes(z, Nat.mul(60n, Nat.mul(1n+cb, 1n+hd))), counted,
    (Pu.fits_work(rn, 1n+rp, 1n+gd, top), (Pu.fits_metal(rn, gn, 1n+rp, 1n+gd, en), Pu.metal_is(1n+rp, 1n+gd))), fits_press(z, cn, cb, hn, hd, topz, enz),
    A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), A.zero_le(Nat.add(hd, Nat.mul(59n, 1n+hd))),
    good_start(t, z, o, ws, 18790482, Some{1n}, True{}, Some{5n}, True{}, M.one(), M.gap(), v, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), o2, gq, v2, Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)), 29n, 12n, 1n+rp, Nat.mul(20n, 1n+cb)),
    sa, sb)

def tally(+m: An.Aim, +w: +List<Any.Haul>, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +gg: Nat, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +topz: T.Le(Nat.mul(20n, cn), Nat.mul(60n, 1n+cb)), +enz: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+hd)), Nat.mul(Nat.mul(20n, 1n+cb), hn)), +counted: An.Counted(m, t, gg), fair: GL.Fair([R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z))) -> An.Tally(m, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, Nat.mul(Z.span(z), Nat.mul(60n, Nat.mul(1n+cb, 1n+hd))), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)))), Nat.mul(29n, Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)))), Nat.mul(20n, Nat.mul(cn, 1n+hd)), 0n, Any.ticks(w), Nat.add(GL.gained(~G.report, w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), 0n), Nat.add(GL.gained(~(y => GL.work(y)), w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), Nat.add(Pc.worked(0, 0), 0n)), Nat.add(GL.gained(~(y => Gp.crafts(y)), w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), gg), Md.dawn(z)), 0n)):
  tally_at(m, w, t, z, o, ws, gg, n, d, nz, dz, rn, rp, gn, gd, cn, cb, hn, hd, top, en, topz, enz, counted, settled(w, t, z, o, ws, gg, n, d, nz, dz, rn, rp, gn, gd, cn, cb, hn, hd, fair), Gr.slow(), moves())

# ---- What the laws ask for ----


# Under Nominal timing the plastanium comes out.
def keeps_sold(+o: Fo.Three, +ws: +List<B.Way>, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +topz: T.Le(Nat.mul(20n, cn), Nat.mul(60n, 1n+cb)), +enz: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+hd)), Nat.mul(Nat.mul(20n, 1n+cb), hn))) -> GL.sure(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], Md.plant(M.Nominal{}, Z.Even{}, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), 0n), Md.dawn(Z.Even{})):
  (Nat.mul(240n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~G.report, w, Md.plant(M.Nominal{}, Z.Even{}, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), 0n), Md.dawn(Z.Even{})))), Nat.mul(240n, 1n+rp)),
      Pu.sold_plain(rn, Any.ticks(w), Nat.add(GL.gained(~G.report, w, Md.plant(M.Nominal{}, Z.Even{}, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), 0n), Md.dawn(Z.Even{})), 0n), 1n+rp, gd, tally(An.Sold{}, w, M.Nominal{}, Z.Even{}, o, ws, 0n, n, d, nz, dz, rn, rp, gn, gd, cn, cb, hn, hd, top, en, topz, enz, {==}, fair))))

# Under Float the compressor works for it: 60 ticks for each plastanium.
def keeps_work(+o: Fo.Three, +ws: +List<B.Way>, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +topz: T.Le(Nat.mul(20n, cn), Nat.mul(60n, 1n+cb)), +enz: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+hd)), Nat.mul(Nat.mul(20n, 1n+cb), hn))) -> GL.sure(~(y => GL.work(y)), R.per_tick(GL.times(R.Rate{60n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], Md.plant(M.Float{}, Z.Oil{}, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), 5n), Md.dawn(Z.Oil{})):
  (Nat.mul(60n, Nat.mul(120n, 1n+rp)), +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(60n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~(y => GL.work(y)), w, Md.plant(M.Float{}, Z.Oil{}, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), 5n), Md.dawn(Z.Oil{})))), Nat.mul(60n, Nat.mul(120n, 1n+rp))),
      Pu.work_plain(rn, Any.ticks(w), Nat.add(GL.gained(~(y => GL.work(y)), w, Md.plant(M.Float{}, Z.Oil{}, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), 5n), Md.dawn(Z.Oil{})), 0n), 1n+rp, gd, tally(An.Worked{}, w, M.Float{}, Z.Oil{}, o, ws, 5n, n, d, nz, dz, rn, rp, gn, gd, cn, cb, hn, hd, top, en, topz, enz, ({==}, {==}), fair))))

# And the press finishes its crafts. z stays unknown here: with it the numbers would unfold.
def weighs(z: Z.Brew, +k: Nat) -> {Nat.mul(Z.span(z), k) == Nat.mul(20n, k) : Nat}:
  match z:
    case Z.Oil{}:
      {==}
    case Z.Even{}:
      {==}

def press_plain(+z: Z.Brew, +cn: Nat, +cb: Nat, +hd: Nat, +ti: Nat, +so: Nat, +x: Fa.Sells(Nat.mul(Z.span(z), Nat.mul(60n, Nat.mul(1n+cb, 1n+hd))), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)))), Nat.mul(29n, Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)))), Nat.mul(20n, Nat.mul(cn, 1n+hd)), 0n, ti, so)) ->
    T.Le(Nat.mul(cn, ti), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), so), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, Z.span(z)), 29n))))):
  %Fu.told(1n+cb, so, Z.span(z), 29n) : T.Le(Nat.mul(cn, ti), _)
  Fu.bare(19n, Z.span(z), 29n, cn, 1n+cb, hd, ti, so, (%weighs(z, Nat.mul(60n, Nat.mul(1n+cb, 1n+hd))) : T.Le(Nat.mul(ti, Nat.mul(20n, Nat.mul(cn, 1n+hd))), Nat.add(Nat.mul(so, _), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), Nat.mul(60n, Nat.mul(1n+cb, 1n+hd)))), Nat.mul(29n, Nat.mul(60n, Nat.mul(1n+cb, 1n+hd))))))
    x))

def keeps_press(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +n: Nat, +d: Nat, +nz: Nat, +dz: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +cn: Nat, +cb: Nat, +hn: Nat, +hd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(1n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +topz: T.Le(Nat.mul(20n, cn), Nat.mul(60n, 1n+cb)), +enz: T.Le(Nat.mul(20n, Nat.mul(cn, 1n+hd)), Nat.mul(Nat.mul(20n, 1n+cb), hn))) -> GL.sure(~(y => Gp.crafts(y)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd}), R.per_tick(R.Rate{hn, hd})], Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), 14n), Md.dawn(z)):
  (Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, Z.span(z)), 29n))), +w => fair =>
    A.covers_of_le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, GL.gained(~(y => Gp.crafts(y)), w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), 14n), Md.dawn(z)))), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, Z.span(z)), 29n)))),
      press_plain(z, cn, cb, hd, Any.ticks(w), Nat.add(GL.gained(~(y => Gp.crafts(y)), w, Md.plant(t, z, o, ws, R.per_tick(R.Rate{n, d}), R.per_tick(R.Rate{nz, dz}), 14n), Md.dawn(z)), 0n), tally(An.Crafted{}, w, t, z, o, ws, 14n, n, d, nz, dz, rn, rp, gn, gd, cn, cb, hn, hd, top, en, topz, enz, {==}, fair))))
