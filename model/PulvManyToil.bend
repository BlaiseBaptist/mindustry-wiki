import Base
import ./Arith.bend as A
import ./AnySupply.bend as Any
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyBooks.bend as Bo
import ./PulvManyCook.bend as Co
import ./PulvManyFour.bend as F
import ./PulvManyOrder.bend as On
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManyState.bend as Fs
import ./PulvManySums.bend as S
import ./PulvManyTick.bend as Tk
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./PyraOrder.bend as O
import ./Rate.bend as R
import ./Timing.bend as T
import ./PulvManySync.bend as Sy

# The ticks of full work over all ticks of the 4x2 of PulvManyFour, under Float timing.
# Written by explore/pulver/many/proof/all.py and pre.py.

# The work keeps up with what is asked for, but for 1600 ticks of work.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +q: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(1n, Nat.mul(q, k)), Nat.mul(1600n, k)))


def work_of(zz: Fs.Gh, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat) -> Nat:
  match zz:
    case Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3))

def prog0(x: Fs.St) -> U32:
  match x:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold}:
      p0

def prog1(x: Fs.St) -> U32:
  match x:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold}:
      p1

def prog2(x: Fs.St) -> U32:
  match x:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold}:
      p2

def prog3(x: Fs.St) -> U32:
  match x:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold}:
      p3

def Settled(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re))), 0n)), R.Rate{n, pd}, b, gg), pd) && Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re))), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re))), 0n)), R.Rate{n, pd}, b, gg)))

# s0: the state before the tick, re: what comes of it.
def Bound(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +b: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +s0: G.State, +re: G.After) -> Data:
  Sells(k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(GL.between(s0, GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re)), 15n), GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re)))), q))

def sums(+got: Nat, +g: Nat, +q: Nat, +aft: Nat, +low: T.Le(aft, Nat.add(got, q))) -> T.Le(Nat.add(g, aft), Nat.add(Nat.add(got, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}], [g, aft, got, q], (low, Unit{}), {==})

def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +got: Nat, +aft: Nat, +q: Nat, +low: T.Le(aft, Nat.add(got, q)), h: Sells(k, x, Nat.add(base, x), ticks, Nat.add(g, aft))) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(got, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{1n, T.V{3n}}, T.Times{1600n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{1n, T.V{5n}}, T.Times{1600n, T.V{4n}}}}, T.Claim{T.Times{1n, T.V{5n}}, T.Times{1n, T.V{3n}}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(got, g), q), k), k, Nat.mul(Nat.add(g, aft), k)], (h, (A.mul_le_mul_l(1n, Nat.mul(Nat.add(g, aft), k), Nat.mul(Nat.add(Nat.add(got, g), q), k), A.mul_le_mul_r(Nat.add(g, aft), Nat.add(Nat.add(got, g), q), k, sums(got, g, q, aft, low))), Unit{})), {==})

# The gates are no makers.
def no_flips(s: B.Sides, +r: +List<G.Cell>) -> {GL.turns(r) == GL.turns(F.flips(s) <> r) : +List<GL.Turn>}:
  match s:
    case B.Sides{e, n, w, s}:
      {==}

def turns_of(s: G.State) -> +List<GL.Turn>:
  match s:
    case G.State{xs, o1, l1, c1, w1, f1}:
      GL.turns(xs)

