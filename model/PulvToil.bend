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
import ./PulvTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# The ticks of full work over all ticks of the print of PulvOne, under Float timing.
# Written by explore/pulver/proof/pre.py from toil.src.


# ---- One tick after another ----

def Settled(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re))), 0n)), R.Rate{n, p1}, b, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re))), 0n)), R.Rate{n, p1}, b, gg)))

# The pulverizer's work keeps up with what is asked for, but for 80 ticks.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +q: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(1n, Nat.mul(q, k)), Nat.mul(80n, k)))

# What this tick adds. s0: the state before it, re: what comes of it.
def Got(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +s0: G.State, +re: G.After) -> Nat:
  GL.between(s0, GL.live_state(G.after(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re)), 15n)

def Bound(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +s0: G.State, +re: G.After) -> Data:
  Sells(k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(Got(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, s0, re), GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], 15n}, re)))), q))

def sums(+s2: Nat, +g: Nat, +q: Nat, +mine: Nat, +low: T.Le(mine, s2)) -> T.Le(Nat.add(g, Nat.add(mine, q)), Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{3n}}], [g, mine, q, s2], (low, Unit{}), {==})

def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +got: Nat, +mine: Nat, +q: Nat, +low: T.Le(mine, got), h: Sells(k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(mine, q)))) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(got, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{1n, T.V{3n}}, T.Times{80n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{1n, T.V{5n}}, T.Times{80n, T.V{4n}}}}, T.Claim{T.Times{1n, T.V{5n}}, T.Times{1n, T.V{3n}}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(got, g), q), k), k, Nat.mul(Nat.add(g, Nat.add(mine, q)), k)], (h, (A.mul_le_mul_l(1n, Nat.mul(Nat.add(g, Nat.add(mine, q)), k), Nat.mul(Nat.add(Nat.add(got, g), q), k), A.mul_le_mul_r(Nat.add(g, Nat.add(mine, q)), Nat.add(Nat.add(got, g), q), k, sums(got, g, q, mine, low))), Unit{})), {==})

def prog(x: P.St) -> U32:
  match x:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold}:
      p

# With power, or with little behind.
def Cool(warm: Bool, +k: Nat, z: P.Gh) -> Data:
  match z:
    case P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      Tk.Brisk(warm, k, d)

def zy_of(z: P.Gh) -> Nat:
  match z:
    case P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      y

# Only the pulverizer is a maker.
def turns_are(+a: Nat, +p: U32, +turn: Nat, r: P.Ride, +low1: U32, +n1: Nat, u: P.Out, +low2: U32, +n2: Nat, +n3: Nat) -> {GL.turns(P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3)) == [GL.Turn{P.oven(), p}] : +List<GL.Turn>}:
  match r u:
    case P.R0{} P.O0{}:
      {==}
    case P.R0{} P.O1{q1}:
      {==}
    case P.R1{x1} P.O0{}:
      {==}
    case P.R1{x1} P.O1{q1}:
      {==}
    case P.R2{x1, x2} P.O0{}:
      {==}
    case P.R2{x1, x2} P.O1{q1}:
      {==}
    case P.R3{x1, x2, x3} P.O0{}:
      {==}
    case P.R3{x1, x2, x3} P.O1{q1}:
      {==}

def same_u32(+x: U32) -> {U32.is_eq(x, x) == True{} : Bool}:
  M.u32_same(x)

# A tick that counts here is a full step for the law.
def pace_low(y: Nat, +p0: U32, +p: U32, h: P.Pace(M.Float{}, 0n, y, p0, p)) -> T.Le(y, Nat.add(M.ones(U32.is_eq(p, GL.paced(13421773, 536870912, p0))), 0n)):
  match y:
    case 0n:
      A.zero_le(Nat.add(M.ones(U32.is_eq(p, GL.paced(13421773, 536870912, p0))), 0n))
    case 1n:
      %Equal.sym(U32, p, P.turned(M.Float{}, p0), h) : T.Le(1n, Nat.add(M.ones(U32.is_eq(_, GL.paced(13421773, 536870912, p0))), 0n))
      %Equal.sym(Bool, U32.is_eq(P.turned(M.Float{}, p0), P.turned(M.Float{}, p0)), True{}, same_u32(P.turned(M.Float{}, p0))) : T.Le(1n, Nat.add(M.ones(_), 0n))
      {==}
    case 2n+x:
      Empty.absurd(T.Le(2n+x, Nat.add(M.ones(U32.is_eq(p, GL.paced(13421773, 536870912, p0))), 0n)), A.false_true(h))

