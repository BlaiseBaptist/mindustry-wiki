import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./WeaverPair.bend as Pa
import ./WeaverSteps.bend as Se
import ./Timing.bend as T
import ./PyraIn.bend as In
import ./WeaverLoop.bend as Lo
import ./WeaverOrder.bend as Or
import ./WeaverPace.bend as Pc
import ./WeaverPairExit.bend as Ex
import ./WeaverPairOrder.bend as Od
import ./WeaverPairSteps.bend as St
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./WeaverFeed.bend as Fe
import ./WeaverFill.bend as Fi
import ./WeaverPairInv.bend as Iv
import ./WeaverPairLoop.bend as Pl
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./GenLaw.bend as L
import ./WeaverClose.bend as Cl
import ./WeaverPairRuns.bend as Ru
import ./WeaverPairStart.bend as Ss
import ./WeaverPairWhole.bend as Pw
import ./WeaverNext.bend as Ne
import ./Rate.bend as R
import ./WeaverStep.bend as Sp
import ./WeaverPairTick.bend as Tk
import ./WeaverTick.bend as Tkk
import ./PyraCredit.bend as Cr
import ./WeaverWhole.bend as Wh
import ./AnySupply.bend as S

# For any tables of belt rows that pass the check of PyraTable.bend (WeaverPairAny.bend puts
# them in): THE 4x3 FOR TWO PHASE WEAVERS (12 tiles, cost 674) KEEPS UP AT EVERY RATE UP TO
# 1 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in, for every
# neighbour order: under Nominal timing it delivers the phase fabric, under Float the
# weavers do the work for it (AnyUp of GenUp.bend for the recipe phase fabric).
# Written by explore/phase/gen_pairany.py and fill.py.

# At most one a second keeps the weavers busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{2n, 1n})) -> T.Le(Nat.mul(120n, a), Nat.mul(2n, 1n+Cl.sixty(p))):
  %Equal.sym(Nat, 1n+Cl.sixty(p), Nat.mul(60n, 1n+p), Cl.sixty_is(p)) : T.Le(Nat.mul(120n, a), Nat.mul(2n, _))
  +l = {(%A.mul_comm(a, 2n) : T.Le(_, Nat.mul(2n, 1n+p)); le) : T.Le(Nat.mul(2n, a), Nat.mul(2n, 1n+p))}
  @lin{{ 120*a <= 2*(60*(1+p)) ||| 2*a <= 2*(1+p) :: l }}

def slack_u(+a: Nat, +X: Nat, +U: Nat, +h: T.Le(Nat.mul(120n, a), Nat.mul(2n, X))) -> T.Le(Nat.mul(Nat.mul(120n, a), U), Nat.mul(2n, Nat.mul(X, U))):
  %A.mul_assoc(2n, X, U) : T.Le(Nat.mul(Nat.mul(120n, a), U), _)
  A.mul_le_mul_r(Nat.mul(120n, a), Nat.mul(2n, X), U, h)

# ---- The start ----

def quiet_sales(t: M.Timing, +D: Nat, +V: Nat) -> Iv.Sell(t, 0n, Nat.add(119n, 119n), D, 0n, Nat.add(0n, Nat.add(0n, 0n)), V):
  match t:
    case M.Nominal{}:
      @lin{{ 238*D <= 0 + (0 + 238*D) }}
    case M.Float{}:
      Unit{}

def quiet_order() -> Od.Ord(48n, Nil{}, [0n, 1n, 6n, 7n, 8n, 9n, 10n, 11n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n):
  (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, {==})))))))

