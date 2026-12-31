import Base
import ./Arith.bend as A
import ./AnySupply.bend as Any
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvPool.bend as Po
import ./PulvSums.bend as S
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriFront.bend as Fr
import ./PulvTriOrder.bend as On
import ./PulvTriState.bend as Fs
import ./PulvTriTick.bend as Tk
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T
import ./PulvTriSync.bend as Sy

# The sand sold over all ticks of the 7x1 of PulvTri, under Nominal timing.
# Written by explore/pulver/proof/triall.py and pre.py.

# What is sold keeps up with what is asked for, but for 1440 ticks of work.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +q: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(40n, Nat.mul(q, k)), Nat.mul(1440n, k)))


def Settled(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re))), 0n)), R.Rate{n, pd}, b, gg), pd) && Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re))), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re))), 0n)), R.Rate{n, pd}, b, gg)))

# s0: the state before the tick, re: what comes of it.
def Bound(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +b: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +s0: G.State, +re: G.After) -> Data:
  Sells(k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(G.report_of(re), GL.gained(~G.report, rest, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re)))), q))

def sums(+got: Nat, +g: Nat, +q: Nat, +aft: Nat, +low: T.Le(aft, Nat.add(got, q))) -> T.Le(Nat.add(g, aft), Nat.add(Nat.add(got, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}], [g, aft, got, q], (low, Unit{}), {==})

def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +got: Nat, +aft: Nat, +q: Nat, +low: T.Le(aft, Nat.add(got, q)), h: Sells(k, x, Nat.add(base, x), ticks, Nat.add(g, aft))) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(got, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{40n, T.V{3n}}, T.Times{1440n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{40n, T.V{5n}}, T.Times{1440n, T.V{4n}}}}, T.Claim{T.Times{40n, T.V{5n}}, T.Times{40n, T.V{3n}}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(got, g), q), k), k, Nat.mul(Nat.add(g, aft), k)], (h, (A.mul_le_mul_l(40n, Nat.mul(Nat.add(g, aft), k), Nat.mul(Nat.add(Nat.add(got, g), q), k), A.mul_le_mul_r(Nat.add(g, aft), Nat.add(Nat.add(got, g), q), k, sums(got, g, q, aft, low))), Unit{})), {==})

def level_is(s: Fs.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> {Any.nth_nat(GL.levels_of(Tk.state_of(s, done, l, clock, warm)), 0n) == l : Nat}:
  match s:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, +ks, +fs, +lf, F.Band{+b5, +l5, +n5}, F.Band{+x, +low, +nap}, F.Band{+b8, +l8, +n8}, +nb, +sold}:
      {==}

def night(+x2: Fs.St, +z2: Fs.Gh, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +lv: Nat, +f: Nat, +done: +List<Nat>, +now: Nat, +x0: Fs.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool,
  +good: Fs.Good(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg))), lv, Nat.add(base, x), was, z, h0, h1, h2, o0, o1, o2, f, x2, z2, Nil{}, done), +syn: Sy.Sync(now, z), +hs: Settled(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, gg, rest, G.After{Tk.state_of(x2, done, lv, now, True{}), Tk.sold_of(x2)}), then: @+tk:B.Tick -> @+x2:Fs.St -> @+z2:Fs.Gh -> @+l:Nat -> @+clock:Nat -> @+f:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+z:Nat -> @+h0:Nat -> @+h1:Nat -> @+h2:Nat -> @+o0:U32 -> @+o1:U32 -> @+o2:U32 -> @+low:T.Le(gg, pd) -> @+good:Fs.Good(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, o0, o1, o2, f, x2, z2, Nil{}, done) -> @+syn:Sy.Sync(clock, z) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, l, clock, True{})), R.Rate{n, pd}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)))) -> Bound(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, rest, base, was, Tk.state_of(x0, done0, l0, clock0, warm0), G.After{Tk.state_of(x2, done, lv, now, True{}), Tk.sold_of(x2)}):
  sells_on(k, x, base, Any.ticks(rest), GL.gained(~G.report, rest, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, lv, now, True{})), G.report_of(G.After{Tk.state_of(x2, done, lv, now, True{}), Tk.sold_of(x2)}), Nat.add(Tk.sold_of(x2), was), was, A.le_refl(Nat.add(Tk.sold_of(x2), was)),
    then(tk, x2, z2, lv, now, f, done, Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg), Nat.add(base, x), was, z, h0, h1, h2, o0, o1, o2, M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg), pd), Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, lv, now, True{})), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg)), (%level_is(x2, done, lv, now, True{}) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, _), R.Rate{n, pd}, b, gg), pd) && Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, lv, now, True{})), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, _), R.Rate{n, pd}, b, gg))); hs)),
      (%Sy.kept_owed(Nat.is_le(5n, lv), c, n, pd, b, gg) : Fs.Good(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, _, lv, Nat.add(base, x), was, z, h0, h1, h2, o0, o1, o2, f, x2, z2, Nil{}, done)
        good), syn, M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg), pd), Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, lv, now, True{})), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg)), (%level_is(x2, done, lv, now, True{}) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, _), R.Rate{n, pd}, b, gg), pd) && Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, lv, now, True{})), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, _), R.Rate{n, pd}, b, gg))); hs))))