# Only the pulverizers are makers.
def turns_are(s: Fs.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> {turns_of(Tk.state_of(s, done, l, clock, warm)) == [GL.Turn{Rs.pulverizer(), prog0(s)}, GL.Turn{Rs.pulverizer(), prog1(s)}, GL.Turn{Rs.pulverizer(), prog2(s)}, GL.Turn{Rs.pulverizer(), prog3(s)}] : +List<GL.Turn>}:
  match s:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold}:
      %no_flips(fs, [G.Still{}, F.flips(fg), F.flips(fi), F.band(1n, F.Band{x, low, nap}), F.band(0n, F.Band{b9, l9, n9}), F.band(0n, F.Band{b10, l10, n10}), F.still(nb), G.Still{}, G.Still{}]) : {GL.Turn{Rs.pulverizer(), p0} <> GL.Turn{Rs.pulverizer(), p1} <> GL.Turn{Rs.pulverizer(), p2} <> GL.Turn{Rs.pulverizer(), p3} <> _ == [GL.Turn{Rs.pulverizer(), p0}, GL.Turn{Rs.pulverizer(), p1}, GL.Turn{Rs.pulverizer(), p2}, GL.Turn{Rs.pulverizer(), p3}] : +List<GL.Turn>}
      %no_flips(fg, [F.flips(fi), F.band(1n, F.Band{x, low, nap}), F.band(0n, F.Band{b9, l9, n9}), F.band(0n, F.Band{b10, l10, n10}), F.still(nb), G.Still{}, G.Still{}]) : {GL.Turn{Rs.pulverizer(), p0} <> GL.Turn{Rs.pulverizer(), p1} <> GL.Turn{Rs.pulverizer(), p2} <> GL.Turn{Rs.pulverizer(), p3} <> _ == [GL.Turn{Rs.pulverizer(), p0}, GL.Turn{Rs.pulverizer(), p1}, GL.Turn{Rs.pulverizer(), p2}, GL.Turn{Rs.pulverizer(), p3}] : +List<GL.Turn>}
      %no_flips(fi, [F.band(1n, F.Band{x, low, nap}), F.band(0n, F.Band{b9, l9, n9}), F.band(0n, F.Band{b10, l10, n10}), F.still(nb), G.Still{}, G.Still{}]) : {GL.Turn{Rs.pulverizer(), p0} <> GL.Turn{Rs.pulverizer(), p1} <> GL.Turn{Rs.pulverizer(), p2} <> GL.Turn{Rs.pulverizer(), p3} <> _ == [GL.Turn{Rs.pulverizer(), p0}, GL.Turn{Rs.pulverizer(), p1}, GL.Turn{Rs.pulverizer(), p2}, GL.Turn{Rs.pulverizer(), p3}] : +List<GL.Turn>}
      {==}

def between_is(s: Fs.St, s2: Fs.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool, +done2: +List<Nat>, +l2: Nat, +clock2: Nat, +warm2: Bool) ->
    {GL.between(Tk.state_of(s, done, l, clock, warm), Tk.state_of(s2, done2, l2, clock2, warm2), 15n) == GL.worked(turns_of(Tk.state_of(s, done, l, clock, warm)), turns_of(Tk.state_of(s2, done2, l2, clock2, warm2)), 15n) : Nat}:
  match s s2:
    case Fs.St{F.Mill{+a_a0, +a_p0, +a_t0}, F.Mill{+a_a1, +a_p1, +a_t1}, F.Mill{+a_a2, +a_p2, +a_t2}, F.Mill{+a_a3, +a_p3, +a_t3}, +a_ks, +a_kn, +a_fs, +a_fg, +a_fi, F.Band{+a_x, +a_low, +a_nap}, F.Band{+a_b9, +a_l9, +a_n9}, F.Band{+a_b10, +a_l10, +a_n10}, +a_nb, +a_sold} Fs.St{F.Mill{+b_a0, +b_p0, +b_t0}, F.Mill{+b_a1, +b_p1, +b_t1}, F.Mill{+b_a2, +b_p2, +b_t2}, F.Mill{+b_a3, +b_p3, +b_t3}, +b_ks, +b_kn, +b_fs, +b_fg, +b_fi, F.Band{+b_x, +b_low, +b_nap}, F.Band{+b_b9, +b_l9, +b_n9}, F.Band{+b_b10, +b_l10, +b_n10}, +b_nb, +b_sold}:
      {==}

# A tick that counts here is a full step for the law.
def pace_low(y: Nat, +p0: U32, +p: U32, h: Co.Pace(M.Float{}, y, p0, p)) -> T.Le(y, M.ones(U32.is_eq(p, GL.paced(13421773, 536870912, p0)))):
  match y:
    case 0n:
      A.zero_le(M.ones(U32.is_eq(p, GL.paced(13421773, 536870912, p0))))
    case 1n:
      %Equal.sym(U32, p, Co.turned(M.Float{}, p0), h) : T.Le(1n, M.ones(U32.is_eq(_, GL.paced(13421773, 536870912, p0))))
      %Equal.sym(Bool, U32.is_eq(Co.turned(M.Float{}, p0), Co.turned(M.Float{}, p0)), True{}, M.u32_same(Co.turned(M.Float{}, p0))) : T.Le(1n, M.ones(_))
      {==}
    case 2n+x:
      Empty.absurd(T.Le(2n+x, M.ones(U32.is_eq(p, GL.paced(13421773, 536870912, p0)))), A.false_true(h))