def quiet(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +t: M.Timing, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat) -> Pw.Quiet_id(t, rsI, rsO, N, D, Nat.mul(12n, D), Nat.mul(30n, D), Nat.mul(831n, D), 0n, Nat.mul(120n, D), Nat.mul(1590n, D), Nat.mul(1468n, D), ew0, ew1, 0n, 0n, 0n, Ss.fresh()):
  (quiet_order(), ((({==}, {==}), ({==}, {==})), (Cl.quiet_belt(rsI, N, Nat.mul(12n, D), Nat.mul(831n, D), ew0, Nat.mul(Nat.add(119n, 119n), D), iI, jI), (Cl.quiet_belt(rsI, N, Nat.mul(30n, D), 0n, ew1, Nat.mul(Nat.add(119n, 119n), D), iI, jI), ((Cl.quiet_craft(t), Cl.quiet_craft(t)), ((({==}, {==}), Ex.way_empty(rsO, 0n, 0n, 0n, iO, jO)), ({==}, ((Unit{}, Unit{}), (A.zero_le(Nat.mul(1590n, D)), (((True{}, {==}), (True{}, {==})), (quiet_sales(t, D, Nat.mul(120n, D)), (A.zero_le(Nat.mul(5n, Nat.mul(12n, D))), A.zero_le(Nat.mul(5n, Nat.mul(30n, D)))))))))))))))

# ---- For all arrivals ----

def all_sold(+w: +List<S.Haul>, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +ca: +List<Nat>, +cb: +List<Nat>, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat, +gn0: Nat, +gp0: Nat, +gn1: Nat, +gp1: Nat, +ra: R.Rate, +rb: R.Rate, +fD: T.Le(N, Nat.mul(2n, D)), +fq0: T.Le(Nat.mul(12n, D), Nat.mul(1n+gp0, ew0)), +fg0: T.Le(Nat.mul(1n+gp0, ew0), Nat.mul(12n, D)), +fn0: T.Le(N, Nat.mul(gn0, ew0)), +fq1: T.Le(Nat.mul(30n, D), Nat.mul(1n+gp1, ew1)), +fg1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(30n, D)), +fn1: T.Le(N, Nat.mul(gn1, ew1)), +e0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, ca, cb, ra, rb, 0n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{gn0, gp0}, 0n)), +e1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, ca, cb, ra, rb, 0n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(120n, D), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, ca, cb, ra, rb, 0n), Pw.state_of(Ss.fresh(), 0n, False{}))), Nat.add(Nat.mul(1590n, D), Nat.add(Nat.mul(6n, Nat.mul(120n, D)), Nat.mul(238n, D))))):
  Ru.sells(w, True{}, ca, cb, rsI, rsO, N, D, Nat.mul(12n, D), Nat.mul(30n, D), Nat.mul(831n, D), 0n, Nat.mul(120n, D), Nat.mul(1590n, D), Nat.mul(1468n, D), ew0, ew1, gn0, gp0, gn1, gp1, ra, rb, 15n, 35n, okI, okO, upO, paI, iI, iO, jI, jO, @lin{{ 15*N <= 5*(12*D) ||| N <= 2*D :: fD }}, @lin{{ 15*N <= 5*(30*D) ||| N <= 2*D :: fD }}, @lin{{ 1590*D + 2*D + 15*N <= 66*(12*D) + 831*D ||| N <= 2*D :: fD }}, @lin{{ 1590*D + 2*D + 15*N <= 66*(30*D) + 0 ||| N <= 2*D :: fD }}, @lin{{ 663*D + (8*(12*D) + 831*D) <= 1590*D }}, @lin{{ 33*(30*D) + (8*(30*D) + (238*D + 0)) <= 1468*D }}, @lin{{ 1468*D + 121*D <= 1590*D }}, @lin{{ 12*D <= 12*D }}, @lin{{ 10*(12*D) <= 120*D }}, @lin{{ 4*(30*D) <= 120*D }}, @lin{{ 120*D <= 120*D }}, fq0, fg0, fn0, fq1, fg1, fn1, @lin{{ N <= 12*D ||| N <= 2*D :: fD }}, @lin{{ N <= 30*D ||| N <= 2*D :: fD }}, 5n, skI, @lin{{ 5*N <= 12*D ||| N <= 2*D :: fD }}, @lin{{ 5*N <= 30*D ||| N <= 2*D :: fD }}, fD, 0n, 0n, 0n, False{}, Ss.fresh(), quiet(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, M.Nominal{}, N, D, ew0, ew1), @lin{{ N <= 1468*D ||| N <= 2*D :: fD }}, e0, e1)

