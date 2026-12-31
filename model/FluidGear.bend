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

# The belts of the three prints: how far an item gets in how many ticks.
# Written by explore/fluids/proof/pre.py from gear.src.

# ---- The belts ----

def quick_gear(+o1: U32, +gp: U32, +v: Nat, +s: U32, b: Fe.Belt(o1, gp, s, v, 5n, 12n), +low: T.Le(Nat.add(Nat.mul(7n, v), T.val(gp)), T.val(o1))) -> P.Gear(s, o1, gp, v, 13n, 6n):
  (((two, (caps, (st, sl))), (wide, more))) = b
  ((two, (caps, (st, A.le_trans(Nat.add(T.val(gp), 96n), Nat.mul(5n, v), Nat.mul(6n, v), sl, A.mul_le_mul_r(5n, 6n, v, {==}))))), (wide,
    (A.le_trans(Nat.add(T.val(gp), Nat.mul(7n, v)), Nat.add(Nat.mul(7n, v), T.val(gp)), T.val(o1), A.le_of_eq(Nat.add(T.val(gp), Nat.mul(7n, v)), Nat.add(Nat.mul(7n, v), T.val(gp)), A.add_comm(T.val(gp), Nat.mul(7n, v))), low), ({==}, {==}))))

def slow_gear(+o1: U32, +gp: U32, +v: Nat, +s: U32, b: Fe.Belt(o1, gp, s, v, 12n, 28n), +low: T.Le(Nat.add(Nat.mul(17n, v), T.val(gp)), T.val(o1))) -> P.Gear(s, o1, gp, v, 29n, 12n):
  ((speed, (wide, more))) = b
  (speed, (wide,
    (A.le_trans(Nat.add(T.val(gp), Nat.mul(17n, v)), Nat.add(Nat.mul(17n, v), T.val(gp)), T.val(o1), A.le_of_eq(Nat.add(T.val(gp), Nat.mul(17n, v)), Nat.add(Nat.mul(17n, v), T.val(gp)), A.add_comm(T.val(gp), Nat.mul(17n, v))), low), ({==}, {==}))))

def much_go(+q: Nat, +a2: Nat, +a4: Nat, +a8: Nat, +a16: Nat, +a17: Nat, +g: Nat, +w: Nat, +o: Nat, +x2: T.Le(Nat.add(q, q), a2), +x4: T.Le(Nat.add(a2, a2), a4), +x8: T.Le(Nat.add(a4, a4), a8), +x16: T.Le(Nat.add(a8, a8), a16), +x17: T.Le(Nat.add(a16, q), a17),
  +xw: T.Le(Nat.add(a17, g), w), +xo: T.Le(w, o)) -> T.Le(Nat.add(Nat.mul(17n, q), g), o):
  +y4 = {A.le_trans(Nat.mul(4n, q), Nat.add(a2, a2), a4, T.lin(T.Claim{T.Times{4n, T.V{0n}}, T.Plus{T.V{1n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.V{1n}}], [q, a2], (x2, (x2, Unit{})), {==}), x4) : T.Le(Nat.mul(4n, q), a4)}
  +y8 = {A.le_trans(Nat.mul(8n, q), Nat.add(a4, a4), a8, T.lin(T.Claim{T.Times{8n, T.V{0n}}, T.Plus{T.V{1n}, T.V{1n}}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{1n}}, T.Claim{T.Times{4n, T.V{0n}}, T.V{1n}}], [q, a4], (y4, (y4, Unit{})), {==}), x8) : T.Le(Nat.mul(8n, q), a8)}
  +y16 = {A.le_trans(Nat.mul(16n, q), Nat.add(a8, a8), a16, T.lin(T.Claim{T.Times{16n, T.V{0n}}, T.Plus{T.V{1n}, T.V{1n}}}, [T.Claim{T.Times{8n, T.V{0n}}, T.V{1n}}, T.Claim{T.Times{8n, T.V{0n}}, T.V{1n}}], [q, a8], (y8, (y8, Unit{})), {==}), x16) : T.Le(Nat.mul(16n, q), a16)}
  T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Times{16n, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{2n}}], [q, g, o, a16, a17, w], (y16, (x17, (xw, (xo, Unit{})))), {==})

def much_of(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a16: U32, +a17: U32, +g: U32, +w: U32, +o: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e16: {(a8 + a8 : U32) == a16 : U32}, +e17: {(a16 + q : U32) == a17 : U32}, +ew: {(a17 + g : U32) == w : U32},
  +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +t16: M.No(T.tall32(a16)), +t17: M.No(T.tall32(a17)), +tg: M.No(T.tall32(g)), +hw: T.Below(w, o)) -> T.Le(Nat.add(Nat.mul(17n, T.val(q)), T.val(g)), T.val(o)):
  much_go(T.val(q), T.val(a2), T.val(a4), T.val(a8), T.val(a16), T.val(a17), T.val(g), T.val(w), T.val(o), Fe.twice_low(q, a2, e2, tq), Fe.twice_low(a2, a4, e4, t2), Fe.twice_low(a4, a8, e8, t4), Fe.twice_low(a8, a16, e16, t8), Fe.once_low(a16, q, a17, e17, t16, tq), Fe.once_low(a17, g, w, ew, t17, tg), T.le_val(w, o, hw))

