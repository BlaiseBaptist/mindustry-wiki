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
import ./FluidUp.bend as Fu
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

# The laws of the three prints with one maker: slag, oil and cryofluid.
# Written by explore/fluids/proof/pre.py from first.src.


# ---- What was counted is what the law counts ----

def poured(w: +List<Any.Haul>, +z: C.Brew, +m: G.Plant, +s: G.State, +e: {C.by_tick(z) == False{} : Bool}) -> {An.counts(w, z, m, s) == GL.gained(~(x => Gp.crafts(x)), w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+i, +rest}:
      %Equal.sym(Bool, C.by_tick(z), False{}, e) : {Nat.add(An.tally_as(_, GL.live_state(GL.fed(m, i, s)), GL.live_state(G.step(GL.fed(m, i, s))), GL.gauge_of(GL.fed(m, i, s))), An.counts(rest, z, m, GL.after(m, i, s))) == GL.gained(~(x => Gp.crafts(x)), i <> rest, m, s) : Nat}
      Equal.cong(Nat, Nat, y => Nat.add(Gp.crafts(GL.fed(m, i, s)), y), An.counts(rest, z, m, GL.after(m, i, s)), GL.gained(~(x => Gp.crafts(x)), rest, m, GL.after(m, i, s)), poured(rest, z, m, GL.after(m, i, s), e))

def worked(w: +List<Any.Haul>, +z: C.Brew, +m: G.Plant, +s: G.State, +e: {C.by_tick(z) == True{} : Bool}) -> {An.counts(w, z, m, s) == GL.gained(~(x => GL.work(x)), w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+i, +rest}:
      %Equal.sym(Bool, C.by_tick(z), True{}, e) : {Nat.add(An.tally_as(_, GL.live_state(GL.fed(m, i, s)), GL.live_state(G.step(GL.fed(m, i, s))), GL.gauge_of(GL.fed(m, i, s))), An.counts(rest, z, m, GL.after(m, i, s))) == GL.gained(~(x => GL.work(x)), i <> rest, m, s) : Nat}
      Equal.cong(Nat, Nat, y => Nat.add(GL.work(GL.fed(m, i, s)), y), An.counts(rest, z, m, GL.after(m, i, s)), GL.gained(~(x => GL.work(x)), rest, m, GL.after(m, i, s)), worked(rest, z, m, GL.after(m, i, s), e))

def held(+z: C.Brew, +ws: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n+Fu.heft(z), cn), Nat.mul(60n, 1n+cb)), +en: T.Le(Nat.mul(1n+Fu.heft(z), Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(C.span(z), 1n+cb), gn)), +w: +List<Any.Haul>, g: Gr.Geared(Md.speed(z), Gr.far(z), Gr.hop(z)), fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z))) ->
    T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, An.counts(w, z, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)))), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, C.span(z)), Gr.far(z)))))):
  (+o1, g1) = g
  (+gp, g2) = g1
  (+v, +gear) = g2
  Fu.keeps_up(z, o1, gp, v, gear, ws, n, d, cn, cb, gn, gd, top, en, w, fair)

def pours(+z: C.Brew, +ws: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n+Fu.heft(z), cn), Nat.mul(60n, 1n+cb)), +en: T.Le(Nat.mul(1n+Fu.heft(z), Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(C.span(z), 1n+cb), gn)), +e: {C.by_tick(z) == False{} : Bool}) -> GL.sure(~(x => Gp.crafts(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)):
  (Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, C.span(z)), Gr.far(z)))), +w => fair =>
    A.covers_of_le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, GL.gained(~(x => Gp.crafts(x)), w, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)))), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, C.span(z)), Gr.far(z))))),
      (%poured(w, z, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z), e) : T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, _)), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, C.span(z)), Gr.far(z))))))
        held(z, ws, n, d, cn, cb, gn, gd, top, en, w, Gr.gear_of(z), fair))))