def evening(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +now: Nat, +x0: Fs.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +re: G.After,
  ev: Tk.Evening(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg)), Nat.add(base, x), was, z, h0, h1, h2, o0, o1, o2, now, re), +syn: Sy.Sync(now, z), +hs: Settled(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, gg, rest, re), then: @+tk:B.Tick -> @+x2:Fs.St -> @+z2:Fs.Gh -> @+l:Nat -> @+clock:Nat -> @+f:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+z:Nat -> @+h0:Nat -> @+h1:Nat -> @+h2:Nat -> @+o0:U32 -> @+o1:U32 -> @+o2:U32 -> @+low:T.Le(gg, pd) -> @+good:Fs.Good(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, o0, o1, o2, f, x2, z2, Nil{}, done) -> @+syn:Sy.Sync(clock, z) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, l, clock, True{})), R.Rate{n, pd}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)))) -> Bound(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, rest, base, was, Tk.state_of(x0, done0, l0, clock0, warm0), re):
  (+lv, q1) = ev
  (+x2, q2) = q1
  (+z2, q3) = q2
  (+f, q4) = q3
  (+done, q5) = q4
  (+its, good) = q5
  %Equal.sym(G.After, re, G.After{Tk.state_of(x2, done, lv, now, True{}), Tk.sold_of(x2)}, its) : Bound(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, rest, base, was, Tk.state_of(x0, done0, l0, clock0, warm0), _)
  night(x2, z2, sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, tk, b, gg, rest, base, was, z, h0, h1, h2, o0, o1, o2, lv, f, done, now, x0, done0, l0, clock0, warm0, good, syn, (%its : Settled(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, gg, rest, _); hs), then)

def dusk(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +now: Nat, +x0: Fs.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +re: G.After,
  +fits: Sy.Fits(k, c, n, pd, x), ev: Tk.Dusk(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg)), Nat.add(base, x), was, z, h0, h1, h2, o0, o1, o2, now, re), +syn: Sy.Sync(now, z), +hs: Settled(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, gg, rest, re), then: @+tk:B.Tick -> @+x2:Fs.St -> @+z2:Fs.Gh -> @+l:Nat -> @+clock:Nat -> @+f:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+z:Nat -> @+h0:Nat -> @+h1:Nat -> @+h2:Nat -> @+o0:U32 -> @+o1:U32 -> @+o2:U32 -> @+low:T.Le(gg, pd) -> @+good:Fs.Good(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, o0, o1, o2, f, x2, z2, Nil{}, done) -> @+syn:Sy.Sync(clock, z) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, l, clock, True{})), R.Rate{n, pd}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)))) -> Bound(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, rest, base, was, Tk.state_of(x0, done0, l0, clock0, warm0), re):
  evening(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, tk, b, gg, rest, base, was, z, h0, h1, h2, o0, o1, o2, now, x0, done0, l0, clock0, warm0, re, {ev(Sy.low_of(re, k, c, n, pd, x, b, gg, fits, (%Sy.seen_is(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re) : T.Le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(_), 0n)), R.Rate{n, pd}, b, gg), pd)
    M.left(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re))), 0n)), R.Rate{n, pd}, b, gg), pd), Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re))), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re))), 0n)), R.Rate{n, pd}, b, gg)), hs)))) : Tk.Evening(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg)), Nat.add(base, x), was, z, h0, h1, h2, o0, o1, o2, now, re)}, syn, hs, then)

