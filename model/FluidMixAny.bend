import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidAny.bend as An
import ./FluidClock.bend as C
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidDuoDay.bend as Dd
import ./FluidDuoAny.bend as Da
import ./FluidMixDusk.bend as Dk
import ./FluidOne.bend as P
import ./FluidSums.bend as F
import ./FluidTick.bend as Tk
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# All ticks of two mixers behind an overflow gate, for any arrivals that keep the guarantee.
# Written by explore/fluids/proof/pre.py from mixany.src.
#
# With floats a craft of the mixer takes 120 ticks or now and then one more, so left, the
# ticks a craft still takes at least, may be 0 while it goes on. Such a tick counts as work
# too. Then left is set back to 1 before the tick, and as much less was asked for before.

# ---- What the law counts ----

def two_tally(z: C.Brew, +p: U32, +q: U32, +p2: U32, +q2: U32, +e: {C.by_tick(z) == True{} : Bool}) -> {An.tally_turns(C.by_tick(z), [GL.Turn{P.maker(z), p}, GL.Turn{P.maker(z), q}], [GL.Turn{P.maker(z), p2}, GL.Turn{P.maker(z), q2}], P.name(z)) == Nat.add(P.seen(z, p, p2), P.seen(z, q, q2)) : Nat}:
  match z:
    case C.Slag{}:
      Empty.absurd({An.tally_turns(C.by_tick(C.Slag{}), [GL.Turn{P.maker(C.Slag{}), p}, GL.Turn{P.maker(C.Slag{}), q}], [GL.Turn{P.maker(C.Slag{}), p2}, GL.Turn{P.maker(C.Slag{}), q2}], P.name(C.Slag{})) == Nat.add(P.seen(C.Slag{}, p, p2), P.seen(C.Slag{}, q, q2)) : Nat}, A.false_true(e))
    case C.Oil{}:
      Empty.absurd({An.tally_turns(C.by_tick(C.Oil{}), [GL.Turn{P.maker(C.Oil{}), p}, GL.Turn{P.maker(C.Oil{}), q}], [GL.Turn{P.maker(C.Oil{}), p2}, GL.Turn{P.maker(C.Oil{}), q2}], P.name(C.Oil{})) == Nat.add(P.seen(C.Oil{}, p, p2), P.seen(C.Oil{}, q, q2)) : Nat}, A.false_true(e))
    case C.Cryo{}:
      Equal.cong(Nat, Nat, y => Nat.add(M.ones(C.one_step(C.Cryo{}, p, p2)), y), Nat.add(M.ones(C.one_step(C.Cryo{}, q, q2)), 0n), M.ones(C.one_step(C.Cryo{}, q, q2)), A.add_zero(M.ones(C.one_step(C.Cryo{}, q, q2))))

def tally_is(+z: C.Brew, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +l: Nat, +clock: Nat, +w: Bool, x: Dd.St, +lv: Nat, +now: Nat, +e: {C.by_tick(z) == True{} : Bool}) ->
    {An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), Dd.state(z, x, lv, now, True{}), P.name(z)) == Dk.seen(z, x, p, q) : Nat}:
  match x:
    case Dd.St{+a2, +b2, +p2, +q2, +r2, +low2, +n42, +n52, +tl2}:
      Equal.trans(Nat, An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), Dd.state(z, Dd.St{a2, b2, p2, q2, r2, low2, n42, n52, tl2}, lv, now, True{}), P.name(z)),
        An.tally_turns(C.by_tick(z), GL.turns(Du.cells(z, a, b, p, q, P.belt1(r, low, n4), n5)), GL.turns(Du.cells(z, a2, b2, p2, q2, P.belt1(r2, low2, n42), n52)), P.name(z)), Nat.add(P.seen(z, p, p2), P.seen(z, q, q2)),
        An.tally_of(C.by_tick(z), Du.cells(z, a, b, p, q, P.belt1(r, low, n4), n5), 0n <> 1n <> Du.list(tl), [l], clock, w, Du.cells(z, a2, b2, p2, q2, P.belt1(r2, low2, n42), n52), 0n <> 1n <> Du.list(tl2), [lv], now, True{}, P.name(z)),
        (%Equal.sym(+List<GL.Turn>, GL.turns(Du.cells(z, a, b, p, q, P.belt1(r, low, n4), n5)), [GL.Turn{P.maker(z), p}, GL.Turn{P.maker(z), q}], Da.turns_are(z, a, b, p, q, r, low, n4, n5)) : {An.tally_turns(C.by_tick(z), _, GL.turns(Du.cells(z, a2, b2, p2, q2, P.belt1(r2, low2, n42), n52)), P.name(z)) == Nat.add(P.seen(z, p, p2), P.seen(z, q, q2)) : Nat}
          (%Equal.sym(+List<GL.Turn>, GL.turns(Du.cells(z, a2, b2, p2, q2, P.belt1(r2, low2, n42), n52)), [GL.Turn{P.maker(z), p2}, GL.Turn{P.maker(z), q2}], Da.turns_are(z, a2, b2, p2, q2, r2, low2, n42, n52)) : {An.tally_turns(C.by_tick(z), [GL.Turn{P.maker(z), p}, GL.Turn{P.maker(z), q}], _, P.name(z)) == Nat.add(P.seen(z, p, p2), P.seen(z, q, q2)) : Nat}
            two_tally(z, p, q, p2, q2, e))))