def turns(+z: C.Brew, +ws: +List<B.Way>, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n+Fu.heft(z), cn), Nat.mul(60n, 1n+cb)), +en: T.Le(Nat.mul(1n+Fu.heft(z), Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(C.span(z), 1n+cb), gn)), +e: {C.by_tick(z) == True{} : Bool}) -> GL.sure(~(x => GL.work(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)):
  (Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, C.span(z)), Gr.far(z)))), +w => fair =>
    A.covers_of_le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, GL.gained(~(x => GL.work(x)), w, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z)))), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, C.span(z)), Gr.far(z))))),
      (%worked(w, z, G.Plant{P.parts(z, ws, Md.speed(z), Some{1n}, True{}), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.per_tick(R.Rate{n, d})}], P.name(z)}, Md.dawn(z), e) : T.Le(Nat.mul(cn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+cb), Nat.mul(1n, _)), Nat.mul(60n, Nat.mul(1n+cb, Nat.add(Nat.mul(3n, C.span(z)), Gr.far(z))))))
        held(z, ws, n, d, cn, cb, gn, gd, top, en, w, Gr.gear_of(z), fair))))

# ---- From every start ----

def pours_from(+z: C.Brew, +l: B.Luck, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n+Fu.heft(z), cn), Nat.mul(60n, 1n+cb)), +en: T.Le(Nat.mul(1n+Fu.heft(z), Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(C.span(z), 1n+cb), gn)), +e: {C.by_tick(z) == False{} : Bool}, p: &ws:+List<B.Way> -> {Md.ready(z, ws, n, d) == Md.aimed(z, n, d, l) : G.Live}) ->
    GL.sure_from(~(x => Gp.crafts(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], Md.aimed(z, n, d, l)):
  (+ws, i) = p
  %i : GL.sure_from(~(x => Gp.crafts(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], _)
  pours(z, ws, n, d, cn, cb, gn, gd, top, en, e)

def turns_from(+z: C.Brew, +l: B.Luck, +n: Nat, +d: Nat, +cn: Nat, +cb: Nat, +gn: Nat, +gd: Nat, +top: T.Le(Nat.mul(1n+Fu.heft(z), cn), Nat.mul(60n, 1n+cb)), +en: T.Le(Nat.mul(1n+Fu.heft(z), Nat.mul(cn, 1n+gd)), Nat.mul(Nat.mul(C.span(z), 1n+cb), gn)), +e: {C.by_tick(z) == True{} : Bool}, p: &ws:+List<B.Way> -> {Md.ready(z, ws, n, d) == Md.aimed(z, n, d, l) : G.Live}) ->
    GL.sure_from(~(x => GL.work(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], Md.aimed(z, n, d, l)):
  (+ws, i) = p
  %i : GL.sure_from(~(x => GL.work(x)), R.per_tick(R.Rate{cn, cb}), 1n, [R.per_tick(R.Rate{gn, gd})], _)
  turns(z, ws, n, d, cn, cb, gn, gd, top, en, e)

# ---- The numbers of each recipe ----
# m: 1 + cb. rm: 1 + rp.

def crafts_fit(+sp: Nat, +cn: Nat, +m: Nat, +q: Nat, +gn: Nat, +en: T.Le(Nat.mul(cn, q), Nat.mul(gn, m))) -> T.Le(Nat.mul(sp, Nat.mul(cn, q)), Nat.mul(Nat.mul(sp, m), gn)):
  %Equal.sym(Nat, Nat.mul(Nat.mul(sp, m), gn), Nat.mul(sp, Nat.mul(m, gn)), A.mul_assoc(sp, m, gn)) : T.Le(Nat.mul(sp, Nat.mul(cn, q)), _)
  %A.mul_comm(gn, m) : T.Le(Nat.mul(sp, Nat.mul(cn, q)), Nat.mul(sp, _))
  A.mul_le_mul_l(sp, Nat.mul(cn, q), Nat.mul(gn, m), en)

def slag_top(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 1n), Nat.mul(12n, 1n+rp))) -> T.Le(Nat.mul(10n, Nat.mul(1n, rn)), Nat.mul(60n, Nat.add(1n, Nat.add(Nat.mul(1n, Nat.add(1n, rp)), rp)))):
  +x = {A.le_trans(rn, Nat.mul(rn, 1n), Nat.mul(12n, 1n+rp), A.le_of_eq(rn, Nat.mul(rn, 1n), Equal.sym(Nat, Nat.mul(rn, 1n), rn, A.mul_one(rn))), le) : T.Le(rn, Nat.mul(12n, Nat.add(1n, rp)))}
  +y = {A.mul_le_mul_l(10n, rn, Nat.mul(12n, 1n+rp), x) : T.Le(Nat.mul(10n, rn), Nat.mul(10n, Nat.mul(12n, Nat.add(1n, rp))))}
  T.lin(T.Claim{T.Times{10n, T.Times{1n, T.V{0n}}}, T.Times{60n, T.Plus{T.K{1n}, T.Plus{T.Times{1n, T.Plus{T.K{1n}, T.V{1n}}}, T.V{1n}}}}}, [T.Claim{T.Times{10n, T.V{0n}}, T.Times{10n, T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}}}], [rn, rp], (y, Unit{}), {==})