def pace_of(+t: M.Timing, +u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +y: Nat, +q: Nat, +zu: {0n == u : Nat}, m: Fs.Mok(t, u, h, o, F.Mill{a, p, turn}, Fs.Run{w, v, y, q})) -> Co.Pace(t, y, o, p):
  (wound, (tal, (yet, lim))) = m
  (%Equal.sym(Nat, 0n, u, zu) : Fs.Yet(_, t, y, o, p)
    yet)

def add_four(+y0: Nat, +y1: Nat, +y2: Nat, +y3: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +b0: Nat, +b1: Nat, +b2: Nat, +b3: Nat, +l0: T.Le(y0, b0), +l1: T.Le(y1, b1), +l2: T.Le(y2, b2), +l3: T.Le(y3, b3)) -> T.Le(Fs.sum4(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3)), Nat.add(Nat.add(b0, Nat.add(b1, Nat.add(b2, Nat.add(b3, 0n)))), Fs.sum4(h0, h1, h2, h3))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}, T.Plus{T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.Plus{T.V{11n}, T.K{0n}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.Plus{T.V{5n}, T.V{7n}}}}}}, [T.Claim{T.V{0n}, T.V{8n}}, T.Claim{T.V{2n}, T.V{9n}}, T.Claim{T.V{4n}, T.V{10n}}, T.Claim{T.V{6n}, T.V{11n}}], [y0, h0, y1, h1, y2, h2, y3, h3, b0, b1, b2, b3], (l0, (l1, (l2, (l3, Unit{})))), {==})

def low_all(+u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +y0: Nat, +y1: Nat, +y2: Nat, +y3: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +a0: Nat, +p0: U32, +t0: Nat, +w0: Nat, +v0: Nat, +q0: Nat, +o0: U32, +a1: Nat, +p1: U32, +t1: Nat, +w1: Nat, +v1: Nat, +q1: Nat, +o1: U32, +a2: Nat, +p2: U32, +t2: Nat, +w2: Nat, +v2: Nat, +q2: Nat, +o2: U32, +a3: Nat, +p3: U32, +t3: Nat, +w3: Nat, +v3: Nat, +q3: Nat, +o3: U32,
  zs: M.Both({0n == u0 : Nat}, M.Both({0n == u1 : Nat}, M.Both({0n == u2 : Nat}, M.Both({0n == u3 : Nat}, M.Both({0n == u8 : Nat}, M.Both({0n == u9 : Nat}, {0n == u10 : Nat})))))),
  k0: Fs.Mok(M.Float{}, u0, h0, o0, F.Mill{a0, p0, t0}, Fs.Run{w0, v0, y0, q0}), k1: Fs.Mok(M.Float{}, u1, h1, o1, F.Mill{a1, p1, t1}, Fs.Run{w1, v1, y1, q1}), k2: Fs.Mok(M.Float{}, u2, h2, o2, F.Mill{a2, p2, t2}, Fs.Run{w2, v2, y2, q2}), k3: Fs.Mok(M.Float{}, u3, h3, o3, F.Mill{a3, p3, t3}, Fs.Run{w3, v3, y3, q3})) ->
    T.Le(Fs.sum4(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3)), Nat.add(GL.worked([GL.Turn{Rs.pulverizer(), o0}, GL.Turn{Rs.pulverizer(), o1}, GL.Turn{Rs.pulverizer(), o2}, GL.Turn{Rs.pulverizer(), o3}], [GL.Turn{Rs.pulverizer(), p0}, GL.Turn{Rs.pulverizer(), p1}, GL.Turn{Rs.pulverizer(), p2}, GL.Turn{Rs.pulverizer(), p3}], 15n), Fs.sum4(h0, h1, h2, h3))):
  (z0, (z1, (z2, (z3, more)))) = zs
  add_four(y0, y1, y2, y3, h0, h1, h2, h3, M.ones(U32.is_eq(p0, GL.paced(13421773, 536870912, o0))), M.ones(U32.is_eq(p1, GL.paced(13421773, 536870912, o1))), M.ones(U32.is_eq(p2, GL.paced(13421773, 536870912, o2))), M.ones(U32.is_eq(p3, GL.paced(13421773, 536870912, o3))), pace_low(y0, o0, p0, pace_of(M.Float{}, u0, h0, o0, a0, p0, t0, w0, v0, y0, q0, z0, k0)), pace_low(y1, o1, p1, pace_of(M.Float{}, u1, h1, o1, a1, p1, t1, w1, v1, y1, q1, z1, k1)), pace_low(y2, o2, p2, pace_of(M.Float{}, u2, h2, o2, a2, p2, t2, w2, v2, y2, q2, z2, k2)), pace_low(y3, o3, p3, pace_of(M.Float{}, u3, h3, o3, a3, p3, t3, w3, v3, y3, q3, z3, k3)))