# The same from the state and the books before the tick.
def later(s0: Fs.St, z0: Fs.Gh, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk0: B.Tick, +b: Bool, +clock: Nat, +warm: Bool, +g: Nat, +l: Nat, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +done: +List<Nat>, +re: G.After,
  +fits: Sy.Fits(k, c, n, pd, x), ev: Tk.Next(s0, z0, b, clock, warm, 0n, M.Nominal{}, sp, s2, c0, c1, c2, tk0, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg)), x, re), +syn: Sy.Sync(B.later(clock), Pa.ahead(z)), hs: Settled(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, gg, rest, re), then: @+tk:B.Tick -> @+x2:Fs.St -> @+z2:Fs.Gh -> @+l:Nat -> @+clock:Nat -> @+f:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+z:Nat -> @+h0:Nat -> @+h1:Nat -> @+h2:Nat -> @+o0:U32 -> @+o1:U32 -> @+o2:U32 -> @+low:T.Le(gg, pd) -> @+good:Fs.Good(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, o0, o1, o2, f, x2, z2, Nil{}, done) -> @+syn:Sy.Sync(clock, z) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, l, clock, True{})), R.Rate{n, pd}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)))) -> Bound(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, b, rest, base, Nat.add(Tk.sold_of(s0), was), Tk.state_of(s0, done, l, clock, warm), re):
  match s0 z0:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, +ks, +fs, +lf, F.Band{+b5, +l5, +n5}, F.Band{+x9, +low, +nap}, F.Band{+b8, +l8, +n8}, +nb, +sold} Fs.Gh{Fs.Run{+w0, +j0, +y0, +q0}, Fs.Run{+w1, +j1, +y1, +q1}, Fs.Run{+w2, +j2, +y2, +q2}, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      dusk(sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, B.tick_of(B.later(clock), warm), b, gg, rest, base, Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), p0, p1, p2, B.later(clock), Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{x9, low, nap}, F.Band{b8, l8, n8}, nb, sold}, done, l, clock, warm, re, fits, ev, syn, hs, then)

def keeps_two(s: Pa.Kept) -> T.Le(Fs.pair_keeps(s), 2n):
  match s:
    case Pa.Free{m}:
      {==}
    case Pa.Mine{r, soon}:
      {==}
    case Pa.Yours{r, soon}:
      {==}

def three_most(b: Li.Pos) -> T.Le(Li.count(b), 3n):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

def tal_of(+u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +y: Nat, +q: Nat, m: Fs.Mok(M.Nominal{}, u, h, o, F.Mill{a, p, turn}, Fs.Run{w, v, y, q})) -> T.Le(Nat.add(Nat.add(y, h), v), Nat.add(40n, Nat.mul(40n, q))):
  (wound, (tal, more)) = m
  tal