def slow_much() -> T.Le(Nat.add(Nat.mul(17n, T.val(18790450)), T.val(M.gap())), T.val(M.one())):
  much_of(18790450, 37580900, 75161800, 150323600, 300647200, 319437650, M.gap(), (319437650 + M.gap() : U32), M.one(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

# Steps that carry an item over the belt, and over a gap.
def far(z: C.Brew) -> Nat:
  match z:
    case C.Slag{}:
      13n
    case C.Oil{}:
      29n
    case C.Cryo{}:
      29n

def hop(z: C.Brew) -> Nat:
  match z:
    case C.Slag{}:
      6n
    case C.Oil{}:
      12n
    case C.Cryo{}:
      12n

# o1: a whole belt, gp: the gap between items, v: how far an item gets at least in
# a tick. They are kept closed: the checker would count such numbers one by one.
def Geared(+s: U32, +E: Nat, +h: Nat) -> Data:
  Sigma<&2, &2, U32, o1 => Sigma<&2, &2, U32, gp => Sigma<&2, &2, Nat, v => P.Gear(s, o1, gp, v, E, h)>>>

def close(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +g: P.Gear(s, o1, gp, v, E, h)) -> Geared(s, E, h):
  (o1, (gp, (v, g)))

def quick() -> Geared(43003360, 13n, 6n):
  close(43003360, M.one(), M.gap(), T.val(43003328), 13n, 6n, quick_gear(M.one(), M.gap(), T.val(43003328), 43003360, Fe.quick_belt(), Fe.quick_seven()))

def slow() -> Geared(18790482, 29n, 12n):
  close(18790482, M.one(), M.gap(), T.val(18790450), 29n, 12n, slow_gear(M.one(), M.gap(), T.val(18790450), 18790482, Fe.slow_belt(), slow_much()))

def belongs(+z: C.Brew, +s: U32, +E: Nat, +h: Nat, +es: {s == Md.speed(z) : U32}, +ee: {E == far(z) : Nat}, +eh: {h == hop(z) : Nat}, +g: Geared(s, E, h)) -> Geared(Md.speed(z), far(z), hop(z)):
  %es : Geared(_, far(z), hop(z))
  %ee : Geared(s, _, hop(z))
  %eh : Geared(s, E, _)
  g

def gear_of(z: C.Brew) -> Geared(Md.speed(z), far(z), hop(z)):
  match z:
    case C.Slag{}:
      belongs(C.Slag{}, 43003360, 13n, 6n, {==}, {==}, {==}, quick())
    case C.Oil{}:
      belongs(C.Oil{}, 18790482, 29n, 12n, {==}, {==}, {==}, slow())
    case C.Cryo{}:
      belongs(C.Cryo{}, 18790482, 29n, 12n, {==}, {==}, {==}, slow())

def sizes_of(z: C.Brew, +k: Nat) -> S.Sizes(k, C.span(z), far(z), hop(z)):
  match z:
    case C.Slag{}:
      ((T.lin(T.Claim{T.Times{6n, T.V{0n}}, T.Times{1n, T.Times{10n, T.V{0n}}}}, [], [k], Unit{}, {==}), T.lin(T.Claim{T.Times{1n, T.V{0n}}, T.Times{1n, T.Times{10n, T.V{0n}}}}, [], [k], Unit{}, {==})), (T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Times{8n, T.Times{10n, T.V{0n}}}}, [], [k], Unit{}, {==}), ({==}, {==})))
    case C.Oil{}:
      ((T.lin(T.Claim{T.Times{12n, T.V{0n}}, T.Times{1n, T.Times{20n, T.V{0n}}}}, [], [k], Unit{}, {==}), T.lin(T.Claim{T.Times{1n, T.V{0n}}, T.Times{1n, T.Times{20n, T.V{0n}}}}, [], [k], Unit{}, {==})), (T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.Times{8n, T.Times{20n, T.V{0n}}}}, [], [k], Unit{}, {==}), ({==}, {==})))
    case C.Cryo{}:
      ((T.lin(T.Claim{T.Times{12n, T.V{0n}}, T.Times{1n, T.Times{120n, T.V{0n}}}}, [], [k], Unit{}, {==}), T.lin(T.Claim{T.Times{1n, T.V{0n}}, T.Times{1n, T.Times{120n, T.V{0n}}}}, [], [k], Unit{}, {==})), (T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.Times{8n, T.Times{120n, T.V{0n}}}}, [], [k], Unit{}, {==}), ({==}, {==})))

