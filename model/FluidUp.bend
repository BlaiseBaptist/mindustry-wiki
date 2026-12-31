import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidSums.bend as S
import ./FluidTick.bend as Tk
import ./FluidAny.bend as An
import ./FluidGear.bend as Gr
import ./FluidMade.bend as Md
import ./ThreeFeed.bend as Fe
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Rs
import ./GenLiquids.bend as W
import ./GenCopies.bend as Co
import ./Ports.bend as Po
import ./FourRuns.bend as Fo
import ./FluidTurns.bend as U
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenPour.bend as Gp
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./Rate.bend as R
import ./Timing.bend as T

# The three prints with one maker keep up at every rate one maker can make, for
# all arrivals that keep the guarantee.
# Written by explore/fluids/proof/pre.py from up.src.

# ---- The sizes ----
# cn / m of the things counted are asked for a second (m is 1 + cb), gn / q items
# a second are guaranteed (q is 1 + gd). w: 10 or 20 for crafts of so many ticks, 1 for ticks.

def turn(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  %A.mul_assoc(a, b, c) : {_ == Nat.mul(b, Nat.mul(a, c)) : Nat}
  %A.mul_comm(b, a) : {Nat.mul(_, c) == Nat.mul(b, Nat.mul(a, c)) : Nat}
  A.mul_assoc(b, a, c)

def deep(+a: Nat, +m: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(m, Nat.mul(b, c))) == Nat.mul(m, Nat.mul(Nat.mul(b, a), c)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(m, Nat.mul(b, c))), Nat.mul(m, Nat.mul(a, Nat.mul(b, c))), Nat.mul(m, Nat.mul(Nat.mul(b, a), c)), turn(a, m, Nat.mul(b, c)),
    Equal.cong(Nat, Nat, z => Nat.mul(m, z), Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(b, a), c),
      Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(b, Nat.mul(a, c)), Nat.mul(Nat.mul(b, a), c), turn(a, b, c),
        Equal.sym(Nat, Nat.mul(Nat.mul(b, a), c), Nat.mul(b, Nat.mul(a, c)), A.mul_assoc(b, a, c)))))

def fits_work(+w: Nat, +cn: Nat, +m: Nat, +q: Nat, +top: T.Le(Nat.mul(w, cn), Nat.mul(60n, m))) -> T.Le(Nat.mul(w, Nat.mul(cn, q)), Nat.mul(1n, Nat.mul(60n, Nat.mul(m, q)))):
  %Equal.sym(Nat, Nat.mul(1n, Nat.mul(60n, Nat.mul(m, q))), Nat.mul(60n, Nat.mul(m, q)), A.one_mul(Nat.mul(60n, Nat.mul(m, q)))) : T.Le(Nat.mul(w, Nat.mul(cn, q)), _)
  %A.mul_assoc(w, cn, q) : T.Le(_, Nat.mul(60n, Nat.mul(m, q)))
  %A.mul_assoc(60n, m, q) : T.Le(Nat.mul(Nat.mul(w, cn), q), _)
  A.mul_le_mul_r(Nat.mul(w, cn), Nat.mul(60n, m), q, top)

def items_are(+sp: Nat, +m: Nat, +q: Nat) -> {Nat.mul(Nat.mul(sp, m), Nat.mul(60n, q)) == Nat.mul(sp, Nat.mul(60n, Nat.mul(m, q))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(sp, m), Nat.mul(60n, q)), Nat.mul(sp, Nat.mul(m, Nat.mul(60n, q))), Nat.mul(sp, Nat.mul(60n, Nat.mul(m, q))), A.mul_assoc(sp, m, Nat.mul(60n, q)),
    Equal.cong(Nat, Nat, z => Nat.mul(sp, z), Nat.mul(m, Nat.mul(60n, q)), Nat.mul(60n, Nat.mul(m, q)), turn(m, 60n, q)))

# ---- Out of the units ----

