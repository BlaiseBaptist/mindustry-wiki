import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as H
import ./Blocks.bend as B
import ./FiveBoard.bend as P5
import ./FiveBooks.bend as Bs
import ./FiveDays.bend as Dy
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveNew.bend as Nw
import ./FiveOpened.bend as Op
import ./FiveSeam.bend as Se
import ./FiveState.bend as F
import ./FiveTick.bend as Tk
import ./FiveWalk.bend as Wa
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Stock.bend as St
import ./ThreeRide.bend as Ri
import ./Timing.bend as T

# The print with five smelters for as long as any arrivals go on: from one tick
# (FiveOpened) to all ticks, as model/ThreeRide.bend does for three smelters.
# Written by explore/three/gen/ride5.py. Coal and Sand: the two halves of the
# invariant, with what they have to show (FiveSeam).

def labour(+t: M.Timing, +z: B.Live) -> Nat:
  T.between(t, L.dial(z), L.dial(B.step(z)))

def fed_is(h: S.Haul, +f: Du.Fix, +s: B.State, +c: R.Rate, +d: R.Rate) -> {B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), s} == S.fed(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, s) : B.Live}:
  match h:
    case S.Haul{Nil{}}:
      {==}
    case S.Haul{Con{b, Nil{}}}:
      {==}
    case S.Haul{Con{b, Con{b2, r}}}:
      {==}

# ---- What holds between two ticks ----

# n / (1 + p) coal and b / (1 + q) sand are guaranteed a tick, owed / m steps asked.
type Aim is Data:
  Aim{f: Du.Fix, m: Nat, owed: Nat, n: Nat, p: Nat, b: Nat, q: Nat}

# x: the print, todo: its order, l and l2: the coal and the sand that wait, dc
# and ds: the debts, c and d: the rates the print is built for.
type Mind is Data:
  Mind{x: Dy.Past, todo: +List<Nat>, l: Nat, dc: Nat, l2: Nat, ds: Nat, c: R.Rate, d: R.Rate}

def Holds(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +f: Du.Fix, +m: Nat, +owed: Nat, +x: Dy.Past, +todo: +List<Nat>, +l2: Nat) -> Data:
  M.Both(Du.Firm(f), M.Both(T.Le(1n, m), M.Both(T.Le(owed, Nat.mul(5n, m)), M.Both(Bs.dawn(f, x, todo), M.Both(T.Le(l2, 5n), Dy.Kept(~Coal, ~Sand, f, m, owed, x))))))

def Inv(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +t: M.Timing, a: Aim, g: Mind, r: Ri.Ride) -> Data:
  match a g r:
    case Aim{+f, +m, +owed, +n, +p, +b, +q} Mind{+x, +todo, +l, +dc, +l2, +ds, +c, +d} Ri.Ride{+w, +pl, +s}:
      M.Both({Du.f_t(f) == t : M.Timing}, M.Both({P5.plant(Du.f_t(f), Du.f_l(f), c, d) == pl : B.Plant}, M.Both({Bs.state(x, todo, l, l2) == s : B.State}, M.Both(Holds(~Coal, ~Sand, f, m, owed, x, todo, l2),
        M.Both(Ri.Side(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(w, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2))),
          Ri.Side(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(w, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2))))))))

def part(a: Aim) -> Nat:
  match a:
    case Aim{f, m, owed, n, p, b, q}:
      m

def owes(a: Aim) -> Nat:
  match a:
    case Aim{f, m, owed, n, p, b, q}:
      owed

def past_of(g: Mind) -> Dy.Past:
  match g:
    case Mind{x, todo, l, dc, l2, ds, c, d}:
      x

def lag_on(+g: Mind) -> Nat:
  Dy.x_lag(past_of(g))

def held_on(+g: Mind) -> Nat:
  Dy.held(Dy.x_z(past_of(g)))

# A tick from r to y with w steps of work, in which o silicon leaves.
def Step(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +t: M.Timing, +a: Aim, +g: Mind, +r: Ri.Ride, +y: Ri.Ride, +w: Nat, +o: Nat) -> Data:
  Sigma<&2, &2, Mind, +h => M.Both(Inv(~Coal, ~Sand, t, a, h, y), M.Both(T.Le(Nat.add(lag_on(g), owes(a)), Nat.add(lag_on(h), Nat.mul(part(a), w))),
    Dy.Nom(t, Nat.add(w, held_on(g)), Nat.add(Nat.mul(40n, o), held_on(h)))))>

