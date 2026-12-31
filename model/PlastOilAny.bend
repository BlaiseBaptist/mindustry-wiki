import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidAny.bend as Fa
import ./FluidGear.bend as Gr
import ./FluidOne.bend as Q0
import ./FluidSums.bend as S
import ./FluidTick.bend as Ft
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenPour.bend as Gp
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastAny.bend as Pa
import ./PlastClock.bend as Pc
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as Z
import ./PlastOilLoop.bend as Lo
import ./PlastOilMetal.bend as Ma
import ./PlastOilPods.bend as Po
import ./PlastOilTick.bend as Tk
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./PlastSums.bend as Sp
import ./PlastTick.bend as Pt
import ./Rate.bend as R
import ./Timing.bend as T

# All ticks of the 4x3 of plastanium with its own oil, for any arrivals on its two inlets
# that keep the guarantees. Written by explore/plastoil/join/pre.py from any.src.

# ra, rb: what the inlets are connected for. x, xz: what a tick asks of the compressor and of the press.


def state(x: P0.St, q: Q0.St, +z: Z.Brew, +done: +List<Nat>, +la: Nat, +lz: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x q:
    case P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} Q0.St{+qa, +qp, +qt, +qr, +ql, +m1, +m3}:
      G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}}

# ---- What counts ----

# Plastanium sold, the compressor's work in ticks, or the crafts of the press.
type Aim is Data:
  Sold{}
  Worked{}
  Crafted{}

def Counted(m: Aim, +t: M.Timing, +gauge: Nat) -> Data:
  match m:
    case Sold{}:
      {t == M.Nominal{} : M.Timing}
    case Worked{}:
      M.Both({t == M.Float{} : M.Timing}, {gauge == 5n : Nat})
    case Crafted{}:
      {gauge == 14n : Nat}

def Tally(m: Aim, +k: Nat, +x: Nat, +base: Nat, +mu: Nat, +lag: Nat, +xz: Nat, +base2: Nat, +ticks: Nat, +sold: Nat, +worked: Nat, +crafts: Nat) -> Data:
  match m:
    case Sold{}:
      Pa.Sells(k, x, base, ticks, sold)
    case Worked{}:
      Pa.Toils(k, x, base, ticks, worked)
    case Crafted{}:
      Fa.Sells(mu, lag, xz, base2, ticks, crafts)

# ---- The two makers ----

def belts_1(r: P0.Ride, +low1: U32, +n1: Nat, +rest: +List<G.Cell>) -> {GL.turns(P0.belt1(r, low1, n1) <> rest) == GL.turns(rest) : +List<GL.Turn>}:
  match r:
    case P0.R0{}:
      {==}
    case P0.R1{x1}:
      {==}
    case P0.R2{x1, x2}:
      {==}
    case P0.R3{x1, x2, x3}:
      {==}

def belts_2(u: P0.Out, +low2: U32, +n2: Nat, +rest: +List<G.Cell>) -> {GL.turns(P0.belt2(u, low2, n2) <> rest) == GL.turns(rest) : +List<GL.Turn>}:
  match u:
    case P0.O0{}:
      {==}
    case P0.O1{x}:
      {==}

def belts_5(r: Q0.Ride, +low: U32, +n1: Nat, +rest: +List<G.Cell>) -> {GL.turns(K.pods(r, low, n1) <> rest) == GL.turns(rest) : +List<GL.Turn>}:
  match r:
    case Q0.R0{}:
      {==}
    case Q0.R1{x1}:
      {==}
    case Q0.R2{x1, x2}:
      {==}
    case Q0.R3{x1, x2, x3}:
      {==}

def turns_is(+z: Z.Brew, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +qa: Nat, +qp: U32, +qt: Nat, +qr: Q0.Ride, +ql: U32, +m1: Nat, +m3: Nat) -> {GL.turns(K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3)) == [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}] : +List<GL.Turn>}:
  %Equal.sym(+List<GL.Turn>, GL.turns(P0.belt1(r, low1, n1) <> P0.belt2(u, low2, n2) <> G.Still{} <> G.Craft{K.maker(z), [0n, 0n, qa, 0n], qp, qt} <> K.pods(qr, ql, m1) <> G.Belt{G.Empty{}, M.one(), n3} <> G.Belt{G.Empty{}, M.one(), m3} <> G.Still{} <> Nil{}), GL.turns(P0.belt2(u, low2, n2) <> G.Still{} <> G.Craft{K.maker(z), [0n, 0n, qa, 0n], qp, qt} <> K.pods(qr, ql, m1) <> G.Belt{G.Empty{}, M.one(), n3} <> G.Belt{G.Empty{}, M.one(), m3} <> G.Still{} <> Nil{}), belts_1(r, low1, n1, P0.belt2(u, low2, n2) <> G.Still{} <> G.Craft{K.maker(z), [0n, 0n, qa, 0n], qp, qt} <> K.pods(qr, ql, m1) <> G.Belt{G.Empty{}, M.one(), n3} <> G.Belt{G.Empty{}, M.one(), m3} <> G.Still{} <> Nil{})) : {GL.Turn{K.press(), p} <> _ == [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}] : +List<GL.Turn>}
  %Equal.sym(+List<GL.Turn>, GL.turns(P0.belt2(u, low2, n2) <> G.Still{} <> G.Craft{K.maker(z), [0n, 0n, qa, 0n], qp, qt} <> K.pods(qr, ql, m1) <> G.Belt{G.Empty{}, M.one(), n3} <> G.Belt{G.Empty{}, M.one(), m3} <> G.Still{} <> Nil{}), GL.turns(G.Still{} <> G.Craft{K.maker(z), [0n, 0n, qa, 0n], qp, qt} <> K.pods(qr, ql, m1) <> G.Belt{G.Empty{}, M.one(), n3} <> G.Belt{G.Empty{}, M.one(), m3} <> G.Still{} <> Nil{}), belts_2(u, low2, n2, G.Still{} <> G.Craft{K.maker(z), [0n, 0n, qa, 0n], qp, qt} <> K.pods(qr, ql, m1) <> G.Belt{G.Empty{}, M.one(), n3} <> G.Belt{G.Empty{}, M.one(), m3} <> G.Still{} <> Nil{})) : {GL.Turn{K.press(), p} <> _ == [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}] : +List<GL.Turn>}
  %Equal.sym(+List<GL.Turn>, GL.turns(K.pods(qr, ql, m1) <> G.Belt{G.Empty{}, M.one(), n3} <> G.Belt{G.Empty{}, M.one(), m3} <> G.Still{} <> Nil{}), GL.turns(G.Belt{G.Empty{}, M.one(), n3} <> G.Belt{G.Empty{}, M.one(), m3} <> G.Still{} <> Nil{}), belts_5(qr, ql, m1, G.Belt{G.Empty{}, M.one(), n3} <> G.Belt{G.Empty{}, M.one(), m3} <> G.Still{} <> Nil{})) : {GL.Turn{K.press(), p} <> GL.Turn{K.maker(z), qp} <> _ == [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}] : +List<GL.Turn>}
  {==}