def gathered(+so: Nat, +sp: Nat, +e: Nat, +k: Nat) -> T.Le(Nat.add(Nat.mul(so, k), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k))), Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Times{3n, T.V{1n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{2n}}, T.V{5n}}, T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.V{3n}}], [Nat.mul(so, k), Nat.mul(sp, k), Nat.mul(e, k), Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k), Nat.mul(Nat.mul(3n, sp), k), Nat.mul(Nat.add(Nat.mul(3n, sp), e), k)], (A.le_of_eq(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(Nat.mul(3n, sp), k), Equal.sym(Nat, Nat.mul(Nat.mul(3n, sp), k), Nat.mul(3n, Nat.mul(sp, k)), A.mul_assoc(3n, sp, k))), (A.le_of_eq(Nat.add(Nat.mul(Nat.mul(3n, sp), k), Nat.mul(e, k)), Nat.mul(Nat.add(Nat.mul(3n, sp), e), k), Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(3n, sp), e), k), Nat.add(Nat.mul(Nat.mul(3n, sp), k), Nat.mul(e, k)), A.add_mul(Nat.mul(3n, sp), e, k))), (A.le_of_eq(Nat.add(Nat.mul(so, k), Nat.mul(Nat.add(Nat.mul(3n, sp), e), k)), Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k), Equal.sym(Nat, Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k), Nat.add(Nat.mul(so, k), Nat.mul(Nat.add(Nat.mul(3n, sp), e), k)), A.add_mul(so, Nat.add(Nat.mul(3n, sp), e), k))), Unit{}))), {==})

def weighed(+w1: Nat, +so: Nat, +sp: Nat, +e: Nat, +k: Nat) -> T.Le(Nat.add(Nat.mul(so, Nat.mul(1n+w1, k)), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k))), Nat.mul(1n+w1, Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k))):
  A.le_trans(Nat.add(Nat.mul(so, Nat.mul(1n+w1, k)), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k))), Nat.mul(1n+w1, Nat.add(Nat.mul(so, k), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)))), Nat.mul(1n+w1, Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k)),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{2n}}], [Nat.mul(so, Nat.mul(1n+w1, k)), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)), Nat.mul(1n+w1, Nat.add(Nat.mul(so, k), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)))), Nat.mul(1n+w1, Nat.mul(so, k)), Nat.mul(1n+w1, Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)))], (A.le_of_eq(Nat.mul(so, Nat.mul(1n+w1, k)), Nat.mul(1n+w1, Nat.mul(so, k)), turn(so, 1n+w1, k)), (A.le_add_r(Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)), Nat.mul(w1, Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)))), (A.le_of_eq(Nat.add(Nat.mul(1n+w1, Nat.mul(so, k)), Nat.mul(1n+w1, Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)))), Nat.mul(1n+w1, Nat.add(Nat.mul(so, k), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)))), Equal.sym(Nat, Nat.mul(1n+w1, Nat.add(Nat.mul(so, k), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)))), Nat.add(Nat.mul(1n+w1, Nat.mul(so, k)), Nat.mul(1n+w1, Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k)))), A.mul_add(1n+w1, Nat.mul(so, k), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k))))), Unit{}))), {==}),
    A.mul_le_mul_l(1n+w1, Nat.add(Nat.mul(so, k), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k))), Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k), gathered(so, sp, e, k)))

def off_left(+c: Nat, +a: Nat, +b: Nat, +h: T.Le(Nat.mul(1n+c, a), Nat.mul(1n+c, b))) -> T.Le(a, b):
  R.le_mul_cancel(a, b, c, (%A.mul_comm(1n+c, a) : T.Le(_, Nat.mul(b, 1n+c))
    (%A.mul_comm(1n+c, b) : T.Le(Nat.mul(1n+c, a), _)
      h)))