def work_low(x2: Fs.St, z2: Fs.Gh, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +tk: B.Tick, +g: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +x0: Fs.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +f: Nat, +done: +List<Nat>, +lv: Nat, +now: Nat, good: Fs.Good(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, lv, base, was, z, h0, h1, h2, h3, prog0(x0), prog1(x0), prog2(x0), prog3(x0), f, x2, z2, Nil{}, done)) -> T.Le(work_of(z2, h0, h1, h2, h3), Nat.add(GL.between(Tk.state_of(x0, done0, l0, clock0, warm0), Tk.state_of(x2, done, lv, now, True{}), 15n), Fs.sum4(h0, h1, h2, h3))):
  match x2 z2:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold} Fs.Gh{Fs.Run{+w0, +v0, +y0, +q0}, Fs.Run{+w1, +v1, +y1, +q1}, Fs.Run{+w2, +v2, +y2, +q2}, Fs.Run{+w3, +v3, +y3, +q3}, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      (+ord, (k0, (k1, (k2, (k3, more))))) = good
      %Equal.sym(Nat, GL.between(Tk.state_of(x0, done0, l0, clock0, warm0), Tk.state_of(Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{x, low, nap}, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, sold}, done, lv, now, True{}), 15n), GL.worked(turns_of(Tk.state_of(x0, done0, l0, clock0, warm0)), turns_of(Tk.state_of(Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{x, low, nap}, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, sold}, done, lv, now, True{})), 15n), between_is(x0, Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{x, low, nap}, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, sold}, done0, l0, clock0, warm0, done, lv, now, True{})) : T.Le(work_of(Fs.Gh{Fs.Run{w0, v0, y0, q0}, Fs.Run{w1, v1, y1, q1}, Fs.Run{w2, v2, y2, q2}, Fs.Run{w3, v3, y3, q3}, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, h0, h1, h2, h3), Nat.add(_, Fs.sum4(h0, h1, h2, h3)))
      %Equal.sym(+List<GL.Turn>, turns_of(Tk.state_of(x0, done0, l0, clock0, warm0)), [GL.Turn{Rs.pulverizer(), prog0(x0)}, GL.Turn{Rs.pulverizer(), prog1(x0)}, GL.Turn{Rs.pulverizer(), prog2(x0)}, GL.Turn{Rs.pulverizer(), prog3(x0)}], turns_are(x0, done0, l0, clock0, warm0)) : T.Le(work_of(Fs.Gh{Fs.Run{w0, v0, y0, q0}, Fs.Run{w1, v1, y1, q1}, Fs.Run{w2, v2, y2, q2}, Fs.Run{w3, v3, y3, q3}, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, h0, h1, h2, h3), Nat.add(GL.worked(_, turns_of(Tk.state_of(Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{x, low, nap}, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, sold}, done, lv, now, True{})), 15n), Fs.sum4(h0, h1, h2, h3)))
      low_all(u0, u1, u2, u3, u8, u9, u10, y0, y1, y2, y3, h0, h1, h2, h3, a0, p0, t0, w0, v0, q0, prog0(x0), a1, p1, t1, w1, v1, q1, prog1(x0), a2, p2, t2, w2, v2, q2, prog2(x0), a3, p3, t3, w3, v3, q3, prog3(x0), On.all_done(f, done, u0, u1, u2, u3, u8, u9, u10, nap, n9, n10, ord), k0, k1, k2, k3)

def level_is(s: Fs.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> {Any.nth_nat(GL.levels_of(Tk.state_of(s, done, l, clock, warm)), 0n) == l : Nat}:
  match s:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold}:
      {==}

def night(+x2: Fs.St, +z2: Fs.Gh, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +lv: Nat, +f: Nat, +done: +List<Nat>, +now: Nat, +x0: Fs.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool,
  +good: Fs.Good(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg))), lv, Nat.add(base, x), was, z, h0, h1, h2, h3, prog0(x0), prog1(x0), prog2(x0), prog3(x0), f, x2, z2, Nil{}, done), +syn: Sy.Sync(now, z), +hs: Settled(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, gg, rest, G.After{Tk.state_of(x2, done, lv, now, True{}), Tk.sold_of(x2)}), then: @+tk:B.Tick -> @+x2:Fs.St -> @+z2:Fs.Gh -> @+l:Nat -> @+clock:Nat -> @+f:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+z:Nat -> @+h0:Nat -> @+h1:Nat -> @+h2:Nat -> @+h3:Nat -> @+o0:U32 -> @+o1:U32 -> @+o2:U32 -> @+o3:U32 -> @+low:T.Le(gg, pd) -> @+good:Fs.Good(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, x2, z2, Nil{}, done) -> @+syn:Sy.Sync(clock, z) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, l, clock, True{})), R.Rate{n, pd}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, l, clock, True{})), work_of(z2, h0, h1, h2, h3)))) -> Bound(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, rest, base, Fs.sum4(h0, h1, h2, h3), Tk.state_of(x0, done0, l0, clock0, warm0), G.After{Tk.state_of(x2, done, lv, now, True{}), Tk.sold_of(x2)}):
  sells_on(k, x, base, Any.ticks(rest), GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, lv, now, True{})), GL.between(Tk.state_of(x0, done0, l0, clock0, warm0), GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, G.After{Tk.state_of(x2, done, lv, now, True{}), Tk.sold_of(x2)})), 15n), work_of(z2, h0, h1, h2, h3), Fs.sum4(h0, h1, h2, h3), work_low(x2, z2, sp, s2, c0, c1, c2, c3, ra, rb, k, tk, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg))), Nat.add(base, x), was, z, h0, h1, h2, h3, x0, done0, l0, clock0, warm0, f, done, lv, now, good),
    then(tk, x2, z2, lv, now, f, done, Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg), Nat.add(base, x), was, z, h0, h1, h2, h3, prog0(x0), prog1(x0), prog2(x0), prog3(x0), M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg), pd), Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, lv, now, True{})), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg)), (%level_is(x2, done, lv, now, True{}) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, _), R.Rate{n, pd}, b, gg), pd) && Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, lv, now, True{})), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, _), R.Rate{n, pd}, b, gg))); hs)),
      (%Sy.kept_owed(Nat.is_le(5n, lv), c, n, pd, b, gg) : Fs.Good(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, _, lv, Nat.add(base, x), was, z, h0, h1, h2, h3, prog0(x0), prog1(x0), prog2(x0), prog3(x0), f, x2, z2, Nil{}, done)
        good), syn, M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg), pd), Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, lv, now, True{})), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, pd}, b, gg)), (%level_is(x2, done, lv, now, True{}) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, _), R.Rate{n, pd}, b, gg), pd) && Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, lv, now, True{})), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, _), R.Rate{n, pd}, b, gg))); hs))))