def step_is(+z: Z.Brew, +xs: +List<G.Cell>, +ys: +List<G.Cell>, +pq: U32, +qq: U32, +p: U32, +qp: U32, +ex: {GL.turns(xs) == [GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}] : +List<GL.Turn>}, +ey: {GL.turns(ys) == [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}] : +List<GL.Turn>}, +gauge: Nat, +five: {gauge == 5n : Nat}) -> {GL.worked(GL.turns(xs), GL.turns(ys), gauge) == Pc.worked(pq, p) : Nat}:
  %Equal.sym(+List<GL.Turn>, GL.turns(xs), [GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}], ex) : {GL.worked(_, GL.turns(ys), gauge) == Pc.worked(pq, p) : Nat}
  %Equal.sym(+List<GL.Turn>, GL.turns(ys), [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}], ey) : {GL.worked([GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}], _, gauge) == Pc.worked(pq, p) : Nat}
  %Equal.sym(Nat, gauge, 5n, five) : {GL.worked([GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}], [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}], _) == Pc.worked(pq, p) : Nat}
  A.add_zero(Pc.worked(pq, p))

def tick_no(z: Z.Brew) -> {False{} == Z.by_tick(z) : Bool}:
  match z:
    case Z.Oil{}:
      {==}
    case Z.Even{}:
      {==}

def seen_is(+z: Z.Brew, +qq: U32, +qp: U32) -> {M.ones(U32.is_lt(qp, qq)) == Po.seen(z, qq, qp) : Nat}:
  %tick_no(z) : {M.ones(U32.is_lt(qp, qq)) == M.ones(Po.seen_as(_, z, qq, qp)) : Nat}
  {==}

def craft_is(+z: Z.Brew, +xs: +List<G.Cell>, +ys: +List<G.Cell>, +pq: U32, +qq: U32, +p: U32, +qp: U32, +ex: {GL.turns(xs) == [GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}] : +List<GL.Turn>}, +ey: {GL.turns(ys) == [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}] : +List<GL.Turn>}, +gauge: Nat, +press: {gauge == 14n : Nat}) -> {Gp.finished(GL.turns(xs), GL.turns(ys), gauge) == Po.seen(z, qq, qp) : Nat}:
  %Equal.sym(+List<GL.Turn>, GL.turns(xs), [GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}], ex) : {Gp.finished(_, GL.turns(ys), gauge) == Po.seen(z, qq, qp) : Nat}
  %Equal.sym(+List<GL.Turn>, GL.turns(ys), [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}], ey) : {Gp.finished([GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}], _, gauge) == Po.seen(z, qq, qp) : Nat}
  %Equal.sym(Nat, gauge, 14n, press) : {Gp.finished([GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}], [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}], _) == Po.seen(z, qq, qp) : Nat}
  %seen_is(z, qq, qp) : {Nat.add(M.ones(U32.is_lt(qp, qq)), 0n) == _ : Nat}
  A.add_zero(M.ones(U32.is_lt(qp, qq)))

# ---- One tick more ----