# ---- Less was asked for before ----

def sub_up(+x: Nat, +y: Nat, h: {Nat.sub(x, y) == 0n : Nat} | {Nat.add(Nat.sub(x, y), y) == x : Nat}) -> {Nat.sub(x, y) == 0n : Nat} | {Nat.add(Nat.sub(x, y), 1n+y) == 1n+x : Nat}:
  match h:
    case Inl{e}:
      Inl{e}
    case Inr{e}:
      Inr{Equal.trans(Nat, Nat.add(Nat.sub(x, y), 1n+y), 1n+Nat.add(Nat.sub(x, y), y), 1n+x, A.add_succ(Nat.sub(x, y), y), Equal.cong(Nat, Nat, z => 1n+z, Nat.add(Nat.sub(x, y), y), x, e))}

def sub_two(a: Nat, b: Nat) -> {Nat.sub(a, b) == 0n : Nat} | {Nat.add(Nat.sub(a, b), b) == a : Nat}:
  match a b:
    case 0n b:
      Inl{{==}}
    case 1n++x 0n:
      Inr{A.add_zero(1n+x)}
    case 1n++x 1n++y:
      sub_up(x, y, sub_two(x, y))

def sub_less(a: Nat, b: Nat) -> T.Le(Nat.sub(a, b), a):
  match a b:
    case 0n b:
      {==}
    case 1n++x 0n:
      A.le_refl(1n+x)
    case 1n++x 1n++y:
      A.le_trans(Nat.sub(x, y), x, 1n+x, sub_less(x, y), A.le_succ(x))

# One tick to go at least.
def up(left: Nat) -> Nat:
  match left:
    case 0n:
      1n
    case 1n+x:
      1n+x

def down(left: Nat, +base: Nat, +k: Nat) -> Nat:
  match left:
    case 0n:
      Nat.sub(base, k)
    case 1n+x:
      base

def up_some(left: Nat) -> T.Le(1n, up(left)):
  match left:
    case 0n:
      {==}
    case 1n+x:
      A.zero_le(x)

def up_short(left: Nat, +c: Nat, +one: T.Le(1n, c), +o: T.Le(left, c)) -> T.Le(up(left), c):
  match left:
    case 0n:
      one
    case 1n+x:
      o

def down_less(left: Nat, +base: Nat, +k: Nat) -> T.Le(down(left, base, k), base):
  match left:
    case 0n:
      sub_less(base, k)
    case 1n+x:
      A.le_refl(base)

def calm_up(t: Bool, +z: C.Brew, +p: U32, h: C.Left(t, z, 0n, p)) -> C.Left(t, z, 1n, p):
  match t:
    case False{}:
      (a, b) = h
      Empty.absurd(C.Left(False{}, z, 1n, p), M.clash(a))
    case True{}:
      Unit{}

def up_wound(left: Nat, +z: C.Brew, +p: U32, w: C.Wound(z, left, p)) -> C.Wound(z, up(left), p):
  match left:
    case 0n:
      (a, b) = w
      (a, calm_up(C.by_tick(z), z, p, b))
    case 1n+x:
      w

def off_if(+base: Nat, +k: Nat, +d: Nat, +oth: Nat, +top: Nat, +j: T.Le(Nat.add(base, Nat.add(0n, oth)), top), +o2: T.Le(Nat.add(k, oth), top), or: {d == 0n : Nat} | {Nat.add(d, k) == base : Nat}) -> T.Le(Nat.add(d, Nat.add(Nat.add(k, 0n), oth)), top):
  match or:
    case Inl{e}:
      %Equal.sym(Nat, d, 0n, e) : T.Le(Nat.add(_, Nat.add(Nat.add(k, 0n), oth)), top)
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [k, oth, top], (o2, Unit{}), {==})
    case Inr{e}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.V{4n}, T.Plus{T.K{0n}, T.V{2n}}}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}], [d, k, oth, top, base], (j, (A.le_of_eq(Nat.add(d, k), base, e), Unit{})), {==})

