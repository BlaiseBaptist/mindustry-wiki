import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidAny.bend as An
import ./FluidClock.bend as C
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidDuoDay.bend as Dd
import ./FluidDuoDusk.bend as Dk
import ./FluidOne.bend as P
import ./FluidSums.bend as F
import ./FluidTick.bend as Tk
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# All ticks of the two makers of FluidDuo, for any arrivals that keep the guarantee.
# Written by explore/fluids/proof/pre.py from duoany.src.

def plant(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate) -> G.Plant:
  G.Plant{Du.parts(z, ws, vs), [G.Feed{Some{4n}, Game.South{}, 5n, 0n, rt}], P.name(z)}

# ---- What the law counts ----

def turns_are(+z: C.Brew, +a: Nat, +b: Nat, +p: U32, +q: U32, r: P.Ride, +low: U32, +n4: Nat, +n5: Nat) -> {GL.turns(Du.cells(z, a, b, p, q, P.belt1(r, low, n4), n5)) == [GL.Turn{P.maker(z), p}, GL.Turn{P.maker(z), q}] : +List<GL.Turn>}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{x}:
      {==}
    case P.R2{x, y}:
      {==}
    case P.R3{x, y, m}:
      {==}

def two_tally(z: C.Brew, +p: U32, +q: U32, +p2: U32, +q2: U32, +e: {C.by_tick(z) == False{} : Bool}) -> {An.tally_turns(C.by_tick(z), [GL.Turn{P.maker(z), p}, GL.Turn{P.maker(z), q}], [GL.Turn{P.maker(z), p2}, GL.Turn{P.maker(z), q2}], P.name(z)) == Nat.add(P.seen(z, p, p2), P.seen(z, q, q2)) : Nat}:
  match z:
    case C.Slag{}:
      Equal.cong(Nat, Nat, y => Nat.add(M.ones(U32.is_lt(p2, p)), y), Nat.add(M.ones(U32.is_lt(q2, q)), 0n), M.ones(U32.is_lt(q2, q)), A.add_zero(M.ones(U32.is_lt(q2, q))))
    case C.Oil{}:
      Equal.cong(Nat, Nat, y => Nat.add(M.ones(U32.is_lt(p2, p)), y), Nat.add(M.ones(U32.is_lt(q2, q)), 0n), M.ones(U32.is_lt(q2, q)), A.add_zero(M.ones(U32.is_lt(q2, q))))
    case C.Cryo{}:
      Empty.absurd({An.tally_turns(C.by_tick(C.Cryo{}), [GL.Turn{P.maker(C.Cryo{}), p}, GL.Turn{P.maker(C.Cryo{}), q}], [GL.Turn{P.maker(C.Cryo{}), p2}, GL.Turn{P.maker(C.Cryo{}), q2}], P.name(C.Cryo{})) == Nat.add(P.seen(C.Cryo{}, p, p2), P.seen(C.Cryo{}, q, q2)) : Nat}, A.true_false(e))