def tally_on(m: Aim, +t: M.Timing, +z: Z.Brew, +k: Nat, +x: Nat, +base: Nat, +mu: Nat, +lag: Nat, +xz: Nat, +base2: Nat, +ticks: Nat, +g: Nat, +s2: Nat, +q: Nat, +gw: Nat, +wq: Nat, +gc: Nat, +cq: Nat, +c2: Nat,
  +xs: +List<G.Cell>, +ys: +List<G.Cell>, +pq: U32, +qq: U32, +p: U32, +qp: U32, +ex: {GL.turns(xs) == [GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}] : +List<GL.Turn>}, +ey: {GL.turns(ys) == [GL.Turn{K.press(), p}, GL.Turn{K.maker(z), qp}] : +List<GL.Turn>}, +gauge: Nat, counted: Counted(m, t, gauge), +le: T.Le(c2, Nat.add(Po.seen(z, qq, qp), cq)),
  hy: Tally(m, k, x, Nat.add(base, x), mu, lag, xz, Nat.add(base2, xz), ticks, Nat.add(g, Nat.add(s2, q)), Nat.add(gw, Nat.add(Pc.worked(pq, p), wq)), Nat.add(gc, c2))) ->
    Tally(m, k, x, base, mu, lag, xz, base2, 1n+ticks, Nat.add(Nat.add(s2, g), q), Nat.add(Nat.add(GL.worked(GL.turns(xs), GL.turns(ys), gauge), gw), wq), Nat.add(Nat.add(Gp.finished(GL.turns(xs), GL.turns(ys), gauge), gc), cq)):
  match m:
    case Sold{}:
      Pa.sells_on(k, x, base, ticks, g, s2, q, hy)
    case Worked{}:
      (tie, five) = counted
      %Equal.sym(Nat, GL.worked(GL.turns(xs), GL.turns(ys), gauge), Pc.worked(pq, p), step_is(z, xs, ys, pq, qq, p, qp, ex, ey, gauge, five)) : Pa.Toils(k, x, base, 1n+ticks, Nat.add(Nat.add(_, gw), wq))
      Pa.toils_on(k, x, base, ticks, gw, Pc.worked(pq, p), wq, hy)
    case Crafted{}:
      %Equal.sym(Nat, Gp.finished(GL.turns(xs), GL.turns(ys), gauge), Po.seen(z, qq, qp), craft_is(z, xs, ys, pq, qq, p, qp, ex, ey, gauge, counted)) : Fa.Sells(mu, lag, xz, base2, 1n+ticks, Nat.add(Nat.add(_, gc), cq))
      Fa.sells_on(mu, lag, xz, base2, ticks, gc, c2, Po.seen(z, qq, qp), cq, hy, le)

# ---- The arrivals ----

def Settled(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ra: R.Rate, +rb: R.Rate, +gauge: Nat, +ct: Nat, +n: Nat, +p1: Nat, +x: Nat, +cz: Nat, +nz: Nat, +pz: Nat, +xz: Nat, +b: Bool, +bz: Bool, +gg: Nat, +gz: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Both(M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re))), 0n)), R.Rate{n, p1}, b, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re))), 0n)), R.Rate{n, p1}, b, gg))),
    M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re))), 1n)), R.Rate{nz, pz}, bz, gz), pz) && Any.settles(GL.seen(rest, 1n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re))), R.Rate{nz, pz}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re))), 1n)), R.Rate{nz, pz}, bz, gz))))

# xs: the blocks before the tick. qs was sold before it, wq worked, cq crafts of the press.
def Bound(+m: Aim, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ra: R.Rate, +rb: R.Rate, +gauge: Nat, +ct: Nat, +n: Nat, +p1: Nat, +x: Nat, +cz: Nat, +nz: Nat, +pz: Nat, +xz: Nat, +xs: +List<G.Cell>, +od: +List<Nat>, +ls: +List<Nat>, +ck: Nat, +wa: Bool, +b: Bool, +bz: Bool, +gg: Nat, +gz: Nat, +rest: +List<Any.Haul>, +base: Nat, +base2: Nat, +qs: Nat, +wq: Nat, +cq: Nat, +re: G.After) -> Data:
  Tally(m, k, x, base, Nat.mul(Z.span(z), k2), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), k2)), Nat.mul(E, k2)), xz, base2, 1n+Any.ticks(rest), Nat.add(Nat.add(G.report_of(re), GL.gained(~G.report, rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re)))), qs),
    Nat.add(Nat.add(GL.between(G.State{xs, od, ls, ck, wa, False{}}, GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re)), gauge), GL.gained(~(y => GL.work(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re)))), wq),
    Nat.add(Nat.add(Gp.done(G.State{xs, od, ls, ck, wa, False{}}, GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re)), gauge), GL.gained(~(y => Gp.crafts(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(b), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(bz), 0n}}], gauge}, re)))), cq))

def p_of(x: P0.St) -> U32:
  match x:
    case P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}:
      p

def d_of(y: P0.Gh) -> Nat:
  match y:
    case P0.Gh{left, wait, d, e, eo, f0, f1, f2}:
      d

def done_of(c: Q0.Gh) -> Nat:
  match c:
    case Q0.Gh{cl, cd, cw, g0, g1, cn}:
      cn

# The state between two ticks.
def Hold(+t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +wm: Bool, +warm: Bool, +wb: Nat, +p0: U32, +g: Nat, +la: Nat, +base: Nat, +was: Nat, +gb: Nat, +lz: Nat, +base2: Nat, x: P0.St, y: P0.Gh, q: Q0.St, c: Q0.Gh, +done: +List<Nat>) -> Data:
  match x y q c:
    case P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P0.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2} Q0.St{+qa, +qp, +qt, +qr, +ql, +m1, +m3} Q0.Gh{+cl, +cd, +cw, +g0, +g1, +cn}:
      M.Both(M.Both(Ma.Good(Q0.St{qa, qp, qt, qr, ql, m1, m3}, g0, g1, t, o1, v, k, wm, wb, p0, g, la, base, was, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, Nil{}, done), Pa.Frost(warm, d)),
        M.Both(M.Both(S.Stock(k2, Z.span(z), E, h, gb, lz, qa, cl, cd, cw, g0, g1, 0n), Po.Owes(z, k2, base2, cl, cd, cn)), M.Both(Z.Wound(z, cl, qp), M.Both(Q0.Rides(o2, v2, qr, cw, ql), Pa.Frost(warm, cd)))))



