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

# The sand sold over all ticks of the print of PulvOne, under Nominal timing.
# Written by explore/pulver/proof/pre.py from sold.src, after PressAny of claude/bend2-graphite.


# ---- One tick after another ----

def Settled(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re))), 0n)), R.Rate{n, p1}, b, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, GL.live_state(G.after(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re))), 0n)), R.Rate{n, p1}, b, gg)))

# What is sold keeps up with what is asked for, but for 160 ticks of work.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +q: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(40n, Nat.mul(q, k)), Nat.mul(160n, k)))

# What this tick adds. s0: the state before it, re: what comes of it.
def Got(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +s0: G.State, +re: G.After) -> Nat:
  G.report_of(re)

def Bound(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +s0: G.State, +re: G.After) -> Data:
  Sells(k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(Got(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, s0, re), GL.gained(~G.report, rest, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, GL.live_state(G.after(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], 0n}, re)))), q))

def sums(+s2: Nat, +g: Nat, +q: Nat, +mine: Nat, +low: T.Le(mine, s2)) -> T.Le(Nat.add(g, Nat.add(mine, q)), Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{3n}}], [g, mine, q, s2], (low, Unit{}), {==})

def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +got: Nat, +mine: Nat, +q: Nat, +low: T.Le(mine, got), h: Sells(k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(mine, q)))) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(got, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{40n, T.V{3n}}, T.Times{160n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{40n, T.V{5n}}, T.Times{160n, T.V{4n}}}}, T.Claim{T.Times{40n, T.V{5n}}, T.Times{40n, T.V{3n}}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(got, g), q), k), k, Nat.mul(Nat.add(g, Nat.add(mine, q)), k)], (h, (A.mul_le_mul_l(40n, Nat.mul(Nat.add(g, Nat.add(mine, q)), k), Nat.mul(Nat.add(Nat.add(got, g), q), k), A.mul_le_mul_r(Nat.add(g, Nat.add(mine, q)), Nat.add(Nat.add(got, g), q), k, sums(got, g, q, mine, low))), Unit{})), {==})

def prog(x: P.St) -> U32:
  match x:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold}:
      p

# With power, or with little behind.
def Cool(warm: Bool, +k: Nat, z: P.Gh) -> Data:
  match z:
    case P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      Tk.Brisk(warm, k, d)



def morning(x2: P.St, z2: P.Gh, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +had: Nat, +lv: Nat, +done: +List<Nat>, +now: Nat, +x0: P.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool,
  +good: P.Good(M.Nominal{}, tk, o1, v, k, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg))), lv, Nat.add(base, x), was, prog(x0), had, x2, z2, Nil{}, done),
  +hs: Settled(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, gg, rest, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}), then: @+tk:B.Tick -> @+x2:P.St -> @+z2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+p0:U32 -> @+had:Nat -> @+low:T.Le(gg, p1) -> @+good:P.Good(M.Nominal{}, tk, o1, v, k, Nat.mul(c, gg), l, base, was, p0, had, x2, z2, Nil{}, done) -> @+cool:Cool(True{}, k, z2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, An.state(x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, An.state(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)))) -> Bound(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, rest, base, was, An.state(x0, done0, l0, clock0, warm0), G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}):
  match x2 z2:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      sells_on(k, x, base, Any.ticks(rest), GL.gained(~G.report, rest, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, An.state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), Got(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, An.state(x0, done0, l0, clock0, warm0), G.After{Tk.state_of(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now), sold}), sold, was,
        A.le_refl(sold),
        then(tk, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, lv, now, done, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), Nat.add(base, x), was, prog(x0), had,
          M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, An.state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs),
          (%An.kept_owed(Nat.is_le(5n, lv), c, n, p1, b, gg) : P.Good(M.Nominal{}, tk, o1, v, k, _, lv, Nat.add(base, x), was, prog(x0), had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, Nil{}, done)
            good), Unit{},
          M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, An.state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs)))

