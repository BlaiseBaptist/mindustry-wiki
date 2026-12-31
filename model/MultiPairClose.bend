import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./GenWetRecipes.bend as Ws
import ../Inventory.bend as I
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiClose.bend as Mc
import ./MultiDuoRounds.bend as Fe
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiPairRuns.bend as Ru
import ./MultiPairStart.bend as St
import ./MultiPairTick.bend as Tc
import ./MultiRows.bend as Ro
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# From the sum over ticks to the official claim (GenUp.AnyUp) for the 6x4 with two
# multi-presses; the two tables come in as arguments. As MultiClose.bend; written by
# explore/multi/gen_pair_close.py and fill.py.

# At most 22/3 a second keeps both presses busy at most 11/12 of the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{22n, 2n})) -> T.Le(Nat.mul(15n, a), Nat.mul(2n, 1n+Mc.sixty(p))):
  %Equal.sym(Nat, 1n+Mc.sixty(p), Nat.mul(60n, 1n+p), Mc.sixty_is(p)) : T.Le(Nat.mul(15n, a), Nat.mul(2n, _))
  +l = {(%A.mul_comm(a, 3n) : T.Le(_, Nat.mul(22n, 1n+p)); le) : T.Le(Nat.mul(3n, a), Nat.mul(22n, 1n+p))}
  T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{2n, T.Times{60n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{66n, T.V{1n}}, T.K{66n}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{22n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{22n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{66n, T.V{1n}}, T.K{66n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{22n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{22n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.Times{3n, T.V{0n}}, T.Times{22n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], (l, (l, (l, Unit{}))), {==}) : T.Le(Nat.mul(9n, a), Nat.add(Nat.mul(66n, p), 66n))}, (l, (l, Unit{}))), {==})

def full(+a: Nat, +X: Nat, +U: Nat, +h: T.Le(Nat.mul(15n, a), Nat.mul(2n, X))) -> T.Le(Nat.mul(Nat.mul(15n, a), U), Nat.mul(2n, Nat.mul(X, U))):
  %A.mul_assoc(2n, X, U) : T.Le(Nat.mul(Nat.mul(15n, a), U), _)
  A.mul_le_mul_r(Nat.mul(15n, a), Nat.mul(2n, X), U, h)

def nums(+N: Nat, +D: Nat, +hN: T.Le(N, Nat.mul(2n, D))) -> Tc.Nums(N, D, Nat.mul(10n, D), Nat.mul(15n, D), Nat.mul(360n, D)):
  (hN, (T.lin(T.Claim{T.V{0n}, T.Times{10n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], (hN, Unit{}), {==}), (T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{10n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{6n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], (hN, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(3n, N), Nat.mul(6n, D))}, (hN, (hN, Unit{}))), {==}), (T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{5n, T.Times{10n, T.V{1n}}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Times{26n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Times{26n, T.V{1n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Times{22n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Times{22n, T.V{1n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Times{18n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Times{18n, T.V{1n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Times{14n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Times{14n, T.V{1n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{10n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{10n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{6n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], (hN, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(3n, N), Nat.mul(6n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(5n, N), Nat.mul(10n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(7n, N), Nat.mul(14n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(9n, N), Nat.mul(18n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(11n, N), Nat.mul(22n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(13n, N), Nat.mul(26n, D))}, (hN, (hN, Unit{}))), {==}), (T.lin(T.Claim{T.Plus{T.Times{360n, T.V{0n}}, T.Plus{T.V{1n}, T.Times{15n, T.V{1n}}}}, T.Plus{T.Times{45n, T.Times{10n, T.V{0n}}}, T.K{0n}}}, [T.Claim{T.Times{15n, T.V{1n}}, T.Times{30n, T.V{0n}}}, T.Claim{T.Times{15n, T.V{1n}}, T.Times{30n, T.V{0n}}}], [D, N], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{30n, T.V{1n}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Times{26n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Times{26n, T.V{1n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Times{22n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Times{22n, T.V{1n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Times{18n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Times{18n, T.V{1n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Times{14n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Times{14n, T.V{1n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{10n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{10n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{6n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], (hN, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(3n, N), Nat.mul(6n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(5n, N), Nat.mul(10n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(7n, N), Nat.mul(14n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(9n, N), Nat.mul(18n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(11n, N), Nat.mul(22n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(13n, N), Nat.mul(26n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(15n, N), Nat.mul(30n, D))}, ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{30n, T.V{1n}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Times{26n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Times{26n, T.V{1n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Times{22n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Times{22n, T.V{1n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Times{18n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Times{18n, T.V{1n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Times{14n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Times{14n, T.V{1n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{10n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{10n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{6n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], (hN, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(3n, N), Nat.mul(6n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(5n, N), Nat.mul(10n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(7n, N), Nat.mul(14n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(9n, N), Nat.mul(18n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(11n, N), Nat.mul(22n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(13n, N), Nat.mul(26n, D))}, (hN, (hN, Unit{}))), {==}) : T.Le(Nat.mul(15n, N), Nat.mul(30n, D))}, Unit{})), {==}),
    (T.lin(T.Claim{T.Times{3n, T.Times{10n, T.V{0n}}}, T.Times{30n, T.V{0n}}}, [], [D], Unit{}, {==}), (T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Times{2n, T.Times{15n, T.V{0n}}}}, [], [D], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Times{22n, T.Times{10n, T.V{0n}}}, T.Plus{T.Times{8n, T.Times{10n, T.V{0n}}}, T.Plus{T.Times{60n, T.V{0n}}, T.K{0n}}}}, T.Times{360n, T.V{0n}}}, [], [D], Unit{}, {==}))))))))

def quiet(+tm: M.Timing, +na: +List<Nat>, +nb: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +N: Nat, +D: Nat, +V: Nat, +ew: Nat, +gn: Nat, +gp: Nat) -> Tc.Quiet(St.fresh(), tm, True{}, na, nb, 0n, rs, ro, N, D, Nat.mul(10n, D), V, Nat.mul(360n, D), ew, gn, gp, 0n):
  +o = {(0n, ((Ta.Ix{0n, 0n}, (iO, A.le_of_eq(Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, jO))), ({==}, ({==}, {==})))) : Ou.Out_b(St.belt(), ro, 0n, 0n)}
  (Mc.quiet_belt(rs, N, Nat.mul(10n, D), 0n, ew, Nat.add(Nat.mul(30n, D), Nat.mul(30n, D)), iI, jI), (({==}, {==}), ((o, o), (((Ck.wound_start(tm), {==}), (Ck.wound_start(tm), {==})), (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))), (A.zero_le(Nat.mul(360n, D)), A.zero_le(Nat.mul(5n, Nat.mul(10n, D)))))))))

def all_sold(+w: +List<S.Haul>, +tm: M.Timing, +na: +List<Nat>, +nb: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +N: Nat, +D: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +r0: R.Rate, +fq: T.Le(Nat.mul(10n, D), Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), Nat.mul(10n, D)), +fn: T.Le(N, Nat.mul(gn, ew)), +hN: T.Le(N, Nat.mul(2n, D)),
  +y: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(tm, True{}, na, nb, 0n, r0), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{gn, gp}, 0n))) -> T.Le(Nat.add(Nat.mul(N, S.ticks(w)), Nat.mul(0n, Nat.mul(15n, D))), Nat.add(Nat.mul(Nat.mul(15n, D), L.gained(~G.report, w, Ru.plant(tm, True{}, na, nb, 0n, r0), Tc.state_of(St.fresh(), 0n, False{}))), Nat.add(Nat.add(Nat.mul(30n, D), Nat.mul(30n, D)), Nat.add(Nat.mul(360n, D), Nat.mul(6n, Nat.mul(15n, D)))))):
  Ru.sells(w, tm, True{}, na, nb, 0n, rs, ro, N, D, Nat.mul(10n, D), Nat.mul(15n, D), Nat.mul(360n, D), ew, gn, gp, okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, nums(N, D, hN), r0, 0n, St.fresh(), 0n, False{}, T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Times{360n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [N, D], (hN, Unit{}), {==}), y, quiet(tm, na, nb, rs, ro, iI, jI, iO, jO, N, D, Nat.mul(15n, D), ew, gn, gp))

# ---- The claim ----

# U = 1 + Mc.sixty(d) and 15 are taken out of what the sum says.
def end_sold(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.add(Nat.mul(Nat.mul(Nat.mul(15n, a), U), t), Nat.mul(0n, Nat.mul(15n, Nat.mul(X, U)))), Nat.add(Nat.mul(Nat.mul(15n, Nat.mul(X, U)), g), Nat.add(Nat.add(Nat.mul(30n, Nat.mul(X, U)), Nat.mul(30n, Nat.mul(X, U))), Nat.add(Nat.mul(360n, Nat.mul(X, U)), Nat.mul(6n, Nat.mul(15n, Nat.mul(X, U)))))))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(34n, X))):
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(15n, a), U), t), Nat.mul(Nat.mul(15n, Nat.mul(a, U)), t), Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(15n, a), U), Nat.mul(15n, Nat.mul(a, U)), A.mul_assoc(15n, a, U)), Mc.out_of(15n, a, U, t)) : {Nat.mul(Nat.mul(Nat.mul(15n, a), U), t) == Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))) : Nat}}
  +k1 = {A.le_of_eq(Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), Nat.mul(Nat.mul(Nat.mul(15n, a), U), t), Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(15n, a), U), t), Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), l1)) : T.Le(Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), Nat.mul(Nat.mul(Nat.mul(15n, a), U), t))}
  +k2 = {A.le_of_eq(Nat.mul(Nat.mul(15n, Nat.mul(X, U)), g), Nat.mul(U, Nat.mul(15n, Nat.mul(X, g))), Mc.out_of(15n, X, U, g)) : T.Le(Nat.mul(Nat.mul(15n, Nat.mul(X, U)), g), Nat.mul(U, Nat.mul(15n, Nat.mul(X, g))))}
  +k3 = {A.le_of_eq(Nat.mul(510n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(510n, X)), Equal.trans(Nat, Nat.mul(510n, Nat.mul(X, U)), Nat.mul(510n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(510n, X)), Equal.cong(Nat, Nat, z => Nat.mul(510n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(510n, U, X))) : T.Le(Nat.mul(510n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(510n, X)))}
  +h3 = {Mc.cancel_by(U, Nat.mul(15n, Nat.mul(a, t)), Nat.add(Nat.mul(15n, Nat.mul(X, g)), Nat.mul(510n, X)), pos, Mc.sum_out(U, Nat.mul(15n, Nat.mul(X, g)), Nat.mul(510n, X), Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{510n, T.V{3n}}}}, T.Claim{T.Times{510n, T.V{3n}}, T.V{2n}}], [Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), Nat.mul(U, Nat.mul(15n, Nat.mul(X, g))), Nat.mul(U, Nat.mul(510n, X)), Nat.mul(X, U)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{510n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{3n}, T.K{0n}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Times{360n, T.V{2n}}, T.Times{6n, T.Times{15n, T.V{2n}}}}}}}, T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{4n}, T.V{1n}}], [Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), Nat.mul(U, Nat.mul(15n, Nat.mul(X, g))), Nat.mul(X, U), Nat.mul(Nat.mul(Nat.mul(15n, a), U), t), Nat.mul(Nat.mul(15n, Nat.mul(X, U)), g)], (h, (k1, (k2, Unit{}))), {==}) : T.Le(Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(15n, Nat.mul(X, g))), Nat.mul(510n, Nat.mul(X, U))))}, (k3, Unit{})), {==}))) : T.Le(Nat.mul(15n, Nat.mul(a, t)), Nat.add(Nat.mul(15n, Nat.mul(X, g)), Nat.mul(510n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(34n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(34n, X)), Mc.cancel(14n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(34n, X)), T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Times{15n, T.Plus{T.V{1n}, T.Times{34n, T.V{2n}}}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{510n, T.V{2n}}}}], [Nat.mul(a, t), Nat.mul(X, g), X], (h3, Unit{}), {==}), A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(34n, X)), Nat.mul(a, t))))

def sold_at(+w: +List<S.Haul>, +tm: M.Timing, +na: +List<Nat>, +nb: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +r0: R.Rate, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p))), +le: R.Le(R.Rate{a, p}, R.Rate{22n, 2n}), +y: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(tm, True{}, na, nb, 0n, r0), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e, Mc.sixty(d)}, 0n))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+Mc.sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(tm, True{}, na, nb, 0n, r0), Tc.state_of(St.fresh(), 0n, False{})))), Nat.mul(34n, 1n+Mc.sixty(p)))):
  +q = {Equal.trans(Nat, Nat.mul(10n, Nat.mul(1n+Mc.sixty(p), 1n+Mc.sixty(d))), Nat.mul(10n, Nat.mul(1n+Mc.sixty(d), 1n+Mc.sixty(p))), Nat.mul(1n+Mc.sixty(d), Nat.mul(10n, 1n+Mc.sixty(p))), Equal.cong(Nat, Nat, z => Nat.mul(10n, z), Nat.mul(1n+Mc.sixty(p), 1n+Mc.sixty(d)), Nat.mul(1n+Mc.sixty(d), 1n+Mc.sixty(p)), A.mul_comm(1n+Mc.sixty(p), 1n+Mc.sixty(d))), R.mul_left(10n, 1n+Mc.sixty(d), 1n+Mc.sixty(p))) :
    {Nat.mul(10n, Nat.mul(1n+Mc.sixty(p), 1n+Mc.sixty(d))) == Nat.mul(1n+Mc.sixty(d), Nat.mul(10n, 1n+Mc.sixty(p))) : Nat}}
  end_sold(a, 1n+Mc.sixty(p), 1n+Mc.sixty(d), S.ticks(w), L.gained(~G.report, w, Ru.plant(tm, True{}, na, nb, 0n, r0), Tc.state_of(St.fresh(), 0n, False{})), A.zero_le(Mc.sixty(d)),
    all_sold(w, tm, na, nb, rs, ro, okI, okN, iI, jI, okO, iO, jO, Nat.mul(Nat.mul(15n, a), 1n+Mc.sixty(d)), Nat.mul(1n+Mc.sixty(p), 1n+Mc.sixty(d)), Nat.mul(10n, 1n+Mc.sixty(p)), e, Mc.sixty(d), r0,
      A.le_of_eq(Nat.mul(10n, Nat.mul(1n+Mc.sixty(p), 1n+Mc.sixty(d))), Nat.mul(1n+Mc.sixty(d), Nat.mul(10n, 1n+Mc.sixty(p))), q),
      A.le_of_eq(Nat.mul(1n+Mc.sixty(d), Nat.mul(10n, 1n+Mc.sixty(p))), Nat.mul(10n, Nat.mul(1n+Mc.sixty(p), 1n+Mc.sixty(d))), Equal.sym(Nat, Nat.mul(10n, Nat.mul(1n+Mc.sixty(p), 1n+Mc.sixty(d))), Nat.mul(1n+Mc.sixty(d), Nat.mul(10n, 1n+Mc.sixty(p))), q)),
      Mc.enough(a, p, e, d, h), full(a, 1n+Mc.sixty(p), 1n+Mc.sixty(d), slack(a, p, le)), y))