# What the evening says, for the next tick.
def next(x: P0.St, y: P0.Gh, q: Q0.St, c: Q0.Gh, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +g2: Nat, +l2: Nat, +base2: Nat, +was2: Nat, +p2: U32, +done: +List<Nat>, good: Lo.Duo(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wb, p0, o2, gq, v2, k2, E, h, g, l, base, was, g2, l2, base2, was2, p2, x, y, q, c, Nil{}, done)) ->
    M.Both(Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, w, True{}, wb, p0, g, l, base, was, g2, l2, base2, x, y, q, c, done), T.Le(done_of(c), Nat.add(Po.seen(z, p2, Ft.progress(q)), was2))):
  match x y q c:
    case P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P0.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2} Q0.St{+qa, +qp, +qt, +qr, +ql, +m1, +m3} Q0.Gh{+cl, +cd, +cw, 0n, +g1, +cn}:
      (ga, (three, (st, (((owes, wound), did), (rid, cool))))) = good
      (((ga, Unit{}), ((st, owes), (wound, (rid, Unit{})))), did)
    case P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P0.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2} Q0.St{+qa, +qp, +qt, +qr, +ql, +m1, +m3} Q0.Gh{+cl, +cd, +cw, 1n++g0, +g1, +cn}:
      (ga, (three, others)) = good
      Empty.absurd(M.Both(Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, w, True{}, wb, p0, g, l, base, was, g2, l2, base2, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, Q0.Gh{cl, cd, cw, 1n+g0, g1, cn}, done), T.Le(cn, Nat.add(Po.seen(z, p2, qp), was2))),
        A.zero_succ(g0, T.first({0n == 1n+g0 : Nat}, {0n == g1 : Nat}, Tk.none_g(done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, 1n+g0, g1, three))))

def morning(x2: P0.St, y2: P0.Gh, q2: Q0.St, c2: Q0.Gh, +m: Aim, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ra: R.Rate, +rb: R.Rate, +gauge: Nat, +ct: Nat, +n: Nat, +p1: Nat, +x: Nat, +cz: Nat, +nz: Nat, +pz: Nat, +xz: Nat, +xs: +List<G.Cell>, +od: +List<Nat>, +ls: +List<Nat>, +ck: Nat, +wa: Bool, +pq: U32, +qq: U32, +ex: {GL.turns(xs) == [GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}] : +List<GL.Turn>}, +counted: Counted(m, t, gauge), +wm: Bool, +b: Bool, +bz: Bool, +gg: Nat, +gz: Nat, +rest: +List<Any.Haul>, +base: Nat, +base2: Nat, +qs: Nat, +wq: Nat, +cq: Nat, +la: Nat, +lz: Nat, +done: +List<Nat>, +now: Nat,
  fit: M.Both(Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, wm, True{}, wq, pq, Nat.mul(ct, Any.owed(Nat.is_le(5n, la), R.Rate{n, p1}, b, gg)), la, Nat.add(base, x), qs, Nat.mul(cz, Any.owed(Nat.is_le(5n, lz), R.Rate{nz, pz}, bz, gz)), lz, Nat.add(base2, xz), x2, y2, q2, c2, done), T.Le(done_of(c2), Nat.add(Po.seen(z, qq, Ft.progress(q2)), cq))), hs: Settled(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, b, bz, gg, gz, rest, G.After{Tk.state_of(x2, q2, z, done, la, lz, now), K.sold_of(x2)}), then: @+x2:P0.St -> @+y2:P0.Gh -> @+q2:Q0.St -> @+c2:Q0.Gh -> @+la:Nat -> @+lz:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+gz:Nat -> @+base:Nat -> @+base2:Nat -> @+was:Nat -> @+wm:Bool -> @+wb:Nat -> @+p0:U32 -> @+lowa:T.Le(gg, p1) -> @+lowb:T.Le(gz, pz) -> @+hold:Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, wm, True{}, wb, p0, Nat.mul(ct, gg), la, base, was, Nat.mul(cz, gz), lz, base2, x2, y2, q2, c2, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), R.Rate{n, p1}, gg)) -> @+hz:M.Yes(Any.settles(GL.seen(rest, 1n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), R.Rate{nz, pz}, gz)) -> Tally(m, k, x, base, Nat.mul(Z.span(z), k2), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), k2)), Nat.mul(E, k2)), xz, base2, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), Nat.add(K.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), Nat.add(Pc.worked(p0, p_of(x2)), wb)), Nat.add(GL.gained(~(y => Gp.crafts(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), done_of(c2)))) -> Bound(m, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, xs, od, ls, ck, wa, b, bz, gg, gz, rest, base, base2, qs, wq, cq, G.After{Tk.state_of(x2, q2, z, done, la, lz, now), K.sold_of(x2)}):
  match x2 y2 q2 c2:
    case P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P0.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2} Q0.St{+qa, +qp, +qt, +qr, +ql, +m1, +m3} Q0.Gh{+cl, +cd, +cw, +g0, +g1, +cn}:
      (+hold, le) = fit
      (+sa, +sb) = hs
      tally_on(m, t, z, k, x, base, Nat.mul(Z.span(z), k2), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), k2)), Nat.mul(E, k2)), xz, base2, Any.ticks(rest), GL.gained(~G.report, rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, z, done, la, lz, now, True{})), sold, qs, GL.gained(~(y => GL.work(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, z, done, la, lz, now, True{})), wq, GL.gained(~(y => Gp.crafts(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, z, done, la, lz, now, True{})), cq, cn,
        xs, K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), pq, qq, p, qp, ex, turns_is(z, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, qa, qp, qt, qr, ql, m1, m3), gauge, counted, le,
        then(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, Q0.Gh{cl, cd, cw, g0, g1, cn}, la, lz, now, done, Any.owed(Nat.is_le(5n, la), R.Rate{n, p1}, b, gg), Any.owed(Nat.is_le(5n, lz), R.Rate{nz, pz}, bz, gz), Nat.add(base, x), Nat.add(base2, xz), qs, wm, wq, pq, M.left(Nat.is_le(Any.owed(Nat.is_le(5n, la), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, z, done, la, lz, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, la), R.Rate{n, p1}, b, gg)), sa), M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lz), R.Rate{nz, pz}, bz, gz), pz), Any.settles(GL.seen(rest, 1n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, z, done, la, lz, now, True{})), R.Rate{nz, pz}, Any.owed(Nat.is_le(5n, lz), R.Rate{nz, pz}, bz, gz)), sb), hold,
          M.right(Nat.is_le(Any.owed(Nat.is_le(5n, la), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, z, done, la, lz, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, la), R.Rate{n, p1}, b, gg)), sa), M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lz), R.Rate{nz, pz}, bz, gz), pz), Any.settles(GL.seen(rest, 1n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, z, done, la, lz, now, True{})), R.Rate{nz, pz}, Any.owed(Nat.is_le(5n, lz), R.Rate{nz, pz}, bz, gz)), sb)))