# ---- One tick with any arrivals ----

def side_as(+i: Nat, +f: Du.Fix, +c: R.Rate, +d: R.Rate, +w: +List<S.Haul>, +s: B.State, +z: B.State, +e: {s == z : B.State}, +owed: Nat, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +o: Nat, +h: Ri.Side(owed, k, n, p, g, l, o, S.seen(w, i, P5.plant(Du.f_t(f), Du.f_l(f), c, d), s))) -> Ri.Side(owed, k, n, p, g, l, o, S.seen(w, i, P5.plant(Du.f_t(f), Du.f_l(f), c, d), z)):
  %e : Ri.Side(owed, k, n, p, g, l, o, S.seen(w, i, P5.plant(Du.f_t(f), Du.f_l(f), c, d), _))
  h

def level_first(y: Dy.Past, +todo: +List<Nat>, +l: Nat, +m: Nat) -> {S.nth_nat(S.levels_of(Bs.state(y, todo, l, m)), 0n) == l : Nat}:
  match y:
    case Dy.Past{b, c, z, lag, gc, gs}:
      {==}

def level_second(y: Dy.Past, +todo: +List<Nat>, +l: Nat, +m: Nat) -> {S.nth_nat(S.levels_of(Bs.state(y, todo, l, m)), 1n) == m : Nat}:
  match y:
    case Dy.Past{b, c, z, lag, gc, gs}:
      {==}

def level_at(+i: Nat, +s: B.State, +y: Dy.Past, +todo: +List<Nat>, +l: Nat, +m: Nat, +e: {s == Bs.state(y, todo, l, m) : B.State}, +v: Nat, +h: {S.nth_nat(S.levels_of(Bs.state(y, todo, l, m)), i) == v : Nat}) -> {S.nth_nat(S.levels_of(s), i) == v : Nat}:
  %Equal.sym(B.State, s, Bs.state(y, todo, l, m), e) : {S.nth_nat(S.levels_of(_), i) == v : Nat}
  h

def step_new(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +f: Du.Fix, +m: Nat, +owed: Nat, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Dy.Past, +todo: +List<Nat>, +l: Nat, +dc: Nat, +l2: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +n1: T.Le(n, p), +n2: T.Le(b, q), +u1: T.Le(Nat.mul(owed, 1n+p), Nat.mul(Nat.mul(m, 40n), n)), +u2: T.Le(Nat.mul(owed, 1n+q), Nat.mul(Nat.mul(m, 20n), b)), +v1: Arr.Covered(Dy.x_gc(x), Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Dy.x_gs(x), Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(l2, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q),
  +set1: Ri.Settled(n, p, Ri.bit(h, 0n), dc, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), 0n), S.seen(rest, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)))), +set2: Ri.Settled(b, q, Ri.bit(h, 1n), ds, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), 1n), S.seen(rest, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)))), go: Bs.Closed(~Coal, ~Sand, f, m, owed, x, Ri.bit(h, 0n), Ri.bit(h, 1n), n, p, dc, b, q, ds, S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)), labour(Du.f_t(f), S.fed(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), B.silicon(S.fed(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))))) ->
    Step(~Coal, ~Sand, Du.f_t(f), Aim{f, m, owed, n, p, b, q}, Mind{x, todo, l, dc, l2, ds, c, d}, Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)}, Ri.Ride{rest, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))}, labour(Du.f_t(f), S.fed(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), B.silicon(S.fed(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)))):
  (+y, g1) = go
  (+todo2, g2) = g1
  (+j, g3) = g2
  (+j2, g4) = g3
  (+e, g5) = g4
  (dn, g6) = g5
  (jm, g7) = g6
  (sp, g8) = g7
  (ke, (la, no)) = sp
  (+cv, cw) = g8
  (Mind{y, todo2, j, S.owed(Nat.is_le(5n, j), R.Rate{n, p}, Ri.bit(h, 0n), dc), j2, S.owed(Nat.is_le(5n, j2), R.Rate{b, q}, Ri.bit(h, 1n), ds), c, d},
    (({==}, ({==}, (Equal.sym(B.State, S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)), Bs.state(y, todo2, j, j2), e), ((fm, (one, (few, (dn, (jm, ke))))),
      (side_as(0n, f, c, d, rest, S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)), Bs.state(y, todo2, j, j2), e, owed, Nat.mul(m, 40n), n, p, Dy.x_gc(y), j, S.owed(Nat.is_le(5n, j), R.Rate{n, p}, Ri.bit(h, 0n), dc),
        Ri.side_next(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(y), j, Ri.bit(h, 0n), dc, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), 0n), S.seen(rest, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))),
          level_at(0n, S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)), y, todo2, j, j2, e, j, level_first(y, todo2, j, j2)), n1, u1, cv, set1)),
       side_as(1n, f, c, d, rest, S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)), Bs.state(y, todo2, j, j2), e, owed, Nat.mul(m, 20n), b, q, Dy.x_gs(y), j2, S.owed(Nat.is_le(5n, j2), R.Rate{b, q}, Ri.bit(h, 1n), ds),
        Ri.side_next(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(y), j2, Ri.bit(h, 1n), ds, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), 1n), S.seen(rest, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))),
          level_at(1n, S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)), y, todo2, j, j2, e, j2, level_second(y, todo2, j, j2)), n2, u2, cw, set2))))))), (la, no)))