def all_work(+w: +List<S.Haul>, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +ca: +List<Nat>, +cb: +List<Nat>, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat, +gn0: Nat, +gp0: Nat, +gn1: Nat, +gp1: Nat, +ra: R.Rate, +rb: R.Rate, +fD: T.Le(N, Nat.mul(2n, D)), +fq0: T.Le(Nat.mul(12n, D), Nat.mul(1n+gp0, ew0)), +fg0: T.Le(Nat.mul(1n+gp0, ew0), Nat.mul(12n, D)), +fn0: T.Le(N, Nat.mul(gn0, ew0)), +fq1: T.Le(Nat.mul(30n, D), Nat.mul(1n+gp1, ew1)), +fg1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(30n, D)), +fn1: T.Le(N, Nat.mul(gn1, ew1)), +e0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, ca, cb, ra, rb, 6n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{gn0, gp0}, 0n)), +e1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, ca, cb, ra, rb, 6n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(D, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, ca, cb, ra, rb, 6n), Pw.state_of(Ss.fresh(), 0n, False{}))), Nat.mul(1590n, D))):
  Ru.works(w, True{}, ca, cb, rsI, rsO, N, D, Nat.mul(12n, D), Nat.mul(30n, D), Nat.mul(831n, D), 0n, Nat.mul(120n, D), Nat.mul(1590n, D), Nat.mul(1468n, D), ew0, ew1, gn0, gp0, gn1, gp1, ra, rb, 15n, 35n, okI, okO, upO, paI, iI, iO, jI, jO, @lin{{ 15*N <= 5*(12*D) ||| N <= 2*D :: fD }}, @lin{{ 15*N <= 5*(30*D) ||| N <= 2*D :: fD }}, @lin{{ 1590*D + 2*D + 15*N <= 66*(12*D) + 831*D ||| N <= 2*D :: fD }}, @lin{{ 1590*D + 2*D + 15*N <= 66*(30*D) + 0 ||| N <= 2*D :: fD }}, @lin{{ 663*D + (8*(12*D) + 831*D) <= 1590*D }}, @lin{{ 33*(30*D) + (8*(30*D) + (238*D + 0)) <= 1468*D }}, @lin{{ 1468*D + 121*D <= 1590*D }}, @lin{{ 12*D <= 12*D }}, @lin{{ 10*(12*D) <= 120*D }}, @lin{{ 4*(30*D) <= 120*D }}, @lin{{ 120*D <= 120*D }}, fq0, fg0, fn0, fq1, fg1, fn1, @lin{{ N <= 12*D ||| N <= 2*D :: fD }}, @lin{{ N <= 30*D ||| N <= 2*D :: fD }}, 5n, skI, @lin{{ 5*N <= 12*D ||| N <= 2*D :: fD }}, @lin{{ 5*N <= 30*D ||| N <= 2*D :: fD }}, fD, 0n, 0n, 0n, False{}, Ss.fresh(), quiet(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, M.Float{}, N, D, ew0, ew1), @lin{{ N <= 1468*D ||| N <= 2*D :: fD }}, e0, e1)

# ---- The claim ----