def work_low(x0: P.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +done: +List<Nat>, +lv: Nat, +now: Nat, +y: Nat, +f0: Nat, +z0: {0n == f0 : Nat}, h: P.Pace(M.Float{}, f0, y, prog(x0), p)) ->
    T.Le(y, GL.between(An.state(x0, done0, l0, clock0, warm0), Tk.state_of(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now), 15n)):
  match x0:
    case P.St{+a0, +q, +t0, +r0, +w0, +m0, +u0, +w2, +m2, +m3, +sold0}:
      %Equal.sym(+List<GL.Turn>, GL.turns(P.cells(a0, q, t0, r0, w0, m0, u0, w2, m2, m3)), [GL.Turn{P.oven(), q}], turns_are(a0, q, t0, r0, w0, m0, u0, w2, m2, m3)) :
        T.Le(y, GL.worked(_, GL.turns(P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3)), 15n))
      %Equal.sym(+List<GL.Turn>, GL.turns(P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3)), [GL.Turn{P.oven(), p}], turns_are(a, p, turn, r, low1, n1, u, low2, n2, n3)) :
        T.Le(y, GL.worked([GL.Turn{P.oven(), q}], _, 15n))
      pace_low(y, q, p, (%Equal.sym(Nat, 0n, f0, z0) : P.Pace(M.Float{}, _, y, q, p); h))

def pace_of(+tk: B.Tick, +o1: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +done: +List<Nat>, good: P.Good(M.Float{}, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, Nil{}, done)) -> M.Both({0n == f0 : Nat}, P.Pace(M.Float{}, f0, y, p0, p)):
  (five, (made, ((pace, chill), rest))) = good
  (T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}), Tk.none_three(done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five)), pace)



def morning(x2: P.St, z2: P.Gh, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +had: Nat, +lv: Nat, +done: +List<Nat>, +now: Nat, +x0: P.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool,
  +good: P.Good(M.Float{}, tk, o1, v, k, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg))), lv, Nat.add(base, x), was, prog(x0), had, x2, z2, Nil{}, done),
  +hs: Settled(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, gg, rest, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}), then: @+tk:B.Tick -> @+x2:P.St -> @+z2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+p0:U32 -> @+had:Nat -> @+low:T.Le(gg, p1) -> @+good:P.Good(M.Float{}, tk, o1, v, k, Nat.mul(c, gg), l, base, was, p0, had, x2, z2, Nil{}, done) -> @+cool:Cool(True{}, k, z2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, An.state(x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, An.state(x2, done, l, clock, True{})), Nat.add(zy_of(z2), had)))) -> Bound(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, rest, base, had, An.state(x0, done0, l0, clock0, warm0), G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}):
  match x2 z2:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      sells_on(k, x, base, Any.ticks(rest), GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, An.state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), Got(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, An.state(x0, done0, l0, clock0, warm0), G.After{Tk.state_of(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now), sold}), y, had,
        work_low(x0, done0, l0, clock0, warm0, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, done, lv, now, y, f0, T.first({0n == f0 : Nat}, P.Pace(M.Float{}, f0, y, prog(x0), p), pace_of(tk, o1, v, k, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg))), lv, Nat.add(base, x), was, prog(x0), had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, done, good)),
          T.second({0n == f0 : Nat}, P.Pace(M.Float{}, f0, y, prog(x0), p), pace_of(tk, o1, v, k, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg))), lv, Nat.add(base, x), was, prog(x0), had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, done, good))),
        then(tk, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, lv, now, done, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), Nat.add(base, x), was, prog(x0), had,
          M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, An.state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs),
          (%An.kept_owed(Nat.is_le(5n, lv), c, n, p1, b, gg) : P.Good(M.Float{}, tk, o1, v, k, _, lv, Nat.add(base, x), was, prog(x0), had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, Nil{}, done)
            good), Unit{},
          M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, An.state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs)))