# The balance stands.
def down_near(left: Nat, +k: Nat, +q: Nat, +base: Nat, +n: Nat, +lefu: Nat, +kq: T.Le(k, q), +lq: T.Le(Nat.mul(lefu, k), q), +j: S.Near(k, q, base, n, left, lefu)) -> S.Near(k, q, down(left, base, k), n, up(left), lefu):
  match left:
    case 0n:
      off_if(base, k, Nat.sub(base, k), Nat.mul(lefu, k), Nat.add(Nat.mul(n, q), Nat.mul(24n, q)), j, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{24n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{3n}}], [k, Nat.mul(lefu, k), Nat.mul(n, q), q], (kq, (lq, Unit{})), {==}), sub_two(base, k))
    case 1n+x:
      j

def near_swap(+k: Nat, +q: Nat, +base: Nat, +n: Nat, +left: Nat, +lefu: Nat, +j: S.Near(k, q, base, n, left, lefu)) -> S.Near(k, q, base, n, lefu, left):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Times{24n, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Plus{T.V{3n}, T.Times{24n, T.V{4n}}}}], [base, Nat.mul(lefu, k), Nat.mul(left, k), Nat.mul(n, q), q], (j, Unit{}), {==})

# What was taken off comes back as the tick to go.
def down_back(left: Nat, +k: Nat, +base: Nat) -> T.Le(Nat.add(base, Nat.mul(left, k)), Nat.add(down(left, base, k), Nat.mul(up(left), k))):
  match left:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [base, Nat.sub(base, k), k], (An.sub_most(base, k, A.le_or_gt(k, base)), Unit{}), {==})
    case 1n+x:
      A.le_refl(Nat.add(base, Nat.mul(1n+x, k)))

def here_down(+q: Nat, +base: Nat, +b1: Nat, +all: Nat, +g: Nat, +o: T.Le(b1, base), +h: S.Here(q, base, all, g)) -> S.Here(q, b1, all, g):
  A.le_trans(b1, base, Nat.add(Nat.mul(all, q), g), o, h)

def due_down(+k: Nat, +q: Nat, +base: Nat, +b1: Nat, +tot: Nat, +e: Nat, +o: T.Le(b1, base), +h: S.Due(k, q, base, tot, e)) -> S.Due(k, q, b1, tot, e):
  A.le_trans(Nat.add(b1, Nat.mul(e, Nat.mul(2n, k))), Nat.add(base, Nat.mul(e, Nat.mul(2n, k))), Nat.add(Nat.mul(tot, q), Nat.mul(6n, q)), A.add_le_add(b1, base, Nat.mul(e, Nat.mul(2n, k)), Nat.mul(e, Nat.mul(2n, k)), o, A.le_refl(Nat.mul(e, Nat.mul(2n, k)))), h)

def enter_down(l: Nat, +k: Nat, +q: Nat, +base: Nat, +b1: Nat, +tot: Nat, +E: Nat, +o: T.Le(b1, base), h: S.Enter(l, k, q, base, tot, E)) -> S.Enter(l, k, q, b1, tot, E):
  match l:
    case 0n:
      Unit{}
    case 1n+r:
      due_down(k, q, base, b1, tot, E, o, h)

def dues_down(row: F.Row, +k: Nat, +q: Nat, +base: Nat, +b1: Nat, +tot: Nat, +o: T.Le(b1, base), h: S.Dues(row, k, q, base, tot)) -> S.Dues(row, k, q, b1, tot):
  match row:
    case F.W0{}:
      Unit{}
    case F.W1{+e}:
      due_down(k, q, base, b1, tot, e, o, h)
    case F.W2{+e, +f}:
      (a, b) = h
      (due_down(k, q, base, b1, tot, e, o, a), due_down(k, q, base, b1, 1n+tot, f, o, b))
    case F.W3{+e, +f, +i}:
      (a, (b, c)) = h
      (due_down(k, q, base, b1, tot, e, o, a), (due_down(k, q, base, b1, 1n+tot, f, o, b), due_down(k, q, base, b1, 2n+tot, i, o, c)))

def cold_down(w: Bool, +base: Nat, +b1: Nat, +o: T.Le(b1, base), h: Dd.Cold(w, base)) -> Dd.Cold(w, b1):
  match w:
    case True{}:
      Unit{}
    case False{}:
      A.le_zero(b1, (%h : T.Le(b1, _); o))