def end_sold(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(Nat.mul(Nat.mul(120n, Nat.mul(X, U)), g), Nat.add(Nat.mul(1590n, Nat.mul(X, U)), Nat.add(Nat.mul(6n, Nat.mul(120n, Nat.mul(X, U))), Nat.mul(238n, Nat.mul(X, U))))))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(22n, X))):
  +h1 = {(%Cl.left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))), Nat.add(Nat.mul(1590n, Nat.mul(X, U)), Nat.add(Nat.mul(6n, Nat.mul(120n, Nat.mul(X, U))), Nat.mul(238n, Nat.mul(X, U)))))); %Cl.out_of(120n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(_, Nat.add(Nat.mul(1590n, Nat.mul(X, U)), Nat.add(Nat.mul(6n, Nat.mul(120n, Nat.mul(X, U))), Nat.mul(238n, Nat.mul(X, U)))))); h) : T.Le(Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))), Nat.add(Nat.mul(1590n, Nat.mul(X, U)), Nat.add(Nat.mul(6n, Nat.mul(120n, Nat.mul(X, U))), Nat.mul(238n, Nat.mul(X, U))))))}
  +h2 = {A.le_of_eq(Nat.mul(2640n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(2640n, X)), Equal.trans(Nat, Nat.mul(2640n, Nat.mul(X, U)), Nat.mul(2640n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(2640n, X)), Equal.cong(Nat, Nat, z => Nat.mul(2640n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(2640n, U, X))) : T.Le(Nat.mul(2640n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(2640n, X)))}
  +h3 = {Cl.cancel_by(U, Nat.mul(120n, Nat.mul(a, t)), Nat.add(Nat.mul(120n, Nat.mul(X, g)), Nat.mul(2640n, X)), pos, Cl.sum_out(U, Nat.mul(120n, Nat.mul(X, g)), Nat.mul(2640n, X), Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))),
    @lin{{ l <= m + k ||| l <= m + (1590*xu + (6*(120*xu) + 238*xu)) :: h1 ||| 2640*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul(2640n, X)) ||| xu := Nat.mul(X, U) }})) : T.Le(Nat.mul(120n, Nat.mul(a, t)), Nat.add(Nat.mul(120n, Nat.mul(X, g)), Nat.mul(2640n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(22n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(22n, X)), Cl.cancel(119n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(22n, X)), @lin{{ 120*z <= 120*(y + 22*X) ||| 120*z <= 120*y + 2640*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(22n, X)), Nat.mul(a, t))))

def end_work(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(Nat.mul(Nat.mul(X, U), g), Nat.mul(1590n, Nat.mul(X, U))))) ->
    I.covers(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(1590n, X))):
  +g1 = {Equal.trans(Nat, Nat.mul(Nat.mul(X, U), g), Nat.mul(Nat.mul(U, X), g), Nat.mul(U, Nat.mul(X, g)), Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), A.mul_assoc(U, X, g)) : {Nat.mul(Nat.mul(X, U), g) == Nat.mul(U, Nat.mul(X, g)) : Nat}}
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.mul(Nat.mul(U, Nat.mul(120n, a)), t), Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(120n, a), U), Nat.mul(U, Nat.mul(120n, a)), A.mul_comm(Nat.mul(120n, a), U)), A.mul_assoc(U, Nat.mul(120n, a), t)) : {Nat.mul(Nat.mul(Nat.mul(120n, a), U), t) == Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)) : Nat}}
  +h1 = {(%l1 : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(1590n, Nat.mul(X, U)))); %g1 : T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(_, Nat.mul(1590n, Nat.mul(X, U)))); h) : T.Le(Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)), Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(1590n, Nat.mul(X, U))))}
  +h2 = {A.le_of_eq(Nat.mul(1590n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1590n, X)), Equal.trans(Nat, Nat.mul(1590n, Nat.mul(X, U)), Nat.mul(1590n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(1590n, X)), Equal.cong(Nat, Nat, z => Nat.mul(1590n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(1590n, U, X))) : T.Le(Nat.mul(1590n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1590n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, _), Nat.mul(1590n, X)))
  A.covers_of_le(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(1590n, X)), Cl.cancel_by(U, Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(1590n, X)), pos, Cl.sum_out(U, Nat.mul(X, g), Nat.mul(1590n, X), Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)),
    @lin{{ l <= m + k ||| l <= m + v :: h1 ||| v <= k :: h2 ||| l := Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)) ||| m := Nat.mul(U, Nat.mul(X, g)) ||| k := Nat.mul(U, Nat.mul(1590n, X)) ||| v := Nat.mul(1590n, Nat.mul(X, U)) }})))