def bare(+w1: Nat, +sp: Nat, +e: Nat, +cn: Nat, +m: Nat, +gd: Nat, +ti: Nat, +so: Nat, +h: T.Le(Nat.mul(ti, Nat.mul(1n+w1, Nat.mul(cn, 1n+gd))), Nat.add(Nat.mul(so, Nat.mul(1n+w1, Nat.mul(60n, Nat.mul(m, 1n+gd)))), Nat.add(Nat.mul(3n, Nat.mul(sp, Nat.mul(60n, Nat.mul(m, 1n+gd)))), Nat.mul(e, Nat.mul(60n, Nat.mul(m, 1n+gd))))))) ->
    T.Le(Nat.mul(cn, ti), Nat.mul(60n, Nat.mul(m, Nat.add(so, Nat.add(Nat.mul(3n, sp), e))))):
  +q = {1n+gd : Nat}
  +k = {Nat.mul(60n, Nat.mul(m, q)) : Nat}
  +a = {off_left(w1, Nat.mul(Nat.mul(cn, ti), q), Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k), (%deep(ti, 1n+w1, cn, q) : T.Le(_, Nat.mul(1n+w1, Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k)))
    A.le_trans(Nat.mul(ti, Nat.mul(1n+w1, Nat.mul(cn, q))), Nat.add(Nat.mul(so, Nat.mul(1n+w1, k)), Nat.add(Nat.mul(3n, Nat.mul(sp, k)), Nat.mul(e, k))), Nat.mul(1n+w1, Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k)), h, weighed(w1, so, sp, e, k)))) : T.Le(Nat.mul(Nat.mul(cn, ti), q), Nat.mul(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), k))}
  R.le_mul_cancel(Nat.mul(cn, ti), Nat.mul(60n, Nat.mul(m, Nat.add(so, Nat.add(Nat.mul(3n, sp), e)))), gd, (%Equal.sym(Nat, Nat.mul(Nat.mul(60n, Nat.mul(m, Nat.add(so, Nat.add(Nat.mul(3n, sp), e)))), q), Nat.mul(60n, Nat.mul(Nat.mul(m, Nat.add(so, Nat.add(Nat.mul(3n, sp), e))), q)), A.mul_assoc(60n, Nat.mul(m, Nat.add(so, Nat.add(Nat.mul(3n, sp), e))), q)) : T.Le(Nat.mul(Nat.mul(cn, ti), q), _)
    (%deep(Nat.add(so, Nat.add(Nat.mul(3n, sp), e)), 60n, m, q) : T.Le(Nat.mul(Nat.mul(cn, ti), q), _)
      a)))

def told(+m: Nat, +so: Nat, +sp: Nat, +e: Nat) -> {Nat.mul(60n, Nat.mul(m, Nat.add(so, Nat.add(Nat.mul(3n, sp), e)))) == Nat.add(Nat.mul(Nat.mul(60n, m), so), Nat.mul(60n, Nat.mul(m, Nat.add(Nat.mul(3n, sp), e)))) : Nat}:
  %Equal.sym(Nat, Nat.mul(m, Nat.add(so, Nat.add(Nat.mul(3n, sp), e))), Nat.add(Nat.mul(m, so), Nat.mul(m, Nat.add(Nat.mul(3n, sp), e))), A.mul_add(m, so, Nat.add(Nat.mul(3n, sp), e))) : {Nat.mul(60n, _) == Nat.add(Nat.mul(Nat.mul(60n, m), so), Nat.mul(60n, Nat.mul(m, Nat.add(Nat.mul(3n, sp), e)))) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, m), so), Nat.mul(60n, Nat.mul(m, so)), A.mul_assoc(60n, m, so)) : {Nat.mul(60n, Nat.add(Nat.mul(m, so), Nat.mul(m, Nat.add(Nat.mul(3n, sp), e)))) == Nat.add(_, Nat.mul(60n, Nat.mul(m, Nat.add(Nat.mul(3n, sp), e)))) : Nat}
  A.mul_add(60n, Nat.mul(m, so), Nat.mul(m, Nat.add(Nat.mul(3n, sp), e)))

# ---- For all arrivals ----

# What a thing counted weighs, less one.
def heft(z: C.Brew) -> Nat:
  match z:
    case C.Slag{}:
      9n
    case C.Oil{}:
      19n
    case C.Cryo{}:
      0n

def weighs(z: C.Brew, +k: Nat) -> {An.worth(C.by_tick(z), C.span(z), k) == Nat.mul(1n+heft(z), k) : Nat}:
  match z:
    case C.Slag{}:
      {==}
    case C.Oil{}:
      {==}
    case C.Cryo{}:
      Equal.sym(Nat, Nat.mul(1n, k), k, A.one_mul(k))