# 40 ticks of work for each sand made, and what is made is sold but for 8.
def made_sold(+g0: Nat, +g1: Nat, +g2: Nat, +v0: Nat, +v1: Nat, +v2: Nat, +q0: Nat, +q1: Nat, +q2: Nat, +so: Nat, +n1: Nat, +n2: Nat, +e1: Nat, +l0: T.Le(Nat.add(g0, v0), Nat.add(40n, Nat.mul(40n, q0))), +l1: T.Le(Nat.add(g1, v1), Nat.add(40n, Nat.mul(40n, q1))), +l2: T.Le(Nat.add(g2, v2), Nat.add(40n, Nat.mul(40n, q2))), +m1: T.Le(n1, 3n), +m2: T.Le(n2, 3n), +m3: T.Le(e1, 2n),
  +su: T.Le(Nat.add(q0, Nat.add(q1, q2)), Nat.add(so, Nat.add(Nat.add(n1, n2), e1)))) -> T.Le(Nat.add(g0, Nat.add(g1, g2)), Nat.add(440n, Nat.mul(40n, so))):
  +most = {T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.K{8n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}}, T.Claim{T.V{4n}, T.K{3n}}, T.Claim{T.V{5n}, T.K{3n}}, T.Claim{T.V{6n}, T.K{2n}}], [q0, q1, q2, so, n1, n2, e1], (su, (m1, (m2, (m3, Unit{})))), {==}) : T.Le(Nat.add(q0, Nat.add(q1, q2)), Nat.add(so, 8n))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{440n}, T.Times{40n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.K{40n}, T.Times{40n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.Plus{T.K{40n}, T.Times{40n, T.V{7n}}}}, T.Claim{T.Plus{T.V{2n}, T.V{8n}}, T.Plus{T.K{40n}, T.Times{40n, T.V{9n}}}}, T.Claim{T.Times{40n, T.Plus{T.V{5n}, T.Plus{T.V{7n}, T.V{9n}}}}, T.Times{40n, T.Plus{T.V{3n}, T.K{8n}}}}], [g0, g1, g2, so, v0, q0, v1, q1, v2, q2], (l0, (l1, (l2, (A.mul_le_mul_l(40n, Nat.add(q0, Nat.add(q1, q2)), Nat.add(so, 8n), most), Unit{})))), {==})

def tally_k(+m: Nat, +z: Nat, +k: Nat, +h: T.Le(m, Nat.add(440n, Nat.mul(40n, z)))) -> T.Le(Nat.mul(m, k), Nat.add(Nat.mul(440n, k), Nat.mul(40n, Nat.mul(z, k)))):
  +e = {Equal.trans(Nat, Nat.mul(Nat.add(440n, Nat.mul(40n, z)), k), Nat.add(Nat.mul(440n, k), Nat.mul(Nat.mul(40n, z), k)), Nat.add(Nat.mul(440n, k), Nat.mul(40n, Nat.mul(z, k))), A.add_mul(440n, Nat.mul(40n, z), k),
    Equal.cong(Nat, Nat, q => Nat.add(Nat.mul(440n, k), q), Nat.mul(Nat.mul(40n, z), k), Nat.mul(40n, Nat.mul(z, k)), A.mul_assoc(40n, z, k))) : {Nat.mul(Nat.add(440n, Nat.mul(40n, z)), k) == Nat.add(Nat.mul(440n, k), Nat.mul(40n, Nat.mul(z, k))) : Nat}}
  %e : T.Le(Nat.mul(m, k), _)
  A.mul_le_mul_r(m, Nat.add(440n, Nat.mul(40n, z)), k, h)

# At the end all that was asked for is done, but for 1000 ticks of the three pulverizers.
def end_cap(+k: Nat, +base: Nat, +got: Nat, +d: Nat, +cap: T.Le(d, Nat.add(Nat.mul(1000n, k), 0n)), +dn: S.Done(k, base, got, d)) -> T.Le(base, Nat.add(Nat.mul(got, k), Nat.mul(1000n, k))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{1000n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.Times{1000n, T.V{2n}}, T.K{0n}}}], [base, Nat.mul(got, k), k, d], (dn, (cap, Unit{})), {==})