def sold_at(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, +ra: R.Rate, +rb: R.Rate, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 1n}), +s0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, ca, cb, ra, rb, 0n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e0, Cl.sixty(d0)}, 0n)), +s1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, ca, cb, ra, rb, 0n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e1, Cl.sixty(d1)}, 0n))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+Cl.sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, ca, cb, ra, rb, 0n), Pw.state_of(Ss.fresh(), 0n, False{})))), Nat.mul(22n, 1n+Cl.sixty(p)))):
  +q0 = {Cl.turn(12n, 1n+Cl.sixty(p), 1n+Cl.sixty(d0), 1n+Cl.sixty(d1)) : {Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))) == Nat.mul(1n+Cl.sixty(d0), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1)))) : Nat}}
  +q1 = {(%Equal.sym(Nat, Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)), Nat.mul(1n+Cl.sixty(d1), 1n+Cl.sixty(d0)), A.mul_comm(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))) : {Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), _)) == Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))) : Nat}; Cl.turn(30n, 1n+Cl.sixty(p), 1n+Cl.sixty(d1), 1n+Cl.sixty(d0))) : {Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))) == Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))) : Nat}}
  +f = {slack_u(a, 1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)), slack(a, p, le)) : T.Le(Nat.mul(Nat.mul(120n, a), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))), Nat.mul(2n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))))}
  end_sold(a, 1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)), S.ticks(w), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, ca, cb, ra, rb, 0n), Pw.state_of(Ss.fresh(), 0n, False{})), Cl.above(Cl.sixty(d0), Cl.sixty(d1)),
    all_sold(w, rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, ca, cb, Nat.mul(Nat.mul(120n, a), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))), Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1))), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0))), e0, Cl.sixty(d0), e1, Cl.sixty(d1), ra, rb, f, A.le_of_eq(Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Nat.mul(1n+Cl.sixty(d0), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1)))), q0), A.le_of_eq(Nat.mul(1n+Cl.sixty(d0), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1)))), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Equal.sym(Nat, Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Nat.mul(1n+Cl.sixty(d0), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1)))), q0)), Cl.supply(120n, 10n, 12n, a, p, e0, d0, 1n+Cl.sixty(d1), h0, {==}), A.le_of_eq(Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))), q1), A.le_of_eq(Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Equal.sym(Nat, Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))), q1)), (%Equal.sym(Nat, Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)), Nat.mul(1n+Cl.sixty(d1), 1n+Cl.sixty(d0)), A.mul_comm(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))) : T.Le(Nat.mul(Nat.mul(120n, a), _), Nat.mul(e1, Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0))))); Cl.supply(120n, 4n, 30n, a, p, e1, d1, 1n+Cl.sixty(d0), h1, {==})), s0, s1))