def evening(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +now: Nat, +x0: Fs.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +re: G.After,
  ev: Tk.Evening(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg)), Nat.add(base, x), was, z, h0, h1, h2, h3, prog0(x0), prog1(x0), prog2(x0), prog3(x0), now, re), +syn: Sy.Sync(now, z), +hs: Settled(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, gg, rest, re), then: @+tk:B.Tick -> @+x2:Fs.St -> @+z2:Fs.Gh -> @+l:Nat -> @+clock:Nat -> @+f:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+z:Nat -> @+h0:Nat -> @+h1:Nat -> @+h2:Nat -> @+h3:Nat -> @+o0:U32 -> @+o1:U32 -> @+o2:U32 -> @+o3:U32 -> @+low:T.Le(gg, pd) -> @+good:Fs.Good(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, x2, z2, Nil{}, done) -> @+syn:Sy.Sync(clock, z) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, l, clock, True{})), R.Rate{n, pd}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, l, clock, True{})), work_of(z2, h0, h1, h2, h3)))) -> Bound(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, rest, base, Fs.sum4(h0, h1, h2, h3), Tk.state_of(x0, done0, l0, clock0, warm0), re):
  (+lv, q1) = ev
  (+x2, q2) = q1
  (+z2, q3) = q2
  (+f, q4) = q3
  (+done, q5) = q4
  (+its, good) = q5
  %Equal.sym(G.After, re, G.After{Tk.state_of(x2, done, lv, now, True{}), Tk.sold_of(x2)}, its) : Bound(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, rest, base, Fs.sum4(h0, h1, h2, h3), Tk.state_of(x0, done0, l0, clock0, warm0), _)
  night(x2, z2, sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, tk, b, gg, rest, base, was, z, h0, h1, h2, h3, lv, f, done, now, x0, done0, l0, clock0, warm0, good, syn, (%its : Settled(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, gg, rest, _); hs), then)