def end_of(+k: Nat, +g: Nat, +m: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +base: Nat, +got: Nat, +u: Nat, +f: Nat, +h: Nat, +zu: {u == 0n : Nat}, p: Po.Pool(k, g, m, s, r, d, e, v, u, f, h), +dn: S.Done(k, base, got, d)) -> T.Le(base, Nat.add(Nat.mul(got, k), Nat.mul(1000n, k))):
  ((line, cap), rest) = p
  end_cap(k, base, got, d, (%zu : Po.Cap(k, _, d); cap), dn)

def done_of(+ra: +List<Ta.Page>, +sp: U32, +t: M.Timing, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +u: Nat, +got: Nat, +d: Nat, +e: Nat, +v: Nat, +u4: Nat, +u7: Nat, +bi: F.Band, +lf: F.Lift, +zu: {u == 0n : Nat},
    h: Fs.Scrap(ra, sp, t, warm, k, g, l, base, a0, a1, a2, w0, w1, w2, u, got, d, e, v, u4, u7, bi, lf)) -> T.Le(base, Nat.add(Nat.mul(got, k), Nat.mul(1000n, k))):
  (known, (timed, (dry, (cold, (pool, dn))))) = h
  end_of(k, g, Nat.add(Fs.count_of(bi), l), Bk.mode(a0, a1, a2), Bk.rest(a0, a1, a2, w0, w1, w2), d, e, v, base, got, u, Fs.flag(u7, bi), u4, zu, pool, dn)

def none_of(+u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, zs: M.Both({0n == u0 : Nat}, M.Both({0n == u1 : Nat}, M.Both({0n == u2 : Nat}, M.Both({0n == u4 : Nat}, M.Both({0n == u5 : Nat}, M.Both({0n == u7 : Nat}, {0n == u8 : Nat}))))))) -> {Bk.sum3(u0, u1, u2) == 0n : Nat}:
  (z0, (z1, (z2, more))) = zs
  Equal.sym(Nat, 0n, Bk.sum3(u0, u1, u2), Tk.none_three(u0, u1, u2, z0, z1, z2))

def stop_sums(+k: Nat, +base: Nat, +got: Nat, +so: Nat, +h: T.Le(base, Nat.add(Nat.mul(got, k), Nat.mul(1000n, k))), +t: T.Le(Nat.mul(got, k), Nat.add(Nat.mul(440n, k), Nat.mul(40n, Nat.mul(so, k))))) -> T.Le(Nat.add(base, 0n), Nat.add(Nat.mul(40n, Nat.mul(so, k)), Nat.mul(1440n, k))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Times{40n, T.V{1n}}, T.Times{1440n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Times{1000n, T.V{2n}}}}, T.Claim{T.V{3n}, T.Plus{T.Times{440n, T.V{2n}}, T.Times{40n, T.V{1n}}}}], [base, Nat.mul(so, k), k, Nat.mul(got, k)], (h, (t, Unit{})), {==})

def stop(s: Fs.St, zz: Fs.Gh, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, good: Fs.Good(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, s, zz, Nil{}, done)) -> Sells(k, x, base, 0n, Nat.add(0n, Nat.add(Tk.sold_of(s), was))):
  match s zz:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, +ks, +fs, +lf, F.Band{+b5, +l5, +n5}, F.Band{+x9, +low, +nap}, F.Band{+b8, +l8, +n8}, +nb, +sold} Fs.Gh{Fs.Run{+w0, +j0, +y0, +q0}, Fs.Run{+w1, +j1, +y1, +q1}, Fs.Run{+w2, +j2, +y2, +q2}, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      (+ord, (k0, (k1, (k2, (ss, (dk, (sc, su))))))) = good
      stop_sums(k, base, Bk.sum3(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2)), Nat.add(sold, was), done_of(ra, sp, M.Nominal{}, B.warm_of(tk), k, g, l, base, a0, a1, a2, w0, w1, w2, Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2)), d, e, v, u4, u7, F.Band{x9, low, nap}, lf, none_of(u0, u1, u2, u4, u5, u7, u8, On.all_done(f, done, u0, u1, u2, u4, u5, u7, u8, n5, nap, n8, ord)), sc), tally_k(Bk.sum3(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2)), Nat.add(sold, was), k, made_sold(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), j0, j1, j2, q0, q1, q2, Nat.add(sold, was), Li.count(b8), Li.count(b5), Fs.pair_keeps(ks), tal_of(u0, h0, o0, a0, p0, t0, w0, j0, y0, q0, k0), tal_of(u1, h1, o1, a1, p1, t1, w1, j1, y1, q1, k1), tal_of(u2, h2, o2, a2, p2, t2, w2, j2, y2, q2, k2), three_most(b8), three_most(b5), keeps_two(ks), su)))

