import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S9
import ./AnyUp.bend as Up
import ./AutoAny.bend as An
import ./AutoRide.bend as Rd
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Law.bend as Lw
import ./Machine.bend as M
import ./Rate.bend as R
import ./SandRide.bend as Sr
import ./ThreeAny.bend as Th
import ./ThreeRide.bend as Ri
import ./ThreeTick.bend as Tk
import ./Timing.bend as T

# Written by explore/final46/make_sand.py.
# AutoAny with sand first: from one tick to all ticks.

# ---- The silicon that is still inside ----

# Every smelter gives to an outlet that is counted.
# ---- All ticks ----

# The aim, with the outlets of the smelters checked.
def Keep(+t: M.Timing, +a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride) -> Data:
  M.Both(Sr.Inv(t, a, g, r), An.Good(a))

def ride_done(+t: M.Timing, a: Rd.Aim, g: Rd.Mind, r: Ri.Ride, k: Keep(t, a, g, r)) -> T.Le(Rd.done_on(g), An.kept(a)):
  match a g r:
    case Rd.Aim{+p, +parts, +ts, +o, +g, +vq, +vs, +m, +owed, +jc, +qc, +js, +qs, +enc, +dic, +bac, +ens, +dis, +bas, +z, +top, +n1, +p1, +n2, +p2} Rd.Mind{+cells, +order, +clock, +warm, +l1, +l2, +d1, +d2, +xs, +gc, +gs, +nc, +ns, +c, +d} Ri.Ride{+w, +pl, +s}:
      (i, ok) = k
      (et, i_1) = i
      (ep, i_2) = i_1
      (es, i_3) = i_2
      (fa, i_4) = i_3
      (lc19, i_5) = i_4
      (mo, ig) = i_5
      (st, mo_1) = mo
      (ou, mo_2) = mo_1
      An.done_in(p, parts, ts, o, g, vq, vs, m, owed, cells, B.later(clock), xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}, st, ou, ok)

def ride_turn(~t: M.Timing, +a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +ok: An.Good(a), go: Sr.Step(t, a, g, r, Ri.next(r), Tk.labour(t, Ri.now(r)), B.silicon(Ri.now(r)))) ->
    H.Turn(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(a => b => z => Keep(t, a, b, z)), ~(a => b => z => Rd.coal_on(b)), ~(a => b => z => Rd.sand_on(b)), ~(a => Rd.owes(a)), ~(a => Rd.part(a)), ~(a => Rd.coal_most(a)), ~(a => Rd.sand_most(a)), a, g, r):
  (+h, r1) = go
  (i, r2) = r1
  (x, r3) = r2
  (y, r4) = r3
  (c, d) = r4
  +w = {Nat.mul(Rd.part(a), Tk.labour(t, Ri.now(r))) : Nat}
  (h, ((i, ok), (Tk.lined_is(Rd.coal_on(g), Rd.coal_on(h), Rd.owes(a), w, Rd.coal_most(a), x),
    (Tk.lined_is(Rd.sand_on(g), Rd.sand_on(h), Rd.owes(a), w, Rd.sand_most(a), y),
      Tk.cause_is(Rd.owes(a), w, Rd.coal_on(h), Rd.coal_most(a), Rd.sand_on(h), Rd.sand_most(a), c)))))

def ride_stage(+a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +ok: An.Good(a), go: Sr.Step(M.Nominal{}, a, g, r, Ri.next(r), Tk.labour(M.Nominal{}, Ri.now(r)), B.silicon(Ri.now(r)))) ->
    H.Stage(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(a => b => z => Keep(M.Nominal{}, a, b, z)), ~(a => b => z => Rd.done_on(b)), a, g, r):
  (+h, r1) = go
  (i, r2) = r1
  (x, r3) = r2
  (y, r4) = r3
  (c, d) = r4
  (h, ((i, ok), d))

def turn_by(~t: M.Timing, +a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +k: Keep(t, a, g, r)) ->
    H.Turn(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(a => b => z => Keep(t, a, b, z)), ~(a => b => z => Rd.coal_on(b)), ~(a => b => z => Rd.sand_on(b)), ~(a => Rd.owes(a)), ~(a => Rd.part(a)), ~(a => Rd.coal_most(a)), ~(a => Rd.sand_most(a)), a, g, r):
  ride_turn(~t, a, g, r, M.snd(Sr.Inv(t, a, g, r), An.Good(a), k), Sr.ride(t, a, g, r, M.fst(Sr.Inv(t, a, g, r), An.Good(a), k)))

def stage_by(+a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +k: Keep(M.Nominal{}, a, g, r)) ->
    H.Stage(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(a => b => z => Keep(M.Nominal{}, a, b, z)), ~(a => b => z => Rd.done_on(b)), a, g, r):
  ride_stage(a, g, r, M.snd(Sr.Inv(M.Nominal{}, a, g, r), An.Good(a), k), Sr.ride(M.Nominal{}, a, g, r, M.fst(Sr.Inv(M.Nominal{}, a, g, r), An.Good(a), k)))

def ride_behind(~t: M.Timing, +a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +i: Keep(t, a, g, r)) ->
    H.Behind(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), Rd.owes(a), Rd.part(a), An.most(a), r):
  H.counted_by(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(e => b => z => Keep(t, e, b, z)), ~(e => b => z => Rd.coal_on(b)), ~(e => b => z => Rd.sand_on(b)), ~(e => Rd.owes(e)), ~(e => Rd.part(e)), ~(e => Rd.coal_most(e)), ~(e => Rd.sand_most(e)), ~(e => An.most(e)),
    ~(+e => +b => +z => +h => turn_by(~t, e, b, z, h)), ~An.coal_ok, ~An.sand_ok, a, g, r, i)