def dusk(+sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +now: Nat, +x0: Fs.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +re: G.After,
  +fits: Sy.Fits(k, c, n, pd, x), ev: Tk.Dusk(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg)), Nat.add(base, x), was, z, h0, h1, h2, h3, prog0(x0), prog1(x0), prog2(x0), prog3(x0), now, re), +syn: Sy.Sync(now, z), +hs: Settled(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, gg, rest, re), then: @+tk:B.Tick -> @+x2:Fs.St -> @+z2:Fs.Gh -> @+l:Nat -> @+clock:Nat -> @+f:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+z:Nat -> @+h0:Nat -> @+h1:Nat -> @+h2:Nat -> @+h3:Nat -> @+o0:U32 -> @+o1:U32 -> @+o2:U32 -> @+o3:U32 -> @+low:T.Le(gg, pd) -> @+good:Fs.Good(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, x2, z2, Nil{}, done) -> @+syn:Sy.Sync(clock, z) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, l, clock, True{})), R.Rate{n, pd}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, l, clock, True{})), work_of(z2, h0, h1, h2, h3)))) -> Bound(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, rest, base, Fs.sum4(h0, h1, h2, h3), Tk.state_of(x0, done0, l0, clock0, warm0), re):
  evening(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, tk, b, gg, rest, base, was, z, h0, h1, h2, h3, now, x0, done0, l0, clock0, warm0, re, {ev(Sy.low_of(re, k, c, n, pd, x, b, gg, fits, (%Sy.seen_is(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re) : T.Le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(_), 0n)), R.Rate{n, pd}, b, gg), pd)
    M.left(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re))), 0n)), R.Rate{n, pd}, b, gg), pd), Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re))), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re))), 0n)), R.Rate{n, pd}, b, gg)), hs)))) : Tk.Evening(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg)), Nat.add(base, x), was, z, h0, h1, h2, h3, prog0(x0), prog1(x0), prog2(x0), prog3(x0), now, re)}, syn, hs, then)