def sales(+tm: M.Timing, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +l: B.Luck, +c0: Nat, +b0: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p))), +le: R.Le(R.Rate{a, p}, R.Rate{22n, 2n})) ->
    L.sure_from(~G.report, R.Rate{a, Mc.sixty(p)}, 1n, [R.Rate{e, Mc.sixty(d)}], G.Live{Ru.plant(tm, True{}, St.codes_of(l, 0n), St.codes_of(l, 1n), 0n, R.per_tick(R.Rate{c0, b0})), Tc.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(34n, 1n+Mc.sixty(p)), +w => fair => sold_at(w, tm, St.codes_of(l, 0n), St.codes_of(l, 1n), rs, ro, okI, okN, iI, jI, okO, iO, jO, R.per_tick(R.Rate{c0, b0}), a, p, e, d, h, le,
    Mc.one_settles(S.settles(L.seen(w, 0n, Ru.plant(tm, True{}, St.codes_of(l, 0n), St.codes_of(l, 1n), 0n, R.per_tick(R.Rate{c0, b0})), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e, Mc.sixty(d)}, 0n), R.Rate{e, Mc.sixty(d)}, w, Ru.plant(tm, True{}, St.codes_of(l, 0n), St.codes_of(l, 1n), 0n, R.per_tick(R.Rate{c0, b0})), Tc.state_of(St.fresh(), 0n, False{}), {==}, fair)))

# The 6x4 without its liquid router: 24 tiles, cost 566.
def chosen() -> U.Print:
  U.Print{24n, 566n, St.p6x4(R.Rate{11n, 0n})}

def Fits(+cs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), cs, Ws.graphite_with_water(), r, G.tiles_of(U.base_of(chosen())))