def ready_at(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +x: Dy.Past, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +ke: Dy.Kept(~Coal, ~Sand, f, m, owed, x), +h: Se.Feed, +fed: Dy.FedOf(f, m, owed, x, h)) -> Wa.Both_hold(~Coal, ~Sand, Dy.begun(f, m, owed, x, h)):
  Dy.ready(~Coal, ~Sand, ~cs, ~ss, ~ct, ~st, f, m, owed, x, h, fm, one, few, fed, ke)

def clock_low(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, dn: Du.Dawn(f, b, c, z, todo)) -> T.Le(c, 19n):
  (h, q) = dn
  h

# The tick itself, with the print taken apart.
def tick_at(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +n: Nat, +p: Nat, +b: Nat, +q: Nat, x: Dy.Past, +todo: +List<Nat>, +l: Nat, +dc: Nat, +l2: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate, +h: S.Haul, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +dn: Bs.dawn(f, x, todo), +hm: T.Le(l2, 5n), +ke: Dy.Kept(~Coal, ~Sand, f, m, owed, x), +n1: T.Le(n, p), +n2: T.Le(b, q), +u1: T.Le(Nat.mul(owed, 1n+p), Nat.mul(Nat.mul(m, 40n), n)), +u2: T.Le(Nat.mul(owed, 1n+q), Nat.mul(Nat.mul(m, 20n), b)), +v1: Arr.Covered(Dy.x_gc(x), Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Dy.x_gs(x), Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(l2, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q),
  +k1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)}))), 0n)), R.Rate{n, p}, Ri.bit(h, 0n), dc), p), +k2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)}))), 1n)), R.Rate{b, q}, Ri.bit(h, 1n), ds), q)) ->
    Bs.Closed(~Coal, ~Sand, f, m, owed, x, Ri.bit(h, 0n), Ri.bit(h, 1n), n, p, dc, b, q, ds, B.live_state(B.step(B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)})), labour(Du.f_t(f), B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)}), B.silicon(B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)})):
  match x:
    case Dy.Past{+b0, +c0, +z, +lag, +gc, +gs}:
      Op.opened(~Coal, ~Sand, ~Fine, ~cv, ~sv, f, m, owed, b0, c0, z, lag, gc, gs, todo, l, l2, Ri.bit(h, 0n), Ri.bit(h, 1n), n, p, dc, b, q, ds, fm, one, few, clock_low(f, b0, c0, z, todo, dn), Tk.facts_of(f, b0, c0, z, todo, dn), u1, u2, v1, v2, w1, w2,
        B.tick(Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Tk.state(b0, c0, z, todo, l, l2)), {==}, +y => +fed => ready_at(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, f, m, owed, Dy.Past{b0, c0, z, lag, gc, gs}, fm, one, few, ke, y, fed), k1, k2,
        Tk.day(f, b0, c0, z, todo, l, l2, Ri.bit(h, 0n), Ri.bit(h, 1n), fm, dn, hm))