def oil_top(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 1n), Nat.mul(18n, 1n+rp))) -> T.Le(Nat.mul(20n, Nat.mul(1n, rn)), Nat.mul(60n, Nat.add(1n, Nat.add(Nat.mul(5n, Nat.add(1n, rp)), rp)))):
  +x = {A.le_trans(rn, Nat.mul(rn, 1n), Nat.mul(18n, 1n+rp), A.le_of_eq(rn, Nat.mul(rn, 1n), Equal.sym(Nat, Nat.mul(rn, 1n), rn, A.mul_one(rn))), le) : T.Le(rn, Nat.mul(18n, Nat.add(1n, rp)))}
  +y = {A.mul_le_mul_l(20n, rn, Nat.mul(18n, 1n+rp), x) : T.Le(Nat.mul(20n, rn), Nat.mul(20n, Nat.mul(18n, Nat.add(1n, rp))))}
  T.lin(T.Claim{T.Times{20n, T.Times{1n, T.V{0n}}}, T.Times{60n, T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}, T.V{1n}}}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.Times{20n, T.Times{18n, T.Plus{T.K{1n}, T.V{1n}}}}}], [rn, rp], (y, Unit{}), {==})

def cryo_top(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 1n), Nat.mul(12n, 1n+rp))) -> T.Le(Nat.mul(1n, Nat.mul(5n, rn)), Nat.mul(60n, Nat.add(1n, Nat.add(Nat.mul(0n, Nat.add(1n, rp)), rp)))):
  +x = {A.le_trans(rn, Nat.mul(rn, 1n), Nat.mul(12n, 1n+rp), A.le_of_eq(rn, Nat.mul(rn, 1n), Equal.sym(Nat, Nat.mul(rn, 1n), rn, A.mul_one(rn))), le) : T.Le(rn, Nat.mul(12n, Nat.add(1n, rp)))}
  +y = {A.mul_le_mul_l(5n, rn, Nat.mul(12n, 1n+rp), x) : T.Le(Nat.mul(5n, rn), Nat.mul(5n, Nat.mul(12n, Nat.add(1n, rp))))}
  T.lin(T.Claim{T.Times{1n, T.Times{5n, T.V{0n}}}, T.Times{60n, T.Plus{T.K{1n}, T.Plus{T.Times{0n, T.Plus{T.K{1n}, T.V{1n}}}, T.V{1n}}}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}}}], [rn, rp], (y, Unit{}), {==})

# A craft of the mixer takes one titanium and 120 ticks.
def sum24(+rp: Nat) -> {1n+Nat.add(Nat.mul(23n, 1n+rp), rp) == Nat.mul(24n, 1n+rp) : Nat}:
  A.le_antisym(1n+Nat.add(Nat.mul(23n, 1n+rp), rp), Nat.mul(24n, 1n+rp), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{23n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{0n}}}, T.Times{24n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [rp], Unit{}, {==}), T.lin(T.Claim{T.Times{24n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.K{1n}, T.Plus{T.Times{23n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{0n}}}}, [], [rp], Unit{}, {==}))