# The same from the state and the books before the tick.
def later(s0: Fs.St, z0: Fs.Gh, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk0: B.Tick, +b: Bool, +clock: Nat, +warm: Bool, +g: Nat, +l: Nat, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +done: +List<Nat>, +re: G.After,
  +fits: Sy.Fits(k, c, n, pd, x), ev: Tk.Next(s0, z0, b, clock, warm, 15n, M.Float{}, sp, s2, c0, c1, c2, c3, tk0, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, b, gg)), x, re), +syn: Sy.Sync(B.later(clock), Pa.ahead(z)), hs: Settled(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, gg, rest, re), then: @+tk:B.Tick -> @+x2:Fs.St -> @+z2:Fs.Gh -> @+l:Nat -> @+clock:Nat -> @+f:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+z:Nat -> @+h0:Nat -> @+h1:Nat -> @+h2:Nat -> @+h3:Nat -> @+o0:U32 -> @+o1:U32 -> @+o2:U32 -> @+o3:U32 -> @+low:T.Le(gg, pd) -> @+good:Fs.Good(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, x2, z2, Nil{}, done) -> @+syn:Sy.Sync(clock, z) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, l, clock, True{})), R.Rate{n, pd}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(x2, done, l, clock, True{})), work_of(z2, h0, h1, h2, h3)))) -> Bound(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, b, rest, base, work_of(z0, h0, h1, h2, h3), Tk.state_of(s0, done, l, clock, warm), re):
  match s0 z0:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x9, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold} Fs.Gh{Fs.Run{+w0, +v0, +y0, +q0}, Fs.Run{+w1, +v1, +y1, +q1}, Fs.Run{+w2, +v2, +y2, +q2}, Fs.Run{+w3, +v3, +y3, +q3}, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      dusk(sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, B.tick_of(B.later(clock), warm), b, gg, rest, base, Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3), B.later(clock), Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{x9, low, nap}, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, sold}, done, l, clock, warm, re, fits, ev, syn, hs, then)

# At the end all that was asked for is done, but for 400 ticks for each pulverizer.
def end_of(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +n: Nat, +e: Nat, +base: Nat, +got: Nat, +d: Nat, +u: Nat, +f: Nat, +zu: {u == 0n : Nat}, h: Bo.Books(k, g, l, a, w, d, n, e, u, f, base, got)) -> T.Le(base, Nat.add(Nat.mul(got, k), Nat.mul(40n, Nat.mul(10n, Nat.mul(4n, k))))):
  (s, +dn) = h
  S.many_end(k, 4n, g, l, a, w, d, n, e, f, base, got, dn, (%zu : S.Many(k, 4n, g, l, a, w, d, n, e, _, f); s))

def done_of(+tk: B.Tick, +ra: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a: Nat, +w: Nat, +u: Nat, +got: Nat, +d: Nat, +e: Nat, +u8: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +zu: {u == 0n : Nat}, h: Fs.Scrap(tk, ra, k, g, l, base, a, w, u, got, d, e, u8, F.Band{x, low, nap})) -> T.Le(base, Nat.add(Nat.mul(got, k), Nat.mul(40n, Nat.mul(10n, Nat.mul(4n, k))))):
  (ride, (lim, (dry, (cold, books)))) = h
  end_of(k, g, l, a, w, Li.count(x), e, base, got, d, u, Nat.add(u8, O.slept(nap)), zu, books)

def none_of(+u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, zs: M.Both({0n == u0 : Nat}, M.Both({0n == u1 : Nat}, M.Both({0n == u2 : Nat}, M.Both({0n == u3 : Nat}, M.Both({0n == u8 : Nat}, M.Both({0n == u9 : Nat}, {0n == u10 : Nat}))))))) -> {Fs.sum4(u0, u1, u2, u3) == 0n : Nat}:
  (z0, (z1, (z2, (z3, more)))) = zs
  Tk.none_four(u0, u1, u2, u3, z0, z1, z2, z3)

def stop_sums(+k: Nat, +base: Nat, +got: Nat, +h: T.Le(base, Nat.add(Nat.mul(got, k), Nat.mul(40n, Nat.mul(10n, Nat.mul(4n, k)))))) -> T.Le(Nat.add(base, 0n), Nat.add(Nat.mul(1n, Nat.mul(got, k)), Nat.mul(1600n, k))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Times{1n, T.V{1n}}, T.Times{1600n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{40n, T.Times{10n, T.Times{4n, T.V{2n}}}}}}], [base, Nat.mul(got, k), k], (h, Unit{}), {==})