# For all arrivals: whatever comes, as long as less than one scrap is owed.
def runs(w0: +List<Any.Haul>, +s: Fs.St, +zz: Fs.Gh, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +l: Nat, +clock: Nat, +warm: Bool, +f: Nat, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +fits: Sy.Fits(k, c, n, pd, x), +low: T.Le(gg, pd),
  +good: Fs.Good(M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, o0, o1, o2, f, s, zz, Nil{}, done), +cool: Tk.Cool(warm, Tk.d_of(zz)), +syn: Sy.Sync(clock, z), +hs: M.Yes(Any.settles(GL.seen(w0, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(s, done, l, clock, warm)), R.Rate{n, pd}, gg))) ->
    Sells(k, x, base, Any.ticks(w0), Nat.add(GL.gained(~G.report, w0, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, Tk.state_of(s, done, l, clock, warm)), Nat.add(Tk.sold_of(s), was))):
  match w0:
    case Nil{}:
      stop(s, zz, sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, tk, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, good)
    case Con{+h, +rest}:
      later(s, zz, sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, tk, Any.head_bool(Any.brings_of(h)), clock, warm, Nat.mul(c, gg), l, gg, rest, base, was, z, h0, h1, h2, o0, o1, o2, done, G.tick(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, Tk.state_of(s, done, l, clock, warm)), fits,
        Tk.tick_ok(zz, s, Any.head_bool(Any.brings_of(h)), clock, warm, 0n, M.Nominal{}, sp, s2, c0, c1, c2, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, o0, o1, o2, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, Any.head_bool(Any.brings_of(h)), gg)), x, f, done, fast, ok, slow, same, ca, cb,
          T.first(Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z))), Sy.sync_on(clock, z, warm, syn)), T.first(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z)), T.second(Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z))), Sy.sync_on(clock, z, warm, syn))),
          Sy.fit_x(k, c, n, pd, x, fits), Sy.owed_most(k, c, n, pd, x, gg, fits, low), Sy.owing(Any.head_bool(Any.brings_of(h)), k, c, n, pd, x, gg, fits), cool, good),
        T.second(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z)), T.second(Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z))), Sy.sync_on(clock, z, warm, syn))),
        (%Equal.sym(Bool, Any.head_bool(Any.brings_of(h)), Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.tick(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, Tk.state_of(s, done, l, clock, warm))))), 0n)), R.Rate{n, pd}, _, gg), pd) && Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, rt}], 0n}, GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.tick(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, Tk.state_of(s, done, l, clock, warm))))), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.tick(G.Plant{F.parts(M.Nominal{}, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, Tk.state_of(s, done, l, clock, warm))))), 0n)), R.Rate{n, pd}, _, gg)))
          hs),
        +tk9 => +xx9 => +zz9 => +l9 => +clock9 => +f9 => +done9 => +gg9 => +base9 => +was9 => +z9 => +h09 => +h19 => +h29 => +o09 => +o19 => +o29 => +low9 => +good9 => +syn9 => +hs9 => runs(rest, xx9, zz9, sp, s2, c0, c1, c2, ra, rb, k, rt, c, n, pd, x, tk9, l9, clock9, True{}, f9, done9, gg9, base9, was9, z9, h09, h19, h29, o09, o19, o29, fast, ok, slow, same, ca, cb, fits, low9, good9, Unit{}, syn9, hs9))