def owes_start(t: Bool, +k: Nat, +c: Nat) -> P.owes(t, k, c, 0n, c, 0n, 0n):
  match t:
    case False{}:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.K{0n}}}}, [], [Nat.mul(c, k)], Unit{}, {==})
    case True{}:
      {==}

def three_start() -> U.Three(Nil{}, [3n, 1n, 0n], 0n, 0n, 0n, 0n):
  (({==}, {==}), (({==}, {==}), ({==}, (Unit{}, ({==}, ({==}, ({==}, Unit{})))))))

def good_start(+z: C.Brew, +o1: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +c: Nat) -> An.Fit(z, o1, v, k, E, h, Nat.mul(c, 0n), 0n, 0n, False{}, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, 0n}, P.Gh{C.span(z), 0n, S.W0{}, 0n, 0n, 0n}, [3n, 1n, 0n]):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : An.Fit(z, o1, v, k, E, h, _, 0n, 0n, False{}, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, 0n}, P.Gh{C.span(z), 0n, S.W0{}, 0n, 0n, 0n}, [3n, 1n, 0n])
  ((three_start(), S.stock_start(k, C.span(z), E, h)), ((owes_start(C.by_tick(z), k, C.span(z)), C.wound_start(z)), (Unit{}, {==})))

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +z: C.Brew, +ws: +List<B.Way>, +n: Nat, +d: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z))) -> M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)), Any.settles(GL.seen(w, 0n, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))

def keeps_up(+z: C.Brew, +o1: U32, +gp: U32, +v: Nat, +gear: P.Gear(Md.speed(z), o1, gp, v, Gr.far(z), Gr.hop(z)), +ws: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n+heft(z), cn), Nat.mul(60n, 1n+cb)), +en: T.Le(Nat.mul(1n+heft(z), Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(C.span(z), 1n+cb), gn)), +w: +List<Any.Haul>, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z))) ->
    T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.add(An.counts(w, z, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)), 0n)), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, C.span(z)), Gr.far(z)))))):
  %told(1n+cb, Nat.add(An.counts(w, z, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)), 0n), C.span(z), Gr.far(z)) : T.Le(Nat.mul(cn, Any.ticks(w)), _)
  bare(heft(z), C.span(z), Gr.far(z), cn, 1n+cb, gd, Any.ticks(w), Nat.add(An.counts(w, z, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)), 0n), (%weighs(z, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd))) : T.Le(Nat.mul(Any.ticks(w), Nat.mul(1n+heft(z), Nat.mul(cn, 1n+gd))), Nat.add(Nat.mul(Nat.add(An.counts(w, z, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)), 0n), _), Nat.add(Nat.mul(3n, Nat.mul(C.span(z), Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)))), Nat.mul(Gr.far(z), Nat.mul(60n, Nat.mul(1n+cb, 1n+gd))))))
    An.runs(w, P.St{0n, 0, 0n, P.R0{}, M.one(), 0n, 0n}, P.Gh{C.span(z), 0n, S.W0{}, 0n, 0n, 0n}, z, ws, Md.speed(z), Some{1n}, True{}, o1, gp, v, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)), Gr.far(z), Gr.hop(z), R.per_tick(R.Rate{n, d}), Nat.mul(C.span(z), 1n+cb), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(1n+heft(z), Nat.mul(cn, 1n+gd)),
      0n, 0n, False{}, [3n, 1n, 0n], 0n, 0n, gear, Gr.sizes_of(z, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd))),
      (fits_work(1n+heft(z), cn, 1n+cb, 1n+gd, top), (en, items_are(C.span(z), 1n+cb, 1n+gd))), A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), good_start(z, o1, v, Nat.mul(60n, Nat.mul(1n+cb, 1n+gd)), Gr.far(z), Gr.hop(z), Nat.mul(C.span(z), 1n+cb)), settled(gn, gd, w, z, ws, n, d, fair))))
