import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./AnySupply.bend as Any
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PulvClock.bend as C
import ./PressOrder.bend as O
import ./PulvSums.bend as S
import ./PulvOne.bend as P
import ./PulvTick.bend as Tk
import ./PulvAny.bend as An
import ./PulvSold.bend as So
import ./PulvToil.bend as To
import ./PulvSize.bend as Si
import ./PulvMade.bend as Md
import ./Ports.bend as Po
import ./ThreeFeed.bend as Fe
import ./GenUp.bend as Up
import ./PulvTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# The plant of the 3x1 for one pulverizer keeps up at every rate up to 3/2 a second, for all
# arrivals that keep the guarantee. Written by explore/pulver/proof/pre.py from up.src, after
# PressUp of claude/bend2-graphite.


# ---- The first state is good ----

def slow_of(+o1: U32, +gp: U32, +s: U32, +v: Nat, h: Fe.Belt(o1, gp, s, v, 12n, 28n)) -> P.Gear(s, o1, gp, v):
  (speed, (wide, more)) = h
  (speed, wide)

# A faster belt does at least what a slower one does.
def quick_of(+o1: U32, +gp: U32, +s: U32, +s2: U32, +v: Nat, +v2: Nat, +le: T.Below(s2, s), h: P.Gear(s2, o1, gp, v), g: Fe.Belt(o1, gp, s, v2, 5n, 12n)) -> P.Gear(s, o1, gp, v):
  (((eo, eg), ((a, b), (st, sl))), wide) = h
  ((e2, ((a2, b2), more)), m2) = g
  (((eo, eg), ((a2, b2), (A.le_trans(Nat.add(v, 32n), T.val(s2), T.val(s), st, T.le_val(s2, s, le)), sl))), wide)

def good_start(+t: M.Timing, +o1: U32, +v: Nat, +k: Nat, +c: Nat) -> P.Good(t, B.tick_of(0n, False{}), o1, v, k, Nat.mul(c, 0n), 0n, 0n, 0n, 0, 0n, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{C.ticks(t), 39n, 0n, 29n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [6n, 5n, 4n, 3n, 0n]):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : P.Good(t, B.tick_of(0n, False{}), o1, v, k, _, 0n, 0n, 0n, 0, 0n, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{C.ticks(t), 39n, 0n, 29n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [6n, 5n, 4n, 3n, 0n])
  ((({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, ({==}, (Unit{}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))))), ((S.stock_start(k), ((S.done_start(k), S.tally_start(t)), C.wound_start(t))), ((Unit{}, Unit{}), (({==}, Unit{}), Unit{}))))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +t: M.Timing, +s: U32, +s2: U32, +gauge: Nat, +n: Nat, +d: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{P.parts(t, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{P.parts(t, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, G.Plant{P.parts(t, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn()), Any.settles(GL.seen(w, 0n, G.Plant{P.parts(t, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))


# Under Nominal timing the sand comes.
def goal_kept(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +gear: P.Gear(s, o1, gp, v), +gear2: P.Gear(s2, o1, gp, v), +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(3n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()):
  (Nat.mul(240n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~G.report, w, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()))), Nat.mul(240n, 1n+rp)),
      Si.sold_plain(rn, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), 0n), 1n+rp, gd,
        So.runs(w, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{C.ticks(M.Nominal{}), 39n, 0n, 29n, 0n, 0n, 0n, 0n, 0n}, s, s2, o1, gp, v, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), Nat.mul(2n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), B.tick_of(0n, False{}), 0n, 0n, False{}, [6n, 5n, 4n, 3n, 0n], 0n, 0n, 0n, 0, 0n, gear, gear2, (Si.fits_work(rn, 1n+rp, 1n+gd, top), (Si.fits_scrap(rn, gn, 1n+rp, 1n+gd, en), Si.scrap_is(1n+rp, 1n+gd))), A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), good_start(M.Nominal{}, o1, v, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, 1n+rp)), A.zero_le(Nat.mul(79n, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)))), settled(gn, gd, w, M.Nominal{}, s, s2, 0n, n, d, fair)))))

# Under Float the pulverizer works 40 full ticks for each sand asked for.
def toil_kept(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +gear: P.Gear(s, o1, gp, v), +gear2: P.Gear(s2, o1, gp, v), +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(3n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~(y9 => GL.work(y9)), R.per_tick(GL.times(R.Rate{40n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()):
  (Nat.mul(20n, Nat.mul(240n, 1n+rp)), +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(40n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~(y9 => GL.work(y9)), w, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()))), Nat.mul(20n, Nat.mul(240n, 1n+rp))),
      Si.toil_plain(rn, Any.ticks(w), Nat.add(GL.gained(~(y9 => GL.work(y9)), w, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()), 0n), 1n+rp, gd,
        To.runs(w, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, P.O0{}, M.one(), 0n, 0n, 0n}, P.Gh{C.ticks(M.Float{}), 39n, 0n, 29n, 0n, 0n, 0n, 0n, 0n}, s, s2, o1, gp, v, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), Nat.mul(2n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), B.tick_of(0n, False{}), 0n, 0n, False{}, [6n, 5n, 4n, 3n, 0n], 0n, 0n, 0n, 0, 0n, gear, gear2, (Si.fits_work(rn, 1n+rp, 1n+gd, top), (Si.fits_scrap(rn, gn, 1n+rp, 1n+gd, en), Si.scrap_is(1n+rp, 1n+gd))), A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), good_start(M.Float{}, o1, v, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, 1n+rp)), A.zero_le(Nat.mul(79n, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)))), settled(gn, gd, w, M.Float{}, s, s2, 15n, n, d, fair)))))