def evening(+m: Aim, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ra: R.Rate, +rb: R.Rate, +gauge: Nat, +ct: Nat, +n: Nat, +p1: Nat, +x: Nat, +cz: Nat, +nz: Nat, +pz: Nat, +xz: Nat, +xs: +List<G.Cell>, +od: +List<Nat>, +ls: +List<Nat>, +ck: Nat, +wa: Bool, +pq: U32, +qq: U32, +ex: {GL.turns(xs) == [GL.Turn{K.press(), pq}, GL.Turn{K.maker(z), qq}] : +List<GL.Turn>}, +counted: Counted(m, t, gauge), +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +b: Bool, +bz: Bool, +gg: Nat, +gz: Nat, +rest: +List<Any.Haul>, +base: Nat, +base2: Nat, +qs: Nat, +wq: Nat, +cq: Nat, +now: Nat, +re: G.After,
  ev: Tk.Evening(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wq, pq, o2, gq, v2, k2, E, h, Nat.mul(ct, Any.owed(False{}, R.Rate{n, p1}, b, gg)), Nat.mul(cz, Any.owed(False{}, R.Rate{nz, pz}, bz, gz)), Nat.add(base, x), qs, Nat.add(base2, xz), cq, qq, now, re), hs: Settled(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, b, bz, gg, gz, rest, re), then: @+x2:P0.St -> @+y2:P0.Gh -> @+q2:Q0.St -> @+c2:Q0.Gh -> @+la:Nat -> @+lz:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+gz:Nat -> @+base:Nat -> @+base2:Nat -> @+was:Nat -> @+wm:Bool -> @+wb:Nat -> @+p0:U32 -> @+lowa:T.Le(gg, p1) -> @+lowb:T.Le(gz, pz) -> @+hold:Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, wm, True{}, wb, p0, Nat.mul(ct, gg), la, base, was, Nat.mul(cz, gz), lz, base2, x2, y2, q2, c2, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), R.Rate{n, p1}, gg)) -> @+hz:M.Yes(Any.settles(GL.seen(rest, 1n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), R.Rate{nz, pz}, gz)) -> Tally(m, k, x, base, Nat.mul(Z.span(z), k2), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), k2)), Nat.mul(E, k2)), xz, base2, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), Nat.add(K.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), Nat.add(Pc.worked(p0, p_of(x2)), wb)), Nat.add(GL.gained(~(y => Gp.crafts(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), done_of(c2)))) -> Bound(m, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, xs, od, ls, ck, wa, b, bz, gg, gz, rest, base, base2, qs, wq, cq, re):
  (+la, e1) = ev
  (+lz, e2) = e1
  (+x2, e3) = e2
  (+y2, e4) = e3
  (+q2, e5) = e4
  (+c2, e6) = e5
  (+done, e7) = e6
  (+its, good) = e7
  %Equal.sym(G.After, re, G.After{Tk.state_of(x2, q2, z, done, la, lz, now), K.sold_of(x2)}, its) : Bound(m, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, xs, od, ls, ck, wa, b, bz, gg, gz, rest, base, base2, qs, wq, cq, _)
  morning(x2, y2, q2, c2, m, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, xs, od, ls, ck, wa, pq, qq, ex, counted, w, b, bz, gg, gz, rest, base, base2, qs, wq, cq, la, lz, done, now,
    next(x2, y2, q2, c2, t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wq, pq, o2, gq, v2, k2, E, h, Nat.mul(ct, Any.owed(Nat.is_le(5n, la), R.Rate{n, p1}, b, gg)), la, Nat.add(base, x), qs, Nat.mul(cz, Any.owed(Nat.is_le(5n, lz), R.Rate{nz, pz}, bz, gz)), lz, Nat.add(base2, xz), cq, qq, done,
      (%Pa.kept_owed(Nat.is_le(5n, la), ct, n, p1, b, gg) : Lo.Duo(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wq, pq, o2, gq, v2, k2, E, h, _, la, Nat.add(base, x), qs, Nat.mul(cz, Any.owed(Nat.is_le(5n, lz), R.Rate{nz, pz}, bz, gz)), lz, Nat.add(base2, xz), cq, qq, x2, y2, q2, c2, Nil{}, done)
        (%Fa.kept_owed(Nat.is_le(5n, lz), cz, nz, pz, bz, gz) : Lo.Duo(t, z, o, ws, s, f3, al, fz, az, fi, be, tt, w, o1, gp, v, k, wq, pq, o2, gq, v2, k2, E, h, Pt.kept(Nat.is_le(5n, la), Nat.mul(ct, Any.owed(False{}, R.Rate{n, p1}, b, gg))), la, Nat.add(base, x), qs, _, lz, Nat.add(base2, xz), cq, qq, x2, y2, q2, c2, Nil{}, done)
          good))),
    (%its : Settled(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, b, bz, gg, gz, rest, _); hs), then)