def tally_is(+z: C.Brew, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +l: Nat, +clock: Nat, +w: Bool, x: Dd.St, +lv: Nat, +now: Nat, +e: {C.by_tick(z) == False{} : Bool}) ->
    {An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), Dd.state(z, x, lv, now, True{}), P.name(z)) == Dk.seen(z, x, p, q) : Nat}:
  match x:
    case Dd.St{+a2, +b2, +p2, +q2, +r2, +low2, +n42, +n52, +tl2}:
      Equal.trans(Nat, An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), Dd.state(z, Dd.St{a2, b2, p2, q2, r2, low2, n42, n52, tl2}, lv, now, True{}), P.name(z)),
        An.tally_turns(C.by_tick(z), GL.turns(Du.cells(z, a, b, p, q, P.belt1(r, low, n4), n5)), GL.turns(Du.cells(z, a2, b2, p2, q2, P.belt1(r2, low2, n42), n52)), P.name(z)), Nat.add(P.seen(z, p, p2), P.seen(z, q, q2)),
        An.tally_of(C.by_tick(z), Du.cells(z, a, b, p, q, P.belt1(r, low, n4), n5), 0n <> 1n <> Du.list(tl), [l], clock, w, Du.cells(z, a2, b2, p2, q2, P.belt1(r2, low2, n42), n52), 0n <> 1n <> Du.list(tl2), [lv], now, True{}, P.name(z)),
        (%Equal.sym(+List<GL.Turn>, GL.turns(Du.cells(z, a, b, p, q, P.belt1(r, low, n4), n5)), [GL.Turn{P.maker(z), p}, GL.Turn{P.maker(z), q}], turns_are(z, a, b, p, q, r, low, n4, n5)) : {An.tally_turns(C.by_tick(z), _, GL.turns(Du.cells(z, a2, b2, p2, q2, P.belt1(r2, low2, n42), n52)), P.name(z)) == Nat.add(P.seen(z, p, p2), P.seen(z, q, q2)) : Nat}
          (%Equal.sym(+List<GL.Turn>, GL.turns(Du.cells(z, a2, b2, p2, q2, P.belt1(r2, low2, n42), n52)), [GL.Turn{P.maker(z), p2}, GL.Turn{P.maker(z), q2}], turns_are(z, a2, b2, p2, q2, r2, low2, n42, n52)) : {An.tally_turns(C.by_tick(z), [GL.Turn{P.maker(z), p}, GL.Turn{P.maker(z), q}], _, P.name(z)) == Nat.add(P.seen(z, p, p2), P.seen(z, q, q2)) : Nat}
            two_tally(z, p, q, p2, q2, e))))

# ---- One tick after another ----

# x is asked for in a tick: at most the work of two makers, and at most what the
# supply guarantees; c times one item is a craft's work.
def Fits(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat) -> Data:
  M.Both(M.Both(T.Le(x, Nat.mul(2n, k)), T.Le(k, Nat.mul(ct, k))), M.Both(T.Le(x, Nat.mul(c, n)), {Nat.mul(c, 1n+p1) == Nat.mul(ct, k) : Nat}))

# FluidAny's sums ask for x <= k only where they don't use it, so here they are again.
def owed_most(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, o: Fits(k, ct, c, n, p1, x), +low: T.Le(g, p1)) -> T.Le(Nat.mul(c, g), Nat.mul(1n, Nat.mul(ct, k))):
  (two, more) = o
  (hn, same) = more
  T.lin(T.Claim{T.V{0n}, T.Times{1n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [Nat.mul(c, g), Nat.mul(ct, k), Nat.mul(c, 1n+p1)], (A.mul_le_mul_l(c, g, 1n+p1, A.le_trans(g, p1, 1n+p1, low, A.le_succ(p1))), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(ct, k), same), Unit{})), {==})

# Only what it says of the items matters to FluidAny.owing: one unit is asked for there.
def owing(b: Bool, +k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +hn: T.Le(x, Nat.mul(c, n)), +same: {Nat.mul(c, 1n+p1) == Nat.mul(ct, k) : Nat}) -> T.Le(Nat.add(Nat.mul(c, g), x), Nat.add(Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g)), Nat.mul(M.ones(b), Nat.mul(ct, k)))):
  match b:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}, T.Claim{T.V{7n}, T.V{3n}}], [Nat.mul(c, g), x, Nat.mul(c, Nat.sub(Nat.add(n, g), 1n+p1)), Nat.mul(ct, k), Nat.mul(c, n), Nat.mul(c, Nat.add(n, g)), Nat.mul(c, Nat.add(Nat.sub(Nat.add(n, g), 1n+p1), 1n+p1)), Nat.mul(c, 1n+p1)], (hn, (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), (A.mul_le_mul_l(c, Nat.add(n, g), Nat.add(Nat.sub(Nat.add(n, g), 1n+p1), 1n+p1), An.sub_most(Nat.add(n, g), 1n+p1, A.le_or_gt(1n+p1, Nat.add(n, g)))), (A.le_of_eq(Nat.mul(c, Nat.add(Nat.sub(Nat.add(n, g), 1n+p1), 1n+p1)), Nat.add(Nat.mul(c, Nat.sub(Nat.add(n, g), 1n+p1)), Nat.mul(c, 1n+p1)), A.mul_add(c, Nat.sub(Nat.add(n, g), 1n+p1), 1n+p1)), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(ct, k), same), Unit{}))))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}], [Nat.mul(c, g), x, Nat.mul(c, Nat.add(n, g)), Nat.mul(c, n)], (hn, (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), Unit{})), {==})