def evening(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +had: Nat, +now: Nat, +x0: P.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +re: G.After,
  ev: Tk.Evening(M.Float{}, tk, s, s2, o1, gp, v, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg)), Nat.add(base, x), was, prog(x0), had, now, re), hs: Settled(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, gg, rest, re), then: @+tk:B.Tick -> @+x2:P.St -> @+z2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+p0:U32 -> @+had:Nat -> @+low:T.Le(gg, p1) -> @+good:P.Good(M.Float{}, tk, o1, v, k, Nat.mul(c, gg), l, base, was, p0, had, x2, z2, Nil{}, done) -> @+cool:Cool(True{}, k, z2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, An.state(x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, An.state(x2, done, l, clock, True{})), Nat.add(zy_of(z2), had)))) -> Bound(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, rest, base, had, An.state(x0, done0, l0, clock0, warm0), re):
  (+lv, q1) = ev
  (+x2, q2) = q1
  (+z2, q3) = q2
  (+done, q4) = q3
  (+its, good) = q4
  %Equal.sym(G.After, re, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}, its) : Bound(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, rest, base, had, An.state(x0, done0, l0, clock0, warm0), _)
  morning(x2, z2, s, s2, o1, gp, v, k, rt, c, n, p1, x, tk, b, gg, rest, base, was, had, lv, done, now, x0, done0, l0, clock0, warm0, good, (%its : Settled(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, gg, rest, _); hs), then)

def idle_cap(a: Nat, +f0: Nat, +k: Nat, +d: Nat, +z: {0n == f0 : Nat}, h: S.Cap(a, f0, k, d)) -> S.Cap(a, 0n, k, d):
  %Equal.sym(Nat, 0n, f0, z) : S.Cap(a, _, k, d)
  h

def stop(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +tk: B.Tick, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +done: +List<Nat>, good: P.Good(M.Float{}, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, Nil{}, done)) -> Sells(k, x, base, 0n, Nat.add(0n, Nat.add(y, had))):
  (five_, (((one, ((line, cap), due)), ((dn, tal), wound)), rest)) = good
  +five = {five_ : U.Five(Nil{}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Times{1n, T.V{1n}}, T.Times{80n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{80n, T.V{2n}}}}], [base, Nat.mul(Nat.add(y, had), k), k], (S.done_end(a, k, base, Nat.add(y, had), d, idle_cap(a, f0, k, d, T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}), Tk.none_three(done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five)), cap), dn), Unit{}), {==})

# For all arrivals: whatever comes, as long as less than one scrap is owed.
def runs(w0: +List<Any.Haul>, x2: P.St, z2: P.Gh, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +tk: B.Tick, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +gear: P.Gear(s, o1, gp, v), +gear2: P.Gear(s2, o1, gp, v), +fits: An.Fits(k, c, n, p1, x), +low: T.Le(gg, p1),
  +good: P.Good(M.Float{}, tk, o1, v, k, Nat.mul(c, gg), l, base, was, p0, had, x2, z2, Nil{}, done), +cool: Cool(warm, k, z2), +hs: M.Yes(Any.settles(GL.seen(w0, 0n, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, An.state(x2, done, l, clock, warm)), R.Rate{n, p1}, gg))) ->
    Sells(k, x, base, Any.ticks(w0), Nat.add(GL.gained(~(y9 => GL.work(y9)), w0, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, An.state(x2, done, l, clock, warm)), Nat.add(zy_of(z2), had))):
  match w0 x2 z2:
    case Nil{} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      stop(s, s2, o1, gp, v, k, rt, c, n, p1, x, tk, Nat.mul(c, gg), l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, done, good)
    case Con{+h, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      evening(s, s2, o1, gp, v, k, rt, c, n, p1, x, B.tick_of(B.later(clock), warm), Any.head_bool(Any.brings_of(h)), gg, rest, base, Nat.add(sold, was), Nat.add(y, had), B.later(clock), P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, l, clock, warm, G.tick(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}),
        Tk.tick_ok(Any.head_bool(Any.brings_of(h)), clock, tk, warm, 15n, M.Float{}, s, s2, o1, gp, v, k, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, Any.head_bool(Any.brings_of(h)), gg)), x, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, done, gear, gear2,
          An.fit_x(k, c, n, p1, x, fits), An.owed_most(k, c, n, p1, x, gg, fits, low), An.owing(Any.head_bool(Any.brings_of(h)), k, c, n, p1, x, gg, fits), cool, good),
        (%Equal.sym(Bool, Any.head_bool(Any.brings_of(h)), Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.tick(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.tick(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.tick(G.Plant{P.parts(M.Float{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg)))
          hs),
        +tk3 => +x3 => +z3 => +l3 => +clock3 => +done3 => +gg3 => +base3 => +was3 => +q3 => +had3 => +low3 => +good3 => +cool3 => +hs3 => runs(rest, x3, z3, s, s2, o1, gp, v, k, rt, c, n, p1, x, tk3, l3, clock3, True{}, done3, gg3, base3, was3, q3, had3, gear, gear2, fits, low3, good3, cool3, hs3))