def step_live(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Dy.Past, +todo: +List<Nat>, +l: Nat, +dc: Nat, +l2: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate, +h: S.Haul, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +dn: Bs.dawn(f, x, todo), +hm: T.Le(l2, 5n), +ke: Dy.Kept(~Coal, ~Sand, f, m, owed, x), +n1: T.Le(n, p), +n2: T.Le(b, q), +u1: T.Le(Nat.mul(owed, 1n+p), Nat.mul(Nat.mul(m, 40n), n)), +u2: T.Le(Nat.mul(owed, 1n+q), Nat.mul(Nat.mul(m, 20n), b)), +v1: Arr.Covered(Dy.x_gc(x), Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Dy.x_gs(x), Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(l2, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q),
  +z: B.Live, +ez: {B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)} == z : B.Live}, +o1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(z))), 0n)), R.Rate{n, p}, Ri.bit(h, 0n), dc), p), +o2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(z))), 1n)), R.Rate{b, q}, Ri.bit(h, 1n), ds), q)) ->
    Bs.Closed(~Coal, ~Sand, f, m, owed, x, Ri.bit(h, 0n), Ri.bit(h, 1n), n, p, dc, b, q, ds, B.live_state(B.step(z)), labour(Du.f_t(f), z), B.silicon(z)):
  +k1 = {(%Equal.sym(B.Live, B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)}, z, ez) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(_))), 0n)), R.Rate{n, p}, Ri.bit(h, 0n), dc), p)
    o1) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)}))), 0n)), R.Rate{n, p}, Ri.bit(h, 0n), dc), p)}
  +k2 = {(%Equal.sym(B.Live, B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)}, z, ez) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(_))), 1n)), R.Rate{b, q}, Ri.bit(h, 1n), ds), q)
    o2) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(B.Live{Tk.plant(f, Ri.bit(h, 0n), Ri.bit(h, 1n)), Bs.state(x, todo, l, l2)}))), 1n)), R.Rate{b, q}, Ri.bit(h, 1n), ds), q)}
  %ez : Bs.Closed(~Coal, ~Sand, f, m, owed, x, Ri.bit(h, 0n), Ri.bit(h, 1n), n, p, dc, b, q, ds, B.live_state(B.step(_)), labour(Du.f_t(f), _), B.silicon(_))
  tick_at(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, f, m, owed, n, p, b, q, x, todo, l, dc, l2, ds, c, d, h, fm, one, few, dn, hm, ke, n1, n2, u1, u2, v1, v2, w1, w2, k1, k2)

# h: what comes, rest: what comes after it.
def step_any(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Dy.Past, +todo: +List<Nat>, +l: Nat, +dc: Nat, +l2: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, ho: Holds(~Coal, ~Sand, f, m, owed, x, todo, l2), +n1: T.Le(n, p), +n2: T.Le(b, q), +u1: T.Le(Nat.mul(owed, 1n+p), Nat.mul(Nat.mul(m, 40n), n)), +u2: T.Le(Nat.mul(owed, 1n+q), Nat.mul(Nat.mul(m, 20n), b)), +v1: Arr.Covered(Dy.x_gc(x), Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Dy.x_gs(x), Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(l2, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q),
  +set1: Ri.Settled(n, p, Ri.bit(h, 0n), dc, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), 0n), S.seen(rest, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)))), +set2: Ri.Settled(b, q, Ri.bit(h, 1n), ds, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), 1n), S.seen(rest, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))))) ->
    Step(~Coal, ~Sand, Du.f_t(f), Aim{f, m, owed, n, p, b, q}, Mind{x, todo, l, dc, l2, ds, c, d}, Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)}, Ri.Ride{rest, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))}, labour(Du.f_t(f), S.fed(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), B.silicon(S.fed(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)))):
  (+fm, h1) = ho
  (+one, h2) = h1
  (+few, h3) = h2
  (dn, h4) = h3
  (hm, ke) = h4
  step_new(~Coal, ~Sand, f, m, owed, n, p, b, q, x, todo, l, dc, l2, ds, c, d, h, rest, w, fm, one, few, n1, n2, u1, u2, v1, v2, w1, w2, set1, set2,
    step_live(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, f, m, owed, n, p, b, q, x, todo, l, dc, l2, ds, c, d, h, fm, one, few, dn, hm, ke, n1, n2, u1, u2, v1, v2, w1, w2, S.fed(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2)), fed_is(h, f, Bs.state(x, todo, l, l2), c, d), Ri.settled_low(n, p, Ri.bit(h, 0n), dc, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), 0n), S.seen(rest, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), set1), Ri.settled_low(b, q, Ri.bit(h, 1n), ds, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), 1n), S.seen(rest, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), h, Bs.state(x, todo, l, l2))), set2)))