def work_at(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, +ra: R.Rate, +rb: R.Rate, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 1n}), +s0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, ca, cb, ra, rb, 6n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e0, Cl.sixty(d0)}, 0n)), +s1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, ca, cb, ra, rb, 6n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e1, Cl.sixty(d1)}, 0n))) ->
    I.covers(Nat.mul(Nat.mul(120n, a), S.ticks(w)), Nat.add(Nat.mul(1n+Cl.sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, ca, cb, ra, rb, 6n), Pw.state_of(Ss.fresh(), 0n, False{})))), Nat.mul(1590n, 1n+Cl.sixty(p)))):
  +q0 = {Cl.turn(12n, 1n+Cl.sixty(p), 1n+Cl.sixty(d0), 1n+Cl.sixty(d1)) : {Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))) == Nat.mul(1n+Cl.sixty(d0), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1)))) : Nat}}
  +q1 = {(%Equal.sym(Nat, Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)), Nat.mul(1n+Cl.sixty(d1), 1n+Cl.sixty(d0)), A.mul_comm(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))) : {Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), _)) == Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))) : Nat}; Cl.turn(30n, 1n+Cl.sixty(p), 1n+Cl.sixty(d1), 1n+Cl.sixty(d0))) : {Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))) == Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))) : Nat}}
  +f = {slack_u(a, 1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)), slack(a, p, le)) : T.Le(Nat.mul(Nat.mul(120n, a), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))), Nat.mul(2n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))))}
  end_work(a, 1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)), S.ticks(w), L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, ca, cb, ra, rb, 6n), Pw.state_of(Ss.fresh(), 0n, False{})), Cl.above(Cl.sixty(d0), Cl.sixty(d1)),
    all_work(w, rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, ca, cb, Nat.mul(Nat.mul(120n, a), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))), Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1))), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0))), e0, Cl.sixty(d0), e1, Cl.sixty(d1), ra, rb, f, A.le_of_eq(Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Nat.mul(1n+Cl.sixty(d0), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1)))), q0), A.le_of_eq(Nat.mul(1n+Cl.sixty(d0), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1)))), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Equal.sym(Nat, Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Nat.mul(1n+Cl.sixty(d0), Nat.mul(12n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d1)))), q0)), Cl.supply(120n, 10n, 12n, a, p, e0, d0, 1n+Cl.sixty(d1), h0, {==}), A.le_of_eq(Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))), q1), A.le_of_eq(Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Equal.sym(Nat, Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)))), Nat.mul(1n+Cl.sixty(d1), Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0)))), q1)), (%Equal.sym(Nat, Nat.mul(1n+Cl.sixty(d0), 1n+Cl.sixty(d1)), Nat.mul(1n+Cl.sixty(d1), 1n+Cl.sixty(d0)), A.mul_comm(1n+Cl.sixty(d0), 1n+Cl.sixty(d1))) : T.Le(Nat.mul(Nat.mul(120n, a), _), Nat.mul(e1, Nat.mul(30n, Nat.mul(1n+Cl.sixty(p), 1n+Cl.sixty(d0))))); Cl.supply(120n, 4n, 30n, a, p, e1, d1, 1n+Cl.sixty(d0), h1, {==})), s0, s1))

def sales_by(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 1n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, ca, cb, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e0, Cl.sixty(d0)}, 0n)), M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, ca, cb, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e1, Cl.sixty(d1)}, 0n)))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+Cl.sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, ca, cb, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Pw.state_of(Ss.fresh(), 0n, False{})))), Nat.mul(22n, 1n+Cl.sixty(p)))):
  (s0, s1) = z
  sold_at(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, w, ca, cb, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), a, p, e0, d0, e1, d1, h0, h1, le, s0, s1)

def sales(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +l: B.Luck, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 1n})) ->
    L.sure_from(~G.report, R.Rate{a, Cl.sixty(p)}, 1n, [R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}], G.Live{Ru.plant(M.Nominal{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Pw.state_of(Ss.fresh(), 0n, False{})}):
  (Nat.mul(22n, 1n+Cl.sixty(p)), +w => fair => sales_by(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, w, Ss.codes_0(l), Ss.codes_1(l), c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le,
    Cl.two_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e0, Cl.sixty(d0)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e1, Cl.sixty(d1)}, 0n),
      R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}, w, Ru.plant(M.Nominal{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Pw.state_of(Ss.fresh(), 0n, False{}), {==}, {==}, fair)))

def toil_by(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 1n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, ca, cb, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e0, Cl.sixty(d0)}, 0n)), M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, ca, cb, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e1, Cl.sixty(d1)}, 0n)))) ->
    I.covers(Nat.mul(Nat.mul(120n, a), S.ticks(w)), Nat.add(Nat.mul(1n+Cl.sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, ca, cb, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Pw.state_of(Ss.fresh(), 0n, False{})))), Nat.mul(1590n, 1n+Cl.sixty(p)))):
  (s0, s1) = z
  work_at(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, w, ca, cb, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), a, p, e0, d0, e1, d1, h0, h1, le, s0, s1)