def Held(+cs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Ws.graphite_with_water(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Ws.graphite_with_water(), chosen(), cs, M.Nominal{}, l), U.begin(Ws.graphite_with_water(), chosen(), cs, M.Float{}, l))

def begins(+tm: M.Timing, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +l: B.Luck, +c0: Nat, +b0: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p))), +le: R.Le(R.Rate{a, p}, R.Rate{22n, 2n})) ->
    L.sure_from(~G.report, R.Rate{a, Mc.sixty(p)}, 1n, [R.Rate{e, Mc.sixty(d)}], G.init(G.Job{Ws.graphite_with_water(), St.p6x4(R.Rate{c0, b0}), tm, l})):
  %Equal.sym(G.Live, G.init(G.Job{Ws.graphite_with_water(), St.p6x4(R.Rate{c0, b0}), tm, l}), G.Live{Ru.plant(tm, True{}, St.codes_of(l, 0n), St.codes_of(l, 1n), 0n, R.per_tick(R.Rate{c0, b0})), Tc.state_of(St.fresh(), 0n, False{})}, St.begin_eq(tm, l, c0, b0)) : L.sure_from(~G.report, R.Rate{a, Mc.sixty(p)}, 1n, [R.Rate{e, Mc.sixty(d)}], _)
  sales(tm, rs, ro, okI, okN, iI, jI, okO, iO, jO, l, c0, b0, a, p, e, d, h, le)

