import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S9
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./AutoCaps.bend as Ca
import ./AutoMelt.bend as Me
import ./AutoMorn.bend as Mr
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoRide.bend as Rd
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoTally.bend as Ta
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Drift.bend as Dr
import ./Law.bend as Lw
import ./Machine.bend as M
import ./Rate.bend as R
import ./ThreeAny.bend as Th
import ./ThreeRide.bend as Ri
import ./ThreeTick.bend as Tk
import ./Timing.bend as T

# From one tick to all ticks, and from the work of the smelters to silicon a
# second: a checked print that starts well keeps up for ever.

# ---- The silicon that is still inside ----

def out_ok(+bs: +List<Nat>, x: Sp.Spot) -> Bool:
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      B.has_nat(bs, out) && Nat.is_le(1n, gg)
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      True{}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      True{}
    case Sp.Idle{+fresh}:
      True{}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      True{}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      True{}
    case Sp.Rest{}:
      True{}

# Every smelter gives to an outlet that is counted.
def outs_ok(+bs: +List<Nat>, ks: +List<Sp.Spot>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{+x, +r}:
      out_ok(bs, x) && outs_ok(bs, r)

def Within(bs: +List<Nat>, +xs: +List<Sp.Spot>) -> Data:
  match bs:
    case Nil{}:
      Unit
    case Con{+b, +r}:
      M.Both(T.Le(Ta.sum(xs, Ta.Pot{b}), 1760n), Within(r, xs))

def within_owes(bs: +List<Nat>, +xs: +List<Sp.Spot>, h: Ta.Owes(bs, xs, 0n, 0n)) -> Within(bs, xs):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, c) = h
      (Me.pot_of(xs, b, Me.bare_zero(Nat.is_eq(0n, b), xs, b, a)), within_owes(r, xs, c))

def within_new(+bs: +List<Nat>, +xs: +List<Sp.Spot>, h: Ta.Outlets(bs, xs, 0n, 0n)) -> Within(bs, xs):
  (a, c) = h
  within_owes(bs, xs, a)

def within_tail(bs: +List<Nat>, +x: Sp.Spot, +xs: +List<Sp.Spot>, h: Within(bs, x <> xs)) -> Within(bs, xs):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, c) = h
      (A.le_trans(Ta.sum(xs, Ta.Pot{b}), Nat.add(Ta.val(Ta.Pot{b}, x), Ta.sum(xs, Ta.Pot{b})), 1760n, A.le_add_l(Ta.val(Ta.Pot{b}, x), Ta.sum(xs, Ta.Pot{b})), a), within_tail(r, x, xs, c))

def within_go(q: Bool, +b: Nat, +r: +List<Nat>, +x: Sp.Spot, +o: Nat, +is0: {Nat.is_eq(b, o) == q : Bool}, +i: M.Yes(q || B.has_nat(r, o)), +a: T.Le(Ta.val(Ta.Pot{b}, x), 1760n), next: M.Yes(B.has_nat(r, o)) -> T.Le(Ta.val(Ta.Pot{o}, x), 1760n)) -> T.Le(Ta.val(Ta.Pot{o}, x), 1760n):
  match q:
    case True{}:
      %A.eq_of_is_eq(b, o, is0) : T.Le(Ta.val(Ta.Pot{_}, x), 1760n)
      a
    case False{}:
      next(i)

def within_at(bs: +List<Nat>, +x: Sp.Spot, +xs: +List<Sp.Spot>, +o: Nat, h: Within(bs, x <> xs), +i: M.Yes(B.has_nat(bs, o))) -> T.Le(Ta.val(Ta.Pot{o}, x), 1760n):
  match bs:
    case Nil{}:
      Empty.absurd(T.Le(Ta.val(Ta.Pot{o}, x), 1760n), M.clash(i))
    case Con{+b, +r}:
      (a, c) = h
      within_go(Nat.is_eq(b, o), b, r, x, o, {==}, i, A.le_trans(Ta.val(Ta.Pot{b}, x), Nat.add(Ta.val(Ta.Pot{b}, x), Ta.sum(xs, Ta.Pot{b})), 1760n, A.le_add_r(Ta.val(Ta.Pot{b}, x), Ta.sum(xs, Ta.Pot{b})), a), j => within_at(r, x, xs, o, c, j))