# ---- The end ----

def owes_paid(+z: Z.Brew, +k2: Nat, +base2: Nat, +cl: Nat, +cd: Nat, +cn: Nat, ow: Po.Owes(z, k2, base2, cl, cd, cn)) -> Q0.owes(False{}, k2, Z.span(z), base2, cl, cd, cn):
  %Equal.sym(Bool, False{}, Z.by_tick(z), tick_no(z)) : Q0.owes(_, k2, Z.span(z), base2, cl, cd, cn)
  ow

def ends(m: Aim, +t: M.Timing, +k: Nat, +x: Nat, +base: Nat, +mu: Nat, +lag: Nat, +xz: Nat, +base2: Nat, +sold: Nat, +worked: Nat, +crafts: Nat, +gauge: Nat, counted: Counted(m, t, gauge),
  one: Pa.Tally(t, k, x, base, 0n, sold, worked), two: T.Le(base2, Nat.add(Nat.mul(crafts, mu), lag))) -> Tally(m, k, x, base, mu, lag, xz, base2, 0n, sold, worked, crafts):
  match m:
    case Sold{}:
      (%counted : Pa.Tally(_, k, x, base, 0n, sold, worked)
        one)
    case Worked{}:
      (tie, five) = counted
      (%tie : Pa.Tally(_, k, x, base, 0n, sold, worked)
        one)
    case Crafted{}:
      %Equal.sym(Nat, Nat.add(base2, 0n), base2, A.add_zero(base2)) : T.Le(_, Nat.add(Nat.mul(crafts, mu), lag))
      two

def stop(+m: Aim, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ra: R.Rate, +rb: R.Rate, +gauge: Nat, +ct: Nat, +n: Nat, +p1: Nat, +x: Nat, +cz: Nat, +nz: Nat, +pz: Nat, +xz: Nat, +wm: Bool, +wb: Nat, +p0: U32, +g: Nat, +la: Nat, +base: Nat, +was: Nat, +gb: Nat, +lz: Nat, +base2: Nat, +warm: Bool, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +qa: Nat, +qp: U32, +qt: Nat, +qr: Q0.Ride, +ql: U32, +m1: Nat, +m3: Nat, +cl: Nat, +cd: Nat, +cw: S.Row, +g0: Nat, +g1: Nat, +cn: Nat, +done: +List<Nat>, +counted: Counted(m, t, gauge), hold: Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, wm, warm, wb, p0, g, la, base, was, gb, lz, base2, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, Q0.Gh{cl, cd, cw, g0, g1, cn}, done)) ->
    Tally(m, k, x, base, Nat.mul(Z.span(z), k2), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), k2)), Nat.mul(E, k2)), xz, base2, 0n, Nat.add(0n, Nat.add(sold, was)), Nat.add(0n, Nat.add(Pc.worked(p0, p), wb)), cn):
  (((eight_, (((one, ((line, cap), due)), (paid, wound)), rest)), fr), ((stz, ow), more)) = hold
  +eight = {eight_ : V.Eight(Nil{}, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1)}
  +z0 = {Tk.none_f0(done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1, eight) : {0n == f0 : Nat}}
  ends(m, t, k, x, base, Nat.mul(Z.span(z), k2), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), k2)), Nat.mul(E, k2)), xz, base2, Nat.add(0n, Nat.add(sold, was)), Nat.add(0n, Nat.add(Pc.worked(p0, p), wb)), cn, gauge, counted,
    Pa.ends(t, wm, k, x, base, a, left, d, u, sold, was, wb, p0, p, Pa.idle_cap(a, f0, k, d, z0, cap),
      (%Equal.sym(Nat, 0n, f0, z0) : Sp.Pay(t, wm, k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, _); paid)),
    S.paid_end(qa, k2, Z.span(z), E, h, base2, cl, cd, cn, Fa.idle_cap(qa, g0, k2, Z.span(z), E, h, cd, T.first({0n == g0 : Nat}, {0n == g1 : Nat}, Tk.none_g(done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2, Q0.nap1(qr, m1), m3, g0, g1, eight)), Fa.cap_of(k2, Z.span(z), E, h, gb, lz, qa, cl, cd, cw, g0, g1, stz)),
      owes_paid(z, k2, base2, cl, cd, cn, ow)))

def cold_of(warm: Bool, +k: Nat, +d: Nat, +x: Nat, +few: T.Le(x, Nat.mul(1n, k)), o: Pa.Frost(warm, d)) -> Q0.Cool(warm, k, Nat.add(d, x)):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      %Equal.sym(Nat, d, 0n, o) : T.Le(Nat.add(_, x), Nat.mul(1n, k))
      few

# ---- For all arrivals ----

# Whatever comes, as long as less than one item is owed on each inlet.
def second_bit(bs: +List<Bool>) -> {Any.head_bool(Any.tail_bool(bs)) == Any.nth_bool(bs, 1n) : Bool}:
  match bs:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      Any.head_bool_nth(r)