def toil(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +l: B.Luck, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 1n})) ->
    L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(120n, a), Cl.sixty(p)}, 1n, [R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}], G.Live{Ru.plant(M.Float{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Pw.state_of(Ss.fresh(), 0n, False{})}):
  (Nat.mul(1590n, 1n+Cl.sixty(p)), +w => fair => toil_by(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, w, Ss.codes_0(l), Ss.codes_1(l), c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le,
    Cl.two_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e0, Cl.sixty(d0)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Pw.state_of(Ss.fresh(), 0n, False{})), R.Rate{e1, Cl.sixty(d1)}, 0n),
      R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}, w, Ru.plant(M.Float{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Pw.state_of(Ss.fresh(), 0n, False{}), {==}, {==}, fair)))

# The 4x3: 12 tiles, cost 674.
def chosen() -> U.Print:
  U.Print{12n, 674n, Ss.p4x3(R.Rate{10n, 0n}, R.Rate{4n, 0n})}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.phase_fabric(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.phase_fabric(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.phase_fabric(), chosen(), rs, M.Nominal{}, l), U.begin(Rs.phase_fabric(), chosen(), rs, M.Float{}, l))

def held2(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), r: R.Rate, x0: R.Rate, x1: R.Rate, y0: R.Rate, y1: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 1n}), +h: Fits([x0, x1], r), +g: Fits([y0, y1], r)) -> Held([x0, x1], [y0, y1], r, l):
  match r x0 x1 y0 y1:
    case R.Rate{+a, +p} R.Rate{+c0, +b0} R.Rate{+c1, +b1} R.Rate{+e0, +d0} R.Rate{+e1, +d1}:
      (+g1, +g2) = g
      (+h0, +k0) = g1
      (+g3, +g4) = g2
      (+h1, +k1) = g3
      ((%Equal.sym(G.Live, G.init(G.Job{Rs.phase_fabric(), Ss.p4x3(R.Rate{c0, b0}, R.Rate{c1, b1}), M.Nominal{}, l}), G.Live{Ru.plant(M.Nominal{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Pw.state_of(Ss.fresh(), 0n, False{})}, Ss.begin_eq(M.Nominal{}, l, c0, b0, c1, b1)) : L.sure_from(~G.report, R.Rate{a, Cl.sixty(p)}, 1n, [R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}], _)
        sales(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, l, c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le)),
       ((%Equal.sym(G.Live, G.init(G.Job{Rs.phase_fabric(), Ss.p4x3(R.Rate{c0, b0}, R.Rate{c1, b1}), M.Float{}, l}), G.Live{Ru.plant(M.Float{}, True{}, Ss.codes_0(l), Ss.codes_1(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Pw.state_of(Ss.fresh(), 0n, False{})}, Ss.begin_eq(M.Float{}, l, c0, b0, c1, b1)) : L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(120n, a), Cl.sixty(p)}, 1n, [R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}], G.aim(6n, _))
        toil(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, l, c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le)), Unit{}))

def held.gs(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +x0: R.Rate, +x1: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 1n}), +h: Fits([x0, x1], r), +g: Fits(gs, r)) -> Held([x0, x1], gs, r, l):
  match gs:
    case Nil{}:
      Cl.no_way(Held([x0, x1], Nil{}, r, l), g)
    case Con{y0, Nil{}}:
      (+g1, +g2) = g
      Cl.no_way(Held([x0, x1], [y0], r, l), g2)
    case Con{y0, Con{y1, Con{z, more}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      Cl.no_way(Held([x0, x1], Con{y0, Con{y1, Con{z, more}}}, r, l), g4)
    case Con{y0, Con{y1, Nil{}}}:
      held2(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, r, x0, x1, y0, y1, l, le, h, g)

def held(+rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 35n, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 1n}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{}:
      Cl.no_way(Held(Nil{}, gs, r, l), h)
    case Con{x0, Nil{}}:
      (+h1, +h2) = h
      Cl.no_way(Held([x0], gs, r, l), h2)
    case Con{x0, Con{x1, Con{z, more}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      Cl.no_way(Held(Con{x0, Con{x1, Con{z, more}}}, gs, r, l), h4)
    case Con{x0, Con{x1, Nil{}}}:
      held.gs(rsI, rsO, okI, okO, upO, paI, iI, iO, jI, jO, skI, x0, x1, gs, r, l, le, h, g)