# Both crafts have a tick to go.
def lift_all(+z: C.Brew, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +w: Bool, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +left: Nat, +lefu: Nat, +row: F.Row, +m: Nat, +one: T.Le(1n, C.span(z)), +kq: T.Le(k, Nat.mul(C.span(z), k)),
  +near: S.Near(k, Nat.mul(C.span(z), k), base, m, left, lefu), +here: S.Here(Nat.mul(C.span(z), k), base, Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), m))), g), +en: S.Enter(l, k, Nat.mul(C.span(z), k), base, S.on(row, Nat.add(Nat.add(a, b), m)), E), +dues: S.Dues(row, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), m)), +spaced: S.Spaced(row, h), +rid: P.Rides(o1, v, r, row, low),
  +sa: T.Le(left, C.span(z)), +sb: T.Le(lefu, C.span(z)), +wa: C.Wound(z, left, p), +wb: C.Wound(z, lefu, q), +tens: M.Both(T.Le(a, 10n), T.Le(b, 10n)), +cold: Dd.Cold(w, base), +five: T.Le(l, 5n), +aw: Du.Awake(tl, P.nap1(r, n4))) -> Dd.Good(z, o1, v, E, h, k, g, l, down(lefu, down(left, base, k), k), w, Dd.St{a, b, p, q, r, low, n4, n5, tl}, Dd.Gh{up(left), up(lefu), m, row}):
  +o = {A.le_trans(down(lefu, down(left, base, k), k), down(left, base, k), base, down_less(lefu, down(left, base, k), k), down_less(left, base, k)) : T.Le(down(lefu, down(left, base, k), k), base)}
  +s1 = {up_short(left, C.span(z), one, sa) : T.Le(up(left), C.span(z))}
  +n1 = {down_near(left, k, Nat.mul(C.span(z), k), base, m, lefu, kq, A.mul_le_mul_r(lefu, C.span(z), k, sb), near) : S.Near(k, Nat.mul(C.span(z), k), down(left, base, k), m, up(left), lefu)}
  +n2 = {near_swap(k, Nat.mul(C.span(z), k), down(lefu, down(left, base, k), k), m, up(lefu), up(left), down_near(lefu, k, Nat.mul(C.span(z), k), down(left, base, k), m, up(left), kq, A.mul_le_mul_r(up(left), C.span(z), k, s1), near_swap(k, Nat.mul(C.span(z), k), down(left, base, k), m, up(left), lefu, n1))) : S.Near(k, Nat.mul(C.span(z), k), down(lefu, down(left, base, k), k), m, up(left), up(lefu))}
  (((n2, here_down(Nat.mul(C.span(z), k), base, down(lefu, down(left, base, k), k), Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), m))), g, o, here)), enter_down(l, k, Nat.mul(C.span(z), k), base, down(lefu, down(left, base, k), k), S.on(row, Nat.add(Nat.add(a, b), m)), E, o, en)),
    (((dues_down(row, k, Nat.mul(C.span(z), k), base, down(lefu, down(left, base, k), k), Nat.add(Nat.add(a, b), m), o, dues), spaced), rid), ((((s1, up_short(lefu, C.span(z), one, sb)), (up_wound(left, z, p, wa), up_wound(lefu, z, q, wb))), tens), ((cold_down(w, base, down(lefu, down(left, base, k), k), o, cold), five), aw))))

def lifted(+z: C.Brew, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +w: Bool, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +left: Nat, +lefu: Nat, +row: F.Row, +m: Nat, +one: T.Le(1n, C.span(z)), +kq: T.Le(k, Nat.mul(C.span(z), k)),
  fit: Dd.Good(z, o1, v, E, h, k, g, l, base, w, Dd.St{a, b, p, q, r, low, n4, n5, tl}, Dd.Gh{left, lefu, m, row})) -> Dd.Good(z, o1, v, E, h, k, g, l, down(lefu, down(left, base, k), k), w, Dd.St{a, b, p, q, r, low, n4, n5, tl}, Dd.Gh{up(left), up(lefu), m, row}):
  (((near, here), en), (((dues, spaced), rid), ((((sa, sb), (wa, wb)), tens), ((cold, five), aw)))) = fit
  lift_all(z, o1, v, E, h, k, g, l, base, w, a, b, p, q, r, low, n4, n5, tl, left, lefu, row, m, one, kq, near, here, en, dues, spaced, rid, sa, sb, wa, wb, tens, cold, five, aw)

# ---- One tick after another ----


# What ticks more ask for, the ticks counted in them (cts) are worth, but for 24 crafts.
def Owes(+k: Nat, +qq: Nat, +x: Nat, +base: Nat, +ticks: Nat, +cts: Nat, y: Dd.Gh) -> Data:
  match y:
    case Dd.Gh{left, lefu, m, row}:
      T.Le(Nat.add(base, Nat.add(Nat.mul(ticks, x), Nat.add(Nat.mul(left, k), Nat.mul(lefu, k)))), Nat.add(Nat.mul(cts, k), Nat.add(Nat.mul(m, qq), Nat.mul(24n, qq))))