def stop(s: Fs.St, zz: Fs.Gh, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, good: Fs.Good(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, s, zz, Nil{}, done)) -> Sells(k, x, base, 0n, Nat.add(0n, work_of(zz, h0, h1, h2, h3))):
  match s zz:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x9, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold} Fs.Gh{Fs.Run{+w0, +v0, +y0, +q0}, Fs.Run{+w1, +v1, +y1, +q1}, Fs.Run{+w2, +v2, +y2, +q2}, Fs.Run{+w3, +v3, +y3, +q3}, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      (+ord, (k0, (k1, (k2, (k3, (ss, (sn, (sc, su)))))))) = good
      stop_sums(k, base, Fs.sum4(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3)), done_of(tk, ra, k, g, l, base, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3)), d, e, u8, x9, low, nap, none_of(u0, u1, u2, u3, u8, u9, u10, On.all_done(f, done, u0, u1, u2, u3, u8, u9, u10, nap, n9, n10, ord)), sc))

# For all arrivals: whatever comes, as long as less than one scrap is owed.
def runs(w0: +List<Any.Haul>, +s: Fs.St, +zz: Fs.Gh, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +pd: Nat, +x: Nat, +tk: B.Tick, +l: Nat, +clock: Nat, +warm: Bool, +f: Nat, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +fits: Sy.Fits(k, c, n, pd, x), +low: T.Le(gg, pd),
  +good: Fs.Good(M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, s, zz, Nil{}, done), +cool: Tk.Cool(warm, Tk.d_of(zz)), +syn: Sy.Sync(clock, z), +hs: M.Yes(Any.settles(GL.seen(w0, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(s, done, l, clock, warm)), R.Rate{n, pd}, gg))) ->
    Sells(k, x, base, Any.ticks(w0), Nat.add(GL.gained(~(y9 => GL.work(y9)), w0, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, Tk.state_of(s, done, l, clock, warm)), work_of(zz, h0, h1, h2, h3))):
  match w0:
    case Nil{}:
      stop(s, zz, sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, tk, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, good)
    case Con{+h, +rest}:
      later(s, zz, sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, tk, Any.head_bool(Any.brings_of(h)), clock, warm, Nat.mul(c, gg), l, gg, rest, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, done, G.tick(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, Tk.state_of(s, done, l, clock, warm)), fits,
        Tk.tick_ok(zz, s, Any.head_bool(Any.brings_of(h)), clock, warm, 15n, M.Float{}, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, Nat.mul(c, gg), l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, Nat.mul(c, Any.owed(False{}, R.Rate{n, pd}, Any.head_bool(Any.brings_of(h)), gg)), x, f, done, fast, slow, ca, cb,
          T.first(Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z))), Sy.sync_on(clock, z, warm, syn)), T.first(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z)), T.second(Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z))), Sy.sync_on(clock, z, warm, syn))),
          Sy.fit_x(k, c, n, pd, x, fits), Sy.owing(Any.head_bool(Any.brings_of(h)), k, c, n, pd, x, gg, fits), cool, good),
        T.second(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z)), T.second(Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sy.Sync(B.later(clock), Pa.ahead(z))), Sy.sync_on(clock, z, warm, syn))),
        (%Equal.sym(Bool, Any.head_bool(Any.brings_of(h)), Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.tick(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, Tk.state_of(s, done, l, clock, warm))))), 0n)), R.Rate{n, pd}, _, gg), pd) && Any.settles(GL.seen(rest, 0n, G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.tick(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, Tk.state_of(s, done, l, clock, warm))))), R.Rate{n, pd}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.tick(G.Plant{F.parts(M.Float{}, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, Tk.state_of(s, done, l, clock, warm))))), 0n)), R.Rate{n, pd}, _, gg)))
          hs),
        +tk9 => +xx9 => +zz9 => +l9 => +clock9 => +f9 => +done9 => +gg9 => +base9 => +was9 => +z9 => +h09 => +h19 => +h29 => +h39 => +o09 => +o19 => +o29 => +o39 => +low9 => +good9 => +syn9 => +hs9 => runs(rest, xx9, zz9, sp, s2, c0, c1, c2, c3, ra, rb, k, rt, c, n, pd, x, tk9, l9, clock9, True{}, f9, done9, gg9, base9, was9, z9, h09, h19, h29, h39, o09, o19, o29, o39, fast, slow, ca, cb, fits, low9, good9, Unit{}, syn9, hs9))