def day(+m: Aim, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ra: R.Rate, +rb: R.Rate, +gauge: Nat, +ct: Nat, +n: Nat, +p1: Nat, +x: Nat, +cz: Nat, +nz: Nat, +pz: Nat, +xz: Nat, +i: Any.Haul, +rest: +List<Any.Haul>, +a: Nat, +p: U32, +turn: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +qa: Nat, +qp: U32, +qt: Nat, +qr: Q0.Ride, +ql: U32, +m1: Nat, +m3: Nat, +cl: Nat, +cd: Nat, +cw: S.Row, +g0: Nat, +g1: Nat, +cn: Nat, +la: Nat, +lz: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +gz: Nat, +base: Nat, +base2: Nat, +was: Nat, +wm: Bool, +wb: Nat, +p0: U32,
  +gear: P0.Gear(s, o1, gp, v), +geaz: Q0.Gear(s, o2, gq, v2, E, h), +sz: S.Sizes(k2, Z.span(z), E, h), +counted: Counted(m, t, gauge), +fa: Pa.Fits(k, ct, n, p1, x), +fb: Fa.Fits(k2, Z.span(z), cz, nz, pz, xz), +lowa: T.Le(gg, p1), +lowb: T.Le(gz, pz), hold: Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, wm, warm, wb, p0, Nat.mul(ct, gg), la, base, was, Nat.mul(cz, gz), lz, base2, P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P0.Gh{left, wait, d, e, eo, f0, f1, f2}, Q0.St{qa, qp, qt, qr, ql, m1, m3}, Q0.Gh{cl, cd, cw, g0, g1, cn}, done),
  +hs: M.Yes(Any.settles(GL.seen(Con{i, rest}, 0n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}}), R.Rate{n, p1}, gg)), +hz: M.Yes(Any.settles(GL.seen(Con{i, rest}, 1n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}}), R.Rate{nz, pz}, gz)), then: @+x2:P0.St -> @+y2:P0.Gh -> @+q2:Q0.St -> @+c2:Q0.Gh -> @+la:Nat -> @+lz:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+gz:Nat -> @+base:Nat -> @+base2:Nat -> @+was:Nat -> @+wm:Bool -> @+wb:Nat -> @+p0:U32 -> @+lowa:T.Le(gg, p1) -> @+lowb:T.Le(gz, pz) -> @+hold:Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, wm, True{}, wb, p0, Nat.mul(ct, gg), la, base, was, Nat.mul(cz, gz), lz, base2, x2, y2, q2, c2, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), R.Rate{n, p1}, gg)) -> @+hz:M.Yes(Any.settles(GL.seen(rest, 1n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), R.Rate{nz, pz}, gz)) -> Tally(m, k, x, base, Nat.mul(Z.span(z), k2), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), k2)), Nat.mul(E, k2)), xz, base2, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), Nat.add(K.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), Nat.add(Pc.worked(p0, p_of(x2)), wb)), Nat.add(GL.gained(~(y => Gp.crafts(y)), rest, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, True{})), done_of(c2)))) ->
    Tally(m, k, x, base, Nat.mul(Z.span(z), k2), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), k2)), Nat.mul(E, k2)), xz, base2, Any.ticks(Con{i, rest}), Nat.add(GL.gained(~G.report, Con{i, rest}, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}}), Nat.add(sold, was)), Nat.add(GL.gained(~(y => GL.work(y)), Con{i, rest}, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}}), Nat.add(Pc.worked(p0, p), wb)), Nat.add(GL.gained(~(y => Gp.crafts(y)), Con{i, rest}, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}}), cn)):
  ((good, fr), ((stz, ow), (wound, (ridz, frz)))) = hold
  evening(m, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, p, qp, turns_is(z, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, qa, qp, qt, qr, ql, m1, m3), counted, B.fire_of(B.tick_of(B.later(clock), warm)), B.beat_of(B.tick_of(B.later(clock), warm)), B.tock_of(B.tick_of(B.later(clock), warm)), warm,
    Any.head_bool(Any.brings_of(i)), Any.head_bool(Any.tail_bool(Any.brings_of(i))), gg, gz, rest, base, base2, Nat.add(sold, was), Nat.add(Pc.worked(p0, p), wb), cn, B.later(clock), G.tick(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}}),
    Tk.tick_ok(Any.head_bool(Any.brings_of(i)), Any.head_bool(Any.tail_bool(Any.brings_of(i))), clock, warm, gauge, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, wb, p0, wm, Nat.mul(ct, gg), Nat.mul(ct, Any.owed(False{}, R.Rate{n, p1}, Any.head_bool(Any.brings_of(i)), gg)), x, la, base, was, Nat.mul(cz, gz), Nat.mul(cz, Any.owed(False{}, R.Rate{nz, pz}, Any.head_bool(Any.tail_bool(Any.brings_of(i))), gz)), xz, lz, base2,
      a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, qa, qp, qt, qr, ql, m1, m3, cl, cd, cw, g0, g1, cn, done, gear, geaz, sz, Pa.fit_x(k, ct, n, p1, x, fa), Pa.owed_most(k, ct, n, p1, x, gg, fa, lowa), Pa.owing(Any.head_bool(Any.brings_of(i)), k, ct, n, p1, x, gg, fa), Pa.chilly(warm, k, d, x, Pa.fit_x(k, ct, n, p1, x, fa), fr), good,
      Fa.fit_x(k2, Z.span(z), cz, nz, pz, xz, fb), Fa.owed_most(k2, Z.span(z), cz, nz, pz, xz, gz, fb, lowb), Fa.owing(Any.head_bool(Any.tail_bool(Any.brings_of(i))), k2, Z.span(z), cz, nz, pz, xz, gz, fb), stz, ow, wound, ridz, cold_of(warm, k2, cd, xz, Fa.fit_x(k2, Z.span(z), cz, nz, pz, xz, fb), frz)),
    ((%Equal.sym(Bool, Any.head_bool(Any.brings_of(i)), Any.nth_bool(Any.brings_of(i), 0n), Any.head_bool_nth(Any.brings_of(i))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.tick(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.tick(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}})))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.tick(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg)))
        hs),
      (%Equal.sym(Bool, Any.head_bool(Any.tail_bool(Any.brings_of(i))), Any.nth_bool(Any.brings_of(i), 1n), second_bit(Any.brings_of(i))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.tick(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}})))), 1n)), R.Rate{nz, pz}, _, gz), pz) && Any.settles(GL.seen(rest, 1n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.tick(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}})))), R.Rate{nz, pz}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.tick(G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(i))), 0n}}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, R.Rate{M.ones(Any.head_bool(Any.tail_bool(Any.brings_of(i)))), 0n}}], gauge}, G.State{K.cells(z, Q0.St{qa, qp, qt, qr, ql, m1, m3}, a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [la, lz], clock, warm, False{}})))), 1n)), R.Rate{nz, pz}, _, gz)))
        hz)), then)

