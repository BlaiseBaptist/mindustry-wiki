import Base
import ./Arith.bend as A
import ./AnySupply.bend as Any
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyFour.bend as F
import ./PulvManyMade.bend as Md
import ./PulvManyNums.bend as Si
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManySold.bend as So
import ./PulvManyState.bend as Fs
import ./PulvManySums.bend as S
import ./PulvManySync.bend as Sy
import ./PulvManyToil.bend as To
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T
import ./PulvManyTick.bend as Tk

# The plant of the 4x2 keeps up at every rate up to 6 a second, for all arrivals that keep the
# guarantee. Written by explore/pulver/many/proof/up.py and pre.py, after PulvUp of claude/bend2-pulver.

# ---- The first state is good ----

def wide(+k: Nat) -> T.Le(Nat.mul(39n, Nat.mul(4n, k)), Nat.mul(156n, k)):
  T.lin(T.Claim{T.Times{39n, T.Times{4n, T.V{0n}}}, T.Times{156n, T.V{0n}}}, [], [k], Unit{}, {==})

def mill_start(t: M.Timing) -> Fs.Mok(t, 0n, 0n, 0, F.Mill{0n, 0, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}):
  match t:
    case M.Float{}:
      (C.wound_start(M.Float{}), (Unit{}, (Unit{}, ({==}, ({==}, {==})))))
    case M.Nominal{}:
      (C.wound_start(M.Nominal{}), ({==}, (Unit{}, ({==}, ({==}, {==})))))

def ride_start(+rs: +List<Ta.Page>, c: Ro.Clear(rs)) -> Ro.Riding(rs, Li.P0{}, M.one(), 0n, 0n):
  (+ok, +z) = c
  (Unit{}, (Unit{}, Ro.empty_known(rs, ok, z, 0n)))

def good_start(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +k: Nat, +c: Nat) -> Fs.Good(t, sp, s2, c0, c1, c2, c3, B.tick_of(0n, False{}), ra, rb, k, Nat.mul(c, 0n), 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, 0, 0n, Md.new(), Fs.Gh{Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, Md.order()):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : Fs.Good(t, sp, s2, c0, c1, c2, c3, B.tick_of(0n, False{}), ra, rb, k, _, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, 0, 0n, Md.new(), Fs.Gh{Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, Md.order())
  (((({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, {==}))))))), ({==}, ({==}, {==}))),
    (mill_start(t), (mill_start(t), (mill_start(t), (mill_start(t), ((Pa.pair_start(0n), ride_start(rb, cb)), ((Pa.pair_start(0n), ride_start(rb, cb)), ((ride_start(ra, ca), ((A.zero_le(Nat.mul(40n, k)), ({==}, ({==}, {==}))), (Unit{}, (A.zero_le(Nat.mul(4n, k)), (S.many_start(k, 4n, 156n, wide(k)), {==}))))), {==}))))))))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +m: G.Plant, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, m, Md.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, m, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, m, Md.dawn()), Any.settles(GL.seen(w, 0n, m, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))

# Under Nominal timing the sand comes.
def goal_kept(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(12n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()):
  (Nat.mul(3120n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~G.report, w, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()))), Nat.mul(3120n, 1n+rp)),
      Si.sold_plain(rn, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), 0n), 1n+rp, gd,
        So.runs(w, Md.new(), Fs.Gh{Fs.Run{39n, C.ticks(M.Nominal{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Nominal{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Nominal{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Nominal{}), 0n, 0n}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, sp, s2, c0, c1, c2, c3, ra, rb, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), Nat.mul(2n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), B.tick_of(0n, False{}), 0n, 0n, False{}, 0n, Md.order(), 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, 0, fast, slow, ca, cb, (Si.fits_work(rn, 1n+rp, 1n+gd, top), (Si.fits_scrap(rn, gn, 1n+rp, 1n+gd, en), Si.scrap_is(1n+rp, 1n+gd))), A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), good_start(M.Nominal{}, sp, s2, c0, c1, c2, c3, ra, rb, ca, cb, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, 1n+rp)), {==}, {==}, settled(gn, gd, w, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, fair)))))

# Under Float the four pulverizers work 40 full ticks for each sand asked for.
def toil_from(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(12n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), late: Si.Late(rn, 1n+rp, gd)) -> GL.sure(~(y9 => GL.work(y9)), R.per_tick(GL.times(R.Rate{40n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()):
  (+c, all) = late
  (c, +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(40n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~(y9 => GL.work(y9)), w, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()))), c),
      all(Any.ticks(w), Nat.add(GL.gained(~(y9 => GL.work(y9)), w, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()), 0n),
        To.runs(w, Md.new(), Fs.Gh{Fs.Run{39n, C.ticks(M.Float{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Float{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Float{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Float{}), 0n, 0n}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, sp, s2, c0, c1, c2, c3, ra, rb, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), Nat.mul(2n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), B.tick_of(0n, False{}), 0n, 0n, False{}, 0n, Md.order(), 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, 0, fast, slow, ca, cb, (Si.fits_work(rn, 1n+rp, 1n+gd, top), (Si.fits_scrap(rn, gn, 1n+rp, 1n+gd, en), Si.scrap_is(1n+rp, 1n+gd))), A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), good_start(M.Float{}, sp, s2, c0, c1, c2, c3, ra, rb, ca, cb, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, 1n+rp)), {==}, {==}, settled(gn, gd, w, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, fair)))))

def toil_kept(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(12n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~(y9 => GL.work(y9)), R.per_tick(GL.times(R.Rate{40n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn()):
  toil_from(sp, s2, c0, c1, c2, c3, ra, rb, fast, slow, ca, cb, n, d, rn, rp, gn, gd, top, en, Si.late(rn, 1n+rp, gd))