def owes_up(+k: Nat, +qq: Nat, +x: Nat, +base: Nat, +ticks: Nat, +cts: Nat, +left: Nat, +lefu: Nat, +m: Nat, +row: F.Row, +o: Owes(k, qq, x, down(lefu, down(left, base, k), k), ticks, cts, Dd.Gh{up(left), up(lefu), m, row})) -> Owes(k, qq, x, base, ticks, cts, Dd.Gh{left, lefu, m, row}):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Times{24n, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Times{24n, T.V{6n}}}}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{10n}, T.V{8n}}}, T.Claim{T.Plus{T.V{10n}, T.V{3n}}, T.Plus{T.V{7n}, T.V{9n}}}], [base, Nat.mul(ticks, x), Nat.mul(left, k), Nat.mul(lefu, k), Nat.mul(cts, k), Nat.mul(m, qq), qq, down(lefu, down(left, base, k), k), Nat.mul(up(left), k), Nat.mul(up(lefu), k), down(left, base, k)], (o, (down_back(left, k, base), (down_back(lefu, k, down(left, base, k)), Unit{}))), {==})

def big_is(+k: Nat, +c: Nat, +m2: Nat, +left: Nat, +lefu: Nat) -> {Nat.mul(Nat.add(Nat.mul(m2, c), Nat.add(left, lefu)), k) == Nat.add(Nat.mul(m2, Nat.mul(c, k)), Nat.add(Nat.mul(left, k), Nat.mul(lefu, k))) : Nat}:
  %A.mul_assoc(m2, c, k) : {Nat.mul(Nat.add(Nat.mul(m2, c), Nat.add(left, lefu)), k) == Nat.add(_, Nat.add(Nat.mul(left, k), Nat.mul(lefu, k))) : Nat}
  %A.add_mul(left, lefu, k) : {Nat.mul(Nat.add(Nat.mul(m2, c), Nat.add(left, lefu)), k) == Nat.add(Nat.mul(Nat.mul(m2, c), k), _) : Nat}
  A.add_mul(Nat.mul(m2, c), Nat.add(left, lefu), k)

def bag_most(+k: Nat, +c: Nat, +m: Nat, +left2: Nat, +lefu2: Nat, +seen: Nat) -> T.Le(Nat.mul(Nat.add(Nat.add(Nat.mul(m, c), Nat.add(left2, lefu2)), seen), k), Nat.add(Nat.add(Nat.mul(m, Nat.mul(c, k)), Nat.add(Nat.mul(left2, k), Nat.mul(lefu2, k))), Nat.mul(seen, k))):
  %big_is(k, c, m, left2, lefu2) : T.Le(Nat.mul(Nat.add(Nat.add(Nat.mul(m, c), Nat.add(left2, lefu2)), seen), k), Nat.add(_, Nat.mul(seen, k)))
  %A.add_mul(Nat.add(Nat.mul(m, c), Nat.add(left2, lefu2)), seen, k) : T.Le(Nat.mul(Nat.add(Nat.add(Nat.mul(m, c), Nat.add(left2, lefu2)), seen), k), _)
  A.le_refl(Nat.mul(Nat.add(Nat.add(Nat.mul(m, c), Nat.add(left2, lefu2)), seen), k))