def pot_worth(g: Nat, +v: Nat, +h: T.Le(1n, g), +a: T.Le(Nat.mul(Nat.mul(5n, g), v), 1760n)) -> T.Le(v, 1760n):
  match g:
    case 0n:
      Empty.absurd(T.Le(v, 1760n), A.false_true(h))
    case 1n++g2:
      A.le_trans(v, Nat.mul(Nat.mul(5n, 1n+g2), v), 1760n, A.le_add_r(v, Nat.mul(Nat.add(g2, Nat.mul(4n, 1n+g2)), v)), a)

def held_low(+o: Nat, +g: Nat, +made: Nat, +steps: Nat, +h: T.Le(1n, g), +a: T.Le(Ta.when(Nat.is_eq(o, o), Ta.pot(g, made, steps)), 1760n)) -> T.Le(Nat.add(Nat.mul(40n, made), steps), 1760n):
  pot_worth(g, Nat.add(Nat.mul(40n, made), steps), h, (%A.is_eq_refl(o) : T.Le(Ta.when(_, Ta.pot(g, made, steps)), 1760n)
    a))

def few_low(+n: Nat, +h: T.Le(n, 3n)) -> T.Le(Nat.mul(40n, n), 1760n):
  A.le_trans(Nat.mul(40n, n), Nat.mul(40n, 3n), 1760n, A.mul_le_mul_l(40n, n, 3n, h), {==})

def spot_low(x: Sp.Spot, +bs: +List<Nat>, +xs: +List<Sp.Spot>, +h: Within(bs, x <> xs), +k: M.Yes(out_ok(bs, Pl.kind(x)))) -> T.Le(Ta.val(Ta.Worth{}, x), 1760n):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      held_low(out, gg, made, steps, M.right(B.has_nat(bs, out), Nat.is_le(1n, gg), k), within_at(bs, Sp.Melt{fresh, did, out, gg, coal, sand, made, steps, rest}, xs, out, h, M.left(B.has_nat(bs, out), Nat.is_le(1n, gg), k)))
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      few_low(Dr.many(due), Ca.three(due))
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def worth_low(xs: +List<Sp.Spot>, +bs: +List<Nat>, +h: Within(bs, xs), +k: M.Yes(outs_ok(bs, Pl.kinds_of(xs)))) -> T.Le(Ta.sum(xs, Ta.Worth{}), Nat.mul(List.length(&2, Sp.Spot, Pl.kinds_of(xs)), 1760n)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      A.add_le_add(Ta.val(Ta.Worth{}, x), 1760n, Ta.sum(r, Ta.Worth{}), Nat.mul(List.length(&2, Sp.Spot, Pl.kinds_of(r)), 1760n), spot_low(x, bs, r, h, M.left(out_ok(bs, Pl.kind(x)), outs_ok(bs, Pl.kinds_of(r)), k)),
        worth_low(r, bs, within_tail(bs, x, r, h), M.right(out_ok(bs, Pl.kind(x)), outs_ok(bs, Pl.kinds_of(r)), k)))

# ---- All ticks ----

# The aim, with the outlets of the smelters checked.
def Good(a: Rd.Aim) -> Data:
  match a:
    case Rd.Aim{+p, +parts, +ts, +o, +g, +vq, +vs, +m, +owed, +jc, +qc, +js, +qs, +enc, +dic, +bac, +ens, +dis, +bas, +z, +top, +n1, +p1, +n2, +p2}:
      M.Yes(outs_ok(Pl.p_outs(p), Pl.p_kinds(p)))

def Keep(+t: M.Timing, +a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride) -> Data:
  M.Both(Rd.Inv(t, a, g, r), Good(a))

def kept(+a: Rd.Aim) -> Nat:
  Nat.mul(Rd.size(a), 1760n)

def done_in(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +olds: +List<B.Cell>, +now: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +st: Pu.Stand(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, w), +ou: Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n), +ok: M.Yes(outs_ok(Pl.p_outs(p), Pl.p_kinds(p)))) -> T.Le(Ta.sum(xs, Ta.Worth{}), Nat.mul(List.length(&2, Sp.Spot, Pl.p_kinds(p)), 1760n)):
  +ki = {Mr.kinds_in(p, parts, ts, o, g, vq, vs, m, owed, olds, now, Sp.Free{}, xs, w, st) : {Pl.kinds_of(xs) == Pl.p_kinds(p) : +List<Sp.Spot>}}
  %ki : T.Le(Ta.sum(xs, Ta.Worth{}), Nat.mul(List.length(&2, Sp.Spot, _), 1760n))
  worth_low(xs, Pl.p_outs(p), within_new(Pl.p_outs(p), xs, ou), (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(p), ki) : M.Yes(outs_ok(Pl.p_outs(p), _))
    ok))

