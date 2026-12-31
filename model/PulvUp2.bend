import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PulvClock.bend as C
import ./PulvExit.bend as E
import ./PulvLane.bend as La
import ./PulvOne.bend as P
import ./PulvSplit.bend as X
import ./PulvSums.bend as S
import ./Timing.bend as T
import ./PulvPair.bend as Q
import ./PulvTwin.bend as W
import ./AnySupply.bend as Any
import ./GenLaw.bend as GL
import ./PulvAny2.bend as Ay
import ./PulvMade2.bend as Md
import ./PulvShare.bend as H
import ./PulvSize2.bend as Si
import ./PulvSold2.bend as So
import ./PulvTick2.bend as Tw
import ./PulvToil2.bend as To
import ./Rate.bend as R
import ./ThreeFeed.bend as Fe

# The plant of the 4x1 for two pulverizers keeps up at every rate up to 3 a second, for all
# arrivals that keep the guarantee. Written by explore/pulver/proof/pre.py from up2.src, after
# PressUp2 of claude/bend2-graphite.

def fast_with(+s: U32, +o1: U32, +gp: U32, +v: Nat, h: Fe.Belt(o1, gp, s, v, 5n, 12n)) -> W.Fast(s, o1, gp, v):
  (speed, wide) = h
  (speed, wide)

def fast() -> W.Fast(43003360, M.one(), M.gap(), T.val(43003328)):
  fast_with(43003360, M.one(), M.gap(), T.val(43003328), Fe.quick_belt())

# ---- The first state is good ----

def all_start() -> U.All([0n, 0n, 60n, 60n, 0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n], Nil{}, [7n, 6n, 5n, 4n, 1n, 0n]):
  ((({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), Unit{})))))))), (Unit{}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))

def own_start(+t: M.Timing, +k: Nat) -> W.Own(t, B.tick_of(0n, False{}), k, 0n, 0, 0n, 0, C.ticks(t), 39n, 0n, 0n, 0n, 0n):
  ((S.done_start(k), S.tally_start(t)), ((C.wound_start(t), {==}), (Unit{}, Unit{})))

def good_start(+t: M.Timing, +o1: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +c: Nat) -> W.Good(t, B.tick_of(0n, False{}), o1, v, vf, v1, v2, v4, k, 0n, Nat.mul(c, 0n), 0n, 0n, 0n, 0, 0n, 0, 0n, Md.first(), W.Gh{C.ticks(t), 39n, 0n, 0n, 0n, C.ticks(t), 39n, 0n, 0n, 0n, 13n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [7n, 6n, 5n, 4n, 1n, 0n]):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : W.Good(t, B.tick_of(0n, False{}), o1, v, vf, v1, v2, v4, k, 0n, _, 0n, 0n, 0n, 0, 0n, 0, 0n, Md.first(), W.Gh{C.ticks(t), 39n, 0n, 0n, 0n, C.ticks(t), 39n, 0n, 0n, 0n, 13n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [7n, 6n, 5n, 4n, 1n, 0n])
  (all_start(), (((H.begins(k, 0n, 1n, {==}, {==}), own_start(t, k)), (H.begins(k, 1n, 0n, {==}, {==}), own_start(t, k))),
    (({==}, Unit{}), (({==}, {==}), (Unit{}, {==})))))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +t: M.Timing, +ob: Q.Order2, +s: U32, +sf: U32, +n: Nat, +d: Nat, +gauge: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{Q.parts(t, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{Q.parts(t, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, G.Plant{Q.parts(t, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn()), Any.settles(GL.seen(w, 0n, G.Plant{Q.parts(t, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))


# Under Nominal timing the sand comes.
def goal_kept(+ob: Q.Order2, +s: U32, +sf: U32, +n: Nat, +d: Nat, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(3n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{Q.parts(M.Nominal{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()):
  (Nat.mul(660n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~G.report, w, G.Plant{Q.parts(M.Nominal{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()))), Nat.mul(660n, 1n+rp)),
      Si.sold_plain(rn, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{Q.parts(M.Nominal{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), 0n), 1n+rp, gd,
        So.runs(w, Md.first(), W.Gh{C.ticks(M.Nominal{}), 39n, 0n, 0n, 0n, C.ticks(M.Nominal{}), 39n, 0n, 0n, 0n, 13n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, ob, s, sf, o1, gp, v, vf, v1, v2, v4, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), Nat.mul(2n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(rn, 1n+gd), B.tick_of(0n, False{}), 0n, 0n, False{}, [7n, 6n, 5n, 4n, 1n, 0n], 0n, 0n, 0n, 0, 0n, 0, 0n, gear, fast, (Si.fits_work(rn, 1n+rp, 1n+gd, top), (Si.fits_scrap(rn, gn, 1n+rp, 1n+gd, en), Si.scrap_is(1n+rp, 1n+gd))), {==}, A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))),
          good_start(M.Nominal{}, o1, v, vf, v1, v2, v4, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, 1n+rp)), (A.zero_le(Nat.mul(79n, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)))), A.zero_le(Nat.mul(79n, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd))))), settled(gn, gd, w, M.Nominal{}, ob, s, sf, n, d, 0n, fair)))))

# Under Float the pulverizers work 40 full ticks for each sand asked for.
def toil_kept(+ob: Q.Order2, +s: U32, +sf: U32, +n: Nat, +d: Nat, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(3n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~(y9 => GL.work(y9)), R.per_tick(GL.times(R.Rate{40n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()):
  (Nat.mul(20n, Nat.mul(480n, 1n+rp)), +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(40n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~(y9 => GL.work(y9)), w, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()))), Nat.mul(20n, Nat.mul(480n, 1n+rp))),
      Si.toil_plain(rn, Any.ticks(w), Nat.add(GL.gained(~(y9 => GL.work(y9)), w, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()), 0n), 1n+rp, gd,
        To.runs(w, Md.first(), W.Gh{C.ticks(M.Float{}), 39n, 0n, 0n, 0n, C.ticks(M.Float{}), 39n, 0n, 0n, 0n, 13n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, ob, s, sf, o1, gp, v, vf, v1, v2, v4, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), Nat.mul(2n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(rn, 1n+gd), B.tick_of(0n, False{}), 0n, 0n, False{}, [7n, 6n, 5n, 4n, 1n, 0n], 0n, 0n, 0n, 0, 0n, 0, 0n, gear, fast, (Si.fits_work(rn, 1n+rp, 1n+gd, top), (Si.fits_scrap(rn, gn, 1n+rp, 1n+gd, en), Si.scrap_is(1n+rp, 1n+gd))), {==}, A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))),
          good_start(M.Float{}, o1, v, vf, v1, v2, v4, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, 1n+rp)), (A.zero_le(Nat.mul(79n, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)))), A.zero_le(Nat.mul(79n, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd))))), settled(gn, gd, w, M.Float{}, ob, s, sf, n, d, 15n, fair)))))