def owes_on(+k: Nat, +c: Nat, +x: Nat, +base: Nat, +ticks: Nat, +cts: Nat, +seen: Nat, +left: Nat, +lefu: Nat, +m: Nat, +row: F.Row, y2: Dd.Gh, o: Owes(k, Nat.mul(c, k), x, Nat.add(base, x), ticks, cts, y2), paid: Dk.Paid(c, y2, m, left, lefu, seen)) ->
    Owes(k, Nat.mul(c, k), x, base, 1n+ticks, Nat.add(seen, cts), Dd.Gh{left, lefu, m, row}):
  match y2:
    case Dd.Gh{+left2, +lefu2, +m2, +row2}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Times{24n, T.V{7n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Plus{T.V{10n}, T.Plus{T.V{11n}, T.Times{24n, T.V{7n}}}}}, T.Claim{T.Plus{T.V{11n}, T.Plus{T.V{3n}, T.V{4n}}}, T.V{12n}}, T.Claim{T.V{12n}, T.V{13n}}, T.Claim{T.V{13n}, T.Plus{T.Plus{T.V{6n}, T.Plus{T.V{8n}, T.V{9n}}}, T.V{14n}}}, T.Claim{T.Plus{T.V{14n}, T.V{10n}}, T.V{5n}}], [base, x, Nat.mul(ticks, x), Nat.mul(left, k), Nat.mul(lefu, k), Nat.mul(Nat.add(seen, cts), k), Nat.mul(m, Nat.mul(c, k)), Nat.mul(c, k), Nat.mul(left2, k), Nat.mul(lefu2, k), Nat.mul(cts, k), Nat.mul(m2, Nat.mul(c, k)), Nat.mul(Nat.add(Nat.mul(m2, c), Nat.add(left, lefu)), k), Nat.mul(Nat.add(Nat.add(Nat.mul(m, c), Nat.add(left2, lefu2)), seen), k), Nat.mul(seen, k)], (o, (A.le_of_eq(Nat.add(Nat.mul(m2, Nat.mul(c, k)), Nat.add(Nat.mul(left, k), Nat.mul(lefu, k))), Nat.mul(Nat.add(Nat.mul(m2, c), Nat.add(left, lefu)), k), Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(m2, c), Nat.add(left, lefu)), k), Nat.add(Nat.mul(m2, Nat.mul(c, k)), Nat.add(Nat.mul(left, k), Nat.mul(lefu, k))), big_is(k, c, m2, left, lefu))), (A.mul_le_mul_r(Nat.add(Nat.mul(m2, c), Nat.add(left, lefu)), Nat.add(Nat.add(Nat.mul(m, c), Nat.add(left2, lefu2)), seen), k, paid), (bag_most(k, c, m, left2, lefu2, seen), (A.le_of_eq(Nat.add(Nat.mul(seen, k), Nat.mul(cts, k)), Nat.mul(Nat.add(seen, cts), k), Equal.sym(Nat, Nat.mul(Nat.add(seen, cts), k), Nat.add(Nat.mul(seen, k), Nat.mul(cts, k)), A.add_mul(seen, cts, k))), Unit{}))))), {==})

# ---- All later ticks ----

def k_of(+k: Nat, +ct: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, fits: Da.Fits(k, ct, c, n, p1, x)) -> T.Le(k, Nat.mul(ct, k)):
  (two, more) = fits
  (hx, hc) = two
  hc

# All later ticks, from any state that fits.
def morning(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +o: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +left: Nat, +lefu: Nat, +row: F.Row, +m: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +l: Nat, +clock: Nat, +w: Bool, +nt: {C.by_tick(z) == True{} : Bool}, +lv: Nat, +now: Nat, +x2: Dd.St, +y2: Dd.Gh, +re: G.After, +ere: {G.After{Dd.state(z, x2, lv, now, True{}), 0n} == re : G.After},
  +good: Dd.Good(z, o1, v, E, h, k, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, o, gg))), lv, Nat.add(base, x), True{}, x2, y2), +ct: Dk.Paid(C.span(z), y2, m, left, lefu, Dk.seen(z, x2, p, q)),
  +hs: Da.Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, Da.then_state(z, ws, vs, o, re)), then: @+x2:Dd.St -> @+y2:Dd.Gh -> @+l:Nat -> @+clock:Nat -> @+gg:Nat -> @+base:Nat -> @+low:T.Le(gg, p1) -> @+fit:Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, True{}, x2, y2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, Da.plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), R.Rate{n, p1}, gg)) -> Owes(k, Nat.mul(C.span(z), k), x, base, Any.ticks(rest), An.counts(rest, z, Da.plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), y2)) -> Owes(k, Nat.mul(C.span(z), k), x, base, 1n+Any.ticks(rest), Nat.add(An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), Da.then_state(z, ws, vs, o, re), P.name(z)), An.counts(rest, z, Da.plant(z, ws, vs, rt), Da.then_state(z, ws, vs, o, re))), Dd.Gh{left, lefu, m, row}):
  match x2:
    case Dd.St{+a2, +b2, +p2, +q2, +r2, +low2, +n42, +n52, +tl2}:
      +x3 = {Dd.St{a2, b2, p2, q2, r2, low2, n42, n52, tl2} : Dd.St}
      +sn = {Dd.state(z, x3, lv, now, True{}) : G.State}
      +gn = {Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, o, gg) : Nat}
      +hs2 = {(%Equal.sym(G.After, G.After{sn, 0n}, re, ere) : Da.Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, Da.then_state(z, ws, vs, o, _)); hs) : Da.Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, sn)}
      %ere : Owes(k, Nat.mul(C.span(z), k), x, base, 1n+Any.ticks(rest), Nat.add(An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), Da.then_state(z, ws, vs, o, _), P.name(z)), An.counts(rest, z, Da.plant(z, ws, vs, rt), Da.then_state(z, ws, vs, o, _))), Dd.Gh{left, lefu, m, row})
      %Equal.sym(Nat, An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), sn, P.name(z)), Dk.seen(z, x3, p, q), tally_is(z, a, b, p, q, r, low, n4, n5, tl, l, clock, w, x3, lv, now, nt)) : Owes(k, Nat.mul(C.span(z), k), x, base, 1n+Any.ticks(rest), Nat.add(_, An.counts(rest, z, Da.plant(z, ws, vs, rt), sn)), Dd.Gh{left, lefu, m, row})
      owes_on(k, C.span(z), x, base, Any.ticks(rest), An.counts(rest, z, Da.plant(z, ws, vs, rt), sn), Dk.seen(z, x3, p, q), left, lefu, m, row, y2,
        then(x3, y2, lv, now, gn, Nat.add(base, x),
          M.left(Nat.is_le(gn, p1), Any.settles(GL.seen(rest, 0n, Da.plant(z, ws, vs, rt), sn), R.Rate{n, p1}, gn), hs2),
          (%An.kept_owed(Nat.is_le(5n, lv), c, n, p1, o, gg) : Dd.Good(z, o1, v, E, h, k, _, lv, Nat.add(base, x), True{}, x3, y2); good),
          M.right(Nat.is_le(gn, p1), Any.settles(GL.seen(rest, 0n, Da.plant(z, ws, vs, rt), sn), R.Rate{n, p1}, gn), hs2)), ct)