def ride_done(+t: M.Timing, a: Rd.Aim, g: Rd.Mind, r: Ri.Ride, k: Keep(t, a, g, r)) -> T.Le(Rd.done_on(g), kept(a)):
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
      done_in(p, parts, ts, o, g, vq, vs, m, owed, cells, B.later(clock), xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}, st, ou, ok)

def ride_turn(~t: M.Timing, +a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +ok: Good(a), go: Rd.Step(t, a, g, r, Ri.next(r), Tk.labour(t, Ri.now(r)), B.silicon(Ri.now(r)))) ->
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

def ride_stage(+a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +ok: Good(a), go: Rd.Step(M.Nominal{}, a, g, r, Ri.next(r), Tk.labour(M.Nominal{}, Ri.now(r)), B.silicon(Ri.now(r)))) ->
    H.Stage(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(a => b => z => Keep(M.Nominal{}, a, b, z)), ~(a => b => z => Rd.done_on(b)), a, g, r):
  (+h, r1) = go
  (i, r2) = r1
  (x, r3) = r2
  (y, r4) = r3
  (c, d) = r4
  (h, ((i, ok), d))

def most(+a: Rd.Aim) -> Nat:
  Nat.add(Rd.coal_most(a), Rd.sand_most(a))

def coal_ok(+a: Rd.Aim) -> T.Le(Rd.coal_most(a), most(a)):
  A.le_add_r(Rd.coal_most(a), Rd.sand_most(a))

def sand_ok(+a: Rd.Aim) -> T.Le(Rd.sand_most(a), most(a)):
  A.le_add_l(Rd.coal_most(a), Rd.sand_most(a))

def turn_by(~t: M.Timing, +a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +k: Keep(t, a, g, r)) ->
    H.Turn(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(a => b => z => Keep(t, a, b, z)), ~(a => b => z => Rd.coal_on(b)), ~(a => b => z => Rd.sand_on(b)), ~(a => Rd.owes(a)), ~(a => Rd.part(a)), ~(a => Rd.coal_most(a)), ~(a => Rd.sand_most(a)), a, g, r):
  ride_turn(~t, a, g, r, M.snd(Rd.Inv(t, a, g, r), Good(a), k), Rd.ride(t, a, g, r, M.fst(Rd.Inv(t, a, g, r), Good(a), k)))

def stage_by(+a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +k: Keep(M.Nominal{}, a, g, r)) ->
    H.Stage(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(a => b => z => Keep(M.Nominal{}, a, b, z)), ~(a => b => z => Rd.done_on(b)), a, g, r):
  ride_stage(a, g, r, M.snd(Rd.Inv(M.Nominal{}, a, g, r), Good(a), k), Rd.ride(M.Nominal{}, a, g, r, M.fst(Rd.Inv(M.Nominal{}, a, g, r), Good(a), k)))