def Sold(+z: C.Brew, +k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +n: Nat) -> Data:
  An.Sells(Nat.mul(C.span(z), k), Nat.add(Nat.mul(4n, Nat.mul(C.span(z), k)), Nat.mul(20n, Nat.mul(C.span(z), k))), x, base, ticks, n)

# The state after a tick that ended as re.
def then_state(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +o: Bool, re: G.After) -> G.State:
  GL.live_state(G.after(plant(z, ws, vs, R.Rate{M.ones(o), 0n}), re))

def full(s: G.State) -> Bool:
  Nat.is_le(5n, Any.nth_nat(GL.levels_of(s), 0n))

def Holds(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +o: Bool, +gg: Nat, +rest: +List<Any.Haul>, +s: G.State) -> Data:
  M.Yes(Nat.is_le(Any.owed(full(s), R.Rate{n, p1}, o, gg), p1) && Any.settles(GL.seen(rest, 0n, plant(z, ws, vs, rt), s), R.Rate{n, p1}, Any.owed(full(s), R.Rate{n, p1}, o, gg)))

# All later ticks, from any state that fits.
def morning(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +o: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +m: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +l: Nat, +clock: Nat, +w: Bool, +nt: {C.by_tick(z) == False{} : Bool}, +lv: Nat, +now: Nat, +x2: Dd.St, +y2: Dd.Gh, +re: G.After, +ere: {G.After{Dd.state(z, x2, lv, now, True{}), 0n} == re : G.After},
  +good: Dd.Good(z, o1, v, E, h, k, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, o, gg))), lv, Nat.add(base, x), True{}, x2, y2), +ct: T.Le(Dk.crafts(y2), Nat.add(Dk.seen(z, x2, p, q), m)),
  +hs: Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, then_state(z, ws, vs, o, re)), then: @+x2:Dd.St -> @+y2:Dd.Gh -> @+l:Nat -> @+clock:Nat -> @+gg:Nat -> @+base:Nat -> @+low:T.Le(gg, p1) -> @+fit:Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, True{}, x2, y2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sold(z, k, x, base, Any.ticks(rest), Nat.add(An.counts(rest, z, plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), Dk.crafts(y2)))) -> Sold(z, k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), then_state(z, ws, vs, o, re), P.name(z)), An.counts(rest, z, plant(z, ws, vs, rt), then_state(z, ws, vs, o, re))), m)):
  match x2:
    case Dd.St{+a2, +b2, +p2, +q2, +r2, +low2, +n42, +n52, +tl2}:
      +x3 = {Dd.St{a2, b2, p2, q2, r2, low2, n42, n52, tl2} : Dd.St}
      +sn = {Dd.state(z, x3, lv, now, True{}) : G.State}
      +gn = {Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, o, gg) : Nat}
      +hs2 = {(%Equal.sym(G.After, G.After{sn, 0n}, re, ere) : Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, then_state(z, ws, vs, o, _)); hs) : Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, sn)}
      %ere : Sold(z, k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), then_state(z, ws, vs, o, _), P.name(z)), An.counts(rest, z, plant(z, ws, vs, rt), then_state(z, ws, vs, o, _))), m))
      %Equal.sym(Nat, An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), sn, P.name(z)), Dk.seen(z, x3, p, q), tally_is(z, a, b, p, q, r, low, n4, n5, tl, l, clock, w, x3, lv, now, nt)) : Sold(z, k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(_, An.counts(rest, z, plant(z, ws, vs, rt), sn)), m))
      An.sells_on(Nat.mul(C.span(z), k), Nat.add(Nat.mul(4n, Nat.mul(C.span(z), k)), Nat.mul(20n, Nat.mul(C.span(z), k))), x, base, Any.ticks(rest), An.counts(rest, z, plant(z, ws, vs, rt), sn), Dk.crafts(y2), Dk.seen(z, x3, p, q), m,
        then(x3, y2, lv, now, gn, Nat.add(base, x),
          M.left(Nat.is_le(gn, p1), Any.settles(GL.seen(rest, 0n, plant(z, ws, vs, rt), sn), R.Rate{n, p1}, gn), hs2),
          (%An.kept_owed(Nat.is_le(5n, lv), c, n, p1, o, gg) : Dd.Good(z, o1, v, E, h, k, _, lv, Nat.add(base, x), True{}, x3, y2); good),
          M.right(Nat.is_le(gn, p1), Any.settles(GL.seen(rest, 0n, plant(z, ws, vs, rt), sn), R.Rate{n, p1}, gn), hs2)), ct)