def evening(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +o: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +left: Nat, +lefu: Nat, +row: F.Row, +m: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +l: Nat, +clock: Nat, +w: Bool, +nt: {C.by_tick(z) == True{} : Bool}, +now: Nat, +re: G.After, ev: Dk.Dusk(z, o1, gp, v, E, h, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, o, gg)), Nat.add(base, x), m, left, lefu, p, q, now, re), +hs: Da.Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, Da.then_state(z, ws, vs, o, re)), then: @+x2:Dd.St -> @+y2:Dd.Gh -> @+l:Nat -> @+clock:Nat -> @+gg:Nat -> @+base:Nat -> @+low:T.Le(gg, p1) -> @+fit:Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, True{}, x2, y2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, Da.plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), R.Rate{n, p1}, gg)) -> Owes(k, Nat.mul(C.span(z), k), x, base, Any.ticks(rest), An.counts(rest, z, Da.plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), y2)) -> Owes(k, Nat.mul(C.span(z), k), x, base, 1n+Any.ticks(rest), Nat.add(An.tally_as(C.by_tick(z), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w), Da.then_state(z, ws, vs, o, re), P.name(z)), An.counts(rest, z, Da.plant(z, ws, vs, rt), Da.then_state(z, ws, vs, o, re))), Dd.Gh{left, lefu, m, row}):
  (+lv, e1) = ev
  (+x2, e2) = e1
  (+y2, e3) = e2
  (+its, more) = e3
  (+good, ct) = more
  morning(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, o, gg, rest, base, left, lefu, row, m, a, b, p, q, r, low, n4, n5, tl, l, clock, w, nt, lv, now, x2, y2, re, Equal.sym(G.After, re, G.After{Dd.state(z, x2, lv, now, True{}), 0n}, its), good, ct, hs, then)

def stop(+z: C.Brew, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +g: Nat, +l: Nat, +x: Nat, +base: Nat, +w: Bool, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +left: Nat, +lefu: Nat, +row: F.Row, +m: Nat, fit: Dd.Good(z, o1, v, E, h, k, g, l, base, w, Dd.St{a, b, p, q, r, low, n4, n5, tl}, Dd.Gh{left, lefu, m, row})) -> Owes(k, Nat.mul(C.span(z), k), x, base, 0n, 0n, Dd.Gh{left, lefu, m, row}):
  (((near, here), en), more) = fit
  near