def ride_behind(~t: M.Timing, +a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +i: Keep(t, a, g, r)) ->
    H.Behind(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), Rd.owes(a), Rd.part(a), most(a), r):
  H.counted_by(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(e => b => z => Keep(t, e, b, z)), ~(e => b => z => Rd.coal_on(b)), ~(e => b => z => Rd.sand_on(b)), ~(e => Rd.owes(e)), ~(e => Rd.part(e)), ~(e => Rd.coal_most(e)), ~(e => Rd.sand_most(e)), ~(e => most(e)),
    ~(+e => +b => +z => +h => turn_by(~t, e, b, z, h)), ~coal_ok, ~sand_ok, a, g, r, i)

def ride_sells(+a: Rd.Aim, +g: Rd.Mind, +r: Ri.Ride, +i: Keep(M.Nominal{}, a, g, r)) ->
    H.Sells(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), kept(a), r):
  H.sells_by(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), ~Rd.Aim, ~Rd.Mind, ~(e => b => z => Keep(M.Nominal{}, e, b, z)), ~(e => b => z => Rd.done_on(b)), ~(e => kept(e)),
    ~(+e => +b => +z => +h => stage_by(e, b, z, h)), ~(+e => +b => +z => +h => ride_done(M.Nominal{}, e, b, z, h)), a, g, r, i)

# ---- From work to silicon a second ----

def silicon_from(+r: R.Rate, +a: Rd.Aim, +g: Rd.Mind, +w: +List<S9.Haul>, +m: B.Plant, +s: B.State, +eo: {Rd.owes(a) == H.owed_of(r) : Nat}, +ep: {Rd.part(a) == H.per_of(r) : Nat}, +i: Keep(M.Nominal{}, a, g, Ri.Ride{w, m, s})) ->
    I.covers(Nat.mul(R.num(R.per_tick(r)), S9.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(r)), Nat.mul(1n, S9.gained(~B.silicon, w, m, s))), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), kept(a))), most(a)))):
  +x = {Ri.Ride{w, m, s} : Ri.Ride}
  +t = S9.ticks(w)
  +v = {C.made(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), t, x) : Nat}
  Th.silicon_least(r, t, v, C.made(~Ri.Ride, ~Ri.next, ~(z => B.silicon(Ri.now(z))), t, x), S9.gained(~B.silicon, w, m, s), most(a), kept(a),
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), most(a)));
     %ep : T.Le(Nat.mul(Rd.owes(a), t), Nat.add(Nat.mul(_, v), most(a)));
     ride_behind(~M.Nominal{}, a, g, x, i)(t)),
    ride_sells(a, g, x, i)(t), Ri.made_gained(~B.silicon, w, m, s))

def labour_from(+r: R.Rate, +a: Rd.Aim, +g: Rd.Mind, +w: +List<S9.Haul>, +m: B.Plant, +s: B.State, +eo: {Rd.owes(a) == H.owed_of(r) : Nat}, +ep: {Rd.part(a) == H.per_of(r) : Nat}, +i: Keep(M.Float{}, a, g, Ri.Ride{w, m, s})) ->
    I.covers(Nat.mul(R.num(R.per_tick(T.labour(r))), S9.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(T.labour(r))), Nat.mul(1n, S9.gained(~(z => T.work_on(~B.Live, ~B.step, ~Lw.dial, z)), w, m, s))), Nat.mul(20n, most(a)))):
  +x = {Ri.Ride{w, m, s} : Ri.Ride}
  +t = S9.ticks(w)
  +v = {C.made(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Float{}, Ri.now(z))), t, x) : Nat}
  Th.labour_least(r, t, v, S9.gained(~(z => T.work_on(~B.Live, ~B.step, ~Lw.dial, z)), w, m, s), most(a),
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), most(a)));
     %ep : T.Le(Nat.mul(Rd.owes(a), t), Nat.add(Nat.mul(_, v), most(a)));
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
  ((Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), kept(a))), most(a)), +w => fair => silicon_from(r, a, g, w, m, s, eo, ep, x(w, fair))),
    (Nat.mul(20n, most(a2)), +w => fair => labour_from(r, a2, g2, w, m2, s2, eo2, ep2, y(w, fair))))