def evening(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +o: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +m: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +l: Nat, +clock: Nat, +w: Bool, +nt: {C.by_tick(z) == False{} : Bool}, +now: Nat, +re: G.After, ev: Dk.Dusk(z, o1, gp, v, E, h, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, o, gg)), Nat.add(base, x), m, p, q, now, re), +hs: Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, then_state(z, ws, vs, o, re)), then: @+x2:Dd.St -> @+y2:Dd.Gh -> @+l:Nat -> @+clock:Nat -> @+gg:Nat -> @+base:Nat -> @+low:T.Le(gg, p1) -> @+fit:Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, True{}, x2, y2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sold(z, k, x, base, Any.ticks(rest), Nat.add(An.counts(rest, z, plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), Dk.crafts(y2)))) -> Sold(z, k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), then_state(z, ws, vs, o, re), P.name(z)), An.counts(rest, z, plant(z, ws, vs, rt), then_state(z, ws, vs, o, re))), m)):
  (+lv, e1) = ev
  (+x2, e2) = e1
  (+y2, e3) = e2
  (+its, more) = e3
  (+good, ct) = more
  morning(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, base, m, a, b, p, q, r, low, n4, n5, tl, l, clock, w, nt, lv, now, x2, y2, re, Equal.sym(G.After, re, G.After{Dd.state(z, x2, lv, now, True{}), 0n}, its), good, ct, hs, then)

def g_of(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +gg: Nat, +fits: Fits(k, ct, c, n, p1, x), +low: T.Le(gg, p1)) -> T.Le(Nat.mul(c, gg), Nat.mul(ct, k)):
  %A.add_zero(Nat.mul(ct, k)) : T.Le(Nat.mul(c, gg), _)
  owed_most(k, ct, c, n, p1, x, gg, fits, low)

def x_of(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, fits: Fits(k, ct, c, n, p1, x)) -> T.Le(x, Nat.mul(2n, k)):
  (two, more) = fits
  (hx, hc) = two
  hx

def owe_of(+o: Bool, +k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +gg: Nat, fits: Fits(k, ct, c, n, p1, x)) -> T.Le(Nat.add(Nat.mul(c, gg), x), Nat.add(Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, o, gg)), Nat.mul(M.ones(o), Nat.mul(ct, k)))):
  (two, more) = fits
  (hn, same) = more
  owing(o, k, ct, c, n, p1, x, gg, hn, same)

def stop(+z: C.Brew, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +g: Nat, +l: Nat, +x: Nat, +base: Nat, +w: Bool, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +left: Nat, +lefu: Nat, +row: F.Row, +m: Nat, fit: Dd.Good(z, o1, v, E, h, k, g, l, base, w, Dd.St{a, b, p, q, r, low, n4, n5, tl}, Dd.Gh{left, lefu, m, row})) -> Sold(z, k, x, base, 0n, m):
  (((near, here), en), more) = fit
  %Equal.sym(Nat, Nat.add(base, 0n), base, A.add_zero(base)) : T.Le(_, Nat.add(Nat.mul(m, Nat.mul(C.span(z), k)), Nat.add(Nat.mul(4n, Nat.mul(C.span(z), k)), Nat.mul(20n, Nat.mul(C.span(z), k)))))
  S.near_end(k, Nat.mul(C.span(z), k), base, m, left, lefu, near)