def held1(+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, r: R.Rate, x0: R.Rate, y0: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{22n, 2n}), g: Fits([y0], r)) -> Held([x0], [y0], r, l):
  match r x0 y0:
    case R.Rate{+a, +p} R.Rate{+c0, +b0} R.Rate{+e, +d}:
      (g1, g2) = g
      (+h, k) = g1
      (begins(M.Nominal{}, rs, ro, okI, okN, iI, jI, okO, iO, jO, l, c0, b0, a, p, e, d, h, le), begins(M.Float{}, rs, ro, okI, okN, iI, jI, okO, iO, jO, l, c0, b0, a, p, e, d, h, le))

def held.gs(+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +x0: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{22n, 2n}), g: Fits(gs, r)) -> Held([x0], gs, r, l):
  match gs:
    case Nil{}:
      Mc.no_way(Held([x0], Nil{}, r, l), g)
    case Con{+y0, Con{+z, +more}}:
      (g1, g2) = g
      Mc.no_way(Held([x0], Con{y0, Con{z, more}}, r, l), g2)
    case Con{+y0, Nil{}}:
      held1(rs, ro, okI, okN, iI, jI, okO, iO, jO, r, x0, y0, l, le, g)

def held(+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, cs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{22n, 2n}), h: Fits(cs, r), g: Fits(gs, r)) -> Held(cs, gs, r, l):
  match cs:
    case Nil{}:
      Mc.no_way(Held(Nil{}, gs, r, l), h)
    case Con{+x0, Con{+z, +more}}:
      (h1, h2) = h
      Mc.no_way(Held(Con{x0, Con{z, more}}, gs, r, l), h2)
    case Con{+x0, Nil{}}:
      held.gs(rs, ro, okI, okN, iI, jI, okO, iO, jO, x0, gs, r, l, le, g)