def evening(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +had: Nat, +now: Nat, +x0: P.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +re: G.After,
  ev: Tk.Evening(M.Nominal{}, tk, s, s2, o1, gp, v, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg)), Nat.add(base, x), was, prog(x0), had, now, re), hs: Settled(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, gg, rest, re), then: @+tk:B.Tick -> @+x2:P.St -> @+z2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+p0:U32 -> @+had:Nat -> @+low:T.Le(gg, p1) -> @+good:P.Good(M.Nominal{}, tk, o1, v, k, Nat.mul(c, gg), l, base, was, p0, had, x2, z2, Nil{}, done) -> @+cool:Cool(True{}, k, z2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, An.state(x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, An.state(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)))) -> Bound(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, rest, base, was, An.state(x0, done0, l0, clock0, warm0), re):
  (+lv, q1) = ev
  (+x2, q2) = q1
  (+z2, q3) = q2
  (+done, q4) = q3
  (+its, good) = q4
  %Equal.sym(G.After, re, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}, its) : Bound(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, rest, base, was, An.state(x0, done0, l0, clock0, warm0), _)
  morning(x2, z2, s, s2, o1, gp, v, k, rt, c, n, p1, x, tk, b, gg, rest, base, was, had, lv, done, now, x0, done0, l0, clock0, warm0, good, (%its : Settled(s, s2, o1, gp, v, k, rt, c, n, p1, x, b, gg, rest, _); hs), then)

def idle_cap(a: Nat, +f0: Nat, +k: Nat, +d: Nat, +z: {0n == f0 : Nat}, h: S.Cap(a, f0, k, d)) -> S.Cap(a, 0n, k, d):
  %Equal.sym(Nat, 0n, f0, z) : S.Cap(a, _, k, d)
  h

def one_out(u: P.Out) -> T.Le(P.out(u), 1n):
  match u:
    case P.O0{}:
      {==}
    case P.O1{x}:
      {==}

# 40 ticks of work for each sand, and at most 40 more in the craft at hand.
def tally_k(+m: Nat, +left: Nat, +z: Nat, +k: Nat, +h: T.Le(Nat.add(m, left), Nat.add(40n, Nat.mul(40n, z)))) -> T.Le(Nat.mul(m, k), Nat.add(Nat.mul(40n, k), Nat.mul(40n, Nat.mul(z, k)))):
  +e = {Equal.trans(Nat, Nat.mul(Nat.add(40n, Nat.mul(40n, z)), k), Nat.add(Nat.mul(40n, k), Nat.mul(Nat.mul(40n, z), k)), Nat.add(Nat.mul(40n, k), Nat.mul(40n, Nat.mul(z, k))), A.add_mul(40n, Nat.mul(40n, z), k),
    Equal.cong(Nat, Nat, q => Nat.add(Nat.mul(40n, k), q), Nat.mul(Nat.mul(40n, z), k), Nat.mul(40n, Nat.mul(z, k)), A.mul_assoc(40n, z, k))) : {Nat.mul(Nat.add(40n, Nat.mul(40n, z)), k) == Nat.add(Nat.mul(40n, k), Nat.mul(40n, Nat.mul(z, k))) : Nat}}
  %e : T.Le(Nat.mul(m, k), _)
  A.mul_le_mul_r(m, Nat.add(40n, Nat.mul(40n, z)), k, T.lin(T.Claim{T.V{0n}, T.Plus{T.K{40n}, T.Times{40n, T.V{1n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.K{40n}, T.Times{40n, T.V{1n}}}}], [m, z, left], (h, Unit{}), {==}))

def stop(+s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +tk: B.Tick, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +done: +List<Nat>, good: P.Good(M.Nominal{}, tk, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, Nil{}, done)) -> Sells(k, x, base, 0n, Nat.add(0n, Nat.add(sold, was))):
  (five_, (((one, ((line, cap), due)), ((dn, tal), wound)), rest)) = good
  +five = {five_ : U.Five(Nil{}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Times{40n, T.V{1n}}, T.Times{160n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Times{80n, T.V{2n}}}}, T.Claim{T.V{3n}, T.Plus{T.Times{40n, T.V{2n}}, T.Times{40n, T.V{4n}}}}, T.Claim{T.Times{40n, T.V{4n}}, T.Times{40n, T.Plus{T.V{5n}, T.V{1n}}}}, T.Claim{T.Times{40n, T.V{5n}}, T.Times{40n, T.Times{1n, T.V{2n}}}}], [base, Nat.mul(Nat.add(sold, was), k), k, Nat.mul(Nat.add(y, had), k), Nat.mul(Nat.add(P.out(u), Nat.add(sold, was)), k), Nat.mul(P.out(u), k)], (S.done_end(a, k, base, Nat.add(y, had), d, idle_cap(a, f0, k, d, T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}), Tk.none_three(done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five)), cap), dn), (tally_k(Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)), k, tal), (A.mul_le_mul_l(40n, Nat.mul(Nat.add(P.out(u), Nat.add(sold, was)), k), Nat.add(Nat.mul(P.out(u), k), Nat.mul(Nat.add(sold, was), k)), A.le_of_eq(Nat.mul(Nat.add(P.out(u), Nat.add(sold, was)), k), Nat.add(Nat.mul(P.out(u), k), Nat.mul(Nat.add(sold, was), k)), A.add_mul(P.out(u), Nat.add(sold, was), k))), (A.mul_le_mul_l(40n, Nat.mul(P.out(u), k), Nat.mul(1n, k), A.mul_le_mul_r(P.out(u), 1n, k, one_out(u))), Unit{})))), {==})