def cryo_fit(+rn: Nat, +rp: Nat, +q: Nat, +gn: Nat, +en: T.Le(Nat.mul(Nat.mul(1n, rn), q), Nat.mul(gn, 1n+Nat.add(Nat.mul(23n, 1n+rp), rp)))) -> T.Le(Nat.mul(1n, Nat.mul(Nat.mul(5n, rn), q)), Nat.mul(Nat.mul(120n, 1n+rp), gn)):
  +a = {A.le_of_eq(Nat.mul(1n, Nat.mul(rn, q)), Nat.mul(Nat.mul(1n, rn), q), Equal.sym(Nat, Nat.mul(Nat.mul(1n, rn), q), Nat.mul(1n, Nat.mul(rn, q)), A.mul_assoc(1n, rn, q))) : T.Le(Nat.mul(1n, Nat.mul(rn, q)), Nat.mul(Nat.mul(1n, rn), q))}
  +b = {A.le_of_eq(Nat.mul(gn, 1n+Nat.add(Nat.mul(23n, 1n+rp), rp)), Nat.mul(24n, Nat.mul(gn, 1n+rp)), (%Equal.sym(Nat, 1n+Nat.add(Nat.mul(23n, 1n+rp), rp), Nat.mul(24n, 1n+rp), sum24(rp)) : {Nat.mul(gn, _) == Nat.mul(24n, Nat.mul(gn, 1n+rp)) : Nat}
    Fu.turn(gn, 24n, 1n+rp))) : T.Le(Nat.mul(gn, 1n+Nat.add(Nat.mul(23n, 1n+rp), rp)), Nat.mul(24n, Nat.mul(gn, 1n+rp)))}
  +c = {A.mul_le_mul_l(5n, Nat.mul(rn, q), Nat.mul(24n, Nat.mul(gn, 1n+rp)), T.lin(T.Claim{T.V{0n}, T.Times{24n, T.V{1n}}}, [T.Claim{T.Times{1n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{24n, T.V{1n}}}], [Nat.mul(rn, q), Nat.mul(gn, 1n+rp), Nat.mul(Nat.mul(1n, rn), q), Nat.mul(gn, 1n+Nat.add(Nat.mul(23n, 1n+rp), rp))], (a, (en, (b, Unit{}))), {==})) : T.Le(Nat.mul(5n, Nat.mul(rn, q)), Nat.mul(5n, Nat.mul(24n, Nat.mul(gn, 1n+rp))))}
  T.lin(T.Claim{T.Times{1n, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{5n, T.V{2n}}}, T.Claim{T.Times{5n, T.V{2n}}, T.Times{5n, T.Times{24n, T.V{3n}}}}, T.Claim{T.Times{120n, T.V{3n}}, T.Times{120n, T.V{4n}}}, T.Claim{T.Times{120n, T.V{4n}}, T.V{1n}}], [Nat.mul(Nat.mul(5n, rn), q), Nat.mul(Nat.mul(120n, 1n+rp), gn), Nat.mul(rn, q), Nat.mul(gn, 1n+rp), Nat.mul(1n+rp, gn)], (A.le_of_eq(Nat.mul(Nat.mul(5n, rn), q), Nat.mul(5n, Nat.mul(rn, q)), A.mul_assoc(5n, rn, q)), (c, (A.mul_le_mul_l(120n, Nat.mul(gn, 1n+rp), Nat.mul(1n+rp, gn), A.le_of_eq(Nat.mul(gn, 1n+rp), Nat.mul(1n+rp, gn), A.mul_comm(gn, 1n+rp))), (A.le_of_eq(Nat.mul(120n, Nat.mul(1n+rp, gn)), Nat.mul(Nat.mul(120n, 1n+rp), gn), Equal.sym(Nat, Nat.mul(Nat.mul(120n, 1n+rp), gn), Nat.mul(120n, Nat.mul(1n+rp, gn)), A.mul_assoc(120n, 1n+rp, gn))), Unit{})))), {==})

# ---- The laws ----

# One inlet, so one rate.
def Only(+z: C.Brew, +r: R.Rate, +gs: +List<R.Rate>) -> Type:
  &n:Nat -> &d:Nat -> M.Both({[R.Rate{n, d}] == gs : +List<R.Rate>}, R.Le(GL.use(Up.asks(Md.recipe(z), r), 0n), R.Rate{n, d}))

def one_inlet(+z: C.Brew, +r: R.Rate, gs: +List<R.Rate>, +t: +List<G.Tile>, +x: Nat, +y: Nat, +from: Game.Rot, +old: R.Rate, h: Up.Enough([G.Inlet{x, y, from, 0n, old}], gs, Md.recipe(z), r, t)) -> Only(z, r, gs):
  match gs:
    case Nil{}:
      Empty.absurd(Only(z, r, Nil{}), A.true_false(h))
    case Con{R.Rate{+n, +d}, Nil{}}:
      ((need, cap), more) = h
      (n, d, ({==}, need))
    case Con{+c, Con{+x2, +y2}}:
      (one, more) = h
      Empty.absurd(Only(z, r, c <> x2 <> y2), A.true_false(more))

def only(z: C.Brew, +r: R.Rate, +gs: +List<R.Rate>, h: Up.Enough(GL.inlets(Up.base_of(Md.dry(z))), gs, Md.recipe(z), r, G.tiles_of(Up.base_of(Md.dry(z))))) -> Only(z, r, gs):
  match z:
    case C.Slag{}:
      one_inlet(C.Slag{}, r, gs, G.tiles_of(Up.base_of(Md.dry(C.Slag{}))), 0n, 0n, Game.West{}, R.Rate{6n, 0n}, h)
    case C.Oil{}:
      one_inlet(C.Oil{}, r, gs, G.tiles_of(Up.base_of(Md.dry(C.Oil{}))), 0n, 0n, Game.West{}, R.Rate{3n, 0n}, h)
    case C.Cryo{}:
      one_inlet(C.Cryo{}, r, gs, G.tiles_of(Up.base_of(Md.dry(C.Cryo{}))), 0n, 0n, Game.West{}, R.Rate{1n, 1n}, h)

def each(z: C.Brew, r: R.Rate, +n: Nat, +d: Nat, +gn: Nat, +gd: Nat, +l: B.Luck, +le: R.Le(r, Md.top(z)), +en: R.Le(GL.use(Up.asks(Md.recipe(z), r), 0n), R.Rate{gn, gd})) -> Gp.Flows(Md.recipe(z), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.dry(z)), [R.Rate{gn, gd}])), Up.begin(Md.recipe(z), Md.dry(z), [R.Rate{n, d}], M.Float{}, l)):
  match z r:
    case C.Slag{} R.Rate{+rn, +rp}:
      pours_from(C.Slag{}, l, n, d, Nat.mul(1n, rn), Nat.add(Nat.mul(1n, 1n+rp), rp), gn, gd, slag_top(rn, rp, le), crafts_fit(10n, Nat.mul(1n, rn), 1n+Nat.add(Nat.mul(1n, 1n+rp), rp), 1n+gd, gn, en), {==}, Md.begins_ready(C.Slag{}, l, n, d))
    case C.Oil{} R.Rate{+rn, +rp}:
      pours_from(C.Oil{}, l, n, d, Nat.mul(1n, rn), Nat.add(Nat.mul(5n, 1n+rp), rp), gn, gd, oil_top(rn, rp, le), crafts_fit(20n, Nat.mul(1n, rn), 1n+Nat.add(Nat.mul(5n, 1n+rp), rp), 1n+gd, gn, en), {==}, Md.begins_ready(C.Oil{}, l, n, d))
    case C.Cryo{} R.Rate{+rn, +rp}:
      (turns_from(C.Cryo{}, l, n, d, Nat.mul(5n, rn), Nat.add(Nat.mul(0n, 1n+rp), rp), gn, gd, cryo_top(rn, rp, le), cryo_fit(rn, rp, 1n+gd, gn, en), {==}, Md.begins_ready(C.Cryo{}, l, n, d)), Unit{})

