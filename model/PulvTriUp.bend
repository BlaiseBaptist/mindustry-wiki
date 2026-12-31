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
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvPool.bend as Po
import ./PulvSize.bend as Zi
import ./PulvSums.bend as S
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriFront.bend as Fr
import ./PulvTriMade.bend as Md
import ./PulvTriSize.bend as Si
import ./PulvTriSold.bend as So
import ./PulvTriState.bend as Fs
import ./PulvTriTick.bend as Tk
import ./PulvTriTime.bend as Ti
import ./PulvTriToil.bend as To
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# The plant of the 7x1 for three pulverizers keeps up at every rate up to 9/2 a second, for all
# arrivals that keep the guarantee. Written by explore/pulver/proof/pre.py from triUp.src, after up2.src.

# ---- The first state is good ----

def ord_start() -> Or.Ord(48n, [11n, 10n, 9n, 8n, 7n, 5n, 4n, 2n, 1n, 0n], Nil{}, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n):
  ((({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, {==}))))))), ({==}, ({==}, {==})))

def tal_start(t: M.Timing) -> Co.Tally(t, 0n, C.ticks(t), 0n):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      {==}

def yet_start(t: M.Timing) -> Fs.Yet(0n, t, 0n, 0, 0):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      Unit{}

def mok_start(+t: M.Timing) -> Fs.Mok(t, 0n, 0n, 0, F.Mill{0n, 0, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}):
  (C.wound_start(t), (tal_start(t), (yet_start(t), ({==}, {==}))))

def near_start(t: M.Timing) -> Ti.Near(t, 6n, 0):
  match t:
    case M.Float{}:
      ({==}, ({==}, {==}))
    case M.Nominal{}:
      ({==}, ({==}, {==}))

def ride_start(+rs: +List<Ta.Page>, +e: Nat, c: Ro.Clear(rs)) -> Ro.Riding(rs, Li.P0{}, M.one(), 0n, e):
  (ok, +z) = c
  (Unit{}, (Unit{}, Ro.empty_known(rs, ok, z, e)))

def good_start(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +c: Nat, +ok: M.Yes(Fr.book_leads(ra, sp)), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +west: Bool, +u: Nat, +v: Nat) -> Fs.Good(t, sp, s2, c0, c1, c2, B.tick_of(0n, False{}), ra, rb, k, Nat.mul(c, 0n), 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, 48n, Fs.St{F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, Pa.Free{True{}}, B.Sides{False{}, False{}, False{}, False{}}, F.Lift{0, west, u, v}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, 0n, 0n}, Fs.Gh{Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, 0n, 13n, 6n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [11n, 10n, 9n, 8n, 7n, 5n, 4n, 2n, 1n, 0n]):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : Fs.Good(t, sp, s2, c0, c1, c2, B.tick_of(0n, False{}), ra, rb, k, _, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, 48n, Fs.St{F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, Pa.Free{True{}}, B.Sides{False{}, False{}, False{}, False{}}, F.Lift{0, west, u, v}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, 0n, 0n}, Fs.Gh{Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, Fs.Run{39n, C.ticks(t), 0n, 0n}, 0n, 13n, 6n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [11n, 10n, 9n, 8n, 7n, 5n, 4n, 2n, 1n, 0n])
  (ord_start(), (mok_start(t), (mok_start(t), (mok_start(t), ((Pa.pair_start(0n), ride_start(rb, 0n, cb)), (({==}, Unit{}),
    (((ride_start(ra, 15n, ca), ({==}, {==})), (near_start(t), (Unit{}, (A.zero_le(Nat.mul(3n, k)), (Po.begins(k, Bk.mode(0n, 0n, 0n), Bk.rest(0n, 0n, 0n, 39n, 39n, 39n)), S.done_start(k)))))), {==})))))))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +west: Bool, +u: Nat, +v: Nat, +n: Nat, +d: Nat, +gauge: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{F.parts(t, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn(west, u, v))) -> M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{F.parts(t, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn(west, u, v)), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, G.Plant{F.parts(t, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn(west, u, v)), Any.settles(GL.seen(w, 0n, G.Plant{F.parts(t, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], gauge}, Md.dawn(west, u, v)), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))


# Under Nominal timing the sand comes.
def goal_kept(+sp: U32, +s2: U32, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +west: Bool, +u: Nat, +v: Nat, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(9n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn(west, u, v)):
  (Nat.mul(2160n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~G.report, w, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn(west, u, v)))), Nat.mul(2160n, 1n+rp)),
      Si.sold_plain(rn, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn(west, u, v)), 0n), 1n+rp, gd,
        So.runs(w, Fs.St{F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, Pa.Free{True{}}, B.Sides{False{}, False{}, False{}, False{}}, F.Lift{0, west, u, v}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, 0n, 0n}, Fs.Gh{Fs.Run{39n, C.ticks(M.Nominal{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Nominal{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Nominal{}), 0n, 0n}, 0n, 13n, 6n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, sp, s2, c0, c1, c2, ra, rb, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), Nat.mul(2n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), B.tick_of(0n, False{}), 0n, 0n, False{}, 48n, [11n, 10n, 9n, 8n, 7n, 5n, 4n, 2n, 1n, 0n], 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, fast, ok, slow, same, ca, cb, (Si.fits_work(rn, 1n+rp, 1n+gd, top), (Zi.fits_scrap(rn, gn, 1n+rp, 1n+gd, en), Zi.scrap_is(1n+rp, 1n+gd))), A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), good_start(M.Nominal{}, sp, s2, c0, c1, c2, ra, rb, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, 1n+rp), ok, ca, cb, west, u, v), {==}, {==}, settled(gn, gd, w, M.Nominal{}, sp, s2, c0, c1, c2, west, u, v, n, d, 0n, fair)))))