def day(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +i: Any.Haul, +rest: +List<Any.Haul>, +gg: Nat, +base: Nat, +m: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +left: Nat, +lefu: Nat, +row: F.Row, +l: Nat, +clock: Nat, +w: Bool, +nt: {C.by_tick(z) == False{} : Bool}, +fits: Fits(k, C.span(z), c, n, p1, x), +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +low1: T.Le(gg, p1),
  +fit: Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, w, Dd.St{a, b, p, q, r, low, n4, n5, tl}, Dd.Gh{left, lefu, m, row}), +hs: M.Yes(Any.settles(GL.seen(Con{i, rest}, 0n, plant(z, ws, vs, rt), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w)), R.Rate{n, p1}, gg)), then: @+x2:Dd.St -> @+y2:Dd.Gh -> @+l:Nat -> @+clock:Nat -> @+gg:Nat -> @+base:Nat -> @+low:T.Le(gg, p1) -> @+fit:Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, True{}, x2, y2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sold(z, k, x, base, Any.ticks(rest), Nat.add(An.counts(rest, z, plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), Dk.crafts(y2)))) ->
    Sold(z, k, x, base, Any.ticks(Con{i, rest}), Nat.add(An.counts(Con{i, rest}, z, plant(z, ws, vs, rt), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w)), m)):
  evening(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, Any.head_bool(Any.brings_of(i)), gg, rest, base, m, a, b, p, q, r, low, n4, n5, tl, l, clock, w, nt, B.later(clock), G.tick(plant(z, ws, vs, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w)),
    Dk.tick_ok(z, ws, vs, clock, w, o1, gp, v, E, h, k, base, x, m, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, Any.head_bool(Any.brings_of(i)), gg)), a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l, Any.head_bool(Any.brings_of(i)), P.name(z),
      gear, sz, some, nt, g_of(k, C.span(z), c, n, p1, x, gg, fits, low1), x_of(k, C.span(z), c, n, p1, x, fits), owe_of(Any.head_bool(Any.brings_of(i)), k, C.span(z), c, n, p1, x, gg, fits), fit),
    (%Equal.sym(Bool, Any.head_bool(Any.brings_of(i)), Any.nth_bool(Any.brings_of(i), 0n), Any.head_bool_nth(Any.brings_of(i))) : Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, _, gg, rest, then_state(z, ws, vs, Any.head_bool(Any.brings_of(i)), G.tick(plant(z, ws, vs, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w))))
      hs), then)

# For all arrivals: whatever comes, as long as less than one item is owed.
def runs(hl: +List<Any.Haul>, x2: Dd.St, y2: Dd.Gh, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +l: Nat, +clock: Nat, +w: Bool, +gg: Nat, +base: Nat, +nt: {C.by_tick(z) == False{} : Bool}, +fits: Fits(k, C.span(z), c, n, p1, x), +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +low1: T.Le(gg, p1),
  +fit: Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, w, x2, y2), +hs: M.Yes(Any.settles(GL.seen(hl, 0n, plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, w)), R.Rate{n, p1}, gg))) ->
    Sold(z, k, x, base, Any.ticks(hl), Nat.add(An.counts(hl, z, plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, w)), Dk.crafts(y2))):
  match hl x2 y2:
    case Nil{} Dd.St{+a, +b, +p, +q, +r, +low, +n4, +n5, +tl} Dd.Gh{+left, +lefu, +m, +row}:
      stop(z, o1, v, E, h, k, Nat.mul(c, gg), l, x, base, w, a, b, p, q, r, low, n4, n5, tl, left, lefu, row, m, fit)
    case Con{+i, +rest} Dd.St{+a, +b, +p, +q, +r, +low, +n4, +n5, +tl} Dd.Gh{+left, +lefu, +m, +row}:
      day(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, i, rest, gg, base, m, a, b, p, q, r, low, n4, n5, tl, left, lefu, row, l, clock, w, nt, fits, gear, sz, some, low1, fit, hs,
        +x3 => +y3 => +l3 => +clock3 => +gg3 => +base3 => +low3 => +fit3 => +hs3 => runs(rest, x3, y3, z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, l3, clock3, True{}, gg3, base3, nt, fits, gear, sz, some, low3, fit3, hs3))