def both(+z: C.Brew, +r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, Md.top(z)), h: Only(z, r, rs), g: Only(z, r, gs)) -> Gp.Flows(Md.recipe(z), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.dry(z)), gs)), Up.begin(Md.recipe(z), Md.dry(z), rs, M.Float{}, l)):
  (+n, (+d, (e, cap))) = h
  (+gn, (+gd, (f, +en))) = g
  %e : Gp.Flows(Md.recipe(z), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.dry(z)), gs)), Up.begin(Md.recipe(z), Md.dry(z), _, M.Float{}, l))
  %f : Gp.Flows(Md.recipe(z), r, 1n, GL.asked(GL.supplied(Up.base_of(Md.dry(z)), _)), Up.begin(Md.recipe(z), Md.dry(z), [R.Rate{n, d}], M.Float{}, l))
  each(z, r, n, d, gn, gd, l, le, en)

# The print of each of the three keeps up at every rate up to what one maker can
# make (12 slag, 18 oil, 12 cryofluid a second), for every pattern of arrivals that
# keeps the guarantee and for every order of the neighbours. Nothing is left open.
law one_maker:
  for +z: C.Brew
  Gp.AnyPour(Md.recipe(z), Md.dry(z), Md.top(z))

def one_maker(z):
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l => both(z, r, rs, gs, l, le, only(z, r, rs, h), only(z, r, gs, g))