def day(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +i: Any.Haul, +rest: +List<Any.Haul>, +gg: Nat, +base: Nat, +m: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +r: P.Ride, +low: U32, +n4: Nat, +n5: Nat, +tl: Du.Tail, +left: Nat, +lefu: Nat, +row: F.Row, +l: Nat, +clock: Nat, +w: Bool, +nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu), +fits: Da.Fits(k, C.span(z), c, n, p1, x), +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +low1: T.Le(gg, p1),
  +fit: Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, w, Dd.St{a, b, p, q, r, low, n4, n5, tl}, Dd.Gh{left, lefu, m, row}), +hs: M.Yes(Any.settles(GL.seen(Con{i, rest}, 0n, Da.plant(z, ws, vs, rt), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w)), R.Rate{n, p1}, gg)), then: @+x2:Dd.St -> @+y2:Dd.Gh -> @+l:Nat -> @+clock:Nat -> @+gg:Nat -> @+base:Nat -> @+low:T.Le(gg, p1) -> @+fit:Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, True{}, x2, y2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, Da.plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), R.Rate{n, p1}, gg)) -> Owes(k, Nat.mul(C.span(z), k), x, base, Any.ticks(rest), An.counts(rest, z, Da.plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, True{})), y2)) ->
    Owes(k, Nat.mul(C.span(z), k), x, base, Any.ticks(Con{i, rest}), An.counts(Con{i, rest}, z, Da.plant(z, ws, vs, rt), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w)), Dd.Gh{left, lefu, m, row}):
  evening(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, Any.head_bool(Any.brings_of(i)), gg, rest, base, left, lefu, row, m, a, b, p, q, r, low, n4, n5, tl, l, clock, w, nt, B.later(clock), G.tick(Da.plant(z, ws, vs, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w)),
    Dk.tick_ok(z, ws, vs, clock, w, o1, gp, v, E, h, k, base, x, m, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, Any.head_bool(Any.brings_of(i)), gg)), a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l, Any.head_bool(Any.brings_of(i)), P.name(z),
      gear, sz, some, nt, lo, lu, Da.g_of(k, C.span(z), c, n, p1, x, gg, fits, low1), Da.x_of(k, C.span(z), c, n, p1, x, fits), Da.owe_of(Any.head_bool(Any.brings_of(i)), k, C.span(z), c, n, p1, x, gg, fits), fit),
    (%Equal.sym(Bool, Any.head_bool(Any.brings_of(i)), Any.nth_bool(Any.brings_of(i), 0n), Any.head_bool_nth(Any.brings_of(i))) : Da.Holds(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, _, gg, rest, Da.then_state(z, ws, vs, Any.head_bool(Any.brings_of(i)), G.tick(Da.plant(z, ws, vs, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w))))
      hs), then)

# For all arrivals: whatever comes, as long as less than one item is owed.
def runs(hl: +List<Any.Haul>, x2: Dd.St, y2: Dd.Gh, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +rt: R.Rate, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +l: Nat, +clock: Nat, +w: Bool, +gg: Nat, +base: Nat, +nt: {C.by_tick(z) == True{} : Bool}, +one: T.Le(1n, C.span(z)), +fits: Da.Fits(k, C.span(z), c, n, p1, x), +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +low1: T.Le(gg, p1),
  +fit: Dd.Good(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, w, x2, y2), +hs: M.Yes(Any.settles(GL.seen(hl, 0n, Da.plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, w)), R.Rate{n, p1}, gg))) ->
    Owes(k, Nat.mul(C.span(z), k), x, base, Any.ticks(hl), An.counts(hl, z, Da.plant(z, ws, vs, rt), Dd.state(z, x2, l, clock, w)), y2):
  match hl x2 y2:
    case Nil{} Dd.St{+a, +b, +p, +q, +r, +low, +n4, +n5, +tl} Dd.Gh{+left, +lefu, +m, +row}:
      stop(z, o1, v, E, h, k, Nat.mul(c, gg), l, x, base, w, a, b, p, q, r, low, n4, n5, tl, left, lefu, row, m, fit)
    case Con{+i, +rest} Dd.St{+a, +b, +p, +q, +r, +low, +n4, +n5, +tl} Dd.Gh{+left, +lefu, +m, +row}:
      owes_up(k, Nat.mul(C.span(z), k), x, base, Any.ticks(Con{i, rest}), An.counts(Con{i, rest}, z, Da.plant(z, ws, vs, rt), Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w)), left, lefu, m, row,
        day(z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, i, rest, gg, down(lefu, down(left, base, k), k), m, a, b, p, q, r, low, n4, n5, tl, up(left), up(lefu), row, l, clock, w, nt, up_some(left), up_some(lefu), fits, gear, sz, some, low1,
          lifted(z, o1, v, E, h, k, Nat.mul(c, gg), l, base, w, a, b, p, q, r, low, n4, n5, tl, left, lefu, row, m, one, k_of(k, C.span(z), c, n, p1, x, fits), fit), hs,
          +x3 => +y3 => +l3 => +clock3 => +gg3 => +base3 => +low3 => +fit3 => +hs3 => runs(rest, x3, y3, z, ws, vs, rt, k, c, n, p1, x, o1, gp, v, E, h, l3, clock3, True{}, gg3, base3, nt, one, fits, gear, sz, some, low3, fit3, hs3)))