def runs(days: +List<Any.Haul>, x2: P0.St, y2: P0.Gh, q2: Q0.St, c2: Q0.Gh, +m: Aim, +t: M.Timing, +z: Z.Brew, +o: Fo.Three, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +fz: Maybe<&2, Nat>, +az: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +o2: U32, +gq: U32, +v2: Nat, +k2: Nat, +E: Nat, +h: Nat, +ra: R.Rate, +rb: R.Rate, +gauge: Nat, +ct: Nat, +n: Nat, +p1: Nat, +x: Nat, +cz: Nat, +nz: Nat, +pz: Nat, +xz: Nat, +la: Nat, +lz: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +gz: Nat, +base: Nat, +base2: Nat, +was: Nat, +wm: Bool, +wb: Nat, +p0: U32,
  +gear: P0.Gear(s, o1, gp, v), +geaz: Q0.Gear(s, o2, gq, v2, E, h), +sz: S.Sizes(k2, Z.span(z), E, h), +counted: Counted(m, t, gauge), +fa: Pa.Fits(k, ct, n, p1, x), +fb: Fa.Fits(k2, Z.span(z), cz, nz, pz, xz), +lowa: T.Le(gg, p1), +lowb: T.Le(gz, pz), +hold: Hold(t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, wm, warm, wb, p0, Nat.mul(ct, gg), la, base, was, Nat.mul(cz, gz), lz, base2, x2, y2, q2, c2, done),
  +hs: M.Yes(Any.settles(GL.seen(days, 0n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, warm)), R.Rate{n, p1}, gg)), +hz: M.Yes(Any.settles(GL.seen(days, 1n, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, warm)), R.Rate{nz, pz}, gz))) ->
    Tally(m, k, x, base, Nat.mul(Z.span(z), k2), Nat.add(Nat.mul(3n, Nat.mul(Z.span(z), k2)), Nat.mul(E, k2)), xz, base2, Any.ticks(days), Nat.add(GL.gained(~G.report, days, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, warm)), Nat.add(K.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), days, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, warm)), Nat.add(Pc.worked(p0, p_of(x2)), wb)), Nat.add(GL.gained(~(y => Gp.crafts(y)), days, G.Plant{K.parts(t, z, o, ws, s, f3, al, fz, az), [G.Feed{Some{1n}, Game.South{}, 6n, 0n, ra}, G.Feed{Some{5n}, Game.South{}, 7n, 2n, rb}], gauge}, state(x2, q2, z, done, la, lz, clock, warm)), done_of(c2))):
  match days x2 y2 q2 c2:
    case Nil{} P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P0.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2} Q0.St{+qa, +qp, +qt, +qr, +ql, +m1, +m3} Q0.Gh{+cl, +cd, +cw, +g0, +g1, +cn}:
      stop(m, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, wm, wb, p0, Nat.mul(ct, gg), la, base, was, Nat.mul(cz, gz), lz, base2, warm, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, qa, qp, qt, qr, ql, m1, m3, cl, cd, cw, g0, g1, cn, done, counted, hold)
    case Con{+i, +rest} P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P0.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2} Q0.St{+qa, +qp, +qt, +qr, +ql, +m1, +m3} Q0.Gh{+cl, +cd, +cw, +g0, +g1, +cn}:
      day(m, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, i, rest, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, qa, qp, qt, qr, ql, m1, m3, cl, cd, cw, g0, g1, cn, la, lz, clock, warm, done, gg, gz, base, base2, was, wm, wb, p0, gear, geaz, sz, counted, fa, fb, lowa, lowb, hold, hs, hz,
        +x3 => +y3 => +q3 => +c3 => +la3 => +lz3 => +clock3 => +done3 => +gg3 => +gz3 => +base3 => +base4 => +was3 => +wm3 => +wb3 => +p3 => +low3 => +low4 => +hold3 => +hs3 => +hz3 =>
          runs(rest, x3, y3, q3, c3, m, t, z, o, ws, s, f3, al, fz, az, o1, gp, v, k, o2, gq, v2, k2, E, h, ra, rb, gauge, ct, n, p1, x, cz, nz, pz, xz, la3, lz3, clock3, True{}, done3, gg3, gz3, base3, base4, was3, wm3, wb3, p3, gear, geaz, sz, counted, fa, fb, low3, low4, hold3, hs3, hz3))