def ride_sells(+a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +i: Keep(M.Nominal{}, a, g, r)) ->
    H.Sells(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), An.kept(a), r):
  H.sells_by(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(e => b => z => Keep(M.Nominal{}, e, b, z)), ~(e => b => z => Rd.done_on(b)), ~(e => An.kept(e)),
    ~(+e => +b => +z => +h => stage_by(e, b, z, h)), ~(+e => +b => +z => +h => ride_done(M.Nominal{}, e, b, z, h)), a, g, r, i)

# ---- From work to silicon a second ----

def silicon_from(+r: R.Rate, +a: Rd.Aim, +g: Rd.Mind, +w: +List<S9.Haul>, +m: B.Plant, +s: B.State, +eo: {Rd.owes(a) == H.owed_of(r) : Nat}, +ep: {Rd.part(a) == H.per_of(r) : Nat}, +i: Keep(M.Nominal{}, a, g, Ri.Ride{w, m, s})) ->
    I.covers(Nat.mul(R.num(R.per_tick(r)), S9.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(r)), Nat.mul(1n, S9.gained(~B.silicon, w, m, s))), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), An.kept(a))), An.most(a)))):
  +x = {Ri.Ride{w, m, s} : Ri.Ride}
  +t = S9.ticks(w)
  +v = {C.made(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), t, x) : Nat}
  Th.silicon_least(r, t, v, C.made(~Ri.Ride, ~Ri.next, ~(z => B.silicon(Ri.now(z))), t, x), S9.gained(~B.silicon, w, m, s), An.most(a), An.kept(a),
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), An.most(a)));
     %ep : T.Le(Nat.mul(Rd.owes(a), t), Nat.add(Nat.mul(_, v), An.most(a)));
     ride_behind(~M.Nominal{}, a, g, x, i)(t)),
    ride_sells(a, g, x, i)(t), Ri.made_gained(~B.silicon, w, m, s))

def labour_from(+r: R.Rate, +a: Rd.Aim, +g: Rd.Mind, +w: +List<S9.Haul>, +m: B.Plant, +s: B.State, +eo: {Rd.owes(a) == H.owed_of(r) : Nat}, +ep: {Rd.part(a) == H.per_of(r) : Nat}, +i: Keep(M.Float{}, a, g, Ri.Ride{w, m, s})) ->
    I.covers(Nat.mul(R.num(R.per_tick(T.labour(r))), S9.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(T.labour(r))), Nat.mul(1n, S9.gained(~(z => T.work_on(~B.Live, ~B.step, ~Lw.dial, z)), w, m, s))), Nat.mul(20n, An.most(a)))):
  +x = {Ri.Ride{w, m, s} : Ri.Ride}
  +t = S9.ticks(w)
  +v = {C.made(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Float{}, Ri.now(z))), t, x) : Nat}
  Th.labour_least(r, t, v, S9.gained(~(z => T.work_on(~B.Live, ~B.step, ~Lw.dial, z)), w, m, s), An.most(a),
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), An.most(a)));
     %ep : T.Le(Nat.mul(Rd.owes(a), t), Nat.add(Nat.mul(_, v), An.most(a)));
     ride_behind(~M.Float{}, a, g, x, i)(t)),
    Ri.made_gained(~(z => T.work_on(~B.Live, ~B.step, ~Lw.dial, z)), w, m, s))

# A start that keeps what the ticks need, for every arrival with the guarantee.
def Starts(+t: M.Timing, +r: R.Rate, +a: Rd.Aim, +g: Rd.Mind, +gs: +List<R.Rate>, +m: B.Plant, +s: B.State) -> Type:
  @+w:+List<S9.Haul> -> S9.Fair(gs, w, m, s) -> Keep(t, a, g, Ri.Ride{w, m, s})

law steady_by:
  for +r: R.Rate
  for +gs: +List<R.Rate>
  for +a: Rd.Aim
  for +g: Rd.Mind
  for +m: B.Plant
  for +s: B.State
  for +a2: Rd.Aim
  for +g2: Rd.Mind
  for +m2: B.Plant
  for +s2: B.State
  for +eo: {Rd.owes(a) == H.owed_of(r) : Nat}
  for +ep: {Rd.part(a) == H.per_of(r) : Nat}
  for +eo2: {Rd.owes(a2) == H.owed_of(r) : Nat}
  for +ep2: {Rd.part(a2) == H.per_of(r) : Nat}
  for x: Starts(M.Nominal{}, r, a, g, gs, m, s)
  for y: Starts(M.Float{}, r, a2, g2, gs, m2, s2)
  Up.SteadyAny(B.Live{m, s}, B.Live{m2, s2}, r, gs)

def steady_by(r, gs, a, g, m, s, a2, g2, m2, s2, eo, ep, eo2, ep2, x, y):
  ((Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), An.kept(a))), An.most(a)), +w => fair => silicon_from(r, a, g, w, m, s, eo, ep, x(w, fair))),
    (Nat.mul(20n, An.most(a2)), +w => fair => labour_from(r, a2, g2, w, m2, s2, eo2, ep2, y(w, fair))))