def ride_on(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  w: +List<S.Haul>, +f: Du.Fix, +m: Nat, +owed: Nat, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Dy.Past, +todo: +List<Nat>, +l: Nat, +dc: Nat, +l2: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate, +ho: Holds(~Coal, ~Sand, f, m, owed, x, todo, l2), +s1: Ri.Side(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(w, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2))), +s2: Ri.Side(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(w, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)))) ->
    Step(~Coal, ~Sand, Du.f_t(f), Aim{f, m, owed, n, p, b, q}, Mind{x, todo, l, dc, l2, ds, c, d}, Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)}, Ri.next(Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)}), labour(Du.f_t(f), Ri.now(Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)})), B.silicon(Ri.now(Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)}))):
  match w:
    case Nil{}:
      step_any(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, f, m, owed, n, p, b, q, x, todo, l, dc, l2, ds, c, d, Ri.both_come(), Nil{}, Nil{}, ho, Ri.side_a(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(Nil{}, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1),
        Ri.side_a(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(Nil{}, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2),
        Ri.side_b(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(Nil{}, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1),
        Ri.side_b(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(Nil{}, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2),
        Ri.side_c(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(Nil{}, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1),
        Ri.side_c(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(Nil{}, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2),
        Ri.side_d(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(Nil{}, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1),
        Ri.side_d(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(Nil{}, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2),
        M.joined(Nat.is_le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), Ri.both_come(), Bs.state(x, todo, l, l2))), 0n)), R.Rate{n, p}, True{}, dc), p), True{}, Ri.come_owes(Nat.is_le(5n, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), Ri.both_come(), Bs.state(x, todo, l, l2))), 0n)), n, p, dc, Ri.side_a(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(Nil{}, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1), Ri.side_d(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(Nil{}, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1)), {==}),
        M.joined(Nat.is_le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), Ri.both_come(), Bs.state(x, todo, l, l2))), 1n)), R.Rate{b, q}, True{}, ds), q), True{}, Ri.come_owes(Nat.is_le(5n, S.nth_nat(S.levels_of(S.after(P5.plant(Du.f_t(f), Du.f_l(f), c, d), Ri.both_come(), Bs.state(x, todo, l, l2))), 1n)), b, q, ds, Ri.side_a(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(Nil{}, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2), Ri.side_d(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(Nil{}, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2)), {==}))
    case Con{+h, +r}:
      step_any(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, f, m, owed, n, p, b, q, x, todo, l, dc, l2, ds, c, d, h, r, h <> r, ho, Ri.side_a(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(h <> r, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1),
        Ri.side_a(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(h <> r, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2),
        Ri.side_b(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(h <> r, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1),
        Ri.side_b(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(h <> r, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2),
        Ri.side_c(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(h <> r, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1),
        Ri.side_c(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(h <> r, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2),
        Ri.side_d(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(h <> r, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1),
        Ri.side_d(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(h <> r, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2),
        Ri.side_e(owed, Nat.mul(m, 40n), n, p, Dy.x_gc(x), l, dc, S.seen(h <> r, 0n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s1), Ri.side_e(owed, Nat.mul(m, 20n), b, q, Dy.x_gs(x), l2, ds, S.seen(h <> r, 1n, P5.plant(Du.f_t(f), Du.f_l(f), c, d), Bs.state(x, todo, l, l2)), s2))

law ride:
  for ~Coal: Se.Spot -> Data
  for ~Sand: Se.Spot -> Data
  for ~Fine: Ff.Ev -> Se.Spot -> Data
  for ~cs: Se.Starts(~Coal)
  for ~ss: Se.Starts(~Sand)
  for ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine)
  for ~sv: Se.SandVisits(~Sand, ~Fine)
  for ~ct: Se.Turns(~Coal)
  for ~st: Se.Turns(~Sand)
  for +t: M.Timing
  for a: Aim
  for g: Mind
  for r: Ri.Ride
  for i: Inv(~Coal, ~Sand, t, a, g, r)
  Step(~Coal, ~Sand, t, a, g, r, Ri.next(r), labour(t, Ri.now(r)), B.silicon(Ri.now(r)))

def ride(Coal, Sand, Fine, cs, ss, cv, sv, ct, st, t, a, g, r, i):
  match a g r:
    case Aim{+f, +m, +owed, +n, +p, +b, +q} Mind{+x, +todo, +l, +dc, +l2, +ds, +c, +d} Ri.Ride{+w, +pl, +s}:
      (et, i1) = i
      (ep, i2) = i1
      (es, i3) = i2
      (ho, i4) = i3
      (s1, s2) = i4
      %et : Step(~Coal, ~Sand, _, Aim{f, m, owed, n, p, b, q}, Mind{x, todo, l, dc, l2, ds, c, d}, Ri.Ride{w, pl, s}, Ri.next(Ri.Ride{w, pl, s}), labour(_, Ri.now(Ri.Ride{w, pl, s})), B.silicon(Ri.now(Ri.Ride{w, pl, s})))
      %ep : Step(~Coal, ~Sand, Du.f_t(f), Aim{f, m, owed, n, p, b, q}, Mind{x, todo, l, dc, l2, ds, c, d}, Ri.Ride{w, _, s}, Ri.next(Ri.Ride{w, _, s}), labour(Du.f_t(f), Ri.now(Ri.Ride{w, _, s})), B.silicon(Ri.now(Ri.Ride{w, _, s})))
      %es : Step(~Coal, ~Sand, Du.f_t(f), Aim{f, m, owed, n, p, b, q}, Mind{x, todo, l, dc, l2, ds, c, d}, Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), _}, Ri.next(Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), _}), labour(Du.f_t(f), Ri.now(Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), _})), B.silicon(Ri.now(Ri.Ride{w, P5.plant(Du.f_t(f), Du.f_l(f), c, d), _})))
      ride_on(~Coal, ~Sand, ~Fine, ~cs, ~ss, ~cv, ~sv, ~ct, ~st, w, f, m, owed, n, p, b, q, x, todo, l, dc, l2, ds, c, d, ho, s1, s2)

# ---- With halves that say nothing ----
#
# The kernel looks at a law with ~ only where it is used. So the ride is used
# here once, with halves that say nothing at all.

def plain(x: Se.Spot) -> Data:
  Unit

def plain2(ev: Ff.Ev, x: Se.Spot) -> Data:
  Unit

def plain_s(+f: Du.Fix, +m: Nat, +owed: Nat, +h: Se.Feed, +p: Se.Par(Se.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)), +fed: Se.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)) -> plain(Se.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)):
  Unit{}

def plain_cv(+x: Se.Spot, +ev: Ff.Ev, +p: Se.Par(x), +c: plain(x), +s: plain(x), +v: Se.Visit(ev, x)) -> M.Both(plain(Se.visited(ev, x)), plain2(ev, x)):
  (Unit{}, Unit{})

def plain_sv(+x: Se.Spot, +ev: Ff.Ev, +p: Se.Par(x), +s: plain(x), +v: Se.Visit(ev, x), +g: plain2(ev, x)) -> plain(Se.visited(ev, x)):
  Unit{}

def plain_t(+x: Se.Spot, +h: Se.Feed, +p: Se.Par(x), +i: plain(x), +t: Se.Turn(x, h)) -> plain(Se.turned(x, h)):
  Unit{}

def ride_plain(+t: M.Timing, +a: Aim, +g: Mind, +r: Ri.Ride, +i: Inv(~plain, ~plain, t, a, g, r)) -> Step(~plain, ~plain, t, a, g, r, Ri.next(r), labour(t, Ri.now(r)), B.silicon(Ri.now(r))):
  ride(~plain, ~plain, ~plain2, ~plain_s, ~plain_s, ~plain_cv, ~plain_sv, ~plain_t, ~plain_t, t, a, g, r, i)