# Under Float the pulverizers work 40 full ticks for each sand asked for.
def toil_kept(+sp: U32, +s2: U32, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +west: Bool, +u: Nat, +v: Nat, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(9n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(1n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~(y9 => GL.work(y9)), R.per_tick(GL.times(R.Rate{40n, 0n}, R.Rate{rn, rp})), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn(west, u, v)):
  (Nat.mul(20n, Nat.mul(3000n, 1n+rp)), +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(40n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~(y9 => GL.work(y9)), w, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn(west, u, v)))), Nat.mul(20n, Nat.mul(3000n, 1n+rp))),
      Si.toil_plain(rn, Any.ticks(w), Nat.add(GL.gained(~(y9 => GL.work(y9)), w, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], 15n}, Md.dawn(west, u, v)), 0n), 1n+rp, gd,
        To.runs(w, Fs.St{F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, Pa.Free{True{}}, B.Sides{False{}, False{}, False{}, False{}}, F.Lift{0, west, u, v}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, 0n, 0n}, Fs.Gh{Fs.Run{39n, C.ticks(M.Float{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Float{}), 0n, 0n}, Fs.Run{39n, C.ticks(M.Float{}), 0n, 0n}, 0n, 13n, 6n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, sp, s2, c0, c1, c2, ra, rb, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), Nat.mul(2n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), B.tick_of(0n, False{}), 0n, 0n, False{}, 48n, [11n, 10n, 9n, 8n, 7n, 5n, 4n, 2n, 1n, 0n], 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0, 0, 0, fast, ok, slow, same, ca, cb, (Si.fits_work(rn, 1n+rp, 1n+gd, top), (Zi.fits_scrap(rn, gn, 1n+rp, 1n+gd, en), Zi.scrap_is(1n+rp, 1n+gd))), A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), good_start(M.Float{}, sp, s2, c0, c1, c2, ra, rb, Nat.mul(3n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, 1n+rp), ok, ca, cb, west, u, v), {==}, {==}, settled(gn, gd, w, M.Float{}, sp, s2, c0, c1, c2, west, u, v, n, d, 15n, fair)))))