# For all arrivals: whatever comes, as long as less than one scrap is owed.
def runs(w0: +List<Any.Haul>, x2: P.St, z2: P.Gh, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +tk: B.Tick, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +gear: P.Gear(s, o1, gp, v), +gear2: P.Gear(s2, o1, gp, v), +fits: An.Fits(k, c, n, p1, x), +low: T.Le(gg, p1),
  +good: P.Good(M.Nominal{}, tk, o1, v, k, Nat.mul(c, gg), l, base, was, p0, had, x2, z2, Nil{}, done), +cool: Cool(warm, k, z2), +hs: M.Yes(Any.settles(GL.seen(w0, 0n, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, An.state(x2, done, l, clock, warm)), R.Rate{n, p1}, gg))) ->
    Sells(k, x, base, Any.ticks(w0), Nat.add(GL.gained(~G.report, w0, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, An.state(x2, done, l, clock, warm)), Nat.add(Tk.sold_of(x2), was))):
  match w0 x2 z2:
    case Nil{} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      stop(s, s2, o1, gp, v, k, rt, c, n, p1, x, tk, Nat.mul(c, gg), l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, done, good)
    case Con{+h, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      evening(s, s2, o1, gp, v, k, rt, c, n, p1, x, B.tick_of(B.later(clock), warm), Any.head_bool(Any.brings_of(h)), gg, rest, base, Nat.add(sold, was), Nat.add(y, had), B.later(clock), P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, l, clock, warm, G.tick(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}),
        Tk.tick_ok(Any.head_bool(Any.brings_of(h)), clock, tk, warm, 0n, M.Nominal{}, s, s2, o1, gp, v, k, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, Any.head_bool(Any.brings_of(h)), gg)), x, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, done, gear, gear2,
          An.fit_x(k, c, n, p1, x, fits), An.owed_most(k, c, n, p1, x, gg, fits, low), An.owing(Any.head_bool(Any.brings_of(h)), k, c, n, p1, x, gg, fits), cool, good),
        (%Equal.sym(Bool, Any.head_bool(Any.brings_of(h)), Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.tick(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, rt}], 0n}, GL.live_state(G.after(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.tick(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.tick(G.Plant{P.parts(M.Nominal{}, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 0n}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg)))
          hs),
        +tk3 => +x3 => +z3 => +l3 => +clock3 => +done3 => +gg3 => +base3 => +was3 => +q3 => +had3 => +low3 => +good3 => +cool3 => +hs3 => runs(rest, x3, z3, s, s2, o1, gp, v, k, rt, c, n, p1, x, tk3, l3, clock3, True{}, done3, gg3, base3, was3, q3, had3, gear, gear2, fits, low3, good3, cool3, hs3))
